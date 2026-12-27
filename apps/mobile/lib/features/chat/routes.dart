import 'package:go_router/go_router.dart';
import 'package:skilient/core/ui/coming_soon.dart';

/// The Chat tab.
final chatTabRoutes = <RouteBase>[
  GoRoute(path: '/chat', builder: (context, state) => const ComingSoon('Chat')),
];

/// One conversation, over the tabs.
final chatRoutes = <RouteBase>[
  GoRoute(path: '/chat/:threadId', builder: (context, state) => const ComingSoon('Conversation')),
];
