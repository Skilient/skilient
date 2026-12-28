import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/app.dart';
import 'package:skilient/core/config/app_env.dart';
import 'package:skilient/providers.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // First of all: a build that names a host its flavor may not talk to stops here.
  final env = AppEnv.fromDefines();
  runApp(ProviderScope(overrides: [appEnvProvider.overrideWithValue(env)], child: const SkilientApp()));
}
