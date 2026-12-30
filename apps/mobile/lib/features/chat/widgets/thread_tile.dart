import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/chat/data/conversation.dart';
import 'package:skilient/features/chat/data/drafts.dart';
import 'package:skilient/features/chat/data/models.dart';
import 'package:skilient/features/chat/data/outbox.dart';
import 'package:skilient/features/chat/data/presence.dart';
import 'package:skilient/features/chat/data/rules.dart';
import 'package:skilient/features/chat/data/threads.dart';
import 'package:skilient/features/chat/widgets/chat_parts.dart';
import 'package:skilient/shared/time.dart';

/// One chat in the list. While it is on screen it listens to that chat: for typing, and to move at once.
class ThreadTile extends ConsumerWidget {
  const ThreadTile(this.thread, {super.key, required this.onOpen, required this.onMenu, this.onRespond});

  final ChatThread thread;
  final VoidCallback onOpen, onMenu;

  /// Accepts or declines, for a request.
  final void Function(bool accept)? onRespond;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.sk, text = context.skText;
    var typing = const <String>{};
    // Listening to a chat nobody is looking at would cost the hub for nothing.
    if (inFront(context)) {
      ref.watch(threadRowProvider(thread.id));
      typing = ref.watch(typingProvider(thread.id));
    }
    final waiting = ref.watch(outboxProvider.select((all) => all.where((m) => m.threadId == thread.id && m.arrivedAs == null).lastOrNull));
    final draft = ref.watch(draftsProvider.select((all) => all[thread.id]));
    final bold = thread.unread > 0;
    final quiet = text.bodySm.copyWith(height: 1.35);

    final Tick? tick;
    final String line;
    var style = bold ? quiet.copyWith(color: t.textPrimary, fontWeight: FontWeight.w500) : quiet;
    if (typing.isNotEmpty) {
      final people = ref.read(conversationMemoryProvider)[thread.id]?.people ?? const {};
      tick = null;
      line = typingLabel([for (final id in typing) people[id]?.firstName ?? 'Someone'], dm: thread.isDm)!;
      style = quiet.copyWith(color: t.infoInk, fontWeight: FontWeight.w500);
    } else if (waiting != null) {
      tick = waiting.status == SendStatus.failed ? Tick.failed : Tick.sending;
      line = 'You: ${waiting.body.isEmpty ? 'Image' : waiting.body}';
    } else if (draft != null) {
      tick = null;
      line = 'Draft: $draft';
    } else {
      tick = tickOf(thread);
      line = thread.lastMessage.isEmpty ? 'No messages yet' : (thread.lastSenderIsMe ? 'You: ${thread.lastMessage}' : thread.lastMessage);
    }
    final when = thread.lastMessageAt == null ? '' : shortTime(thread.lastMessageAt!);

    final row = Semantics(
      button: true,
      label: [
        thread.title,
        if (thread.isDm && inFront(context) && (ref.watch(presenceOfProvider(thread.otherId))?.online ?? false)) 'online',
        if (thread.pinned) 'pinned',
        if (thread.muted) 'muted',
        if (bold) '${thread.unread} unread',
        line.replaceAll('\n', ' '),
        if (tick != null) TickIcon.label(tick),
        if (when.isNotEmpty) when,
      ].join(', '),
      excludeSemantics: true,
      onTap: onOpen,
      onLongPress: onMenu,
      customSemanticsActions: {const CustomSemanticsAction(label: 'Pin, mute or archive'): onMenu},
      child: InkWell(
        onTap: onOpen,
        onLongPress: onMenu,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              ThreadAvatar(thread),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (thread.pinned) ...[Icon(Ph.pushPinFill, size: 14, color: t.signalInk), const SizedBox(width: 4)],
                        Expanded(
                          child: Text(thread.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.body.copyWith(height: 1.35, fontWeight: bold ? FontWeight.w600 : FontWeight.w500)),
                        ),
                        const SizedBox(width: 8),
                        Text(when, style: text.caption.copyWith(fontSize: 12, color: bold ? t.textPrimary : t.textSecondary)),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        if (tick != null) ...[TickIcon(tick), const SizedBox(width: 4)],
                        Expanded(child: Text(line.replaceAll('\n', ' '), maxLines: 1, overflow: TextOverflow.ellipsis, style: style)),
                        if (thread.muted) ...[const SizedBox(width: 6), Icon(Ph.bellSlash, size: 16, color: t.textSecondary)],
                        if (bold) ...[const SizedBox(width: 6), _Count(thread.unread, muted: thread.muted)],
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
    if (onRespond == null) return row;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row,
        Padding(
          padding: const EdgeInsets.fromLTRB(76, 0, 16, 10),
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              SkButton(label: 'Accept', onPressed: () => onRespond!(true)),
              SkButton(label: 'Decline', variant: SkButtonVariant.secondary, onPressed: () => onRespond!(false)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Count extends StatelessWidget {
  const _Count(this.count, {required this.muted});

  final int count;
  final bool muted;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: 20),
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
    decoration: BoxDecoration(color: muted ? context.sk.bgMuted : context.sk.accentFill, borderRadius: BorderRadius.circular(10)),
    child: Text(
      count > 99 ? '99+' : '$count',
      textAlign: TextAlign.center,
      style: context.skText.mono.copyWith(fontSize: 11, height: 1.6, color: muted ? context.sk.textPrimary : context.sk.textOnPrimary),
    ),
  );
}
