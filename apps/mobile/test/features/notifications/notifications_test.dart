import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/core/realtime/realtime_client.dart';
import 'package:skilient/features/notifications/notifications_state.dart';
import 'package:skilient/gen/skilient/notify/v1/notify.connect.spec.dart' show NotifyService;
import 'package:skilient/gen/skilient/notify/v1/notify.pb.dart' as notify;
import 'package:skilient/shared/badges.dart';

import '../auth/support.dart' show Api;
import '../post/support.dart';

notify.Notification notice(
  int n,
  String type,
  String category, {
  String actor = 'Hira Malik',
  String data = '{}',
  bool read = false,
  Duration age = const Duration(hours: 1),
  String entity = 'e1',
}) =>
    notify.Notification(id: id(n), type: type, category: category, actorName: actor, entityId: entity, dataJson: data, readAt: read ? ago(Duration.zero) : '', createdAt: ago(age));

/// Notify's rows for one person.
class FakeNotices {
  FakeNotices(this.rows);

  List<notify.Notification> rows;
  final calls = <String>[];
  Object? failure;

  void register(Api b) => b
    ..unary(NotifyService.myNotifications, (req, ctx) async {
      calls.add('read ${req.before}'.trim());
      if (failure case final f?) throw f;
      final from = req.before.isEmpty ? 0 : rows.indexWhere((r) => r.createdAt == req.before) + 1;
      return notify.MyNotificationsResponse(notifications: rows.skip(from).take(req.limit));
    })
    ..unary(NotifyService.unreadCount, (req, ctx) async => notify.UnreadCountResponse(count: rows.where((r) => r.readAt.isEmpty).length))
    ..unary(NotifyService.markRead, (req, ctx) async {
      calls.add('markRead');
      if (failure case final f?) throw f;
      return notify.MarkReadResponse();
    })
    ..unary(NotifyService.markAllRead, (req, ctx) async {
      calls.add('markAllRead');
      if (failure case final f?) throw f;
      return notify.MarkAllReadResponse(count: rows.length);
    });
}

void main() {
  FakeNotices some() => FakeNotices([
    notice(1, 'friend_request', 'friend_requests'),
    notice(2, 'comment_received', 'comments', actor: 'Bilal Ahmed', data: '{"post_id":"${id(9)}","excerpt":"This is the parser I wanted"}', age: const Duration(hours: 3)),
    notice(3, 'event_registration', 'societies', actor: '', data: '{"event":"Ideathon 2026","status":"confirmed"}', read: true, age: const Duration(hours: 20)),
    notice(4, 'record_entry', 'record', actor: '', data: '{"kind":"result","title":"Ideathon 2025","issuer":"IEEE NUTECH"}', read: true, age: const Duration(days: 12)),
  ]);

  screenStates('notifications', 'notifications', () => Phone(api: some().register), '/notifications');
  screenStates('no notifications', 'notifications_empty', () => Phone(api: FakeNotices([]).register), '/notifications');
  screenStates('notifications that did not load', 'notifications_error', () => Phone(api: (some()..failure = FakePosts.offline).register), '/notifications');

  testWidgets('opening one reads it and opens its page', (tester) async {
    final notices = some();
    final phone = Phone(api: notices.register);
    await phone.open(tester, '/notifications');
    expect(find.text('2 unread.'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Earlier'), findsOneWidget);
    await tester.tap(find.text('Hira Malik sent you a friend request.'));
    await tester.pumpAndSettle();
    expect(phone.location, '/friends?tab=received');
    expect(notices.calls, contains('markRead'));
    phone.router.pop();
    await tester.pumpAndSettle();
    expect(find.text('1 unread.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('one that could not be read is unread again', (tester) async {
    final notices = some();
    final phone = Phone(api: notices.register);
    await phone.open(tester, '/notifications');
    notices.failure = FakePosts.offline;
    await tester.tap(find.text('Hira Malik sent you a friend request.'));
    await tester.pumpAndSettle();
    phone.router.pop();
    await tester.pumpAndSettle();
    expect(find.text('2 unread.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('all are read at once, and come back when that fails', (tester) async {
    final notices = some();
    final phone = Phone(api: notices.register);
    await phone.open(tester, '/notifications');
    notices.failure = FakePosts.offline;
    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(find.text('2 unread.'), findsOneWidget);
    notices.failure = null;
    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(find.text('All caught up.'), findsOneWidget);
    expect(find.text('Mark all read'), findsNothing);
    expect(phone.container(tester).read(navBadgesProvider).notifications, 0);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('new ones arrive on top while it is open, also after a lost connection', (tester) async {
    final notices = some();
    final phone = Phone(api: notices.register);
    await phone.open(tester, '/notifications');
    notices.rows = [notice(5, 'friend_accepted', 'friend_requests', actor: 'Sana Tariq', age: Duration.zero), ...notices.rows];
    phone.realtime.emit(userTopic(fakeUserId), 'notification', {'id': id(5)});
    await tester.pumpAndSettle();
    expect(find.text('Sana Tariq accepted your friend request.'), findsOneWidget);
    notices.rows = [notice(6, 'society_post', 'societies', actor: '', data: '{"society":"IEEE NUTECH"}', age: Duration.zero), ...notices.rows];
    phone.realtime
      ..drop()
      ..reconnect();
    await tester.pumpAndSettle();
    expect(find.text('IEEE NUTECH posted.'), findsOneWidget);
    expect(phone.container(tester).read(noticesProvider).notices.map((n) => n.id).toSet(), hasLength(6));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('filters by what they are about', (tester) async {
    await Phone(api: some().register).open(tester, '/notifications');
    await tester.tap(find.text('Posts'));
    await tester.pumpAndSettle();
    expect(find.textContaining('commented on your post'), findsOneWidget);
    expect(find.textContaining('friend request.'), findsNothing);
    await tester.ensureVisible(find.text('Account'));
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing in this category'), findsOneWidget);
    await tester.tap(find.text('Show all'));
    await tester.pumpAndSettle();
    expect(find.textContaining('friend request.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('reads older pages as they are scrolled to', (tester) async {
    final notices = FakeNotices([
      for (var i = 1; i <= 70; i++)
        notice(
          i,
          'friend_accepted',
          'friend_requests',
          actor: 'Friend $i',
          read: true,
          age: Duration(hours: i),
        ),
    ]);
    await Phone(api: notices.register).open(tester, '/notifications');
    expect(notices.calls, ['read'], reason: 'older ones wait until someone comes near them');
    await tester.scrollUntilVisible(find.text('Friend 70 accepted your friend request.'), 600, scrollable: find.byType(Scrollable).first);
    expect(notices.calls, ['read', 'read ${notices.rows[49].createdAt}']);
    await tester.pumpWidget(const SizedBox());
  });

  test('every category web knows has its group', () {
    expect(NoticeGroup.of('messages'), NoticeGroup.social);
    expect(NoticeGroup.of('mentions'), NoticeGroup.posts);
    expect(NoticeGroup.of('university'), NoticeGroup.societies);
    expect(NoticeGroup.of('team'), NoticeGroup.ventures);
    expect(NoticeGroup.of('trust'), NoticeGroup.record);
    expect(NoticeGroup.of('billing'), NoticeGroup.account);
    expect(NoticeGroup.of('something new'), NoticeGroup.account);
  });
}
