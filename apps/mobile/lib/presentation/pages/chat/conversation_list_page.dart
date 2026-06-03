import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/chat_provider.dart';

class ConversationListPage extends ConsumerWidget {
  const ConversationListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conversationsAsync = ref.watch(conversationsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Chat')),
      body: conversationsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            Center(child: Text('Unable to load chats: $error')),
        data: (conversations) => RefreshIndicator(
          onRefresh: () async => ref.invalidate(conversationsProvider),
          child: conversations.isEmpty
              ? ListView(
                  children: const [
                    SizedBox(height: 160),
                    Center(child: Text('No conversations yet.')),
                  ],
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: conversations.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final conversation = conversations[index];
                    final title = conversation.participants.isEmpty
                        ? 'Conversation #${conversation.id}'
                        : conversation.participants
                              .map((user) => user.name)
                              .join(', ');
                    return Card(
                      child: ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.chat)),
                        title: Text(title),
                        subtitle: Text(
                          conversation.latestMessage?.body ?? 'No messages yet',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: () => context.goNamed(
                          'chat.detail',
                          pathParameters: {'id': conversation.id.toString()},
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'chat-new-conversation',
        onPressed: () => context.goNamed('chat.new'),
        child: const Icon(Icons.add),
      ),
    );
  }
}
