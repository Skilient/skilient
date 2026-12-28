import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

/// Chat's own files on this phone: drafts, unsent messages and the images waiting to go with them.
abstract interface class ChatDisk {
  /// What was written last under [name]; null for nothing, or nothing readable.
  Future<Map<String, Object?>?> read(String name);
  Future<void> write(String name, Map<String, Object?> state);

  /// Keeps an image and returns its address for [readImage].
  Future<String> keepImage(String id, Uint8List bytes);
  Future<Uint8List?> readImage(String address);

  /// The same image, to draw.
  ImageProvider imageAt(String address);

  /// Deletes the images whose address isn't in [keep].
  Future<void> dropImages({Set<String> keep = const {}});

  /// Deletes everything.
  Future<void> clear();
}

/// In the app's private folder, which Android keeps from other apps and out of backups.
class FileChatDisk implements ChatDisk {
  FileChatDisk([Future<Directory> Function()? home]) : _home = home ?? getApplicationSupportDirectory;

  final Future<Directory> Function() _home;

  /// One after another, so an old state never lands on a newer one.
  Future<void> _last = Future.value();

  Future<Directory> _folder(String name) async => Directory('${(await _home()).path}/chat/$name').create(recursive: true);
  Future<File> _state(String name) async => File('${(await _folder('state')).path}/$name.json');

  Future<void> _then(Future<void> Function() action) => _last = _last.then((_) => action()).catchError((Object _) {
    // A full or unreadable disk costs the drafts after a restart, never the message being written.
  });

  @override
  Future<Map<String, Object?>?> read(String name) async {
    try {
      await _last;
      final file = await _state(name);
      if (!file.existsSync()) return null;
      final json = jsonDecode(await file.readAsString());
      return json is Map<String, Object?> ? json : null;
    } on Object {
      return null;
    }
  }

  @override
  Future<void> write(String name, Map<String, Object?> state) => _then(() async {
    final file = await _state(name);
    // Beside it first: a phone that dies half way keeps the old one.
    final next = File('${file.path}.new');
    await next.writeAsString(jsonEncode(state), flush: true);
    await next.rename(file.path);
  });

  @override
  Future<String> keepImage(String id, Uint8List bytes) async => (await File('${(await _folder('images')).path}/$id').writeAsBytes(bytes, flush: true)).path;

  @override
  Future<Uint8List?> readImage(String address) async {
    try {
      return await File(address).readAsBytes();
    } on FileSystemException {
      return null;
    }
  }

  @override
  ImageProvider imageAt(String address) => FileImage(File(address));

  @override
  Future<void> dropImages({Set<String> keep = const {}}) => _then(() async {
    await for (final file in (await _folder('images')).list()) {
      if (!keep.contains(file.path)) await file.delete();
    }
  });

  @override
  Future<void> clear() => _then(() async {
    final folder = Directory('${(await _home()).path}/chat');
    if (folder.existsSync()) await folder.delete(recursive: true);
  });
}

final chatDiskProvider = Provider<ChatDisk>((ref) => FileChatDisk());
