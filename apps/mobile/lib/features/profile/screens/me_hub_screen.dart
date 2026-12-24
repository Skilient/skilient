import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers.dart';
import '../../../core/theme/skilient_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/profile_controllers.dart';
import '../data/profile_repository.dart';

/// Me Hub tab screen at `/me`.
class ProfileHubTabScreen extends ConsumerWidget {
  const ProfileHubTabScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.skl;
    final session = ref.watch(sessionProvider);
    final me = session.shell?.me;
    final badges = ref.watch(shellCountsProvider);
    final themeMode = ref.watch(themeModeProvider);
    final summaryAsync = ref.watch(meHubSummaryProvider);
    final summary = summaryAsync.asData?.value ?? const MeHubSummary();
    final repo = ref.watch(profileRepositoryProvider);

    final fullName = me?.fullName.isNotEmpty == true ? me!.fullName : 'Student';
    final username = me?.username ?? '';
    final university = me?.universityName ?? '';
    final avatarUrl =
        me != null ? repo.resolveAvatarUrl(me.avatarPath) : null;
    final tier = SkilientTier.tryParse(summary.tier);

    final subtitleParts = <String>[
      if (university.isNotEmpty) university,
      if (summary.department.isNotEmpty) summary.department,
      if (summary.graduationYear > 0) 'Class of ${summary.graduationYear}',
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Me'),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => context.push('/notifications'),
            icon: Badge(
              isLabelVisible: badges.notifications > 0,
              label: Text('${badges.notifications}'),
              backgroundColor: c.signal,
              child: const Icon(SkilientIcons.bell),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push('/settings'),
            icon: const Icon(SkilientIcons.settings),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(meHubSummaryProvider);
          await ref.read(sessionProvider.notifier).refreshGateAndShell();
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            // Viewer identity card
            SkilientCard(
              variant: SkilientCardVariant.elevated,
              onTap: username.isNotEmpty
                  ? () => context.push('/u/$username')
                  : null,
              child: Row(
                children: [
                  SkilientAvatar(
                    name: fullName,
                    imageUrl: avatarUrl,
                    tier: tier,
                    size: 58,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                fullName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.sklText.titleLarge,
                              ),
                            ),
                            if (tier != null) ...[
                              const SizedBox(width: 8),
                              TierBadge(tier: tier, compact: true),
                            ],
                          ],
                        ),
                        if (username.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            '@$username',
                            style: SkilientTypography.mono(
                              fontSize: 12.5,
                              color: c.muted,
                            ),
                          ),
                        ],
                        if (subtitleParts.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            subtitleParts.join(' · '),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: context.sklText.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: c.muted,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Appearance switcher (Light / Dark / System)
            SkilientCard(
              variant: SkilientCardVariant.glass,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Appearance',
                    style: context.sklText.titleSmall?.copyWith(color: c.muted),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _ThemeOptionButton(
                          label: 'Light',
                          icon: Icons.light_mode_outlined,
                          selected: themeMode == ThemeMode.light,
                          onTap: () => ref
                              .read(themeModeProvider.notifier)
                              .setMode(ThemeMode.light),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ThemeOptionButton(
                          label: 'Dark',
                          icon: Icons.dark_mode_outlined,
                          selected: themeMode == ThemeMode.dark,
                          onTap: () => ref
                              .read(themeModeProvider.notifier)
                              .setMode(ThemeMode.dark),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ThemeOptionButton(
                          label: 'System',
                          icon: Icons.brightness_auto_outlined,
                          selected: themeMode == ThemeMode.system,
                          onTap: () => ref
                              .read(themeModeProvider.notifier)
                              .setMode(ThemeMode.system),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            _SectionLabel(title: 'Proof & Portfolio'),
            const SizedBox(height: 8),
            _HubGroupCard(
              tiles: [
                _HubTileData(
                  icon: SkilientIcons.verified,
                  title: 'Skills & Evidence',
                  subtitle: 'Verified L1 to L4 skills, repos, and endorsements',
                  onTap: () => context.push('/skills'),
                ),
                _HubTileData(
                  icon: SkilientIcons.certificate,
                  title: 'The Record',
                  subtitle: 'Sealed co-curricular entries and transcripts',
                  onTap: () => context.push('/record'),
                ),
                _HubTileData(
                  icon: SkilientIcons.badge,
                  title: 'Credentials',
                  subtitle: 'Signed event certificates and uploaded proof',
                  onTap: () => context.push('/credentials'),
                ),
                _HubTileData(
                  icon: SkilientIcons.arrowUp,
                  title: 'Score & Tier',
                  subtitle: 'Proof breakdown and 6-tier progression ladder',
                  onTap: () => context.push('/score'),
                ),
                _HubTileData(
                  icon: SkilientIcons.article,
                  title: 'Verified CV',
                  subtitle: 'Signed Ed25519 CV, share links, and PDF export',
                  onTap: () => context.push('/cv'),
                ),
                _HubTileData(
                  icon: SkilientIcons.shield,
                  title: 'Verify Code',
                  subtitle: 'Check any Verified CV or Record certificate code',
                  onTap: () => context.push('/verify'),
                ),
              ],
            ),
            const SizedBox(height: 20),

            _SectionLabel(title: 'Campus & Social'),
            const SizedBox(height: 8),
            _HubGroupCard(
              tiles: [
                _HubTileData(
                  icon: SkilientIcons.ticket,
                  title: 'My Tickets',
                  subtitle: 'Offline QR passes for campus events',
                  onTap: () => context.push('/tickets'),
                ),
                _HubTileData(
                  icon: SkilientIcons.people,
                  title: 'Societies',
                  subtitle: 'University clubs, inductions, and officer tools',
                  onTap: () => context.push('/societies'),
                ),
                _HubTileData(
                  icon: SkilientIcons.calendar,
                  title: 'Events',
                  subtitle: 'Workshops, competitions, and campus sessions',
                  onTap: () => context.push('/events'),
                ),
                _HubTileData(
                  icon: SkilientIcons.profile,
                  title: 'Friends',
                  subtitle: 'Connections, requests, and classmate search',
                  badgeCount: badges.friends,
                  onTap: () => context.push('/friends'),
                ),
                _HubTileData(
                  icon: SkilientIcons.bell,
                  title: 'Notifications',
                  subtitle: 'Updates on work, events, and your Record',
                  badgeCount: badges.notifications,
                  onTap: () => context.push('/notifications'),
                ),
              ],
            ),
            const SizedBox(height: 20),

            _SectionLabel(title: 'Account'),
            const SizedBox(height: 8),
            _HubGroupCard(
              tiles: [
                _HubTileData(
                  icon: SkilientIcons.settings,
                  title: 'Settings',
                  subtitle: 'Privacy, security, chat, and GitHub connection',
                  onTap: () => context.push('/settings'),
                ),
                _HubTileData(
                  icon: SkilientIcons.comment,
                  title: 'Feedback',
                  subtitle: 'Report bugs or share ideas with Skilient',
                  onTap: () => context.push('/feedback'),
                ),
                _HubTileData(
                  icon: SkilientIcons.warning,
                  title: 'Appeals',
                  subtitle: 'Review moderation decisions and submit appeals',
                  onTap: () => context.push('/appeals'),
                ),
                _HubTileData(
                  icon: Icons.logout_rounded,
                  title: 'Sign Out',
                  subtitle: 'Sign out of Skilient on this device',
                  destructive: true,
                  onTap: () => _confirmSignOut(context, ref),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Sign out'),
        content: const Text(
          'You will need to sign in again to access your university profile and Record.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Cancel'),
          ),
          SkilientButton(
            label: 'Sign Out',
            variant: SkilientButtonVariant.signal,
            size: SkilientButtonSize.compact,
            onPressed: () => Navigator.of(dialogCtx).pop(true),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref
          .read(sessionProvider.notifier)
          .signOut(scope: 'SIGN_OUT_SCOPE_LOCAL');
    }
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        title,
        style: context.sklText.titleSmall?.copyWith(color: context.skl.muted),
      ),
    );
  }
}

class _ThemeOptionButton extends StatelessWidget {
  const _ThemeOptionButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return Material(
      color: selected ? c.selectedSolid : c.unselectedBg,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? c.selectedSolid : c.unselectedBorder,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? Colors.white : c.muted,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SkilientTypography.ui(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : c.ink,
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

class _HubTileData {
  const _HubTileData({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badgeCount = 0,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final int badgeCount;
  final bool destructive;
}

class _HubGroupCard extends StatelessWidget {
  const _HubGroupCard({required this.tiles});
  final List<_HubTileData> tiles;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return SkilientCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (int i = 0; i < tiles.length; i++) ...[
            if (i > 0) Divider(height: 1, indent: 56, color: c.hairline),
            _HubTileRow(data: tiles[i]),
          ],
        ],
      ),
    );
  }
}

class _HubTileRow extends StatelessWidget {
  const _HubTileRow({required this.data});
  final _HubTileData data;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final fg = data.destructive ? c.errorInk : c.ink;
    final iconColor = data.destructive ? c.errorInk : c.accentFill;

    return InkWell(
      onTap: data.onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: data.destructive ? c.signalWash : c.surfaceSunk,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(data.icon, size: 18, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.title,
                    style: context.sklText.titleMedium?.copyWith(color: fg),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    data.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.sklText.bodySmall,
                  ),
                ],
              ),
            ),
            if (data.badgeCount > 0) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: c.signal,
                  borderRadius: SkilientRadii.pillBorder,
                ),
                child: Text(
                  '${data.badgeCount}',
                  style: SkilientTypography.mono(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 6),
            ],
            Icon(Icons.chevron_right_rounded, size: 20, color: c.muted),
          ],
        ),
      ),
    );
  }
}
