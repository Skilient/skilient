import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/shared/badges.dart';

/// The four tabs. Each keeps its place and its scroll; pressing the current one goes back to its top page.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: shell,
    bottomNavigationBar: NavigationBar(
      selectedIndex: shell.currentIndex,
      onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
      destinations: [
        const NavigationDestination(icon: Icon(Ph.house), selectedIcon: Icon(Ph.houseFill), label: 'Home'),
        const NavigationDestination(icon: Icon(Ph.calendarBlank), selectedIcon: Icon(Ph.calendarBlankFill), label: 'Events'),
        _chat(ref.watch(navBadgesProvider.select((b) => b.chat))),
        const NavigationDestination(icon: Icon(Ph.user), selectedIcon: Icon(Ph.userFill), label: 'Me'),
      ],
    ),
  );

  static NavigationDestination _chat(int unread) {
    Widget icon(IconData data) => Badge(isLabelVisible: unread > 0, label: Text(unread > 99 ? '99+' : '$unread'), child: Icon(data));
    return NavigationDestination(icon: icon(Ph.chatCircle), selectedIcon: icon(Ph.chatCircleFill), label: 'Chat', tooltip: unread > 0 ? 'Chat, $unread unread' : 'Chat');
  }
}
