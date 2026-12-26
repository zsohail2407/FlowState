import 'dart:math';

import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Circular ring that fills up to the score, with the number in the middle
/// (F7). The number counts up from 0 when it appears (FR-SUM-01).
class ScoreRing extends StatelessWidget {
  const ScoreRing({super.key, required this.score, this.size = 220});

  final int score; // 0 to 100
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = scoreColor(score); // band color from theme.dart (SRS 7.5)
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: score.toDouble()),
      duration: const Duration(milliseconds: 1200),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _RingPainter(value / 100, color),
            child: Center(
              child: Text(
                value.round().toString(),
                style: Theme.of(context)
                    .textTheme
                    .displayLarge
                    ?.copyWith(color: color, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Draws the grey circle and the colored arc on top of it.
class _RingPainter extends CustomPainter {
  _RingPainter(this.fraction, this.color);

  final double fraction; // 0.0 to 1.0
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 14.0;
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - stroke) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // grey full circle behind
    final back = Paint()
      ..color = AppColors.cardBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawCircle(center, radius, back);

    // colored arc: starts at the top (-pi/2) and goes clockwise
    final front = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, -pi / 2, 2 * pi * fraction, false, front);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.fraction != fraction || old.color != color;
}
