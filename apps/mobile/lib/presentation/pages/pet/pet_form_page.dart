import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/failures.dart';
import '../../../core/utils/result.dart';
import '../../../domain/entities/pet.dart';
import '../../../domain/entities/pet_type.dart';
import '../../providers/pet_provider.dart';
import '../../widgets/pet/pet_date_of_birth_field.dart';
import '../../widgets/pet/pet_photo_field.dart';

class PetFormPage extends ConsumerStatefulWidget {
  const PetFormPage({this.petId, this.initialPet, super.key});

  final int? petId;
  final Pet? initialPet;

  @override
  ConsumerState<PetFormPage> createState() => _PetFormPageState();
}

class _PetFormPageState extends ConsumerState<PetFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  DateTime? _dateOfBirth;
  File? _photoFile;
  String? _remotePhotoUrl;
  bool _removeRemotePhoto = false;
  int? _petTypeId;
  int? _petBreedId;
  String _sex = 'unknown';
  bool _didSeed = false;

  static const _sexOptions = ['male', 'female', 'unknown'];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _seed(Pet pet, List<PetType> petTypes) {
    if (_didSeed) return;
    _didSeed = true;
    _nameCtrl.text = pet.name;
    _dateOfBirth = PetDateOfBirthField.tryParseApi(pet.dateOfBirth);
    _remotePhotoUrl = pet.photoUrl;
    _notesCtrl.text = pet.notes ?? '';
    _petTypeId =
        pet.petTypeId ??
        petTypes
            .where((type) => type.name.toLowerCase() == pet.species)
            .firstOrNull
            ?.id;
    _petBreedId =
        pet.petBreedId ??
        petTypes
            .expand((type) => type.breeds)
            .where((breed) => breed.name == pet.breed)
            .firstOrNull
            ?.id;
    _sex = pet.sex;
  }

  Future<void> _submit(Pet? pet) async {
    if (!_formKey.currentState!.validate()) return;

    final payload = {
      'name': _nameCtrl.text.trim(),
      'pet_type_id': _petTypeId,
      if (_petBreedId != null) 'pet_breed_id': _petBreedId,
      'sex': _sex,
      if (_dateOfBirth != null)
        'date_of_birth': PetDateOfBirthField.formatForApi(_dateOfBirth!),
      if (_notesCtrl.text.trim().isNotEmpty) 'notes': _notesCtrl.text.trim(),
    };

    final notifier = ref.read(petMutationsProvider.notifier);
    final saveResult = pet == null
        ? await notifier.createPet(payload)
        : await notifier.updatePet(pet.id, payload);

    if (!mounted) return;

    if (saveResult is! Success<Pet>) {
      final failure = saveResult.failureOrNull;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            failure != null && isMissingTenantFailure(failure)
                ? missingTenantUserMessage
                : failure?.message ?? 'Save failed',
          ),
        ),
      );
      return;
    }

    final savedPet = saveResult.data;
    final photoError = await _syncPhoto(savedPet.id);

    if (!mounted) return;

    if (photoError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(photoError)),
      );
      return;
    }

    if (context.canPop()) {
      context.pop();
    } else {
      context.goNamed('pets');
    }
  }

  Future<String?> _syncPhoto(int petId) async {
    final notifier = ref.read(petMutationsProvider.notifier);

    if (_photoFile != null) {
      final uploadResult = await notifier.uploadPetPhoto(
        id: petId,
        file: _photoFile!,
      );
      if (uploadResult is Err<Pet>) {
        return uploadResult.failure.message;
      }
      return null;
    }

    if (_removeRemotePhoto) {
      final deleteResult = await notifier.deletePetPhoto(petId);
      if (deleteResult is Err<Pet>) {
        return deleteResult.failure.message;
      }
    }

    return null;
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
      return;
    }
    context.goNamed('pets');
  }

  @override
  Widget build(BuildContext context) {
    final petAsync = widget.initialPet != null
        ? AsyncValue<Pet>.data(widget.initialPet!)
        : widget.petId == null
        ? const AsyncValue<Pet?>.data(null)
        : ref.watch(petProvider(widget.petId!));
    final petTypesAsync = ref.watch(petTypesProvider);
    final isSaving = ref.watch(petMutationsProvider).isLoading;
    final isEditing = widget.petId != null;

    return petTypesAsync.when(
      loading: () => _buildShell(
        isEditing: isEditing,
        isSaving: isSaving,
        onSave: null,
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => _buildShell(
        isEditing: isEditing,
        isSaving: isSaving,
        onSave: null,
        body: Center(child: Text('Unable to load pet types: $error')),
      ),
      data: (petTypes) => petAsync.when(
        loading: () => _buildShell(
          isEditing: isEditing,
          isSaving: isSaving,
          onSave: null,
          body: const Center(child: CircularProgressIndicator()),
        ),
        error: (error, _) => _buildShell(
          isEditing: isEditing,
          isSaving: isSaving,
          onSave: null,
          body: Center(child: Text('Unable to load pet: $error')),
        ),
        data: (pet) {
          if (_petTypeId == null && petTypes.isNotEmpty) {
            _petTypeId = petTypes.first.id;
          }
          if (pet != null) _seed(pet, petTypes);

          final selectedType = petTypes
              .where((type) => type.id == _petTypeId)
              .firstOrNull;
          final breeds = selectedType?.breeds ?? const <PetBreed>[];
          if (_petBreedId != null &&
              !breeds.any((breed) => breed.id == _petBreedId)) {
            _petBreedId = null;
          }

          final remotePhotoUrl = _removeRemotePhoto ? null : _remotePhotoUrl;

          return _buildShell(
            isEditing: isEditing,
            isSaving: isSaving,
            onSave: isSaving ? null : () => _submit(pet),
            body: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PetPhotoField(
                        localFile: _photoFile,
                        remoteUrl: remotePhotoUrl,
                        enabled: !isSaving,
                        onLocalFileChanged: (file) => setState(() {
                          _photoFile = file;
                          if (file != null) _removeRemotePhoto = false;
                        }),
                        onRemoveRemote: () => setState(() {
                          _photoFile = null;
                          _removeRemotePhoto = true;
                        }),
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
                              onChanged: isSaving
                                  ? null
                                  : (value) => setState(() {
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
                              onChanged: isSaving || breeds.isEmpty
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
                    validator: (value) => value == null || value.trim().isEmpty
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
                    onChanged: isSaving
                        ? null
                        : (value) => setState(() => _sex = value!),
                  ),
                  const SizedBox(height: 12),
                  PetDateOfBirthField(
                    value: _dateOfBirth,
                    enabled: !isSaving,
                    onChanged: (date) => setState(() => _dateOfBirth = date),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _notesCtrl,
                    maxLines: 4,
                    decoration: const InputDecoration(labelText: 'Notes'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildShell({
    required bool isEditing,
    required bool isSaving,
    required VoidCallback? onSave,
    required Widget body,
  }) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: _goBack,
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
        ),
        title: Text(isEditing ? 'Edit Pet' : 'Add Pet'),
        actions: [
          TextButton(
            onPressed: onSave,
            child: isSaving
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: body,
    );
  }
}
