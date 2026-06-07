import 'user_persona.dart';

class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    this.username,
    this.personas = const {},
    this.avatarUrl,
    this.dateOfBirth,
  });

  final int id;
  final String name;
  final String email;
  final String? username;
  final Set<UserPersona> personas;
  final String? avatarUrl;
  final String? dateOfBirth;
}
