import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/notifications/notifications_state.dart';
import 'package:skilient/features/post/links.dart';
import 'package:skilient/providers.dart';
import 'package:skilient/shared/badges.dart';
import 'package:skilient/shared/time.dart';

/// The bell (apps/web/app/(app)/notifications/page.tsx): today's and earlier notices, filtered by what they are about.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  NoticeGroup _group = NoticeGroup.all;
  bool _busy = false;

  Future<void> _readAll() async {
    setState(() => _busy = true);
    try {
      await ref.read(noticesProvider.notifier).markAllRead();
    } catch (error) {
      if (mounted) showSkFailure(context, error, onRetry: _readAll);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _open(Notice notice) {
    unawaited(ref.read(noticesProvider.notifier).markRead(notice));
    // Some only say something, and lead back here.
    if (notice.href != '/notifications') openPath(context, notice.href);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(noticesProvider);
    final controller = ref.read(noticesProvider.notifier);
    final unread = ref.watch(navBadgesProvider.select((b) => b.notifications));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (unread > 0) TextButton(onPressed: _busy ? null : _readAll, child: const Text('Mark all read')),
          SkIconButton(icon: Ph.gear, label: 'Notification settings', onPressed: () => openPath(context, '/settings/notifications')),
          const SizedBox(width: 4),
        ],
      ),
      body: !state.loaded
          ? state.error != null
                ? SkError(error: state.error!, onRetry: controller.refresh)
                : const _Loading()
          : RefreshIndicator(onRefresh: controller.refresh, child: _list(context, state, unread)),
    );
  }

  Widget _list(BuildContext context, NoticesState state, int unread) {
    final shown = _group == NoticeGroup.all ? state.notices : state.notices.where((n) => n.group == _group).toList();
    final now = ref.watch(nowProvider)();
    final today = toPkt(now);
    bool isToday(Notice n) {
      final made = parseTime(n.row.createdAt);
      if (made == null) return false;
      final pkt = toPkt(made);
      return pkt.year == today.year && pkt.month == today.month && pkt.day == today.day;
    }

    final fresh = shown.where(isToday).toList(), earlier = shown.where((n) => !isToday(n)).toList();
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
                child: Semantics(liveRegion: true, child: Text(unread == 0 ? 'All caught up.' : '$unread unread.', style: context.skText.bodySm)),
              ),
              if (state.notices.isNotEmpty)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: Row(
                    children: [
                      for (final group in NoticeGroup.values)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: SkChoice(label: group.label, selected: group == _group, onChanged: (_) => setState(() => _group = group)),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (state.notices.isEmpty)
          const SliverToBoxAdapter(
            child: SkEmpty(icon: Ph.bellSimple, title: "You're all caught up", description: 'Friend requests, comments, societies, events and Record updates show up here.'),
          )
        else if (shown.isEmpty && state.atEnd)
          SliverToBoxAdapter(
            child: SkEmpty(
              icon: Ph.bellSimple,
              title: 'Nothing in this category',
              description: 'No notifications match this filter.',
              actionLabel: 'Show all',
              onAction: () => setState(() => _group = NoticeGroup.all),
            ),
          ),
        for (final (title, notices) in [('Today', fresh), ('Earlier', earlier)])
          if (notices.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
                child: Semantics(header: true, child: Text(title, style: context.skText.h4)),
              ),
            ),
            SliverList.separated(
              itemCount: notices.length,
              separatorBuilder: (_, _) => const Divider(indent: 72),
              itemBuilder: (context, i) => _Row(
                key: ValueKey(notices[i].id),
                notice: notices[i],
                time: _time(notices[i], today: title == 'Today'),
                onOpen: () => _open(notices[i]),
              ),
            ),
          ],
        SliverToBoxAdapter(child: _end(context, state)),
      ],
    );
  }

  static String _time(Notice notice, {required bool today}) {
    final made = parseTime(notice.row.createdAt);
    if (made == null) return '';
    // "14:30" today and "12 Sept" before that.
    return today ? clockTime(made) : dayLabel(made).replaceFirst(RegExp(r' \d{4}$'), '');
  }

  Widget _end(BuildContext context, NoticesState state) {
    if (state.moreError case final error?) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 8, 24),
        child: Row(
          children: [
            Expanded(
              child: Semantics(liveRegion: true, child: Text(ApiFailure.from(error).message, style: context.skText.bodySm)),
            ),
            TextButton(onPressed: ref.read(noticesProvider.notifier).more, child: const Text('Try again')),
          ],
        ),
      );
    }
    if (state.atEnd) return const SizedBox(height: 24);
    return _Older(key: ValueKey(state.notices.length), onShown: ref.read(noticesProvider.notifier).more);
  }
}

/// Asks for older notices when the end comes near.
class _Older extends StatefulWidget {
  const _Older({super.key, required this.onShown});

  final VoidCallback onShown;

  @override
  State<_Older> createState() => _OlderState();
}

class _OlderState extends State<_Older> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onShown();
    });
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Loading older notifications',
    child: const Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: SkSkeleton(height: 48, radius: SkRadii.md),
    ),
  );
}

class _Row extends ConsumerWidget {
  const _Row({super.key, required this.notice, required this.time, required this.onOpen});

  final Notice notice;
  final String time;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.sk;
    final text = context.skText;
    final row = notice.row;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Material(
          color: notice.read ? Colors.transparent : t.selectedBg,
          child: InkWell(
            onTap: onOpen,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkAvatar(
                    name: row.actorName.isEmpty ? 'Skilient' : row.actorName,
                    imageUrl: ref.watch(appConfigProvider)?.imageUrl('avatars', row.actorAvatarPath),
                    decorative: true,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(notice.text, style: text.body.copyWith(fontSize: 15, height: 1.4, fontWeight: notice.read ? FontWeight.w400 : FontWeight.w600)),
                        const SizedBox(height: 2),
                        Text(time, semanticsLabel: notice.read ? time : '$time, unread', style: text.mono),
                      ],
                    ),
                  ),
                  if (!notice.read)
                    Padding(
                      padding: const EdgeInsets.only(left: 10, top: 6),
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(color: t.signal, shape: BoxShape.circle),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Loading',
    liveRegion: true,
    child: ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      children: [
        for (var i = 0; i < 7; i++)
          const Padding(
            padding: EdgeInsets.only(bottom: 22),
            child: Row(
              children: [
                SkSkeleton(width: 40, height: 40, radius: 20),
                SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [SkSkeleton(), SizedBox(height: 8), SkSkeleton(width: 80, height: 11)]),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}
