import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/failures.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/pet.dart';
import '../../providers/pet_provider.dart';
import '../../widgets/common/shell_tab_app_bar.dart';

class PetsPage extends ConsumerWidget {
  const PetsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final petsAsync = ref.watch(petsProvider);

    return Scaffold(
      appBar: const ShellTabAppBar(),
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
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
            children: [
              const _SectionHeader(title: 'Pets'),
              const SizedBox(height: 14),
              _PetsSlider(pets: pets),
              const SizedBox(height: 28),
              _SectionHeader(
                title: 'Appointments',
                actionLabel: 'See all',
                onAction: () {},
              ),
              const SizedBox(height: 14),
              const _AppointmentsSlider(),
              const SizedBox(height: 28),
              _SectionHeader(
                title: 'Learn',
                actionLabel: 'More',
                onAction: () {},
              ),
              const SizedBox(height: 14),
              const _LearnSlider(),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            color: AppTheme.text,
          ),
        ),
        const Spacer(),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.primary,
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  actionLabel!,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primary,
                  ),
                ),
                const SizedBox(width: 2),
                const Icon(Icons.chevron_right_rounded, size: 20),
              ],
            ),
          ),
      ],
    );
  }
}

class _PetsSlider extends StatelessWidget {
  const _PetsSlider({required this.pets});

  final List<Pet> pets;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 210,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: pets.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          if (index == pets.length) {
            return _AddPetCard(
              onTap: () => context.pushNamed('pets.new'),
            );
          }

          final pet = pets[index];
          return _PetSliderCard(
            pet: pet,
            onTap: () => context.goNamed(
              'pets.edit',
              pathParameters: {'id': pet.id.toString()},
              extra: pet,
            ),
          );
        },
      ),
    );
  }
}

class _PetSliderCard extends StatelessWidget {
  const _PetSliderCard({
    required this.pet,
    required this.onTap,
  });

  final Pet pet;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final notificationCount = _petNotificationCount(pet);

    return SizedBox(
      width: 132,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: ColoredBox(
                        color: const Color(0xFFE8EDF2),
                        child: pet.photoUrl != null
                            ? Image.network(
                                pet.photoUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => _petPlaceholder(),
                              )
                            : _petPlaceholder(),
                      ),
                    ),
                  ),
                  if (notificationCount > 0)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: _NotificationBadge(count: notificationCount),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                pet.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.text,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _petBreedLabel(pet),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF9CA3AF),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _petAgeLabel(pet.dateOfBirth),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF9CA3AF),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _petPlaceholder() {
    return const Center(
      child: Icon(Icons.pets, size: 40, color: Color(0xFF9CA3AF)),
    );
  }
}

class _AddPetCard extends StatelessWidget {
  const _AddPetCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 132,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: onTap,
          child: Column(
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: const Color(0xFFD1D5DB),
                      width: 1.5,
                    ),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.add_rounded,
                      size: 36,
                      color: Color(0xFF9CA3AF),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Add pet',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF9CA3AF),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationBadge extends StatelessWidget {
  const _NotificationBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final label = count > 99 ? '99+' : '$count';

    return Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Color(0xFF3B82F6),
        shape: BoxShape.circle,
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w800,
          height: 1,
        ),
      ),
    );
  }
}

class _AppointmentsSlider extends StatelessWidget {
  const _AppointmentsSlider();

  static const _items = [
    _AppointmentCardData(
      title: 'Rabies vaccination',
      dateLabel: 'Mon 24 Jan',
      subtitle: 'Bella · Dr. Green',
      backgroundColor: Color(0xFF4A7FD4),
      icon: Icons.vaccines_outlined,
    ),
    _AppointmentCardData(
      title: 'Vet Appointment',
      dateLabel: 'Tue 25 Jan',
      subtitle: 'Bella',
      backgroundColor: Color(0xFFB8956A),
      icon: Icons.medical_services_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 148,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          return _AppointmentCard(data: _items[index]);
        },
      ),
    );
  }
}

class _AppointmentCardData {
  const _AppointmentCardData({
    required this.title,
    required this.dateLabel,
    required this.subtitle,
    required this.backgroundColor,
    required this.icon,
  });

  final String title;
  final String dateLabel;
  final String subtitle;
  final Color backgroundColor;
  final IconData icon;
}

class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard({required this.data});

  final _AppointmentCardData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: data.backgroundColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -4,
            bottom: -4,
            child: Icon(
              data.icon,
              size: 72,
              color: Colors.white.withValues(alpha: 0.18),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                data.dateLabel,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.92),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.25),
                    ),
                    child: const Icon(Icons.pets, color: Colors.white, size: 18),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      data.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LearnSlider extends StatelessWidget {
  const _LearnSlider();

  static const _items = [
    _LearnCardData(
      title: 'Flea treatment',
      subtitle: 'Prevention guide',
      colors: [Color(0xFF7DD3C0), Color(0xFF4A9E8E)],
      icon: Icons.bug_report_outlined,
    ),
    _LearnCardData(
      title: 'Healthy diet',
      subtitle: 'Nutrition basics',
      colors: [Color(0xFFF4C58B), Color(0xFFE89B4C)],
      icon: Icons.restaurant_outlined,
    ),
    _LearnCardData(
      title: 'Puppy care',
      subtitle: 'First year tips',
      colors: [Color(0xFFA8C5F0), Color(0xFF6B9BD1)],
      icon: Icons.pets_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 168,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          return _LearnCard(data: _items[index]);
        },
      ),
    );
  }
}

class _LearnCardData {
  const _LearnCardData({
    required this.title,
    required this.subtitle,
    required this.colors,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final List<Color> colors;
  final IconData icon;
}

class _LearnCard extends StatelessWidget {
  const _LearnCard({required this.data});

  final _LearnCardData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: data.colors,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(data.icon, color: Colors.white, size: 32),
          const Spacer(),
          Text(
            data.title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            data.subtitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

int _petNotificationCount(Pet pet) {
  // Placeholder until reminders/notifications are wired to pets.
  return 0;
}

String _petBreedLabel(Pet pet) {
  return pet.breed?.trim().isNotEmpty == true ? pet.breed! : pet.species;
}

String _petAgeLabel(String? dateOfBirth) {
  if (dateOfBirth == null || dateOfBirth.trim().isEmpty) return '—';

  final dob = DateTime.tryParse(dateOfBirth);
  if (dob == null) return '—';

  final now = DateTime.now();
  var months = (now.year - dob.year) * 12 + now.month - dob.month;
  if (now.day < dob.day) months -= 1;
  if (months < 0) return '—';

  if (months < 12) return '${months}mo';

  final years = months / 12;
  if (years >= 10 || years == years.roundToDouble()) {
    return '${years.round()}y';
  }

  return '${years.toStringAsFixed(1)}y';
}
