import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/auth_models.dart';
import '../../../core/providers.dart';
import '../../../core/theme/skilient_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../data/auth_repository.dart';
import '../widgets/auth_scaffold.dart';

/// `/agreement`: Blocking User Agreement acceptance screen.
/// Fetches `identity/CurrentAgreementVersion`, renders summary + full terms,
/// accepts via `identity/AcceptAgreement`, then calls `refreshGateAndShell()`.
class AgreementScreen extends ConsumerStatefulWidget {
  const AgreementScreen({super.key});

  @override
  ConsumerState<AgreementScreen> createState() => _AgreementScreenState();
}

class _AgreementScreenState extends ConsumerState<AgreementScreen> {
  final ScrollController _termsScrollController = ScrollController();
  AgreementVersion? _agreement;
  bool _loading = true;
  bool _accepting = false;
  String? _loadError;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    unawaited(_loadAgreement());
  }

  @override
  void dispose() {
    _termsScrollController.dispose();
    super.dispose();
  }

  Future<void> _loadAgreement() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final agreement = await ref
          .read(authRepositoryProvider)
          .currentAgreementVersion(withText: true);
      if (!mounted) return;
      setState(() {
        _agreement = agreement;
        _loading = false;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _loadError = readableAuthError(err);
        _loading = false;
      });
    }
  }

  Future<void> _accept() async {
    final agreement = _agreement;
    if (agreement == null || agreement.version <= 0) return;

    setState(() {
      _accepting = true;
      _submitError = null;
    });

    try {
      await ref
          .read(authRepositoryProvider)
          .acceptAgreement(agreement.version);
      if (!mounted) return;
      await ref.read(sessionProvider.notifier).refreshGateAndShell();
      if (mounted) setState(() => _accepting = false);
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _accepting = false;
        _submitError = readableAuthError(err);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final gate = ref.watch(sessionProvider.select((s) => s.gateState));
    final isUpdate = gate?.hasAcceptedBefore == true;

    final title = isUpdate
        ? 'We have updated our User Agreement'
        : (_agreement?.title.isNotEmpty == true
            ? _agreement!.title
            : 'User Agreement');
    final subtitle = isUpdate
        ? 'Read what changed, then accept to keep using Skilient.'
        : 'Accept the User Agreement and Privacy Notice to continue setting up your account.';

    return AuthScaffold(
      maxWidth: 620,
      eyebrow: _agreement != null && _agreement!.version > 0
          ? 'Version ${_agreement!.version}'
          : 'User Agreement',
      title: title,
      subtitle: subtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_loading)
            const SkilientCard(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonLoader(width: 180, height: 18),
                  SizedBox(height: 14),
                  SkeletonLoader(height: 14),
                  SizedBox(height: 10),
                  SkeletonLoader(height: 14),
                  SizedBox(height: 10),
                  SkeletonLoader(width: 240, height: 14),
                ],
              ),
            )
          else if (_loadError != null)
            RefusalBanner(
              message: _loadError!,
              onRetry: _loadAgreement,
            )
          else if (_agreement == null || _agreement!.version == 0)
            const EmptyStateView(
              icon: SkilientIcons.article,
              title: 'No agreement available',
              body: 'There is no published agreement to accept right now.',
            )
          else ...[
            if (isUpdate && _agreement!.summaryMd.trim().isNotEmpty) ...[
              SkilientCard(
                variant: SkilientCardVariant.elevated,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'What changed',
                      style: context.sklText.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    _SimpleMarkdownBody(text: _agreement!.summaryMd),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],
            SkilientCard(
              padding: const EdgeInsets.all(18),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 360),
                child: Scrollbar(
                  controller: _termsScrollController,
                  thumbVisibility: true,
                  child: SingleChildScrollView(
                    controller: _termsScrollController,
                    padding: const EdgeInsets.only(right: 6),
                    child: _SimpleMarkdownBody(
                      text: _agreement!.bodyMd.isNotEmpty
                          ? _agreement!.bodyMd
                          : 'Skilient User Agreement and Privacy Notice.',
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_submitError != null) ...[
              RefusalBanner(message: _submitError!),
              const SizedBox(height: 12),
            ],
            SkilientButton(
              key: const Key('agreement-accept-btn'),
              label: 'I agree',
              expand: true,
              size: SkilientButtonSize.large,
              loading: _accepting,
              onPressed: _accept,
            ),
            const SizedBox(height: 10),
            SkilientButton(
              label: 'Not now, sign out',
              variant: SkilientButtonVariant.ghost,
              expand: true,
              onPressed: _accepting
                  ? null
                  : () => ref.read(sessionProvider.notifier).signOut(),
            ),
            if (isUpdate) ...[
              const SizedBox(height: 14),
              const Divider(),
              const SizedBox(height: 12),
              Text(
                'Do not agree? Deleting your account starts a 14-day cooling-off period during which your account is paused and you can still cancel.',
                style: context.sklText.bodySmall?.copyWith(color: c.muted),
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => context.push('/settings/account/delete'),
                  child: const Text('Delete your account'),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// Clean lightweight markdown block renderer for legal terms (headings, bullets,
/// paragraphs) with zero heavy dependencies.
class _SimpleMarkdownBody extends StatelessWidget {
  const _SimpleMarkdownBody({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final lines = text.replaceAll('\r\n', '\n').split('\n');
    final widgets = <Widget>[];

    for (final raw in lines) {
      final line = raw.trim();
      if (line.isEmpty) {
        widgets.add(const SizedBox(height: 8));
        continue;
      }
      if (line.startsWith('### ')) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 4),
            child: Text(
              line.substring(4),
              style: context.sklText.titleSmall,
            ),
          ),
        );
      } else if (line.startsWith('## ')) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 4),
            child: Text(
              line.substring(3),
              style: context.sklText.titleMedium,
            ),
          ),
        );
      } else if (line.startsWith('# ')) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 6),
            child: Text(
              line.substring(2),
              style: context.sklText.headlineSmall,
            ),
          ),
        );
      } else if (line.startsWith('- ') || line.startsWith('* ')) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(left: 6, bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '• ',
                  style: context.sklText.bodyMedium?.copyWith(color: c.muted),
                ),
                Expanded(
                  child: Text(
                    line.substring(2),
                    style: context.sklText.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        );
      } else {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              line,
              style: context.sklText.bodyMedium?.copyWith(height: 1.5),
            ),
          ),
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }
}
