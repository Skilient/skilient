import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:skilient/core/ui/ui.dart';

/// The sky behind the welcome: six banks of cloud that cover the screen and part (web's `Bank` and welcome.css).
/// Each bank is painted once into a picture and then only moved, so the parting stays smooth on a cheap phone.
class Clouds extends StatefulWidget {
  const Clouds({super.key, required this.film});

  /// Seconds into the film.
  final Animation<double> film;

  @override
  State<Clouds> createState() => _CloudsState();
}

/// One depth of cloud: how far its inner edge rests from the screen's edge (in screen widths), how much it grows, how
/// far down it sits (in screen heights) and how long it takes.
typedef _Depth = ({double peek, double scale, double drop, double seconds});

const _far = (peek: 0.04, scale: 1.1, drop: 0.0, seconds: 2.6);
const _mid = (peek: -0.06, scale: 1.05, drop: 0.03, seconds: 2.4);
const _near = (peek: -0.2, scale: 1.0, drop: -0.04, seconds: 2.2);

/// Back to front, left then right.
const _banks = <({_Depth depth, int seed, bool right})>[
  (depth: _far, seed: 11, right: false),
  (depth: _far, seed: 41, right: true),
  (depth: _mid, seed: 23, right: false),
  (depth: _mid, seed: 53, right: true),
  (depth: _near, seed: 37, right: false),
  (depth: _near, seed: 67, right: true),
];

class _CloudsState extends State<Clouds> {
  List<ui.Image>? _images;
  Object? _paintedFor;

  @override
  void dispose() {
    _forget();
    super.dispose();
  }

  void _forget() {
    for (final image in _images ?? const <ui.Image>[]) {
      image.dispose();
    }
    _images = null;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sk;
    final dark = Theme.of(context).brightness == Brightness.dark;
    // Morning: clouds a little brighter than the paper behind them. Night: lit as if by a low moon.
    final sky = dark ? Color.lerp(Colors.black, t.surfaceLo, 0.62)! : t.surface;
    final colors = _SkyColors(
      far: dark ? Color.lerp(Colors.white, t.surfaceHi, 0.94)! : Color.lerp(t.surface, t.surfaceHi, 0.6)!,
      mid: dark ? Color.lerp(Colors.white, t.surfaceHi, 0.86)! : t.surfaceHi,
      near: dark ? Color.lerp(Colors.white, t.surfaceHi, 0.74)! : Color.lerp(Colors.white, t.surfaceHi, 0.45)!,
      lit: dark ? const Color(0x1FFFF4E6) : const Color(0xB3FFFFFF),
      shade: dark ? const Color(0x29000000) : t.shadeSoft,
    );
    final glow = dark ? t.signal.withValues(alpha: 0.38) : t.signalTint.withValues(alpha: 0.5);
    return ColoredBox(
      color: sky,
      child: LayoutBuilder(
        builder: (context, box) {
          final screen = box.biggest;
          final bank = Size(math.max(screen.width * 0.64, screen.height * 0.72), screen.height * 1.3);
          if (_paintedFor != (bank, dark)) {
            _forget();
            _paintedFor = (bank, dark);
            _images = [for (final b in _banks) _paintBank(bank, b.seed, colors.of(b.depth), colors)];
          }
          return ClipRect(
            child: CustomPaint(
              size: screen,
              painter: _SkyPainter(film: widget.film, images: _images!, bank: bank, glow: glow),
            ),
          );
        },
      ),
    );
  }
}

class _SkyColors {
  const _SkyColors({required this.far, required this.mid, required this.near, required this.lit, required this.shade});

  final Color far, mid, near, lit, shade;

  Color of(_Depth depth) => depth == _far
      ? far
      : depth == _mid
      ? mid
      : near;
}

/// A body that reaches in from the left edge, with an inner edge of soft puffs: a row of large ones, then smaller ones
/// further in. Drawn in web's 600 by 1000 box, at half size: clouds have no detail to lose.
ui.Image _paintBank(Size size, int seed, Color color, _SkyColors colors) {
  final width = (size.width / 2).ceil();
  final height = (size.height / 2).ceil();
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(width / 600, height / 1000);
  final random = math.Random(seed);
  final puffs = <(Offset, double)>[
    for (var y = -40.0; y < 1080; y += 105 + random.nextDouble() * 40) (Offset(395 + random.nextDouble() * 50, y), 105 + random.nextDouble() * 30),
    for (var y = 20.0; y < 1000; y += 110 + random.nextDouble() * 80) (Offset(452 + random.nextDouble() * 30, y), 64 + random.nextDouble() * 24),
  ];
  void circle(Offset at, double r, Offset light, double spread, List<Color> fade, [List<double>? stops]) =>
      canvas.drawCircle(at, r, Paint()..shader = ui.Gradient.radial(at + light * (2 * r), spread * 2 * r, fade, stops));
  canvas.drawRect(const Rect.fromLTWH(-40, -20, 420, 1040), Paint()..color = color);
  for (final (at, r) in puffs) {
    circle(at, r, Offset.zero, 0.5, [color, color.withValues(alpha: 0)], [0.7, 1]);
    // Only the large ones carry a shadow underneath: on a small one it reads as a ball.
    if (r > 100) circle(at, r * 0.9, const Offset(0.1, 0.36), 0.55, [colors.shade, colors.shade.withValues(alpha: 0)]);
    circle(at, r * 0.9, const Offset(-0.14, -0.26), 0.6, [colors.lit, colors.lit.withValues(alpha: 0)]);
  }
  final picture = recorder.endRecording();
  final image = picture.toImageSync(width, height);
  picture.dispose();
  return image;
}

class _SkyPainter extends CustomPainter {
  _SkyPainter({required this.film, required this.images, required this.bank, required this.glow}) : super(repaint: film);

  final Animation<double> film;
  final List<ui.Image> images;
  final Size bank;
  final Color glow;

  static const _part = Cubic(0.3, 0, 0.15, 1);

  /// 0 while the clouds cover the screen, 1 once they have parted: a slow drift first, then the parting.
  double _parted(double seconds) {
    final p = ((film.value - 0.2) / seconds).clamp(0.0, 1.0);
    return p < 0.28 ? _part.transform(p / 0.28) * 0.035 : 0.035 + _part.transform((p - 0.28) / 0.72) * 0.965;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final lit = Curves.easeOut.transform(((film.value - 0.7) / 2.2).clamp(0.0, 1.0));
    if (lit > 0) {
      final center = Offset(size.width / 2, size.height * 0.38);
      final radius = size.width * 0.6 * (0.35 + 0.65 * lit);
      // Brightest on its way in, then it settles.
      final strength = lit < 0.6 ? lit / 0.6 : 1 - (lit - 0.6) / 0.4 * 0.45;
      canvas.drawCircle(center, radius, Paint()..shader = ui.Gradient.radial(center, radius, [glow.withValues(alpha: glow.a * strength), glow.withValues(alpha: 0)]));
    }
    for (final (i, b) in _banks.indexed) {
      final parted = _parted(b.depth.seconds);
      final rest = size.width * (b.depth.peek + 0.06) - 0.93 * bank.width;
      canvas.save();
      if (b.right) {
        canvas
          ..translate(size.width, 0)
          ..scale(-1, 1);
      }
      canvas
        ..translate(-0.06 * size.width + rest * parted, -0.15 * size.height + b.depth.drop * size.height * parted + bank.height / 2)
        ..scale(1 + (b.depth.scale - 1) * parted)
        ..translate(0, -bank.height / 2);
      final image = images[i];
      canvas
        ..drawImageRect(image, Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()), Offset.zero & bank, Paint()..filterQuality = FilterQuality.medium)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_SkyPainter old) => old.images != images || old.glow != glow || old.bank != bank;
}

/// The Skilient mark (assets/brand/skilient-icon.svg), in parts, so it can assemble: the centre lands, the nodes
/// follow, the links draw, and the centre pulses once.
class AssemblingMark extends StatelessWidget {
  const AssemblingMark({super.key, required this.film, this.size = 88});

  final Animation<double> film;
  final double size;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return CustomPaint(
      size: Size.square(size),
      // The logo's own ink and red, which are not theme colours.
      painter: _MarkPainter(film: film, ink: dark ? const Color(0xFFE7E7E3) : const Color(0xFF0E0D0B), red: dark ? const Color(0xFFE04020) : const Color(0xFFC03910)),
    );
  }
}

class _MarkPainter extends CustomPainter {
  _MarkPainter({required this.film, required this.ink, required this.red}) : super(repaint: film);

  final Animation<double> film;
  final Color ink, red;

  static const _pop = Cubic(0.2, 0.9, 0.3, 1);

  double _at(double start, double seconds, Curve curve) => curve.transform(((film.value - start) / seconds).clamp(0.0, 1.0));

  /// Two circles joined by a bar with rounded corners. The arguments are the drawing's own coordinates: the centre
  /// line, half the opening of each circle and the bar's half width, then the heights where each part meets.
  static Path _pair(double x, double opening, double half, double r, double corner, double a, double b, double c, double d) => Path()
    ..moveTo(x + opening, a)
    ..arcToPoint(Offset(x - opening, a), radius: Radius.circular(r), largeArc: true, clockwise: false)
    ..arcToPoint(Offset(x - half, b), radius: Radius.circular(corner))
    ..lineTo(x - half, c)
    ..arcToPoint(Offset(x - opening, d), radius: Radius.circular(corner))
    ..arcToPoint(Offset(x + opening, d), radius: Radius.circular(r), largeArc: true, clockwise: false)
    ..arcToPoint(Offset(x + half, c), radius: Radius.circular(corner))
    ..lineTo(x + half, b)
    ..arcToPoint(Offset(x + opening, a), radius: Radius.circular(corner))
    ..close();

  static final _nodes = [
    (2.15, _pair(627, 35.45, 23, 68, 26, 278.03, 300.22, 406.78, 428.97)),
    (2.25, _pair(627, 35.45, 23, 68, 26, 825.03, 847.22, 953.78, 975.97)),
    (2.35, Path()..addOval(Rect.fromCircle(center: const Offset(247, 627), radius: 60))),
    (2.45, Path()..addOval(Rect.fromCircle(center: const Offset(1007, 627), radius: 60))),
  ];
  static final _links = [
    (2.5, _pair(435, 28.46, 19, 54, 20, 660.89, 677.89, 776.11, 793.11)),
    (2.6, _pair(819, 28.46, 19, 54, 20, 460.89, 477.89, 576.11, 593.11)),
    (2.7, Path()..addOval(Rect.fromCircle(center: const Offset(435, 412), radius: 59))),
    (2.8, Path()..addOval(Rect.fromCircle(center: const Offset(819, 842), radius: 59))),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / 980)
      ..translate(-137, -137);
    final pulse = ((film.value - 3.05) / 0.7).clamp(0.0, 1.0);
    final beat = pulse < 0.4 ? pulse / 0.4 : 1 - (pulse - 0.4) / 0.6;
    canvas.drawCircle(const Offset(627, 627), 57 * _at(2, 0.5, _pop) * (1 + 0.28 * beat), Paint()..color = red);
    for (final (start, path) in _nodes) {
      final grown = _at(start, 0.5, _pop);
      if (grown == 0) continue;
      final center = path.getBounds().center;
      canvas
        ..save()
        ..translate(center.dx, center.dy)
        ..scale(grown)
        ..translate(-center.dx, -center.dy)
        ..drawPath(path, Paint()..color = ink)
        ..restore();
    }
    final line = Paint()
      ..color = red
      ..style = PaintingStyle.stroke
      ..strokeWidth = 28;
    for (final (start, path) in _links) {
      final drawn = _at(start, 0.7, Curves.easeOut);
      if (drawn == 0) continue;
      if (drawn == 1) {
        canvas.drawPath(path, line);
        continue;
      }
      for (final metric in path.computeMetrics()) {
        canvas.drawPath(metric.extractPath(0, metric.length * drawn), line);
      }
    }
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.ink != ink || old.red != red;
}
