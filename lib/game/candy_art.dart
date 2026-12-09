import 'dart:math' as math;

import 'package:flutter/painting.dart';

import 'package:sugarloop/game/playfield_palette.dart';
import 'package:sugarloop/game/presentation.dart';
import 'package:sugarloop/rules/object_color.dart';

/// Colors of the eleven sweets, smallest first.
abstract final class SweetPalette {
  static const List<Color> body = <Color>[
    Color(0xFFFF8CC6), // sprinkle bean
    Color(0xFFFF4D5E), // gumdrop
    Color(0xFFFFB43D), // wrapped candy
    Color(0xFF3D8BFF), // gumball
    Color(0xFF2ED47A), // lollipop
    Color(0xFF8A4B2E), // bonbon
    Color(0xFFE9B072), // donut
    Color(0xFFB06CFF), // cupcake
    Color(0xFF6FE0CC), // macaron
    Color(0xFFFFD3E2), // cake
    Color(0xFFFFC83D), // mega cake
  ];

  static Color of(int tier) => body[tier.clamp(0, body.length - 1)];

  static Color light(int tier) =>
      Color.lerp(of(tier), const Color(0xFFFFFFFF), 0.45)!;

  static Color dark(int tier) =>
      Color.lerp(of(tier), const Color(0xFF000000), 0.28)!;
}

/// Draws every sweet. Physics bodies are circles, so each sweet fits a circle
/// of the given radius; a few details (wrapper twists, a stick) poke out.
///
/// [ObjectShape] is the finish cosmetic:
/// [ObjectShape.rounded] shiny, [ObjectShape.circle] sugared,
/// [ObjectShape.diamond] iced, [ObjectShape.hexagon] chocolate dipped,
/// [ObjectShape.star] confetti sprinkles.
abstract final class SweetArt {
  static final Paint _fill = Paint();
  static final Paint _stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  static final Paint _white = Paint()..color = const Color(0xFFFFFFFF);
  static final Paint _ink = Paint()..color = const Color(0xFF2B1418);
  static final Paint _blush = Paint()..color = const Color(0x55FF5C8A);
  static final Paint _gloss = Paint()..color = const Color(0x66FFFFFF);
  static final Paint _shadow = Paint()..color = const Color(0x40000000);
  static final Paint _gold = Paint()..color = PlayfieldPalette.gold;
  static final Paint _goldEdge = Paint()
    ..color = const Color(0xFFC98A00)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;
  static final Paint _ice = Paint()..color = const Color(0x8CCFF3FF);
  static final Paint _iceEdge = Paint()
    ..color = const Color(0xE6FFFFFF)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.5;
  static const List<Color> _confetti = <Color>[
    Color(0xFFFF8CC6),
    Color(0xFF7FD8FF),
    Color(0xFFFFE27A),
    Color(0xFF8CF0B4),
    Color(0xFFFFFFFF),
  ];

  /// Draws one sweet centered at [c].
  static void draw(
    Canvas canvas,
    Offset c,
    double r,
    int tier,
    ObjectKind kind, {
    ObjectShape finish = ObjectShape.rounded,
    double clock = 0,
    bool face = true,
    int seed = 0,
  }) {
    if (kind == ObjectKind.bomb) {
      _licorice(canvas, c, r, clock);
      return;
    }
    if (kind == ObjectKind.wild) {
      _rainbow(canvas, c, r, clock);
      return;
    }
    canvas.drawCircle(c + Offset(0, r * 0.12), r, _shadow);
    _under(canvas, c, r, tier);
    _fill.color = SweetPalette.dark(tier);
    canvas.drawCircle(c, r, _fill);
    _fill.color = SweetPalette.of(tier);
    canvas.drawCircle(c + Offset(0, -r * 0.06), r * 0.94, _fill);
    _decor(canvas, c, r, tier);
    _finish(canvas, c, r, finish, seed);
    canvas.drawOval(
      Rect.fromCenter(
        center: c + Offset(-r * 0.38, -r * 0.48),
        width: r * 0.5,
        height: r * 0.26,
      ),
      _gloss,
    );
    if (face) {
      _face(canvas, c + Offset(0, r * 0.12), r, tier >= 9);
    }
    if (kind == ObjectKind.coin) {
      final Offset at = c + Offset(r * 0.7, -r * 0.7);
      final double cr = math.max(6, r * 0.32);
      canvas.drawCircle(at, cr, _gold);
      canvas.drawCircle(at, cr, _goldEdge);
      canvas.drawCircle(at, cr * 0.45, _goldEdge);
    }
    if (kind == ObjectKind.chameleon) {
      // Frozen: an ice shell with frost marks.
      canvas.drawCircle(c, r * 1.08, _ice);
      canvas.drawCircle(c, r * 1.08, _iceEdge);
      _stroke
        ..color = const Color(0xCCFFFFFF)
        ..strokeWidth = math.max(1.5, r * 0.06);
      for (var i = 0; i < 3; i++) {
        final double a = -2.2 + i * 0.5;
        final Offset p = c + Offset(math.cos(a), math.sin(a)) * r * 0.78;
        canvas.drawLine(
          p,
          p + Offset(math.cos(a), math.sin(a)) * r * 0.22,
          _stroke,
        );
      }
    }
  }

  static void _face(Canvas canvas, Offset c, double r, bool big) {
    final double eye = math.max(1.6, r * 0.09);
    final double dx = r * 0.28;
    final double ey = -r * 0.08;
    canvas.drawCircle(c + Offset(-dx, ey), eye, _ink);
    canvas.drawCircle(c + Offset(dx, ey), eye, _ink);
    final Offset glint = Offset(eye * 0.35, -eye * 0.35);
    canvas.drawCircle(c + Offset(-dx, ey) + glint, eye * 0.38, _white);
    canvas.drawCircle(c + Offset(dx, ey) + glint, eye * 0.38, _white);
    _stroke
      ..color = const Color(0xFF2B1418)
      ..strokeWidth = math.max(1.4, r * 0.06);
    canvas.drawArc(
      Rect.fromCenter(
        center: c + Offset(0, r * 0.06),
        width: r * 0.32,
        height: r * 0.22,
      ),
      0.2,
      math.pi - 0.4,
      false,
      _stroke,
    );
    if (r > 14) {
      canvas.drawCircle(c + Offset(-dx - r * 0.1, r * 0.12), r * 0.1, _blush);
      canvas.drawCircle(c + Offset(dx + r * 0.1, r * 0.12), r * 0.1, _blush);
    }
    if (big) {
      _star(canvas, c + Offset(0, -r * 1.02), r * 0.2, _gold);
    }
  }

  /// Parts behind the body.
  static void _under(Canvas canvas, Offset c, double r, int tier) {
    switch (tier) {
      case 2:
        // Wrapper twists.
        _fill.color = SweetPalette.light(tier);
        for (final double side in <double>[-1, 1]) {
          final Path p = Path()
            ..moveTo(c.dx + side * r * 0.7, c.dy)
            ..lineTo(c.dx + side * r * 1.38, c.dy - r * 0.5)
            ..quadraticBezierTo(
              c.dx + side * r * 1.25,
              c.dy,
              c.dx + side * r * 1.38,
              c.dy + r * 0.5,
            )
            ..close();
          canvas.drawPath(p, _fill);
        }
      case 4:
        // Lollipop stick.
        _fill.color = const Color(0xFFF7EBDD);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(c.dx - r * 0.09, c.dy + r * 0.6, r * 0.18, r * 0.75),
            Radius.circular(r * 0.09),
          ),
          _fill,
        );
      default:
        break;
    }
  }

  /// What makes each tier recognizable besides size and color.
  static void _decor(Canvas canvas, Offset c, double r, int tier) {
    switch (tier) {
      case 0:
        break;
      case 1:
        // Sugar crystals on a gumdrop.
        _fill.color = const Color(0xBBFFFFFF);
        for (final Offset o in const <Offset>[
          Offset(-0.5, 0.45),
          Offset(0.55, 0.4),
          Offset(0.1, 0.7),
          Offset(-0.62, -0.1),
          Offset(0.66, -0.05),
        ]) {
          canvas.drawCircle(c + o * r, r * 0.07, _fill);
        }
      case 2:
        _stroke
          ..color = SweetPalette.light(tier).withValues(alpha: 0.7)
          ..strokeWidth = r * 0.16;
        canvas.save();
        canvas.clipPath(Path()..addOval(Rect.fromCircle(center: c, radius: r)));
        for (final double t in <double>[-0.55, 0.55]) {
          canvas.drawLine(
            c + Offset(t * r - r * 0.15, -r),
            c + Offset(t * r + r * 0.15, r),
            _stroke,
          );
        }
        canvas.restore();
      case 3:
        // Big gumball shine ring.
        _stroke
          ..color = const Color(0x55FFFFFF)
          ..strokeWidth = r * 0.08;
        canvas.drawArc(
          Rect.fromCircle(center: c, radius: r * 0.78),
          3.6,
          1.4,
          false,
          _stroke,
        );
      case 4:
        _stroke
          ..color = SweetPalette.light(tier)
          ..strokeWidth = r * 0.14;
        final Path sw = Path();
        const int n = 46;
        for (var i = 0; i <= n; i++) {
          final double t = i / n;
          final double a = t * math.pi * 4.4;
          final Offset o = c + Offset(math.cos(a), math.sin(a)) * r * 0.86 * t;
          if (i == 0) {
            sw.moveTo(o.dx, o.dy);
          } else {
            sw.lineTo(o.dx, o.dy);
          }
        }
        canvas.drawPath(sw, _stroke);
      case 5:
        // Bonbon drizzle.
        _stroke
          ..color = const Color(0xFFF3D3B0)
          ..strokeWidth = r * 0.1;
        final Path z = Path()..moveTo(c.dx - r * 0.7, c.dy - r * 0.45);
        for (var i = 1; i <= 6; i++) {
          z.lineTo(
            c.dx - r * 0.7 + r * 1.4 * i / 6,
            c.dy - r * (i.isOdd ? 0.62 : 0.42),
          );
        }
        canvas.drawPath(z, _stroke);
      case 6:
        // Donut: pink icing with a hole and sprinkles.
        _fill.color = const Color(0xFFFF8CC6);
        final Path icing = Path();
        const int bumps = 14;
        for (var i = 0; i <= bumps; i++) {
          final double a = i / bumps * math.pi * 2;
          final double rr = r * (0.8 + (i.isEven ? 0.06 : 0));
          final Offset o = c + Offset(math.cos(a), math.sin(a)) * rr;
          if (i == 0) {
            icing.moveTo(o.dx, o.dy);
          } else {
            icing.lineTo(o.dx, o.dy);
          }
        }
        canvas.drawPath(icing..close(), _fill);
        _sprinkles(canvas, c, r * 0.7, 10, 1);
        _fill.color = SweetPalette.dark(tier);
        canvas.drawCircle(c + Offset(0, -r * 0.42), r * 0.16, _fill);
      case 7:
        // Cupcake: frosting cloud, wrapper ridges, and a cherry.
        _fill.color = const Color(0xFFFFE9F2);
        canvas.drawOval(
          Rect.fromCenter(
            center: c + Offset(0, -r * 0.35),
            width: r * 1.6,
            height: r * 0.8,
          ),
          _fill,
        );
        _stroke
          ..color = SweetPalette.dark(tier)
          ..strokeWidth = r * 0.06;
        for (var i = -2; i <= 2; i++) {
          canvas.drawLine(
            c + Offset(i * r * 0.28, r * 0.35),
            c + Offset(i * r * 0.22, r * 0.9),
            _stroke,
          );
        }
        _fill.color = const Color(0xFFE8233F);
        canvas.drawCircle(c + Offset(0, -r * 0.82), r * 0.17, _fill);
      case 8:
        // Macaron: cream filling band.
        _fill.color = const Color(0xFFFFF6E8);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: c + Offset(0, r * 0.05),
              width: r * 1.9,
              height: r * 0.26,
            ),
            Radius.circular(r * 0.13),
          ),
          _fill,
        );
      case 9:
        // Cake: layers and a strawberry.
        _fill.color = const Color(0xFFE85C7A);
        for (final double y in <double>[-0.15, 0.35]) {
          canvas.drawRect(
            Rect.fromCenter(
              center: c + Offset(0, y * r),
              width: r * 2,
              height: r * 0.16,
            ),
            _fill,
          );
        }
        _fill.color = const Color(0xFFE8233F);
        canvas.drawCircle(c + Offset(r * 0.2, -r * 0.8), r * 0.16, _fill);
      default:
        // Mega cake: golden ring, a cream band, and sprinkles.
        _stroke
          ..color = const Color(0xFFFFF1B8)
          ..strokeWidth = r * 0.07;
        canvas.drawCircle(c, r * 0.8, _stroke);
        _fill.color = const Color(0xFFFF8CC6);
        canvas.drawRect(
          Rect.fromCenter(
            center: c + Offset(0, r * 0.35),
            width: r * 1.8,
            height: r * 0.14,
          ),
          _fill,
        );
        _sprinkles(canvas, c, r * 0.75, 12, 3);
    }
  }

  static void _finish(
    Canvas canvas,
    Offset c,
    double r,
    ObjectShape finish,
    int seed,
  ) {
    switch (finish) {
      case ObjectShape.rounded:
        break;
      case ObjectShape.circle:
        _fill.color = const Color(0x99FFFFFF);
        final math.Random rand = math.Random(seed + 7);
        for (var i = 0; i < 9; i++) {
          final double a = rand.nextDouble() * math.pi * 2;
          final double d = math.sqrt(rand.nextDouble()) * r * 0.85;
          canvas.drawCircle(
            c + Offset(math.cos(a), math.sin(a)) * d,
            math.max(1, r * 0.045),
            _fill,
          );
        }
      case ObjectShape.diamond:
        // White icing on the top with drips.
        canvas.save();
        canvas.clipPath(Path()..addOval(Rect.fromCircle(center: c, radius: r)));
        _fill.color = const Color(0xF2FFFFFF);
        final Path icing = Path()
          ..moveTo(c.dx - r, c.dy - r)
          ..lineTo(c.dx - r, c.dy - r * 0.35);
        const int drips = 5;
        for (var i = 0; i < drips; i++) {
          final double x0 = c.dx - r + 2 * r * i / drips;
          final double x1 = c.dx - r + 2 * r * (i + 1) / drips;
          final double depth = (i.isEven ? 0.05 : -0.25) * r;
          icing.quadraticBezierTo(
            (x0 + x1) / 2,
            c.dy + depth,
            x1,
            c.dy - r * 0.35,
          );
        }
        icing
          ..lineTo(c.dx + r, c.dy - r)
          ..close();
        canvas.drawPath(icing, _fill);
        canvas.restore();
      case ObjectShape.hexagon:
        canvas.save();
        canvas.clipPath(Path()..addOval(Rect.fromCircle(center: c, radius: r)));
        _fill.color = const Color(0xFF4A2418);
        final Path dip = Path()..moveTo(c.dx - r, c.dy + r * 0.3);
        for (var i = 0; i <= 6; i++) {
          dip.lineTo(
            c.dx - r + 2 * r * i / 6,
            c.dy + r * (i.isEven ? 0.3 : 0.45),
          );
        }
        dip
          ..lineTo(c.dx + r, c.dy + r)
          ..lineTo(c.dx - r, c.dy + r)
          ..close();
        canvas.drawPath(dip, _fill);
        canvas.restore();
      case ObjectShape.star:
        _sprinkles(canvas, c, r * 0.85, 12, seed);
    }
  }

  static void _sprinkles(Canvas canvas, Offset c, double r, int n, int seed) {
    final math.Random rand = math.Random(seed * 31 + n);
    _stroke.strokeWidth = math.max(1.6, r * 0.09);
    for (var i = 0; i < n; i++) {
      final double a = rand.nextDouble() * math.pi * 2;
      final double d = math.sqrt(rand.nextDouble()) * r;
      final double t = rand.nextDouble() * math.pi;
      final Offset p = c + Offset(math.cos(a), math.sin(a)) * d;
      final Offset h = Offset(math.cos(t), math.sin(t)) * r * 0.08;
      _stroke.color = _confetti[i % _confetti.length];
      canvas.drawLine(p - h, p + h, _stroke);
    }
  }

  static void _star(Canvas canvas, Offset c, double r, Paint paint) {
    final Path p = Path();
    for (var i = 0; i < 10; i++) {
      final double a = -math.pi / 2 + i * math.pi / 5;
      final double rr = i.isEven ? r : r * 0.45;
      final Offset o = c + Offset(math.cos(a), math.sin(a)) * rr;
      if (i == 0) {
        p.moveTo(o.dx, o.dy);
      } else {
        p.lineTo(o.dx, o.dy);
      }
    }
    canvas.drawPath(p..close(), paint);
  }

  /// Licorice: a dark twisted wheel. It never merges.
  static void _licorice(Canvas canvas, Offset c, double r, double clock) {
    canvas.drawCircle(c + Offset(0, r * 0.12), r, _shadow);
    _fill.color = const Color(0xFF1E1014);
    canvas.drawCircle(c, r, _fill);
    _stroke
      ..color = const Color(0xFF5A3440)
      ..strokeWidth = r * 0.16;
    final Path sw = Path();
    const int n = 40;
    for (var i = 0; i <= n; i++) {
      final double t = i / n;
      final double a = t * math.pi * 5;
      final Offset o = c + Offset(math.cos(a), math.sin(a)) * r * 0.85 * t;
      if (i == 0) {
        sw.moveTo(o.dx, o.dy);
      } else {
        sw.lineTo(o.dx, o.dy);
      }
    }
    canvas.drawPath(sw, _stroke);
    _stroke
      ..color = PlayfieldPalette.coral.withValues(
        alpha: 0.5 + 0.5 * math.sin(clock * 6).abs(),
      )
      ..strokeWidth = 2.5;
    canvas.drawCircle(c, r + 2, _stroke);
  }

  /// Rainbow sweet: upgrades whatever it touches.
  static void _rainbow(Canvas canvas, Offset c, double r, double clock) {
    canvas.drawCircle(c + Offset(0, r * 0.12), r, _shadow);
    final Rect box = Rect.fromCircle(center: c, radius: r);
    canvas.save();
    canvas.clipPath(Path()..addOval(box));
    final int n = ObjectColor.values.length;
    for (var i = 0; i < n; i++) {
      _fill.color = PlayfieldPalette.fill(ObjectColor.values[i]);
      canvas.drawArc(
        box.inflate(2),
        clock * 2 + i * math.pi * 2 / n,
        math.pi * 2 / n + 0.02,
        true,
        _fill,
      );
    }
    canvas.restore();
    _star(canvas, c, r * 0.5, _white);
  }
}
