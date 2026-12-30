import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/chat/data/connection.dart';
import 'package:skilient/features/chat/data/models.dart';
import 'package:skilient/features/chat/data/presence.dart';
import 'package:skilient/features/chat/data/rules.dart';

/// Whether this part of the screen is really in front: not on another tab, and not under another page.
bool inFront(BuildContext context) => TickerMode.valuesOf(context).enabled;

/// The other person's face, with a dot while they are online; a sign for a room.
class ThreadAvatar extends ConsumerWidget {
  const ThreadAvatar(this.thread, {super.key, this.size = 48});

  final ChatThread thread;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!thread.isDm) {
      return ExcludeSemantics(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(shape: BoxShape.circle, color: context.sk.bgMuted, border: Border.all(color: context.sk.cardBorder)),
          child: Icon(thread.kind == ThreadKind.event ? Ph.calendarBlank : Ph.usersThree, size: size * 0.46, color: context.sk.textSecondary),
        ),
      );
    }
    final online = thread.otherId.isNotEmpty && !thread.requestOutgoing && inFront(context) && (ref.watch(presenceOfProvider(thread.otherId))?.online ?? false);
    return SkAvatar(name: thread.title, imageUrl: thread.avatarUrl, size: size, online: online, decorative: true);
  }
}

/// The mark beside this person's own message. Its meaning is always in words too: [label].
class TickIcon extends StatelessWidget {
  const TickIcon(this.tick, {super.key, this.size = 16});

  final Tick tick;
  final double size;

  static String label(Tick tick) => switch (tick) {
    Tick.sending => 'Sending',
    Tick.failed => 'Not sent',
    Tick.sent => 'Sent',
    Tick.delivered => 'Delivered',
    Tick.seen => 'Seen',
  };

  @override
  Widget build(BuildContext context) {
    final t = context.sk;
    final (icon, color) = switch (tick) {
      Tick.sending => (Ph.clock, t.textSecondary),
      Tick.failed => (Ph.warningCircle, t.textError),
      Tick.sent => (Ph.check, t.textSecondary),
      Tick.delivered => (Ph.checks, t.textSecondary),
      Tick.seen => (Ph.checks, t.infoInk),
    };
    return ExcludeSemantics(child: Icon(icon, size: size, color: color));
  }
}

/// Says that messages may be late. Nothing while the connection is fine.
class ConnectionBanner extends ConsumerWidget {
  const ConnectionBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(connectionLostProvider)) return const SizedBox.shrink();
    return Semantics(
      liveRegion: true,
      child: Container(
        color: context.sk.bgSubtle,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            ExcludeSemantics(child: Icon(Ph.wifiSlash, size: 18, color: context.sk.textSecondary)),
            const SizedBox(width: 8),
            Expanded(child: Text("Reconnecting… New messages will appear when you're back.", style: context.skText.bodySm)),
          ],
        ),
      ),
    );
  }
}

/// How long to mute a chat for, in hours; null when they changed their mind.
Future<int?> chooseMute(BuildContext context) => showSkSheet<int>(
  context,
  title: 'Mute this chat',
  builder: (context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text("You won't be notified about new messages. They still arrive.", style: context.skText.bodySm),
      const SizedBox(height: 8),
      for (final (label, hours) in const [('For 8 hours', 8), ('For a week', 168), ('Until I turn it back on', 8760)])
        ListTile(contentPadding: EdgeInsets.zero, title: Text(label), onTap: () => Navigator.pop(context, hours)),
    ],
  ),
);

/// One line of a sheet of actions.
class SheetAction extends StatelessWidget {
  const SheetAction({super.key, required this.icon, required this.label, required this.onTap, this.danger = false});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? context.sk.textError : context.sk.textPrimary;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: color),
      title: Text(label, style: context.skText.body.copyWith(color: color)),
      onTap: onTap,
    );
  }
}
