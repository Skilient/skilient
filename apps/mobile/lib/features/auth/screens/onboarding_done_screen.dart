import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers.dart';
import '../../../core/theme/skilient_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../data/auth_repository.dart';
import '../widgets/auth_scaffold.dart';

/// `/onboarding/done`: Belief-moment Welcome screen (Spectral serif) with
/// optional Record entry claim (`credentials/RecordWaiting` +
/// `credentials/ClaimRecordEntries`) and CTA into `/feed`.
class OnboardingDoneScreen extends ConsumerStatefulWidget {
  const OnboardingDoneScreen({super.key});

  @override
  ConsumerState<OnboardingDoneScreen> createState() =>
      _OnboardingDoneScreenState();
}

class _OnboardingDoneScreenState extends ConsumerState<OnboardingDoneScreen> {
  int _waitingCertificates = 0;
  int? _claimedCount;
  bool _claiming = false;
  bool _entering = false;
  String? _claimError;

  @override
  void initState() {
    super.initState();
    unawaited(_loadWaitingRecord());
  }

  Future<void> _loadWaitingRecord() async {
    try {
      final count =
          await ref.read(authRepositoryProvider).getRecordWaiting();
      if (!mounted) return;
      setState(() => _waitingCertificates = count);
    } catch (_) {
      // Optional enhancement; never block entering Skilient.
    }
  }

  Future<void> _claimEntries() async {
    setState(() {
      _claiming = true;
      _claimError = null;
    });
    try {
      final claimed =
          await ref.read(authRepositoryProvider).claimRecordEntries();
      if (!mounted) return;
      setState(() {
        _claiming = false;
        _claimedCount = claimed;
        _waitingCertificates = 0;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _claiming = false;
        _claimError = readableAuthError(err);
      });
    }
  }

  Future<void> _enterFeed() async {
    setState(() => _entering = true);
    try {
      await ref.read(sessionProvider.notifier).refreshGateAndShell();
    } catch (_) {
      // Proceed even if shell refresh is transient.
    }
    if (!mounted) return;
    context.go('/feed');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final fullName = ref.watch(
      sessionProvider.select((s) => s.shell?.me.fullName ?? ''),
    );
    final firstName =
        fullName.trim().isNotEmpty ? fullName.trim().split(RegExp(r'\s+')).first : '';

    return AuthScaffold(
      maxWidth: 520,
      eyebrow: 'You are in',
      title: firstName.isNotEmpty
          ? 'Welcome to Skilient, $firstName'
          : 'Welcome to Skilient',
      useBeliefTitle: true,
      subtitle:
          'A place where university work speaks for itself. Build real projects, earn peer and GitHub proof, and carry a signed Verified CV.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SkilientCard(
            variant: SkilientCardVariant.elevated,
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Prove it. Do not claim it.',
                  style: SkilientTypography.belief(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: c.ink,
                  ),
                ),
                const SizedBox(height: 16),
                const _PillarRow(
                  icon: SkilientIcons.ventures,
                  title: 'Build real work',
                  detail: 'Ship campus ventures, code, and verified society projects.',
                ),
                const SizedBox(height: 12),
                const _PillarRow(
                  icon: SkilientIcons.verified,
                  title: 'Get it verified',
                  detail: 'Teammate confirmations, GitHub commits, and sealed event records.',
                ),
                const SizedBox(height: 12),
                const _PillarRow(
                  icon: SkilientIcons.certificate,
                  title: 'Carry the proof',
                  detail: 'Turn real evidence into The Record and a signed Verified CV.',
                ),
              ],
            ),
          ),
          if (_waitingCertificates > 0 || _claimedCount != null) ...[
            const SizedBox(height: 16),
            SkilientCard(
              key: const Key('welcome-claim-card'),
              borderColor: c.verifiedInk.withValues(alpha: 0.45),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const VerifiedChip(label: 'The Record'),
                      const Spacer(),
                      Icon(
                        SkilientIcons.certificate,
                        size: 20,
                        color: c.verifiedInk,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _claimedCount != null
                        ? '$_claimedCount ${_claimedCount == 1 ? "certificate" : "certificates"} added to your Record'
                        : 'You have $_waitingCertificates ${_waitingCertificates == 1 ? "certificate" : "certificates"} waiting',
                    style: SkilientTypography.belief(
                      fontSize: 21,
                      fontWeight: FontWeight.w500,
                      color: c.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _claimedCount != null
                        ? 'They are being signed now and will appear on your Record shortly.'
                        : 'A verified host issued certificates for your university email before you joined. Claim them onto your Record.',
                    style: context.sklText.bodyMedium?.copyWith(color: c.muted),
                  ),
                  if (_claimError != null) ...[
                    const SizedBox(height: 10),
                    RefusalBanner(message: _claimError!),
                  ],
                  const SizedBox(height: 14),
                  if (_claimedCount == null)
                    SkilientButton(
                      key: const Key('welcome-claim-btn'),
                      label: 'Claim onto my Record',
                      expand: true,
                      loading: _claiming,
                      onPressed: _claimEntries,
                    )
                  else
                    SkilientButton(
                      label: 'Open The Record',
                      variant: SkilientButtonVariant.secondary,
                      expand: true,
                      onPressed: () => context.go('/record'),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          SkilientButton(
            key: const Key('welcome-enter-feed-btn'),
            label: 'Enter Skilient',
            expand: true,
            size: SkilientButtonSize.large,
            loading: _entering,
            onPressed: _enterFeed,
          ),
          const SizedBox(height: 8),
          SkilientButton(
            label: 'View The Record',
            variant: SkilientButtonVariant.ghost,
            expand: true,
            onPressed: _entering ? null : () => context.go('/record'),
          ),
        ],
      ),
    );
  }
}

class _PillarRow extends StatelessWidget {
  const _PillarRow({
    required this.icon,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: c.signalWash,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 18, color: c.signalInk),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.sklText.titleSmall),
              const SizedBox(height: 2),
              Text(
                detail,
                style: context.sklText.bodySmall?.copyWith(color: c.muted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
