import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient/core/push/push_client.dart';
import 'package:skilient/core/realtime/realtime_client.dart';
import 'package:skilient/features/chat/chat_effects.dart';
import 'package:skilient/features/chat/data/chat_disk.dart';
import 'package:skilient/features/chat/data/visible.dart';

import '../../support/pump.dart';
import 'support.dart';

void main() {
  testWidgets('a message for someone elsewhere in the app says who, and opens the chat', (tester) async {
    final chat = FakeChat()
      ..addRoom()
      ..put(dm, ali, 'Hi')
      ..put(room, sara, 'Hello all');
    await chat.realtime.connect();
    final opened = <String>[];
    late WidgetRef ref;
    await pumpScreen(
      tester,
      ChatEffects(
        onOpen: opened.add,
        child: Scaffold(
          body: Consumer(
            builder: (_, r, _) {
              ref = r;
              return const Text('Home');
            },
          ),
        ),
      ),
      overrides: chat.overrides,
    );
    await settle(tester);
    chat.receive(dm, ali, 'Are you there?');
    await settle(tester);
    expect(find.text('New message from Ali Raza'), findsOneWidget);
    await tester.tap(find.text('Open'));
    await settle(tester);
    expect(opened, ['/chat/$dm']);
    chat.receive(room, sara, 'Meeting at six');
    await settle(tester);
    expect(find.text('New message in Solar Dryer'), findsOneWidget);
    ScaffoldMessenger.of(tester.element(find.text('Home'))).clearSnackBars();
    await settle(tester);

    Future<void> quiet(String why) async {
      chat.receive(dm, ali, 'Another');
      await settle(tester);
      expect(find.byType(SnackBar), findsNothing, reason: why);
    }

    ref.read(visibleChatProvider).show(dm);
    await quiet('the chat is on screen');
    ref.read(visibleChatProvider).hide(dm);
    chat.threads[dm]!.muted = true;
    await quiet('the chat is muted');
    chat.threads[dm]!.muted = false;
    chat.push.current = PushPermission.granted;
    await quiet('the phone says it itself');
    chat.realtime.emit(userTopic(me), 'badge', {'key': 'notifications', 'count': 3});
    await settle(tester);
    expect(find.byType(SnackBar), findsNothing);
  });

  test('what chat keeps on the phone is read back, cleaned up and deleted', () async {
    final home = await Directory.systemTemp.createTemp('chat-disk');
    addTearDown(() => home.delete(recursive: true));
    final disk = FileChatDisk(() async => home);
    expect(await disk.read('drafts'), isNull);
    await disk.write('drafts', {'user': me, 'drafts': {dm: 'half'}});
    final kept = await disk.keepImage('one', Uint8List.fromList([1, 2, 3])), old = await disk.keepImage('two', Uint8List.fromList([4]));
    await disk.dropImages(keep: {kept});
    expect(await disk.readImage(kept), [1, 2, 3]);
    expect(await disk.readImage(old), isNull);
    expect((await FileChatDisk(() async => home).read('drafts'))!['drafts'], {dm: 'half'});
    await File('${home.path}/chat/state/drafts.json').writeAsString('{"cut');
    expect(await disk.read('drafts'), isNull);
    await disk.clear();
    expect(Directory('${home.path}/chat').existsSync(), isFalse);
    // A phone that can't be written to still sends messages: only the copy on disk is lost.
    final broken = FileChatDisk(() async => throw const FileSystemException('full'));
    await broken.write('drafts', const {});
    expect(await broken.read('drafts'), isNull);
  });
}
