import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/me/shared/parts.dart';
import 'package:skilient/features/me/shared/phone_data.dart';

/// Light, dark, or as the phone is. Kept on this phone, whoever is signed in; `lib/app.dart` gives it to MaterialApp.
final themeModeProvider = NotifierProvider<ThemeModeSetting, ThemeMode>(ThemeModeSetting.new);

class ThemeModeSetting extends Notifier<ThemeMode> {
  static const _key = 'theme_mode';

  /// Chosen since the start: what is read from the phone comes too late to matter.
  bool _chosen = false;

  @override
  ThemeMode build() {
    unawaited(_load());
    return ThemeMode.system;
  }

  Future<void> _load() async {
    try {
      final saved = ThemeMode.values.asNameMap()[await ref.read(phoneSettingsProvider).read(_key)];
      if (saved != null && !_chosen && ref.mounted) state = saved;
    } on Object {
      // Storage that can't be read leaves the phone's own.
    }
  }

  /// Throws when it can't be kept, and then nothing changes.
  Future<void> set(ThemeMode mode) async {
    await ref.read(phoneSettingsProvider).write(_key, mode.name);
    _chosen = true;
    state = mode;
  }
}

/// /settings/appearance.
class AppearanceScreen extends ConsumerWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListPage(
    title: 'Appearance',
    children: [
      SkCard(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: SavedChoice<ThemeMode>(
          value: ref.watch(themeModeProvider),
          options: const [
            (value: ThemeMode.system, title: 'Same as this phone', subtitle: null),
            (value: ThemeMode.light, title: 'Light', subtitle: null),
            (value: ThemeMode.dark, title: 'Dark', subtitle: null),
          ],
          save: (mode, _) => ref.read(themeModeProvider.notifier).set(mode),
        ),
      ),
      const SizedBox(height: 12),
      Text('Ticket codes always stay dark on white, so they scan.', style: context.skText.bodySm),
    ],
  );
}
