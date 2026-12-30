import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/shared/badges.dart';

/// The bar of the four tabs: the title, then search and the bell.
class TabBarTop extends ConsumerWidget implements PreferredSizeWidget {
  const TabBarTop({super.key, required this.title, this.actions = const [], this.bottom});

  final String title;

  /// Before search and the bell.
  final List<Widget> actions;
  final PreferredSizeWidget? bottom;

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppBar(
    title: Text(title),
    centerTitle: false,
    bottom: bottom,
    actions: [
      ...actions,
      SkIconButton(icon: Ph.magnifyingGlass, label: 'Search', onPressed: () => context.push('/explore')),
      SkIconButton(icon: Ph.bell, label: 'Notifications', badge: ref.watch(navBadgesProvider.select((b) => b.notifications)), onPressed: () => context.push('/notifications')),
      const SizedBox(width: 4),
    ],
  );
}
