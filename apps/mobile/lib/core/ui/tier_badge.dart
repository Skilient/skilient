import 'package:flutter/material.dart';
import 'package:skilient/core/theme/theme.dart';
import 'package:skilient/core/theme/tokens.g.dart';

const tierNames = {'raw': 'Raw', 'spark': 'Spark', 'flare': 'Flare', 'shine': 'Shine', 'radiant': 'Radiant', 'luminary': 'Luminary'};

/// A tier with its name (web's `TierBadge`): the same step mark on all six, each with its own finish.
class TierBadge extends StatelessWidget {
  const TierBadge(this.tier, {super.key});

  /// `spark`, `flare`, ...
  final String tier;

  @override
  Widget build(BuildContext context) {
    final name = tierNames[tier];
    if (name == null) return const SizedBox.shrink();
    final t = context.sk;
    const ink = Color(0xff0d1018);
    final (Color? color, Gradient? gradient) = switch (tier) {
      'raw' => (t.tierRaw, null),
      'spark' => (t.tierSpark, null),
      'flare' => (t.tierFlare, null),
      'shine' => (t.tierShine, null),
      'radiant' => (null, const LinearGradient(colors: [Color(0xfff9a8d4), Color(0xfff472b6), Color(0xfffbcfe8)])),
      _ => (null, const LinearGradient(colors: [Color(0xffc084fc), Color(0xfff472b6), Color(0xff60a5fa), Color(0xfffacc15)])),
    };
    return Semantics(
      label: '$name tier',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(color: color, gradient: gradient, borderRadius: BorderRadius.circular(SkRadii.tag)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox.square(dimension: 10, child: CustomPaint(painter: _Steps(ink))),
            const SizedBox(width: 5),
            Text(name, style: context.skText.label.copyWith(fontSize: 12, height: 1.4, color: ink)),
          ],
        ),
      ),
    );
  }
}

class _Steps extends CustomPainter {
  const _Steps(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 12);
    final path = Path()
      ..moveTo(1, 11)
      ..relativeLineTo(3, 0)
      ..relativeLineTo(0, -3)
      ..relativeLineTo(3, 0)
      ..relativeLineTo(0, -3)
      ..relativeLineTo(3, 0)
      ..relativeLineTo(0, -4);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_Steps old) => old.color != color;
}
