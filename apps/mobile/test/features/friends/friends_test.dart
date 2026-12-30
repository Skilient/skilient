import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/fakes/fakes.dart';
import 'package:skilient/features/friends/friends_screen.dart';
import 'package:skilient/gen/skilient/people/v1/people.connect.spec.dart' show PeopleService;
import 'package:skilient/gen/skilient/people/v1/people.pb.dart';

import '../me/support.dart';

PersonCard person(int n, String name, String username) => PersonCard(userId: id(n), fullName: name, username: username, department: 'Computer Science', graduationYear: 2027);

/// Everyone the signed-in student knows, or doesn't want to.
class FakePeople {
  final friends = [person(1, 'Bilal Ahmed', 'bilal'), person(2, 'Sana Tariq', 'sana')];
  final received = [person(3, 'Hamza Qureshi', 'hamza')];
  final sent = [person(4, 'Zara Malik', 'zara')];
  final blocked = ['Omar Farooq'];
  final muted = ['Noor Fatima'];
  final suggested = [
    PeopleYouMayKnowResponse_Suggestion(username: 'ali', fullName: 'Ali Raza', department: 'Computer Science', graduationYear: 2027, reason: 'Same batch · 2 mutual friends'),
  ];
  late final campus = FakeCampus(more: register);

  static String handle(String name) => name.split(' ').first.toLowerCase();

  void register(Api b) => b
    ..unary(PeopleService.listFriends, (req, ctx) async => ListFriendsResponse(friends: [for (final f in friends) ListFriendsResponse_Friend(person: f)]))
    ..unary(
      PeopleService.listFriendRequests,
      (req, ctx) async => ListFriendRequestsResponse(
        requests: [
          for (final p in received) ListFriendRequestsResponse_Request(id: 'from ${p.username}', direction: 'received', person: p),
          for (final p in sent) ListFriendRequestsResponse_Request(id: 'to ${p.username}', direction: 'sent', person: p),
        ],
      ),
    )
    ..unary(
      PeopleService.listBlocks,
      (req, ctx) async => ListBlocksResponse(
        blocked: [for (final n in blocked) ListBlocksResponse_Blocked(fullName: n, username: handle(n))],
      ),
    )
    ..unary(
      PeopleService.listMutes,
      (req, ctx) async => ListMutesResponse(
        muted: [for (final n in muted) ListMutesResponse_Muted(fullName: n, username: handle(n))],
      ),
    )
    ..unary(PeopleService.peopleYouMayKnow, (req, ctx) async => PeopleYouMayKnowResponse(suggestions: suggested))
    ..unary(PeopleService.dismissSuggestion, (req, ctx) async {
      campus.write('dismissSuggestion', req.username);
      return DismissSuggestionResponse();
    })
    ..unary(PeopleService.sendFriendRequest, (req, ctx) async {
      campus.write('sendFriendRequest', req.username);
      return SendFriendRequestResponse(requestId: 'to ${req.username}', status: 'pending');
    })
    ..unary(PeopleService.respondFriendRequest, (req, ctx) async {
      campus.write('respondFriendRequest', '${req.requestId} ${req.accept}');
      final asked = received.removeAt(0);
      if (req.accept) friends.add(asked);
      return RespondFriendRequestResponse();
    })
    ..unary(PeopleService.cancelFriendRequest, (req, ctx) async {
      campus.write('cancelFriendRequest', req.requestId);
      sent.clear();
      return CancelFriendRequestResponse();
    })
    ..unary(PeopleService.unfriend, (req, ctx) async {
      campus.write('unfriend', req.username);
      friends.removeWhere((f) => f.username == req.username);
      return UnfriendResponse();
    })
    ..unary(PeopleService.blockUser, (req, ctx) async {
      campus.write('blockUser', req.username);
      friends.removeWhere((f) => f.username == req.username);
      return BlockUserResponse();
    })
    ..unary(PeopleService.unblockUser, (req, ctx) async {
      campus.write('unblockUser', req.username);
      blocked.clear();
      return UnblockUserResponse();
    })
    ..unary(PeopleService.muteUser, (req, ctx) async {
      campus.write('muteUser', '${req.username} ${req.mute}');
      muted.clear();
      return MuteUserResponse();
    });
}

void main() {
  Future<FakePeople> open(WidgetTester tester, String tab) async {
    final people = FakePeople();
    await pumpScreen(
      tester,
      FriendsScreen(tab: tab),
      overrides: people.campus.overrides,
      size: const Size(390, 1400),
    );
    await tester.pumpAndSettle();
    return people;
  }

  testWidgets('a request is accepted once, and they are in Friends', (tester) async {
    final people = await open(tester, 'received');
    people.campus.failures['respondFriendRequest'] = noConnection;
    await press(tester, 'Accept');
    expect(find.text("You're offline. Check your connection and try again."), findsOneWidget);
    people.campus.failures.clear();
    await press(tester, 'Accept');
    expect(people.campus.calls.last, 'respondFriendRequest from hamza true');
    expect(find.text('No requests waiting'), findsOneWidget);
    expect(find.text('Friends (3)'), findsOneWidget);
  });

  testWidgets('a sent request can be taken back', (tester) async {
    final people = await open(tester, 'sent');
    await press(tester, 'Cancel');
    expect(people.campus.calls, ['cancelFriendRequest to zara']);
    expect(find.text('No requests sent'), findsOneWidget);
  });

  testWidgets('unfriending and blocking ask first', (tester) async {
    final people = await open(tester, 'friends');
    await tester.tap(find.byTooltip('More for Bilal Ahmed'));
    await tester.pumpAndSettle();
    await press(tester, 'Unfriend');
    expect(find.text('Unfriend Bilal Ahmed?'), findsOneWidget);
    await press(tester, 'Cancel');
    expect(people.campus.calls, isEmpty);

    await tester.tap(find.byTooltip('More for Bilal Ahmed'));
    await tester.pumpAndSettle();
    await press(tester, 'Block');
    expect(find.textContaining("Bilal isn't told."), findsOneWidget);
    await press(tester, 'Block');
    expect(people.campus.calls, ['blockUser bilal']);
    expect(find.text('Bilal Ahmed'), findsNothing);
  });

  testWidgets('blocks and mutes have their way back', (tester) async {
    final people = await open(tester, 'blocked');
    await press(tester, 'Unmute');
    await press(tester, 'Unblock');
    expect(find.textContaining("Your old friendship isn't restored"), findsOneWidget);
    await press(tester, 'Unblock');
    expect(people.campus.calls, ['muteUser noor false', 'unblockUser omar']);
    expect(find.text("You haven't blocked anyone"), findsOneWidget);
  });

  testWidgets('adds someone by username', (tester) async {
    final people = await open(tester, 'friends');
    await tester.enterText(field('Add a friend by username'), 'a b');
    await tester.tap(find.byTooltip('Send request'));
    await tester.pumpAndSettle();
    expect(find.text('Usernames are 3 to 30 letters, numbers or underscores.'), findsOneWidget);

    await tester.enterText(field('Add a friend by username'), '@Maham_K');
    await tester.tap(find.byTooltip('Send request'));
    await tester.pumpAndSettle();
    expect(people.campus.calls, ['sendFriendRequest maham_k']);
    expect(find.text('Request sent to @maham_k.'), findsOneWidget);

    people.campus.failures['sendFriendRequest'] = fakeRefusal('people', 'no_such_user');
    await tester.enterText(field('Add a friend by username'), 'nobody');
    await tester.tap(find.byTooltip('Send request'));
    await tester.pumpAndSettle();
    expect(find.text('No one has that username.'), findsOneWidget);
  });

  testWidgets('someone dismissed can be brought back until it is sent', (tester) async {
    final people = await open(tester, 'friends');
    await tester.tap(find.byTooltip('Dismiss Ali Raza'));
    await tester.pumpAndSettle();
    expect(find.text('Ali Raza'), findsNothing);
    await press(tester, 'Undo');
    expect(find.text('Ali Raza'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    expect(people.campus.calls, isEmpty);

    await tester.tap(find.byTooltip('Dismiss Ali Raza'));
    await tester.pump(const Duration(seconds: 8));
    expect(people.campus.calls, ['dismissSuggestion ali']);
  });

  testWidgets('leaving the page still tells people who was dismissed', (tester) async {
    final people = await open(tester, 'friends');
    await tester.tap(find.byTooltip('Dismiss Ali Raza'));
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
    expect(people.campus.calls, ['dismissSuggestion ali']);
  });

  testWidgets('a link opens its tab, and a message opens the chat', (tester) async {
    final people = FakePeople();
    final app = people.campus.app();
    await app.start(tester, at: '/friends?tab=received');
    expect(find.text('Hamza Qureshi'), findsOneWidget);
    await press(tester, 'Friends (2)');
    await tester.ensureVisible(find.byTooltip('Message Sana Tariq'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Message Sana Tariq'));
    await tester.pumpAndSettle();
    expect(people.campus.calls, ['getOrCreateDm sana']);
    expect(app.location, '/chat/${id(71)}');
  });

  pageTests('friends', 'friends', () => const FriendsScreen(), campus: () => FakePeople().campus);
  pageTests('requests', 'requests', () => const FriendsScreen(tab: 'received'), campus: () => FakePeople().campus, height: 480);
  pageTests('blocks and mutes', 'blocked', () => const FriendsScreen(tab: 'blocked'), campus: () => FakePeople().campus, height: 600);
  pageTests(
    'no friends',
    'friends_empty',
    () => const FriendsScreen(),
    campus: () {
      final people = FakePeople();
      people.friends.clear();
      people.suggested.clear();
      return people.campus;
    },
  );
}
