import 'package:app_links/app_links.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/app.dart';
import 'package:skilient/core/config/app_env.dart';
import 'package:skilient/core/live.dart';
import 'package:skilient/monitoring.dart';
import 'package:skilient/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // First of all: a build that names a host its flavor may not talk to stops here.
  final env = AppEnv.fromDefines();
  await runMonitored(env, () async {
    final core = await LiveCore.start(env);
    runApp(ProviderScope(overrides: liveOverrides(core, links: AppLinks().uriLinkStream), retry: retryRead, child: const SkilientApp()));
  });
}
