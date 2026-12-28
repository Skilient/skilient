import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/ui/image_source.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/post/post_screen.dart';
import 'package:skilient/features/post/posts.dart';
import 'package:skilient/gen/skilient/content/v1/content.pb.dart' show Media;
import 'package:skilient/providers.dart';

const _ground = Color(0xff0b0a09);

/// A post's photos, one at a time on black (apps/web/components/posts/photo-viewer.tsx): swipe between them, pinch or
/// double-tap to zoom, and drag down to go back.
class PhotoScreen extends ConsumerStatefulWidget {
  const PhotoScreen({super.key, required this.postId, required this.start, this.fromPost = false});

  final String postId;

  /// The first photo's place, counted from 1 as in the address.
  final int start;

  /// Opened from the post's own page, so its comments are one step back.
  final bool fromPost;

  @override
  ConsumerState<PhotoScreen> createState() => _PhotoScreenState();
}

class _PhotoScreenState extends ConsumerState<PhotoScreen> with SingleTickerProviderStateMixin {
  static const _closeAt = 90.0;

  late final _pages = PageController(initialPage: widget.start - 1);
  late int _index = widget.start - 1;

  /// Settles a photo that was let go before it was dragged far enough.
  late final AnimationController _back = AnimationController(vsync: this, duration: SkDurations.base)
    ..addListener(() => setState(() => _drag = _from * (1 - Curves.easeOut.transform(_back.value))));
  double _drag = 0, _from = 0;
  int _fingers = 0;
  bool _zoomed = false;

  @override
  void dispose() {
    _pages.dispose();
    _back.dispose();
    super.dispose();
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/post/${widget.postId}');
    }
  }

  void _touch(int change) {
    final fingers = (_fingers + change).clamp(0, 10);
    // Two fingers mean a pinch: swiping and dragging let go of it.
    if ((fingers > 1) != (_fingers > 1)) setState(() {});
    _fingers = fingers;
  }

  void _dragEnd(DragEndDetails details) {
    if (_drag > _closeAt || (details.primaryVelocity ?? 0) > 900) return _close();
    _from = _drag;
    if (context.reducedMotion) {
      setState(() => _drag = 0);
    } else {
      unawaited(_back.forward(from: 0));
    }
  }

  void _comments() {
    if (widget.fromPost && context.canPop()) return context.pop();
    context.pushReplacement('/post/${widget.postId}#comments');
  }

  @override
  Widget build(BuildContext context) {
    final post = ref.watch(postsProvider.select((posts) => posts[widget.postId]));
    final load = post == null ? ref.watch(postLoadProvider(widget.postId)) : null;
    final photos = post?.card.media ?? const <Media>[];
    final Widget body;
    if (post == null || photos.isEmpty) {
      body = Center(
        child: load != null && load.isLoading
            ? const CircularProgressIndicator(color: Colors.white, semanticsLabel: 'Loading')
            : Text(
                load?.hasError ?? false ? "Couldn't load this photo. Go back and try again." : "This photo isn't available.",
                textAlign: TextAlign.center,
                style: context.skText.body.copyWith(color: Colors.white),
              ),
      );
    } else {
      final config = ref.watch(appConfigProvider);
      final free = !_zoomed && _fingers < 2;
      body = Listener(
        onPointerDown: (_) => _touch(1),
        onPointerUp: (_) => _touch(-1),
        onPointerCancel: (_) => _touch(-1),
        child: GestureDetector(
          onVerticalDragUpdate: free ? (d) => setState(() => _drag = (_drag + d.delta.dy).clamp(0, 600)) : null,
          onVerticalDragEnd: free ? _dragEnd : null,
          child: Transform.translate(
            offset: Offset(0, _drag),
            child: PageView.builder(
              controller: _pages,
              physics: free ? null : const NeverScrollableScrollPhysics(),
              itemCount: photos.length,
              onPageChanged: (i) => setState(() {
                _index = i;
                _zoomed = false;
              }),
              itemBuilder: (context, i) => _Photo(
                url: config?.imageUrl('post-media', photos[i].path) ?? '',
                label: "Photo from ${post.byline}'s post${photos.length > 1 ? ', photo ${i + 1} of ${photos.length}' : ''}",
                current: i == _index,
                onZoomed: (zoomed) {
                  if (zoomed != _zoomed) setState(() => _zoomed = zoomed);
                },
              ),
            ),
          ),
        ),
      );
    }
    final faded = (1 - _drag / 400).clamp(0.3, 1.0);
    final count = post?.card.commentCount ?? 0;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Material(
        color: _ground.withValues(alpha: faded),
        child: Stack(
          children: [
            Positioned.fill(child: body),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.topLeft,
                      child: IconButton(
                        onPressed: _close,
                        tooltip: 'Close photo',
                        style: IconButton.styleFrom(backgroundColor: Colors.white12, foregroundColor: Colors.white, minimumSize: const Size.square(48)),
                        icon: const Icon(Ph.x, color: Colors.white),
                      ),
                    ),
                    if (photos.length > 1)
                      Align(
                        alignment: Alignment.topCenter,
                        child: Container(
                          margin: const EdgeInsets.only(top: 10),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(20)),
                          // The photo's own label says which one it is.
                          child: ExcludeSemantics(
                            child: Text('${_index + 1} / ${photos.length}', style: context.skText.mono.copyWith(color: Colors.white)),
                          ),
                        ),
                      ),
                    if (post != null)
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: TextButton.icon(
                          onPressed: _comments,
                          style: TextButton.styleFrom(backgroundColor: Colors.white12, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 18)),
                          icon: const Icon(Ph.chatCircle, size: 20, color: Colors.white),
                          label: Text(count == 0 ? 'Comments' : 'Comments ($count)'),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Photo extends StatefulWidget {
  const _Photo({required this.url, required this.label, required this.current, required this.onZoomed});

  final String url, label;
  final bool current;
  final ValueChanged<bool> onZoomed;

  @override
  State<_Photo> createState() => _PhotoState();
}

class _PhotoState extends State<_Photo> {
  static const _tapZoom = 2.5;

  final _view = TransformationController();
  Offset _tap = Offset.zero;

  @override
  void didUpdateWidget(_Photo old) {
    super.didUpdateWidget(old);
    // Back to its full self once another photo is shown.
    if (old.current && !widget.current) _view.value = Matrix4.identity();
  }

  @override
  void dispose() {
    _view.dispose();
    super.dispose();
  }

  bool get _zoomed => _view.value.getMaxScaleOnAxis() > 1.01;

  void _doubleTap() {
    // The point under the finger stays under it.
    _view.value = _zoomed ? Matrix4.identity() : (Matrix4.translationValues(-_tap.dx * (_tapZoom - 1), -_tap.dy * (_tapZoom - 1), 0)..scaleByDouble(_tapZoom, _tapZoom, 1, 1));
    _tell();
  }

  void _tell() {
    widget.onZoomed(_zoomed);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onDoubleTapDown: (d) => _tap = d.localPosition,
    onDoubleTap: _doubleTap,
    child: InteractiveViewer(
      transformationController: _view,
      minScale: 1,
      maxScale: 4,
      // A photo at its full self is swiped and dragged by the screen around it.
      panEnabled: _zoomed,
      onInteractionEnd: (_) => _tell(),
      child: SizedBox.expand(
        child: Image(
          image: SkImages.provider(widget.url),
          fit: BoxFit.contain,
          semanticLabel: widget.label,
          errorBuilder: (context, _, _) => Semantics(
            label: '${widget.label}. It could not be loaded.',
            image: true,
            child: const Center(child: Icon(Ph.imageBroken, size: 40, color: Colors.white70)),
          ),
          loadingBuilder: (context, child, progress) => progress == null ? child : const Center(child: CircularProgressIndicator(color: Colors.white70)),
        ),
      ),
    ),
  );
}
