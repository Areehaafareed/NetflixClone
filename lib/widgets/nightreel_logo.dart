import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:netflix_app/common/app_theme.dart';

/// The Nightreel mark: a film reel eclipsed into a crescent moon, with a play
/// button shining in the gap.
class NightreelMark extends StatelessWidget {
  final double size;

  const NightreelMark({super.key, required this.size});

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: const _MarkPainter());
}

/// The mark with the app's name next to it.
class NightreelWordmark extends StatelessWidget {
  final double height;

  const NightreelWordmark({super.key, this.height = 34});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: "Nightreel",
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          NightreelMark(size: height),
          SizedBox(width: height * 0.3),
          Text(
            "nightreel",
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              fontFamily: displayFont,
              color: Colors.white,
              fontSize: height * 0.56,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

/// The shapes that make up the mark, and the stages the splash screen moves
/// them through. Lengths are in units where the moon's radius is 50 and its
/// centre is the origin.
class MarkArt {
  MarkArt._();

  static const radius = 50.0;

  /// The middle of the play button, and of the shadow that cuts the crescent.
  static const playCentre = Offset(16, -10.5);

  static const playColor = Color(0xFFFFF3DC);

  static const _shadowRadius = 35.5;

  // The film is a strip wound along this circle, just inside the moon's edge.
  static const _filmWidth = 18.0;
  static const _filmRadius = radius - _filmWidth / 2;
  static const _lap = 2 * math.pi * _filmRadius;
  static const _holeCount = 20;
  static const _holeGap = _lap / _holeCount;
  static const _filmLength = _lap * 1.6;

  /// Where the crescent is thickest. One hole always comes to rest here.
  static final _thickest = (-playCentre).direction;

  static final _moonRect = Rect.fromCircle(center: Offset.zero, radius: radius);

  static final _moonPaint = Paint()
    ..shader = const LinearGradient(
      begin: Alignment(0.55, -1),
      end: Alignment(-0.55, 1),
      colors: [Color(0xFFFFDD94), AppColors.accent, Color(0xFFF0702A)],
      stops: [0, 0.45, 1],
    ).createShader(_moonRect);

  static final _filmPaint = Paint()
    ..shader = _moonPaint.shader
    ..style = PaintingStyle.stroke
    ..strokeWidth = _filmWidth;

  static final _holePaint = Paint()..color = AppColors.background;

  /// The play button, centred on [playCentre].
  static final Path play = _roundedTriangle(playCentre, 20, 4);

  /// Film running in from the left and winding itself into a ring.
  /// [progress] goes from 0 ([enterFrom] to the left) to 1 (fully wound).
  static void paintFilm(
    Canvas canvas,
    double progress, {
    required double enterFrom,
  }) {
    final start = -enterFrom;
    final head = start + (_filmLength - start) * progress;
    final tail = head - _filmLength;

    if (tail < 0) {
      canvas.drawLine(
        Offset(tail, _filmRadius),
        Offset(math.min(head, 0), _filmRadius),
        _filmPaint,
      );
    }
    if (head > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: _filmRadius),
        math.pi / 2,
        -math.min(head, _lap) / _filmRadius,
        false,
        _filmPaint,
      );
    }

    // Shift the holes so that they end up exactly where paintMoon draws them.
    final shift =
        ((math.pi / 2 - _thickest) * _filmRadius) % _holeGap - _holeGap;
    for (var s = head + shift; s > tail + _holeGap / 4; s -= _holeGap) {
      // Skip holes that a later lap has already covered.
      if (s < head - _lap && s > 0) continue;
      canvas.save();
      if (s < 0) {
        canvas.translate(s, _filmRadius);
      } else {
        canvas.rotate(-s / _filmRadius);
        canvas.translate(0, _filmRadius);
      }
      canvas.drawRRect(_hole(1), _holePaint);
      canvas.restore();
    }
  }

  /// The wound film as a moon. [fill] grows it from a ring to a full disc, and
  /// [eclipse] slides the shadow over it until only the crescent is left.
  static void paintMoon(Canvas canvas, {double fill = 1, double eclipse = 1}) {
    final moon = Path()
      ..fillType = PathFillType.evenOdd
      ..addOval(_moonRect);
    final inner = (radius - _filmWidth) * (1 - fill);
    if (inner > 0) {
      moon.addOval(Rect.fromCircle(center: Offset.zero, radius: inner));
    }
    for (var i = 0; i < _holeCount; i++) {
      final step = i <= _holeCount / 2 ? i : _holeCount - i;
      final scale = 1 + (_restScale(step) - 1) * eclipse;
      if (scale <= 0.02) continue;
      final turn = _thickest + i * 2 * math.pi / _holeCount - math.pi / 2;
      final matrix = Matrix4.rotationZ(turn)
        ..translateByDouble(0, _filmRadius, 0, 1);
      moon.addPath(
        Path()..addRRect(_hole(scale)),
        Offset.zero,
        matrix4: matrix.storage,
      );
    }

    canvas.save();
    if (eclipse > 0) {
      // The shadow comes in from the upper right and stops on the play button.
      final from = Offset.fromDirection(playCentre.direction, 92);
      canvas.clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(_moonRect.inflate(4))
          ..addOval(
            Rect.fromCircle(
              center: Offset.lerp(from, playCentre, eclipse)!,
              radius: _shadowRadius,
            ),
          ),
      );
    }
    canvas.drawPath(moon, _moonPaint);
    canvas.restore();
  }

  /// Holes shrink towards the crescent's tips and vanish before they reach the
  /// edge. [step] counts holes away from the thickest point.
  static double _restScale(int step) => switch (step) {
        0 || 1 => 1,
        2 => 0.9,
        3 => 0.72,
        4 => 0.5,
        _ => 0,
      };

  static RRect _hole(double scale) => RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset.zero,
          width: 7 * scale,
          height: 8.6 * scale,
        ),
        Radius.circular(2.2 * scale),
      );

  static Path _roundedTriangle(Offset centre, double size, double corner) {
    final points = [
      for (var i = 0; i < 3; i++)
        centre + Offset.fromDirection(i * 2 * math.pi / 3, size),
    ];
    final path = Path();
    for (var i = 0; i < 3; i++) {
      final point = points[i];
      final before = points[(i + 2) % 3] - point;
      final after = points[(i + 1) % 3] - point;
      final cut = corner * math.sqrt(3);
      final a = point + before / before.distance * cut;
      final b = point + after / after.distance * cut;
      i == 0 ? path.moveTo(a.dx, a.dy) : path.lineTo(a.dx, a.dy);
      path.arcToPoint(b, radius: Radius.circular(corner));
    }
    return path..close();
  }
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.width / (2 * MarkArt.radius));
    MarkArt.paintMoon(canvas);
    canvas.drawPath(MarkArt.play, Paint()..color = MarkArt.playColor);
  }

  @override
  bool shouldRepaint(_MarkPainter oldDelegate) => false;
}
