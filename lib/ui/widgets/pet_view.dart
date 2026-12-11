import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../models/pet.dart';
import '../theme.dart';

/// The animated pet, drawn entirely in code (no image assets), so it stays
/// crisp on every screen and adds nothing to the app size.
class PetView extends StatefulWidget {
  const PetView({
    super.key,
    required this.colorIndex,
    required this.stage,
    required this.mood,
    this.size = 200,
    this.interactive = true,
  });

  final int colorIndex;
  final PetStage stage;
  final PetMood mood;
  final double size;
  final bool interactive;

  @override
  State<PetView> createState() => _PetViewState();
}

class _PetViewState extends State<PetView> with TickerProviderStateMixin {
  late final AnimationController _idle =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 3600));
  late final AnimationController _bounce =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Respect the system "remove animations" accessibility setting.
    if (MediaQuery.disableAnimationsOf(context)) {
      _idle.stop();
      _idle.value = 0.5;
    } else if (!_idle.isAnimating) {
      _idle.repeat();
    }
  }

  @override
  void dispose() {
    _idle.dispose();
    _bounce.dispose();
    super.dispose();
  }

  void _poke() {
    HapticFeedback.lightImpact();
    _bounce.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Your pet. ${widget.mood.title}.',
      button: widget.interactive,
      child: GestureDetector(
        onTap: widget.interactive ? _poke : null,
        child: RepaintBoundary(
          child: SizedBox.square(
            dimension: widget.size,
            child: CustomPaint(
              painter: _PetPainter(
                idle: _idle,
                bounce: _bounce,
                color: AppColors.pet(widget.colorIndex),
                stage: widget.stage,
                mood: widget.mood,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PetPainter extends CustomPainter {
  _PetPainter({
    required this.idle,
    required this.bounce,
    required this.color,
    required this.stage,
    required this.mood,
  }) : super(repaint: Listenable.merge([idle, bounce]));

  final Animation<double> idle;
  final Animation<double> bounce;
  final Color color;
  final PetStage stage;
  final PetMood mood;

  static const _ink = Color(0xFF1F1B2E);
  static const _blush = Color(0xFFFF8FA3);
  static const _tear = Color(0xFF7CC4FF);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final t = idle.value;
    final breath = math.sin(t * 2 * math.pi);
    final b = bounce.value;
    final jump = b > 0 ? math.sin(b * math.pi) * s * 0.12 : 0.0;
    final squash = b > 0 ? math.sin(b * math.pi * 2) * 0.05 : 0.0;

    final scale = switch (stage) {
      PetStage.baby => 0.74,
      PetStage.junior => 0.87,
      PetStage.adult => 1.0,
    };
    final base = mood == PetMood.sick ? Color.lerp(color, const Color(0xFF9DB48A), 0.55)! : color;

    final cx = size.width / 2;
    final ground = size.height * 0.92;
    final w = s * 0.64 * scale * (1 + 0.018 * breath + squash);
    final h = s * 0.56 * scale * (1 - 0.018 * breath - squash);

    // Ground shadow shrinks while jumping.
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, ground), width: w * (0.9 - jump / s * 1.6), height: s * 0.055),
      Paint()..color = Colors.black.withValues(alpha: 0.10),
    );

    final body = Rect.fromLTWH(cx - w / 2, ground - h - jump - s * 0.012, w, h);

    if (stage == PetStage.adult) _antenna(canvas, body, base, breath);
    if (stage != PetStage.baby) _ears(canvas, body, base);

    // Feet (behind body).
    final footPaint = Paint()..color = _shade(base, -0.12);
    for (final dir in const [-1.0, 1.0]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx + dir * w * 0.24, body.bottom - h * 0.01),
          width: w * 0.26,
          height: h * 0.14,
        ),
        footPaint,
      );
    }

    // Body.
    final rrect = RRect.fromRectAndCorners(
      body,
      topLeft: Radius.circular(w * 0.48),
      topRight: Radius.circular(w * 0.48),
      bottomLeft: Radius.circular(w * 0.34),
      bottomRight: Radius.circular(w * 0.34),
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_shade(base, 0.16), base, _shade(base, -0.08)],
          stops: const [0, 0.6, 1],
        ).createShader(body),
    );
    // Gloss + belly.
    canvas.drawOval(
      Rect.fromCenter(center: Offset(body.left + w * 0.28, body.top + h * 0.18), width: w * 0.2, height: h * 0.1),
      Paint()..color = Colors.white.withValues(alpha: 0.32),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, body.bottom - h * 0.22), width: w * 0.56, height: h * 0.34),
      Paint()..color = Colors.white.withValues(alpha: 0.2),
    );

    final eyeY = body.top + h * 0.42;
    final eyeDx = w * 0.19;
    final eyeR = w * 0.072;

    _eyes(canvas, cx, eyeY, eyeDx, eyeR, t);
    if (mood == PetMood.ecstatic || mood == PetMood.happy || mood == PetMood.okay) {
      final blush = Paint()..color = _blush.withValues(alpha: 0.45);
      for (final dir in const [-1.0, 1.0]) {
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx + dir * w * 0.31, eyeY + h * 0.12), width: w * 0.12, height: h * 0.06),
          blush,
        );
      }
    }
    _mouth(canvas, cx, eyeY + h * 0.17, w * 0.16, w);

    switch (mood) {
      case PetMood.sad:
        final p = (t * 1.4) % 1.0;
        _drop(
          canvas,
          Offset(cx + eyeDx + eyeR * 0.4, eyeY + eyeR * 1.5 + p * h * 0.2),
          w * 0.04,
          _tear.withValues(alpha: 1 - p),
        );
      case PetMood.sick:
        _drop(canvas, Offset(body.right - w * 0.12, body.top + h * 0.2), w * 0.045, _tear.withValues(alpha: 0.9));
      case PetMood.ecstatic:
        for (var i = 0; i < 3; i++) {
          final phase = math.sin((t + i / 3) * 2 * math.pi) * 0.5 + 0.5;
          final pos = [
            Offset(body.left - w * 0.08, body.top + h * 0.1),
            Offset(body.right + w * 0.1, body.top + h * 0.3),
            Offset(cx + w * 0.3, body.top - h * 0.12),
          ][i];
          _sparkle(canvas, pos, s * 0.035 * (0.5 + phase * 0.6), AppColors.xp.withValues(alpha: 0.5 + 0.5 * phase));
        }
      case PetMood.happy:
      case PetMood.okay:
        break;
    }

    // Hearts float up after a tap.
    if (b > 0 && b < 1) {
      final paint = Paint()..color = AppColors.health.withValues(alpha: (1 - b).clamp(0.0, 1.0).toDouble());
      for (var i = 0; i < 3; i++) {
        final x = cx + (i - 1) * w * 0.38;
        final y = body.top - b * s * 0.22 - (i == 1 ? s * 0.05 : 0);
        canvas.drawPath(_heart(Offset(x, y), s * (i == 1 ? 0.07 : 0.05)), paint);
      }
    }
  }

  void _eyes(Canvas canvas, double cx, double y, double dx, double r, double t) {
    final ink = Paint()..color = _ink;
    if (mood == PetMood.ecstatic) {
      final stroke = Paint()
        ..color = _ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.55
        ..strokeCap = StrokeCap.round;
      for (final x in [cx - dx, cx + dx]) {
        canvas.drawPath(
          Path()
            ..moveTo(x - r, y + r * 0.3)
            ..quadraticBezierTo(x, y - r * 1.3, x + r, y + r * 0.3),
          stroke,
        );
      }
      return;
    }

    // Blink once per idle cycle.
    var open = t > 0.94 ? (1 - math.sin((t - 0.94) / 0.06 * math.pi)).clamp(0.08, 1.0).toDouble() : 1.0;
    if (mood == PetMood.sick) open *= 0.45;

    for (final x in [cx - dx, cx + dx]) {
      canvas.drawOval(Rect.fromCenter(center: Offset(x, y), width: r * 2, height: r * 2.2 * open), ink);
      if (open > 0.5) {
        canvas.drawCircle(Offset(x + r * 0.32, y - r * 0.4), r * 0.34, Paint()..color = Colors.white);
      }
    }

    if (mood == PetMood.sad || mood == PetMood.sick) {
      final brow = Paint()
        ..color = _ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.35
        ..strokeCap = StrokeCap.round;
      for (final dir in const [-1.0, 1.0]) {
        final x = cx + dir * dx;
        canvas.drawLine(Offset(x - dir * r * 1.1, y - r * 1.9), Offset(x + dir * r * 0.6, y - r * 2.5), brow);
      }
    }
  }

  void _mouth(Canvas canvas, double cx, double y, double m, double w) {
    final stroke = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.028
      ..strokeCap = StrokeCap.round;

    switch (mood) {
      case PetMood.ecstatic:
        final mouth = Path()
          ..moveTo(cx - m, y)
          ..quadraticBezierTo(cx, y + m * 1.7, cx + m, y)
          ..close();
        canvas.drawPath(mouth, Paint()..color = _ink);
        canvas.save();
        canvas.clipPath(mouth);
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx, y + m * 0.75), width: m * 1.0, height: m * 0.6),
          Paint()..color = const Color(0xFFFF6B81),
        );
        canvas.restore();
      case PetMood.happy:
        canvas.drawPath(
          Path()
            ..moveTo(cx - m * 0.8, y)
            ..quadraticBezierTo(cx, y + m * 0.95, cx + m * 0.8, y),
          stroke,
        );
      case PetMood.okay:
        canvas.drawPath(
          Path()
            ..moveTo(cx - m * 0.5, y + m * 0.15)
            ..quadraticBezierTo(cx, y + m * 0.4, cx + m * 0.5, y + m * 0.15),
          stroke,
        );
      case PetMood.sad:
        canvas.drawPath(
          Path()
            ..moveTo(cx - m * 0.6, y + m * 0.5)
            ..quadraticBezierTo(cx, y - m * 0.1, cx + m * 0.6, y + m * 0.5),
          stroke,
        );
      case PetMood.sick:
        canvas.drawPath(
          Path()
            ..moveTo(cx - m * 0.7, y + m * 0.3)
            ..cubicTo(cx - m * 0.35, y, cx - m * 0.15, y + m * 0.6, cx, y + m * 0.3)
            ..cubicTo(cx + m * 0.15, y, cx + m * 0.35, y + m * 0.6, cx + m * 0.7, y + m * 0.3),
          stroke,
        );
    }
  }

  void _ears(Canvas canvas, Rect body, Color base) {
    final outer = Paint()..color = _shade(base, -0.04);
    final inner = Paint()..color = _blush.withValues(alpha: 0.45);
    for (final dir in const [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(body.center.dx + dir * body.width * 0.27, body.top + body.height * 0.02);
      canvas.rotate(dir * 0.38);
      final ear = Rect.fromCenter(center: Offset.zero, width: body.width * 0.22, height: body.height * 0.44);
      canvas.drawRRect(RRect.fromRectAndRadius(ear, Radius.circular(body.width * 0.11)), outer);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(0, -ear.height * 0.06), width: ear.width * 0.5, height: ear.height * 0.6),
          Radius.circular(body.width * 0.06),
        ),
        inner,
      );
      canvas.restore();
    }
  }

  void _antenna(Canvas canvas, Rect body, Color base, double breath) {
    final top = Offset(body.center.dx + breath * body.width * 0.03, body.top - body.height * 0.26);
    canvas.drawLine(
      Offset(body.center.dx, body.top + body.height * 0.05),
      top,
      Paint()
        ..color = _shade(base, -0.15)
        ..strokeWidth = body.width * 0.035
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(top, body.width * 0.08, Paint()..color = AppColors.xp.withValues(alpha: 0.25));
    canvas.drawCircle(top, body.width * 0.05, Paint()..color = AppColors.xp);
  }

  static void _drop(Canvas canvas, Offset c, double r, Color color) {
    canvas.drawPath(
      Path()
        ..moveTo(c.dx, c.dy - r * 1.8)
        ..quadraticBezierTo(c.dx + r * 1.1, c.dy - r * 0.2, c.dx, c.dy + r)
        ..quadraticBezierTo(c.dx - r * 1.1, c.dy - r * 0.2, c.dx, c.dy - r * 1.8),
      Paint()..color = color,
    );
  }

  static void _sparkle(Canvas canvas, Offset c, double r, Color color) {
    canvas.drawPath(
      Path()
        ..moveTo(c.dx, c.dy - r)
        ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
        ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
        ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
        ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r),
      Paint()..color = color,
    );
  }

  static Path _heart(Offset c, double s) => Path()
    ..moveTo(c.dx, c.dy + s * 0.35)
    ..cubicTo(c.dx - s * 0.9, c.dy - s * 0.25, c.dx - s * 0.35, c.dy - s * 0.95, c.dx, c.dy - s * 0.35)
    ..cubicTo(c.dx + s * 0.35, c.dy - s * 0.95, c.dx + s * 0.9, c.dy - s * 0.25, c.dx, c.dy + s * 0.35)
    ..close();

  static Color _shade(Color c, double amount) {
    final hsl = HSLColor.fromColor(c);
    return hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0).toDouble()).toColor();
  }

  @override
  bool shouldRepaint(_PetPainter old) => old.color != color || old.stage != stage || old.mood != mood;
}
