import 'package:go_router/go_router.dart';

import 'chat_conversation_screen.dart';

export 'chat_conversation_controller.dart';
export 'chat_conversation_screen.dart';
export 'chat_helpers.dart';
export 'chat_inbox_controller.dart';
export 'chat_inbox_screen.dart' show ChatTabScreen;
export 'chat_repository.dart';
export 'new_dm_sheet.dart';

/// Chat sub-routes owned exclusively by the `feat-chat` worker.
List<RouteBase> chatRoutes() => [
      GoRoute(
        path: '/chat/:threadId',
        builder: (_, state) => ChatConversationScreen(
          threadId: state.pathParameters['threadId'] ?? '',
          initialHighlightMessageId: state.uri.queryParameters['messageId'],
        ),
      ),
    ];
