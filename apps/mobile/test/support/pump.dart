import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/theme/theme.dart';

/// A mid-range Android phone.
const phone = Size(390, 844);

/// Shows one screen with the app's theme, at phone size, over the given overrides (lib/providers.dart).
Future<void> pumpScreen(WidgetTester tester, Widget screen, {List<Override> overrides = const [], Brightness brightness = Brightness.light, Size size = phone, double textScale = 1}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      // A failed provider stays failed in tests, so its error state can be seen.
      retry: (_, _) => null,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: skTheme(brightness),
        home: MediaQuery(
          data: MediaQueryData(size: size, textScaler: TextScaler.linear(textScale), disableAnimations: true),
          child: screen,
        ),
      ),
    ),
  );
}

/// Compares a screen with its golden images in light and dark: `goldens/<name>_light.png` beside the test file.
/// `flutter test --update-goldens <file>` rewrites them. [settle] pumps until the screen is in the state to show.
void goldenTest(String description, String name, Widget Function() screen, {List<Override> Function()? overrides, Future<void> Function(WidgetTester tester)? settle, Size size = phone}) {
  for (final brightness in Brightness.values) {
    testWidgets('$description (${brightness.name})', (tester) async {
      await pumpScreen(tester, screen(), overrides: overrides?.call() ?? const [], brightness: brightness, size: size);
      await (settle?.call(tester) ?? tester.pumpAndSettle());
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/${name}_${brightness.name}.png'));
    });
  }
}

/// TalkBack can name every control, and every one is at least 48 dp to touch. Call it on each screen's main state.
Future<void> expectAccessible(WidgetTester tester) async {
  final handle = tester.ensureSemantics();
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  handle.dispose();
}
