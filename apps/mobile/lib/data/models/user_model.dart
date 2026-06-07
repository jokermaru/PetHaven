import '../../core/utils/media_url_resolver.dart';
import '../../domain/entities/user.dart';
import '../../domain/entities/user_persona.dart';

class UserModel extends User {
  const UserModel({
    required super.id,
    required super.name,
    required super.email,
    super.username,
    super.personas,
    super.avatarUrl,
    super.dateOfBirth,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'] as int,
    name: json['name'] as String,
    email: json['email'] as String,
    username: json['username'] as String?,
    personas: UserPersona.fromSlugs(
      (json['personas'] as List<dynamic>? ?? const [])
          .map((persona) => persona as String),
    ),
    avatarUrl: resolveMediaUrl(json['avatar_url'] as String?),
    dateOfBirth: json['date_of_birth'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    if (username != null) 'username': username,
    'personas': personas.map((persona) => persona.slug).toList(),
    if (avatarUrl != null) 'avatar_url': avatarUrl,
    if (dateOfBirth != null) 'date_of_birth': dateOfBirth,
  };
}
