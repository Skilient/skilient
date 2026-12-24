import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers.dart';
import '../../../core/theme/skilient_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/profile_controllers.dart';
import '../data/profile_models.dart';

/// Main Settings & Privacy screen at `/settings`.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.skl;
    final state = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings & Privacy')),
      body: RefreshIndicator(
        onRefresh: controller.load,
        child: _buildBody(context, ref, state, controller, themeMode, c),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    SettingsState state,
    SettingsController controller,
    ThemeMode themeMode,
    SkilientColors c,
  ) {
    if (state.loading && state.data == null) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          SkeletonLoader(height: 120, radius: SkilientRadii.card),
          SizedBox(height: 14),
          SkeletonLoader(height: 160, radius: SkilientRadii.card),
          SizedBox(height: 14),
          SkeletonLoader(height: 140, radius: SkilientRadii.card),
        ],
      );
    }

    final data = state.data;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
      children: [
        if (state.error != null) ...[
          RefusalBanner(message: state.error!, onRetry: controller.load),
          const SizedBox(height: 12),
        ],

        // Appearance
        SkilientCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Theme', style: context.sklText.titleMedium),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  SkilientPill(
                    label: 'Light',
                    selected: themeMode == ThemeMode.light,
                    onTap: () => ref
                        .read(themeModeProvider.notifier)
                        .setMode(ThemeMode.light),
                  ),
                  SkilientPill(
                    label: 'Dark',
                    selected: themeMode == ThemeMode.dark,
                    onTap: () => ref
                        .read(themeModeProvider.notifier)
                        .setMode(ThemeMode.dark),
                  ),
                  SkilientPill(
                    label: 'System',
                    selected: themeMode == ThemeMode.system,
                    onTap: () => ref
                        .read(themeModeProvider.notifier)
                        .setMode(ThemeMode.system),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Privacy controls
        if (data != null) ...[
          SkilientCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Privacy', style: context.sklText.titleMedium),
                const SizedBox(height: 4),
                Text(
                  'Profiles are always university-gated and never indexed publicly.',
                  style: context.sklText.bodySmall,
                ),
                const SizedBox(height: 12),
                Text('Who can view your full profile',
                    style: context.sklText.labelMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (key, label) in const [
                      ('friends', 'Friends only'),
                      ('university', 'My university'),
                      ('global', 'All universities'),
                    ])
                      SkilientPill(
                        label: label,
                        selected: data.profile.visibility == key,
                        onTap: state.saving
                            ? null
                            : () => controller.setVisibility(key),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Hide from leaderboards'),
                  subtitle: const Text(
                    'Your score still updates privately, without appearing on public boards.',
                  ),
                  value: data.profile.leaderboardOptOut,
                  onChanged: state.saving
                      ? null
                      : (v) => controller.setLeaderboardOptOut(v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Visible to verified recruiters'),
                  subtitle: const Text(
                    'Allow verified employers to find your profile when recruiting is open.',
                  ),
                  value: data.profile.recruiterVisible,
                  onChanged: state.saving
                      ? null
                      : (v) => controller.setRecruiterVisible(v),
                ),
                Divider(height: 20, color: c.hairline),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Blocked accounts (${data.blocks.length})'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _openRelationsSheet(
                    context,
                    title: 'Blocked accounts',
                    items: data.blocks,
                    actionLabel: 'Unblock',
                    onAction: controller.unblock,
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Muted accounts (${data.mutes.length})'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _openRelationsSheet(
                    context,
                    title: 'Muted accounts',
                    items: data.mutes,
                    actionLabel: 'Unmute',
                    onAction: controller.unmute,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Sub-settings links
        SkilientCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _SettingsNavTile(
                icon: SkilientIcons.lock,
                title: 'Security & MFA',
                subtitle: 'Authenticator app, backup codes, and active sessions',
                onTap: () => context.push('/settings/security'),
              ),
              Divider(height: 1, indent: 56, color: c.hairline),
              _SettingsNavTile(
                icon: SkilientIcons.chat,
                title: 'Chat Preferences',
                subtitle: 'Direct message policy, presence, and read receipts',
                onTap: () => context.push('/settings/chat'),
              ),
              Divider(height: 1, indent: 56, color: c.hairline),
              _SettingsNavTile(
                icon: SkilientIcons.link,
                title: 'GitHub Connection',
                subtitle: 'Sync repositories and manage excluded repos',
                onTap: () => context.push('/settings/github'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Email notification preferences
        if (data != null && data.emailCategories.isNotEmpty) ...[
          SkilientCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Email Notifications', style: context.sklText.titleMedium),
                const SizedBox(height: 10),
                for (int i = 0; i < data.emailCategories.length; i++) ...[
                  if (i > 0) Divider(height: 18, color: c.hairline),
                  _EmailPrefRow(
                    item: data.emailCategories[i],
                    busy: state.saving,
                    onSelect: (ch) => controller.setEmailPref(
                      data.emailCategories[i].category,
                      ch,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Account danger zone
        SkilientCard(
          borderColor: c.errorInk.withValues(alpha: 0.35),
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(SkilientIcons.warning, color: c.errorInk),
            title: Text(
              'Delete Account',
              style: context.sklText.titleMedium?.copyWith(color: c.errorInk),
            ),
            subtitle: const Text(
              'Schedule permanent account deletion with a 14-day recovery window.',
            ),
            trailing: Icon(Icons.chevron_right_rounded, color: c.errorInk),
            onTap: () => context.push('/settings/account/delete'),
          ),
        ),
      ],
    );
  }

  Future<void> _openRelationsSheet(
    BuildContext context, {
    required String title,
    required List<RelationUserItem> items,
    required String actionLabel,
    required Future<void> Function(String username) onAction,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: ctx.sklText.headlineSmall),
            const SizedBox(height: 12),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'None at the moment.',
                  style: ctx.sklText.bodyMedium?.copyWith(color: ctx.skl.muted),
                ),
              )
            else
              for (final item in items)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    item.fullName.isNotEmpty ? item.fullName : item.username,
                  ),
                  subtitle: Text('@${item.username}'),
                  trailing: TextButton(
                    onPressed: () async {
                      await onAction(item.username);
                      if (ctx.mounted) Navigator.of(ctx).pop();
                    },
                    child: Text(actionLabel),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _SettingsNavTile extends StatelessWidget {
  const _SettingsNavTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return ListTile(
      leading: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: c.surfaceSunk,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: c.accentFill),
      ),
      title: Text(title, style: context.sklText.titleMedium),
      subtitle: Text(subtitle, style: context.sklText.bodySmall),
      trailing: Icon(Icons.chevron_right_rounded, color: c.muted),
      onTap: onTap,
    );
  }
}

class _EmailPrefRow extends StatelessWidget {
  const _EmailPrefRow({
    required this.item,
    required this.busy,
    required this.onSelect,
  });

  final EmailNotifCategory item;
  final bool busy;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(item.label, style: context.sklText.titleSmall),
        if (item.description.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(item.description, style: context.sklText.bodySmall),
        ],
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            if (item.allowInstant)
              SkilientPill(
                label: 'Instant',
                selected: item.channel == 'EMAIL_CHANNEL_INSTANT_EMAIL',
                onTap: busy
                    ? null
                    : () => onSelect('EMAIL_CHANNEL_INSTANT_EMAIL'),
              ),
            SkilientPill(
              label: 'Daily digest',
              selected: item.channel == 'EMAIL_CHANNEL_DIGEST',
              onTap: busy ? null : () => onSelect('EMAIL_CHANNEL_DIGEST'),
            ),
            SkilientPill(
              label: 'Off',
              selected: item.channel == 'EMAIL_CHANNEL_OFF',
              onTap: busy ? null : () => onSelect('EMAIL_CHANNEL_OFF'),
            ),
          ],
        ),
      ],
    );
  }
}
