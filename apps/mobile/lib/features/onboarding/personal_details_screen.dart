import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/utils/avatar_picker_flow.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/result.dart';
import '../../domain/entities/pet.dart';
import '../../core/utils/username_validator.dart';
import '../../presentation/providers/auth_provider.dart';
import '../../presentation/providers/pet_provider.dart';
import '../../presentation/widgets/pet/pet_date_of_birth_field.dart';
import '../../presentation/widgets/profile/birth_date_field.dart';
import '../../presentation/widgets/profile/user_avatar.dart';
import 'onboarding_provider.dart';
import 'onboarding_scaffold.dart';

class PersonalDetailsScreen extends ConsumerStatefulWidget {
  const PersonalDetailsScreen({super.key});

  @override
  ConsumerState<PersonalDetailsScreen> createState() =>
      _PersonalDetailsScreenState();
}

class _PersonalDetailsScreenState extends ConsumerState<PersonalDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  DateTime? _dateOfBirth;
  String? _errorMessage;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final state = ref.read(onboardingControllerProvider);
    _nameCtrl.text = state.fullName;
    _usernameCtrl.text = state.username;
    _dateOfBirth = state.dateOfBirth;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _usernameCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final onboarding = ref.read(onboardingControllerProvider);
    final action = await AvatarPickerFlow.showActionSheet(
      context: context,
      allowRemove: onboarding.avatarPath != null,
    );

    if (!mounted || action == null) {
      return;
    }

    switch (action) {
      case AvatarPickerAction.remove:
        ref.read(onboardingControllerProvider.notifier).clearAvatar();
        setState(() {});
      case AvatarPickerAction.camera:
        await _selectAvatar(ImageSource.camera);
      case AvatarPickerAction.gallery:
        await _selectAvatar(ImageSource.gallery);
    }
  }

  Future<void> _selectAvatar(ImageSource source) async {
    final prepared = await AvatarPickerFlow.pickAndPrepare(context, source);

    if (prepared == null || !mounted) {
      return;
    }

    ref.read(onboardingControllerProvider.notifier).setAvatarPath(prepared.path);
    setState(() {});
  }

  Future<void> _complete() async {
    if (!_formKey.currentState!.validate() || _dateOfBirth == null) {
      setState(() => _errorMessage = 'Please complete all required fields.');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final onboarding = ref.read(onboardingControllerProvider);
    ref
        .read(onboardingControllerProvider.notifier)
        .setPersonalDetails(
          fullName: _nameCtrl.text.trim(),
          username: normalizeUsername(_usernameCtrl.text),
          dateOfBirth: _dateOfBirth!,
        );

    final registerResult = await ref
        .read(authProvider.notifier)
        .register(
          name: _nameCtrl.text.trim(),
          username: normalizeUsername(_usernameCtrl.text),
          personas: onboarding.roles.map((role) => role.slug).toList(),
          email: onboarding.email,
          password: onboarding.password,
          passwordConfirmation: onboarding.password,
          dateOfBirth: BirthDateField.format(_dateOfBirth!),
        );

    if (!mounted) return;

    if (registerResult.isError) {
      setState(() {
        _isSubmitting = false;
        _errorMessage =
            registerResult.failureOrNull?.message ?? 'Sign up failed.';
      });
      return;
    }

    if (onboarding.avatarPath != null) {
      await ref
          .read(authProvider.notifier)
          .uploadAvatar(file: File(onboarding.avatarPath!));
    }

    if (onboarding.pets.isNotEmpty) {
      final petMutations = ref.read(petMutationsProvider.notifier);

      for (final pet in onboarding.pets) {
        final petResult = await petMutations.createPet({
          'name': pet.name,
          'pet_type_id': pet.petTypeId,
          if (pet.petBreedId != null) 'pet_breed_id': pet.petBreedId,
          'sex': pet.sex,
          if (pet.dateOfBirth != null)
            'date_of_birth':
                PetDateOfBirthField.formatForApi(pet.dateOfBirth!),
          if (pet.notes != null) 'notes': pet.notes,
        });

        if (petResult is Err && mounted) {
          final failure = petResult.failureOrNull;
          setState(() {
            _isSubmitting = false;
            _errorMessage = failure != null && isMissingTenantFailure(failure)
                ? missingTenantUserMessage
                : failure?.message ?? 'Unable to save pet.';
          });
          return;
        }

        if (petResult is Success<Pet> &&
            pet.photoPath != null &&
            mounted) {
          final uploadResult = await petMutations.uploadPetPhoto(
            id: petResult.data.id,
            file: File(pet.photoPath!),
          );

          if (uploadResult is Err && mounted) {
            setState(() {
              _isSubmitting = false;
              _errorMessage = uploadResult.failureOrNull?.message ??
                  'Unable to upload pet photo.';
            });
            return;
          }
        }
      }
    }

    ref.read(onboardingControllerProvider.notifier).reset();
    if (mounted) context.goNamed('home');
  }

  @override
  Widget build(BuildContext context) {
    final onboarding = ref.watch(onboardingControllerProvider);
    final avatarFile = onboarding.avatarPath != null
        ? File(onboarding.avatarPath!)
        : null;
    final displayName = _nameCtrl.text.trim().isEmpty
        ? 'You'
        : _nameCtrl.text.trim();
    return OnboardingScaffold(
      step: 5,
      totalSteps: 5,
      title: 'Tell us about yourself',
      primaryLabel: 'Complete Sign Up',
      isLoading: _isSubmitting,
      onPrimaryPressed: _complete,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_errorMessage != null) ...[
              Card(
                color: Theme.of(context).colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onErrorContainer,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            Center(
              child: Column(
                children: [
                  UserAvatar(
                    name: displayName,
                    imageFile: avatarFile,
                    radius: 56,
                    showEditOverlay: true,
                    onTap: _isSubmitting ? null : _pickAvatar,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add profile photo',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Full Name'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter your full name'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _usernameCtrl,
              decoration: const InputDecoration(
                labelText: 'Username',
                prefixText: '@',
                helperText: 'Letters, numbers, periods, and underscores',
              ),
              textInputAction: TextInputAction.next,
              autocorrect: false,
              validator: validateUsername,
            ),
            const SizedBox(height: 12),
            BirthDatePickerButton(
              value: _dateOfBirth,
              enabled: !_isSubmitting,
              onChanged: (date) => setState(() => _dateOfBirth = date),
            ),
          ],
        ),
      ),
    );
  }
}
