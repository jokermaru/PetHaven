import '../../core/utils/media_url_resolver.dart';
import '../../domain/entities/pet.dart';

class PetModel extends Pet {
  const PetModel({
    required super.id,
    required super.organizationId,
    required super.ownerUserId,
    required super.name,
    required super.species,
    super.petTypeId,
    super.petBreedId,
    super.breed,
    super.dateOfBirth,
    super.sex,
    super.photoUrl,
    super.notes,
  });

  factory PetModel.fromJson(Map<String, dynamic> json) => PetModel(
    id: json['id'] as int,
    organizationId: json['organization_id'] as int,
    ownerUserId: json['owner_user_id'] as int,
    name: json['name'] as String,
    species: json['species'] as String,
    petTypeId: json['pet_type_id'] as int?,
    petBreedId: json['pet_breed_id'] as int?,
    breed: json['breed'] as String?,
    dateOfBirth: json['date_of_birth'] as String?,
    sex: json['sex'] as String? ?? 'unknown',
    photoUrl: resolveMediaUrl(json['photo_url'] as String?),
    notes: json['notes'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'organization_id': organizationId,
    'owner_user_id': ownerUserId,
    'name': name,
    if (petTypeId != null) 'pet_type_id': petTypeId,
    if (petBreedId != null) 'pet_breed_id': petBreedId,
    'species': species,
    if (breed != null) 'breed': breed,
    if (dateOfBirth != null) 'date_of_birth': dateOfBirth,
    'sex': sex,
    if (photoUrl != null) 'photo_url': photoUrl,
    if (notes != null) 'notes': notes,
  };
}
