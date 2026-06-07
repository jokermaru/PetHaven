enum UserPersona {
  owner('owner', 'Owner'),
  vet('vet', 'Vet'),
  breeder('breeder', 'Breeder');

  const UserPersona(this.slug, this.label);

  final String slug;
  final String label;

  static UserPersona? fromSlug(String slug) {
    for (final persona in UserPersona.values) {
      if (persona.slug == slug) return persona;
    }
    return null;
  }

  static Set<UserPersona> fromSlugs(Iterable<String> slugs) {
    return slugs
        .map(fromSlug)
        .whereType<UserPersona>()
        .toSet();
  }
}
