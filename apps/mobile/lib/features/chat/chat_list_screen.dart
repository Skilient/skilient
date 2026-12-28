import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/chat/data/chat_life.dart';
import 'package:skilient/features/chat/data/models.dart';
import 'package:skilient/features/chat/data/outbox.dart';
import 'package:skilient/features/chat/data/rules.dart';
import 'package:skilient/features/chat/data/threads.dart';
import 'package:skilient/features/chat/data/visible.dart';
import 'package:skilient/features/chat/widgets/chat_parts.dart';
import 'package:skilient/features/chat/widgets/chat_search.dart';
import 'package:skilient/features/chat/widgets/new_chat_sheet.dart';
import 'package:skilient/features/chat/widgets/thread_tile.dart';
import 'package:skilient/shared/top_bar.dart';

/// The Chat tab (web's `ThreadList`).
class ChatListScreen extends ConsumerStatefulWidget {
  const ChatListScreen({super.key});

  @override
  ConsumerState<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends ConsumerState<ChatListScreen> {
  final _search = TextEditingController();
  late final VisibleChat _visible = ref.read(visibleChatProvider);
  ThreadFilter _filter = ThreadFilter.all;
  String _query = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _visible.list = inFront(context);
  }

  @override
  void dispose() {
    _visible.list = false;
    _search.dispose();
    super.dispose();
  }

  void _open(String threadId, {ChatHit? at}) {
    FocusManager.instance.primaryFocus?.unfocus();
    context
        .push(at == null ? '/chat/$threadId' : Uri(path: '/chat/$threadId', queryParameters: {'message': at.messageId, 'at': ?at.createdAt?.toIso8601String()}).toString())
        .ignore();
  }

  Future<void> _try(Future<void> Function(Threads threads) action, [String? done]) async {
    try {
      await action(ref.read(threadsProvider.notifier));
      if (mounted && done != null) showSkToast(context, done);
    } catch (error) {
      if (mounted) showSkFailure(context, error);
    }
  }

  Future<void> _respond(ChatThread t, bool accept) async {
    await _try((threads) => threads.respond(t.id, accept: accept), accept ? null : 'Request declined.');
    if (accept && mounted) _open(t.id);
  }

  Future<void> _menu(ChatThread t) async {
    final act = await showSkSheet<Future<void> Function()>(
      context,
      title: t.title,
      builder: (context) {
        void choose(Future<void> Function() action) => Navigator.pop(context, action);
        return Column(
          children: [
            if (!t.archived && !t.requestIncoming)
              SheetAction(
                icon: t.pinned ? Ph.pushPinSlash : Ph.pushPin,
                label: t.pinned ? 'Unpin' : 'Pin to the top',
                onTap: () => choose(() => _try((threads) => threads.pin(t.id, !t.pinned))),
              ),
            SheetAction(
              icon: t.muted ? Ph.bell : Ph.bellSlash,
              label: t.muted ? 'Unmute' : 'Mute',
              onTap: () => choose(() async {
                final hours = t.muted ? 0 : await chooseMute(this.context);
                if (hours != null) await _try((threads) => threads.mute(t.id, hours));
              }),
            ),
            SheetAction(
              icon: Ph.archive,
              label: t.archived ? 'Move back to your chats' : 'Archive',
              onTap: () =>
                  choose(() => _try((threads) => threads.archive(t.id, !t.archived), t.archived ? 'Moved back to your chats.' : 'Archived. A new message brings it back.')),
            ),
          ],
        );
      },
    );
    if (act != null && mounted) await act();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(chatLifeProvider);
    final threads = ref.watch(threadsProvider);
    final searching = _query.length >= shortestSearch;
    return PopScope(
      canPop: _query.isEmpty,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _clearSearch();
      },
      child: Scaffold(
        appBar: const TabBarTop(title: 'Chat'),
        floatingActionButton: searching
            ? null
            : FloatingActionButton(
                heroTag: null,
                onPressed: () => startChat(context),
                tooltip: 'New message',
                elevation: 0,
                highlightElevation: 0,
                backgroundColor: context.sk.accentFill,
                foregroundColor: context.sk.textOnPrimary,
                child: const Icon(Ph.notePencil),
              ),
        body: Column(
          children: [
            const ConnectionBanner(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: _SearchBox(controller: _search, onChanged: (value) => setState(() => _query = value.trim()), onClear: _query.isEmpty ? null : _clearSearch),
            ),
            if (searching)
              Expanded(
                child: ChatResults(
                  query: _query,
                  onThread: (t) => _open(t.id),
                  onHit: (h) => _open(h.threadId, at: h),
                  onFriend: (f) => _try((threads) async => _open(await threads.openDm(f.username))),
                ),
              )
            else ...[
              _Filters(threads.value ?? const [], selected: _filter, onSelected: (f) => setState(() => _filter = f)),
              if (threads.value case final all?) _Unsent(known: {for (final t in all) t.id}, onOpen: _open),
              Expanded(
                child: SkAsync(
                  value: threads,
                  onRetry: () => ref.invalidate(threadsProvider),
                  loading: (_) => const _Loading(),
                  builder: (context, all) => _list([
                    for (final t in all)
                      if (_filter.shows(t)) t,
                  ]),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _clearSearch() => setState(() {
    _search.clear();
    _query = '';
  });

  Widget _list(List<ChatThread> shown) => RefreshIndicator(
    onRefresh: () => _try((threads) => threads.refresh()),
    child: shown.isEmpty
        // Scrolls, so that an empty list can be pulled too.
        ? ListView(
            children: [
              _filter == ThreadFilter.all
                  ? SkEmpty(
                      icon: Ph.chatCircle,
                      title: _filter.empty,
                      description: 'Message a friend, or join an event or a society and talk to everyone in it.',
                      actionLabel: 'New message',
                      onAction: () => startChat(context),
                    )
                  : SkEmpty(icon: Ph.chatCircle, title: _filter.empty),
            ],
          )
        : ListView.builder(
            // Each filter keeps its own place.
            key: PageStorageKey('chats-${_filter.name}'),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 96),
            itemCount: shown.length,
            findChildIndexCallback: (key) {
              final i = shown.indexWhere((t) => ValueKey(t.id) == key);
              return i < 0 ? null : i;
            },
            itemBuilder: (context, i) {
              final t = shown[i];
              return ThreadTile(
                t,
                key: ValueKey(t.id),
                onOpen: () => _open(t.id),
                onMenu: () => _menu(t),
                onRespond: _filter == ThreadFilter.requests ? (accept) => _respond(t, accept) : null,
              );
            },
          ),
  );
}

class _SearchBox extends StatelessWidget {
  const _SearchBox({required this.controller, required this.onChanged, this.onClear});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final t = context.sk;
    OutlineInputBorder line(Color color, [double width = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: BorderSide(color: color, width: width),
    );
    return Semantics(
      label: 'Search people and messages',
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        style: context.skText.body,
        decoration: InputDecoration(
          hintText: 'Search people and messages',
          hintStyle: context.skText.body.copyWith(color: t.textSecondary),
          hintMaxLines: 1,
          filled: true,
          fillColor: t.surfaceHi,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          prefixIcon: Icon(Ph.magnifyingGlass, size: 20, color: t.textSecondary),
          suffixIcon: onClear == null ? null : SkIconButton(icon: Ph.x, label: 'Clear search', onPressed: onClear),
          enabledBorder: line(t.borderDefault),
          focusedBorder: line(t.focusRing, 2),
        ),
      ),
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters(this.threads, {required this.selected, required this.onSelected});

  final List<ChatThread> threads;
  final ThreadFilter selected;
  final ValueChanged<ThreadFilter> onSelected;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    child: Row(
      children: [
        for (final f in ThreadFilter.values)
          if (f != ThreadFilter.archived || f == selected || threads.any(f.shows))
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: SkChoice(
                label: switch (f) {
                  ThreadFilter.requests || ThreadFilter.archived => switch (threads.where(f.shows).length) {
                    0 => f.label,
                    final n => '${f.label} ($n)',
                  },
                  _ => f.label,
                },
                selected: f == selected,
                onChanged: (_) => onSelected(f),
              ),
            ),
      ],
    ),
  );
}

/// A first message to someone new that couldn't be sent: a chat without messages has no row to say so.
class _Unsent extends ConsumerWidget {
  const _Unsent({required this.known, required this.onOpen});

  final Set<String> known;
  final void Function(String threadId) onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    children: [
      for (final m in ref.watch(outboxProvider))
        if (m.status == SendStatus.failed && !known.contains(m.threadId))
          ListTile(
            minTileHeight: 56,
            leading: const TickIcon(Tick.failed, size: 24),
            title: const Text('Message not sent'),
            subtitle: Text(m.body.isEmpty ? 'Image' : m.body, maxLines: 1, overflow: TextOverflow.ellipsis),
            onTap: () => onOpen(m.threadId),
          ),
    ],
  );
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => ListView(
    physics: const NeverScrollableScrollPhysics(),
    children: [
      for (var i = 0; i < 8; i++)
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              SkSkeleton(width: 48, height: 48, radius: 24),
              SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [SkSkeleton(width: 140), SizedBox(height: 8), SkSkeleton(width: 220, height: 12)]),
              ),
            ],
          ),
        ),
    ],
  );
}
