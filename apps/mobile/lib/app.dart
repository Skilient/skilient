import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/theme/theme.dart';
import 'package:skilient/router.dart';

class SkilientApp extends ConsumerWidget {
  const SkilientApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    title: 'Skilient',
    debugShowCheckedModeBanner: false,
    theme: skTheme(Brightness.light),
    darkTheme: skTheme(Brightness.dark),
    routerConfig: ref.watch(routerProvider),
  );
}
