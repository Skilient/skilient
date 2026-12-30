import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/ui/coming_soon.dart';
import 'package:skilient/core/ui/image_source.dart';
import 'package:skilient/core/ui/ui.dart';

import '../support/pump.dart';

/// A plain picture, so nothing is loaded.
class _Swatch extends ImageProvider<_Swatch> {
  const _Swatch();

  @override
  Future<_Swatch> obtainKey(ImageConfiguration configuration) => Future.value(this);

  @override
  ImageStreamCompleter loadImage(_Swatch key, ImageDecoderCallback decode) {
    final recorder = ui.PictureRecorder();
    Canvas(recorder)
      ..drawRect(const Rect.fromLTWH(0, 0, 80, 60), Paint()..color = const Color(0xff60a5fa))
      ..drawCircle(const Offset(40, 30), 18, Paint()..color = const Color(0xfffacc15));
    return OneFrameImageStreamCompleter(SynchronousFuture(ImageInfo(image: recorder.endRecording().toImageSync(80, 60))));
  }
}

class _Missing extends ImageProvider<_Missing> {
  const _Missing();

  @override
  Future<_Missing> obtainKey(ImageConfiguration configuration) => Future.value(this);

  @override
  ImageStreamCompleter loadImage(_Missing key, ImageDecoderCallback decode) => OneFrameImageStreamCompleter(Future.error(StateError('no photo')));
}

const _outage = ApiFailure(kind: FailureKind.unavailable, message: ApiFailure.unavailableMessage, requestId: '1f2e3d4c-0000-4000-8000-000000000000');
const _offline = ApiFailure(kind: FailureKind.offline, message: ApiFailure.offlineMessage);

Widget _page(List<Widget> children, {double gap = 12}) => Scaffold(
  body: Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, child) in children.indexed) ...[if (i > 0) SizedBox(height: gap), child],
      ],
    ),
  ),
);

/// Each widget in the states worth a picture: name, height, page.
final Map<String, (double, Widget Function())> _pages = {
  'buttons': (
    470,
    () => _page([
      SkButton(label: 'Create account', onPressed: () {}),
      SkButton(label: 'Continue with Google', onPressed: () {}, variant: SkButtonVariant.secondary),
      SkButton(label: 'Skip for now', onPressed: () {}, variant: SkButtonVariant.ghost),
      SkButton(label: 'Delete message', onPressed: () {}, variant: SkButtonVariant.danger, icon: Ph.trash),
      const SkButton(label: 'Not yet', onPressed: null),
      SkButton(label: 'Signing in', onPressed: () {}, loading: true),
      SkButton(label: 'Fills the width', onPressed: () {}, expand: true),
    ]),
  ),
  'icon_buttons': (
    80,
    () => Scaffold(
      body: Row(
        children: [
          SkIconButton(icon: Ph.bell, label: 'Notifications', onPressed: () {}),
          SkIconButton(icon: Ph.bell, label: 'Notifications', onPressed: () {}, badge: 3),
          SkIconButton(icon: Ph.bell, label: 'Notifications', onPressed: () {}, badge: 120),
          SkIconButton(icon: Ph.pushPin, label: 'Pin', onPressed: () {}, selected: true),
          const SkIconButton(icon: Ph.pushPin, label: 'Pin', onPressed: null),
        ],
      ),
    ),
  ),
  'fields': (
    560,
    () => _page(gap: 20, [
      const SkField(label: 'Full name', hint: 'As on your student card'),
      SkField(
        label: 'University email',
        controller: TextEditingController(text: 'ayesha@lums.edu.pk'),
        help: 'We send a code to it.',
      ),
      SkField(
        label: 'Password',
        controller: TextEditingController(text: 'password'),
        obscure: true,
        error: 'Use at least 10 characters.',
      ),
      SkField(
        label: 'Username',
        controller: TextEditingController(text: 'ayesha'),
        enabled: false,
      ),
      SkSwitchRow(title: 'Read receipts', subtitle: 'Others see when you read their messages.', value: true, onChanged: (_) {}),
    ]),
  ),
  'switches': (
    240,
    () => Scaffold(
      body: Column(
        children: [
          SkSwitchRow(title: 'On', value: true, onChanged: (_) {}),
          SkSwitchRow(title: 'Off', value: false, onChanged: (_) {}),
          const SkSwitchRow(title: "Can't change", value: true, onChanged: null),
        ],
      ),
    ),
  ),
  'card': (
    160,
    () => _page([
      SkCard(
        onTap: () {},
        child: Builder(
          builder: (context) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Ideathon 2026', style: context.skText.h4),
              Text('Main Hall, Friday at 4 pm', style: context.skText.bodySm),
              Text('2026-12-28', style: context.skText.mono),
            ],
          ),
        ),
      ),
    ]),
  ),
  'tags_and_choices': (
    150,
    () => _page([
      const Wrap(
        spacing: 8,
        children: [
          SkTag('Verified', icon: Ph.sealCheck),
          SkTag('Draft'),
        ],
      ),
      Wrap(
        spacing: 8,
        children: [
          SkChoice(label: 'This week', selected: true, onChanged: (_) {}),
          SkChoice(label: 'Free', selected: false, onChanged: (_) {}, icon: Ph.ticket),
        ],
      ),
    ]),
  ),
  'avatars': (
    100,
    () => const Scaffold(
      body: Row(
        spacing: 12,
        children: [
          SkAvatar(name: 'Ayesha Khan'),
          SkAvatar(name: 'Bilal', online: true, size: 56),
          SkAvatar(name: 'Sana Mir', image: _Swatch(), size: 56),
          SkAvatar(name: 'Omar Ali', image: _Missing(), size: 56),
        ],
      ),
    ),
  ),
  'photo': (
    460,
    () => _page([
      SkPhoto(url: '', label: 'Photo 1 of 2', aspectRatio: 16 / 9, image: const _Swatch(), onTap: () {}),
      const SkPhoto(url: '', label: 'Photo 2 of 2', aspectRatio: 16 / 9, image: _Missing()),
    ]),
  ),
  'empty': (
    360,
    () => Scaffold(
      body: SkEmpty(title: 'No messages yet', description: 'Say hello to someone from your campus.', icon: Ph.chatCircle, actionLabel: 'Find people', onAction: () {}),
    ),
  ),
  'error': (
    360,
    () => Scaffold(
      body: SkError(error: _outage, onRetry: () {}),
    ),
  ),
  'error_offline': (
    360,
    () => Scaffold(
      body: SkError(error: _offline, onRetry: () {}),
    ),
  ),
  'skeleton': (140, () => _page(const [SkSkeleton(height: 40, radius: 20, width: 40), SkSkeleton(), SkSkeleton(width: 220)])),
  'coming_soon': (420, () => const ComingSoon('Events')),
};

void main() {
  for (final MapEntry(key: name, value: (height, page)) in _pages.entries) {
    goldenTest(name, 'ui_$name', page, size: Size(390, height));

    testWidgets('$name fits a small phone with larger text, and TalkBack can use it', (tester) async {
      await pumpScreen(
        tester,
        SingleChildScrollView(
          child: SizedBox(height: height * 1.6, child: page()),
        ),
        size: const Size(320, 640),
        textScale: 1.3,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await expectAccessible(tester);
    });
  }

  Widget opener(Future<void> Function(BuildContext context) open) => Scaffold(
    body: Builder(
      builder: (context) => TextButton(onPressed: () => open(context), child: const Text('Open')),
    ),
  );
  Future<void> press(WidgetTester tester) async {
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  goldenTest(
    'toast',
    'ui_toast',
    () => opener((context) async => showSkToast(context, 'Message deleted.', actionLabel: 'Undo')),
    settle: press,
    size: const Size(390, 200),
  );
  goldenTest(
    'sheet',
    'ui_sheet',
    () => opener(
      (context) => showSkSheet<void>(
        context,
        title: 'Share to a chat',
        builder: (_) => const SkField(label: 'Add a note'),
      ),
    ),
    settle: press,
    size: const Size(390, 420),
  );
  goldenTest(
    'confirm',
    'ui_confirm',
    () => opener((context) => confirmSk(context, title: 'Leave this chat?', message: "You won't get its messages any more.", confirmLabel: 'Leave', destructive: true)),
    settle: press,
    size: const Size(390, 420),
  );
  goldenTest(
    'loading, then content',
    'ui_async_loading',
    () => Scaffold(
      body: SkAsync<String>(value: const AsyncLoading(), loading: (_) => const SkSkeleton(height: 60), builder: (_, data) => Text(data)),
    ),
    size: const Size(390, 100),
  );
  goldenTest(
    'the four tabs',
    'ui_navigation',
    () => Scaffold(
      bottomNavigationBar: NavigationBar(
        destinations: const [
          NavigationDestination(icon: Icon(Ph.house), selectedIcon: Icon(Ph.houseFill), label: 'Home'),
          NavigationDestination(icon: Icon(Ph.chatCircle), selectedIcon: Icon(Ph.chatCircleFill), label: 'Chat'),
        ],
      ),
    ),
    size: const Size(390, 120),
  );

  testWidgets('a confirmation is only yes when it is pressed', (tester) async {
    final answers = <bool>[];
    await pumpScreen(tester, opener((context) async => answers.add(await confirmSk(context, title: 'T', message: 'M', confirmLabel: 'Leave'))));
    await press(tester);
    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();
    await press(tester);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await press(tester);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(answers, [true, false, false]);
  });

  testWidgets('content stays on screen while it is fetched again, or when that fails', (tester) async {
    var fails = false;
    final greeting = FutureProvider<String>((ref) async => fails ? throw _offline : 'hello');
    final screen = Consumer(
      builder: (context, ref, _) => Scaffold(
        body: SkAsync(value: ref.watch(greeting), loading: (_) => const Text('waiting'), builder: (_, data) => Text(data)),
      ),
    );
    await pumpScreen(tester, screen);
    expect(find.text('waiting'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('hello'), findsOneWidget);

    fails = true;
    ProviderScope.containerOf(tester.element(find.byType(Scaffold))).invalidate(greeting);
    await tester.pump();
    expect(find.text('hello'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('hello'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await pumpScreen(tester, screen);
    await tester.pumpAndSettle();
    expect(find.text("You're offline"), findsOneWidget);
  });

  testWidgets('a button that is working says so and ignores presses', (tester) async {
    var pressed = 0;
    await pumpScreen(
      tester,
      Scaffold(
        body: SkButton(label: 'Save', onPressed: () => pressed++, loading: true),
      ),
    );
    await tester.tap(find.byType(SkButton));
    expect(pressed, 0);
    expect(find.bySemanticsLabel('Save, working'), findsOneWidget);
  });

  testWidgets('photos load through the one place that can keep them on disk', (tester) async {
    addTearDown(() => SkImages.provider = SkImages.plain);
    final asked = <String>[];
    SkImages.provider = (url) {
      asked.add(url);
      return const _Swatch();
    };
    await pumpScreen(
      tester,
      _page(const [
        SkAvatar(name: 'A', imageUrl: 'https://m.test/a.webp'),
        SkAvatar(name: 'B', imageUrl: ''),
        SkPhoto(url: 'https://m.test/p.webp', label: 'Photo', aspectRatio: 1),
      ]),
    );
    await tester.pumpAndSettle();
    expect(asked.toSet(), {'https://m.test/a.webp', 'https://m.test/p.webp'});
  });
}
