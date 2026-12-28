import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/gate/gate.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/widgets/auth_fields.dart';
import 'package:skilient/features/auth/widgets/auth_frame.dart';
import 'package:skilient/providers.dart';

/// "about 3 min left", counting the step you are on: a minute each, so it goes down evenly.
String minutesLeft(int step) => 'about ${(onboardingSteps.length + 1 - step).clamp(1, onboardingSteps.length)} min left';

/// One step on one screen (web's `WizardFrame`): how far along, what the step gives, its fields, and the button that
/// saves it, which stays in reach above the keyboard. Back always works.
class WizardFrame extends ConsumerWidget {
  const WizardFrame({super.key, required this.step, required this.title, required this.why, required this.child, required this.actions, this.problem, this.busy = false});

  /// From 1.
  final int step;
  final String title, why;
  final Widget child;
  final List<Widget> actions;

  /// What went wrong with the last save, shown beside the button that tries again.
  final Object? problem;
  final bool busy;

  void _back(BuildContext context) => context.go('/onboarding/${onboardingSteps[step - 2]}');

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final auth = ref.read(authRepositoryProvider);
    final sure = await confirmSk(context, title: 'Sign out?', message: 'Your finished steps are saved. Sign in again to carry on.', confirmLabel: 'Sign out');
    if (sure) await auth.signOut();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.sk;
    final text = context.skText;
    final total = onboardingSteps.length;
    return PopScope(
      canPop: step == 1,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && !busy) _back(context);
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          centerTitle: true,
          leading: step > 1 ? SkIconButton(icon: Ph.arrowLeft, label: 'Back', onPressed: busy ? null : () => _back(context)) : null,
          title: const SkilientLogo(height: 24),
          actions: [SkIconButton(icon: Ph.signOut, label: 'Sign out', onPressed: busy ? null : () => _signOut(context, ref))],
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Step $step of $total · ${minutesLeft(step)}', style: text.bodySm),
                      const SizedBox(height: 8),
                      ExcludeSemantics(
                        child: Row(
                          children: [
                            for (var i = 1; i <= total; i++) ...[
                              if (i > 1) const SizedBox(width: 6),
                              Expanded(
                                child: Container(
                                  height: 6,
                                  decoration: BoxDecoration(color: i <= step ? t.accentFill : t.borderDefault, borderRadius: BorderRadius.circular(3)),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Semantics(header: true, child: Text(title, style: text.h1)),
                      const SizedBox(height: 8),
                      Text(why, style: text.body.copyWith(color: t.textSecondary)),
                      const SizedBox(height: 24),
                      child,
                    ],
                  ),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: t.bgElevated,
                  border: Border(top: BorderSide(color: t.borderDefault)),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (problem != null) ...[AuthAlert.failure(ApiFailure.from(problem!)), const SizedBox(height: 12)],
                      ...actions,
                    ],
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

/// Saving a step and going on to the next.
mixin SavesStep<W extends ConsumerStatefulWidget> on Submits<W> {
  static const _slow = ApiFailure(kind: FailureKind.unavailable, message: "That's saved, but the next step is taking a moment to open. Press the button again.");

  /// Runs [save] for step [step] (from 1), then opens the next one once the new token allows it (`refreshGate` waits for
  /// the gate to move, and the button shows progress until then). False when it
  /// didn't work: [problem] says why, unless [explain] put it beside a field and returned true.
  Future<bool> saveStep(int step, Future<void> Function() save, {bool Function(ApiFailure failure)? explain}) async {
    final auth = ref.read(authRepositoryProvider);
    bool nextIsOpen() {
      final stage = ref.read(stageProvider);
      return stage.kind != StageKind.onboarding || onboardingSteps.indexOf(stage.onboardingStep ?? '') >= step;
    }

    final moved = await submit(() async {
      try {
        await save();
      } catch (error) {
        // Finished already, on the website say: nothing to save, and the new token opens Home.
        if (ApiFailure.from(error).reason != 'already_onboarded') rethrow;
        return auth.refreshGate();
      }
      // A step they came back to moves nothing: waiting for the gate would only hold them up.
      if (nextIsOpen()) return;
      await auth.refreshGate();
      if (!nextIsOpen()) throw _slow;
    });
    if (moved && mounted && ref.read(stageProvider).kind == StageKind.onboarding) context.go('/onboarding/${onboardingSteps[step]}');
    if (!moved && mounted && problem != null && (explain?.call(ApiFailure.from(problem!)) ?? false)) setState(() => problem = null);
    return moved;
  }
}
