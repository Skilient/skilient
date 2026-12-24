import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/providers.dart';
import '../core/theme/skilient_theme.dart';
import 'router.dart';

class SkilientApp extends ConsumerStatefulWidget {
  const SkilientApp({
    super.key,
    this.autoBootstrap = true,
  });

  final bool autoBootstrap;

  @override
  ConsumerState<SkilientApp> createState() => _SkilientAppState();
}

class _SkilientAppState extends ConsumerState<SkilientApp> {
  @override
  void initState() {
    super.initState();
    if (widget.autoBootstrap) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(ref.read(sessionProvider.notifier).bootstrap());
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'Skilient',
      debugShowCheckedModeBanner: false,
      theme: SkilientTheme.light(),
      darkTheme: SkilientTheme.dark(),
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
