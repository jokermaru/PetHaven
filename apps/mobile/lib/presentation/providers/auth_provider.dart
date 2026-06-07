import 'dart:io';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../core/network/network_provider.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/auth/login_usecase.dart';
import '../../domain/usecases/auth/register_usecase.dart';
import '../../core/utils/result.dart';
import 'organization_provider.dart';

part 'auth_provider.g.dart';

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) => AuthRepositoryImpl(
  authApiService: ref.watch(authApiServiceProvider),
  tokenStorage: ref.watch(tokenStorageProvider),
);

@riverpod
class AuthNotifier extends _$AuthNotifier {
  @override
  Future<User?> build() async {
    final token = await ref.read(tokenStorageProvider).readToken();
    if (token == null) return null;

    final result = await ref.read(authRepositoryProvider).me();
    return switch (result) {
      Success(:final data) => data,
      Err() => null,
    };
  }

  Future<Result<void>> login({
    required String email,
    required String password,
  }) async {
    state = const AsyncValue.loading();
    final result = await LoginUseCase(
      ref.read(authRepositoryProvider),
    ).call(email: email, password: password);
    state = switch (result) {
      Success(:final data) => AsyncValue.data(data.user),
      Err(:final failure) => AsyncValue.error(failure, StackTrace.current),
    };
    return switch (result) {
      Success() => const Success(null),
      Err(:final failure) => Err(failure),
    };
  }

  Future<Result<void>> register({
    required String name,
    required String username,
    required List<String> personas,
    required String email,
    required String password,
    required String passwordConfirmation,
    String? dateOfBirth,
  }) async {
    state = const AsyncValue.loading();
    final result = await RegisterUseCase(ref.read(authRepositoryProvider)).call(
      name: name,
      username: username,
      personas: personas,
      email: email,
      password: password,
      passwordConfirmation: passwordConfirmation,
      dateOfBirth: dateOfBirth,
    );
    state = switch (result) {
      Success(:final data) => AsyncValue.data(data.user),
      Err(:final failure) => AsyncValue.error(failure, StackTrace.current),
    };
    if (result is Success) {
      ref.invalidate(currentOrganizationProvider);
    }
    return switch (result) {
      Success() => const Success(null),
      Err(:final failure) => Err(failure),
    };
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = const AsyncValue.data(null);
  }

  Future<Result<void>> updateProfile({
    required int id,
    required String name,
    required String username,
    required List<String> personas,
    required String email,
    String? dateOfBirth,
  }) async {
    state = const AsyncValue.loading();
    final result = await ref
        .read(authRepositoryProvider)
        .updateProfile(
          id: id,
          name: name,
          username: username,
          personas: personas,
          email: email,
          dateOfBirth: dateOfBirth,
        );
    state = switch (result) {
      Success(:final data) => AsyncValue.data(data),
      Err(:final failure) => AsyncValue.error(failure, StackTrace.current),
    };
    return switch (result) {
      Success() => const Success(null),
      Err(:final failure) => Err(failure),
    };
  }

  Future<Result<void>> uploadAvatar({
    required File file,
    void Function(int sent, int total)? onSendProgress,
  }) async {
    final result = await ref.read(authRepositoryProvider).uploadAvatar(
      file: file,
      onSendProgress: onSendProgress,
    );

    if (result is Success<User>) {
      state = AsyncValue.data(result.data);
    }

    return switch (result) {
      Success() => const Success(null),
      Err(:final failure) => Err(failure),
    };
  }

  Future<Result<void>> removeAvatar() async {
    final result = await ref.read(authRepositoryProvider).removeAvatar();

    if (result is Success<User>) {
      state = AsyncValue.data(result.data);
    }

    return switch (result) {
      Success() => const Success(null),
      Err(:final failure) => Err(failure),
    };
  }

  Future<Result<void>> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    final result = await ref.read(authRepositoryProvider).changePassword(
      currentPassword: currentPassword,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );

    if (result is Success) {
      state = const AsyncValue.data(null);
    }

    return result;
  }
}
