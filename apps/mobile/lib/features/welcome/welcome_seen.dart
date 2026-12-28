import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Whether this phone has shown the pitch. Not account state: it is only what to open first.
final welcomeSeenProvider = AsyncNotifierProvider<WelcomeSeen, bool>(WelcomeSeen.new);

class WelcomeSeen extends AsyncNotifier<bool> {
  static const _key = 'welcome_seen';

  @override
  Future<bool> build() async {
    try {
      return (await SharedPreferences.getInstance()).getBool(_key) ?? false;
    } on Object {
      // Storage that can't be read costs the person one more look at the pitch, nothing else.
      return false;
    }
  }

  /// Doesn't change [state]: the pages stay as they are until the next visit.
  Future<void> save() async {
    try {
      await (await SharedPreferences.getInstance()).setBool(_key, true);
    } on Object {
      // The same.
    }
  }
}
