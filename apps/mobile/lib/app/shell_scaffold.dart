import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/providers.dart';
import '../core/theme/skilient_theme.dart';

/// Persistent 5-tab Liquid Glass phone dock: Home, Openings, Ventures, Chat, Me.
class ShellScaffold extends ConsumerWidget {
  const ShellScaffold({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.skl;
    final badges = ref.watch(shellCountsProvider);

    final destinations = [
      _DockItem(
        label: 'Home',
        icon: SkilientIcons.home,
        activeIcon: SkilientIcons.homeFill,
        badgeCount: 0,
      ),
      _DockItem(
        label: 'Openings',
        icon: SkilientIcons.openings,
        activeIcon: SkilientIcons.openingsFill,
        badgeCount: badges.openings,
      ),
      _DockItem(
        label: 'Ventures',
        icon: SkilientIcons.ventures,
        activeIcon: SkilientIcons.venturesFill,
        badgeCount: badges.ventures,
      ),
      _DockItem(
        label: 'Chat',
        icon: SkilientIcons.chat,
        activeIcon: SkilientIcons.chatFill,
        badgeCount: badges.chat,
      ),
      _DockItem(
        label: 'Me',
        icon: SkilientIcons.profile,
        activeIcon: SkilientIcons.profileFill,
        badgeCount: badges.meHubTotal,
      ),
    ];

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          decoration: BoxDecoration(
            color: c.glassBgElevated,
            borderRadius: SkilientRadii.cardBorder,
            border: Border.all(color: c.glassBorder),
            boxShadow: [
              BoxShadow(
                color: c.glassShadow,
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              for (var i = 0; i < destinations.length; i++)
                Expanded(
                  child: _DockTabButton(
                    item: destinations[i],
                    selected: navigationShell.currentIndex == i,
                    onTap: () => navigationShell.goBranch(
                      i,
                      initialLocation: i == navigationShell.currentIndex,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DockItem {
  const _DockItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.badgeCount,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final int badgeCount;
}

class _DockTabButton extends StatelessWidget {
  const _DockTabButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _DockItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final fg = selected ? Colors.white : c.muted;

    return Semantics(
      selected: selected,
      button: true,
      label: item.badgeCount > 0
          ? '${item.label}, ${item.badgeCount} unread'
          : item.label,
      child: Material(
        color: selected ? c.selectedSolid : Colors.transparent,
        borderRadius: SkilientRadii.tileBorder,
        child: InkWell(
          onTap: onTap,
          borderRadius: SkilientRadii.tileBorder,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(
                      selected ? item.activeIcon : item.icon,
                      size: 21,
                      color: fg,
                    ),
                    if (item.badgeCount > 0)
                      Positioned(
                        right: -9,
                        top: -5,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: c.signal,
                            borderRadius: SkilientRadii.pillBorder,
                          ),
                          child: Text(
                            item.badgeCount > 99 ? '99+' : '${item.badgeCount}',
                            style: SkilientTypography.mono(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SkilientTypography.ui(
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: fg,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
