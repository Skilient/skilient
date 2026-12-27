import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/ui/ui.dart';

/// The four tabs. Each keeps its place and its scroll; pressing the current one goes back to its top page.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: shell,
    bottomNavigationBar: NavigationBar(
      selectedIndex: shell.currentIndex,
      onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
      destinations: const [
        NavigationDestination(icon: Icon(Ph.house), selectedIcon: Icon(Ph.houseFill), label: 'Home'),
        NavigationDestination(icon: Icon(Ph.calendarBlank), selectedIcon: Icon(Ph.calendarBlankFill), label: 'Events'),
        NavigationDestination(icon: Icon(Ph.chatCircle), selectedIcon: Icon(Ph.chatCircleFill), label: 'Chat'),
        NavigationDestination(icon: Icon(Ph.user), selectedIcon: Icon(Ph.userFill), label: 'Me'),
      ],
    ),
  );
}
