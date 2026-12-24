import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/chat_models.dart';
import '../../core/providers.dart';
import '../../core/theme/skilient_theme.dart';
import '../../core/widgets/widgets.dart';
import 'chat_helpers.dart';
import 'chat_inbox_controller.dart';
import 'new_dm_sheet.dart';

/// Chat inbox tab screen mounted at `/chat`.
class ChatTabScreen extends ConsumerStatefulWidget {
  const ChatTabScreen({super.key});

  @override
  ConsumerState<ChatTabScreen> createState() => _ChatTabScreenState();
}

class _ChatTabScreenState extends ConsumerState<ChatTabScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openNewDm() async {
    final threadId = await NewDmSheet.show(context);
    if (!mounted || threadId == null || threadId.isEmpty) return;
    context.push('/chat/$threadId');
  }

  void _openThread(String threadId, {String? highlightMessageId}) {
    final query = highlightMessageId != null && highlightMessageId.isNotEmpty
        ? '?messageId=$highlightMessageId'
        : '';
    context.push('/chat/$threadId$query').then((_) {
      if (mounted) {
        unawaited(ref.read(chatInboxProvider.notifier).refreshDrafts());
      }
    });
  }

  void _showThreadActions(ChatThread thread) {
    final controller = ref.read(chatInboxProvider.notifier);
    final inbox = ref.read(chatInboxProvider);
    final c = context.skl;

    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  thread.displayTitle,
                  style: context.sklText.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                if (!thread.isArchived && !thread.requestIncoming)
                  ListTile(
                    leading: Icon(
                      SkilientIcons.pin,
                      color: thread.isPinned ? c.accentFill : c.ink,
                    ),
                    title: Text(thread.isPinned ? 'Unpin chat' : 'Pin chat'),
                    subtitle: !thread.isPinned &&
                            inbox.pinnedCount >= kMaxPinnedThreads
                        ? Text(
                            'Limit reached ($kMaxPinnedThreads/$kMaxPinnedThreads pinned)',
                            style: TextStyle(color: c.muted),
                          )
                        : null,
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      unawaited(controller.togglePin(thread));
                    },
                  ),
                ListTile(
                  leading: Icon(
                    thread.muted
                        ? SkilientIcons.bell
                        : Icons.notifications_off_outlined,
                    color: c.ink,
                  ),
                  title: Text(thread.muted ? 'Unmute chat' : 'Mute chat'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    unawaited(controller.toggleMute(thread));
                  },
                ),
                ListTile(
                  leading: Icon(SkilientIcons.archive, color: c.ink),
                  title: Text(
                    thread.isArchived ? 'Unarchive chat' : 'Archive chat',
                  ),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    unawaited(controller.toggleArchive(thread));
                  },
                ),
                if (thread.unread > 0)
                  ListTile(
                    leading: Icon(SkilientIcons.check, color: c.ink),
                    title: const Text('Mark as read'),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      unawaited(controller.markThreadRead(thread));
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(chatInboxProvider);
    final controller = ref.read(chatInboxProvider.notifier);
    final c = context.skl;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
        actions: [
          IconButton(
            key: const Key('chat_archive_toggle'),
            tooltip: state.showArchived ? 'Back to inbox' : 'Archived chats',
            icon: Icon(
              SkilientIcons.archive,
              color: state.showArchived ? c.accentFill : c.ink,
            ),
            onPressed: controller.toggleArchived,
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SkilientButton(
              key: const Key('chat_new_dm_button'),
              label: 'New DM',
              icon: SkilientIcons.add,
              size: SkilientButtonSize.compact,
              onPressed: _openNewDm,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              key: const Key('chat_inbox_search_input'),
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onChanged: controller.setSearchQuery,
              onSubmitted: (_) => unawaited(controller.submitSearchNow()),
              decoration: InputDecoration(
                hintText: 'Search people and messages',
                prefixIcon: const Icon(SkilientIcons.search, size: 20),
                suffixIcon: state.searchQuery.isNotEmpty
                    ? IconButton(
                        key: const Key('chat_inbox_search_clear'),
                        tooltip: 'Clear search',
                        icon: const Icon(SkilientIcons.close, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          controller.clearSearch();
                        },
                      )
                    : null,
              ),
            ),
          ),
          _FilterStrip(state: state, onSelect: controller.setFilter),
          if (state.actionError != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: RefusalBanner(
                message: state.actionError!,
                onDismiss: controller.dismissActionError,
              ),
            ),
          Expanded(
            child: state.isSearchActive
                ? _SearchResultsView(
                    state: state,
                    onOpenThread: _openThread,
                  )
                : _InboxListBody(
                    state: state,
                    onRefresh: () => controller.load(),
                    onOpenThread: (id) => _openThread(id),
                    onLongPressThread: _showThreadActions,
                    onStartDm: _openNewDm,
                  ),
          ),
        ],
      ),
    );
  }
}

class _FilterStrip extends StatelessWidget {
  const _FilterStrip({
    required this.state,
    required this.onSelect,
  });

  final ChatInboxState state;
  final ValueChanged<ChatInboxFilter> onSelect;

  @override
  Widget build(BuildContext context) {
    final filters = <ChatInboxFilter>[
      ChatInboxFilter.all,
      ChatInboxFilter.unread,
      ChatInboxFilter.requests,
      ChatInboxFilter.ventures,
      ChatInboxFilter.events,
      ChatInboxFilter.societies,
      ChatInboxFilter.archived,
    ];

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        itemCount: filters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, index) {
          final filter = filters[index];
          var label = filter.label;
          if (filter == ChatInboxFilter.requests && state.requestCount > 0) {
            label = '${filter.label} (${state.requestCount})';
          } else if (filter == ChatInboxFilter.archived &&
              state.archivedCount > 0) {
            label = '${filter.label} (${state.archivedCount})';
          }

          return SkilientPill(
            key: Key('chat_filter_${filter.name}'),
            label: label,
            selected: state.filter == filter,
            onTap: () => onSelect(filter),
          );
        },
      ),
    );
  }
}

class _InboxListBody extends ConsumerWidget {
  const _InboxListBody({
    required this.state,
    required this.onRefresh,
    required this.onOpenThread,
    required this.onLongPressThread,
    required this.onStartDm,
  });

  final ChatInboxState state;
  final Future<void> Function() onRefresh;
  final ValueChanged<String> onOpenThread;
  final ValueChanged<ChatThread> onLongPressThread;
  final VoidCallback onStartDm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (state.loading && state.threads.isEmpty) {
      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: 6,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, _) => const Row(
          children: [
            SkeletonLoader(width: 46, height: 46, radius: 999),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonLoader(width: 140, height: 14),
                  SizedBox(height: 8),
                  SkeletonLoader(height: 12),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (state.error != null && state.threads.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: RefusalBanner(
            title: 'Could not load messages',
            message: state.error!,
            onRetry: () => unawaited(onRefresh()),
          ),
        ),
      );
    }

    final threads = state.visibleThreads;
    if (threads.isEmpty) {
      final (title, body) = switch (state.filter) {
        ChatInboxFilter.requests => (
            'No message requests',
            'Incoming requests from students outside your friends list appear here.',
          ),
        ChatInboxFilter.archived => (
            'No archived chats',
            'Long-press any conversation to archive it out of your main inbox.',
          ),
        ChatInboxFilter.unread => (
            'All caught up',
            'You have no unread conversations right now.',
          ),
        ChatInboxFilter.ventures => (
            'No venture chats',
            'Join or start a venture to unlock its team chat.',
          ),
        ChatInboxFilter.events => (
            'No event chats',
            'Register for a campus event to join its participant chat.',
          ),
        ChatInboxFilter.societies => (
            'No society chats',
            'Join a student society to message fellow members.',
          ),
        ChatInboxFilter.all => (
            'No conversations yet',
            'Start a direct message with a classmate or join a venture team.',
          ),
      };
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 48),
            EmptyStateView(
              icon: SkilientIcons.chat,
              title: title,
              body: body,
              actionLabel:
                  state.filter == ChatInboxFilter.all ? 'New DM' : null,
              onAction:
                  state.filter == ChatInboxFilter.all ? onStartDm : null,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 24),
        itemCount: threads.length,
        separatorBuilder: (_, _) => const SizedBox(height: 4),
        itemBuilder: (context, index) {
          final thread = threads[index];
          final draft = state.drafts[thread.id];
          final online = thread.isDm &&
              thread.otherId.isNotEmpty &&
              state.presence[thread.otherId]?.online == true;

          return _ThreadRow(
            thread: thread,
            draftText: draft,
            isOnline: online,
            onTap: () => onOpenThread(thread.id),
            onLongPress: () => onLongPressThread(thread),
          );
        },
      ),
    );
  }
}

class _ThreadRow extends ConsumerWidget {
  const _ThreadRow({
    required this.thread,
    required this.draftText,
    required this.isOnline,
    required this.onTap,
    required this.onLongPress,
  });

  final ChatThread thread;
  final String? draftText;
  final bool isOnline;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.skl;
    final apiConfig = ref.watch(apiConfigProvider);
    final hasDraft = draftText != null && draftText!.trim().isNotEmpty;
    final hasUnread = thread.unread > 0;
    final timeLabel = formatThreadTime(thread.lastMessageAt);

    final avatar = _ThreadLeadingAvatar(
      thread: thread,
      avatarUrl: apiConfig.resolveMediaUrl(thread.avatarPath, bucket: 'avatars'),
      isOnline: isOnline,
    );

    return Material(
      color: Colors.transparent,
      borderRadius: SkilientRadii.tileBorder,
      child: InkWell(
        key: Key('thread_row_${thread.id}'),
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: SkilientRadii.tileBorder,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            children: [
              avatar,
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (thread.isPinned) ...[
                          Icon(
                            SkilientIcons.pin,
                            key: Key('thread_pin_icon_${thread.id}'),
                            size: 14,
                            color: c.accentFill,
                          ),
                          const SizedBox(width: 4),
                        ],
                        Expanded(
                          child: Text(
                            thread.displayTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SkilientTypography.ui(
                              fontSize: 15,
                              fontWeight:
                                  hasUnread ? FontWeight.w700 : FontWeight.w600,
                              color: c.ink,
                            ),
                          ),
                        ),
                        if (timeLabel.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Text(
                            timeLabel,
                            style: SkilientTypography.mono(
                              fontSize: 11.5,
                              color: hasUnread ? c.accentFill : c.muted,
                              fontWeight: hasUnread
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Expanded(
                          child: hasDraft
                              ? Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: 'Draft: ',
                                        style: SkilientTypography.ui(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: c.signalInk,
                                        ),
                                      ),
                                      TextSpan(
                                        text: draftText!.trim(),
                                        style: SkilientTypography.ui(
                                          fontSize: 13,
                                          color: c.muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                )
                              : Text(
                                  thread.lastMessage.isNotEmpty
                                      ? '${thread.lastSenderIsMe ? 'You: ' : ''}${thread.lastMessage}'
                                      : 'No messages yet',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: SkilientTypography.ui(
                                    fontSize: 13,
                                    fontWeight: hasUnread
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                    color: hasUnread ? c.ink : c.muted,
                                  ),
                                ),
                        ),
                        if (thread.muted) ...[
                          const SizedBox(width: 6),
                          Icon(
                            Icons.notifications_off_outlined,
                            size: 15,
                            color: c.muted,
                          ),
                        ],
                        if (hasUnread) ...[
                          const SizedBox(width: 6),
                          Container(
                            key: Key('thread_unread_${thread.id}'),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: thread.muted ? c.muted : c.accentFill,
                              borderRadius: SkilientRadii.pillBorder,
                            ),
                            child: Text(
                              '${thread.unread}',
                              style: SkilientTypography.mono(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThreadLeadingAvatar extends StatelessWidget {
  const _ThreadLeadingAvatar({
    required this.thread,
    required this.avatarUrl,
    required this.isOnline,
  });

  final ChatThread thread;
  final String? avatarUrl;
  final bool isOnline;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;

    if (!thread.isDm) {
      final icon = thread.isEvent
          ? SkilientIcons.calendar
          : thread.isVenture
              ? SkilientIcons.ventures
              : SkilientIcons.people;
      return Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: c.surfaceSunk,
          shape: BoxShape.circle,
          border: Border.all(color: c.glassBorder),
        ),
        child: Icon(icon, size: 22, color: c.ink),
      );
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        SkilientAvatar(
          name: thread.displayTitle,
          imageUrl: avatarUrl,
          size: 46,
        ),
        if (isOnline)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              key: Key('presence_dot_${thread.id}'),
              width: 13,
              height: 13,
              decoration: BoxDecoration(
                color: c.successInk,
                shape: BoxShape.circle,
                border: Border.all(color: c.surface, width: 2),
              ),
            ),
          ),
      ],
    );
  }
}

class _SearchResultsView extends ConsumerWidget {
  const _SearchResultsView({
    required this.state,
    required this.onOpenThread,
  });

  final ChatInboxState state;
  final void Function(String threadId, {String? highlightMessageId})
      onOpenThread;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.skl;
    final apiConfig = ref.watch(apiConfigProvider);
    final matchedThreads = state.matchingThreads;
    final hits = state.searchHits;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        if (state.searchError != null) ...[
          RefusalBanner(message: state.searchError!),
          const SizedBox(height: 12),
        ],
        if (matchedThreads.isNotEmpty) ...[
          Text(
            'CONVERSATIONS',
            style: SkilientTypography.mono(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: c.muted,
            ),
          ),
          const SizedBox(height: 8),
          SkilientCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            radius: SkilientRadii.tile,
            child: Column(
              children: [
                for (var i = 0; i < matchedThreads.length; i++) ...[
                  if (i > 0) Divider(height: 1, color: c.hairline),
                  ListTile(
                    leading: SkilientAvatar(
                      name: matchedThreads[i].displayTitle,
                      imageUrl: apiConfig.resolveMediaUrl(
                        matchedThreads[i].avatarPath,
                        bucket: 'avatars',
                      ),
                      size: 36,
                    ),
                    title: Text(
                      matchedThreads[i].displayTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: matchedThreads[i].username.isNotEmpty
                        ? Text('@${matchedThreads[i].username}')
                        : Text(matchedThreads[i].roomSubtitle),
                    onTap: () => onOpenThread(matchedThreads[i].id),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        Row(
          children: [
            Text(
              'MESSAGES',
              style: SkilientTypography.mono(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: c.muted,
              ),
            ),
            if (state.searching) ...[
              const SizedBox(width: 8),
              const SizedBox(
                width: 12,
                height: 12,
                child: CircularProgressIndicator(strokeWidth: 1.8),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        if (hits.isNotEmpty)
          SkilientCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            radius: SkilientRadii.tile,
            child: Column(
              children: [
                for (var i = 0; i < hits.length; i++) ...[
                  if (i > 0) Divider(height: 1, color: c.hairline),
                  ListTile(
                    key: Key('search_hit_${hits[i].messageId}'),
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(
                            hits[i].threadTitle.isNotEmpty
                                ? hits[i].threadTitle
                                : 'Conversation',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.sklText.titleSmall,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          formatThreadTime(hits[i].createdAt),
                          style: SkilientTypography.mono(
                            fontSize: 11,
                            color: c.muted,
                          ),
                        ),
                      ],
                    ),
                    subtitle: Text(
                      '${hits[i].senderName}: ${hits[i].excerpt}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () => onOpenThread(
                      hits[i].threadId,
                      highlightMessageId: hits[i].messageId,
                    ),
                  ),
                ],
              ],
            ),
          )
        else if (!state.searching && matchedThreads.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 28),
            child: Text(
              'No people or messages match "${state.searchQuery.trim()}".',
              textAlign: TextAlign.center,
              style: context.sklText.bodyMedium?.copyWith(color: c.muted),
            ),
          )
        else if (!state.searching)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              'No matching messages found.',
              style: context.sklText.bodySmall?.copyWith(color: c.muted),
            ),
          ),
      ],
    );
  }
}
