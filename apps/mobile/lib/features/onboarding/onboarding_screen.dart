import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/mfa_screen.dart' show SignOutLink;
import 'package:skilient/features/auth/widgets/auth_frame.dart';
import 'package:skilient/features/onboarding/github_step.dart';
import 'package:skilient/features/onboarding/looking_for_step.dart';
import 'package:skilient/features/onboarding/onboarding_state.dart';
import 'package:skilient/features/onboarding/people_step.dart';
import 'package:skilient/features/onboarding/profile_step.dart';
import 'package:skilient/features/onboarding/skills_step.dart';
import 'package:skilient/features/onboarding/university_step.dart';

/// /onboarding/:step. The router only lets through the saved step and the ones before it.
class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key, required this.step});

  /// Web's slug (`onboardingSteps`).
  final String step;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onboarding = ref.watch(onboardingProvider);
    if (!onboarding.hasValue) {
      return Scaffold(
        appBar: AppBar(automaticallyImplyLeading: false, centerTitle: true, title: const SkilientLogo(height: 24)),
        body: SafeArea(
          top: false,
          child: SkAsync(value: onboarding, loading: (_) => const _Skeleton(), builder: (_, _) => const SizedBox.shrink(), onRetry: () => ref.invalidate(onboardingProvider)),
        ),
        bottomNavigationBar: onboarding.hasError
            ? const SafeArea(
                child: Padding(padding: EdgeInsets.all(12), child: SignOutLink()),
              )
            : null,
      );
    }
    final data = onboarding.requireValue;
    return KeyedSubtree(
      key: ValueKey(step),
      child: switch (step) {
        'profile' => ProfileStep(data: data),
        'github' => const GithubStep(),
        'skills' => const SkillsStep(),
        'looking-for' => LookingForStep(data: data),
        'people' => PeopleStep(data: data),
        _ => UniversityStep(data: data),
      },
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.fromLTRB(20, 8, 20, 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkSkeleton(width: 180),
        SizedBox(height: 12),
        SkSkeleton(height: 6),
        SizedBox(height: 28),
        SkSkeleton(width: 260, height: 30),
        SizedBox(height: 14),
        SkSkeleton(),
        SizedBox(height: 32),
        SkSkeleton(height: 52, radius: SkRadii.md),
        SizedBox(height: 24),
        SkSkeleton(height: 52, radius: SkRadii.md),
        SizedBox(height: 24),
        SkSkeleton(height: 52, radius: SkRadii.md),
      ],
    ),
  );
}
