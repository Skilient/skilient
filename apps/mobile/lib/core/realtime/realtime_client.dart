/// One live message on a topic (services/realtime/src/hub.ts).
class RealtimeMessage {
  const RealtimeMessage({required this.topic, required this.event, this.payload = const {}, this.id = ''});

  final String topic;

  /// `message.sent`, `typing`, `read`, `badge`, ... or [subscribed].
  final String event;
  final Map<String, Object?> payload;
  final String id;

  /// Sent by the client itself each time the topic goes live, including after a reconnect. Nothing is replayed, so a
  /// screen catches up on what it missed when it sees this.
  static const subscribed = 'subscribed';
}

class Presence {
  const Presence({required this.online, this.lastActiveAt});

  final bool online;
  final DateTime? lastActiveAt;
}

enum RealtimeStatus { offline, connecting, online }

/// One socket for the whole app, open while it is in the foreground (docs/mobile/plan.md §5). It closes 60 seconds
/// after the app goes to the background and reconnects with backoff.
abstract interface class RealtimeClient {
  RealtimeStatus get status;
  Stream<RealtimeStatus> get statuses;

  /// Listens to `user:{id}`, `thread:{id}` or `feed:{id}` while the stream has a listener. Several listeners on one
  /// topic share the subscription.
  Stream<RealtimeMessage> subscribe(String topic);

  /// Tells the others in a thread this person is typing. The topic must be subscribed; the hub passes on one a second.
  void typing(String threadId);

  /// Asks who is online, at most 50 people at a time; the answers come on [presence], by user id.
  void requestPresence(Iterable<String> userIds);
  Stream<Map<String, Presence>> get presence;

  /// Hides this person's own presence (their "show when I'm active" setting).
  void setPresenceHidden(bool hidden);

  /// Opens the socket for the signed-in person; does nothing when it is open.
  Future<void> connect();

  /// Closes it for good, at sign-out.
  Future<void> close();
}

String threadTopic(String threadId) => 'thread:$threadId';
String userTopic(String userId) => 'user:$userId';
