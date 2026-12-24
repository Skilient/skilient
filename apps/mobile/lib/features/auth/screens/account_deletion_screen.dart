import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/models/profile_models.dart';
import '../../../core/providers.dart';
import '../../../core/theme/skilient_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../data/auth_repository.dart';
import '../widgets/auth_scaffold.dart';

/// `/settings/account/delete`: Deleting-account cooling-off lock screen.
/// Shows pending deletion status, allows cancelling deletion via
/// `identity/CancelAccountDeletion`, or signing out. When the account is not
/// yet deleting, lets the user confirm and schedule the 14-day countdown via
/// `identity/RequestAccountDeletion`.
class AccountDeletionScreen extends ConsumerStatefulWidget {
  const AccountDeletionScreen({super.key});

  @override
  ConsumerState<AccountDeletionScreen> createState() =>
      _AccountDeletionScreenState();
}

class _AccountDeletionScreenState extends ConsumerState<AccountDeletionScreen> {
  MyProfile? _profile;
  bool _loading = true;
  bool _busy = false;
  String? _loadError;
  String? _actionError;
  final TextEditingController _confirmUsernameController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    unawaited(_loadProfile());
  }

  @override
  void dispose() {
    _confirmUsernameController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final profile = await ref.read(authRepositoryProvider).getMyProfile();
      if (!mounted) return;
      setState(() {
        _profile = profile;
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

  Future<void> _cancelDeletion() async {
    setState(() {
      _busy = true;
      _actionError = null;
    });
    try {
      await ref.read(authRepositoryProvider).cancelAccountDeletion();
      if (!mounted) return;
      await ref.read(sessionProvider.notifier).refreshGateAndShell();
      if (!mounted) return;
      context.go('/feed');
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _actionError = readableAuthError(err);
      });
    }
  }

  Future<void> _requestDeletion() async {
    setState(() {
      _busy = true;
      _actionError = null;
    });
    try {
      await ref.read(authRepositoryProvider).requestAccountDeletion();
      if (!mounted) return;
      await ref.read(sessionProvider.notifier).refreshGateAndShell();
      await _loadProfile();
      if (!mounted) return;
      setState(() => _busy = false);
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _actionError = readableAuthError(err);
      });
    }
  }

  String _formatDate(String raw) {
    final dt = DateTime.tryParse(raw);
    if (dt == null) return raw;
    return DateFormat('EEEE, d MMMM y').format(dt.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final gateStatus = ref.watch(
      sessionProvider.select((s) => s.gateState?.status ?? ''),
    );
    final isDeleting =
        _profile?.status == 'deleting' || gateStatus == 'deleting';
    final deleteAfter = _profile?.deleteAfter ?? '';
    final username = _profile?.username ?? '';

    return AuthScaffold(
      maxWidth: 560,
      leading: !isDeleting
          ? IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              tooltip: 'Back',
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/feed');
                }
              },
            )
          : null,
      eyebrow: isDeleting ? 'Account paused' : 'Account lifecycle',
      title: isDeleting
          ? 'Your account is scheduled for deletion'
          : 'Delete account',
      subtitle: isDeleting
          ? 'During the 14-day cooling-off period your account cannot be used and nobody else is told.'
          : 'Deleting starts a 14-day cooling-off period during which you can still cancel.',
      child: _loading
          ? const SkilientCard(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonLoader(width: 200, height: 18),
                  SizedBox(height: 12),
                  SkeletonLoader(height: 14),
                  SizedBox(height: 8),
                  SkeletonLoader(height: 14),
                ],
              ),
            )
          : _loadError != null && !isDeleting
              ? RefusalBanner(message: _loadError!, onRetry: _loadProfile)
              : isDeleting
                  ? _buildPendingDeletionCard(context, c, deleteAfter)
                  : _buildRequestDeletionCard(context, c, username),
    );
  }

  Widget _buildPendingDeletionCard(
    BuildContext context,
    SkilientColors c,
    String deleteAfter,
  ) {
    final formattedDate =
        deleteAfter.isNotEmpty ? _formatDate(deleteAfter) : 'in 14 days';

    return SkilientCard(
      key: const Key('account-deletion-pending-card'),
      borderColor: c.errorInk.withValues(alpha: 0.4),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_actionError != null) ...[
            RefusalBanner(message: _actionError!),
            const SizedBox(height: 14),
          ],
          Row(
            children: [
              Icon(SkilientIcons.clock, size: 20, color: c.errorInk),
              const SizedBox(width: 8),
              Text(
                'Cooling-off period active',
                style: context.sklText.titleMedium?.copyWith(color: c.errorInk),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Your account will be permanently deleted on $formattedDate. Changed your mind? Keep your account and everything returns as it was.',
            style: context.sklText.bodyMedium,
          ),
          const SizedBox(height: 20),
          SkilientButton(
            key: const Key('account-deletion-cancel-btn'),
            label: 'Keep my account',
            expand: true,
            size: SkilientButtonSize.large,
            loading: _busy,
            onPressed: _cancelDeletion,
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 12),
          SkilientButton(
            key: const Key('account-deletion-signout-btn'),
            label: 'Sign out',
            variant: SkilientButtonVariant.secondary,
            expand: true,
            onPressed: _busy
                ? null
                : () => ref.read(sessionProvider.notifier).signOut(),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestDeletionCard(
    BuildContext context,
    SkilientColors c,
    String username,
  ) {
    final canConfirm = username.isEmpty ||
        _confirmUsernameController.text.trim().toLowerCase() ==
            username.toLowerCase();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SkilientCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('What happens', style: context.sklText.titleMedium),
              const SizedBox(height: 10),
              const _DeletionBullet(
                'You get 14 days. During them your account cannot be used, and you can cancel from this screen.',
              ),
              const _DeletionBullet(
                'After 14 days your profile, posts, messages, endorsements you gave, credentials, and score are permanently deleted.',
              ),
              const _DeletionBullet(
                'Ventures you own pass to your longest-standing teammate; ventures with no one else on the team are deleted.',
              ),
              const _DeletionBullet(
                'Your signed CVs are revoked, so anyone who verifies one sees that it no longer holds.',
              ),
              const _DeletionBullet(
                'Records that mention you in other people\'s history keep no name or link back to you.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SkilientCard(
          borderColor: c.errorInk.withValues(alpha: 0.4),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_actionError != null) ...[
                RefusalBanner(message: _actionError!),
                const SizedBox(height: 14),
              ],
              if (username.isNotEmpty) ...[
                TextField(
                  key: const Key('account-deletion-confirm-field'),
                  controller: _confirmUsernameController,
                  autocorrect: false,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: 'Type your username ($username) to confirm',
                  ),
                ),
                const SizedBox(height: 16),
              ],
              SkilientButton(
                key: const Key('account-deletion-request-btn'),
                label: 'Start 14-day countdown',
                variant: SkilientButtonVariant.signal,
                expand: true,
                size: SkilientButtonSize.large,
                loading: _busy,
                onPressed: canConfirm ? _requestDeletion : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DeletionBullet extends StatelessWidget {
  const _DeletionBullet(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '• ',
            style: context.sklText.bodyMedium?.copyWith(color: c.muted),
          ),
          Expanded(
            child: Text(
              text,
              style: context.sklText.bodyMedium?.copyWith(color: c.ink),
            ),
          ),
        ],
      ),
    );
  }
}
