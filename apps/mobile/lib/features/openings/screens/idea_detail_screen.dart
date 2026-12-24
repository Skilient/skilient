import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/providers.dart';
import '../../../core/theme/skilient_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/ideas_controller.dart';
import '../data/openings_dto.dart';
import '../widgets/idea_widgets.dart';

/// Project Idea detail screen (`/ideas/:id`).
/// Supports full pitch, up/down voting, 1-level comments + replies,
/// report sheet, author Open/Close toggle, and "Start a venture from this idea".
class IdeaDetailScreen extends ConsumerStatefulWidget {
  const IdeaDetailScreen({super.key, required this.ideaId});

  final String ideaId;

  @override
  ConsumerState<IdeaDetailScreen> createState() => _IdeaDetailScreenState();
}

class _IdeaDetailScreenState extends ConsumerState<IdeaDetailScreen> {
  final _commentController = TextEditingController();
  final _replyController = TextEditingController();
  String? _replyingToId;

  @override
  void dispose() {
    _commentController.dispose();
    _replyController.dispose();
    super.dispose();
  }

  Future<void> _submitComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;
    final ok = await ref
        .read(ideaDetailProvider(widget.ideaId).notifier)
        .addComment(text);
    if (ok && mounted) {
      _commentController.clear();
    }
  }

  Future<void> _submitReply(String parentId) async {
    final text = _replyController.text.trim();
    if (text.isEmpty) return;
    final ok = await ref
        .read(ideaDetailProvider(widget.ideaId).notifier)
        .addComment(text, parentId: parentId);
    if (ok && mounted) {
      _replyController.clear();
      setState(() => _replyingToId = null);
    }
  }

  Future<void> _openReferenceLink(String rawUrl) async {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _startVentureFromIdea(IdeaSummaryItem idea) {
    final route = Uri(
      path: '/ventures/new',
      queryParameters: {
        'ideaId': idea.id,
        'idea': idea.id,
      },
    ).toString();
    context.push(
      route,
      extra: {
        'ideaId': idea.id,
        'ideaTitle': idea.title,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(ideaDetailProvider(widget.ideaId));
    final controller = ref.read(ideaDetailProvider(widget.ideaId).notifier);
    final myUserId = ref.watch(sessionProvider).shell?.me.userId ?? '';
    final c = context.skl;

    final detail = state.detail;
    final idea = detail?.idea;
    final isAuthor =
        idea != null && myUserId.isNotEmpty && idea.authorId == myUserId;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Project idea'),
        actions: [
          if (idea != null && !isAuthor)
            IconButton(
              tooltip: 'Report idea',
              icon: const Icon(SkilientIcons.warning),
              onPressed: () async {
                final reported = await ReportSheet.show(
                  context,
                  targetType: 'idea',
                  targetId: idea.id,
                );
                if (reported == true && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Report submitted.')),
                  );
                }
              },
            ),
        ],
      ),
      body: _buildBody(context, state, controller, myUserId, isAuthor, c),
    );
  }

  Widget _buildBody(
    BuildContext context,
    IdeaDetailState state,
    IdeaDetailController controller,
    String myUserId,
    bool isAuthor,
    SkilientColors c,
  ) {
    if (state.loading && state.detail == null) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          SkilientCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonLoader(width: 220, height: 22),
                SizedBox(height: 10),
                SkeletonLoader(width: 140, height: 14),
                SizedBox(height: 16),
                SkeletonLoader(height: 14),
                SizedBox(height: 8),
                SkeletonLoader(height: 14),
                SizedBox(height: 8),
                SkeletonLoader(width: 180, height: 14),
              ],
            ),
          ),
        ],
      );
    }

    if (state.notFound) {
      return EmptyStateView(
        icon: SkilientIcons.idea,
        title: 'Project idea not found',
        body: 'This project idea may have been removed or is unavailable.',
        actionLabel: 'Back to ideas',
        onAction: () => context.go('/ideas'),
      );
    }

    if (state.error != null && state.detail == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: RefusalBanner(
            message: state.error!,
            onRetry: controller.load,
          ),
        ),
      );
    }

    final detail = state.detail;
    if (detail == null) return const SizedBox.shrink();
    final idea = detail.idea;
    final age = formatRelativeAge(idea.createdAt);

    final topComments =
        detail.comments.where((cm) => cm.parentId.isEmpty).toList();
    final repliesByParent = <String, List<IdeaCommentItem>>{};
    for (final cm in detail.comments) {
      if (cm.parentId.isNotEmpty) {
        repliesByParent.putIfAbsent(cm.parentId, () => []).add(cm);
      }
    }

    return RefreshIndicator(
      onRefresh: controller.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 36),
        children: [
          if (state.actionError != null) ...[
            RefusalBanner(
              message: state.actionError!,
              onDismiss: controller.dismissActionError,
            ),
            const SizedBox(height: 12),
          ],
          // Header: Vote control + Title + Author metadata
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IdeaVoteControl(
                score: idea.score,
                myVote: idea.myVote,
                isOwn: isAuthor,
                pending: state.voting,
                onVote: controller.vote,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(idea.title, style: context.sklText.headlineSmall),
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: idea.authorUsername.isNotEmpty
                          ? () => context.push('/u/${idea.authorUsername}')
                          : null,
                      child: Row(
                        children: [
                          SkilientAvatar(
                            name: idea.authorName,
                            imageUrl: idea.authorAvatarUrl,
                            size: 26,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              [
                                idea.authorName,
                                if (idea.universityName.isNotEmpty)
                                  idea.universityName,
                                if (age.isNotEmpty) age,
                              ].join(' · '),
                              style: context.sklText.bodySmall,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        SkilientPill(
                          label: idea.isOpen ? 'Open' : 'Closed',
                          backgroundColor: idea.isOpen
                              ? c.successInk
                                  .withValues(alpha: c.isDark ? 0.18 : 0.12)
                              : c.surfaceSunk,
                          foregroundColor:
                              idea.isOpen ? c.successInk : c.muted,
                          borderColor: (idea.isOpen ? c.successInk : c.muted)
                              .withValues(alpha: 0.35),
                        ),
                        SkilientPill(label: 'Team of ${idea.teamSize}'),
                        if (idea.teamsCount > 0)
                          SkilientPill(
                            label:
                                '${idea.teamsCount} ${idea.teamsCount == 1 ? 'team' : 'teams'} building this',
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Problem / Pitch card + Actions
          SkilientCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(idea.problem, style: context.sklText.bodyLarge),
                if (idea.link.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () => _openReferenceLink(idea.link),
                    borderRadius: SkilientRadii.tagBorder,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(SkilientIcons.link, size: 16, color: c.accentFill),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            idea.link,
                            style: SkilientTypography.ui(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: c.accentFill,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (idea.skills.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final skill in idea.skills)
                        SkillChip(label: skill.name),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                Divider(height: 1, color: c.hairline),
                const SizedBox(height: 14),
                if (idea.isOpen)
                  SkilientButton(
                    label: 'Start a venture from this idea',
                    icon: SkilientIcons.ventures,
                    expand: true,
                    onPressed: () => _startVentureFromIdea(idea),
                  )
                else
                  Text(
                    'This idea is closed to new ventures.',
                    style: context.sklText.bodyMedium?.copyWith(color: c.muted),
                  ),
                if (isAuthor) ...[
                  const SizedBox(height: 10),
                  SkilientButton(
                    label: idea.isOpen ? 'Close idea' : 'Reopen idea',
                    variant: SkilientButtonVariant.secondary,
                    loading: state.updatingStatus,
                    expand: true,
                    onPressed: controller.toggleStatus,
                  ),
                ],
              ],
            ),
          ),
          // Teams building this idea
          if (detail.teams.isNotEmpty) ...[
            const SizedBox(height: 16),
            SkilientCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${detail.teams.length} ${detail.teams.length == 1 ? 'team' : 'teams'} building this',
                    style: context.sklText.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  for (final team in detail.teams)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        onTap: () => context.push('/ventures/${team.ventureId}'),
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
                              Expanded(
                                child: Text(
                                  team.title,
                                  style: context.sklText.titleSmall,
                                ),
                              ),
                              Text(
                                team.status.replaceAll('_', ' '),
                                style: SkilientTypography.mono(
                                  fontSize: 11,
                                  color: c.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          // Discussion (1-level comments)
          Text(
            'Discussion (${detail.comments.length})',
            style: context.sklText.titleLarge,
          ),
          const SizedBox(height: 10),
          SkilientCard(
            variant: SkilientCardVariant.subtle,
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                TextField(
                  controller: _commentController,
                  maxLines: 3,
                  minLines: 2,
                  maxLength: 1000,
                  decoration: const InputDecoration(
                    hintText: 'Ask a question or share thoughts on this idea',
                  ),
                ),
                const SizedBox(height: 8),
                SkilientButton(
                  label: 'Post comment',
                  size: SkilientButtonSize.compact,
                  loading: state.submittingComment,
                  onPressed: _submitComment,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (topComments.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'No comments yet. Ask a question to get the discussion started.',
                style: context.sklText.bodyMedium?.copyWith(color: c.muted),
              ),
            )
          else
            for (final comment in topComments)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _CommentThreadCard(
                  comment: comment,
                  replies: repliesByParent[comment.id] ?? const [],
                  myUserId: myUserId,
                  ideaAuthorId: idea.authorId,
                  isReplying: _replyingToId == comment.id,
                  replyController: _replyController,
                  submitting: state.submittingComment,
                  deletingIds: state.deletingCommentIds,
                  onToggleReply: () {
                    setState(() {
                      if (_replyingToId == comment.id) {
                        _replyingToId = null;
                      } else {
                        _replyingToId = comment.id;
                        _replyController.clear();
                      }
                    });
                  },
                  onSubmitReply: () => _submitReply(comment.id),
                  onDelete: controller.deleteComment,
                  onOpenAuthor: (username) {
                    if (username.isNotEmpty) context.push('/u/$username');
                  },
                ),
              ),
        ],
      ),
    );
  }
}

class _CommentThreadCard extends StatelessWidget {
  const _CommentThreadCard({
    required this.comment,
    required this.replies,
    required this.myUserId,
    required this.ideaAuthorId,
    required this.isReplying,
    required this.replyController,
    required this.submitting,
    required this.deletingIds,
    required this.onToggleReply,
    required this.onSubmitReply,
    required this.onDelete,
    required this.onOpenAuthor,
  });

  final IdeaCommentItem comment;
  final List<IdeaCommentItem> replies;
  final String myUserId;
  final String ideaAuthorId;
  final bool isReplying;
  final TextEditingController replyController;
  final bool submitting;
  final Set<String> deletingIds;
  final VoidCallback onToggleReply;
  final VoidCallback onSubmitReply;
  final Future<void> Function(String commentId) onDelete;
  final void Function(String username) onOpenAuthor;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final canDelete = myUserId.isNotEmpty &&
        (myUserId == comment.authorId || myUserId == ideaAuthorId);
    final age = formatRelativeAge(comment.createdAt);

    return SkilientCard(
      radius: SkilientRadii.tile,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => onOpenAuthor(comment.authorUsername),
                child: Text(
                  comment.authorName,
                  style: context.sklText.titleSmall,
                ),
              ),
              if (age.isNotEmpty) ...[
                const SizedBox(width: 6),
                Text('· $age', style: context.sklText.bodySmall),
              ],
              const Spacer(),
              TextButton(
                onPressed: onToggleReply,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                child: Text(isReplying ? 'Cancel' : 'Reply'),
              ),
              if (canDelete)
                TextButton(
                  onPressed: deletingIds.contains(comment.id)
                      ? null
                      : () => onDelete(comment.id),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    foregroundColor: c.errorInk,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: const Text('Delete'),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(comment.body, style: context.sklText.bodyMedium),
          if (isReplying) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.only(left: 12),
              decoration: BoxDecoration(
                border: Border(left: BorderSide(color: c.accentFill, width: 2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  TextField(
                    controller: replyController,
                    maxLines: 2,
                    maxLength: 1000,
                    decoration: const InputDecoration(
                      hintText: 'Write a reply',
                    ),
                  ),
                  const SizedBox(height: 6),
                  SkilientButton(
                    label: 'Send reply',
                    size: SkilientButtonSize.compact,
                    loading: submitting,
                    onPressed: onSubmitReply,
                  ),
                ],
              ),
            ),
          ],
          if (replies.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.only(left: 12),
              decoration: BoxDecoration(
                border: Border(left: BorderSide(color: c.hairline, width: 2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final reply in replies) ...[
                    _ReplyRow(
                      reply: reply,
                      canDelete: myUserId.isNotEmpty &&
                          (myUserId == reply.authorId ||
                              myUserId == ideaAuthorId),
                      deleting: deletingIds.contains(reply.id),
                      onDelete: () => onDelete(reply.id),
                      onOpenAuthor: () => onOpenAuthor(reply.authorUsername),
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReplyRow extends StatelessWidget {
  const _ReplyRow({
    required this.reply,
    required this.canDelete,
    required this.deleting,
    required this.onDelete,
    required this.onOpenAuthor,
  });

  final IdeaCommentItem reply;
  final bool canDelete;
  final bool deleting;
  final VoidCallback onDelete;
  final VoidCallback onOpenAuthor;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final age = formatRelativeAge(reply.createdAt);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            GestureDetector(
              onTap: onOpenAuthor,
              child: Text(
                reply.authorName,
                style: context.sklText.titleSmall?.copyWith(fontSize: 12.5),
              ),
            ),
            if (age.isNotEmpty) ...[
              const SizedBox(width: 6),
              Text('· $age', style: context.sklText.bodySmall),
            ],
            const Spacer(),
            if (canDelete)
              GestureDetector(
                onTap: deleting ? null : onDelete,
                child: Text(
                  'Delete',
                  style: SkilientTypography.ui(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: c.errorInk,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 3),
        Text(reply.body, style: context.sklText.bodyMedium),
      ],
    );
  }
}
