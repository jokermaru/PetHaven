import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/user_persona.dart';
import 'onboarding_state.dart';

part 'onboarding_provider.g.dart';

@Riverpod(keepAlive: true)
class OnboardingController extends _$OnboardingController {
  @override
  OnboardingState build() => const OnboardingState();

  void toggleRole(UserPersona role) {
    final roles = {...state.roles};
    roles.contains(role) ? roles.remove(role) : roles.add(role);
    state = state.copyWith(roles: roles);
  }

  void setAddress(String address, {LatLng? position}) {
    state = state.copyWith(address: address, position: position);
  }

  void addPet(OnboardingPetDraft pet) {
    state = state.copyWith(pets: [...state.pets, pet]);
  }

  void removePet(int index) {
    final pets = [...state.pets]..removeAt(index);
    state = state.copyWith(pets: pets);
  }

  void setAccount({required String email, required String password}) {
    state = state.copyWith(email: email, password: password);
  }

  void setPersonalDetails({
    required String fullName,
    required String username,
    required DateTime dateOfBirth,
  }) {
    state = state.copyWith(
      fullName: fullName,
      username: username,
      dateOfBirth: dateOfBirth,
    );
  }

  void setAvatarPath(String path) {
    state = state.copyWith(avatarPath: path);
  }

  void clearAvatar() {
    state = state.copyWith(clearAvatarPath: true);
  }

  void reset() {
    state = const OnboardingState();
  }
}
