import '../../domain/entities/pet_type.dart';

class PetTypeModel extends PetType {
  const PetTypeModel({
    required super.id,
    required super.name,
    required super.breeds,
  });

  factory PetTypeModel.fromJson(Map<String, dynamic> json) => PetTypeModel(
    id: json['id'] as int,
    name: json['name'] as String,
    breeds: (json['breeds'] as List<dynamic>? ?? [])
        .map((item) => PetBreedModel.fromJson(item as Map<String, dynamic>))
        .toList(),
  );
}

class PetBreedModel extends PetBreed {
  const PetBreedModel({
    required super.id,
    required super.petTypeId,
    required super.name,
  });

  factory PetBreedModel.fromJson(Map<String, dynamic> json) => PetBreedModel(
    id: json['id'] as int,
    petTypeId: json['pet_type_id'] as int,
    name: json['name'] as String,
  );
}
