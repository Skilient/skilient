import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/chat/data/chat_life.dart';
import 'package:skilient/features/chat/data/conversation.dart';
import 'package:skilient/features/chat/data/models.dart';
import 'package:skilient/features/chat/data/outbox.dart';
import 'package:skilient/features/chat/data/presence.dart';
import 'package:skilient/features/chat/data/rules.dart';
import 'package:skilient/features/chat/data/threads.dart';
import 'package:skilient/features/chat/data/visible.dart';
import 'package:skilient/features/chat/widgets/chat_parts.dart';
import 'package:skilient/features/chat/widgets/chat_search.dart';
import 'package:skilient/features/chat/widgets/composer.dart';
import 'package:skilient/features/chat/widgets/message_bubble.dart';
import 'package:skilient/features/chat/widgets/message_list.dart';
import 'package:skilient/features/chat/widgets/message_menu.dart';
import 'package:skilient/features/chat/widgets/push_offer.dart';
import 'package:skilient/providers.dart';
import 'package:skilient/shared/report_sheet.dart';

/// One chat (web's `Conversation`).
class ConversationScreen extends ConsumerStatefulWidget {
  const ConversationScreen({super.key, required this.threadId, this.messageId, this.messageAt});

  final String threadId;

  /// Opens at this message, from a search, and when it was sent if that is known.
  final String? messageId;
  final DateTime? messageAt;

  @override
  ConsumerState<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends ConsumerState<ConversationScreen> with WidgetsBindingObserver {
  late final _provider = conversationProvider(widget.threadId);
  late final VisibleChat _visibleChat = ref.read(visibleChatProvider);
  final _list = MessageListController();
  final _newLine = GlobalKey(), _listBox = GlobalKey();
  bool _inFront = false, _resumed = true, _visible = false;
  bool _atNewest = true, _sentOne = false, _jumping = false;
  int _arrived = 0;
  ComposerTarget? _target;
  String? _highlighted;
  Timer? _highlight;

  /// The first new message has been in view, so there is nothing to jump to. Of the chat's [_newFrom].
  bool _seenNew = false;
  String? _newFrom;

  /// The rows, made again only when what they are made of changes.
  List<ChatRow> _rows = const [];
  Object? _rowsOf;

  Conversation get _talk => ref.read(_provider.notifier);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _resumed = switch (WidgetsBinding.instance.lifecycleState) {
      null || AppLifecycleState.resumed || AppLifecycleState.inactive => true,
      _ => false,
    };
    if (widget.messageId case final id?) WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_openAt(id)));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _inFront = inFront(context);
    // The conversation may change state for it, which a build may not.
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _show() : null);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) return;
    _resumed = state == AppLifecycleState.resumed;
    _show();
  }

  void _show() {
    final visible = _inFront && _resumed;
    if (visible == _visible) return;
    _visible = visible;
    visible ? _visibleChat.show(widget.threadId) : _visibleChat.hide(widget.threadId);
    _talk.setVisible(visible);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _visibleChat.hide(widget.threadId);
    _highlight?.cancel();
    super.dispose();
  }

  // ---- Moving ----

  /// Waits for the first read, then goes to a message from a search.
  Future<void> _openAt(String id) async {
    if (!ref.read(_provider).loaded) {
      final loaded = Completer<void>();
      final sub = ref.listenManual(_provider, (_, now) {
        if ((now.loaded || now.gone || now.error != null) && !loaded.isCompleted) loaded.complete();
      });
      await loaded.future;
      sub.close();
    }
    if (mounted) await _jump(id, at: widget.messageAt);
  }

  Future<void> _jump(String id, {DateTime? at}) async {
    if (_jumping) return;
    setState(() => _jumping = true);
    try {
      if (!await _talk.find(id, at: at)) {
        if (mounted) showSkToast(context, "That message isn't here any more.");
        return;
      }
      if (!mounted) return;
      final key = ref.read(_provider).log[id]!.key;
      // After the rows it may have brought are built.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _list.to(key);
        _highlight?.cancel();
        setState(() => _highlighted = key);
        _highlight = Timer(const Duration(milliseconds: 2500), () => setState(() => _highlighted = null));
      });
    } catch (error) {
      if (mounted) showSkFailure(context, error);
    } finally {
      if (mounted) setState(() => _jumping = false);
    }
  }

  Future<void> _toUnread() async {
    try {
      final first = await _talk.findFirstUnread();
      if (first != null && mounted) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _list.to('unread') : null);
    } catch (error) {
      if (mounted) showSkFailure(context, error);
    }
  }

  void _lookForNew() {
    if (!mounted || _seenNew) return;
    final line = _newLine.currentContext?.findRenderObject(), list = _listBox.currentContext?.findRenderObject();
    if (line is! RenderBox || list is! RenderBox || !line.attached) return;
    final at = line.localToGlobal(Offset.zero, ancestor: list).dy;
    if (at >= 0 && at < list.size.height) setState(() => _seenNew = true);
  }

  // ---- Doing ----

  Future<void> _try(Future<void> Function() action, [String? done]) async {
    try {
      await action();
      if (mounted && done != null) showSkToast(context, done);
    } catch (error) {
      if (mounted) showSkFailure(context, error);
    }
  }

  void _send(String body, PickedPhoto? photo) {
    final reply = switch (_target) {
      Replying(:final message) => ReplyTo(id: message.id, senderId: message.senderId, excerpt: message.excerpt),
      _ => null,
    };
    _talk.send(body, replyTo: reply, image: photo == null ? null : ChatImage(width: photo.width, height: photo.height), photo: photo?.bytes);
    setState(() => _target = null);
  }

  Future<void> _menu(MessageRow row, ConversationState state) async {
    final m = row.message, out = row.outgoing, thread = state.thread;
    final open = _canWrite(state);
    final mine = m.reactions.where((r) => r.mine).firstOrNull?.emoji;
    final result = await showMessageMenu(
      context,
      canReact: out == null,
      mine: mine,
      choices: [
        if (out?.status == SendStatus.failed) MessageChoice.retry,
        if (out == null && open) MessageChoice.reply,
        if (m.body.isNotEmpty) MessageChoice.copy,
        if (out == null && row.mine && m.body.isNotEmpty && open) MessageChoice.edit,
        if (out == null && state.canPin && !(thread?.isDm ?? true)) m.pinned ? MessageChoice.unpin : MessageChoice.pin,
        if (out == null && !row.mine) MessageChoice.report,
        // One that is being sent may already have gone.
        if (row.mine && (out == null || out.status == SendStatus.failed)) MessageChoice.delete,
      ],
    );
    if (result == null || !mounted) return;
    if (result.emoji case final emoji?) return _try(() => _talk.toggleReaction(m.id, emoji));
    switch (result.choice!) {
      case MessageChoice.retry:
        ref.read(outboxProvider.notifier).retry(out!.id);
      case MessageChoice.reply:
        _reply(m, state);
      case MessageChoice.copy:
        await Clipboard.setData(ClipboardData(text: m.body));
        if (mounted) showSkToast(context, 'Copied.');
      case MessageChoice.edit:
        setState(() => _target = Editing(m));
      case MessageChoice.pin || MessageChoice.unpin:
        await _try(() => _talk.pin(m.id, !m.pinned));
      case MessageChoice.report:
        await _report(m, state);
      case MessageChoice.delete:
        if (out != null) return ref.read(outboxProvider.notifier).discard(out.id);
        if (await confirmSk(context, title: 'Delete this message?', message: "It goes for everyone in this chat. This can't be undone.", confirmLabel: 'Delete', destructive: true) && mounted) await _try(() => _talk.delete(m.id));
    }
  }

  Future<void> _report(ChatMessage m, ConversationState state) {
    final at = state.log.indexOf(m.id);
    return showReportSheet(
      context,
      target: ReportTarget.message,
      id: m.id,
      earlier: [
        for (final e in state.log.messages.sublist(at < 10 ? 0 : at - 10, at < 0 ? 0 : at))
          if (!e.deleted) (id: e.id, sender: _name(e.senderId, state), excerpt: e.excerpt),
      ],
    );
  }

  void _reply(ChatMessage m, ConversationState state) => setState(() => _target = Replying(m, m.senderId == ref.read(viewerIdProvider) ? 'yourself' : _name(m.senderId, state)));

  String _name(String userId, ConversationState state) => userId == ref.read(viewerIdProvider) ? 'You' : (state.people[userId]?.name ?? 'Former member');

  // ---- What can be written ----

  /// A request takes one message until it is accepted.
  bool _requestSpent(ConversationState state) {
    if (!(state.thread?.requestOutgoing ?? false)) return false;
    final me = ref.read(viewerIdProvider);
    return state.log.messages.any((m) => m.senderId == me && !m.deleted) || ref.watch(outboxProvider).any((m) => m.threadId == widget.threadId);
  }

  bool _canWrite(ConversationState state) {
    final thread = state.thread;
    return thread != null && !state.partnerGone && !thread.readOnlyAt(DateTime.now()) && !thread.requestIncoming;
  }

  /// In place of the composer when nothing can be written now.
  String? _whyNot(ConversationState state) {
    final thread = state.thread!;
    if (state.partnerGone) return "This account was deleted. You can still read the conversation, but new messages can't be sent.";
    if (thread.readOnlyAt(DateTime.now())) return 'This event chat became read-only 7 days after the event ended. Past messages stay readable.';
    if (_requestSpent(state)) return 'Your message request was sent. You can write again once ${thread.title} accepts it.';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..watch(chatLifeProvider)
      ..listen(outboxProvider, (before, now) {
        // Something of this chat has gone: a good moment to offer notifications.
        bool hasOurs(List<Outgoing>? all) => (all ?? const []).any((m) => m.threadId == widget.threadId && m.status == SendStatus.sending);
        if (!_sentOne && hasOurs(before) && !hasOurs(now) && now.every((m) => m.threadId != widget.threadId)) setState(() => _sentOne = true);
      });
    final state = ref.watch(_provider);
    return Scaffold(
      appBar: _Bar(state, onBack: _leaveScreen, onSearch: _searchHere, onMute: _mute, onLeave: _leave),
      body: SafeArea(child: _body(state)),
    );
  }

  Widget _body(ConversationState state) {
    if (state.gone) {
      return SkEmpty(icon: Ph.chatCircleSlash, title: "This chat isn't available", description: "It may have been closed, or you're no longer in it.", actionLabel: 'Back to your chats', onAction: _leaveScreen);
    }
    final thread = state.thread;
    if (state.error != null) return SkError(error: state.error!, onRetry: () => _talk.retry());
    if (thread == null || (!state.loaded && state.log.messages.isEmpty)) return Semantics(label: 'Loading', liveRegion: true, child: const ExcludeSemantics(child: _Loading()));
    final me = ref.watch(viewerIdProvider) ?? '';
    final outgoing = ref.watch(outboxProvider);
    final of = (state.log, outgoing, state.unreadFrom, state.unread);
    if (of != _rowsOf) {
      _rowsOf = of;
      _rows = chatRows(state.log, outgoing.where((m) => m.threadId == widget.threadId), me: me, unreadFrom: state.unreadFrom, unread: state.unread);
    }
    if (state.unread > 0 && state.unreadFrom != _newFrom) {
      _newFrom = state.unreadFrom;
      _seenNew = false;
      WidgetsBinding.instance.addPostFrameCallback((_) => _lookForNew());
    }
    final why = _whyNot(state);
    return Column(
      children: [
        const ConnectionBanner(),
        if (state.pins.isNotEmpty) _Pins(state.pins, name: (id) => _name(id, state), onTap: _jump),
        Expanded(
          key: _listBox,
          child: Stack(
            children: [
              if (_rows.isEmpty)
                SkEmpty(icon: Ph.chatCircle, title: 'No messages yet', description: thread.requestOutgoing ? "You aren't friends yet, so your first message goes as a request." : 'Say hello.')
              else
                _messages(state, thread, me),
              _Jumps(
                unread: state.unread,
                showUnread: state.unread > 0 && !_seenNew,
                atNewest: _atNewest,
                arrived: _arrived,
                busy: _jumping,
                onUnread: () {
                  setState(() => _seenNew = true);
                  unawaited(_toUnread());
                },
                onNewest: _list.toNewest,
              ),
            ],
          ),
        ),
        if (thread.requestIncoming)
          _Request(name: thread.title, onAnswer: _answer)
        else if (why != null)
          _Note(why)
        else ...[
          if (thread.requestOutgoing) _Note('You can send ${thread.title} one text message until they accept.', quiet: true),
          if (_sentOne) const PushOffer(),
          Composer(
            threadId: widget.threadId,
            target: _target,
            allowPhoto: !thread.requestOutgoing,
            onSend: _send,
            onEdit: (m, body) => _try(() => _talk.edit(m.id, body)),
            onTyped: () => _talk.typed(),
            onClearTarget: () => setState(() => _target = null),
          ),
        ],
      ],
    );
  }

  Widget _messages(ConversationState state, ChatThread thread, String me) {
    final rows = _rows;
    final newestMine = rows.lastWhere((r) => r is MessageRow && r.mine && r.outgoing == null && !r.message.deleted, orElse: () => const UnreadRow(0)).key;
    final room = !thread.isDm, open = _canWrite(state);
    return Semantics(
      label: 'Messages',
      explicitChildNodes: true,
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (_) {
          _lookForNew();
          return false;
        },
        child: MessageList(
          rows: rows,
          controller: _list,
          onAtNewest: (atNewest, arrived) {
            _talk.setAtNewest(atNewest);
            if (atNewest != _atNewest || arrived != _arrived) {
              setState(() {
                _atNewest = atNewest;
                _arrived = arrived;
              });
            }
          },
          top: state.log.hasOlder ? _Fill(state.filling[ConversationState.older], label: 'Loading older messages', onLoad: () => _talk.loadOlder()) : const SizedBox(height: 8),
          builder: (context, row, index) => switch (row) {
            DayRow(:final label) => _Day(label),
            UnreadRow(:final count) => _NewLine(count, key: _newLine),
            GapRow(:final after) => _Fill(state.filling[after.id], label: 'Loading messages', onLoad: () => _talk.fillGap(after, fromOlder: _list.isOlderSide(index))),
            MessageRow(:final message, :final mine, :final outgoing) => MessageBubble(
              row,
              threadId: widget.threadId,
              sender: state.people[message.senderId],
              showSender: room && !mine,
              quoted: message.replyTo == null ? '' : _quoted(message.replyTo!, state),
              tick: !mine
                  ? null
                  : switch (outgoing?.status) {
                      SendStatus.failed => Tick.failed,
                      SendStatus.sending => Tick.sending,
                      null => room ? Tick.sent : tickFor(message.createdAt, delivered: thread.otherDeliveredAt, read: thread.otherReadAt),
                    },
              newestMine: row.key == newestMine,
              highlighted: row.key == _highlighted,
              actions: MessageActions(
                onMenu: () => _menu(row, state),
                onReply: outgoing != null || message.deleted || !open ? null : () => _reply(message, state),
                onReact: outgoing != null || message.deleted ? null : (emoji) => _try(() => _talk.toggleReaction(message.id, emoji)),
                onJump: message.replyTo == null ? null : () => _jump(message.replyTo!.id),
                onRetry: outgoing?.status == SendStatus.failed ? () => ref.read(outboxProvider.notifier).retry(outgoing!.id) : null,
              ),
            ),
          },
        ),
      ),
    );
  }

  String _quoted(ReplyTo reply, ConversationState state) => reply.senderId.isEmpty ? 'Someone' : _name(reply.senderId, state);

  // ---- The bar's menu ----

  Future<void> _searchHere() async {
    final hit = await searchThread(context, widget.threadId);
    if (hit != null && mounted) await _jump(hit.messageId, at: hit.createdAt);
  }

  Future<void> _mute(bool muted) async {
    final hours = muted ? 0 : await chooseMute(context);
    if (hours != null) await _try(() => _talk.mute(hours), muted ? "Unmuted. You'll be notified about new messages here." : "Muted. You won't be notified about this chat.");
  }

  Future<void> _leave() async {
    final sure = await confirmSk(context, title: 'Leave this chat?', message: "You won't see its messages any more. Your registration for the event stays.", confirmLabel: 'Leave', destructive: true);
    if (!sure || !mounted) return;
    await _try(() async {
      await ref.read(threadsProvider.notifier).leave(widget.threadId);
      if (!mounted) return;
      showSkToast(context, 'You left the chat. Your registration stays active.');
      _leaveScreen();
    });
  }

  Future<void> _answer(bool accept) => _try(() async {
    await _talk.respond(accept: accept);
    if (accept || !mounted) return;
    showSkToast(context, 'Request declined.');
    _leaveScreen();
  });

  void _leaveScreen() => context.canPop() ? context.pop() : context.go('/chat');
}

class _Bar extends ConsumerWidget implements PreferredSizeWidget {
  const _Bar(this.state, {required this.onBack, required this.onSearch, required this.onMute, required this.onLeave});

  final ConversationState state;
  final VoidCallback onBack, onSearch, onLeave;
  final void Function(bool muted) onMute;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  String? _about(ChatThread t) => switch (t.kind) {
    ThreadKind.dm => t.username.isEmpty ? null : '/profile/${t.username}',
    ThreadKind.event => t.eventId.isEmpty ? null : '/events/${t.eventId}',
    ThreadKind.venture => t.ventureId.isEmpty ? null : '/ventures/${t.ventureId}',
    ThreadKind.society => null,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final thread = state.thread;
    // Its own, for a chat that opened with nothing under it.
    final back = SkIconButton(icon: Ph.arrowLeft, label: 'Back', onPressed: onBack);
    if (thread == null || state.gone) return AppBar(toolbarHeight: 64, leading: back, title: Text(thread?.title ?? 'Chat'));
    final about = _about(thread);
    final typing = [
      if (inFront(context))
        for (final id in ref.watch(typingProvider(thread.id)))
          if (!(state.people[id]?.blocked ?? false)) state.people[id]?.firstName ?? 'Someone',
    ];
    final presence = thread.isDm && thread.otherId.isNotEmpty && !thread.requestOutgoing && inFront(context) ? presenceLabel(ref.watch(presenceOfProvider(thread.otherId))) : null;
    final line =
        typingLabel(typing, dm: thread.isDm) ??
        presence ??
        switch (thread.kind) {
          ThreadKind.dm => null,
          _ => switch (state.people.length) {
            0 => null,
            1 => '1 member',
            final n => '$n members',
          },
        };
    final title = Row(
      children: [
        ThreadAvatar(thread, size: 38),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(thread.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.skText.h4),
              if (line != null)
                Text(
                  line,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.skText.caption.copyWith(fontSize: 12, height: 1.3, color: typing.isEmpty ? null : context.sk.infoInk),
                ),
            ],
          ),
        ),
      ],
    );
    return AppBar(
      toolbarHeight: 64,
      leading: back,
      titleSpacing: 0,
      title: Semantics(
        header: true,
        button: about != null,
        // Larger type belongs to the messages; the bar has one height.
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: InkWell(
            onTap: about == null ? null : () => context.push(about).ignore(),
            borderRadius: BorderRadius.circular(SkRadii.md),
            child: SizedBox(height: 56, child: title),
          ),
        ),
      ),
      actions: [
        PopupMenuButton<VoidCallback>(
          icon: const Icon(Ph.dotsThreeVertical),
          tooltip: 'More about this chat',
          onSelected: (action) => action(),
          itemBuilder: (context) => [
            PopupMenuItem(value: onSearch, child: const Text('Search this chat')),
            if (about != null)
              PopupMenuItem(
                value: () => context.push(about).ignore(),
                child: Text(switch (thread.kind) {
                  ThreadKind.dm => 'View profile',
                  ThreadKind.event => 'Open the event',
                  _ => 'Open the venture',
                }),
              ),
            PopupMenuItem(value: () => onMute(thread.muted), child: Text(thread.muted ? 'Unmute' : 'Mute')),
            if (thread.kind == ThreadKind.event) PopupMenuItem(value: onLeave, child: const Text('Leave this chat')),
          ],
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}

class _Pins extends StatelessWidget {
  const _Pins(this.pins, {required this.name, required this.onTap});

  final List<ChatPin> pins;
  final String Function(String userId) name;
  final void Function(String messageId) onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: context.sk.bgElevated,
    shape: Border(bottom: BorderSide(color: context.sk.borderDefault)),
    child: Column(
      children: [
        for (final pin in pins)
          Semantics(
            button: true,
            label: 'Pinned message. ${name(pin.senderId)}: ${pin.excerpt}',
            excludeSemantics: true,
            onTap: () => onTap(pin.messageId),
            child: InkWell(
              onTap: () => onTap(pin.messageId),
              child: Container(
                constraints: const BoxConstraints(minHeight: 48),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Row(
                  children: [
                    Icon(Ph.pushPinFill, size: 16, color: context.sk.signalInk),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: '${name(pin.senderId)}: ', style: TextStyle(fontWeight: FontWeight.w600, color: context.sk.textPrimary)),
                            TextSpan(text: pin.excerpt),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.skText.bodySm,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// The ways to the first new message and to the newest, over the messages.
class _Jumps extends StatelessWidget {
  const _Jumps({required this.unread, required this.showUnread, required this.atNewest, required this.arrived, required this.busy, required this.onUnread, required this.onNewest});

  final int unread, arrived;
  final bool showUnread, atNewest, busy;
  final VoidCallback onUnread, onNewest;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      if (busy) const Align(alignment: Alignment.topCenter, child: LinearProgressIndicator(minHeight: 2)),
      if (showUnread)
        Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: SkButton(icon: Ph.arrowUp, label: unread == 1 ? '1 new message' : '$unread new messages', variant: SkButtonVariant.secondary, onPressed: onUnread),
          ),
        ),
      if (!atNewest)
        Positioned(
          right: 12,
          bottom: 12,
          child: Material(
            color: context.sk.bgElevated,
            elevation: 2,
            shape: CircleBorder(side: BorderSide(color: context.sk.borderDefault)),
            child: SkIconButton(icon: Ph.arrowDown, label: 'Go to the newest message', badge: arrived, onPressed: onNewest),
          ),
        ),
    ],
  );
}

class _Day extends StatelessWidget {
  const _Day(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        decoration: BoxDecoration(color: context.sk.bgSubtle, borderRadius: BorderRadius.circular(12)),
        child: Text(label, style: context.skText.caption.copyWith(fontSize: 12)),
      ),
    ),
  );
}

class _NewLine extends StatelessWidget {
  const _NewLine(this.count, {super.key});

  final int count;

  @override
  Widget build(BuildContext context) {
    final line = Expanded(child: Divider(color: context.sk.signalInk.withValues(alpha: 0.4)));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          line,
          const SizedBox(width: 10),
          Text(count == 1 ? '1 new message' : '$count new messages', style: context.skText.label.copyWith(color: context.sk.signalInk)),
          const SizedBox(width: 10),
          line,
        ],
      ),
    );
  }
}

/// Where messages are missing. It asks for them as soon as it is near the screen, and says so when that fails.
class _Fill extends StatelessWidget {
  const _Fill(this.now, {required this.label, required this.onLoad});

  final Filling? now;
  final String label;
  final VoidCallback onLoad;

  @override
  Widget build(BuildContext context) {
    if (now == Filling.failed) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Center(child: SkButton(icon: Ph.arrowClockwise, label: "Couldn't load messages. Try again", variant: SkButtonVariant.ghost, onPressed: onLoad)),
      );
    }
    if (now == null) WidgetsBinding.instance.addPostFrameCallback((_) => context.mounted ? onLoad() : null);
    return Semantics(
      label: label,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Center(child: SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5, value: context.reducedMotion ? 0.7 : null))),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text, {this.quiet = false});

  final String text;

  /// A line above the composer, rather than in its place.
  final bool quiet;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: quiet ? EdgeInsets.zero : const EdgeInsets.all(12),
    padding: quiet ? const EdgeInsets.symmetric(horizontal: 16, vertical: 6) : const EdgeInsets.all(14),
    decoration: BoxDecoration(color: context.sk.bgSubtle, borderRadius: quiet ? null : BorderRadius.circular(SkRadii.well)),
    child: Text(text, style: context.skText.bodySm),
  );
}

/// Someone who isn't a friend wants to write to this person.
class _Request extends StatefulWidget {
  const _Request({required this.name, required this.onAnswer});

  final String name;
  final Future<void> Function(bool accept) onAnswer;

  @override
  State<_Request> createState() => _RequestState();
}

class _RequestState extends State<_Request> {
  bool? _answering;

  Future<void> _answer(bool accept) async {
    setState(() => _answering = accept);
    await widget.onAnswer(accept);
    if (mounted) setState(() => _answering = null);
  }

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
    decoration: BoxDecoration(color: context.sk.bgElevated, border: Border(top: BorderSide(color: context.sk.borderDefault))),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('${widget.name} wants to message you', style: context.skText.h4),
        const SizedBox(height: 2),
        Text("They can't see whether you've read this, or send photos, until you accept. They aren't told if you decline.", style: context.skText.bodySm),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: SkButton(label: 'Decline', variant: SkButtonVariant.secondary, loading: _answering == false, onPressed: _answering == null ? () => _answer(false) : null),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SkButton(label: 'Accept', loading: _answering ?? false, onPressed: _answering == null ? () => _answer(true) : null),
            ),
          ],
        ),
      ],
    ),
  );
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => ListView(
    reverse: true,
    physics: const NeverScrollableScrollPhysics(),
    padding: const EdgeInsets.all(12),
    children: [
      for (final (width, mine) in const [(180.0, true), (240.0, false), (120.0, false), (210.0, true), (150.0, false), (230.0, true)])
        Align(
          alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
          child: Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: SkSkeleton(width: width, height: 44, radius: 18)),
        ),
    ],
  );
}
