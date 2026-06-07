import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class OnboardingScaffold extends StatelessWidget {
  const OnboardingScaffold({
    required this.step,
    required this.totalSteps,
    required this.title,
    required this.child,
    required this.primaryLabel,
    required this.onPrimaryPressed,
    this.secondary,
    this.isPrimaryEnabled = true,
    this.isLoading = false,
    super.key,
  });

  final int step;
  final int totalSteps;
  final String title;
  final Widget child;
  final String primaryLabel;
  final VoidCallback? onPrimaryPressed;
  final Widget? secondary;
  final bool isPrimaryEnabled;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final canGoBack = context.canPop();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (canGoBack)
                        IconButton(
                          onPressed: () => context.pop(),
                          icon: const Icon(Icons.arrow_back),
                        )
                      else
                        const SizedBox(width: 48, height: 48),
                      Expanded(
                        child: Text(
                          '$step of $totalSteps',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      ),
                      const SizedBox(width: 48, height: 48),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: step / totalSteps),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 16),
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 28),
                        child,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (secondary != null) ...[
                          secondary!,
                          const SizedBox(height: 12),
                        ],
                        FilledButton(
                          onPressed: isPrimaryEnabled && !isLoading
                              ? onPrimaryPressed
                              : null,
                          child: isLoading
                              ? const SizedBox.square(
                                  dimension: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(primaryLabel),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
