import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/providers.dart';
import '../../../../core/theme/skilient_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../data/ventures_models.dart';
import '../controllers/ventures_controllers.dart';
import '../sheets/venture_sheets.dart';
import '../widgets/venture_status_badge.dart';

Future<void> _openExternalUrl(BuildContext context, String rawUrl) async {
  final uri = Uri.tryParse(rawUrl);
  if (uri == null) return;
  try {
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open link on this device.')),
      );
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open link on this device.')),
      );
    }
  }
}

/// Venture Detail screen (`/ventures/:id`) with Overview, Team, Contributions,
/// Deliverables, Updates, and (for owners) Manage tabs.
class VentureDetailScreen extends ConsumerWidget {
  const VentureDetailScreen({
    super.key,
    required this.ventureId,
  });

  final String ventureId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(ventureDetailProvider(ventureId));
    final controller = ref.read(ventureDetailProvider(ventureId).notifier);
    final currentUserId = ref.watch(sessionProvider).shell?.me.userId ?? '';

    if (state.loading && state.detail == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Venture')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: const [
            VentureCardSkeleton(),
            SizedBox(height: 12),
            VentureCardSkeleton(),
          ],
        ),
      );
    }

    if (state.notFound || state.detail == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Venture')),
        body: state.error != null
            ? Padding(
                padding: const EdgeInsets.all(16),
                child: RefusalBanner(
                  title: 'Venture unavailable',
                  message: state.error!,
                  onRetry: controller.load,
                ),
              )
            : EmptyStateView(
                icon: SkilientIcons.ventures,
                title: 'Venture not found',
                body:
                    'This venture may be unlisted, private to another university, or no longer available.',
                actionLabel: 'Back to Ventures',
                onAction: () => context.go('/ventures'),
              ),
      );
    }

    final detail = state.detail!;

    if (detail.byLinkOnly) {
      return Scaffold(
        appBar: AppBar(title: Text(detail.title)),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _VentureHeaderCard(
              detail: detail,
              controller: controller,
              busy: state.busyAction,
            ),
            const SizedBox(height: 14),
            const SkilientCard(
              variant: SkilientCardVariant.subtle,
              padding: EdgeInsets.all(16),
              child: Text(
                'You opened this unlisted venture by its link. New members join by invitation from the venture lead.',
              ),
            ),
          ],
        ),
      );
    }

    final tabs = <Tab>[
      const Tab(text: 'Overview'),
      Tab(text: 'Team (${detail.memberCount})'),
      Tab(text: 'Contributions (${detail.contributions.length})'),
      Tab(text: 'Deliverables (${detail.deliverablesCount})'),
      Tab(text: 'Updates (${detail.updatesCount})'),
      if (detail.isOwner) const Tab(text: 'Manage'),
    ];

    final c = context.skl;

    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            detail.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            if (detail.isMember)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: TextButton.icon(
                  onPressed: () => _handleOpenChat(context, detail, controller),
                  icon: const Icon(SkilientIcons.chat, size: 18),
                  label: const Text('Chat'),
                ),
              ),
            PopupMenuButton<String>(
              icon: const Icon(SkilientIcons.more),
              onSelected: (value) => _handleMenuAction(
                context,
                value,
                detail,
                controller,
              ),
              itemBuilder: (_) => [
                if (!detail.isOwner)
                  const PopupMenuItem(
                    value: 'report',
                    child: Text('Report venture'),
                  ),
                if (detail.isMember && !detail.isOwner && detail.isActive)
                  const PopupMenuItem(
                    value: 'leave',
                    child: Text('Leave venture'),
                  ),
              ],
            ),
          ],
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _VentureHeaderCard(
                    detail: detail,
                    controller: controller,
                    busy: state.busyAction,
                  ),
                  if (state.actionError != null) ...[
                    const SizedBox(height: 10),
                    RefusalBanner(
                      message: state.actionError!,
                      onDismiss: controller.clearActionError,
                    ),
                  ],
                ],
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: c.surface,
                border: Border(bottom: BorderSide(color: c.hairline)),
              ),
              child: TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                labelColor: c.ink,
                unselectedLabelColor: c.muted,
                indicatorColor: c.accentFill,
                tabs: tabs,
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _OverviewTab(
                    detail: detail,
                    controller: controller,
                    onOpenChat: () =>
                        _handleOpenChat(context, detail, controller),
                  ),
                  _TeamTab(
                    detail: detail,
                    currentUserId: currentUserId,
                    controller: controller,
                  ),
                  _ContributionsTab(
                    detail: detail,
                    currentUserId: currentUserId,
                    controller: controller,
                  ),
                  _DeliverablesTab(
                    detail: detail,
                    currentUserId: currentUserId,
                    controller: controller,
                  ),
                  _UpdatesTab(
                    detail: detail,
                    controller: controller,
                  ),
                  if (detail.isOwner)
                    _ManageTab(
                      detail: detail,
                      controller: controller,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleOpenChat(
    BuildContext context,
    VentureDetailData detail,
    VentureDetailController controller,
  ) async {
    final threadId = detail.chatThreadId.isNotEmpty
        ? detail.chatThreadId
        : await controller.resolveChatThreadId();
    if (!context.mounted) return;
    if (threadId != null && threadId.isNotEmpty) {
      context.push('/chat/$threadId');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Venture chat is available once teammates join.'),
        ),
      );
    }
  }

  Future<void> _handleMenuAction(
    BuildContext context,
    String action,
    VentureDetailData detail,
    VentureDetailController controller,
  ) async {
    if (action == 'report') {
      final reported = await ReportSheet.show(
        context,
        targetType: 'venture',
        targetId: detail.id,
      );
      if (reported == true && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Report submitted.')),
        );
      }
    } else if (action == 'leave') {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Leave venture'),
          content: Text(
            'Leave ${detail.title}? Your past entries remain on the log but stop counting toward team verification.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            SkilientButton(
              label: 'Leave',
              variant: SkilientButtonVariant.signal,
              size: SkilientButtonSize.compact,
              onPressed: () => Navigator.of(ctx).pop(true),
            ),
          ],
        ),
      );
      if (ok == true) {
        await controller.leaveVenture();
      }
    }
  }
}


// ---------------------------------------------------------------------------
// Header Card
// ---------------------------------------------------------------------------

class _VentureHeaderCard extends StatelessWidget {
  const _VentureHeaderCard({
    required this.detail,
    required this.controller,
    required this.busy,
  });

  final VentureDetailData detail;
  final VentureDetailController controller;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final verifiedCount = detail.verifiedContributionsCount;

    return SkilientCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              VentureStatusBadge(status: detail.status),
              Text(
                VentureLabels.typeLabel(detail.type).toUpperCase(),
                style: SkilientTypography.mono(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: c.muted,
                ),
              ),
              if (detail.stage.isNotEmpty)
                Text(
                  '· ${VentureLabels.stageLabel(detail.stage)}',
                  style: SkilientTypography.mono(fontSize: 11, color: c.muted),
                ),
              Text(
                '· ${VentureLabels.visibilityLabel(detail.visibility)}',
                style: SkilientTypography.mono(fontSize: 11, color: c.muted),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(detail.title, style: context.sklText.headlineSmall),
          const SizedBox(height: 6),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (detail.owner != null)
                Text(
                  'Led by ${detail.owner!.fullName}',
                  style: context.sklText.bodySmall?.copyWith(color: c.muted),
                ),
              Text(
                '${detail.memberCount} of ${detail.teamSize} members',
                style: context.sklText.bodySmall?.copyWith(color: c.muted),
              ),
              if (detail.visibility == 'public')
                Text(
                  '${detail.followerCount} ${detail.followerCount == 1 ? 'follower' : 'followers'}',
                  style: context.sklText.bodySmall?.copyWith(color: c.muted),
                ),
            ],
          ),
          if (verifiedCount > 0 || detail.verifiedContributorsCount > 0) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                if (verifiedCount > 0)
                  VerifiedChip(
                    label:
                        '$verifiedCount verified ${verifiedCount == 1 ? 'contribution' : 'contributions'}',
                    compact: true,
                  ),
                if (detail.verifiedContributorsCount > 0)
                  VerifiedChip(
                    label:
                        '${detail.verifiedContributorsCount} verified ${detail.verifiedContributorsCount == 1 ? 'contributor' : 'contributors'}',
                    compact: true,
                  ),
              ],
            ),
          ],
          if (detail.pendingInviteId.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: c.selectedBg,
                borderRadius: SkilientRadii.wellBorder,
                border: Border.all(color: c.selectedBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'You are invited to join this venture.',
                    style: context.sklText.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      SkilientButton(
                        label: 'Accept invite',
                        size: SkilientButtonSize.compact,
                        loading: busy,
                        onPressed: () =>
                            controller.respondPendingInvite(accept: true),
                      ),
                      const SizedBox(width: 8),
                      SkilientButton(
                        label: 'Decline',
                        variant: SkilientButtonVariant.secondary,
                        size: SkilientButtonSize.compact,
                        onPressed: busy
                            ? null
                            : () =>
                                controller.respondPendingInvite(accept: false),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (detail.isMember && detail.chatThreadId.isNotEmpty)
                SkilientButton(
                  label: 'Venture Chat',
                  icon: SkilientIcons.chat,
                  size: SkilientButtonSize.compact,
                  onPressed: () => context.push('/chat/${detail.chatThreadId}'),
                ),
              if (!detail.isMember && detail.visibility == 'public')
                SkilientButton(
                  label: detail.following ? 'Following' : 'Follow',
                  variant: detail.following
                      ? SkilientButtonVariant.secondary
                      : SkilientButtonVariant.primary,
                  size: SkilientButtonSize.compact,
                  onPressed: controller.toggleFollow,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Tab 1: Overview
// ---------------------------------------------------------------------------

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({
    required this.detail,
    required this.controller,
    required this.onOpenChat,
  });

  final VentureDetailData detail;
  final VentureDetailController controller;
  final VoidCallback onOpenChat;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final openRoles = detail.roles.where((r) => r.isOpen).toList();
    final canApply = !detail.isMember &&
        detail.isActive &&
        detail.pendingApplicationId.isEmpty &&
        detail.pendingInviteId.isEmpty &&
        !detail.teamFull;

    return RefreshIndicator(
      color: c.accentFill,
      onRefresh: controller.load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
        children: [
          SkilientCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Overview', style: context.sklText.titleMedium),
                if (detail.ideaId.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () => context.push('/ideas/${detail.ideaId}'),
                    child: Text(
                      detail.ideaAuthorName.isNotEmpty
                          ? 'Started from project idea by ${detail.ideaAuthorName}'
                          : 'Started from a project idea',
                      style: context.sklText.bodySmall?.copyWith(
                        color: c.accentFill,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Text(detail.description, style: context.sklText.bodyMedium),
                if (detail.repoFullName.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  InkWell(
                    onTap: () => _openExternalUrl(
                      context,
                      'https://github.com/${detail.repoFullName}',
                    ),
                    borderRadius: SkilientRadii.wellBorder,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: c.surfaceSunk,
                        borderRadius: SkilientRadii.wellBorder,
                        border: Border.all(color: c.glassBorder),
                      ),
                      child: Row(
                        children: [
                          Icon(SkilientIcons.link, size: 18, color: c.accentFill),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'github.com/${detail.repoFullName}',
                              style: SkilientTypography.mono(
                                fontSize: 12.5,
                                color: c.ink,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Icon(Icons.open_in_new_rounded,
                              size: 16, color: c.muted),
                        ],
                      ),
                    ),
                  ),
                ],
                if (detail.pitchUrl.isNotEmpty ||
                    detail.affiliation.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  if (detail.pitchUrl.isNotEmpty)
                    InkWell(
                      onTap: () => _openExternalUrl(context, detail.pitchUrl),
                      child: Text(
                        'Open pitch deck',
                        style: context.sklText.labelLarge?.copyWith(
                          color: c.accentFill,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  if (detail.affiliation.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Programme: ${detail.affiliation}',
                      style: context.sklText.bodySmall?.copyWith(color: c.muted),
                    ),
                  ],
                ],
                if (detail.skills.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text('Skills needed', style: context.sklText.labelLarge),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final s in detail.skills) SkillChip(label: s.name),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (detail.isMember) ...[
            const SizedBox(height: 12),
            SkilientCard(
              variant: SkilientCardVariant.subtle,
              padding: const EdgeInsets.all(14),
              onTap: onOpenChat,
              child: Row(
                children: [
                  Icon(SkilientIcons.chatFill, size: 22, color: c.accentFill),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Open Venture Chat',
                            style: context.sklText.titleSmall),
                        Text(
                          'Coordinate tasks, commits, and proof with your team.',
                          style: context.sklText.bodySmall
                              ?.copyWith(color: c.muted),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: c.muted),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          SkilientCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Open roles', style: context.sklText.titleMedium),
                    const Spacer(),
                    if (canApply && detail.roles.isEmpty)
                      SkilientButton(
                        label: 'Apply to join',
                        size: SkilientButtonSize.compact,
                        onPressed: () => _openApplySheet(context, openRoles),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                if (detail.pendingApplicationId.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: c.surfaceSunk,
                      borderRadius: SkilientRadii.wellBorder,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Your application is pending review.',
                            style: context.sklText.bodySmall,
                          ),
                        ),
                        SkilientButton(
                          label: 'Withdraw',
                          variant: SkilientButtonVariant.secondary,
                          size: SkilientButtonSize.compact,
                          onPressed: controller.withdrawPendingApplication,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                if (detail.roles.isEmpty)
                  Text(
                    'No specific roles listed. Students with matching skills can apply directly.',
                    style: context.sklText.bodyMedium?.copyWith(color: c.muted),
                  )
                else
                  for (final role in detail.roles) ...[
                    Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: c.glassBgSubtle,
                        borderRadius: SkilientRadii.wellBorder,
                        border: Border.all(color: c.glassBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  role.title,
                                  style: context.sklText.titleSmall,
                                ),
                              ),
                              Text(
                                detail.isActive && role.isOpen
                                    ? '${role.openSlots} of ${role.slots} open'
                                    : 'Filled',
                                style: SkilientTypography.mono(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: detail.isActive && role.isOpen
                                      ? c.accentFill
                                      : c.muted,
                                ),
                              ),
                            ],
                          ),
                          if (role.skillNames.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final sk in role.skillNames)
                                  SkillChip(label: sk),
                              ],
                            ),
                          ],
                          if (canApply && role.isOpen) ...[
                            const SizedBox(height: 10),
                            SkilientButton(
                              label: 'Apply for role',
                              size: SkilientButtonSize.compact,
                              onPressed: () => _openApplySheet(
                                context,
                                openRoles,
                                initialRoleId: role.id,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
              ],
            ),
          ),
          if (detail.questions.isNotEmpty && detail.isActive) ...[
            const SizedBox(height: 14),
            SkilientCard(
              variant: SkilientCardVariant.subtle,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Questions for applicants',
                      style: context.sklText.titleSmall),
                  const SizedBox(height: 8),
                  for (var i = 0; i < detail.questions.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        '${i + 1}. ${detail.questions[i].body}',
                        style: context.sklText.bodyMedium,
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            'Started ${formatVentureDate(detail.createdAt)}'
            '${detail.completedAt.isNotEmpty ? ' · Completed ${formatVentureDate(detail.completedAt)}' : ''}',
            style: context.sklText.bodySmall?.copyWith(color: c.faint),
          ),
        ],
      ),
    );
  }

  Future<void> _openApplySheet(
    BuildContext context,
    List<VentureRoleItem> openRoles, {
    String? initialRoleId,
  }) async {
    final submitted = await ApplyRoleSheet.show(
      context,
      ventureTitle: detail.title,
      openRoles: openRoles,
      questions: detail.questions,
      initialRoleId: initialRoleId,
      onSubmit: ({
        required String roleId,
        required String message,
        required List<String> answers,
      }) =>
          controller.applyToVenture(
        roleId: roleId,
        message: message,
        answers: answers,
      ),
    );
    if (submitted == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Application sent.')),
      );
    }
  }
}

// ---------------------------------------------------------------------------
// Tab 2: Team
// ---------------------------------------------------------------------------

class _TeamTab extends StatelessWidget {
  const _TeamTab({
    required this.detail,
    required this.currentUserId,
    required this.controller,
  });

  final VentureDetailData detail;
  final String currentUserId;
  final VentureDetailController controller;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final endorseOpts = detail.endorseOptions;
    final canEndorse =
        detail.canEndorse && endorseOpts != null && endorseOpts.teammates.isNotEmpty;

    return RefreshIndicator(
      color: c.accentFill,
      onRefresh: controller.load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${detail.memberCount} of ${detail.teamSize} members (max ${VentureLabels.maxMembers})',
                  style: context.sklText.bodySmall?.copyWith(color: c.muted),
                ),
              ),
              if (canEndorse)
                SkilientButton(
                  label: 'Endorse teammate',
                  icon: SkilientIcons.verified,
                  variant: SkilientButtonVariant.secondary,
                  size: SkilientButtonSize.compact,
                  onPressed: () => _openEndorseSheet(context, endorseOpts),
                ),
            ],
          ),
          const SizedBox(height: 12),
          for (final member in detail.team) ...[
            _TeamMemberCard(
              member: member,
              isMe: member.userId == currentUserId,
              canManage: detail.isOwner && !detail.isCompleted && !member.isOwner,
              canEndorseThisMember: canEndorse &&
                  endorseOpts.teammates.any((t) => t.userId == member.userId),
              onTapProfile: member.username.isNotEmpty
                  ? () => context.push('/u/${member.username}')
                  : null,
              onEndorse: canEndorse
                  ? () => _openEndorseSheet(
                        context,
                        endorseOpts,
                        initialTeammateId: member.userId,
                      )
                  : null,
              onChangeRole: (newRole) =>
                  controller.setMemberRole(member.userId, newRole),
              onRemove: () => controller.removeMember(member.userId),
              onTransferOwnership: () =>
                  controller.transferOwnership(member.userId),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  Future<void> _openEndorseSheet(
    BuildContext context,
    EndorseOptionsData options, {
    String? initialTeammateId,
  }) async {
    final sent = await EndorseTeammateSheet.show(
      context,
      options: options,
      initialTeammateId: initialTeammateId,
      onSubmit: ({
        required String endorseeId,
        required List<({String skillId, String evidenceId})> items,
        required String note,
      }) =>
          controller.endorseTeammate(
        endorseeId: endorseeId,
        items: items,
        note: note,
      ),
    );
    if (sent == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Endorsement recorded.')),
      );
    }
  }
}

class _TeamMemberCard extends StatelessWidget {
  const _TeamMemberCard({
    required this.member,
    required this.isMe,
    required this.canManage,
    required this.canEndorseThisMember,
    this.onTapProfile,
    this.onEndorse,
    required this.onChangeRole,
    required this.onRemove,
    required this.onTransferOwnership,
  });

  final VentureTeamMember member;
  final bool isMe;
  final bool canManage;
  final bool canEndorseThisMember;
  final VoidCallback? onTapProfile;
  final VoidCallback? onEndorse;
  final ValueChanged<String> onChangeRole;
  final VoidCallback onRemove;
  final VoidCallback onTransferOwnership;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final tierBadge = TierBadge.fromName(member.tier, compact: true);

    return SkilientCard(
      onTap: onTapProfile,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          SkilientAvatar(
            name: member.fullName,
            imageUrl: member.avatarUrl,
            tier: SkilientTier.tryParse(member.tier),
            size: 44,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        member.fullName + (isMe ? ' (you)' : ''),
                        style: context.sklText.titleSmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (tierBadge != null) ...[
                      const SizedBox(width: 6),
                      tierBadge,
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '${member.isOwner ? 'Owner · ' : ''}${VentureLabels.teamRoleLabel(member.teamRole)}'
                  '${member.username.isNotEmpty ? ' · @${member.username}' : ''}',
                  style: context.sklText.bodySmall?.copyWith(color: c.muted),
                ),
              ],
            ),
          ),
          if (canEndorseThisMember && onEndorse != null)
            SkilientButton(
              label: 'Endorse',
              variant: SkilientButtonVariant.ghost,
              size: SkilientButtonSize.compact,
              onPressed: onEndorse,
            ),
          if (canManage)
            PopupMenuButton<String>(
              icon: Icon(SkilientIcons.more, color: c.muted),
              onSelected: (value) {
                if (value.startsWith('role:')) {
                  onChangeRole(value.substring(5));
                } else if (value == 'remove') {
                  onRemove();
                } else if (value == 'transfer') {
                  onTransferOwnership();
                }
              },
              itemBuilder: (_) => [
                for (final r in VentureLabels.allTeamRoles)
                  PopupMenuItem(
                    value: 'role:$r',
                    child: Text('Set role: ${VentureLabels.teamRoleLabel(r)}'),
                  ),
                const PopupMenuDivider(),
                const PopupMenuItem(
                  value: 'transfer',
                  child: Text('Transfer ownership'),
                ),
                const PopupMenuItem(
                  value: 'remove',
                  child: Text('Remove member'),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Tab 3: Contributions
// ---------------------------------------------------------------------------

class _ContributionsTab extends StatelessWidget {
  const _ContributionsTab({
    required this.detail,
    required this.currentUserId,
    required this.controller,
  });

  final VentureDetailData detail;
  final String currentUserId;
  final VentureDetailController controller;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final canLog = detail.isMember && detail.isActive;

    return RefreshIndicator(
      color: c.accentFill,
      onRefresh: controller.load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Peer-verified entries are confirmed by teammates or linked GitHub commits.',
                  style: context.sklText.bodySmall?.copyWith(color: c.muted),
                ),
              ),
              if (canLog) ...[
                const SizedBox(width: 10),
                SkilientButton(
                  label: 'Log work',
                  icon: SkilientIcons.add,
                  size: SkilientButtonSize.compact,
                  onPressed: () => _openLogSheet(context),
                ),
              ],
            ],
          ),
          if (!detail.isActive) ...[
            const SizedBox(height: 12),
            SkilientCard(
              variant: SkilientCardVariant.subtle,
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Icon(SkilientIcons.lock, size: 18, color: c.muted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'This venture is ${detail.isCompleted ? 'completed' : 'abandoned'}, so its contribution log is locked.',
                      style: context.sklText.bodySmall?.copyWith(color: c.muted),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          if (detail.contributions.isEmpty)
            EmptyStateView(
              icon: SkilientIcons.article,
              title: 'No contributions logged yet',
              body: canLog
                  ? 'Log your work and confirm teammates\' entries. Completing a venture needs peer-verified proof from at least 2 members.'
                  : 'The team has not logged any work entries yet.',
              actionLabel: canLog ? 'Log contribution' : null,
              onAction: canLog ? () => _openLogSheet(context) : null,
            )
          else
            for (final entry in detail.contributions) ...[
              _ContributionCard(
                entry: entry,
                isMine: entry.userId == currentUserId,
                canConfirm: detail.isActive &&
                    detail.isMember &&
                    entry.userId != currentUserId &&
                    entry.needsTeammateConfirmation &&
                    !entry.confirmedByMe,
                canDispute: detail.isMember &&
                    entry.userId != currentUserId &&
                    detail.isActive,
                canCorrect: detail.isActive &&
                    detail.isMember &&
                    entry.canBeCorrectedBy(currentUserId),
                onConfirm: () => _confirmEntry(context, entry),
                onDispute: () => _disputeEntry(context, entry),
                onCorrect: () => _openLogSheet(context, correcting: entry),
              ),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }

  Future<void> _openLogSheet(
    BuildContext context, {
    ContributionEntry? correcting,
  }) async {
    final saved = await LogContributionSheet.show(
      context,
      ventureSkills: detail.skills,
      correcting: correcting,
      onSubmit: ({
        required String kind,
        required String description,
        required String evidenceUrl,
        required double hours,
        required List<String> skillIds,
      }) {
        if (correcting != null) {
          return controller.correctContribution(
            originalId: correcting.id,
            kind: kind,
            description: description,
            evidenceUrl: evidenceUrl,
            hours: hours,
            skillIds: skillIds,
          );
        }
        return controller.logContribution(
          kind: kind,
          description: description,
          evidenceUrl: evidenceUrl,
          hours: hours,
          skillIds: skillIds,
        );
      },
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            correcting != null
                ? 'Contribution corrected.'
                : 'Contribution logged.',
          ),
        ),
      );
    }
  }

  Future<void> _confirmEntry(
    BuildContext context,
    ContributionEntry entry,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Confirm ${entry.authorName}\'s work'),
        content: Text(
          'Confirm that ${entry.authorName} completed this work? Peer verification cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          SkilientButton(
            label: 'Confirm',
            size: SkilientButtonSize.compact,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
    if (ok == true) {
      final err = await controller.confirmContribution(entry.currentId);
      if (err == null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Contribution peer-verified.')),
        );
      }
    }
  }

  Future<void> _disputeEntry(
    BuildContext context,
    ContributionEntry entry,
  ) async {
    final disputed = await DisputeContributionSheet.show(
      context,
      authorName: entry.authorName,
      onSubmit: (reason) =>
          controller.disputeContribution(entry.currentId, reason),
    );
    if (disputed == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Dispute sent to Trust review.')),
      );
    }
  }
}

class _ContributionCard extends StatelessWidget {
  const _ContributionCard({
    required this.entry,
    required this.isMine,
    required this.canConfirm,
    required this.canDispute,
    required this.canCorrect,
    required this.onConfirm,
    required this.onDispute,
    required this.onCorrect,
  });

  final ContributionEntry entry;
  final bool isMine;
  final bool canConfirm;
  final bool canDispute;
  final bool canCorrect;
  final VoidCallback onConfirm;
  final VoidCallback onDispute;
  final VoidCallback onCorrect;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return SkilientCard(
      padding: const EdgeInsets.all(15),
      borderColor: entry.verified
          ? c.verifiedInk.withValues(alpha: 0.45)
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                entry.authorName + (isMine ? ' (you)' : ''),
                style: context.sklText.titleSmall,
              ),
              Text(
                '${VentureLabels.contributionKindLabel(entry.kind)} · ${formatVentureDate(entry.createdAt)}'
                '${entry.hours > 0 ? ' · ${entry.hours.toStringAsFixed(entry.hours % 1 == 0 ? 0 : 1)}h' : ''}',
                style: context.sklText.bodySmall?.copyWith(color: c.muted),
              ),
              if (entry.verified)
                VerifiedChip(
                  label: entry.source == 'github' && !entry.beforeVenture
                      ? 'GitHub verified'
                      : 'Peer-verified',
                  compact: true,
                )
              else
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: c.surfaceSunk,
                    borderRadius: SkilientRadii.tagBorder,
                  ),
                  child: Text(
                    entry.source == 'github'
                        ? 'Needs confirmation'
                        : 'Self-reported',
                    style: SkilientTypography.mono(
                      fontSize: 10.5,
                      color: c.muted,
                    ),
                  ),
                ),
              if (entry.isCorrected)
                Text(
                  'Corrected',
                  style: SkilientTypography.mono(fontSize: 10.5, color: c.faint),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(entry.description, style: context.sklText.bodyMedium),
          if (entry.skillNames.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final s in entry.skillNames)
                  SkillChip(label: s, level: entry.verified ? 3 : null),
              ],
            ),
          ],
          if (entry.evidenceUrl.isNotEmpty) ...[
            const SizedBox(height: 10),
            InkWell(
              onTap: () => _openExternalUrl(context, entry.evidenceUrl),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(SkilientIcons.link, size: 15, color: c.accentFill),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      entry.evidenceUrl.replaceFirst(RegExp(r'^https?://'), ''),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SkilientTypography.mono(
                        fontSize: 12,
                        color: c.accentFill,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (canConfirm || canDispute || canCorrect || entry.confirmedByMe) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (canConfirm)
                  SkilientButton(
                    label: 'Confirm',
                    icon: SkilientIcons.check,
                    size: SkilientButtonSize.compact,
                    onPressed: onConfirm,
                  ),
                if (canDispute)
                  SkilientButton(
                    label: 'Dispute',
                    variant: SkilientButtonVariant.secondary,
                    size: SkilientButtonSize.compact,
                    onPressed: onDispute,
                  ),
                if (canCorrect)
                  SkilientButton(
                    label: 'Correct',
                    variant: SkilientButtonVariant.ghost,
                    size: SkilientButtonSize.compact,
                    onPressed: onCorrect,
                  ),
                if (entry.confirmedByMe && entry.needsTeammateConfirmation)
                  Text(
                    'You confirmed this entry',
                    style: context.sklText.bodySmall?.copyWith(
                      color: c.verifiedInk,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Tab 4: Deliverables
// ---------------------------------------------------------------------------

class _DeliverablesTab extends StatelessWidget {
  const _DeliverablesTab({
    required this.detail,
    required this.currentUserId,
    required this.controller,
  });

  final VentureDetailData detail;
  final String currentUserId;
  final VentureDetailController controller;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    if (!detail.isMember) {
      return EmptyStateView(
        icon: SkilientIcons.lock,
        title: detail.deliverablesCount > 0
            ? '${detail.deliverablesCount} ${detail.deliverablesCount == 1 ? 'deliverable' : 'deliverables'}'
            : 'No deliverables yet',
        body: 'Only team members can inspect deliverable links.',
      );
    }

    final canAdd = detail.isActive;

    return RefreshIndicator(
      color: c.accentFill,
      onRefresh: controller.load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'At least 1 deliverable link is required to complete the venture.',
                  style: context.sklText.bodySmall?.copyWith(color: c.muted),
                ),
              ),
              if (canAdd) ...[
                const SizedBox(width: 10),
                SkilientButton(
                  label: 'Add',
                  icon: SkilientIcons.add,
                  size: SkilientButtonSize.compact,
                  onPressed: () => _openAddDeliverable(context),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          if (detail.deliverables.isEmpty)
            EmptyStateView(
              icon: SkilientIcons.link,
              title: 'No deliverables yet',
              body:
                  'Add links to what your team shipped, such as a release, live deployment, or prototype.',
              actionLabel: canAdd ? 'Add deliverable' : null,
              onAction: canAdd ? () => _openAddDeliverable(context) : null,
            )
          else
            for (final item in detail.deliverables) ...[
              SkilientCard(
                padding: const EdgeInsets.all(14),
                borderColor: detail.isCompleted
                    ? c.verifiedInk.withValues(alpha: 0.4)
                    : null,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  item.label,
                                  style: context.sklText.titleSmall,
                                ),
                              ),
                              if (detail.isCompleted) ...[
                                const SizedBox(width: 8),
                                const VerifiedChip(
                                  label: 'Shipped',
                                  compact: true,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          InkWell(
                            onTap: () => _openExternalUrl(context, item.url),
                            child: Text(
                              item.url.replaceFirst(RegExp(r'^https?://'), ''),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: SkilientTypography.mono(
                                fontSize: 12,
                                color: c.accentFill,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Added by ${item.addedByName} · ${formatVentureDate(item.createdAt)}',
                            style: context.sklText.bodySmall
                                ?.copyWith(color: c.muted),
                          ),
                        ],
                      ),
                    ),
                    if (canAdd &&
                        (detail.isOwner || item.addedBy == currentUserId))
                      IconButton(
                        tooltip: 'Remove deliverable',
                        icon: Icon(Icons.delete_outline_rounded,
                            color: c.errorInk),
                        onPressed: () => controller.removeDeliverable(item.id),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }

  Future<void> _openAddDeliverable(BuildContext context) async {
    final ok = await AddDeliverableSheet.show(
      context,
      onSubmit: ({required String label, required String url}) =>
          controller.addDeliverable(label: label, url: url),
    );
    if (ok == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Deliverable added.')),
      );
    }
  }
}

// ---------------------------------------------------------------------------
// Tab 5: Updates
// ---------------------------------------------------------------------------

class _UpdatesTab extends StatelessWidget {
  const _UpdatesTab({
    required this.detail,
    required this.controller,
  });

  final VentureDetailData detail;
  final VentureDetailController controller;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final canPost = detail.isMember && !detail.isAbandoned;

    return RefreshIndicator(
      color: c.accentFill,
      onRefresh: controller.load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
        children: [
          if (canPost) ...[
            Align(
              alignment: Alignment.centerRight,
              child: SkilientButton(
                label: 'Post update',
                icon: SkilientIcons.add,
                size: SkilientButtonSize.compact,
                onPressed: () => _openPostUpdate(context),
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (detail.updates.isEmpty)
            EmptyStateView(
              icon: SkilientIcons.article,
              title: 'No updates yet',
              body: detail.isMember
                  ? 'Share progress milestones with your team and followers.'
                  : 'The team has not posted any progress updates yet.',
              actionLabel: canPost ? 'Post update' : null,
              onAction: canPost ? () => _openPostUpdate(context) : null,
            )
          else
            for (final update in detail.updates) ...[
              SkilientCard(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${update.authorName} · ${formatVentureDate(update.createdAt)}',
                            style: context.sklText.labelMedium
                                ?.copyWith(color: c.muted),
                          ),
                        ),
                        if (update.canDelete)
                          IconButton(
                            tooltip: 'Delete update',
                            visualDensity: VisualDensity.compact,
                            icon: Icon(Icons.delete_outline_rounded,
                                size: 18, color: c.errorInk),
                            onPressed: () => controller.deleteUpdate(update.id),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(update.body, style: context.sklText.bodyMedium),
                    if (update.media.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (var i = 0; i < update.media.length; i++)
                            GestureDetector(
                              onTap: () => FullscreenPhotoViewer.show(
                                context,
                                urls: update.media
                                    .map((m) => m.path)
                                    .toList(),
                                initialIndex: i,
                              ),
                              child: ClipRRect(
                                borderRadius: SkilientRadii.wellBorder,
                                child: CachedNetworkImage(
                                  imageUrl: update.media[i].path,
                                  width: 112,
                                  height: 88,
                                  fit: BoxFit.cover,
                                  errorWidget: (_, _, _) => Container(
                                    width: 112,
                                    height: 88,
                                    color: c.surfaceSunk,
                                    child: Icon(SkilientIcons.imageBroken,
                                        color: c.muted),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }

  Future<void> _openPostUpdate(BuildContext context) async {
    final ok = await PostUpdateSheet.show(
      context,
      onSubmit: ({required body, required media}) =>
          controller.postUpdate(body: body, media: media),
    );
    if (ok == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Update posted.')),
      );
    }
  }
}

// ---------------------------------------------------------------------------
// Tab 6: Manage (Venture Owners / Leads Only)
// ---------------------------------------------------------------------------

class _ManageTab extends StatefulWidget {
  const _ManageTab({
    required this.detail,
    required this.controller,
  });

  final VentureDetailData detail;
  final VentureDetailController controller;

  @override
  State<_ManageTab> createState() => _ManageTabState();
}

class _ManageTabState extends State<_ManageTab> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _pitchUrlController;
  late final TextEditingController _affiliationController;
  late String _visibility;
  late String _stage;
  late int _teamSize;
  late String _selectedRepoId;
  bool _savingDetails = false;

  @override
  void initState() {
    super.initState();
    _syncFromDetail(widget.detail);
  }

  void _syncFromDetail(VentureDetailData d) {
    _titleController = TextEditingController(text: d.title);
    _descriptionController = TextEditingController(text: d.description);
    _pitchUrlController = TextEditingController(text: d.pitchUrl);
    _affiliationController = TextEditingController(text: d.affiliation);
    _visibility = d.visibility;
    _stage = d.stage;
    _teamSize = d.teamSize.clamp(2, VentureLabels.maxMembers);
    _selectedRepoId = d.repoId == '0' ? '' : d.repoId;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _pitchUrlController.dispose();
    _affiliationController.dispose();
    super.dispose();
  }

  Future<void> _saveDetails() async {
    setState(() => _savingDetails = true);
    final err = await widget.controller.updateVentureDetails(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      visibility: _visibility,
      stage: _stage,
      pitchUrl: _pitchUrlController.text.trim(),
      affiliation: _affiliationController.text.trim(),
      skillIds: widget.detail.skills.map((s) => s.id).toList(),
      teamSize: _teamSize,
    );
    if (!mounted) return;
    setState(() => _savingDetails = false);
    if (err == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Venture details updated.')),
      );
    }
  }

  Future<void> _confirmTransition(String to, String title, String body) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          SkilientButton(
            label: 'Confirm',
            variant: to == 'abandoned'
                ? SkilientButtonVariant.signal
                : SkilientButtonVariant.primary,
            size: SkilientButtonSize.compact,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
    if (ok == true) {
      await widget.controller.transitionVenture(to);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final detail = widget.detail;

    if (!detail.isActive) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SkilientCard(
            variant: SkilientCardVariant.subtle,
            padding: const EdgeInsets.all(16),
            child: Text(
              detail.isCompleted
                  ? 'This venture is complete. Details and team are locked, while Updates stay open.'
                  : 'This venture was abandoned. Its page remains available as a record.',
              style: context.sklText.bodyMedium?.copyWith(color: c.muted),
            ),
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
      children: [
        // 1. Status Lifecycle
        SkilientCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Status lifecycle', style: context.sklText.titleMedium),
              const SizedBox(height: 6),
              Text(
                'Move from Recruiting to In progress, then Complete once proof requirements are met.',
                style: context.sklText.bodySmall?.copyWith(color: c.muted),
              ),
              const SizedBox(height: 12),
              if (detail.status == 'in_progress') ...[
                _ReadinessCheckRow(
                  met: detail.memberCount >= 2,
                  label: 'At least 2 members (${detail.memberCount}/2)',
                ),
                _ReadinessCheckRow(
                  met: detail.deliverablesCount >= 1,
                  label:
                      'At least 1 deliverable (${detail.deliverablesCount}/1)',
                ),
                _ReadinessCheckRow(
                  met: detail.verifiedContributorsCount >= 2,
                  label:
                      'Peer-verified proof from 2+ members (${detail.verifiedContributorsCount}/2)',
                  isProof: true,
                ),
                const SizedBox(height: 12),
              ],
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (detail.status == 'recruiting')
                    SkilientButton(
                      label: 'Start building',
                      size: SkilientButtonSize.compact,
                      onPressed: () => _confirmTransition(
                        'in_progress',
                        'Move to In progress',
                        'Your venture will move to In progress while keeping open roles available.',
                      ),
                    )
                  else
                    SkilientButton(
                      label: 'Mark complete',
                      size: SkilientButtonSize.compact,
                      onPressed: () => _confirmTransition(
                        'completed',
                        'Mark venture complete',
                        'Team and details lock and applications close. This cannot be undone.',
                      ),
                    ),
                  SkilientButton(
                    label: 'Abandon venture',
                    variant: SkilientButtonVariant.signal,
                    size: SkilientButtonSize.compact,
                    onPressed: () => _confirmTransition(
                      'abandoned',
                      'Abandon venture',
                      'Applications and invites close. This cannot be undone.',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 2. Invite Classmates
        SkilientCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Invitations', style: context.sklText.titleMedium),
                  const Spacer(),
                  if (detail.memberCount < VentureLabels.maxMembers)
                    SkilientButton(
                      label: 'Invite classmate',
                      icon: SkilientIcons.add,
                      variant: SkilientButtonVariant.secondary,
                      size: SkilientButtonSize.compact,
                      onPressed: () => InviteClassmateSheet.show(
                        context,
                        onSubmit: widget.controller.inviteClassmate,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              if (detail.ownerInvites.isEmpty)
                Text(
                  'No pending invitations.',
                  style: context.sklText.bodySmall?.copyWith(color: c.muted),
                )
              else
                for (final inv in detail.ownerInvites)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text(inv.name),
                    subtitle: inv.username.isNotEmpty
                        ? Text('@${inv.username}')
                        : null,
                    trailing: TextButton(
                      onPressed: () => widget.controller.revokeInvite(inv.id),
                      child: const Text('Cancel'),
                    ),
                  ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 3. Manage Open Roles
        SkilientCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Open roles', style: context.sklText.titleMedium),
                  const Spacer(),
                  if (detail.roles.length < VentureLabels.maxRoles)
                    SkilientButton(
                      label: 'Add role',
                      icon: SkilientIcons.add,
                      variant: SkilientButtonVariant.secondary,
                      size: SkilientButtonSize.compact,
                      onPressed: () => SaveRoleSheet.show(
                        context,
                        availableSkills: detail.skillCatalogue,
                        onSubmit: ({
                          required roleId,
                          required title,
                          required skillIds,
                          required slots,
                        }) =>
                            widget.controller.saveRole(
                          roleId: roleId,
                          title: title,
                          skillIds: skillIds,
                          slots: slots,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              if (detail.roles.isEmpty)
                Text(
                  'No specific roles defined yet.',
                  style: context.sklText.bodySmall?.copyWith(color: c.muted),
                )
              else
                for (final role in detail.roles)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(role.title),
                    subtitle: Text(
                      '${role.filled}/${role.slots} filled'
                      '${role.skillNames.isNotEmpty ? ' · ${role.skillNames.join(', ')}' : ''}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Edit role',
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          onPressed: () => SaveRoleSheet.show(
                            context,
                            availableSkills: detail.skillCatalogue,
                            existing: role,
                            onSubmit: ({
                              required roleId,
                              required title,
                              required skillIds,
                              required slots,
                            }) =>
                                widget.controller.saveRole(
                              roleId: roleId,
                              title: title,
                              skillIds: skillIds,
                              slots: slots,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Close role',
                          icon: Icon(Icons.delete_outline_rounded,
                              size: 18, color: c.errorInk),
                          onPressed: () =>
                              widget.controller.deleteRole(role.id),
                        ),
                      ],
                    ),
                  ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 4. Repository Link
        if (detail.ownerRepos.isNotEmpty) ...[
          SkilientCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('GitHub repository', style: context.sklText.titleMedium),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: detail.ownerRepos
                          .any((r) => r.repoId == _selectedRepoId)
                      ? _selectedRepoId
                      : '',
                  isExpanded: true,
                  items: [
                    const DropdownMenuItem(
                      value: '',
                      child: Text('No linked repository'),
                    ),
                    for (final repo in detail.ownerRepos)
                      DropdownMenuItem(
                        value: repo.repoId,
                        child: Text(repo.fullName),
                      ),
                  ],
                  onChanged: (val) =>
                      setState(() => _selectedRepoId = val ?? ''),
                ),
                const SizedBox(height: 10),
                SkilientButton(
                  label: 'Update repository',
                  variant: SkilientButtonVariant.secondary,
                  size: SkilientButtonSize.compact,
                  onPressed: () => widget.controller.linkRepo(
                    _selectedRepoId.isEmpty ? '0' : _selectedRepoId,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        // 5. Edit Details
        SkilientCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Edit venture details', style: context.sklText.titleMedium),
              const SizedBox(height: 12),
              TextField(
                controller: _titleController,
                maxLength: 80,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _descriptionController,
                maxLines: 4,
                maxLength: 4000,
                decoration: const InputDecoration(labelText: 'Summary'),
              ),
              const SizedBox(height: 12),
              Text('Visibility', style: context.sklText.labelLarge),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final vis in VentureLabels.allVisibilities)
                    SkilientPill(
                      label: VentureLabels.visibilityLabel(vis),
                      selected: _visibility == vis,
                      onTap: () => setState(() => _visibility = vis),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text('Stage', style: context.sklText.labelLarge),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final st in VentureLabels.allStages)
                    SkilientPill(
                      label: VentureLabels.stageLabel(st),
                      selected: _stage == st,
                      onTap: () => setState(() => _stage = st),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text('Team size', style: context.sklText.labelLarge),
                  const Spacer(),
                  IconButton(
                    onPressed: _teamSize > 2
                        ? () => setState(() => _teamSize--)
                        : null,
                    icon: const Icon(Icons.remove_circle_outline_rounded),
                  ),
                  Text('$_teamSize', style: context.sklText.titleMedium),
                  IconButton(
                    onPressed: _teamSize < VentureLabels.maxMembers
                        ? () => setState(() => _teamSize++)
                        : null,
                    icon: const Icon(Icons.add_circle_outline_rounded),
                  ),
                ],
              ),
              if (detail.type == 'startup') ...[
                const SizedBox(height: 10),
                TextField(
                  controller: _pitchUrlController,
                  decoration: const InputDecoration(labelText: 'Pitch deck URL'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _affiliationController,
                  decoration: const InputDecoration(labelText: 'Programme'),
                ),
              ],
              const SizedBox(height: 14),
              SkilientButton(
                label: 'Save details',
                loading: _savingDetails,
                expand: true,
                onPressed: _saveDetails,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReadinessCheckRow extends StatelessWidget {
  const _ReadinessCheckRow({
    required this.met,
    required this.label,
    this.isProof = false,
  });

  final bool met;
  final String label;
  final bool isProof;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final metColor = isProof ? c.verifiedInk : c.successInk;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(
            met ? SkilientIcons.check : Icons.radio_button_unchecked_rounded,
            size: 16,
            color: met ? metColor : c.muted,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: context.sklText.bodySmall?.copyWith(
                color: met ? c.ink : c.muted,
                fontWeight: met ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
