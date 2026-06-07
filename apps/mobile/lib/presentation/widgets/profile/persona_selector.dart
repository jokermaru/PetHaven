import 'package:flutter/material.dart';

import '../../../domain/entities/user_persona.dart';

class PersonaSelector extends StatelessWidget {
  const PersonaSelector({
    required this.selected,
    required this.onToggle,
    super.key,
  });

  final Set<UserPersona> selected;
  final ValueChanged<UserPersona> onToggle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: UserPersona.values.map((persona) {
        final isSelected = selected.contains(persona);
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _PersonaCard(
            persona: persona,
            selected: isSelected,
            onTap: () => onToggle(persona),
          ),
        );
      }).toList(),
    );
  }
}

class PersonaBadges extends StatelessWidget {
  const PersonaBadges({required this.personas, super.key});

  final Set<UserPersona> personas;

  @override
  Widget build(BuildContext context) {
    if (personas.isEmpty) return const SizedBox.shrink();

    final colorScheme = Theme.of(context).colorScheme;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: personas.map((persona) {
        return Chip(
          label: Text(persona.label),
          labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: colorScheme.onSecondaryContainer,
            fontWeight: FontWeight.w600,
          ),
          backgroundColor: colorScheme.secondaryContainer,
          side: BorderSide.none,
          padding: const EdgeInsets.symmetric(horizontal: 4),
        );
      }).toList(),
    );
  }
}

class _PersonaCard extends StatelessWidget {
  const _PersonaCard({
    required this.persona,
    required this.selected,
    required this.onTap,
  });

  final UserPersona persona;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      color: selected
          ? colorScheme.primaryContainer
          : colorScheme.surfaceContainerLow,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Icon(
                selected ? Icons.check_circle : Icons.circle_outlined,
                color: selected ? colorScheme.primary : colorScheme.outline,
              ),
              const SizedBox(width: 14),
              Text(
                persona.label,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
