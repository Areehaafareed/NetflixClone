import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:netflix_app/common/app_theme.dart';
import 'package:netflix_app/services/opening_sound.dart';
import 'package:netflix_app/widgets/nightreel_logo.dart';

/// The opening animation. A strip of film winds itself into a full moon, a
/// shadow eclipses it into the Nightreel crescent, and the play button lights
/// up. To leave, the view flies through the play button into the app.
///
/// Everything is drawn with plain shapes and gradients, without blurs or
/// layers, so that it stays smooth on older phones.
class SplashScreen extends StatefulWidget {
  /// Set this once the page underneath has been built, to start the way out.
  final bool leaving;

  /// Called when the logo is complete and the app may be shown.
  final VoidCallback onIntroEnd;

  /// Called when the way out has finished and this can be removed.
  final VoidCallback onGone;

  const SplashScreen({
    super.key,
    required this.leaving,
    required this.onIntroEnd,
    required this.onGone,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2700),
  );
  late final _exit = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
  );
  final _name = _NameLetters("nightreel", fontSize: 31);
  final _sound = OpeningSound();

  @override
  void initState() {
    super.initState();
    // Wait for the first frame, so that a slow start doesn't skip the opening.
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  Future<void> _open() async {
    if (!mounted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _intro.value = 1;
    } else {
      // Start picture and sound together, but don't hold the app up for long.
      final loading = _sound.load();
      await loading.timeout(
        const Duration(milliseconds: 500),
        onTimeout: () => loading.then((_) => _joinLate()).ignore(),
      );
      if (!mounted) return;
      _sound.play();
    }
    await _intro.forward().orCancel.catchError((_) {});
    if (mounted) widget.onIntroEnd();
  }

  /// Sound that loaded late picks up where the picture is, unless the moment
  /// it builds up to has already passed.
  void _joinLate() {
    if (!mounted || _intro.value > _SplashPainter._play.begin) return;
    _sound.play(from: _intro.lastElapsedDuration ?? Duration.zero);
  }

  @override
  void didUpdateWidget(SplashScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.leaving && !oldWidget.leaving) _leave();
  }

  Future<void> _leave() async {
    await _exit.forward().orCancel.catchError((_) {});
    if (mounted) widget.onGone();
  }

  @override
  void dispose() {
    _intro.dispose();
    _exit.dispose();
    _name.dispose();
    _sound.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: "Nightreel",
      // Taps must not reach the page that is waiting underneath.
      child: AbsorbPointer(
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size.infinite,
            painter: _SplashPainter(_intro, _exit, _name),
          ),
        ),
      ),
    );
  }
}

/// The app's name laid out once, letter by letter, so each can move alone.
class _NameLetters {
  final letters = <(TextPainter, double x)>[];
  late final Size size;

  _NameLetters(String text, {required double fontSize}) {
    TextPainter layOut(String text) => TextPainter(
          text: TextSpan(
            text: text,
            style: TextStyle(
              fontFamily: displayFont,
              color: Colors.white,
              fontSize: fontSize,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();

    final whole = layOut(text);
    size = whole.size;
    for (var i = 0; i < text.length; i++) {
      final x = whole.getOffsetForCaret(TextPosition(offset: i), Rect.zero).dx;
      letters.add((layOut(text[i]), x));
    }
    whole.dispose();
  }

  void dispose() {
    for (final (letter, _) in letters) {
      letter.dispose();
    }
  }
}

class _SplashPainter extends CustomPainter {
  final Animation<double> intro;
  final Animation<double> exit;
  final _NameLetters name;

  _SplashPainter(this.intro, this.exit, this.name)
      : super(repaint: Listenable.merge([intro, exit]));

  // When each part of the intro happens, as fractions of its length.
  static const _wind = Interval(0, 0.42, curve: Cubic(0.3, 0.35, 0.45, 1));
  static const _fill = Interval(0.42, 0.52, curve: Curves.easeOut);
  static const _eclipse = Interval(0.46, 0.67, curve: Curves.easeInOutCubic);
  static const _play = Interval(0.63, 0.76, curve: Curves.easeOutBack);
  static const _burst = Interval(0.65, 0.95, curve: Curves.easeOutCubic);
  static const _letters = Interval(0.7, 0.93);

  // The exit starts with a short hold, in which the page underneath gets its
  // first, slowest frames done while nothing here is moving.
  static const _nameOut = Interval(0.18, 0.42, curve: Curves.easeIn);
  static const _fly = Interval(0.3, 1, curve: Curves.easeInQuad);

  static const _markRadius = 78.0;

  @override
  void paint(Canvas canvas, Size size) {
    final t = intro.value;
    final fly = _fly.transform(exit.value);
    final screen = Offset.zero & size;
    final burst = _burst.transform(t);
    final eclipse = _eclipse.transform(t);

    // Drift closer during the opening, and jolt when the light comes on.
    final kick = math.sin(math.pi * math.sqrt(burst)) * 0.07;
    final base = _markRadius / MarkArt.radius;
    final introScale = base * (0.88 + 0.12 * Curves.easeOut.transform(t) + kick);

    // Flying in scales everything around the play button until the button is
    // larger than the screen, while it moves to the middle.
    final centre = Offset(size.width / 2, size.height / 2 - 36);
    final full = size.longestSide / 7;
    final scale = introScale * math.pow(full / base, fly);
    final button = Offset.lerp(
      centre + MarkArt.playCentre * introScale,
      size.center(Offset.zero),
      Curves.easeOut.transform(fly),
    )!;
    final origin = button - MarkArt.playCentre * scale;

    final view = Matrix4.translationValues(origin.dx, origin.dy, 0)
      ..scaleByDouble(scale, scale, 1, 1);
    final play = MarkArt.play.transform(view.storage);

    canvas.save();
    canvas.clipRect(screen);
    canvas.save();
    if (fly > 0) {
      // Leave a hole where the play button is, to show the app through it.
      canvas.clipPath(
        Path.from(play)
          ..fillType = PathFillType.evenOdd
          ..addRect(screen.inflate(1)),
      );
    }
    canvas.drawRect(screen, Paint()..color = AppColors.background);

    canvas.save();
    canvas.transform(view.storage);
    _paintGlow(canvas, t, burst, 1 - fly);
    if (t < _wind.end) {
      MarkArt.paintFilm(
        canvas,
        _wind.transform(t),
        enterFrom: size.width / 2 / introScale,
      );
    } else {
      MarkArt.paintMoon(canvas, fill: _fill.transform(t), eclipse: eclipse);
    }
    _paintBurst(canvas, burst);
    canvas.restore();

    _paintName(canvas, size, centre, t);
    canvas.restore();

    final pop = _play.transform(t);
    if (pop > 0) {
      final fade = const Interval(0.04, 0.4).transform(fly);
      final light = Paint()
        ..color = Color.lerp(MarkArt.playColor, AppColors.accent, fade)!
            .withValues(alpha: 1 - fade);
      canvas.translate(button.dx, button.dy);
      canvas.scale(pop);
      canvas.translate(-button.dx, -button.dy);
      canvas.drawPath(play, light);
    }
    canvas.restore();
  }

  /// Warm light around the moon: faint at first, a flash, then a steady glow.
  void _paintGlow(Canvas canvas, double t, double burst, double strength) {
    final dawn = const Interval(0.1, 0.46).transform(t);
    final flash = math.sin(math.pi * math.sqrt(burst));
    final alpha = (0.16 * dawn + 0.3 * flash) * strength * strength;
    if (alpha <= 0) return;
    const reach = 150.0;
    final area = Rect.fromCircle(center: Offset.zero, radius: reach);
    canvas.drawRect(
      area,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.accent.withValues(alpha: alpha),
            AppColors.accent.withValues(alpha: alpha * 0.35),
            AppColors.accent.withValues(alpha: 0),
          ],
          stops: const [0.15, 0.5, 1],
        ).createShader(area),
    );
  }

  /// A ring and streaks of light thrown out when the play button lights up.
  void _paintBurst(Canvas canvas, double burst) {
    if (burst <= 0 || burst >= 1) return;
    final fade = 1 - burst;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 5 * fade
      ..color = MarkArt.playColor.withValues(alpha: 0.55 * fade);
    canvas.drawCircle(Offset.zero, 50 + 120 * burst, line);

    const streaks = 28;
    for (var i = 0; i < streaks; i++) {
      final angle = i * 2 * math.pi / streaks;
      // Uneven lengths and speeds, the same on every run.
      final vary = (i * 7 % 11) / 10;
      final near = 54 + (70 + 90 * vary) * burst;
      final far = near + (10 + 26 * vary) * fade;
      line
        ..strokeWidth = (1 + 1.4 * vary) * fade + 0.2
        ..color = AppColors.accent.withValues(alpha: 0.9 * fade);
      canvas.drawLine(
        Offset.fromDirection(angle, near),
        Offset.fromDirection(angle, far),
        line,
      );
    }
  }

  /// The letters rise one after another from behind an unseen edge, and sink
  /// back behind it on the way out.
  void _paintName(Canvas canvas, Size size, Offset centre, double t) {
    final shown = _letters.transform(t);
    final out = _nameOut.transform(exit.value);
    if (shown <= 0 || out >= 1) return;

    final height = name.size.height;
    final left = (size.width - name.size.width) / 2;
    final top = centre.dy + _markRadius + 30;
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, top, size.width, height));
    final count = name.letters.length;
    for (final (i, (letter, x)) in name.letters.indexed) {
      final start = i / count * 0.5;
      final rise = Interval(start, start + 0.5, curve: Curves.easeOutCubic)
          .transform(shown);
      letter.paint(
        canvas,
        Offset(left + x, top + height * (1 - rise + out)),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SplashPainter oldDelegate) => false;
}
