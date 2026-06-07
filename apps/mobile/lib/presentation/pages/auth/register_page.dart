import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/utils/avatar_picker_flow.dart';
import '../../../core/utils/result.dart';
import '../../../core/utils/username_validator.dart';
import '../../../domain/entities/user_persona.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/profile/birth_date_field.dart';
import '../../widgets/profile/persona_selector.dart';
import '../../widgets/profile/user_avatar.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  Set<UserPersona> _selectedPersonas = {UserPersona.owner};
  File? _avatarFile;
  DateTime? _dateOfBirth;
  String? _errorMessage;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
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

  Future<void> _pickAvatar() async {
    final action = await AvatarPickerFlow.showActionSheet(
      context: context,
      allowRemove: _avatarFile != null,
    );

    if (!mounted || action == null) {
      return;
    }

    switch (action) {
      case AvatarPickerAction.remove:
        setState(() => _avatarFile = null);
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

    setState(() => _avatarFile = prepared);
  }

  Future<void> _submit() async {
    if (_selectedPersonas.isEmpty) {
      setState(() => _errorMessage = 'Select at least one role.');
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    if (_dateOfBirth == null) {
      setState(() => _errorMessage = 'Please select your date of birth.');
      return;
    }
    setState(() => _errorMessage = null);
    final result = await ref
        .read(authProvider.notifier)
        .register(
          name: _nameCtrl.text.trim(),
          username: normalizeUsername(_usernameCtrl.text),
          personas: _selectedPersonas.map((persona) => persona.slug).toList(),
          email: _emailCtrl.text.trim(),
          password: _passwordCtrl.text,
          passwordConfirmation: _confirmPasswordCtrl.text,
          dateOfBirth: BirthDateField.format(_dateOfBirth!),
        );
    if (!mounted) return;
    if (result.isSuccess) {
      if (_avatarFile != null) {
        await ref.read(authProvider.notifier).uploadAvatar(file: _avatarFile!);
      }
      if (mounted) context.goNamed('home');
    } else {
      setState(() {
        _errorMessage = result.failureOrNull?.message ?? 'Registration failed';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authProvider).isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_errorMessage != null) ...[
                    Card(
                      color: Theme.of(context).colorScheme.errorContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(_errorMessage!),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  Center(
                    child: Column(
                      children: [
                        UserAvatar(
                          name: _nameCtrl.text.trim().isEmpty
                              ? 'You'
                              : _nameCtrl.text.trim(),
                          imageFile: _avatarFile,
                          radius: 56,
                          showEditOverlay: true,
                          onTap: isLoading ? null : _pickAvatar,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Add profile photo',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _nameCtrl,
                    enabled: !isLoading,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'Name'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Enter your name'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _usernameCtrl,
                    enabled: !isLoading,
                    textInputAction: TextInputAction.next,
                    autocorrect: false,
                    decoration: const InputDecoration(
                      labelText: 'Username',
                      prefixText: '@',
                    ),
                    validator: validateUsername,
                  ),
                  const SizedBox(height: 12),
                  BirthDatePickerButton(
                    value: _dateOfBirth,
                    enabled: !isLoading,
                    onChanged: (date) => setState(() => _dateOfBirth = date),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _emailCtrl,
                    enabled: !isLoading,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: (v) => (v == null || !v.contains('@'))
                        ? 'Enter a valid email'
                        : null,
                  ),
                  const SizedBox(height: 16),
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
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passwordCtrl,
                    enabled: !isLoading,
                    obscureText: true,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'Password'),
                    validator: (v) =>
                        (v == null || v.length < 8) ? 'Min 8 characters' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _confirmPasswordCtrl,
                    enabled: !isLoading,
                    obscureText: true,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                    decoration: const InputDecoration(
                      labelText: 'Confirm password',
                    ),
                    validator: (v) => v != _passwordCtrl.text
                        ? 'Passwords do not match'
                        : null,
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: isLoading ? null : _submit,
                    child: isLoading
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Register'),
                  ),
                  TextButton(
                    onPressed: isLoading
                        ? null
                        : () => context.goNamed('login'),
                    child: const Text('Already have an account? Sign In'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
