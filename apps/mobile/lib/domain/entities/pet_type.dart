class PetType {
  const PetType({required this.id, required this.name, required this.breeds});

  final int id;
  final String name;
  final List<PetBreed> breeds;
}

class PetBreed {
  const PetBreed({
    required this.id,
    required this.petTypeId,
    required this.name,
  });

  final int id;
  final int petTypeId;
  final String name;
}
