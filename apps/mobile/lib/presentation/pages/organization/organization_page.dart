import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/result.dart';
import '../../providers/organization_provider.dart';
import '../../providers/post_provider.dart';
import '../../widgets/common/shell_tab_app_bar.dart';

class OrganizationPage extends ConsumerWidget {
  const OrganizationPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final organizationAsync = ref.watch(currentOrganizationProvider);

    final hasOrganization = organizationAsync.maybeWhen(
      data: (organization) => organization != null,
      orElse: () => false,
    );

    return Scaffold(
      appBar: ShellTabAppBar(
        actions: [
          if (hasOrganization)
            IconButton(
              tooltip: 'New post',
              onPressed: () => _showCreatePostDialog(context, ref),
              icon: const Icon(Icons.add),
            ),
        ],
      ),
      body: organizationAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Unable to load organization: $error',
              textAlign: TextAlign.center,
            ),
          ),
        ),
        data: (organization) => organization == null
            ? const _CreateOrganizationPanel()
            : _OrganizationFeed(organizationName: organization.name),
      ),
    );
  }
}

class _CreateOrganizationPanel extends ConsumerStatefulWidget {
  const _CreateOrganizationPanel();

  @override
  ConsumerState<_CreateOrganizationPanel> createState() =>
      _CreateOrganizationPanelState();
}

class _CreateOrganizationPanelState
    extends ConsumerState<_CreateOrganizationPanel> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (!_formKey.currentState!.validate()) return;

    final result = await ref
        .read(organizationMutationsProvider.notifier)
        .createOrganization(_nameCtrl.text);

    if (!mounted) return;

    if (result is Err) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.failureOrNull?.message ?? 'Create failed')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Organization created')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isSaving = ref.watch(organizationMutationsProvider).isLoading;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        24,
        24,
        24,
        24,
      ),
      children: [
        Text(
          'Organization',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            color: AppTheme.text,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Create your organization to publish updates and use tenant features.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 24),
        DecoratedBox(
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Organization name',
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter a name'
                        : null,
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: isSaving ? null : _create,
                    child: isSaving
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Create organization'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _OrganizationFeed extends ConsumerWidget {
  const _OrganizationFeed({required this.organizationName});

  final String organizationName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postsAsync = ref.watch(postsProvider);

    return postsAsync.when(
      data: (posts) => RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(postsProvider);
          ref.invalidate(currentOrganizationProvider);
        },
        child: posts.isEmpty
            ? ListView(
                padding: const EdgeInsets.fromLTRB(
                  24,
                  24,
                  24,
                  24,
                ),
                children: [
                  Text(
                    organizationName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Center(
                    child: Text('No posts yet. Start the conversation.'),
                  ),
                ],
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                  16,
                  16,
                  16,
                  24,
                ),
                itemCount: posts.length + 1,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Text(
                      organizationName,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    );
                  }

                  final post = posts[index - 1];
                  return Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      title: Text(
                        post.title ??
                            post.author?.name ??
                            'Organization post',
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          post.body,
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.goNamed(
                        'organization.post',
                        pathParameters: {'id': post.id.toString()},
                      ),
                    ),
                  );
                },
              ),
      ),
      error: (error, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Unable to load organization feed: $error',
            textAlign: TextAlign.center,
          ),
        ),
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
    );
  }
}

Future<void> _showCreatePostDialog(BuildContext context, WidgetRef ref) async {
  final titleCtrl = TextEditingController();
  final bodyCtrl = TextEditingController();

  final shouldCreate = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('New Post'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: titleCtrl,
            decoration: const InputDecoration(labelText: 'Title (optional)'),
          ),
          TextField(
            controller: bodyCtrl,
            maxLines: 4,
            decoration: const InputDecoration(labelText: 'Body'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Post'),
        ),
      ],
    ),
  );

  if (shouldCreate != true || bodyCtrl.text.trim().isEmpty) return;

  final result = await ref
      .read(postMutationsProvider.notifier)
      .createPost(title: titleCtrl.text, body: bodyCtrl.text);
  if (!context.mounted) return;
  if (result.isError) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.failureOrNull?.message ?? 'Post failed')),
    );
  }
}
