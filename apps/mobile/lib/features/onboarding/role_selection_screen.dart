import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/widgets/profile/persona_selector.dart';
import 'onboarding_provider.dart';
import 'onboarding_scaffold.dart';

class RoleSelectionScreen extends ConsumerWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);

    return OnboardingScaffold(
      step: 1,
      totalSteps: 5,
      title: 'What best describes you?',
      primaryLabel: 'Continue',
      isPrimaryEnabled: state.roles.isNotEmpty,
      onPrimaryPressed: () => context.pushNamed('onboarding.address'),
      child: PersonaSelector(
        selected: state.roles,
        onToggle: controller.toggleRole,
      ),
    );
  }
}
