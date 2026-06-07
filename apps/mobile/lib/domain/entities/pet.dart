class Pet {
  const Pet({
    required this.id,
    required this.organizationId,
    required this.ownerUserId,
    required this.name,
    required this.species,
    this.petTypeId,
    this.petBreedId,
    this.breed,
    this.dateOfBirth,
    this.sex = 'unknown',
    this.photoUrl,
    this.notes,
  });

  final int id;
  final int organizationId;
  final int ownerUserId;
  final String name;
  final String species;
  final int? petTypeId;
  final int? petBreedId;
  final String? breed;
  final String? dateOfBirth;
  final String sex;
  final String? photoUrl;
  final String? notes;
}
