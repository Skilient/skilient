import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/gen/skilient/content/v1/content.pb.dart' show RecordViewsRequest;
import 'package:skilient/providers.dart';

/// Which posts this person has really seen (apps/web/components/posts/view-tracker.ts): a post counts once 60% of it
/// has been on screen for 1.5 seconds. Views go in batches every 10 seconds, and when the app leaves the screen;
/// answering a survey sends that post's view first.
class ViewTracker {
  ViewTracker(this._send, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  static const qualifyAfter = Duration(milliseconds: 1500);
  static const _every = Duration(seconds: 10);
  static const _atOnce = 100;

  final Future<void> Function(List<String> postIds) _send;
  final DateTime Function() _now;

  final _qualified = <String, DateTime>{};
  final _pending = <String>{};
  final _sent = <String>{};
  final _sending = <String, Future<void>>{};
  Timer? _timer;

  /// When a post became a view: its survey question appears then, and an answer is timed from it.
  DateTime? qualifiedAt(String postId) => _qualified[postId];

  Duration sinceQualified(String postId) => switch (_qualified[postId]) {
    final at? => _now().difference(at),
    null => Duration.zero,
  };

  void qualify(String postId) {
    if (_qualified.containsKey(postId)) return;
    _qualified[postId] = _now();
    _pending.add(postId);
    _timer ??= Timer(_every, () {
      _timer = null;
      unawaited(flush());
    });
  }

  Future<void> flush([Iterable<String>? postIds]) async {
    final batch = [...postIds ?? _pending].where((id) => !_sent.contains(id) && !_sending.containsKey(id)).take(_atOnce).toList();
    if (batch.isEmpty) return;
    _pending.removeAll(batch);
    final request = () async {
      try {
        await _send(batch);
        _sent.addAll(batch);
      } on Object {
        // Goes with the next batch.
        _pending.addAll(batch);
      }
    }();
    for (final id in batch) {
      _sending[id] = request;
    }
    await request;
    batch.forEach(_sending.remove);
  }

  /// Makes sure this post's view reached the server.
  Future<void> ensureSent(String postId) async {
    await _sending[postId];
    if (!_sent.contains(postId)) await flush([postId]);
  }

  void dispose() => _timer?.cancel();
}

/// Starts again for each person who signs in.
final viewTrackerProvider = Provider<ViewTracker>((ref) {
  ref.watch(viewerIdProvider);
  final api = ref.watch(apiClientProvider);
  final tracker = ViewTracker((ids) => api.content.recordViews(RecordViewsRequest(postIds: ids)));
  final lifecycle = AppLifecycleListener(onHide: () => unawaited(tracker.flush()));
  ref.onDispose(() {
    lifecycle.dispose();
    tracker.dispose();
  });
  return tracker;
});

/// Watches the post under it, and tells [builder] whether it has been seen long enough to be a view. A post that was
/// seen before says so at once.
class QualifiedView extends ConsumerStatefulWidget {
  const QualifiedView({super.key, required this.postId, required this.track, required this.builder});

  final String postId;

  /// False on one's own posts, which never count.
  final bool track;
  final Widget Function(BuildContext context, bool qualified) builder;

  @override
  ConsumerState<QualifiedView> createState() => _QualifiedViewState();
}

class _QualifiedViewState extends ConsumerState<QualifiedView> {
  static const _share = 0.6;

  ScrollPosition? _position;
  Timer? _hold;

  /// False under another screen, or on a tab that isn't the open one.
  bool _onTop = true;

  bool get _qualified => ref.read(viewTrackerProvider).qualifiedAt(widget.postId) != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final position = Scrollable.maybeOf(context)?.position;
    if (position != _position) {
      _position?.removeListener(_check);
      _position = position?..addListener(_check);
    }
    _onTop = (ModalRoute.isCurrentOf(context) ?? true) && TickerMode.valuesOf(context).enabled;
    _checkAfterLayout();
  }

  @override
  void didUpdateWidget(QualifiedView old) {
    super.didUpdateWidget(old);
    if (old.postId != widget.postId) {
      _hold?.cancel();
      _hold = null;
    }
    _checkAfterLayout();
  }

  @override
  void dispose() {
    _position?.removeListener(_check);
    _hold?.cancel();
    super.dispose();
  }

  void _checkAfterLayout() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) _check();
  });

  /// 60% of the post, or a post that fills 60% of the screen.
  bool _visible() {
    if (!_onTop) return false;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize || box.size.isEmpty) return false;
    final port = _position == null ? null : Scrollable.maybeOf(context)?.context.findRenderObject();
    final screen = port is RenderBox && port.hasSize ? MatrixUtils.transformRect(port.getTransformTo(null), Offset.zero & port.size) : Offset.zero & MediaQuery.sizeOf(context);
    final shown = MatrixUtils.transformRect(box.getTransformTo(null), Offset.zero & box.size).intersect(screen);
    if (shown.width <= 0 || shown.height <= 0) return false;
    return shown.height >= _share * min(box.size.height, screen.height);
  }

  void _check() {
    if (!widget.track || _qualified) return;
    if (!_visible()) {
      _hold?.cancel();
      _hold = null;
      return;
    }
    _hold ??= Timer(ViewTracker.qualifyAfter, () {
      _hold = null;
      if (!mounted || !_visible()) return;
      setState(() => ref.read(viewTrackerProvider).qualify(widget.postId));
    });
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, widget.track && _qualified);
}
