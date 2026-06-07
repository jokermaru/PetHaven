import 'dart:io';

import '../entities/pet.dart';
import '../entities/pet_type.dart';
import '../../core/utils/result.dart';

abstract interface class PetRepository {
  Future<Result<List<Pet>>> getPets({int perPage = 15});

  Future<Result<List<PetType>>> getPetTypes();

  Future<Result<Pet>> getPet(int id);

  Future<Result<Pet>> createPet(Map<String, dynamic> data);

  Future<Result<Pet>> updatePet(int id, Map<String, dynamic> data);

  Future<Result<void>> deletePet(int id);

  Future<Result<Pet>> uploadPetPhoto({
    required int id,
    required File file,
  });

  Future<Result<Pet>> deletePetPhoto(int id);
}
