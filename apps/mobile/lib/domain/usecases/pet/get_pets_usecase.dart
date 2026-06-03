import '../../entities/pet.dart';
import '../../repositories/pet_repository.dart';
import '../../../core/utils/result.dart';

class GetPetsUseCase {
  const GetPetsUseCase(this._repository);

  final PetRepository _repository;

  Future<Result<List<Pet>>> call({int perPage = 15}) =>
      _repository.getPets(perPage: perPage);
}
