import 'package:skilient/core/api/api_client.dart';

/// The key of something a person may have to press twice. It stays the same while what they send is the same, so a
/// retry isn't done twice; the services refuse one key for two different requests, so changed content gets a new one.
class RetryKey {
  UserAction? _action;
  Object? _content;

  UserAction of(Object content) {
    if (_action == null || _content != content) {
      _action = UserAction();
      _content = content;
    }
    return _action!;
  }

  /// It went through: the next one is a new action, even with the same content.
  void done() => _action = null;
}
