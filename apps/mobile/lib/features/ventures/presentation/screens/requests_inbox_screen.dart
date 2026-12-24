import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/skilient_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../data/ventures_models.dart';
import '../controllers/ventures_controllers.dart';
import '../widgets/venture_status_badge.dart';

/// Requests Inbox (`/ventures/requests`) with two tabs:
/// 1. Incoming Applications (for ventures you lead: Approve / Decline)
/// 2. Invitations & My Applications (Accept / Decline / Withdraw)
class RequestsInboxScreen extends ConsumerWidget {
  const RequestsInboxScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(requestsInboxProvider);
    final controller = ref.read(requestsInboxProvider.notifier);
    final c = context.skl;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Requests'),
          bottom: TabBar(
            labelColor: c.ink,
            unselectedLabelColor: c.muted,
            indicatorColor: c.accentFill,
            tabs: [
              Tab(
                text: state.data.pendingIncomingCount > 0
                    ? 'Incoming (${state.data.pendingIncomingCount})'
                    : 'Incoming',
              ),
              Tab(
                text: state.data.pendingInvitesAndSentCount > 0
                    ? 'Invites & Sent (${state.data.pendingInvitesAndSentCount})'
                    : 'Invites & Sent',
              ),
            ],
          ),
        ),
        body: Column(
          children: [
            if (state.actionError != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: RefusalBanner(
                  message: state.actionError!,
                  onDismiss: controller.clearActionError,
                ),
              ),
            Expanded(
              child: TabBarView(
                children: [
                  RefreshIndicator(
                    color: c.accentFill,
                    onRefresh: controller.load,
                    child: _IncomingTab(
                      state: state,
                      controller: controller,
                    ),
                  ),
                  RefreshIndicator(
                    color: c.accentFill,
                    onRefresh: controller.load,
                    child: _InvitesAndSentTab(
                      state: state,
                      controller: controller,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IncomingTab extends StatelessWidget {
  const _IncomingTab({
    required this.state,
    required this.controller,
  });

  final RequestsInboxState state;
  final RequestsInboxController controller;

  @override
  Widget build(BuildContext context) {
    if (state.loading && state.data.incoming.isEmpty) {
      return ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: 3,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, _) => const VentureCardSkeleton(),
      );
    }

    if (state.error != null && state.data.incoming.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          RefusalBanner(
            title: 'Could not load requests',
            message: state.error!,
            onRetry: controller.load,
          ),
        ],
      );
    }

    if (state.data.incoming.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          EmptyStateView(
            icon: Icons.inbox_outlined,
            title: 'No incoming applications',
            body:
                'When students apply to ventures you lead, you can approve or decline them here.',
            actionLabel: 'Start a venture',
            onAction: () => context.push('/ventures/new'),
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      itemCount: state.data.incoming.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final app = state.data.incoming[index];
        return _ApplicationCard(
          app: app,
          isIncoming: true,
          busy: state.isBusy(app.id),
          onApprove: () => controller.decideApplication(app.id, accept: true),
          onDecline: (note) => controller.decideApplication(
            app.id,
            accept: false,
            declineNote: note,
          ),
          onReply: (body) => controller.addMessage(app.id, body),
        );
      },
    );
  }
}

class _InvitesAndSentTab extends StatelessWidget {
  const _InvitesAndSentTab({
    required this.state,
    required this.controller,
  });

  final RequestsInboxState state;
  final RequestsInboxController controller;

  @override
  Widget build(BuildContext context) {
    if (state.loading &&
        state.data.invites.isEmpty &&
        state.data.sent.isEmpty) {
      return ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: 3,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, _) => const VentureCardSkeleton(),
      );
    }

    if (state.error != null &&
        state.data.invites.isEmpty &&
        state.data.sent.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          RefusalBanner(
            title: 'Could not load invitations',
            message: state.error!,
            onRetry: controller.load,
          ),
        ],
      );
    }

    if (state.data.invites.isEmpty && state.data.sent.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          EmptyStateView(
            icon: Icons.mail_outline_rounded,
            title: 'No invitations or applications',
            body:
                'Invites from venture leads and applications you send will appear here.',
            actionLabel: 'Browse ventures',
            onAction: () => context.go('/ventures'),
          ),
        ],
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        if (state.data.invites.isNotEmpty) ...[
          Text('Invitations', style: context.sklText.titleMedium),
          const SizedBox(height: 10),
          for (final inv in state.data.invites) ...[
            _InviteCard(
              invite: inv,
              busy: state.isBusy(inv.id),
              onAccept: () => controller.respondInvite(inv.id, accept: true),
              onDecline: () => controller.respondInvite(inv.id, accept: false),
            ),
            const SizedBox(height: 12),
          ],
        ],
        if (state.data.sent.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text('My applications', style: context.sklText.titleMedium),
          const SizedBox(height: 10),
          for (final app in state.data.sent) ...[
            _ApplicationCard(
              app: app,
              isIncoming: false,
              busy: state.isBusy(app.id),
              onWithdraw: () => controller.withdrawApplication(app.id),
              onReply: (body) => controller.addMessage(app.id, body),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ],
    );
  }
}

class _InviteCard extends StatelessWidget {
  const _InviteCard({
    required this.invite,
    required this.busy,
    required this.onAccept,
    required this.onDecline,
  });

  final RequestInvite invite;
  final bool busy;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return SkilientCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              RequestStatusBadge(status: invite.isPending ? 'pending' : invite.status),
              const SizedBox(width: 8),
              Text(
                VentureLabels.typeLabel(invite.ventureType).toUpperCase(),
                style: SkilientTypography.mono(fontSize: 10.5, color: c.muted),
              ),
              const Spacer(),
              Text(
                formatVentureDate(invite.createdAt),
                style: context.sklText.bodySmall?.copyWith(color: c.faint),
              ),
            ],
          ),
          const SizedBox(height: 10),
          InkWell(
            onTap: invite.ventureId.isNotEmpty
                ? () => context.push('/ventures/${invite.ventureId}')
                : null,
            child: Text(
              invite.ventureTitle.isNotEmpty ? invite.ventureTitle : 'Venture invitation',
              style: context.sklText.titleMedium,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Invited by ${invite.inviterName}',
            style: context.sklText.bodySmall?.copyWith(color: c.muted),
          ),
          if (invite.isPending) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                SkilientButton(
                  label: 'Accept',
                  size: SkilientButtonSize.compact,
                  loading: busy,
                  onPressed: busy ? null : onAccept,
                ),
                const SizedBox(width: 8),
                SkilientButton(
                  label: 'Decline',
                  variant: SkilientButtonVariant.secondary,
                  size: SkilientButtonSize.compact,
                  onPressed: busy ? null : onDecline,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ApplicationCard extends StatefulWidget {
  const _ApplicationCard({
    required this.app,
    required this.isIncoming,
    required this.busy,
    this.onApprove,
    this.onDecline,
    this.onWithdraw,
    required this.onReply,
  });

  final RequestApplication app;
  final bool isIncoming;
  final bool busy;
  final VoidCallback? onApprove;
  final void Function(String? note)? onDecline;
  final VoidCallback? onWithdraw;
  final Future<bool> Function(String body) onReply;

  @override
  State<_ApplicationCard> createState() => _ApplicationCardState();
}

class _ApplicationCardState extends State<_ApplicationCard> {
  final _replyController = TextEditingController();
  bool _showReplyBox = false;

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  Future<void> _promptDecline() async {
    final noteController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Decline application'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Decline ${widget.app.otherName}\'s application? You can include an optional note.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: noteController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Optional note to applicant',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          SkilientButton(
            label: 'Decline',
            variant: SkilientButtonVariant.signal,
            size: SkilientButtonSize.compact,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
    final note = noteController.text.trim();
    noteController.dispose();
    if (confirmed == true) {
      widget.onDecline?.call(note.isEmpty ? null : note);
    }
  }

  Future<void> _sendReply() async {
    final body = _replyController.text.trim();
    if (body.isEmpty) return;
    final ok = await widget.onReply(body);
    if (ok && mounted) {
      _replyController.clear();
      setState(() => _showReplyBox = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final app = widget.app;

    return SkilientCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              RequestStatusBadge(status: app.status),
              if (app.roleTitle.isNotEmpty) ...[
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    app.roleTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SkilientTypography.ui(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: c.muted,
                    ),
                  ),
                ),
              ],
              const Spacer(),
              Text(
                formatVentureDate(app.createdAt),
                style: context.sklText.bodySmall?.copyWith(color: c.faint),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              SkilientAvatar(
                name: app.otherName,
                imageUrl: app.otherAvatarUrl,
                size: 36,
                onTap: app.otherUsername.isNotEmpty
                    ? () => context.push('/u/${app.otherUsername}')
                    : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: app.ventureId.isNotEmpty
                          ? () => context.push('/ventures/${app.ventureId}')
                          : null,
                      child: Text(
                        app.ventureTitle,
                        style: context.sklText.titleMedium,
                      ),
                    ),
                    Text(
                      widget.isIncoming
                          ? 'Applicant: ${app.otherName}'
                          : 'Lead: ${app.otherName}',
                      style:
                          context.sklText.bodySmall?.copyWith(color: c.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (app.message.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(app.message, style: context.sklText.bodyMedium),
          ],
          if (app.answers.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: c.surfaceSunk,
                borderRadius: SkilientRadii.wellBorder,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final ans in app.answers) ...[
                    Text(
                      ans.question,
                      style: context.sklText.labelMedium
                          ?.copyWith(color: c.muted),
                    ),
                    const SizedBox(height: 2),
                    Text(ans.answer, style: context.sklText.bodySmall),
                    if (ans != app.answers.last) const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
          ],
          if (app.messages.isNotEmpty) ...[
            const SizedBox(height: 10),
            for (final msg in app.messages)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  '${msg.isMine ? 'You' : app.otherName}: ${msg.body}',
                  style: context.sklText.bodySmall?.copyWith(color: c.muted),
                ),
              ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (widget.isIncoming && app.isPending) ...[
                SkilientButton(
                  label: 'Approve',
                  size: SkilientButtonSize.compact,
                  loading: widget.busy,
                  onPressed: widget.busy ? null : widget.onApprove,
                ),
                SkilientButton(
                  label: 'Decline',
                  variant: SkilientButtonVariant.secondary,
                  size: SkilientButtonSize.compact,
                  onPressed: widget.busy ? null : _promptDecline,
                ),
              ],
              if (!widget.isIncoming && app.isPending)
                SkilientButton(
                  label: 'Withdraw',
                  variant: SkilientButtonVariant.secondary,
                  size: SkilientButtonSize.compact,
                  loading: widget.busy,
                  onPressed: widget.busy ? null : widget.onWithdraw,
                ),
              if (app.isPending)
                SkilientButton(
                  label: _showReplyBox ? 'Hide note' : 'Message',
                  variant: SkilientButtonVariant.ghost,
                  size: SkilientButtonSize.compact,
                  onPressed: () =>
                      setState(() => _showReplyBox = !_showReplyBox),
                ),
            ],
          ),
          if (_showReplyBox) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _replyController,
                    decoration: const InputDecoration(
                      hintText: 'Write a quick note...',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SkilientButton(
                  label: 'Send',
                  size: SkilientButtonSize.compact,
                  loading: widget.busy,
                  onPressed: widget.busy ? null : _sendReply,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
