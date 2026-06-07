import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/pet.dart';
import '../../../domain/entities/user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/pet_provider.dart';
import '../../widgets/common/floating_pill_nav_bar.dart';
import '../../widgets/common/shell_tab_app_bar.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  int? _selectedPetId;

  Pet? _resolveSelectedPet(List<Pet> pets) {
    if (pets.isEmpty) return null;
    if (_selectedPetId != null) {
      return pets.where((pet) => pet.id == _selectedPetId).firstOrNull ??
          pets.first;
    }
    return pets.first;
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(authProvider);
    final petsAsync = ref.watch(petsProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: const ShellTabAppBar(),
      body: userAsync.when(
        skipLoadingOnReload: true,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (user) {
          if (user == null) {
            return const Center(child: Text('Welcome to PetHaven'));
          }

          return petsAsync.when(
            skipLoadingOnReload: true,
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) =>
                Center(child: Text('Unable to load pets: $error')),
            data: (pets) {
              final selectedPet = _resolveSelectedPet(pets);
              final hasPets = pets.isNotEmpty;

              return RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(petsProvider);
                  ref.invalidate(authProvider);
                },
                child: ListView(
                  primary: false,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    20,
                    8,
                    20,
                    FloatingPillNavBar.scrollBottomPadding,
                  ),
                  children: [
                    _HomeHeader(user: user, selectedPet: selectedPet),
                    const SizedBox(height: 24),
                    _PetSwitcher(
                      pets: pets,
                      selectedPetId: selectedPet?.id,
                      onPetSelected: (petId) =>
                          setState(() => _selectedPetId = petId),
                    ),
                    if (hasPets) ...[
                      const SizedBox(height: 28),
                      _HomeRemindersSection(petName: selectedPet!.name),
                      const SizedBox(height: 28),
                      _HealthSummarySection(petName: selectedPet.name),
                      const SizedBox(height: 28),
                      const _QuickActionsSection(),
                      const SizedBox(height: 28),
                      _RecentTimelineSection(petName: selectedPet.name),
                    ],
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _HomeSectionTitle extends StatelessWidget {
  const _HomeSectionTitle({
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
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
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
            child: Text(
              actionLabel!,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppTheme.primary,
              ),
            ),
          ),
      ],
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.user, required this.selectedPet});

  final User user;
  final Pet? selectedPet;

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final now = DateTime.now();
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final today =
        '${weekdays[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}';

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${_greeting()}, ${user.name.split(' ').first}',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppTheme.text,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              today,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (selectedPet != null) ...[
              const SizedBox(height: 12),
              Text(
                'Caring for ${selectedPet!.name}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PetSwitcher extends StatelessWidget {
  const _PetSwitcher({
    required this.pets,
    required this.selectedPetId,
    required this.onPetSelected,
  });

  final List<Pet> pets;
  final int? selectedPetId;
  final ValueChanged<int> onPetSelected;

  static const double _tileSize = 72;
  static const double _radius = 14;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _HomeSectionTitle(title: 'Pet Switcher'),
        const SizedBox(height: 14),
        if (pets.isEmpty)
          DecoratedBox(
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Add your first pet to personalize your home feed.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.tonal(
                    onPressed: () => context.pushNamed('pets.new'),
                    child: const Text('Add pet'),
                  ),
                ],
              ),
            ),
          )
        else
          SizedBox(
            height: _tileSize + 34,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              primary: false,
              itemCount: pets.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final pet = pets[index];
                final isSelected = pet.id == selectedPetId;

                return SizedBox(
                  width: _tileSize + 8,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(_radius),
                    onTap: () => onPetSelected(pet.id),
                    child: Column(
                      children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(_radius + 2),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.primary
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(_radius),
                          child: SizedBox(
                            width: _tileSize,
                            height: _tileSize,
                            child: ColoredBox(
                              color: colorScheme.secondaryContainer,
                              child: pet.photoUrl != null
                                  ? Image.network(
                                      pet.photoUrl!,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => Icon(
                                        Icons.pets,
                                        color:
                                            colorScheme.onSecondaryContainer,
                                      ),
                                    )
                                  : Icon(
                                      Icons.pets,
                                      color: colorScheme.onSecondaryContainer,
                                    ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: _tileSize + 8,
                        child: Text(
                          pet.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: isSelected
                                ? AppTheme.primary
                                : colorScheme.onSurfaceVariant,
                            fontWeight: isSelected
                                ? FontWeight.w800
                                : FontWeight.w600,
                          ),
                        ),
                      ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _HomeRemindersSection extends StatelessWidget {
  const _HomeRemindersSection({this.petName});

  final String? petName;

  static const _items = [
    _ReminderData(
      title: 'Rabies vaccination',
      dueLabel: 'Due in 3 days',
      icon: Icons.vaccines_outlined,
      color: Color(0xFF4A7FD4),
    ),
    _ReminderData(
      title: 'Deworming',
      dueLabel: 'Due tomorrow',
      icon: Icons.medication_outlined,
      color: Color(0xFFE89B4C),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _HomeSectionTitle(
          title: 'Reminders',
          actionLabel: 'See all',
          onAction: () {},
        ),
        const SizedBox(height: 14),
        ..._items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _ReminderCard(
              data: item,
              petName: petName,
            ),
          ),
        ),
      ],
    );
  }
}

class _ReminderData {
  const _ReminderData({
    required this.title,
    required this.dueLabel,
    required this.icon,
    required this.color,
  });

  final String title;
  final String dueLabel;
  final IconData icon;
  final Color color;
}

class _ReminderCard extends StatelessWidget {
  const _ReminderCard({required this.data, this.petName});

  final _ReminderData data;
  final String? petName;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: data.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: data.color.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(data.icon, color: data.color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    petName == null ? data.dueLabel : '${data.dueLabel} · $petName',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _HealthSummarySection extends StatelessWidget {
  const _HealthSummarySection({this.petName});

  final String? petName;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _HomeSectionTitle(title: 'Health Summary'),
        const SizedBox(height: 14),
        DecoratedBox(
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.primary.withValues(alpha: 0.12),
                  ),
                  child: const Center(
                    child: Text(
                      '82',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        petName == null ? 'Health score' : '${petName!} health score',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _HealthStatRow(
                        label: 'Vaccinations',
                        value: 'Up to date',
                      ),
                      const SizedBox(height: 4),
                      const _HealthStatRow(
                        label: 'Weight trend',
                        value: 'Stable',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HealthStatRow extends StatelessWidget {
  const _HealthStatRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.primary,
          ),
        ),
      ],
    );
  }
}

class _QuickActionsSection extends StatelessWidget {
  const _QuickActionsSection();

  static const _actions = [
    _QuickActionData(Icons.monitor_weight_outlined, 'Log weight'),
    _QuickActionData(Icons.note_add_outlined, 'Add note'),
    _QuickActionData(Icons.medical_services_outlined, 'Book vet'),
    _QuickActionData(Icons.photo_camera_outlined, 'Photos'),
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _HomeSectionTitle(title: 'Quick Actions'),
        const SizedBox(height: 14),
        Column(
          children: [
            for (final row in [0, 1]) ...[
              if (row > 0) const SizedBox(height: 10),
              Row(
                children: [
                  for (final col in [0, 1]) ...[
                    if (col > 0) const SizedBox(width: 10),
                    Expanded(
                      child: _QuickActionTile(
                        action: _actions[(row * 2) + col],
                        color: colorScheme.surfaceContainerLow,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({required this.action, required this.color});

  final _QuickActionData action;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          child: Row(
            children: [
              Icon(action.icon, color: AppTheme.primary, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  action.label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionData {
  const _QuickActionData(this.icon, this.label);

  final IconData icon;
  final String label;
}

class _RecentTimelineSection extends StatelessWidget {
  const _RecentTimelineSection({this.petName});

  final String? petName;

  static const _events = [
    _TimelineEventData(
      title: 'Vet checkup completed',
      subtitle: 'Annual wellness exam',
      timeLabel: '2 days ago',
      icon: Icons.medical_services_outlined,
    ),
    _TimelineEventData(
      title: 'Weight logged',
      subtitle: '12.4 kg recorded',
      timeLabel: '4 days ago',
      icon: Icons.monitor_weight_outlined,
    ),
    _TimelineEventData(
      title: 'Grooming appointment',
      subtitle: 'Full bath and nail trim',
      timeLabel: '1 week ago',
      icon: Icons.content_cut_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _HomeSectionTitle(
          title: 'Recent Timeline',
          actionLabel: 'View all',
          onAction: () {},
        ),
        const SizedBox(height: 14),
        DecoratedBox(
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Column(
              children: [
                for (final entry in _events.indexed) ...[
                  _TimelineEventTile(
                    data: entry.$2,
                    petName: petName,
                  ),
                  if (entry.$1 < _events.length - 1)
                    Divider(
                      height: 1,
                      color: colorScheme.outlineVariant.withValues(alpha: 0.5),
                    ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TimelineEventData {
  const _TimelineEventData({
    required this.title,
    required this.subtitle,
    required this.timeLabel,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final String timeLabel;
  final IconData icon;
}

class _TimelineEventTile extends StatelessWidget {
  const _TimelineEventTile({required this.data, this.petName});

  final _TimelineEventData data;
  final String? petName;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(data.icon, color: AppTheme.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  petName == null
                      ? data.subtitle
                      : '${data.subtitle} · $petName',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Text(
            data.timeLabel,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
