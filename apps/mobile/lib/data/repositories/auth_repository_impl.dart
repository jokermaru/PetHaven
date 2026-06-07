import 'dart:io';

import 'package:dio/dio.dart';
import '../../core/network/api_error_mapper.dart';
import '../../core/utils/result.dart';
import '../../data/datasources/local/token_storage_service.dart';
import '../../data/datasources/remote/auth_api_service.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required AuthApiService authApiService,
    required TokenStorageService tokenStorage,
  }) : this._(authApiService, tokenStorage);

  const AuthRepositoryImpl._(this._authApiService, this._tokenStorage);

  final AuthApiService _authApiService;
  final TokenStorageService _tokenStorage;

  @override
  Future<Result<({User user, String token})>> login({
    required String email,
    required String password,
    String deviceName = 'mobile',
  }) async {
    try {
      final result = await _authApiService.login(
        email: email,
        password: password,
        deviceName: deviceName,
      );
      await _tokenStorage.saveToken(result.token);
      return Success((user: result.user, token: result.token));
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<({User user, String token})>> register({
    required String name,
    required String username,
    required List<String> personas,
    required String email,
    required String password,
    required String passwordConfirmation,
    String? dateOfBirth,
    String deviceName = 'mobile',
  }) async {
    try {
      final result = await _authApiService.register(
        name: name,
        username: username,
        personas: personas,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
        dateOfBirth: dateOfBirth,
        deviceName: deviceName,
      );
      await _tokenStorage.saveToken(result.token);
      return Success((user: result.user, token: result.token));
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<void>> logout() async {
    try {
      await _authApiService.logout();
      await _tokenStorage.clearToken();
      return const Success(null);
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<User>> me() async {
    try {
      return Success(await _authApiService.me());
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<User>> updateProfile({
    required int id,
    required String name,
    required String username,
    required List<String> personas,
    required String email,
    String? dateOfBirth,
  }) async {
    try {
      return Success(
        await _authApiService.updateProfile(
          id: id,
          name: name,
          username: username,
          personas: personas,
          email: email,
          dateOfBirth: dateOfBirth,
        ),
      );
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<User>> uploadAvatar({
    required File file,
    void Function(int sent, int total)? onSendProgress,
  }) async {
    try {
      return Success(
        await _authApiService.uploadAvatar(
          file: file,
          onSendProgress: onSendProgress,
        ),
      );
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<User>> removeAvatar() async {
    try {
      return Success(await _authApiService.deleteAvatar());
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<void>> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      await _authApiService.changePassword(
        currentPassword: currentPassword,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      await _tokenStorage.clearToken();
      return const Success(null);
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }
}
