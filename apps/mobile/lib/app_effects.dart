import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/gate/gate.dart';
import 'package:skilient/features/me/shared/phone_data.dart';
import 'package:skilient/providers.dart';
import 'package:skilient/router.dart';

/// What the whole app does beside its screens: goes live when someone is in, and opens the page that a tapped
/// notification or a link asks for.
class AppEffects extends ConsumerStatefulWidget {
  const AppEffects({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppEffects> createState() => _AppEffectsState();
}

class _AppEffectsState extends ConsumerState<AppEffects> {
  static const _tabs = {'/feed', '/events', '/chat', '/me'};

  final _subscriptions = <StreamSubscription<Object?>>[];

  /// Asked for before the person could see it: opened once they are in.
  String? _waiting;

  @override
  void initState() {
    super.initState();
    // From here on it deletes the saved tickets and searches when the session ends, however it ends.
    ref.read(personalDataProvider);
    final push = ref.read(pushClientProvider);
    _subscriptions
      ..add(push.opens.listen(_open))
      ..add(ref.read(incomingLinksProvider).listen(_openLink));
    unawaited(push.initialOpen().then((path) => path == null || !mounted ? null : _open(path)));
    ref.listenManual(stageProvider, (_, stage) => _stageChanged(stage), fireImmediately: true);
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    super.dispose();
  }

  void _stageChanged(AppStage stage) {
    if (stage.kind != StageKind.ready) return;
    unawaited(ref.read(realtimeClientProvider).connect());
    unawaited(ref.read(appConfigProvider.notifier).ensure());
    final path = _waiting;
    _waiting = null;
    // After the router has left the sign-in pages for the same change.
    if (path != null) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _open(path) : null);
  }

  void _openLink(Uri link) {
    if (link.host != ref.read(appEnvProvider).webUrl.host) return;
    _open(link.hasQuery ? '${link.path}?${link.query}' : link.path);
  }

  void _open(String path) {
    if (!path.startsWith('/') || path.startsWith('//')) return;
    if (ref.read(stageProvider).kind != StageKind.ready) {
      _waiting = path;
      return;
    }
    final router = ref.read(routerProvider);
    if ('${router.state.uri}' == path) return;
    // Over what is on screen, so Back returns to it. A tab is a place of its own.
    if (_tabs.contains(Uri.parse(path).path)) {
      router.go(path);
    } else {
      unawaited(router.push(path));
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
