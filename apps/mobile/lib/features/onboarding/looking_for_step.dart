import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/widgets/auth_fields.dart';
import 'package:skilient/features/onboarding/onboarding_options.dart';
import 'package:skilient/features/onboarding/onboarding_state.dart';
import 'package:skilient/features/onboarding/widgets/wizard_frame.dart';
import 'package:skilient/gen/skilient/people/v1/people.pb.dart' show SaveLookingForStepRequest;
import 'package:skilient/providers.dart';

/// Step 5: what the student is open to. The recruiter switch shows only while the recruiter portal is open; the saved
/// choice goes along unchanged when it is not.
class LookingForStep extends ConsumerStatefulWidget {
  const LookingForStep({super.key, required this.data});

  final OnboardingData data;

  @override
  ConsumerState<LookingForStep> createState() => _LookingForStepState();
}

class _LookingForStepState extends ConsumerState<LookingForStep> with Submits, SavesStep {
  Future<void> _save() {
    final people = ref.read(apiClientProvider).people;
    final form = widget.data.form;
    final action = UserAction();
    return saveStep(
      5,
      () => people.saveLookingForStep(
        // In the options' order, whatever order they were ticked in.
        SaveLookingForStepRequest(lookingFor: lookingForOptions.keys.where(form.lookingFor.contains), recruiterVisible: form.recruiterVisible),
        headers: action.headers,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final form = widget.data.form;
    final onboarding = ref.read(onboardingProvider.notifier);
    return WizardFrame(
      step: 5,
      title: 'Get matched to what you want',
      why: 'Drives the openings you see first.',
      problem: problem,
      busy: busy,
      actions: [SkButton(label: 'Continue', expand: true, loading: busy, onPressed: _save)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text("I'm looking for", style: context.skText.h4)),
          const SizedBox(height: 8),
          for (final MapEntry(key: value, value: label) in lookingForOptions.entries)
            TickRow(
              label: label,
              value: form.lookingFor.contains(value),
              onChanged: (on) => onboarding.edit((f) => f.copyWith(lookingFor: on ? {...f.lookingFor, value} : ({...f.lookingFor}..remove(value)))),
            ),
          if (ref.watch(appConfigProvider)?.recruiterPortal ?? false) ...[
            const SizedBox(height: 16),
            SkCard(
              padding: EdgeInsets.zero,
              child: SkSwitchRow(
                title: 'Let recruiters find me',
                subtitle: 'Verified recruiters can see your verified skills and contact you with a reason. You can turn this off any time.',
                value: form.recruiterVisible,
                onChanged: (on) => onboarding.edit((f) => f.copyWith(recruiterVisible: on)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
