import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/features/chat/chat_list_screen.dart';
import 'package:skilient/features/chat/conversation_screen.dart';

/// The Chat tab.
final chatTabRoutes = <RouteBase>[
  GoRoute(path: '/chat', builder: (context, state) => const ChatListScreen()),
];

/// One conversation, over the tabs. `?message=` opens it at that message, and `&at=` says when that was sent.
final chatRoutes = <RouteBase>[
  GoRoute(
    path: '/chat/:threadId',
    builder: (context, state) {
      final id = state.pathParameters['threadId']!;
      return ConversationScreen(
        // Another chat is another screen, never this one with its messages swapped.
        key: ValueKey(id),
        threadId: id,
        messageId: state.uri.queryParameters['message'],
        messageAt: DateTime.tryParse(state.uri.queryParameters['at'] ?? ''),
      );
    },
  ),
];
