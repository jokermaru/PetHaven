import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/result.dart';
import '../../../domain/entities/pet.dart';
import '../../providers/pet_provider.dart';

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
  final _breedCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _photoCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _species = 'dog';
  String _sex = 'unknown';
  bool _didSeed = false;

  static const _speciesOptions = [
    'dog',
    'cat',
    'bird',
    'rabbit',
    'reptile',
    'fish',
    'other',
  ];

  static const _sexOptions = ['male', 'female', 'unknown'];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _breedCtrl.dispose();
    _dobCtrl.dispose();
    _photoCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _seed(Pet pet) {
    if (_didSeed) return;
    _didSeed = true;
    _nameCtrl.text = pet.name;
    _breedCtrl.text = pet.breed ?? '';
    _dobCtrl.text = pet.dateOfBirth ?? '';
    _photoCtrl.text = pet.photoUrl ?? '';
    _notesCtrl.text = pet.notes ?? '';
    _species = pet.species;
    _sex = pet.sex;
  }

  Future<void> _submit(Pet? pet) async {
    if (!_formKey.currentState!.validate()) return;

    final payload = {
      'name': _nameCtrl.text.trim(),
      'species': _species,
      'sex': _sex,
      if (_breedCtrl.text.trim().isNotEmpty) 'breed': _breedCtrl.text.trim(),
      if (_dobCtrl.text.trim().isNotEmpty)
        'date_of_birth': _dobCtrl.text.trim(),
      if (_photoCtrl.text.trim().isNotEmpty)
        'photo_url': _photoCtrl.text.trim(),
      if (_notesCtrl.text.trim().isNotEmpty) 'notes': _notesCtrl.text.trim(),
    };

    final notifier = ref.read(petMutationsProvider.notifier);
    final result = pet == null
        ? await notifier.createPet(payload)
        : await notifier.updatePet(pet.id, payload);

    if (!mounted) return;
    if (result.isSuccess) {
      context.goNamed('home');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.failureOrNull?.message ?? 'Save failed')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final petAsync = widget.initialPet != null
        ? AsyncValue<Pet>.data(widget.initialPet!)
        : widget.petId == null
        ? const AsyncValue<Pet?>.data(null)
        : ref.watch(petProvider(widget.petId!));
    final isSaving = ref.watch(petMutationsProvider).isLoading;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.petId == null ? 'Add Pet' : 'Edit Pet'),
      ),
      body: petAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Unable to load pet: $error')),
        data: (pet) {
          if (pet != null) _seed(pet);
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Name'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter a name'
                      : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _species,
                  decoration: const InputDecoration(labelText: 'Species'),
                  items: _speciesOptions
                      .map(
                        (value) =>
                            DropdownMenuItem(value: value, child: Text(value)),
                      )
                      .toList(),
                  onChanged: isSaving
                      ? null
                      : (value) => setState(() => _species = value!),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _sex,
                  decoration: const InputDecoration(labelText: 'Sex'),
                  items: _sexOptions
                      .map(
                        (value) =>
                            DropdownMenuItem(value: value, child: Text(value)),
                      )
                      .toList(),
                  onChanged: isSaving
                      ? null
                      : (value) => setState(() => _sex = value!),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _breedCtrl,
                  decoration: const InputDecoration(labelText: 'Breed'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _dobCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Date of birth',
                    hintText: 'YYYY-MM-DD',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _photoCtrl,
                  decoration: const InputDecoration(labelText: 'Photo URL'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesCtrl,
                  maxLines: 4,
                  decoration: const InputDecoration(labelText: 'Notes'),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: isSaving ? null : () => _submit(pet),
                  child: isSaving
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save Pet'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
