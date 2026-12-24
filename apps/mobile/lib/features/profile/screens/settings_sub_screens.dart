import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/skilient_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/profile_controllers.dart';
import '../data/profile_models.dart';

// ---------------------------------------------------------------------------
// Security & MFA Settings (/settings/security)
// ---------------------------------------------------------------------------

class SecuritySettingsScreen extends ConsumerWidget {
  const SecuritySettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.skl;
    final state = ref.watch(securityControllerProvider);
    final controller = ref.read(securityControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Security & MFA')),
      body: RefreshIndicator(
        onRefresh: controller.load,
        child: _buildBody(context, state, controller, c),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    SecurityState state,
    SecurityController controller,
    SkilientColors c,
  ) {
    if (state.loading && state.data == null) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          SkeletonLoader(height: 120, radius: SkilientRadii.card),
          SizedBox(height: 14),
          SkeletonLoader(height: 150, radius: SkilientRadii.card),
          SizedBox(height: 14),
          SkeletonLoader(height: 140, radius: SkilientRadii.card),
        ],
      );
    }

    if (state.error != null && state.data == null) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          RefusalBanner(message: state.error!, onRetry: controller.load),
        ],
      );
    }

    final data = state.data;
    if (data == null) return const SizedBox.shrink();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
      children: [
        if (state.error != null) ...[
          RefusalBanner(message: state.error!),
          const SizedBox(height: 12),
        ],

        // Account & Password
        SkilientCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Account & Password', style: context.sklText.titleMedium),
              const SizedBox(height: 6),
              Text(
                data.email,
                style: SkilientTypography.mono(fontSize: 13, color: c.muted),
              ),
              const SizedBox(height: 12),
              if (data.hasPassword)
                SkilientButton(
                  label: 'Change password',
                  variant: SkilientButtonVariant.secondary,
                  size: SkilientButtonSize.compact,
                  onPressed: state.busy
                      ? null
                      : () => _openChangePasswordSheet(context, controller),
                )
              else
                Text(
                  'Signed in with Google or one-time email codes.',
                  style: context.sklText.bodySmall,
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Two-Factor Authenticator (TOTP) & Backup Codes
        SkilientCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Two-Factor Authentication',
                      style: context.sklText.titleMedium,
                    ),
                  ),
                  SkilientPill(
                    label: data.hasVerifiedTotp ? 'Enabled' : 'Off',
                    selected: data.hasVerifiedTotp,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                data.hasVerifiedTotp
                    ? 'Your authenticator app protects account security and two-factor actions.'
                    : 'Add an authenticator app (TOTP) for stronger account protection.',
                style: context.sklText.bodySmall,
              ),
              const SizedBox(height: 14),
              if (!data.hasVerifiedTotp)
                SkilientButton(
                  label: 'Set up authenticator app',
                  icon: SkilientIcons.lock,
                  loading: state.busy,
                  onPressed: () async {
                    final enrollment = await controller.startTotp();
                    if (enrollment != null && context.mounted) {
                      await _openTotpSetupSheet(
                        context,
                        controller,
                        enrollment,
                      );
                    }
                  },
                )
              else ...[
                for (final auth in data.authenticators) ...[
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Authenticator added ${formatCompactDate(auth.createdAt)}',
                          style: context.sklText.bodyMedium,
                        ),
                      ),
                      TextButton(
                        onPressed: state.busy
                            ? null
                            : () async {
                                final ok =
                                    await controller.removeTotp(auth.factorId);
                                if (ok && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Authenticator removed.'),
                                    ),
                                  );
                                }
                              },
                        child: Text('Disable',
                            style: TextStyle(color: c.errorInk)),
                      ),
                    ],
                  ),
                ],
                Divider(height: 22, color: c.hairline),
                Text(
                  'Backup codes: ${data.backupCodesRemaining} remaining',
                  style: context.sklText.titleSmall,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    SkilientButton(
                      label: data.backupCodesRemaining > 0
                          ? 'Regenerate backup codes'
                          : 'Generate backup codes',
                      size: SkilientButtonSize.compact,
                      variant: SkilientButtonVariant.secondary,
                      loading: state.busy,
                      onPressed: () async {
                        final codes = await controller.generateBackupCodes();
                        if (codes != null && context.mounted) {
                          await _showBackupCodesDialog(context, codes);
                        }
                      },
                    ),
                    if (data.backupCodesRemaining > 0)
                      SkilientButton(
                        label: 'Delete codes',
                        size: SkilientButtonSize.compact,
                        variant: SkilientButtonVariant.ghost,
                        onPressed: state.busy
                            ? null
                            : controller.deleteBackupCodes,
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Active Sessions
        SkilientCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Active Sessions (${data.sessions.length})',
                style: context.sklText.titleMedium,
              ),
              const SizedBox(height: 10),
              if (data.sessions.isEmpty)
                Text('Only this device is active.',
                    style: context.sklText.bodySmall)
              else
                for (int i = 0; i < data.sessions.length; i++) ...[
                  if (i > 0) Divider(height: 18, color: c.hairline),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.devices_rounded,
                        size: 20,
                        color: data.sessions[i].current
                            ? c.accentFill
                            : c.muted,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    data.sessions[i].userAgent.isNotEmpty
                                        ? data.sessions[i].userAgent
                                        : 'Skilient device',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.sklText.titleSmall,
                                  ),
                                ),
                                if (data.sessions[i].current)
                                  const SkilientPill(
                                    label: 'Current',
                                    selected: true,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Last active ${formatRelativeTime(data.sessions[i].lastSeenAt)}',
                              style: context.sklText.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  SkilientButton(
                    label: 'Sign out other devices',
                    size: SkilientButtonSize.compact,
                    variant: SkilientButtonVariant.secondary,
                    loading: state.busy,
                    onPressed: () async {
                      final ok = await controller.signOutOtherDevices();
                      if (ok && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Signed out all other devices.'),
                          ),
                        );
                      }
                    },
                  ),
                  SkilientButton(
                    label: 'Sign out everywhere',
                    size: SkilientButtonSize.compact,
                    variant: SkilientButtonVariant.signal,
                    onPressed: state.busy ? null : controller.signOutEverywhere,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Security Activity Events
        if (data.events.isNotEmpty)
          SkilientCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Recent Security Activity',
                    style: context.sklText.titleMedium),
                const SizedBox(height: 10),
                for (int i = 0; i < data.events.take(10).length; i++) ...[
                  if (i > 0) Divider(height: 16, color: c.hairline),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              data.events[i].kind.replaceAll('_', ' '),
                              style: context.sklText.titleSmall,
                            ),
                            if (data.events[i].userAgent.isNotEmpty)
                              Text(
                                data.events[i].userAgent,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.sklText.bodySmall,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        formatRelativeTime(data.events[i].at),
                        style: SkilientTypography.mono(
                          fontSize: 11,
                          color: c.muted,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _openChangePasswordSheet(
    BuildContext context,
    SecurityController controller,
  ) async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ChangePasswordSheet(controller: controller),
    );
    if (ok == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password updated.')),
      );
    }
  }

  Future<void> _openTotpSetupSheet(
    BuildContext context,
    SecurityController controller,
    TotpEnrollment enrollment,
  ) async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _TotpSetupSheet(
        controller: controller,
        enrollment: enrollment,
      ),
    );
    if (ok == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Two-factor authentication enabled.')),
      );
    }
  }

  Future<void> _showBackupCodesDialog(
    BuildContext context,
    List<String> codes,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Save your backup codes'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Each code can be used once if you lose access to your authenticator app. Store them safely.',
              ),
              const SizedBox(height: 12),
              SelectableText(
                codes.join('\n'),
                style: SkilientTypography.mono(fontSize: 14),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: codes.join('\n')));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Backup codes copied.')),
              );
            },
            child: const Text('Copy all'),
          ),
          SkilientButton(
            label: 'Done',
            size: SkilientButtonSize.compact,
            onPressed: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Chat Preferences (/settings/chat)
// ---------------------------------------------------------------------------

class ChatSettingsScreen extends ConsumerWidget {
  const ChatSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(chatPrefsControllerProvider);
    final controller = ref.read(chatPrefsControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Chat Preferences')),
      body: state.loading
          ? ListView(
              padding: const EdgeInsets.all(16),
              children: const [
                SkeletonLoader(height: 140, radius: SkilientRadii.card),
                SizedBox(height: 14),
                SkeletonLoader(height: 120, radius: SkilientRadii.card),
              ],
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                if (state.error != null) ...[
                  RefusalBanner(message: state.error!, onRetry: controller.load),
                  const SizedBox(height: 12),
                ],
                SkilientCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Who can message you',
                          style: context.sklText.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        'Control who is allowed to send you new direct message requests.',
                        style: context.sklText.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final (key, label) in const [
                            ('everyone', 'Everyone'),
                            ('university', 'My university'),
                            ('friends', 'Friends only'),
                          ])
                            SkilientPill(
                              label: label,
                              selected: state.dmPolicy == key,
                              onTap: state.saving
                                  ? null
                                  : () => controller.save(dmPolicy: key),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SkilientCard(
                  child: Column(
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Show active status'),
                        subtitle: const Text(
                          'Let classmates see when you are online. Turning this off also hides others\' presence.',
                        ),
                        value: state.showActive,
                        onChanged: state.saving
                            ? null
                            : (v) => controller.save(showActive: v),
                      ),
                      const Divider(height: 16),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Read receipts'),
                        subtitle: const Text(
                          'Show when you have seen messages in direct chats.',
                        ),
                        value: state.readReceipts,
                        onChanged: state.saving
                            ? null
                            : (v) => controller.save(readReceipts: v),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

// ---------------------------------------------------------------------------
// GitHub Connection Settings (/settings/github)
// ---------------------------------------------------------------------------

class GithubSettingsScreen extends ConsumerWidget {
  const GithubSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.skl;
    final state = ref.watch(githubControllerProvider);
    final controller = ref.read(githubControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('GitHub Connection')),
      body: RefreshIndicator(
        onRefresh: controller.load,
        child: _buildBody(context, state, controller, c),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    GithubState state,
    GithubController controller,
    SkilientColors c,
  ) {
    if (state.loading && state.data == null) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          SkeletonLoader(height: 130, radius: SkilientRadii.card),
          SizedBox(height: 14),
          SkeletonLoader(height: 160, radius: SkilientRadii.card),
        ],
      );
    }

    if (state.error != null && state.data == null) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          RefusalBanner(message: state.error!, onRetry: controller.load),
        ],
      );
    }

    final data = state.data;
    if (data == null) return const SizedBox.shrink();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
      children: [
        if (state.error != null) ...[
          RefusalBanner(message: state.error!),
          const SizedBox(height: 12),
        ],

        if (!data.connected)
          EmptyStateView(
            icon: SkilientIcons.link,
            title: 'Connect GitHub',
            body:
                'Install the Skilient GitHub App to verify commits, pull requests, and skill levels automatically.',
            actionLabel: 'Connect on skilient.com',
            onAction: () async {
              final uri = Uri.parse('https://skilient.com/settings/github');
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            },
          )
        else ...[
          SkilientCard(
            variant: SkilientCardVariant.elevated,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const VerifiedChip(label: 'Connected'),
                    const Spacer(),
                    if (data.sync != null)
                      Text(
                        'Sync: ${data.sync!.status}',
                        style: SkilientTypography.mono(
                          fontSize: 11.5,
                          color: c.muted,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '@${data.login}',
                  style: SkilientTypography.mono(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: c.ink,
                  ),
                ),
                if (data.connectedAt.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Linked on ${formatCompactDate(data.connectedAt)}',
                    style: context.sklText.bodySmall,
                  ),
                ],
                if (data.sync != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    '${data.sync!.reposDone}/${data.sync!.reposTotal} repos · '
                    '${data.sync!.commitsAnalysed} commits · '
                    '${data.sync!.skillsFound} skills found',
                    style: SkilientTypography.mono(fontSize: 12, color: c.muted),
                  ),
                ],
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    SkilientButton(
                      label: 'Resync now',
                      size: SkilientButtonSize.compact,
                      loading: state.busy,
                      onPressed: () async {
                        final started = await controller.resync();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                started
                                    ? 'GitHub resync queued.'
                                    : 'Resync could not be started.',
                              ),
                            ),
                          );
                        }
                      },
                    ),
                    SkilientButton(
                      label: 'Disconnect',
                      size: SkilientButtonSize.compact,
                      variant: SkilientButtonVariant.signal,
                      onPressed: state.busy
                          ? null
                          : () => _confirmDisconnect(context, controller),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          Text(
            'Shared Repositories (${data.repos.length})',
            style: context.sklText.titleMedium,
          ),
          const SizedBox(height: 8),
          if (data.repos.isEmpty)
            SkilientCard(
              variant: SkilientCardVariant.subtle,
              child: Text(
                'No repositories synced yet. Trigger a resync or update repository access in GitHub App settings.',
                style: context.sklText.bodySmall,
              ),
            )
          else
            SkilientCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (int i = 0; i < data.repos.length; i++) ...[
                    if (i > 0) Divider(height: 1, color: c.hairline),
                    SwitchListTile(
                      title: Text(
                        data.repos[i].fullName,
                        style: SkilientTypography.mono(
                          fontSize: 13,
                          color: c.ink,
                        ),
                      ),
                      subtitle: Text(
                        '${data.repos[i].isPrivate ? 'Private' : 'Public'}'
                        '${data.repos[i].kind.isNotEmpty ? ' · ${data.repos[i].kind}' : ''}',
                        style: context.sklText.bodySmall,
                      ),
                      value: !data.repos[i].excluded,
                      onChanged: state.busy
                          ? null
                          : (included) => controller.toggleRepoExcluded(
                                data.repos[i].repoId,
                                !included,
                              ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ],
    );
  }

  Future<void> _confirmDisconnect(
    BuildContext context,
    GithubController controller,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Disconnect GitHub'),
        content: const Text(
          'Disconnecting stops future commit syncing and removes linked repository evidence.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          SkilientButton(
            label: 'Disconnect',
            variant: SkilientButtonVariant.signal,
            size: SkilientButtonSize.compact,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.disconnect();
    }
  }
}

class _ChangePasswordSheet extends StatefulWidget {
  const _ChangePasswordSheet({required this.controller});
  final SecurityController controller;

  @override
  State<_ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<_ChangePasswordSheet> {
  final _currentCtrl = TextEditingController();
  final _nextCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _currentCtrl.dispose();
    _nextCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 24 + inset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Change password', style: context.sklText.headlineSmall),
          const SizedBox(height: 12),
          TextField(
            controller: _currentCtrl,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Current password'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _nextCtrl,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'New password'),
          ),
          const SizedBox(height: 16),
          SkilientButton(
            label: 'Update password',
            loading: _saving,
            expand: true,
            onPressed: () async {
              setState(() => _saving = true);
              final ok = await widget.controller.changePassword(
                currentPassword: _currentCtrl.text,
                newPassword: _nextCtrl.text,
              );
              if (!mounted) return;
              setState(() => _saving = false);
              if (ok && context.mounted) Navigator.of(context).pop(true);
            },
          ),
        ],
      ),
    );
  }
}

class _TotpSetupSheet extends StatefulWidget {
  const _TotpSetupSheet({
    required this.controller,
    required this.enrollment,
  });

  final SecurityController controller;
  final TotpEnrollment enrollment;

  @override
  State<_TotpSetupSheet> createState() => _TotpSetupSheetState();
}

class _TotpSetupSheetState extends State<_TotpSetupSheet> {
  final _codeCtrl = TextEditingController();
  bool _verifying = false;

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 24 + inset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Set up authenticator', style: context.sklText.headlineSmall),
          const SizedBox(height: 6),
          Text(
            'Scan this QR code or enter the secret key into your authenticator app, then enter the 6-digit code.',
            style: context.sklText.bodySmall,
          ),
          const SizedBox(height: 14),
          if (widget.enrollment.otpauthUri.isNotEmpty)
            Center(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: SkilientRadii.wellBorder,
                ),
                child: QrImageView(
                  data: widget.enrollment.otpauthUri,
                  size: 180,
                  backgroundColor: Colors.white,
                ),
              ),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SelectableText(
                  widget.enrollment.secret,
                  style: SkilientTypography.mono(fontSize: 13),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.copy_rounded, size: 18),
                onPressed: () {
                  Clipboard.setData(
                    ClipboardData(text: widget.enrollment.secret),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _codeCtrl,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: const InputDecoration(
              labelText: '6-digit authenticator code',
            ),
          ),
          const SizedBox(height: 12),
          SkilientButton(
            label: 'Verify and enable',
            loading: _verifying,
            expand: true,
            onPressed: () async {
              setState(() => _verifying = true);
              final ok = await widget.controller.verifyTotp(
                factorId: widget.enrollment.factorId,
                code: _codeCtrl.text,
              );
              if (!mounted) return;
              setState(() => _verifying = false);
              if (ok && context.mounted) Navigator.of(context).pop(true);
            },
          ),
        ],
      ),
    );
  }
}
