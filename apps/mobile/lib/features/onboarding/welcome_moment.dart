import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/onboarding/claim_card.dart';
import 'package:skilient/features/onboarding/onboarding_state.dart';
import 'package:skilient/features/onboarding/widgets/clouds.dart';
import 'package:skilient/providers.dart';

/// How long the film runs before everything is in place (web's `FILM_MS`), in seconds.
const _filmSeconds = 6.2;

/// /onboarding/done: the clouds part, the mark assembles, and the name, what this place is and the way in arrive in
/// turn (web's `WelcomeScene`, with the same times). A tap skips it; with less motion it starts at its end.
class WelcomeMoment extends ConsumerStatefulWidget {
  const WelcomeMoment({super.key});

  @override
  ConsumerState<WelcomeMoment> createState() => _WelcomeMomentState();
}

class _WelcomeMomentState extends ConsumerState<WelcomeMoment> with SingleTickerProviderStateMixin {
  late final _film = AnimationController(vsync: this, upperBound: _filmSeconds, duration: const Duration(milliseconds: 6200));
  bool _started = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _film.addStatusListener((status) {
      if (status.isCompleted) setState(() => _done = true);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reducedMotion) {
      _started = _done = true;
      _film.value = _filmSeconds;
    } else if (!_started) {
      _started = true;
      _film.forward();
    }
  }

  @override
  void dispose() {
    _film.dispose();
    super.dispose();
  }

  void _skip() {
    if (!_done) _film.value = _filmSeconds;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sk;
    final text = context.skText;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final recruiters = ref.watch(appConfigProvider)?.recruiterPortal ?? false;
    final firstName = (ref.watch(onboardingProvider).value?.fullName ?? '').trim().split(RegExp(r'\s+')).first;
    return Scaffold(
      body: Listener(
        // Any touch ends the film, without taking the press from what is under it.
        onPointerDown: (_) => _skip(),
        behavior: HitTestBehavior.translucent,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ExcludeSemantics(child: Clouds(film: _film)),
            // Nothing in it can be pressed before it shows.
            IgnorePointer(
              ignoring: !_done,
              child: SafeArea(
                child: LayoutBuilder(
                  builder: (context, box) => SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: box.maxHeight),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 64, 24, 24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AssemblingMark(film: _film),
                            const SizedBox(height: 20),
                            Semantics(
                              header: true,
                              label: 'Welcome to Skilient${firstName.isEmpty ? '' : ', $firstName'}',
                              excludeSemantics: true,
                              child: Column(
                                children: [
                                  _Arrive(
                                    film: _film,
                                    at: 2.8,
                                    child: Text('Welcome to', style: text.belief),
                                  ),
                                  const SizedBox(height: 10),
                                  _Wipe(film: _film, from: 3, child: SvgPicture.asset('assets/brand/skilient-wordmark${dark ? '-reversed' : ''}.svg', width: 280)),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            _Arrive(
                              film: _film,
                              at: 3.6,
                              child: Text(
                                'This is where students prove what they can do. You build real projects with classmates, get your work verified, and '
                                '${recruiters ? 'get a CV that recruiters trust' : 'carry a signed CV anyone can verify'}. Join the network made for your campus.',
                                textAlign: TextAlign.center,
                                style: text.belief.copyWith(fontSize: 18, height: 1.5, letterSpacing: 0),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (final (i, (icon, label)) in const [
                                  (Ph.hammer, 'Build real work'),
                                  (Ph.sealCheck, 'Get it verified'),
                                  (Ph.checkCircle, 'Carry the proof'),
                                ].indexed)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 4),
                                    child: _Arrive(
                                      film: _film,
                                      at: 4.6 + i * 0.2,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(icon, size: 22, color: t.signalInk),
                                          const SizedBox(width: 10),
                                          Flexible(child: Text(label, style: text.h4)),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _Arrive(
                              film: _film,
                              at: 5.2,
                              child: Text('Proof takes real work, so nothing here is instant.', textAlign: TextAlign.center, style: text.bodySm),
                            ),
                            _Arrive(film: _film, at: 5.3, child: const ClaimCard()),
                            const SizedBox(height: 24),
                            _Arrive(
                              film: _film,
                              at: 5.4,
                              child: SkButton(label: 'Go to Home', expand: true, onPressed: () => context.go('/feed')),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (!_done)
              SafeArea(
                child: Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: SkButton(label: 'Skip intro', variant: SkButtonVariant.ghost, onPressed: _skip),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Fades and rises into place [at] seconds into the film. TalkBack can read it from the start.
class _Arrive extends AnimatedWidget {
  const _Arrive({required Animation<double> film, required this.at, required this.child}) : super(listenable: film);

  final double at;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final arrived = Curves.easeOut.transform((((listenable as Animation<double>).value - at) / 0.7).clamp(0.0, 1.0));
    return Opacity(
      opacity: arrived,
      alwaysIncludeSemantics: true,
      child: Transform.translate(offset: Offset(0, 14 * (1 - arrived)), child: child),
    );
  }
}

/// Uncovers [child] from the left.
class _Wipe extends AnimatedWidget {
  const _Wipe({required Animation<double> film, required this.from, required this.child}) : super(listenable: film);

  final double from;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final shown = Curves.easeOut.transform((((listenable as Animation<double>).value - from) / 0.8).clamp(0.0, 1.0));
    return ClipRect(clipper: _FromLeft(shown), child: child);
  }
}

class _FromLeft extends CustomClipper<Rect> {
  const _FromLeft(this.shown);

  final double shown;

  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, size.width * shown, size.height);

  @override
  bool shouldReclip(_FromLeft old) => old.shown != shown;
}
