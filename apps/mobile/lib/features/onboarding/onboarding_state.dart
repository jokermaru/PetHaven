import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../domain/entities/user_persona.dart';

class OnboardingPetDraft {
  const OnboardingPetDraft({
    required this.name,
    required this.petTypeId,
    required this.petTypeName,
    this.petBreedId,
    this.petBreedName,
    this.sex = 'unknown',
    this.dateOfBirth,
    this.notes,
    this.photoPath,
  });

  final String name;
  final int petTypeId;
  final String petTypeName;
  final int? petBreedId;
  final String? petBreedName;
  final String sex;
  final DateTime? dateOfBirth;
  final String? notes;
  final String? photoPath;
}

class OnboardingState {
  const OnboardingState({
    this.roles = const {},
    this.address,
    this.position,
    this.pets = const [],
    this.email = '',
    this.password = '',
    this.fullName = '',
    this.username = '',
    this.dateOfBirth,
    this.avatarPath,
  });

  final Set<UserPersona> roles;
  final String? address;
  final LatLng? position;
  final List<OnboardingPetDraft> pets;
  final String email;
  final String password;
  final String fullName;
  final String username;
  final DateTime? dateOfBirth;
  final String? avatarPath;

  OnboardingState copyWith({
    Set<UserPersona>? roles,
    String? address,
    LatLng? position,
    List<OnboardingPetDraft>? pets,
    String? email,
    String? password,
    String? fullName,
    String? username,
    DateTime? dateOfBirth,
    String? avatarPath,
    bool clearAvatarPath = false,
  }) {
    return OnboardingState(
      roles: roles ?? this.roles,
      address: address ?? this.address,
      position: position ?? this.position,
      pets: pets ?? this.pets,
      email: email ?? this.email,
      password: password ?? this.password,
      fullName: fullName ?? this.fullName,
      username: username ?? this.username,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      avatarPath: clearAvatarPath ? null : (avatarPath ?? this.avatarPath),
    );
  }
}
