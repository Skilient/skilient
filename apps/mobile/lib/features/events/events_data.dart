import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/features/events/event_models.dart';
import 'package:skilient/features/me/shared/json_doc.dart';
import 'package:skilient/gen/skilient/community/v1/community.pb.dart';
import 'package:skilient/gen/skilient/messaging/v1/messaging.pb.dart' show EventChatRequest;
import 'package:skilient/providers.dart';

/// `upcoming`, `mine` or `past`, and a type or empty for all of them.
typedef EventList = ({String when, String type});

final eventsProvider = FutureProvider.autoDispose.family<List<EventCard>, EventList>((ref, list) async {
  final reply = await ref.watch(apiClientProvider).community.societyEvents(SocietyEventsRequest(when: list.when, type: list.type));
  return [for (final doc in jsonDocs(reply.json)) EventCard(doc)];
});

final eventProvider = FutureProvider.autoDispose.family<EventPage, String>(
  (ref, id) async => EventPage(jsonDoc((await ref.watch(apiClientProvider).community.eventPage(EventPageRequest(eventId: id))).json)),
);

/// The event's chat, once the reader is in it; null when there is none, or it can't be known.
final eventChatProvider = FutureProvider.autoDispose.family<String?, String>((ref, id) async {
  try {
    final chat = (await ref.watch(apiClientProvider).messaging.eventChat(EventChatRequest(eventId: id))).threadId;
    return chat.isEmpty ? null : chat;
  } on Object {
    return null;
  }
});

/// After registering, cancelling or answering: everything about events is read again when it is next on screen.
void eventsChanged(WidgetRef ref) {
  ref
    ..invalidate(eventsProvider)
    ..invalidate(eventProvider)
    ..invalidate(eventChatProvider);
}
