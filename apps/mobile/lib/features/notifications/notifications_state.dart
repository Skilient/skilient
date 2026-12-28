import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/realtime/realtime_client.dart';
import 'package:skilient/features/notifications/describe.dart';
import 'package:skilient/features/post/post.dart' show readObject;
import 'package:skilient/gen/skilient/notify/v1/notify.pb.dart' as proto;
import 'package:skilient/providers.dart';
import 'package:skilient/shared/badges.dart';

/// The filters over the list (apps/web/lib/notifications/categories.ts), made of notify's categories.
enum NoticeGroup {
  all('All', {}),
  social('Social', {'friend_requests', 'messages'}),
  posts('Posts', {'comments', 'mentions'}),
  societies('Societies & events', {'societies', 'university'}),
  ventures('Ventures & skills', {'applications', 'invites', 'ownership', 'team'}),
  record('Record', {'record', 'trust'}),

  /// And whatever fits no other.
  account('Account', {});

  const NoticeGroup(this.label, this._categories);

  final String label;
  final Set<String> _categories;

  static NoticeGroup of(String category) => values.firstWhere((g) => g._categories.contains(category), orElse: () => account);
}

/// One notice, worded.
@immutable
class Notice {
  Notice(this.row, {bool? read})
    : read = read ?? row.readAt.isNotEmpty,
      group = NoticeGroup.of(row.category),
      _said = describeNotice(type: row.type, actorName: row.actorName, entityId: row.entityId, data: readObject(row.dataJson) ?? const {});

  final proto.Notification row;
  final bool read;
  final NoticeGroup group;
  final NoticeText _said;

  String get id => row.id;
  String get text => _said.text;
  String get href => _said.href;

  Notice asRead({required bool read}) => read == this.read ? this : Notice(row, read: read);
}

@immutable
class NoticesState {
  const NoticesState({this.notices = const [], this.loaded = false, this.atEnd = false, this.loadingMore = false, this.error, this.moreError});

  final List<Notice> notices;
  final bool loaded, atEnd, loadingMore;

  /// Why the list couldn't be read, and why older ones couldn't.
  final Object? error, moreError;
}

/// The bell's list, live while it is open.
final noticesProvider = NotifierProvider.autoDispose<NoticesController, NoticesState>(NoticesController.new);

class NoticesController extends Notifier<NoticesState> {
  /// Notify's limit for one page, and web's page.
  static const _page = 50;

  @override
  NoticesState build() {
    final viewer = ref.watch(viewerIdProvider);
    if (viewer != null) {
      final sub = ref.watch(realtimeClientProvider).subscribe(userTopic(viewer)).listen((message) {
        // Nothing is replayed after a lost connection, so both mean: look at the newest again.
        if (message.event == 'notification' || message.event == RealtimeMessage.subscribed) unawaited(_catchUp());
      });
      ref.onDispose(sub.cancel);
    }
    unawaited(Future.microtask(refresh));
    return const NoticesState();
  }

  Future<List<Notice>> _read({String before = ''}) async {
    final reply = await ref.read(apiClientProvider).notify.myNotifications(proto.MyNotificationsRequest(before: before, limit: _page));
    return [for (final row in reply.notifications) Notice(row)];
  }

  Future<void> refresh() async {
    if (!ref.mounted) return;
    try {
      final newest = await _read();
      if (ref.mounted) state = NoticesState(notices: newest, loaded: true, atEnd: newest.length < _page);
    } catch (error) {
      if (ref.mounted) state = NoticesState(notices: state.notices, loaded: state.loaded, atEnd: state.atEnd, error: error);
    }
  }

  /// Puts what is new above what is shown; pages already read stay.
  Future<void> _catchUp() async {
    if (!state.loaded) return;
    try {
      final newest = await _read();
      if (!ref.mounted) return;
      final ids = {for (final n in newest) n.id};
      state = NoticesState(notices: [...newest, ...state.notices.where((n) => !ids.contains(n.id))], loaded: true, atEnd: state.atEnd, loadingMore: state.loadingMore);
    } on Object {
      // The next one, or a pull, asks again.
    }
  }

  Future<void> more() async {
    final last = state.notices.lastOrNull;
    if (!state.loaded || state.atEnd || state.loadingMore || last == null) return;
    state = NoticesState(notices: state.notices, loaded: true, loadingMore: true);
    try {
      final older = await _read(before: last.row.createdAt);
      if (!ref.mounted) return;
      final ids = {for (final n in state.notices) n.id};
      state = NoticesState(notices: [...state.notices, ...older.where((n) => !ids.contains(n.id))], loaded: true, atEnd: older.length < _page);
    } catch (error) {
      if (ref.mounted) state = NoticesState(notices: state.notices, loaded: true, moreError: error);
    }
  }

  void _show(Notice Function(Notice n) change) =>
      state = NoticesState(notices: state.notices.map(change).toList(), loaded: state.loaded, atEnd: state.atEnd, loadingMore: state.loadingMore);

  /// Opening a notice reads it. The page it opens doesn't wait for that.
  Future<void> markRead(Notice notice) async {
    if (notice.read) return;
    final badges = ref.read(navBadgesProvider.notifier);
    final unread = ref.read(navBadgesProvider).notifications;
    _show((n) => n.id == notice.id ? n.asRead(read: true) : n);
    badges.set('notifications', unread > 0 ? unread - 1 : 0);
    try {
      await ref.read(apiClientProvider).notify.markRead(proto.MarkReadRequest(id: notice.id), headers: UserAction().headers);
    } on Object {
      if (!ref.mounted) return;
      _show((n) => n.id == notice.id ? n.asRead(read: false) : n);
      badges.set('notifications', unread);
    }
  }

  Future<void> markAllRead() async {
    final badges = ref.read(navBadgesProvider.notifier);
    final unread = ref.read(navBadgesProvider).notifications;
    final before = {
      for (final n in state.notices)
        if (!n.read) n.id,
    };
    _show((n) => n.asRead(read: true));
    badges.set('notifications', 0);
    try {
      await ref.read(apiClientProvider).notify.markAllRead(proto.MarkAllReadRequest(), headers: UserAction().headers);
    } catch (_) {
      if (ref.mounted) {
        _show((n) => before.contains(n.id) ? n.asRead(read: false) : n);
        badges.set('notifications', unread);
      }
      rethrow;
    }
  }
}
