import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'package:sugarloop/game/candy_art.dart';
import 'package:sugarloop/rules/object_color.dart';
import 'package:sugarloop/shell/sugar_colors.dart';

/// Timeline of the splash intro, as fractions of [SplashArt.introDuration].
abstract final class SplashBeats {
  /// The three native-splash dots breathe, then two more colors pop in.
  static const double dotsEnd = 0.2;

  /// The dots fly out and weave their ribbons into a knot.
  static const double weaveStart = 0.16;
  static const double weaveEnd = 0.56;

  /// Flash, shockwave and confetti when the knot closes.
  static const double impact = 0.5;

  /// The letters drop in one by one.
  static const double lettersStart = 0.5;
  static const double lettersEnd = 0.82;

  /// Light sweep across the word and the tagline.
  static const double shineStart = 0.78;
}

abstract final class SplashArt {
  static const Duration introDuration = Duration(milliseconds: 2500);

  /// Ribbon and dot colors: the five sorting colors, in the order of the
  /// native splash (red, blue, yellow first).
  static const List<Color> ribbons = SugarColors.sorting;

  /// Where the native splash draws its three dots, as offsets from the
  /// center in units of the shortest side. The intro starts from here so
  /// the hand-off from the native splash has no jump.
  static const double nativeDotGap = 0.115;
  static const double nativeDotRadius = 0.045;
}

double _seg(double t, double a, double b) {
  if (t <= a) {
    return 0;
  }
  if (t >= b) {
    return 1;
  }
  return (t - a) / (b - a);
}

double _easeOut(double x) => 1 - math.pow(1 - x, 3).toDouble();
double _easeInOut(double x) =>
    x < 0.5 ? 4 * x * x * x : 1 - math.pow(-2 * x + 2, 3).toDouble() / 2;

/// Back-out overshoot for pops.
double _backOut(double x) {
  const double c1 = 1.70158;
  const double c3 = c1 + 1;
  return 1 + c3 * math.pow(x - 1, 3) + c1 * math.pow(x - 1, 2);
}

/// Paints the splash: glow, rays, the weaving ribbons, flying dots, the
/// shockwave and the confetti. Text is laid out by the screen on top.
///
/// [t] is intro progress 0..1. [loop] is a 0..1 ambient phase that keeps
/// the knot alive after the intro. [lift] is 0 while centered and 1 when the
/// knot has moved up to make room for a permission card.
class SplashPainter extends CustomPainter {
  SplashPainter({
    required this.t,
    required this.loop,
    required this.lift,
    required this.exit,
  });

  final double t;
  final double loop;
  final double lift;
  final double exit;

  static final List<_Particle> _particles = _Particle.burst(90);

  /// Center of the knot for a canvas of [size].
  static Offset knotCenter(Size size, double lift) {
    return Offset(size.width / 2, size.height * (0.5 - 0.26 * lift));
  }

  static double unit(Size size) => math.min(size.width, size.height);

  @override
  void paint(Canvas canvas, Size size) {
    final double u = unit(size);
    final Offset c = knotCenter(size, lift);
    final double scale = 1 - 0.28 * lift + 0.6 * _easeInOut(exit);

    _paintBackground(canvas, size, c, u);

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(scale);
    canvas.translate(-c.dx, -c.dy);

    final double weave = _easeInOut(
      _seg(t, SplashBeats.weaveStart, SplashBeats.weaveEnd),
    );
    _paintRibbons(canvas, c, u, weave);
    final double hollow = _easeOut(_seg(t, SplashBeats.weaveEnd - 0.1, 0.8));
    if (hollow > 0) {
      canvas.drawCircle(
        c,
        u * 0.27,
        Paint()
          ..shader = ui.Gradient.radial(
            c,
            u * 0.27,
            <Color>[
              SugarColors.inkDeep.withValues(alpha: 0.85 * hollow),
              SugarColors.inkDeep.withValues(alpha: 0.6 * hollow),
              SugarColors.inkDeep.withValues(alpha: 0),
            ],
            const <double>[0, 0.75, 1],
          ),
      );
    }
    _paintDots(canvas, c, u, weave);
    _paintShockwave(canvas, c, u);
    canvas.restore();

    _paintConfetti(canvas, c, u);

    if (exit > 0) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..color = SugarColors.inkDeep.withValues(alpha: _easeInOut(exit)),
      );
    }
  }

  void _paintBackground(Canvas canvas, Size size, Offset c, double u) {
    canvas.drawRect(Offset.zero & size, Paint()..color = SugarColors.inkDeep);
    final double glow = _easeOut(_seg(t, 0.1, SplashBeats.impact + 0.08));
    final double pulse = 0.5 + 0.5 * math.sin(loop * 2 * math.pi);
    final double radius = u * (0.35 + 0.45 * glow + 0.04 * pulse);
    canvas.drawCircle(
      c,
      radius,
      Paint()
        ..shader = ui.Gradient.radial(
          c,
          radius,
          <Color>[
            SugarColors.surfaceHigh.withValues(alpha: 0.85 * glow),
            SugarColors.surface.withValues(alpha: 0.35 * glow),
            SugarColors.inkDeep.withValues(alpha: 0),
          ],
          const <double>[0, 0.45, 1],
        ),
    );

    // Slow sun rays in the sorting colors, once the knot has closed.
    final double rays = _seg(t, SplashBeats.impact, 0.9);
    if (rays <= 0) {
      return;
    }
    const int count = 10;
    final double spin = loop * 2 * math.pi / 5 + t * 0.6;
    final double reach = u * 1.1;
    for (var i = 0; i < count; i++) {
      final double a = spin + i * 2 * math.pi / count;
      final Path ray = Path()
        ..moveTo(c.dx, c.dy)
        ..lineTo(
          c.dx + reach * math.cos(a - 0.07),
          c.dy + reach * math.sin(a - 0.07),
        )
        ..lineTo(
          c.dx + reach * math.cos(a + 0.07),
          c.dy + reach * math.sin(a + 0.07),
        )
        ..close();
      final Color color = SplashArt.ribbons[i % 5];
      canvas.drawPath(
        ray,
        Paint()
          ..shader = ui.Gradient.radial(c, reach, <Color>[
            color.withValues(alpha: 0.16 * rays),
            color.withValues(alpha: 0),
          ]),
      );
    }
  }

  /// Point on ribbon [i] at [s] (0..1 along the ribbon).
  Offset _ribbonPoint(int i, double s, Offset c, double u, double settle) {
    final double base = -math.pi / 2 + i * 2 * math.pi / 5;
    final double theta = base + s * 2 * math.pi * 0.92;
    final double wave =
        math.sin(5 * theta + i * 1.3 + loop * 2 * math.pi) *
        (0.045 + 0.02 * settle);
    final double r = u * (0.32 + wave);
    // A wide oval so the sweets orbit around the word, never over it.
    final Offset ring =
        c + Offset(math.cos(theta) * r * 1.18, math.sin(theta) * r * 1.2);
    // The first stretch leaves from the dot's row position so the ribbon
    // grows out of the dot.
    final Offset start = _rowPosition(i, c, u);
    final double out = _easeOut(math.min(1, s * 5));
    return Offset.lerp(start, ring, out)!;
  }

  static Offset _rowPosition(int i, Offset c, double u) {
    // Native order: red, blue, yellow in the middle; green and purple at
    // the ends once they pop in.
    const List<double> slots = <double>[-1, 0, 1, -2, 2];
    return c + Offset(slots[i] * SplashArt.nativeDotGap * u, 0);
  }

  /// Sugar sprinkles trailing behind each flying sweet.
  void _paintRibbons(Canvas canvas, Offset c, double u, double weave) {
    if (weave <= 0) {
      return;
    }
    final double settle = _seg(t, SplashBeats.weaveEnd, 1);
    final Paint paint = Paint()..strokeCap = StrokeCap.round;
    for (var i = 0; i < 5; i++) {
      final double local = _seg(weave, i * 0.06, 0.76 + i * 0.06);
      if (local <= 0) {
        continue;
      }
      // A short comet of sprinkles: it fades once the sweet settles.
      final double fade = 1 - _seg(settle, 0, 0.6);
      if (fade <= 0) {
        continue;
      }
      const int n = 14;
      for (var k = 1; k <= n; k++) {
        final double s = local - k * 0.018;
        if (s <= 0) {
          break;
        }
        final Offset p = _ribbonPoint(i, s, c, u, settle);
        final Offset q = _ribbonPoint(i, math.max(0, s - 0.006), c, u, settle);
        final double a = fade * (1 - k / (n + 1));
        paint
          ..strokeWidth = u * 0.012 * (1 - k / (n + 2))
          ..color = _sprinkles[(i + k) % _sprinkles.length].withValues(
            alpha: a,
          );
        canvas.drawLine(p, q == p ? p + Offset(u * 0.004, 0) : q, paint);
      }
    }
  }

  static const List<Color> _sprinkles = <Color>[
    Color(0xFFFF8CC6),
    Color(0xFFFFF6F0),
    Color(0xFF7FD8FF),
    Color(0xFFFFE27A),
    Color(0xFF8CF0B4),
  ];

  void _paintDots(Canvas canvas, Offset c, double u, double weave) {
    final double pop = _seg(t, 0.06, SplashBeats.dotsEnd);
    for (var i = 0; i < 5; i++) {
      double radius = SplashArt.nativeDotRadius * u;
      if (i >= 3) {
        // Green and purple pop in after the native three.
        final double p = _seg(pop, (i - 3) * 0.35, 0.65 + (i - 3) * 0.35);
        if (p <= 0) {
          continue;
        }
        radius *= _backOut(p);
      } else {
        // The native three breathe once before they fly.
        final double breathe = math.sin(_seg(t, 0, 0.14) * math.pi);
        radius *= 1 + 0.18 * breathe;
      }
      final double local = _seg(weave, i * 0.06, 0.76 + i * 0.06);
      final double settle = _seg(t, SplashBeats.weaveEnd, 1);
      final Offset p = local <= 0
          ? _rowPosition(i, c, u)
          : _ribbonPoint(i, local, c, u, settle);
      // Squash in the direction of travel while flying.
      final double speed = local > 0 && local < 1 ? 1 : 0;
      final Color color = SplashArt.ribbons[i];
      final double r = radius * (1 + 0.15 * speed);
      // The native dots turn into sweets as soon as they start to fly.
      final double candy = _easeOut(_seg(local, 0, 0.25));
      if (candy < 1) {
        canvas.drawCircle(
          p,
          r,
          Paint()..color = color.withValues(alpha: 1 - candy),
        );
      }
      if (candy > 0) {
        final double grow = 1 + 0.35 * _seg(t, SplashBeats.weaveEnd, 0.8);
        final double bob = math.sin(loop * 2 * math.pi + i * 1.2) * u * 0.006;
        canvas.save();
        canvas.translate(p.dx, p.dy + bob);
        canvas.scale(candy);
        SweetArt.draw(
          canvas,
          Offset.zero,
          r * grow * (1 + 0.12 * i),
          i,
          ObjectKind.normal,
          clock: loop * 5,
          seed: i,
        );
        canvas.restore();
      }
    }
  }

  void _paintShockwave(Canvas canvas, Offset c, double u) {
    final double w = _seg(t, SplashBeats.impact, SplashBeats.impact + 0.22);
    if (w <= 0 || w >= 1) {
      return;
    }
    final double e = _easeOut(w);
    canvas.drawCircle(
      c,
      u * (0.08 + 0.75 * e),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = u * 0.05 * (1 - e)
        ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.75 * (1 - e)),
    );
    // Flash at the moment the knot closes.
    final double flash =
        1 - _seg(t, SplashBeats.impact, SplashBeats.impact + 0.1);
    canvas.drawCircle(
      c,
      u * 0.55,
      Paint()
        ..shader = ui.Gradient.radial(c, u * 0.55, <Color>[
          const Color(0xFFFFF8EC).withValues(alpha: 0.7 * flash),
          const Color(0xFFFFF8EC).withValues(alpha: 0),
        ]),
    );
  }

  void _paintConfetti(Canvas canvas, Offset c, double u) {
    final double k = _seg(t, SplashBeats.impact, 1);
    if (k <= 0 || k >= 1) {
      return;
    }
    final double time = k * 1.25;
    for (final _Particle p in _particles) {
      final double x = p.vx * time;
      final double y = p.vy * time + 0.55 * time * time;
      final Offset at = c + Offset(x, y) * u;
      final double fade = 1 - _easeInOut(k);
      final Paint paint = Paint()..color = p.color.withValues(alpha: fade);
      canvas.save();
      canvas.translate(at.dx, at.dy);
      canvas.rotate(p.spin * time * 6);
      final double s = p.size * u;
      if (p.round) {
        canvas.drawCircle(Offset.zero, s * 0.5, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: s, height: s * 0.5),
            Radius.circular(s * 0.15),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(SplashPainter old) =>
      old.t != t || old.loop != loop || old.lift != lift || old.exit != exit;
}

class _Particle {
  const _Particle({
    required this.vx,
    required this.vy,
    required this.size,
    required this.spin,
    required this.color,
    required this.round,
  });

  final double vx;
  final double vy;
  final double size;
  final double spin;
  final Color color;
  final bool round;

  /// A fixed, seeded burst so every launch looks the same and tests are
  /// stable.
  static List<_Particle> burst(int count) {
    final math.Random random = math.Random(7);
    final List<Color> colors = <Color>[
      ...SplashArt.ribbons,
      SugarColors.gold,
      SugarColors.cream,
    ];
    return <_Particle>[
      for (var i = 0; i < count; i++)
        () {
          final double a = random.nextDouble() * 2 * math.pi;
          final double v = 0.35 + random.nextDouble() * 0.75;
          return _Particle(
            vx: math.cos(a) * v,
            vy: math.sin(a) * v - 0.25,
            size: 0.012 + random.nextDouble() * 0.018,
            spin: random.nextDouble() * 2 - 1,
            color: colors[i % colors.length],
            round: random.nextBool(),
          );
        }(),
    ];
  }
}

/// Easing helpers shared with the splash screen's text layer.
abstract final class SplashEase {
  static double seg(double t, double a, double b) => _seg(t, a, b);
  static double out(double x) => _easeOut(x);
  static double inOut(double x) => _easeInOut(x);
  static double back(double x) => _backOut(x);
}
