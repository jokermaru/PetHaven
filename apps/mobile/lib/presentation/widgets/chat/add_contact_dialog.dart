import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/result.dart';
import '../../../core/utils/username_validator.dart';
import '../../../domain/entities/user.dart';
import '../../providers/chat_provider.dart';
import '../profile/user_avatar.dart';

class AddContactDialog extends ConsumerStatefulWidget {
  const AddContactDialog({super.key});

  static Future<bool?> show(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => const AddContactDialog(),
    );
  }

  @override
  ConsumerState<AddContactDialog> createState() => _AddContactDialogState();
}

class _AddContactDialogState extends ConsumerState<AddContactDialog> {
  final _usernameCtrl = TextEditingController();
  final _focusNode = FocusNode();
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<Iterable<User>> _fetchSuggestions(String query) async {
    final normalized = normalizeUsername(query);
    if (normalized.length < 2) {
      return const [];
    }

    final result = await ref
        .read(chatRepositoryProvider)
        .searchContactSuggestions(normalized);

    return switch (result) {
      Success(:final data) => data,
      Err() => const [],
    };
  }

  Future<void> _submit([String? username]) async {
    final normalized = normalizeUsername(username ?? _usernameCtrl.text);
    final validationError = validateUsername(normalized);
    if (validationError != null) {
      setState(() => _errorMessage = validationError);
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final result = await ref
        .read(chatMutationsProvider.notifier)
        .addContact(username: normalized);

    if (!mounted) return;

    setState(() => _isSubmitting = false);

    switch (result) {
      case Success():
        Navigator.of(context).pop(true);
      case Err(:final failure):
        setState(() => _errorMessage = failure.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add contact'),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_errorMessage != null) ...[
              Text(
                _errorMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              const SizedBox(height: 12),
            ],
            Autocomplete<User>(
              textEditingController: _usernameCtrl,
              focusNode: _focusNode,
              displayStringForOption: (user) => user.username ?? user.name,
              optionsBuilder: (value) => _fetchSuggestions(value.text),
              onSelected: (user) {
                if (user.username != null) {
                  _usernameCtrl.text = user.username!;
                }
              },
              fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                return TextFormField(
                  controller: controller,
                  focusNode: focusNode,
                  enabled: !_isSubmitting,
                  autofocus: true,
                  autocorrect: false,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    prefixText: '@',
                    helperText: 'Start typing to search users',
                  ),
                );
              },
              optionsViewBuilder: (context, onSelected, options) {
                return Align(
                  alignment: Alignment.topLeft,
                  child: Material(
                    elevation: 4,
                    borderRadius: BorderRadius.circular(8),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 200),
                      child: ListView.builder(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        itemCount: options.length,
                        itemBuilder: (context, index) {
                          final user = options.elementAt(index);
                          final username = user.username;

                          return ListTile(
                            dense: true,
                            leading: UserAvatar(
                              name: user.name,
                              imageUrl: user.avatarUrl,
                              radius: 20,
                            ),
                            title: Text(user.name),
                            subtitle: username != null ? Text('@$username') : null,
                            onTap: () => onSelected(user),
                          );
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _isSubmitting ? null : () => _submit(),
          child: _isSubmitting
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Add'),
        ),
      ],
    );
  }
}
