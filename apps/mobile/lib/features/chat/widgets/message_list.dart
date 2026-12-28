import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent, ScrollDirection;
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/chat/data/rules.dart';

/// Moves a [MessageList] from outside.
class MessageListController {
  _MessageListState? _list;

  void toNewest() => _list?._toNewest();

  /// Puts the row with this key a little below the middle. The row must be in the list.
  void to(String key) => _list?._to(key);

  /// The side of a hole the reader is on: true when what they were reading is older than it.
  bool isOlderSide(int holeIndex) => _list?._isOlderSide(holeIndex) ?? false;
}

/// The conversation, newest at the bottom, drawing only what is near the screen.
///
/// It is two lists that meet at an anchor row: older messages grow up from it and newer ones down. So nothing that is
/// added at either end, or fills a hole further away, moves what someone is reading, and jumping to a row is only
/// making it the anchor. While the newest message is in view it is the anchor, and new ones push it up.
class MessageList extends StatefulWidget {
  const MessageList({super.key, required this.rows, required this.builder, required this.controller, required this.onAtNewest, this.top});

  /// Oldest first.
  final List<ChatRow> rows;
  final Widget Function(BuildContext context, ChatRow row, int index) builder;
  final MessageListController controller;

  /// Whether the newest message is in view, and how many have arrived below since it wasn't.
  final void Function(bool atNewest, int arrived) onAtNewest;

  /// Above the oldest message.
  final Widget? top;

  @override
  State<MessageList> createState() => _MessageListState();
}

class _MessageListState extends State<MessageList> {
  /// This close to the end counts as there.
  static const _near = 48.0;

  /// Rows are made this far outside the screen, so older messages are read before someone reaches them.
  static const _ahead = 900.0;

  final _centre = GlobalKey();
  final _scroll = ScrollController();

  /// Null while the list follows the newest message.
  String? _anchor;
  bool _atNewest = true;
  int _arrived = 0;

  /// Rows that came while the end was in view: they grow in instead of jumping.
  final _growing = <String>{};

  @override
  void initState() {
    super.initState();
    widget.controller._list = this;
    _scroll.addListener(_scrolled);
  }

  @override
  void dispose() {
    if (widget.controller._list == this) widget.controller._list = null;
    _scroll.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(MessageList old) {
    super.didUpdateWidget(old);
    if (widget.controller != old.controller) widget.controller._list = this;
    final last = widget.rows.lastOrNull, before = old.rows.lastOrNull;
    if (last == null || before == null || last.key == before.key) return;
    final added = <MessageRow>[];
    for (final row in widget.rows.reversed) {
      if (row.key == before.key) break;
      if (row is MessageRow) added.add(row);
      // The old end is gone: this is another stretch, not news.
      if (added.length > 20) return;
    }
    if (added.isEmpty) return;
    // Someone who writes wants to see it, wherever they were. It may be sent already by the time it is drawn.
    if (_atNewest || (added.first.mine && added.first.message.localId != null)) {
      _growing.addAll(added.map((r) => r.key));
      _afterFrame(_toNewest);
    } else {
      _arrived += added.where((r) => !r.mine).length;
      _afterFrame(() => widget.onAtNewest(_atNewest, _arrived));
    }
  }

  void _afterFrame(VoidCallback then) => WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? then() : null);

  int get _anchorIndex {
    final last = widget.rows.length - 1;
    if (_anchor == null) return last;
    final at = widget.rows.lastIndexWhere((r) => r.key == _anchor);
    return at < 0 ? last : at;
  }

  bool _isOlderSide(int holeIndex) => _anchor != null && _anchorIndex <= holeIndex;

  void _scrolled() {
    final at = _scroll.position;
    if (!at.hasContentDimensions) return;
    final atNewest = at.pixels <= at.minScrollExtent + _near;
    // From here on new messages must not move what is being read.
    if (!atNewest) _anchor ??= widget.rows.lastOrNull?.key;
    if (atNewest == _atNewest) return;
    _atNewest = atNewest;
    if (atNewest) _arrived = 0;
    widget.onAtNewest(atNewest, _arrived);
  }

  void _toNewest() {
    _arrived = 0;
    if (_anchor != null) setState(() => _anchor = null);
    if (_scroll.hasClients && _scroll.position.pixels != 0) _scroll.jumpTo(0);
    if (!_atNewest) {
      _atNewest = true;
      widget.onAtNewest(true, 0);
    }
  }

  void _to(String key) {
    if (!_scroll.hasClients || widget.rows.every((r) => r.key != key)) return;
    final at = _scroll.position;
    // Everything fits: it is on screen already.
    if (at.minScrollExtent == 0 && at.maxScrollExtent == 0) return;
    setState(() => _anchor = key);
    at.correctPixels(-0.4 * at.viewportDimension);
    _afterFrame(() {
      // Near either end there isn't that much to show below or above it.
      _scroll.jumpTo(at.pixels.clamp(at.minScrollExtent, at.maxScrollExtent));
      _scrolled();
    });
  }

  /// Back at the end by hand: follow the newest again. Only once the finger is off, or the drag would be cut short.
  bool _ended(ScrollEndNotification end) {
    if (end.depth == 0 && _anchor != null && _scroll.position.pixels <= _scroll.position.minScrollExtent + 0.5) {
      _afterFrame(() {
        if (_scroll.position.userScrollDirection == ScrollDirection.idle) _toNewest();
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final rows = widget.rows;
    final anchor = _anchorIndex;
    Widget row(BuildContext context, int index) {
      final r = rows[index];
      return _Grow(key: ValueKey(r.key), animate: _growing.remove(r.key) && !context.reducedMotion, child: widget.builder(context, r, index));
    }

    Map<String, int>? places;
    int? indexOf(Key key) => (places ??= {for (final (i, r) in rows.indexed) r.key: i})[(key as ValueKey<String>).value];

    return NotificationListener<ScrollEndNotification>(
      onNotification: _ended,
      child: CustomScrollView(
        controller: _scroll,
        reverse: true,
        center: _centre,
        scrollCacheExtent: const ScrollCacheExtent.pixels(_ahead),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverList.builder(
            itemCount: rows.length - 1 - anchor,
            findChildIndexCallback: (key) => switch (indexOf(key)) {
              final int at when at > anchor => at - anchor - 1,
              _ => null,
            },
            itemBuilder: (context, i) => row(context, anchor + 1 + i),
          ),
          SliverList.builder(
            key: _centre,
            itemCount: anchor + 1,
            findChildIndexCallback: (key) => switch (indexOf(key)) {
              final int at when at <= anchor => anchor - at,
              _ => null,
            },
            itemBuilder: (context, i) => row(context, anchor - i),
          ),
          SliverToBoxAdapter(child: widget.top),
        ],
      ),
    );
  }
}

/// Opens a new row's height from nothing, so the ones above slide instead of jumping.
class _Grow extends StatefulWidget {
  const _Grow({super.key, required this.animate, required this.child});

  final bool animate;
  final Widget child;

  @override
  State<_Grow> createState() => _GrowState();
}

class _GrowState extends State<_Grow> with SingleTickerProviderStateMixin {
  AnimationController? _height;

  @override
  void initState() {
    super.initState();
    if (widget.animate) _height = AnimationController(vsync: this, duration: SkDurations.base)..forward();
  }

  @override
  void dispose() {
    _height?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _height == null ? widget.child : SizeTransition(sizeFactor: _height!.drive(CurveTween(curve: Curves.easeOutCubic)), alignment: Alignment.topCenter, child: widget.child);
}
