import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/result.dart';
import '../../providers/chat_provider.dart';

class NewConversationPage extends ConsumerStatefulWidget {
  const NewConversationPage({super.key});

  @override
  ConsumerState<NewConversationPage> createState() =>
      _NewConversationPageState();
}

class _NewConversationPageState extends ConsumerState<NewConversationPage> {
  final _formKey = GlobalKey<FormState>();
  final _participantCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();

  @override
  void dispose() {
    _participantCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final participants = _participantCtrl.text
        .split(',')
        .map((value) => int.tryParse(value.trim()))
        .whereType<int>()
        .toList();
    final result = await ref
        .read(chatMutationsProvider.notifier)
        .createConversation(
          participantUserIds: participants,
          initialMessage: _messageCtrl.text,
        );

    if (!mounted) return;
    if (result case Success(:final data)) {
      context.goNamed(
        'chat.detail',
        pathParameters: {'id': data.id.toString()},
      );
    } else if (result case Err(:final failure)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(failure.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = ref.watch(chatMutationsProvider).isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('New Conversation')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _participantCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Participant user IDs',
                helperText: 'Comma-separated IDs, e.g. 2, 3',
              ),
              validator: (value) {
                final ids = value
                    ?.split(',')
                    .map((item) => int.tryParse(item.trim()))
                    .whereType<int>()
                    .toList();
                return ids == null || ids.isEmpty
                    ? 'Enter at least one participant user ID'
                    : null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _messageCtrl,
              minLines: 3,
              maxLines: 5,
              decoration: const InputDecoration(labelText: 'Initial message'),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: isSaving ? null : _submit,
              child: isSaving
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Create Conversation'),
            ),
          ],
        ),
      ),
    );
  }
}
