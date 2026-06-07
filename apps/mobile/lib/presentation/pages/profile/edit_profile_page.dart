import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/result.dart';
import '../../../core/utils/username_validator.dart';
import '../../../domain/entities/user_persona.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/profile/birth_date_field.dart';
import '../../widgets/profile/persona_selector.dart';

class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  Set<UserPersona> _selectedPersonas = {};
  DateTime? _dateOfBirth;
  bool _didSeed = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  void _togglePersona(UserPersona persona) {
    setState(() {
      final personas = {..._selectedPersonas};
      personas.contains(persona)
          ? personas.remove(persona)
          : personas.add(persona);
      _selectedPersonas = personas;
    });
  }

  Future<void> _submit() async {
    if (_selectedPersonas.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select at least one role.')),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    final user = switch (ref.read(authProvider)) {
      AsyncData(:final value) => value,
      _ => null,
    };
    if (user == null) return;

    final result = await ref.read(authProvider.notifier).updateProfile(
      id: user.id,
      name: _nameCtrl.text.trim(),
      username: normalizeUsername(_usernameCtrl.text),
      personas: _selectedPersonas.map((persona) => persona.slug).toList(),
      email: _emailCtrl.text.trim(),
      dateOfBirth:
          _dateOfBirth != null ? BirthDateField.format(_dateOfBirth!) : null,
    );

    if (!mounted) return;
    if (result is Success) {
      context.pop();
    } else if (result is Err) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(result.failure.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(authProvider);
    final isSaving = userAsync.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        leading: const BackButton(),
      ),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            Center(child: Text('Unable to load profile: $error')),
        data: (user) {
          if (user == null) {
            return const Center(child: Text('Sign in to edit your profile.'));
          }
          if (!_didSeed) {
            _didSeed = true;
            _nameCtrl.text = user.name;
            _usernameCtrl.text = user.username ?? '';
            _emailCtrl.text = user.email;
            _selectedPersonas = {...user.personas};
            _dateOfBirth = BirthDateField.parse(user.dateOfBirth);
          }

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Name'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter your name'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _usernameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    prefixText: '@',
                  ),
                  autocorrect: false,
                  validator: validateUsername,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email'),
                  validator: (value) => value == null || !value.contains('@')
                      ? 'Enter a valid email'
                      : null,
                ),
                const SizedBox(height: 12),
                BirthDatePickerButton(
                  value: _dateOfBirth,
                  enabled: !isSaving,
                  onChanged: (date) => setState(() => _dateOfBirth = date),
                ),
                const SizedBox(height: 20),
                Text(
                  'Roles',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                PersonaSelector(
                  selected: _selectedPersonas,
                  onToggle: _togglePersona,
                ),
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.lock_outline),
                  title: const Text('Change password'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.pushNamed('profile.change-password'),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: isSaving ? null : _submit,
                  child: isSaving
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save Profile'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
