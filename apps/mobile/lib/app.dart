import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/app_effects.dart';
import 'package:skilient/core/theme/theme.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/chat/chat_effects.dart';
import 'package:skilient/features/settings/appearance.dart';
import 'package:skilient/providers.dart';
import 'package:skilient/router.dart';

class SkilientApp extends ConsumerWidget {
  const SkilientApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    title: 'Skilient',
    debugShowCheckedModeBanner: false,
    theme: skTheme(Brightness.light),
    darkTheme: skTheme(Brightness.dark),
    themeMode: ref.watch(themeModeProvider),
    routerConfig: ref.watch(routerProvider),
    builder: (context, child) => ref.watch(updateRequiredProvider)
        ? const UpdateRequired()
        : AppEffects(child: ChatEffects(onOpen: (path) => ref.read(routerProvider).push(path), child: child!)),
  );
}

/// Takes the app's place when the server no longer speaks to this build.
class UpdateRequired extends StatelessWidget {
  const UpdateRequired({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: SafeArea(
      child: SkEmpty(icon: Ph.arrowCircleUp, title: 'Update Skilient', description: 'This version is too old to connect. Install the latest one to carry on where you left off.'),
    ),
  );
}
