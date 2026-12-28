import 'dart:convert';

import 'package:skilient/core/push/push_crypto.dart';

/// What one push says, once it is opened.
class PushNotice {
  PushNotice({required this.title, required this.body, required this.path, required this.tag});

  final String title;
  final String body;

  /// The in-app path to open.
  final String path;

  /// A newer notification with the same tag takes this one's place: `thread:{id}` for a chat.
  final String tag;

  static String threadTag(String threadId) => 'thread:$threadId';

  /// The chat it is about; null for everything else.
  String? get threadId => tag.startsWith('thread:') ? tag.substring(7) : null;

  /// Opens a data message `{"v": "1", "p": "<base64url>"}`; null when it isn't one this phone can read.
  static Future<PushNotice?> open(Map<String, Object?> data, PushKeys keys) async {
    final payload = data['p'];
    if (data['v'] != '1' || payload is! String) return null;
    try {
      final json = jsonDecode(utf8.decode(await keys.decrypt(fromBase64Url(payload))));
      if (json is! Map<String, Object?>) return null;
      String text(String key) => json[key] is String ? json[key]! as String : '';
      final url = text('url');
      return PushNotice(
        title: text('title').isEmpty ? 'Skilient' : text('title'),
        body: text('body'),
        path: url.startsWith('/') && !url.startsWith('//') ? url : '/notifications',
        tag: text('tag').isEmpty ? url : text('tag'),
      );
    } on FormatException {
      return null;
    }
  }
}
