import 'dart:async';
import 'dart:io';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../core/errors/failures.dart';
import '../../core/network/network_provider.dart';
import '../../core/utils/result.dart';
import '../../data/repositories/pet_repository_impl.dart';
import '../../domain/entities/pet.dart';
import '../../domain/entities/pet_type.dart';
import '../../domain/repositories/pet_repository.dart';
import '../../domain/usecases/pet/get_pets_usecase.dart';

part 'pet_provider.g.dart';

@Riverpod(keepAlive: true)
PetRepository petRepository(Ref ref) =>
    PetRepositoryImpl(ref.watch(petApiServiceProvider));

@riverpod
Future<List<Pet>> pets(Ref ref) async {
  final result = await GetPetsUseCase(ref.watch(petRepositoryProvider)).call();
  return switch (result) {
    Success(:final data) => data,
    Err(:final failure) when isMissingTenantFailure(failure) => const [],
    Err(:final failure) => throw failure,
  };
}

@riverpod
Future<List<PetType>> petTypes(Ref ref) async {
  final result = await ref.watch(petRepositoryProvider).getPetTypes();
  return switch (result) {
    Success(:final data) => data,
    Err(:final failure) => throw failure,
  };
}

@riverpod
Future<Pet> pet(Ref ref, int id) async {
  final result = await ref.watch(petRepositoryProvider).getPet(id);
  return switch (result) {
    Success(:final data) => data,
    Err(:final failure) => throw failure,
  };
}

@Riverpod(keepAlive: true)
class PetMutations extends _$PetMutations {
  @override
  FutureOr<void> build() {}

  Future<Result<Pet>> createPet(Map<String, dynamic> data) async {
    state = const AsyncValue.loading();
    final result = await ref.read(petRepositoryProvider).createPet(data);
    state = const AsyncValue.data(null);
    if (result is Success<Pet>) ref.invalidate(petsProvider);
    return result;
  }

  Future<Result<Pet>> updatePet(int id, Map<String, dynamic> data) async {
    state = const AsyncValue.loading();
    final result = await ref.read(petRepositoryProvider).updatePet(id, data);
    state = const AsyncValue.data(null);
    if (result is Success<Pet>) ref.invalidate(petsProvider);
    return result;
  }

  Future<Result<void>> deletePet(int id) async {
    state = const AsyncValue.loading();
    final result = await ref.read(petRepositoryProvider).deletePet(id);
    state = const AsyncValue.data(null);
    if (result is Success<void>) ref.invalidate(petsProvider);
    return result;
  }

  Future<Result<Pet>> uploadPetPhoto({
    required int id,
    required File file,
  }) async {
    final result = await ref
        .read(petRepositoryProvider)
        .uploadPetPhoto(id: id, file: file);
    if (result is Success<Pet>) ref.invalidate(petsProvider);
    return result;
  }

  Future<Result<Pet>> deletePetPhoto(int id) async {
    final result = await ref.read(petRepositoryProvider).deletePetPhoto(id);
    if (result is Success<Pet>) ref.invalidate(petsProvider);
    return result;
  }
}
