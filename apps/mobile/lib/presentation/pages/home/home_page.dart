import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/errors/failures.dart';
import '../../providers/pet_provider.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final petsAsync = ref.watch(petsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Pets')),
      body: petsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) {
          if (e is AuthFailure) {
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => context.goNamed('login'),
            );
            return const Center(child: CircularProgressIndicator());
          }
          final message = e is Failure ? e.message : e.toString();
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      message,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.tonal(
                      onPressed: () => ref.invalidate(petsProvider),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
        data: (pets) => RefreshIndicator(
          onRefresh: () async => ref.invalidate(petsProvider),
          child: pets.isEmpty
              ? ListView(
                  children: const [
                    SizedBox(height: 160),
                    Center(child: Text('No pets yet. Add your first pet!')),
                  ],
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: pets.length,
                  separatorBuilder: (_, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final pet = pets[index];
                    final details = [
                      pet.species,
                      if (pet.breed != null) pet.breed!,
                      pet.sex,
                    ].join(' • ');

                    return Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        onTap: () => context.goNamed(
                          'pets.edit',
                          pathParameters: {'id': pet.id.toString()},
                          extra: pet,
                        ),
                        leading: CircleAvatar(
                          radius: 28,
                          backgroundImage: pet.photoUrl != null
                              ? NetworkImage(pet.photoUrl!)
                              : null,
                          child: pet.photoUrl == null
                              ? const Icon(Icons.pets)
                              : null,
                        ),
                        title: Text(
                          pet.name,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(details),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'home-add-pet',
        onPressed: () => context.goNamed('pets.new'),
        child: const Icon(Icons.add),
      ),
    );
  }
}
