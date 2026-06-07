import 'dart:io';

import 'package:dio/dio.dart';
import '../../core/network/api_error_mapper.dart';
import '../../core/utils/result.dart';
import '../../domain/entities/pet.dart';
import '../../domain/entities/pet_type.dart';
import '../../domain/repositories/pet_repository.dart';
import '../datasources/remote/pet_api_service.dart';

class PetRepositoryImpl implements PetRepository {
  const PetRepositoryImpl(this._petApiService);

  final PetApiService _petApiService;

  @override
  Future<Result<List<Pet>>> getPets({int perPage = 15}) async {
    try {
      return Success(await _petApiService.getPets(perPage: perPage));
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<List<PetType>>> getPetTypes() async {
    try {
      return Success(await _petApiService.getPetTypes());
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<Pet>> getPet(int id) async {
    try {
      return Success(await _petApiService.getPet(id));
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<Pet>> createPet(Map<String, dynamic> data) async {
    try {
      return Success(await _petApiService.createPet(data));
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<Pet>> updatePet(int id, Map<String, dynamic> data) async {
    try {
      return Success(await _petApiService.updatePet(id, data));
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<void>> deletePet(int id) async {
    try {
      await _petApiService.deletePet(id);
      return const Success(null);
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<Pet>> uploadPetPhoto({
    required int id,
    required File file,
  }) async {
    try {
      return Success(
        await _petApiService.uploadPetPhoto(id: id, file: file),
      );
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<Pet>> deletePetPhoto(int id) async {
    try {
      return Success(await _petApiService.deletePetPhoto(id));
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }
}
