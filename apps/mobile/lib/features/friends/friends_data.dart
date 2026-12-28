import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/gen/skilient/people/v1/people.pb.dart';
import 'package:skilient/providers.dart';
import 'package:skilient/shared/badges.dart';

final friendsProvider = FutureProvider.autoDispose<List<PersonCard>>(
  (ref) async => [for (final f in (await ref.watch(apiClientProvider).people.listFriends(ListFriendsRequest())).friends) f.person],
);

typedef FriendRequests = ({List<ListFriendRequestsResponse_Request> received, List<ListFriendRequestsResponse_Request> sent});

/// Both ways, read again when the number waiting changes under the reader.
final friendRequestsProvider = FutureProvider.autoDispose<FriendRequests>((ref) async {
  ref.watch(navBadgesProvider.select((b) => b.friends));
  final requests = (await ref.watch(apiClientProvider).people.listFriendRequests(ListFriendRequestsRequest())).requests;
  return (
    received: [
      for (final r in requests)
        if (r.direction == 'received') r,
    ],
    sent: [
      for (final r in requests)
        if (r.direction != 'received') r,
    ],
  );
});

typedef HiddenPeople = ({List<ListBlocksResponse_Blocked> blocked, List<ListMutesResponse_Muted> muted});

final hiddenPeopleProvider = FutureProvider.autoDispose<HiddenPeople>((ref) async {
  final people = ref.watch(apiClientProvider).people;
  final (blocks, mutes) = await (people.listBlocks(ListBlocksRequest()), people.listMutes(ListMutesRequest())).wait;
  return (blocked: blocks.blocked, muted: mutes.muted);
});

final suggestionsProvider = FutureProvider.autoDispose<List<PeopleYouMayKnowResponse_Suggestion>>(
  (ref) async => (await ref.watch(apiClientProvider).people.peopleYouMayKnow(PeopleYouMayKnowRequest(limit: 6))).suggestions,
);

/// After anything between two people changed, including the count on Friends.
void friendsChanged(WidgetRef ref) {
  ref
    ..invalidate(friendsProvider)
    ..invalidate(friendRequestsProvider)
    ..invalidate(hiddenPeopleProvider);
  unawaited(ref.read(navBadgesProvider.notifier).refresh());
}
