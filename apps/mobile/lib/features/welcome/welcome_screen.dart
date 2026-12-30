import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/auth_state.dart';
import 'package:skilient/features/auth/widgets/agreement_text.dart';
import 'package:skilient/features/auth/widgets/auth_fields.dart';
import 'package:skilient/features/auth/widgets/auth_frame.dart';
import 'package:skilient/features/welcome/welcome_seen.dart';
import 'package:skilient/providers.dart';

/// One page of the pitch: a rendered object, a headline, what it means and the kind of proof behind it.
typedef _Page = ({List<String> objects, String headline, String body, String proof});

/// The copy is the website's (apps/web/content/marketing.ts: `tiers`, `verifiedCv`, `theRecord` and the "for every
/// student" list), shortened where a phone needs it. Only what is live is promised.
const _pitch = <_Page>[
  (
    objects: ['commit'],
    headline: "Skills you've proven, not skills you've typed.",
    body: 'Connect GitHub and your commits and merged pull requests level each skill. Teammates confirm the rest.',
    proof: 'GitHub · teammates',
  ),
  (
    objects: ['letter'],
    headline: 'A CV anyone can check.',
    body: 'Every Skilient CV is signed. Anyone enters its code at skilient.com/verify and sees exactly what was verified, and when.',
    proof: 'Signed · QR + 10-character code',
  ),
  (
    objects: ['rosette'],
    headline: 'Your society work is signed too.',
    body: 'Every society event you attend, office you hold and result you place, signed by the society through Skilient.',
    proof: 'Verified societies · a code per entry',
  ),
  (
    objects: ['campus', 'ticket'],
    headline: 'Your campus, in one place.',
    body: 'A university feed, chat with friends and teammates, events and the people in your batch.',
    proof: 'Feed · chat · events',
  ),
];

/// /welcome: four pages of what Skilient is, then the ways in. Shown once: after that a signed-out person starts on
/// the last page, and can still swipe back.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Someone whose session was ended for them is not here for the pitch: the last page says why.
    final ended = ref.watch(sessionEndedNoticeProvider) != null;
    return switch (ref.watch(welcomeSeenProvider)) {
      AsyncData(value: final seen) => _Pages(startAtEnd: seen || ended),
      // A few milliseconds: nothing rather than a flash of the wrong page.
      _ => const Scaffold(),
    };
  }
}

class _Pages extends ConsumerStatefulWidget {
  const _Pages({required this.startAtEnd});

  final bool startAtEnd;

  @override
  ConsumerState<_Pages> createState() => _PagesState();
}

class _PagesState extends ConsumerState<_Pages> {
  static final _last = _pitch.length;

  late int _page = widget.startAtEnd ? _last : 0;
  late final _pages = PageController(initialPage: _page);

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _show(int page) {
    if (context.reducedMotion || (page - _page).abs() > 1) {
      _pages.jumpToPage(page);
    } else {
      unawaited(_pages.animateToPage(page, duration: SkDurations.slow, curve: Curves.easeOutCubic));
    }
  }

  void _changed(int page) {
    setState(() => _page = page);
    if (page == _last) unawaited(ref.read(welcomeSeenProvider.notifier).save());
  }

  @override
  Widget build(BuildContext context) {
    final ending = _page == _last;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 56,
              child: Row(
                children: [
                  const SizedBox(width: 20),
                  const SkilientLogo(height: 26),
                  const Spacer(),
                  if (!ending) SkButton(label: 'Skip', variant: SkButtonVariant.ghost, onPressed: () => _show(_last)),
                  const SizedBox(width: 4),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: _changed,
                children: [
                  for (final (i, page) in _pitch.indexed) _PitchPage(page: page, index: i, pages: _pages),
                  const _WaysIn(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Row(
                children: [
                  // As tall as the button beside it, so the dots stay put when that goes.
                  const SizedBox(height: 48),
                  Expanded(
                    child: Align(
                      alignment: ending ? Alignment.center : Alignment.centerLeft,
                      child: _Dots(count: _last + 1, current: _page),
                    ),
                  ),
                  if (!ending) SkButton(label: 'Next', onPressed: () => _show(_page + 1)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.current});

  final int count, current;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Page ${current + 1} of $count',
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: context.reducedMotion ? Duration.zero : SkDurations.base,
            margin: const EdgeInsets.only(right: 6),
            width: i == current ? 22 : 8,
            height: 8,
            decoration: BoxDecoration(color: i == current ? context.sk.accentFill : context.sk.borderStrong, borderRadius: BorderRadius.circular(4)),
          ),
      ],
    ),
  );
}

class _PitchPage extends StatelessWidget {
  const _PitchPage({required this.page, required this.index, required this.pages});

  final _Page page;
  final int index;
  final PageController pages;

  @override
  Widget build(BuildContext context) {
    final text = context.skText;
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: _Drift(
                  pages: pages,
                  index: index,
                  child: SizedBox(height: box.maxHeight * 0.4, width: double.infinity, child: _Objects(page.objects)),
                ),
              ),
              const SizedBox(height: 28),
              Semantics(header: true, child: Text(page.headline, style: text.display.copyWith(fontSize: 36))),
              const SizedBox(height: 14),
              Text(page.body, style: text.body.copyWith(fontSize: 17, color: context.sk.textSecondary)),
              const SizedBox(height: 18),
              Text(page.proof, style: text.mono),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

/// One object, or a second one laid over the lower corner of the first.
class _Objects extends StatelessWidget {
  const _Objects(this.names);

  final List<String> names;

  @override
  Widget build(BuildContext context) {
    Widget object(String name) => Image.asset('assets/objects/$name.webp', fit: BoxFit.contain);
    if (names.length == 1) return Padding(padding: const EdgeInsets.all(12), child: object(names.single));
    return Stack(
      children: [
        Positioned.fill(bottom: 24, child: object(names.first)),
        Align(
          alignment: const Alignment(0.9, 1),
          child: FractionallySizedBox(widthFactor: 0.45, child: object(names[1])),
        ),
      ],
    );
  }
}

/// Moves the object a little slower than its page, and lets it settle in when the pitch opens.
class _Drift extends StatelessWidget {
  const _Drift({required this.pages, required this.index, required this.child});

  final PageController pages;
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (context.reducedMotion) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      child: child,
      builder: (context, settled, child) => AnimatedBuilder(
        animation: pages,
        child: child,
        builder: (context, child) {
          final away = pages.position.haveDimensions ? (pages.page ?? index.toDouble()) - index : 0.0;
          return Opacity(
            opacity: (settled * (1 - away.abs() * 0.6)).clamp(0.0, 1.0),
            child: Transform.translate(offset: Offset(away * 90, 18 * (1 - settled)), child: child),
          );
        },
      ),
    );
  }
}

/// The last page: Google, the university email, or an account they already have.
class _WaysIn extends ConsumerStatefulWidget {
  const _WaysIn();

  @override
  ConsumerState<_WaysIn> createState() => _WaysInState();
}

class _WaysInState extends ConsumerState<_WaysIn> with Submits {
  static const _pictureFrom = 580.0;

  bool _agreed = false;

  /// Without the tick too: someone who has an account needs none, and a new one is asked on the agreement's own page.
  Future<void> _google() => submit(() => ref.read(authRepositoryProvider).signInWithGoogle(acceptAgreement: _agreed));

  @override
  Widget build(BuildContext context) {
    final text = context.skText;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final notice = ref.watch(sessionEndedNoticeProvider);
    final google = ref.watch(authRepositoryProvider).googleAvailable;
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // On a short screen the picture gives way, so that every way in shows without scrolling.
              if (box.maxHeight >= _pictureFrom) ...[
                ExcludeSemantics(
                  // The picture's shadow runs off its edges: fade it out.
                  child: ShaderMask(
                    blendMode: BlendMode.dstIn,
                    shaderCallback: const LinearGradient(begin: Alignment(0.94, 0), end: Alignment.centerRight, colors: [Colors.white, Colors.transparent]).createShader,
                    child: ShaderMask(
                      blendMode: BlendMode.dstIn,
                      shaderCallback: const LinearGradient(begin: Alignment(0, 0.7), end: Alignment.bottomCenter, colors: [Colors.white, Colors.transparent]).createShader,
                      child: Image.asset('assets/objects/terraces-${dark ? 'dark' : 'light'}.webp', fit: BoxFit.contain, cacheWidth: 1080),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
              Semantics(header: true, child: Text("Prove it.\nDon't claim it.", style: text.display.copyWith(fontSize: 36))),
              const SizedBox(height: 10),
              Text('Join with your university email.', style: text.body.copyWith(fontSize: 17, color: context.sk.textSecondary)),
              const SizedBox(height: 20),
              if (problem != null) ...[
                AuthAlert.failure(ApiFailure.from(problem!)),
                const SizedBox(height: 16),
              ] else if (notice != null) ...[
                AuthAlert(notice),
                const SizedBox(height: 16),
              ],
              if (google) ...[
                SkButton(label: 'Continue with Google', icon: Ph.googleLogo, variant: SkButtonVariant.secondary, expand: true, loading: busy, onPressed: _google),
                const SizedBox(height: 4),
                AgreementTick(value: _agreed, label: 'New here? I agree to the $agreementName.', onChanged: busy ? null : (on) => setState(() => _agreed = on)),
                const SizedBox(height: 8),
              ],
              SkButton(label: 'Sign up with your university email', expand: true, onPressed: busy ? null : () => context.push('/signup')),
              const SizedBox(height: 4),
              AuthLink('I have an account', onPressed: busy ? null : () => context.push('/signin')),
            ],
          ),
        ),
      ),
    );
  }
}
