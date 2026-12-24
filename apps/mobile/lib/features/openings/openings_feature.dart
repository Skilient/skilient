import 'package:go_router/go_router.dart';

import 'screens/create_idea_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/idea_detail_screen.dart';
import 'screens/ideas_list_screen.dart';
import 'screens/pymk_screen.dart';

export 'controllers/explore_controller.dart';
export 'controllers/ideas_controller.dart';
export 'controllers/openings_hub_controller.dart';
export 'controllers/pymk_controller.dart';
export 'data/openings_dto.dart';
export 'data/openings_repository.dart';
export 'screens/create_idea_screen.dart';
export 'screens/explore_screen.dart';
export 'screens/idea_detail_screen.dart';
export 'screens/ideas_list_screen.dart';
export 'screens/openings_tab_screen.dart';
export 'screens/pymk_screen.dart';
export 'widgets/idea_widgets.dart';

/// Openings sub-routes owned exclusively by the `feat-openings` worker.
List<RouteBase> openingsRoutes() => [
      GoRoute(
        path: '/ideas',
        builder: (_, _) => const IdeasListScreen(),
      ),
      GoRoute(
        path: '/ideas/new',
        builder: (_, _) => const CreateIdeaScreen(),
      ),
      GoRoute(
        path: '/ideas/:id',
        builder: (_, state) => IdeaDetailScreen(
          ideaId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: '/explore',
        builder: (_, _) => const ExploreScreen(),
      ),
      GoRoute(
        path: '/pymk',
        builder: (_, _) => const PymkScreen(),
      ),
    ];
