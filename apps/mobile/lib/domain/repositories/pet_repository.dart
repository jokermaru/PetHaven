import '../entities/pet.dart';
import '../../core/utils/result.dart';

abstract interface class PetRepository {
  Future<Result<List<Pet>>> getPets({int perPage = 15});

  Future<Result<Pet>> getPet(int id);

  Future<Result<Pet>> createPet(Map<String, dynamic> data);

  Future<Result<Pet>> updatePet(int id, Map<String, dynamic> data);

  Future<Result<void>> deletePet(int id);
}
