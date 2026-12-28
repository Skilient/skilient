import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/realtime/realtime_client.dart';
import 'package:skilient/gen/skilient/messaging/v1/messaging.pb.dart';
import 'package:skilient/gen/skilient/notify/v1/notify.pb.dart';
import 'package:skilient/gen/skilient/people/v1/people.pb.dart';
import 'package:skilient/providers.dart';

@immutable
class NavBadges {
  const NavBadges({this.notifications = 0, this.chat = 0, this.friends = 0});

  final int notifications, chat, friends;

  NavBadges copyWith({int? notifications, int? chat, int? friends}) =>
      NavBadges(notifications: notifications ?? this.notifications, chat: chat ?? this.chat, friends: friends ?? this.friends);
}

/// The unread counts on the bell, the Chat tab and Friends. Each service sends `badge {key, count}` on the person's
/// topic when its count changes; they are all read again whenever that topic goes live.
final navBadgesProvider = NotifierProvider<NavBadgesNotifier, NavBadges>(NavBadgesNotifier.new);

class NavBadgesNotifier extends Notifier<NavBadges> {
  @override
  NavBadges build() {
    final userId = ref.watch(viewerIdProvider);
    if (userId == null) return const NavBadges();
    final sub = ref.watch(realtimeClientProvider).subscribe(userTopic(userId)).listen(_receive);
    ref.onDispose(sub.cancel);
    unawaited(refresh());
    return const NavBadges();
  }

  void _receive(RealtimeMessage message) {
    if (message.event == RealtimeMessage.subscribed) return unawaited(refresh());
    final count = message.payload['count'];
    if (message.event != 'badge' || count is! int) return;
    set(message.payload['key'], count);
  }

  /// Also for a screen that knows better at once: a chat that was just read.
  void set(Object? key, int count) => state = switch (key) {
    'notifications' => state.copyWith(notifications: count),
    'chat' => state.copyWith(chat: count),
    'friends' => state.copyWith(friends: count),
    _ => state,
  };

  Future<void> refresh() async {
    final api = ref.read(apiClientProvider);
    Future<void> read(String key, Future<int> Function() ask) async {
      try {
        final count = await ask();
        if (ref.mounted) set(key, count);
      } on Object {
        // The old count stays; the next change or reconnect brings a new one.
      }
    }

    await Future.wait([
      read('notifications', () async => (await api.notify.unreadCount(UnreadCountRequest())).count),
      read('chat', () async => (await api.messaging.unreadChatCount(UnreadChatCountRequest())).count),
      read('friends', () async => (await api.people.pendingFriendRequestCount(PendingFriendRequestCountRequest())).count),
    ]);
  }
}
