import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/providers.dart';

import 'support/fake_core.dart';

/// Runs before every test file: puts the fakes behind the core's providers, and loads the app's fonts, so golden images
/// show real text and icons.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  testDefaults = const FakeCore();
  const fonts = {
    'SpaceGrotesk': ['SpaceGrotesk-Regular', 'SpaceGrotesk-Medium', 'SpaceGrotesk-SemiBold'],
    'Spectral': ['Spectral-Medium', 'Spectral-SemiBold'],
    'JetBrainsMono': ['JetBrainsMono-Regular'],
    'Phosphor': ['Phosphor'],
    'PhosphorFill': ['Phosphor-Fill'],
  };
  for (final MapEntry(key: family, value: files) in fonts.entries) {
    final loader = FontLoader(family);
    for (final file in files) {
      loader.addFont(File('assets/fonts/$file.ttf').readAsBytes().then((b) => ByteData.sublistView(b)));
    }
    await loader.load();
  }
  await testMain();
}
