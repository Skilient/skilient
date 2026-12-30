import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/ui/ui.dart';

/// The page every signing-up and signing-in screen is on: the logo, a title, what to do, the form, and the other way
/// in underneath (web's `AuthFrame`).
class AuthFrame extends StatelessWidget {
  const AuthFrame({super.key, required this.title, this.description, required this.child, this.footer});

  final String title;
  final Widget? description;
  final Widget child;
  final Widget? footer;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(leading: Navigator.canPop(context) ? const AuthBackButton() : null, automaticallyImplyLeading: false, centerTitle: true, title: const SkilientLogo()),
    body: SafeArea(
      top: false,
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(header: true, child: Text(title, style: context.skText.h1)),
                if (description != null) ...[
                  const SizedBox(height: 8),
                  DefaultTextStyle.merge(
                    style: context.skText.body.copyWith(color: context.sk.textSecondary),
                    child: description!,
                  ),
                ],
                const SizedBox(height: 24),
                child,
                if (footer != null) ...[const SizedBox(height: 20), footer!],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class AuthBackButton extends StatelessWidget {
  const AuthBackButton({super.key});

  @override
  Widget build(BuildContext context) => SkIconButton(icon: Ph.arrowLeft, label: 'Back', onPressed: () => Navigator.maybePop(context));
}

/// The logo as drawn, in the theme's version.
class SkilientLogo extends StatelessWidget {
  const SkilientLogo({super.key, this.height = 28});

  final double height;

  @override
  Widget build(BuildContext context) =>
      SvgPicture.asset('assets/brand/skilient-logo${Theme.of(context).brightness == Brightness.dark ? '-reversed' : ''}.svg', height: height, semanticsLabel: 'Skilient');
}

enum AlertTone { error, success, note }

/// A message about the whole form: an icon and words, never colour alone. Read out when it appears.
class AuthAlert extends StatelessWidget {
  const AuthAlert(this.message, {super.key, this.tone = AlertTone.error, this.actionLabel, this.onAction, this.reference});

  /// Says why something failed, with its reference when it is an outage.
  factory AuthAlert.failure(ApiFailure failure, {String? message, String? actionLabel, VoidCallback? onAction}) => AuthAlert(
    message ?? failure.message,
    actionLabel: actionLabel,
    onAction: onAction,
    reference: failure.kind == FailureKind.unavailable && failure.requestId.length >= 8 ? failure.requestId.substring(0, 8) : null,
  );

  final String message;
  final AlertTone tone;
  final String? actionLabel, reference;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final t = context.sk;
    final (IconData icon, Color ink, Color line) = switch (tone) {
      AlertTone.error => (Ph.warningCircle, t.textError, t.error),
      AlertTone.success => (Ph.checkCircle, t.success, t.success),
      AlertTone.note => (Ph.info, t.textSecondary, t.borderDefault),
    };
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: EdgeInsets.fromLTRB(12, 10, 12, actionLabel == null ? 10 : 0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(SkRadii.md),
          border: Border.all(color: line),
          color: t.surfaceHi,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(icon, size: 20, color: ink),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(message, style: context.skText.bodySm.copyWith(color: tone == AlertTone.error ? t.textError : t.textPrimary)),
                  if (reference != null) Text('Ref: $reference', style: context.skText.mono),
                  if (actionLabel != null) AuthLink(actionLabel!, onPressed: onAction, dense: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A link in the page: underlined, 48 dp to touch.
class AuthLink extends StatelessWidget {
  const AuthLink(this.label, {super.key, required this.onPressed, this.dense = false});

  final String label;
  final VoidCallback? onPressed;

  /// Lines up with the text above it instead of being centred.
  final bool dense;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      minimumSize: const Size(48, 48),
      padding: EdgeInsets.symmetric(horizontal: dense ? 0 : 12),
      alignment: dense ? Alignment.centerLeft : Alignment.center,
    ),
    child: Text(
      label,
      textAlign: dense ? TextAlign.start : TextAlign.center,
      style: context.skText.bodySm.copyWith(
        fontWeight: FontWeight.w600,
        color: onPressed == null ? context.sk.textDisabled : context.sk.textPrimary,
        decoration: onPressed == null ? null : TextDecoration.underline,
      ),
    ),
  );
}

/// "or" between two ways of doing the same thing.
class OrDivider extends StatelessWidget {
  const OrDivider(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(label, style: context.skText.bodySm),
        ),
        const Expanded(child: Divider()),
      ],
    ),
  );
}

/// Goes from one signed-out page to its counterpart ("Sign in" and "Sign up") without piling them up behind Back.
void swapPage(BuildContext context, String path) {
  if (context.canPop()) {
    context.pushReplacement(path);
    return;
  }
  // The first page of all: keep where the person was going, as the router reads it from here.
  final next = GoRouterState.of(context).uri.queryParameters['next'];
  context.go(Uri(path: path, queryParameters: next == null ? null : {'next': next}).toString());
}
