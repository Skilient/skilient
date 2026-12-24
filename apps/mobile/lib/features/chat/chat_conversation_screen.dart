import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/chat_models.dart';
import '../../core/network/realtime_socket.dart';
import '../../core/providers.dart';
import '../../core/theme/skilient_theme.dart';
import '../../core/widgets/widgets.dart';
import 'chat_conversation_controller.dart';
import 'chat_helpers.dart';
import 'chat_repository.dart';

/// Full-screen conversation screen mounted at `/chat/:threadId`.
class ChatConversationScreen extends ConsumerStatefulWidget {
  const ChatConversationScreen({
    super.key,
    required this.threadId,
    this.initialHighlightMessageId,
  });

  final String threadId;
  final String? initialHighlightMessageId;

  @override
  ConsumerState<ChatConversationScreen> createState() =>
      _ChatConversationScreenState();
}

class _ChatConversationScreenState
    extends ConsumerState<ChatConversationScreen> {
  final _scrollController = ScrollController();
  final _composerController = TextEditingController();
  final _searchController = TextEditingController();
  final _composerFocusNode = FocusNode();
  bool _syncedInitialDraft = false;
  int _lastItemCount = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    if (widget.initialHighlightMessageId != null &&
        widget.initialHighlightMessageId!.isNotEmpty) {
      Future.microtask(() {
        if (mounted) {
          ref
              .read(chatConversationProvider(widget.threadId).notifier)
              .highlightMessage(widget.initialHighlightMessageId!);
        }
      });
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _composerController.dispose();
    _searchController.dispose();
    _composerFocusNode.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.pixels <= 120) {
      final state = ref.read(chatConversationProvider(widget.threadId));
      if (state.hasOlder && !state.loadingOlder) {
        unawaited(
          ref
              .read(chatConversationProvider(widget.threadId).notifier)
              .loadOlderMessages(),
        );
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: SkilientMotion.base,
        curve: SkilientMotion.decelerate,
      );
    });
  }

  Future<void> _pickImage() async {
    final picker = ref.read(chatImagePickerProvider);
    final bytes = await picker();
    if (!mounted || bytes == null || bytes.isEmpty) return;
    ref
        .read(chatConversationProvider(widget.threadId).notifier)
        .setPendingImage(bytes);
  }

  Future<void> _send() async {
    final controller =
        ref.read(chatConversationProvider(widget.threadId).notifier);
    final text = _composerController.text;
    _composerController.clear();
    final ok = await controller.sendMessage(textOverride: text);
    if (mounted && ok) {
      _scrollToBottom();
    }
  }

  void _showMessageActions(
    ConversationItem item,
    ChatConversationState state,
    String meId,
    int itemIndex,
  ) {
    final msg = item.message;
    if (msg.deleted || item.status != ChatSendStatus.sent) return;
    final controller =
        ref.read(chatConversationProvider(widget.threadId).notifier);
    final isMine = msg.senderId == meId;
    final canPinHere = state.canPin && state.thread?.isRoom == true;

    final earlierIds = isMine
        ? const <String>[]
        : state.items
            .sublist((itemIndex - 10).clamp(0, itemIndex), itemIndex)
            .where((x) => x.status == ChatSendStatus.sent && !x.message.deleted)
            .map((x) => x.message.id)
            .toList();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetCtx) => _MessageActionsSheet(
        message: msg,
        isMine: isMine,
        canPin: canPinHere,
        onReact: (emoji) {
          Navigator.of(sheetCtx).pop();
          unawaited(controller.toggleReaction(msg.id, emoji));
        },
        onReply: () {
          Navigator.of(sheetCtx).pop();
          controller.setReplyTo(msg);
          _composerFocusNode.requestFocus();
        },
        onCopy: msg.body.isNotEmpty
            ? () {
                Navigator.of(sheetCtx).pop();
                unawaited(Clipboard.setData(ClipboardData(text: msg.body)));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Copied to clipboard')),
                );
              }
            : null,
        onEdit: isMine && msg.body.isNotEmpty
            ? () {
                Navigator.of(sheetCtx).pop();
                controller.startEditing(msg);
                _composerController.text = msg.body;
                _composerController.selection = TextSelection.collapsed(
                  offset: msg.body.length,
                );
                _composerFocusNode.requestFocus();
              }
            : null,
        onTogglePin: canPinHere
            ? () {
                Navigator.of(sheetCtx).pop();
                unawaited(controller.togglePinMessage(msg));
              }
            : null,
        onDelete: isMine
            ? () async {
                Navigator.of(sheetCtx).pop();
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (dlgCtx) => AlertDialog(
                    title: const Text('Delete message?'),
                    content: const Text(
                      'This message will be removed for everyone in the chat.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(dlgCtx).pop(false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(dlgCtx).pop(true),
                        child: Text(
                          'Delete',
                          style: TextStyle(color: context.skl.errorInk),
                        ),
                      ),
                    ],
                  ),
                );
                if (confirmed == true && mounted) {
                  unawaited(controller.deleteMessage(msg.id));
                }
              }
            : null,
        onReport: !isMine
            ? () async {
                Navigator.of(sheetCtx).pop();
                final reported = await ReportSheet.show(
                  context,
                  targetType: 'message',
                  targetId: msg.id,
                  contextMessageIds: earlierIds,
                );
                if (reported == true && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Report submitted.')),
                  );
                }
              }
            : null,
      ),
    );
  }

  void _showPinsSheet(ChatConversationState state, String meId) {
    final controller =
        ref.read(chatConversationProvider(widget.threadId).notifier);
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Pinned messages (${state.pins.length})',
                  style: context.sklText.titleMedium,
                ),
                const SizedBox(height: 10),
                for (final pin in state.pins)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      SkilientIcons.pin,
                      size: 18,
                      color: context.skl.accentFill,
                    ),
                    title: Text(
                      pin.senderId == meId
                          ? 'You'
                          : (state.people[pin.senderId]?.name ?? 'Member'),
                      style: context.sklText.titleSmall,
                    ),
                    subtitle: Text(
                      pin.excerpt,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: state.canPin
                        ? IconButton(
                            tooltip: 'Unpin',
                            icon: const Icon(SkilientIcons.close, size: 18),
                            onPressed: () {
                              Navigator.of(sheetCtx).pop();
                              final target = state.items
                                  .where((it) => it.message.id == pin.messageId)
                                  .firstOrNull
                                  ?.message;
                              if (target != null) {
                                unawaited(controller.togglePinMessage(target));
                              } else {
                                unawaited(
                                  ref
                                      .read(chatRepositoryProvider)
                                      .pinMessage(pin.messageId, pin: false)
                                      .then((_) => controller.load(refreshing: true)),
                                );
                              }
                            },
                          )
                        : null,
                    onTap: () {
                      Navigator.of(sheetCtx).pop();
                      controller.highlightMessage(pin.messageId);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showMembersSheet(ChatConversationState state) {
    final apiConfig = ref.read(apiConfigProvider);
    final members = state.people.values.toList();
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Participants (${members.length})',
                style: context.sklText.titleMedium,
              ),
              const SizedBox(height: 10),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: members.length,
                  itemBuilder: (_, index) {
                    final m = members[index];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: SkilientAvatar(
                        name: m.name.isNotEmpty ? m.name : 'Member',
                        imageUrl: apiConfig.resolveMediaUrl(
                          m.avatarPath,
                          bucket: 'avatars',
                        ),
                        size: 38,
                      ),
                      title: Text(m.isMe ? '${m.name} (You)' : m.name),
                      subtitle: m.username.isNotEmpty
                          ? Text('@${m.username}')
                          : (m.blocked ? const Text('Blocked') : null),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(chatConversationProvider(widget.threadId));
    final controller =
        ref.read(chatConversationProvider(widget.threadId).notifier);
    final meId = controller.currentUserId;
    final c = context.skl;
    final apiConfig = ref.watch(apiConfigProvider);

    // Sync persisted offline draft into the TextField once loaded.
    if (!state.loading && !_syncedInitialDraft) {
      _syncedInitialDraft = true;
      if (state.draftText.isNotEmpty && _composerController.text.isEmpty) {
        _composerController.text = state.draftText;
        _composerController.selection = TextSelection.collapsed(
          offset: state.draftText.length,
        );
      }
    }

    // Auto-scroll when a new message arrives at the end of the list.
    if (state.items.length > _lastItemCount && !state.loadingOlder) {
      final wasEmpty = _lastItemCount == 0;
      _lastItemCount = state.items.length;
      if (wasEmpty || state.items.isNotEmpty) {
        _scrollToBottom();
      }
    } else {
      _lastItemCount = state.items.length;
    }

    final thread = state.thread;
    final presenceText =
        thread?.isDm == true ? formatPresence(state.presence) : null;
    final isPartnerOnline =
        thread?.isDm == true && state.presence?.online == true;

    final typingNames = state.typingUserIds
        .map((id) => state.people[id])
        .where((p) => p != null && !p.blocked)
        .map((p) {
          final first = p!.name.trim().split(RegExp(r'\s+')).firstOrNull ?? '';
          return first.isNotEmpty ? first : 'Someone';
        })
        .toList();

    final lastMine = state.items.reversed
        .where(
          (it) =>
              it.message.senderId == meId &&
              it.status == ChatSendStatus.sent &&
              !it.message.deleted,
        )
        .firstOrNull;
    final seenMessageId = thread?.isDm == true &&
            state.otherReadAt.isNotEmpty &&
            lastMine != null &&
            state.otherReadAt.compareTo(lastMine.message.createdAt) >= 0
        ? lastMine.message.id
        : null;
    final deliveredMessageId = thread?.isDm == true &&
            seenMessageId == null &&
            state.otherDeliveredAt.isNotEmpty &&
            lastMine != null &&
            state.otherDeliveredAt.compareTo(lastMine.message.createdAt) >= 0
        ? lastMine.message.id
        : null;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back to messages',
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              context.go('/chat');
            }
          },
        ),
        titleSpacing: 0,
        title: thread == null
            ? const Text('Conversation')
            : Row(
                children: [
                  if (thread.isDm)
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        SkilientAvatar(
                          name: thread.displayTitle,
                          imageUrl: apiConfig.resolveMediaUrl(
                            thread.avatarPath,
                            bucket: 'avatars',
                          ),
                          size: 36,
                        ),
                        if (isPartnerOnline)
                          Positioned(
                            right: -1,
                            bottom: -1,
                            child: Container(
                              width: 11,
                              height: 11,
                              decoration: BoxDecoration(
                                color: c.successInk,
                                shape: BoxShape.circle,
                                border: Border.all(color: c.surface, width: 2),
                              ),
                            ),
                          ),
                      ],
                    )
                  else
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: c.surfaceSunk,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        thread.isEvent
                            ? SkilientIcons.calendar
                            : thread.isVenture
                                ? SkilientIcons.ventures
                                : SkilientIcons.people,
                        size: 18,
                        color: c.ink,
                      ),
                    ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          thread.displayTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.sklText.titleMedium,
                        ),
                        if (presenceText != null)
                          Text(
                            presenceText,
                            key: const Key('conversation_presence_text'),
                            style: SkilientTypography.ui(
                              fontSize: 11.5,
                              color: isPartnerOnline ? c.successInk : c.muted,
                              fontWeight: FontWeight.w500,
                            ),
                          )
                        else if (thread.isRoom)
                          Text(
                            thread.roomSubtitle,
                            style: SkilientTypography.ui(
                              fontSize: 11.5,
                              color: c.muted,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
        actions: [
          if (thread != null) ...[
            IconButton(
              key: const Key('conversation_search_toggle'),
              tooltip: 'Search this chat',
              icon: Icon(
                SkilientIcons.search,
                color: state.searchOpen ? c.accentFill : c.ink,
              ),
              onPressed: controller.toggleSearch,
            ),
            IconButton(
              key: const Key('conversation_mute_toggle'),
              tooltip: thread.muted ? 'Unmute chat' : 'Mute chat',
              icon: Icon(
                thread.muted
                    ? Icons.notifications_off_outlined
                    : SkilientIcons.bell,
                color: thread.muted ? c.muted : c.ink,
              ),
              onPressed: () => unawaited(controller.toggleMute()),
            ),
            PopupMenuButton<String>(
              icon: const Icon(SkilientIcons.more),
              onSelected: (action) async {
                if (action == 'members') {
                  _showMembersSheet(state);
                } else if (action == 'pins' && state.pins.isNotEmpty) {
                  _showPinsSheet(state, meId);
                } else if (action == 'leave') {
                  final left = await controller.leaveEventChat();
                  if (left && context.mounted) {
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    } else {
                      context.go('/chat');
                    }
                  }
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: 'members',
                  child: Text('Participants'),
                ),
                if (state.pins.isNotEmpty)
                  PopupMenuItem(
                    value: 'pins',
                    child: Text('Pinned messages (${state.pins.length})'),
                  ),
                if (thread.isEvent)
                  const PopupMenuItem(
                    value: 'leave',
                    child: Text('Leave event chat'),
                  ),
              ],
            ),
          ],
        ],
      ),
      body: _buildBody(
        context,
        state: state,
        controller: controller,
        meId: meId,
        typingNames: typingNames,
        seenMessageId: seenMessageId,
        deliveredMessageId: deliveredMessageId,
        lastMineId: lastMine?.message.id,
      ),
    );
  }

  Widget _buildBody(
    BuildContext context, {
    required ChatConversationState state,
    required ChatConversationController controller,
    required String meId,
    required List<String> typingNames,
    required String? seenMessageId,
    required String? deliveredMessageId,
    required String? lastMineId,
  }) {
    final c = context.skl;

    if (state.loading && state.thread == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.notAvailable) {
      return EmptyStateView(
        icon: SkilientIcons.chat,
        title: 'This chat is not available',
        body: 'You are not in this conversation, or it has been closed.',
        actionLabel: 'Back to messages',
        onAction: () {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else {
            context.go('/chat');
          }
        },
      );
    }

    if (state.error != null && state.thread == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: RefusalBanner(
            title: 'Could not open chat',
            message: state.error!,
            onRetry: () => unawaited(controller.load()),
          ),
        ),
      );
    }

    final thread = state.thread!;

    return Column(
      children: [
        if (state.connectionState == RealtimeConnectionState.connecting ||
            state.connectionState == RealtimeConnectionState.authenticating)
          Container(
            width: double.infinity,
            color: c.surfaceSunk,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                Icon(SkilientIcons.offline, size: 15, color: c.muted),
                const SizedBox(width: 8),
                Text(
                  'Reconnecting live updates...',
                  style: SkilientTypography.ui(fontSize: 12, color: c.muted),
                ),
              ],
            ),
          ),
        if (state.bannerError != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: RefusalBanner(
              message: state.bannerError!,
              onDismiss: controller.dismissBannerError,
            ),
          ),
        if (state.isPendingIncomingRequest)
          _MessageRequestBanner(
            title: thread.displayTitle,
            busy: state.requestBusy,
            canBlock: thread.username.isNotEmpty,
            onAccept: () => unawaited(controller.acceptMessageRequest()),
            onDecline: () async {
              final ok = await controller.declineMessageRequest();
              if (ok && context.mounted) {
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                } else {
                  context.go('/chat');
                }
              }
            },
            onBlock: () async {
              final ok = await controller.blockDmSender();
              if (ok && context.mounted) {
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                } else {
                  context.go('/chat');
                }
              }
            },
          )
        else if (state.isPendingOutgoingRequest)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: c.surfaceSunk,
              border: Border(bottom: BorderSide(color: c.hairline)),
            ),
            child: Text(
              'Message request pending: you can send one text message until ${thread.displayTitle} accepts.',
              style: SkilientTypography.ui(fontSize: 12.5, color: c.muted),
            ),
          ),
        if (state.pins.isNotEmpty)
          InkWell(
            key: const Key('pinned_messages_banner'),
            onTap: () => _showPinsSheet(state, meId),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: c.glassBgSubtle,
                border: Border(bottom: BorderSide(color: c.hairline)),
              ),
              child: Row(
                children: [
                  Icon(SkilientIcons.pin, size: 15, color: c.accentFill),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      state.pins.first.excerpt,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SkilientTypography.ui(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: c.ink,
                      ),
                    ),
                  ),
                  if (state.pins.length > 1)
                    Text(
                      '+${state.pins.length - 1} more',
                      style: SkilientTypography.mono(
                        fontSize: 11,
                        color: c.muted,
                      ),
                    ),
                ],
              ),
            ),
          ),
        if (state.searchOpen)
          _ThreadSearchBar(
            controller: _searchController,
            state: state,
            onChanged: controller.setSearchQuery,
            onClose: () {
              _searchController.clear();
              controller.toggleSearch();
            },
            onSelectHit: (hit) {
              controller.highlightMessage(hit.messageId);
              controller.toggleSearch();
            },
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => controller.load(refreshing: true),
            child: state.items.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 96),
                      EmptyStateView(
                        icon: SkilientIcons.chat,
                        title: 'No messages yet',
                        body: 'Say hello to start the conversation.',
                      ),
                    ],
                  )
                : ListView.builder(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                    itemCount: state.items.length + (state.hasOlder ? 1 : 0),
                    itemBuilder: (context, rawIndex) {
                      if (state.hasOlder && rawIndex == 0) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Center(
                            child: state.loadingOlder
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : SkilientPill(
                                    key: const Key('load_older_messages_pill'),
                                    label: 'Load older messages',
                                    onTap: () => unawaited(
                                      controller.loadOlderMessages(),
                                    ),
                                  ),
                          ),
                        );
                      }

                      final index = state.hasOlder ? rawIndex - 1 : rawIndex;
                      final item = state.items[index];
                      final msg = item.message;
                      final prev = index > 0 ? state.items[index - 1].message : null;
                      final showDateSeparator = prev == null ||
                          localDateKey(prev.createdAt) !=
                              localDateKey(msg.createdAt);
                      final isMine = msg.senderId == meId;
                      final groupedWithPrev = !showDateSeparator &&
                          prev.senderId == msg.senderId;
                      final sender = state.people[msg.senderId];
                      final showSenderHeader =
                          thread.isRoom && !isMine && !groupedWithPrev;

                      String? deliveryLabel;
                      if (isMine) {
                        if (item.status == ChatSendStatus.sending) {
                          deliveryLabel = 'Sending...';
                        } else if (item.status == ChatSendStatus.failed) {
                          deliveryLabel = 'Failed';
                        } else if (seenMessageId == msg.id) {
                          deliveryLabel = 'Seen';
                        } else if (deliveredMessageId == msg.id) {
                          deliveryLabel = 'Delivered';
                        } else if (lastMineId == msg.id) {
                          deliveryLabel = 'Sent';
                        }
                      }

                      final quotedSenderName = msg.replyToId.isNotEmpty
                          ? (msg.replySenderId == meId
                              ? 'You'
                              : (state.people[msg.replySenderId]?.name ??
                                  'Earlier message'))
                          : null;

                      return Column(
                        key: Key('msg_item_${item.stableKey}'),
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (showDateSeparator)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: c.surfaceSunk,
                                    borderRadius: SkilientRadii.pillBorder,
                                  ),
                                  child: Text(
                                    formatDateSeparator(msg.createdAt),
                                    style: SkilientTypography.mono(
                                      fontSize: 11,
                                      color: c.muted,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          _SwipeableMessageRow(
                            item: item,
                            isMine: isMine,
                            sender: sender,
                            showSenderHeader: showSenderHeader,
                            quotedSenderName: quotedSenderName,
                            highlighted: state.highlightedMessageId == msg.id,
                            deliveryLabel: deliveryLabel,
                            onSwipeReply: () {
                              if (!msg.deleted &&
                                  item.status == ChatSendStatus.sent) {
                                controller.setReplyTo(msg);
                                _composerFocusNode.requestFocus();
                              }
                            },
                            onLongPress: () =>
                                _showMessageActions(item, state, meId, index),
                            onTapReaction: (emoji) => unawaited(
                              controller.toggleReaction(msg.id, emoji),
                            ),
                            onTapImage: (url) {
                              unawaited(
                                FullscreenPhotoViewer.show(
                                  context,
                                  urls: [url],
                                ),
                              );
                            },
                            onTapReplyQuote: msg.replyToId.isNotEmpty
                                ? () => controller.highlightMessage(msg.replyToId)
                                : null,
                            onRetry: item.clientId != null
                                ? () => unawaited(
                                      controller
                                          .retryFailedMessage(item.clientId!),
                                    )
                                : null,
                            onDiscard: item.clientId != null
                                ? () => controller
                                    .discardFailedMessage(item.clientId!)
                                : null,
                          ),
                        ],
                      );
                    },
                  ),
          ),
        ),
        if (typingNames.isNotEmpty)
          Container(
            key: const Key('typing_indicator_strip'),
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: Text(
              '${typingNames.join(', ')} ${typingNames.length == 1 ? 'is' : 'are'} typing...',
              style: SkilientTypography.ui(
                fontSize: 12,
                color: c.muted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        if (state.isReadOnly)
          SafeArea(
            top: false,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.surfaceSunk,
                border: Border(top: BorderSide(color: c.hairline)),
              ),
              child: Text(
                state.partnerGone
                    ? 'This account was deleted. You can still read past messages, but new messages cannot be sent.'
                    : 'This event chat is read-only. Past messages stay readable.',
                style: SkilientTypography.ui(fontSize: 13, color: c.muted),
              ),
            ),
          )
        else
          _ComposerBar(
            controller: _composerController,
            focusNode: _composerFocusNode,
            replyTo: state.replyTo,
            replyAuthorName: state.replyTo == null
                ? null
                : (state.replyTo!.senderId == meId
                    ? 'yourself'
                    : (state.people[state.replyTo!.senderId]?.name ??
                        'someone')),
            editingMessage: state.editingMessage,
            pendingImageBytes: state.pendingImageBytes,
            allowImage: !state.isPendingOutgoingRequest &&
                state.editingMessage == null,
            uploadingImage: state.uploadingImage,
            onChanged: (text) => unawaited(controller.onDraftChanged(text)),
            onPickImage: () => unawaited(_pickImage()),
            onRemoveImage: () => controller.setPendingImage(null),
            onCancelReply: controller.clearReplyTo,
            onCancelEdit: () {
              controller.cancelEditing();
              _composerController.clear();
            },
            onSend: () => unawaited(_send()),
          ),
      ],
    );
  }
}

class _MessageRequestBanner extends StatelessWidget {
  const _MessageRequestBanner({
    required this.title,
    required this.busy,
    required this.canBlock,
    required this.onAccept,
    required this.onDecline,
    required this.onBlock,
  });

  final String title;
  final bool busy;
  final bool canBlock;
  final VoidCallback onAccept;
  final VoidCallback onDecline;
  final VoidCallback onBlock;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return Container(
      key: const Key('dm_request_banner'),
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.glassBgElevated,
        border: Border(bottom: BorderSide(color: c.hairline)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Message request from $title',
            style: context.sklText.titleSmall,
          ),
          const SizedBox(height: 4),
          Text(
            'They cannot see read receipts or send images until you accept.',
            style: SkilientTypography.ui(fontSize: 12.5, color: c.muted),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              SkilientButton(
                key: const Key('dm_request_accept_btn'),
                label: 'Accept',
                size: SkilientButtonSize.compact,
                loading: busy,
                onPressed: busy ? null : onAccept,
              ),
              SkilientButton(
                key: const Key('dm_request_decline_btn'),
                label: 'Decline',
                variant: SkilientButtonVariant.secondary,
                size: SkilientButtonSize.compact,
                onPressed: busy ? null : onDecline,
              ),
              if (canBlock)
                SkilientButton(
                  key: const Key('dm_request_block_btn'),
                  label: 'Block',
                  variant: SkilientButtonVariant.signal,
                  size: SkilientButtonSize.compact,
                  onPressed: busy ? null : onBlock,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ThreadSearchBar extends StatelessWidget {
  const _ThreadSearchBar({
    required this.controller,
    required this.state,
    required this.onChanged,
    required this.onClose,
    required this.onSelectHit,
  });

  final TextEditingController controller;
  final ChatConversationState state;
  final ValueChanged<String> onChanged;
  final VoidCallback onClose;
  final ValueChanged<ChatSearchHit> onSelectHit;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      decoration: BoxDecoration(
        color: c.surfaceHi,
        border: Border(bottom: BorderSide(color: c.hairline)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  autofocus: true,
                  onChanged: onChanged,
                  decoration: const InputDecoration(
                    hintText: 'Search this chat',
                    isDense: true,
                    prefixIcon: Icon(SkilientIcons.search, size: 18),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              IconButton(
                icon: const Icon(SkilientIcons.close, size: 18),
                tooltip: 'Close search',
                onPressed: onClose,
              ),
            ],
          ),
          if (state.searching)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: LinearProgressIndicator(minHeight: 2),
            )
          else if (state.searchHits.isNotEmpty)
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 160),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: state.searchHits.length,
                itemBuilder: (_, index) {
                  final hit = state.searchHits[index];
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      hit.excerpt,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      '${hit.senderName} · ${formatThreadTime(hit.createdAt)}',
                    ),
                    onTap: () => onSelectHit(hit),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _SwipeableMessageRow extends ConsumerWidget {
  const _SwipeableMessageRow({
    required this.item,
    required this.isMine,
    required this.sender,
    required this.showSenderHeader,
    required this.quotedSenderName,
    required this.highlighted,
    required this.deliveryLabel,
    required this.onSwipeReply,
    required this.onLongPress,
    required this.onTapReaction,
    required this.onTapImage,
    required this.onTapReplyQuote,
    required this.onRetry,
    required this.onDiscard,
  });

  final ConversationItem item;
  final bool isMine;
  final ChatPerson? sender;
  final bool showSenderHeader;
  final String? quotedSenderName;
  final bool highlighted;
  final String? deliveryLabel;
  final VoidCallback onSwipeReply;
  final VoidCallback onLongPress;
  final ValueChanged<String> onTapReaction;
  final ValueChanged<String> onTapImage;
  final VoidCallback? onTapReplyQuote;
  final VoidCallback? onRetry;
  final VoidCallback? onDiscard;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.skl;
    final msg = item.message;
    final apiConfig = ref.watch(apiConfigProvider);

    final bubbleBg = isMine ? c.accentFill : c.glassBgElevated;
    final bubbleFg = isMine ? Colors.white : c.ink;
    final bubbleMutedFg =
        isMine ? Colors.white.withValues(alpha: 0.78) : c.muted;

    final bubble = Column(
      crossAxisAlignment:
          isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        if (showSenderHeader)
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 4, top: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (sender != null && !sender!.blocked) ...[
                  SkilientAvatar(
                    name: sender!.name,
                    imageUrl: apiConfig.resolveMediaUrl(
                      sender!.avatarPath,
                      bucket: 'avatars',
                    ),
                    size: 20,
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  sender?.name ?? 'Former member',
                  style: SkilientTypography.ui(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: c.muted,
                  ),
                ),
              ],
            ),
          ),
        Align(
          alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.78,
            ),
            child: GestureDetector(
              onLongPress: onLongPress,
              child: AnimatedContainer(
                duration: SkilientMotion.base,
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: bubbleBg,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(18),
                    topRight: const Radius.circular(18),
                    bottomLeft: Radius.circular(isMine ? 18 : 6),
                    bottomRight: Radius.circular(isMine ? 6 : 18),
                  ),
                  border: Border.all(
                    color: highlighted
                        ? c.signal
                        : (isMine ? Colors.transparent : c.glassBorder),
                    width: highlighted ? 2 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (msg.replyToId.isNotEmpty)
                      GestureDetector(
                        onTap: onTapReplyQuote,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: isMine
                                ? Colors.white.withValues(alpha: 0.16)
                                : c.surfaceSunk,
                            borderRadius: SkilientRadii.tagBorder,
                            border: Border(
                              left: BorderSide(
                                color: isMine ? Colors.white : c.accentFill,
                                width: 3,
                              ),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                quotedSenderName ?? 'Reply',
                                style: SkilientTypography.ui(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: bubbleFg,
                                ),
                              ),
                              Text(
                                msg.replyExcerpt.isNotEmpty
                                    ? msg.replyExcerpt
                                    : 'Earlier message',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: SkilientTypography.ui(
                                  fontSize: 12,
                                  color: bubbleMutedFg,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (!msg.deleted &&
                        (item.signedImageUrl != null ||
                            item.localImageBytes != null))
                      Padding(
                        padding: EdgeInsets.only(
                          bottom: msg.body.isNotEmpty ? 6 : 0,
                        ),
                        child: _MessageImage(
                          signedUrl: item.signedImageUrl,
                          localBytes: item.localImageBytes,
                          onTap: item.signedImageUrl != null
                              ? () => onTapImage(item.signedImageUrl!)
                              : null,
                        ),
                      ),
                    if (msg.deleted)
                      Text(
                        'Message deleted',
                        style: SkilientTypography.ui(
                          fontSize: 13.5,
                          color: bubbleMutedFg,
                        ).copyWith(fontStyle: FontStyle.italic),
                      )
                    else if (msg.body.isNotEmpty)
                      Text(
                        msg.body,
                        style: SkilientTypography.ui(
                          fontSize: 14.5,
                          color: bubbleFg,
                          height: 1.35,
                        ),
                      ),
                    if (!msg.deleted && msg.shared)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isMine
                                ? Colors.white.withValues(alpha: 0.14)
                                : c.surfaceSunk,
                            borderRadius: SkilientRadii.tagBorder,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                SkilientIcons.article,
                                size: 15,
                                color: bubbleFg,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Shared post',
                                style: SkilientTypography.ui(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: bubbleFg,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (!msg.deleted && msg.link != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isMine
                                ? Colors.white.withValues(alpha: 0.14)
                                : c.surfaceSunk,
                            borderRadius: SkilientRadii.tagBorder,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                msg.link!.title.isNotEmpty
                                    ? msg.link!.title
                                    : msg.link!.url,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: SkilientTypography.ui(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: bubbleFg,
                                ),
                              ),
                              if (msg.link!.siteName.isNotEmpty)
                                Text(
                                  msg.link!.siteName,
                                  style: SkilientTypography.mono(
                                    fontSize: 10.5,
                                    color: bubbleMutedFg,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (msg.pinned) ...[
                          Icon(
                            SkilientIcons.pin,
                            size: 11,
                            color: bubbleMutedFg,
                          ),
                          const SizedBox(width: 4),
                        ],
                        if (item.status == ChatSendStatus.sent)
                          Text(
                            formatMessageTime(msg.createdAt),
                            style: SkilientTypography.mono(
                              fontSize: 10.5,
                              color: bubbleMutedFg,
                            ),
                          ),
                        if (msg.editedAt.isNotEmpty && !msg.deleted) ...[
                          const SizedBox(width: 4),
                          Text(
                            '(edited)',
                            style: SkilientTypography.ui(
                              fontSize: 10.5,
                              color: bubbleMutedFg,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (!msg.deleted && msg.reactions.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Wrap(
              spacing: 5,
              runSpacing: 4,
              children: [
                for (final r in msg.reactions)
                  InkWell(
                    key: Key('reaction_${msg.id}_${r.emoji}'),
                    onTap: () => onTapReaction(r.emoji),
                    borderRadius: SkilientRadii.pillBorder,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: r.mine ? c.selectedBg : c.glassBgElevated,
                        borderRadius: SkilientRadii.pillBorder,
                        border: Border.all(
                          color: r.mine ? c.selectedBorder : c.glassBorder,
                        ),
                      ),
                      child: Text(
                        '${r.emoji} ${r.count}',
                        style: SkilientTypography.mono(
                          fontSize: 12,
                          color: r.mine ? c.accentFill : c.ink,
                          fontWeight:
                              r.mine ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        if (deliveryLabel != null)
          Padding(
            padding: const EdgeInsets.only(top: 2, right: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  deliveryLabel!,
                  key: Key('delivery_status_${item.stableKey}'),
                  style: SkilientTypography.mono(
                    fontSize: 10.5,
                    color: item.status == ChatSendStatus.failed
                        ? c.errorInk
                        : (deliveryLabel == 'Seen' ? c.accentFill : c.muted),
                  ),
                ),
                if (item.status == ChatSendStatus.failed &&
                    onRetry != null) ...[
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: onRetry,
                    child: Text(
                      'Retry',
                      style: SkilientTypography.ui(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: c.accentFill,
                      ),
                    ),
                  ),
                ],
                if (item.status == ChatSendStatus.failed &&
                    onDiscard != null) ...[
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: onDiscard,
                    child: Text(
                      'Discard',
                      style: SkilientTypography.ui(
                        fontSize: 11.5,
                        color: c.muted,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        const SizedBox(height: 4),
      ],
    );

    if (msg.deleted || item.status != ChatSendStatus.sent) {
      return bubble;
    }

    return Dismissible(
      key: ValueKey('swipe_${item.stableKey}'),
      direction: DismissDirection.startToEnd,
      dismissThresholds: const {DismissDirection.startToEnd: 0.2},
      confirmDismiss: (_) async {
        onSwipeReply();
        return false;
      },
      background: Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Icon(Icons.reply_rounded, color: c.accentFill, size: 22),
        ),
      ),
      child: bubble,
    );
  }
}

class _MessageImage extends StatelessWidget {
  const _MessageImage({
    required this.signedUrl,
    required this.localBytes,
    required this.onTap,
  });

  final String? signedUrl;
  final Uint8List? localBytes;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    Widget image;
    if (signedUrl != null && signedUrl!.isNotEmpty) {
      image = CachedNetworkImage(
        imageUrl: signedUrl!,
        fit: BoxFit.cover,
        width: 220,
        height: 170,
        placeholder: (_, _) => Container(
          width: 220,
          height: 170,
          color: c.surfaceSunk,
          alignment: Alignment.center,
          child: const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
        errorWidget: (_, _, _) => Container(
          width: 220,
          height: 120,
          color: c.surfaceSunk,
          alignment: Alignment.center,
          child: Icon(SkilientIcons.imageBroken, color: c.muted),
        ),
      );
    } else if (localBytes != null) {
      image = Image.memory(
        localBytes!,
        fit: BoxFit.cover,
        width: 220,
        height: 170,
      );
    } else {
      return const SizedBox.shrink();
    }

    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: SkilientRadii.wellBorder,
        child: image,
      ),
    );
  }
}

class _ComposerBar extends StatelessWidget {
  const _ComposerBar({
    required this.controller,
    required this.focusNode,
    required this.replyTo,
    required this.replyAuthorName,
    required this.editingMessage,
    required this.pendingImageBytes,
    required this.allowImage,
    required this.uploadingImage,
    required this.onChanged,
    required this.onPickImage,
    required this.onRemoveImage,
    required this.onCancelReply,
    required this.onCancelEdit,
    required this.onSend,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ReplyTarget? replyTo;
  final String? replyAuthorName;
  final ChatMessage? editingMessage;
  final Uint8List? pendingImageBytes;
  final bool allowImage;
  final bool uploadingImage;
  final ValueChanged<String> onChanged;
  final VoidCallback onPickImage;
  final VoidCallback onRemoveImage;
  final VoidCallback onCancelReply;
  final VoidCallback onCancelEdit;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: c.surfaceHi,
          border: Border(top: BorderSide(color: c.hairline)),
        ),
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (replyTo != null)
              Container(
                key: const Key('composer_reply_bar'),
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.fromLTRB(10, 6, 6, 6),
                decoration: BoxDecoration(
                  color: c.surfaceSunk,
                  borderRadius: SkilientRadii.wellBorder,
                  border: Border(
                    left: BorderSide(color: c.accentFill, width: 3),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Replying to ${replyAuthorName ?? 'message'}',
                            style: SkilientTypography.ui(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: c.accentFill,
                            ),
                          ),
                          Text(
                            replyTo!.excerpt,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SkilientTypography.ui(
                              fontSize: 12.5,
                              color: c.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      key: const Key('composer_cancel_reply_btn'),
                      icon: const Icon(SkilientIcons.close, size: 18),
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Cancel reply',
                      onPressed: onCancelReply,
                    ),
                  ],
                ),
              ),
            if (editingMessage != null)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.fromLTRB(10, 6, 6, 6),
                decoration: BoxDecoration(
                  color: c.surfaceSunk,
                  borderRadius: SkilientRadii.wellBorder,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Editing message',
                        style: SkilientTypography.ui(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: c.accentFill,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(SkilientIcons.close, size: 18),
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Cancel edit',
                      onPressed: onCancelEdit,
                    ),
                  ],
                ),
              ),
            if (pendingImageBytes != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: SkilientRadii.wellBorder,
                        child: Image.memory(
                          pendingImageBytes!,
                          width: 84,
                          height: 84,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: onRemoveImage,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: c.scrim,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              SkilientIcons.close,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (allowImage)
                  IconButton(
                    key: const Key('composer_image_btn'),
                    tooltip: 'Attach image',
                    icon: Icon(Icons.image_outlined, color: c.muted),
                    onPressed: uploadingImage ? null : onPickImage,
                  ),
                Expanded(
                  child: TextField(
                    key: const Key('composer_text_input'),
                    controller: controller,
                    focusNode: focusNode,
                    minLines: 1,
                    maxLines: 5,
                    maxLength: 10000,
                    buildCounter: (_, {required currentLength, required isFocused, required maxLength}) =>
                        null,
                    textCapitalization: TextCapitalization.sentences,
                    onChanged: onChanged,
                    decoration: const InputDecoration(
                      hintText: 'Write a message...',
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  key: const Key('composer_send_btn'),
                  tooltip: 'Send message',
                  style: IconButton.styleFrom(
                    backgroundColor: c.accentFill,
                    foregroundColor: Colors.white,
                  ),
                  icon: uploadingImage
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(SkilientIcons.share, size: 19),
                  onPressed: uploadingImage ? null : onSend,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageActionsSheet extends StatefulWidget {
  const _MessageActionsSheet({
    required this.message,
    required this.isMine,
    required this.canPin,
    required this.onReact,
    required this.onReply,
    required this.onCopy,
    required this.onEdit,
    required this.onTogglePin,
    required this.onDelete,
    required this.onReport,
  });

  final ChatMessage message;
  final bool isMine;
  final bool canPin;
  final ValueChanged<String> onReact;
  final VoidCallback onReply;
  final VoidCallback? onCopy;
  final VoidCallback? onEdit;
  final VoidCallback? onTogglePin;
  final VoidCallback? onDelete;
  final VoidCallback? onReport;

  @override
  State<_MessageActionsSheet> createState() => _MessageActionsSheetState();
}

class _MessageActionsSheetState extends State<_MessageActionsSheet> {
  bool _showExtendedPicker = false;
  final _customEmojiController = TextEditingController();
  String? _customError;

  @override
  void dispose() {
    _customEmojiController.dispose();
    super.dispose();
  }

  void _submitCustomEmoji() {
    final value = _customEmojiController.text.trim();
    if (!isValidReactionEmoji(value)) {
      setState(() => _customError = 'Enter a single emoji.');
      return;
    }
    widget.onReact(value);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 14, 16, 16 + bottomInset),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Quick reaction picker bar (any-emoji reactions are allowed on chat messages)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final emoji in kQuickReactions)
                    InkWell(
                      key: Key('quick_react_$emoji'),
                      onTap: () => widget.onReact(emoji),
                      borderRadius: SkilientRadii.pillBorder,
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          emoji,
                          style: const TextStyle(fontSize: 24),
                        ),
                      ),
                    ),
                  IconButton(
                    key: const Key('expand_emoji_picker_btn'),
                    tooltip: 'More reactions',
                    icon: Icon(
                      _showExtendedPicker
                          ? SkilientIcons.close
                          : SkilientIcons.add,
                      color: c.ink,
                    ),
                    onPressed: () => setState(
                      () => _showExtendedPicker = !_showExtendedPicker,
                    ),
                  ),
                ],
              ),
              if (_showExtendedPicker) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final emoji in kExtendedReactions)
                      InkWell(
                        onTap: () => widget.onReact(emoji),
                        borderRadius: SkilientRadii.wellBorder,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: c.surfaceSunk,
                            borderRadius: SkilientRadii.wellBorder,
                          ),
                          child: Text(
                            emoji,
                            style: const TextStyle(fontSize: 22),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('custom_emoji_input'),
                        controller: _customEmojiController,
                        decoration: InputDecoration(
                          hintText: 'Or type any emoji',
                          isDense: true,
                          errorText: _customError,
                        ),
                        onSubmitted: (_) => _submitCustomEmoji(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SkilientButton(
                      label: 'React',
                      size: SkilientButtonSize.compact,
                      onPressed: _submitCustomEmoji,
                    ),
                  ],
                ),
              ],
              const Divider(height: 20),
              ListTile(
                key: const Key('action_reply'),
                leading: const Icon(Icons.reply_rounded),
                title: const Text('Reply'),
                onTap: widget.onReply,
              ),
              if (widget.onCopy != null)
                ListTile(
                  key: const Key('action_copy'),
                  leading: const Icon(Icons.copy_rounded),
                  title: const Text('Copy text'),
                  onTap: widget.onCopy,
                ),
              if (widget.onEdit != null)
                ListTile(
                  key: const Key('action_edit'),
                  leading: const Icon(Icons.edit_outlined),
                  title: const Text('Edit message'),
                  onTap: widget.onEdit,
                ),
              if (widget.onTogglePin != null)
                ListTile(
                  key: const Key('action_pin'),
                  leading: const Icon(SkilientIcons.pin),
                  title: Text(
                    widget.message.pinned ? 'Unpin message' : 'Pin message',
                  ),
                  onTap: widget.onTogglePin,
                ),
              if (widget.onDelete != null)
                ListTile(
                  key: const Key('action_delete'),
                  leading: Icon(Icons.delete_outline_rounded, color: c.errorInk),
                  title: Text(
                    'Delete message',
                    style: TextStyle(color: c.errorInk),
                  ),
                  onTap: widget.onDelete,
                ),
              if (widget.onReport != null)
                ListTile(
                  key: const Key('action_report'),
                  leading: Icon(SkilientIcons.warning, color: c.errorInk),
                  title: Text(
                    'Report message',
                    style: TextStyle(color: c.errorInk),
                  ),
                  onTap: widget.onReport,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
