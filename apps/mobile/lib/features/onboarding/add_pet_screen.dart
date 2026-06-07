import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/pet_type.dart';
import '../../presentation/providers/pet_provider.dart';
import '../../presentation/widgets/pet/pet_date_of_birth_field.dart';
import '../../presentation/widgets/pet/pet_photo_field.dart';
import 'onboarding_provider.dart';
import 'onboarding_scaffold.dart';
import 'onboarding_state.dart';

class AddPetScreen extends ConsumerStatefulWidget {
  const AddPetScreen({super.key});

  @override
  ConsumerState<AddPetScreen> createState() => _AddPetScreenState();
}

class _AddPetScreenState extends ConsumerState<AddPetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  DateTime? _dateOfBirth;
  File? _photoFile;
  int? _petTypeId;
  int? _petBreedId;
  String _sex = 'unknown';

  static const _sexOptions = ['male', 'female', 'unknown'];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _resetForm(List<PetType> petTypes) {
    _nameCtrl.clear();
    _notesCtrl.clear();
    _dateOfBirth = null;
    _photoFile = null;
    _petBreedId = null;
    _sex = 'unknown';
    _petTypeId = petTypes.isNotEmpty ? petTypes.first.id : null;
  }

  bool _saveCurrentPet(List<PetType> petTypes) {
    if (!_formKey.currentState!.validate()) return false;

    final selectedType = petTypes.where((type) => type.id == _petTypeId).firstOrNull;
    if (selectedType == null) return false;

    final selectedBreed = selectedType.breeds
        .where((breed) => breed.id == _petBreedId)
        .firstOrNull;

    ref.read(onboardingControllerProvider.notifier).addPet(
          OnboardingPetDraft(
            name: _nameCtrl.text.trim(),
            petTypeId: _petTypeId!,
            petTypeName: selectedType.name,
            petBreedId: _petBreedId,
            petBreedName: selectedBreed?.name,
            sex: _sex,
            dateOfBirth: _dateOfBirth,
            notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
            photoPath: _photoFile?.path,
          ),
        );

    _resetForm(petTypes);
    setState(() {});
    return true;
  }

  void _addAnotherPet(List<PetType> petTypes) {
    _saveCurrentPet(petTypes);
  }

  void _continue(List<PetType> petTypes) {
    final hasDraft = _nameCtrl.text.trim().isNotEmpty;
    if (hasDraft && !_saveCurrentPet(petTypes)) return;
    context.pushNamed('onboarding.signup');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);
    final petTypesAsync = ref.watch(petTypesProvider);

    return petTypesAsync.when(
      loading: () => OnboardingScaffold(
        step: 3,
        totalSteps: 5,
        title: 'Add your pet',
        primaryLabel: 'Continue',
        onPrimaryPressed: null,
        child: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => OnboardingScaffold(
        step: 3,
        totalSteps: 5,
        title: 'Add your pet',
        primaryLabel: 'Continue',
        onPrimaryPressed: null,
        child: Center(child: Text('Unable to load pet types: $error')),
      ),
      data: (petTypes) {
        if (_petTypeId == null && petTypes.isNotEmpty) {
          _petTypeId = petTypes.first.id;
        }

        final selectedType =
            petTypes.where((type) => type.id == _petTypeId).firstOrNull;
        final breeds = selectedType?.breeds ?? const <PetBreed>[];
        if (_petBreedId != null &&
            !breeds.any((breed) => breed.id == _petBreedId)) {
          _petBreedId = null;
        }

        return OnboardingScaffold(
          step: 3,
          totalSteps: 5,
          title: 'Add your pet',
          primaryLabel: 'Continue',
          onPrimaryPressed: () => _continue(petTypes),
          secondary: FilledButton.tonal(
            onPressed: () => context.pushNamed('onboarding.signup'),
            child: const Text('Skip for now'),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PetPhotoField(
                          localFile: _photoFile,
                          remoteUrl: null,
                          onLocalFileChanged: (file) =>
                              setState(() => _photoFile = file),
                          onRemoveRemote: () =>
                              setState(() => _photoFile = null),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              DropdownButtonFormField<int>(
                                initialValue: _petTypeId,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  labelText: 'Species',
                                ),
                                items: petTypes
                                    .map(
                                      (type) => DropdownMenuItem(
                                        value: type.id,
                                        child: Text(
                                          type.name,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                validator: (value) =>
                                    value == null ? 'Select species' : null,
                                onChanged: (value) => setState(() {
                                  _petTypeId = value;
                                  _petBreedId = null;
                                }),
                              ),
                              const SizedBox(height: 12),
                              DropdownButtonFormField<int?>(
                                initialValue: _petBreedId,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  labelText: 'Breed',
                                ),
                                items: [
                                  const DropdownMenuItem<int?>(
                                    value: null,
                                    child: Text(
                                      'Select breed',
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  ...breeds.map(
                                    (breed) => DropdownMenuItem<int?>(
                                      value: breed.id,
                                      child: Text(
                                        breed.name,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                ],
                                onChanged: breeds.isEmpty
                                    ? null
                                    : (value) =>
                                        setState(() => _petBreedId = value),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(labelText: 'Name'),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                              ? 'Enter a name'
                              : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _sex,
                      decoration: const InputDecoration(labelText: 'Sex'),
                      items: _sexOptions
                          .map(
                            (value) => DropdownMenuItem(
                              value: value,
                              child: Text(value),
                            ),
                          )
                          .toList(),
                      onChanged: (value) =>
                          setState(() => _sex = value ?? 'unknown'),
                    ),
                    const SizedBox(height: 12),
                    PetDateOfBirthField(
                      value: _dateOfBirth,
                      onChanged: (date) =>
                          setState(() => _dateOfBirth = date),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _notesCtrl,
                      maxLines: 4,
                      decoration: const InputDecoration(labelText: 'Notes'),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () => _addAnotherPet(petTypes),
                      icon: const Icon(Icons.add),
                      label: const Text('Add another pet'),
                    ),
                  ],
                ),
              ),
              if (state.pets.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text(
                  'Your pets',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: state.pets.indexed.map((entry) {
                    final index = entry.$1;
                    final pet = entry.$2;
                    return _OnboardingPetProfileTile(
                      pet: pet,
                      onRemove: () => controller.removePet(index),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _OnboardingPetProfileTile extends StatelessWidget {
  const _OnboardingPetProfileTile({
    required this.pet,
    required this.onRemove,
  });

  final OnboardingPetDraft pet;
  final VoidCallback onRemove;

  static const _size = 72.0;
  static const _radius = 16.0;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final photoFile =
        pet.photoPath != null ? File(pet.photoPath!) : null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(_radius),
              child: SizedBox(
                width: _size,
                height: _size,
                child: ColoredBox(
                  color: colorScheme.secondaryContainer,
                  child: photoFile != null
                      ? Image.file(
                          photoFile,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Icon(
                            Icons.pets,
                            color: colorScheme.onSecondaryContainer,
                          ),
                        )
                      : Icon(
                          Icons.pets,
                          color: colorScheme.onSecondaryContainer,
                        ),
                ),
              ),
            ),
            Positioned(
              top: -6,
              right: -6,
              child: Material(
                color: colorScheme.errorContainer,
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onRemove,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      Icons.close,
                      size: 14,
                      color: colorScheme.onErrorContainer,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: _size + 8,
          child: Text(
            pet.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
      ],
    );
  }
}
