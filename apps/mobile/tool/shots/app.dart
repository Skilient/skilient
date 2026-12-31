// The app, opening one screen after another for the pitch screenshots (tool/shots/take.sh, .github/workflows/pitch.yml).
// Signs in as the demo world's main student and prints "SHOT <name>" when a screen has settled. Never part of a build
// anyone installs: it is a target of its own, and only the dev flavor may talk to the local stack.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/app.dart';
import 'package:skilient/core/config/app_env.dart';
import 'package:skilient/core/live.dart';
import 'package:skilient/providers.dart';
import 'package:skilient/router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final core = await LiveCore.start(AppEnv.fromDefines());
  if (core.session.current == null) {
    await core.auth.signInWithPassword(email: const String.fromEnvironment('SHOTS_EMAIL'), password: const String.fromEnvironment('SHOTS_PASSWORD'));
  }
  final container = ProviderContainer(overrides: liveOverrides(core, links: const Stream.empty()), retry: retryRead);
  runApp(UncontrolledProviderScope(container: container, child: const SkilientApp()));
  final screens = (jsonDecode(utf8.decode(base64Decode(const String.fromEnvironment('SHOTS_SCREENS')))) as Map<String, dynamic>).cast<String, String>();
  await Future<void>.delayed(const Duration(seconds: 12));
  for (final MapEntry(key: name, value: path) in screens.entries) {
    container.read(routerProvider).go(path);
    await Future<void>.delayed(const Duration(seconds: 7));
    debugPrint('SHOT $name');
    await Future<void>.delayed(const Duration(seconds: 4));
  }
  debugPrint('SHOT done');
}
