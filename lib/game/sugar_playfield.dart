import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'package:sugarloop/game/candy_art.dart';
import 'package:sugarloop/game/playfield_layout.dart';
import 'package:sugarloop/game/playfield_palette.dart';
import 'package:sugarloop/game/presentation.dart';
import 'package:sugarloop/rules/adaptive_pace.dart';
import 'package:sugarloop/rules/round.dart';
import 'package:sugarloop/rules/round_event.dart';
import 'package:sugarloop/rules/round_snapshot.dart';

/// Short texts the playfield floats over the action. The shell passes
/// translated strings; the defaults are English.
class PlayfieldLabels {
  const PlayfieldLabels({
    this.perfect = 'CHAIN',
    this.fever = 'SUGAR RUSH!',
    this.dodged = 'DISSOLVED',
    this.coin = '+1 coin',
    this.swap = 'SHAKE!',
    this.mega = 'MEGA CAKE!',
    this.next = 'NEXT',
  });

  /// Shown on a merge set off by another merge.
  final String perfect;
  final String fever;

  /// Shown when a licorice dissolves.
  final String dodged;
  final String coin;

  /// Shown when the jar is about to shake.
  final String swap;
  final String mega;

  /// Label beside the next sweet.
  final String next;
}

/// Flame playfield for one round: the jar, the sweets, and the hand.
///
/// Drag anywhere to aim, lift to drop. A tap drops right where it lands.
/// Rules live on [round]; this class draws them and routes the finger.
class SugarPlayfield extends FlameGame {
  SugarPlayfield({
    Round? round,
    Presentation? presentation,
    PlayfieldLabels labels = const PlayfieldLabels(),
  }) : this._(round ?? Round(), presentation ?? Presentation.classic, labels);

  SugarPlayfield._(this.round, this.presentation, this.labels)
    : style = PlayfieldStyle(presentation),
      hud = ValueNotifier<RoundSnapshot>(round.snapshot());

  final Round round;
  final Presentation presentation;
  final PlayfieldStyle style;
  final PlayfieldLabels labels;

  /// Score, lives, and game over. The shell listens. The screen disposes it.
  final ValueNotifier<RoundSnapshot> hud;

  /// First round: a pulsing hint shows how to aim and drop.
  bool guide = false;

  /// The system asked to reduce motion: no screen shake.
  bool reduceMotion = false;

  static const double _maxFrameStep = 0.1;

  PlayfieldLayout? _layout;
  double _clock = 0;
  double _shake = 0;
  double _spillUntil = 0;
  int? _pointer;
  final Map<int, double> _bornAt = <int, double>{};

  double get clock => _clock;

  PlayfieldLayout get layout {
    final double w = hasLayout ? canvasSize.x : 1;
    final double h = hasLayout ? canvasSize.y : 1;
    final PlayfieldLayout? cached = _layout;
    if (cached != null && cached.width == w && cached.height == h) {
      return cached;
    }
    return _layout = PlayfieldLayout(w, h, jarHeight: round.config.jarHeight);
  }

  /// Horizontal jolt after a spill or a jar shake.
  double get shakeOffset {
    if (_shake <= 0 || reduceMotion) {
      return 0;
    }
    return math.sin(_clock * 46) * 7 * _shake;
  }

  bool get showSpillFlash => _clock < _spillUntil;

  /// Pop-in scale of a sweet that was just made.
  double sweetScale(int id) {
    final double age = _clock - (_bornAt[id] ?? -10);
    if (age >= 0.25) {
      return 1;
    }
    return 0.55 + 0.45 * _easeOutBack((age / 0.25).clamp(0.0, 1.0));
  }

  @override
  Color backgroundColor() => presentation.backgroundBottom;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    camera.viewfinder.anchor = Anchor.topLeft;
    world.add(_Backdrop());
    world.add(_JarBack());
    world.add(_Sweets());
    world.add(_JarFront());
    world.add(_Hand());
    world.add(_TouchLayer());
    round.begin();
    for (final Sweet s in round.sweets) {
      _bornAt[s.id] = -10;
    }
    _publish();
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _layout = null;
    for (final _TouchLayer t in world.children.whereType<_TouchLayer>()) {
      t.size.setValues(size.x, size.y);
    }
  }

  @override
  void update(double dt) {
    if (round.isPaused) {
      super.update(0);
      return;
    }
    final double step = dt > _maxFrameStep ? _maxFrameStep : dt;
    if (step > 0) {
      _clock += step;
      if (_shake > 0) {
        _shake = math.max(0, _shake - step * 2.5);
      }
      if (!round.isGameOver) {
        final Set<int> before = <int>{for (final Sweet s in round.sweets) s.id};
        round.tick(step);
        for (final Sweet s in round.sweets) {
          if (!before.contains(s.id)) {
            _bornAt[s.id] = _clock;
          }
        }
        _bornAt.removeWhere(
          (int id, double _) => round.sweets.every((Sweet s) => s.id != id),
        );
        _showEffects();
      }
      _publish();
    }
    super.update(step);
  }

  /// Moves the hand to a screen x.
  void aimScreen(double x) {
    if (!round.isPlaying) {
      return;
    }
    round.aimAt(layout.toJarX(x));
  }

  /// Drops the sweet in the hand. False while cooling down or not playing.
  bool dropNow() {
    final bool dropped = round.drop();
    if (dropped) {
      for (final Sweet s in round.sweets) {
        _bornAt.putIfAbsent(s.id, () => -10);
      }
      _publish();
    }
    return dropped;
  }

  void pointerDown(int id, double x) {
    if (_pointer != null && _pointer != id) {
      return;
    }
    _pointer = id;
    aimScreen(x);
  }

  void pointerMove(int id, double x) {
    if (_pointer == id) {
      aimScreen(x);
    }
  }

  void pointerUp(int id) {
    if (_pointer != id) {
      return;
    }
    _pointer = null;
    dropNow();
  }

  void pointerCancel(int id) {
    if (_pointer == id) {
      _pointer = null;
    }
  }

  /// Freezes the round. False when it is not playing.
  bool pauseRound() {
    final bool paused = round.pause();
    _pointer = null;
    if (paused) {
      _publish();
    }
    return paused;
  }

  /// Continues a paused round. False from any other status.
  bool resumeRound() {
    final bool resumed = round.resume();
    if (resumed) {
      _publish();
    }
    return resumed;
  }

  /// Pushes the current round numbers to the HUD after a booster or continue.
  void syncHud() {
    _showEffects();
    _publish();
  }

  /// New round in place: empty jar, full lives.
  void restart({PaceConfig? pace}) {
    round.restart(pace: pace);
    _pointer = null;
    _shake = 0;
    _spillUntil = 0;
    _bornAt.clear();
    final List<_Transient> transient = world.children
        .whereType<_Transient>()
        .toList();
    for (final _Transient component in transient) {
      component.removeFromParent();
    }
    _publish();
  }

  void _showEffects() {
    final List<RoundEffect> effects = round.takeEffects();
    if (effects.isEmpty || !hasLayout) {
      return;
    }
    final PlayfieldLayout l = layout;
    for (final RoundEffect e in effects) {
      final Offset at = l.toScreen(e.x, e.y);
      switch (e.type) {
        case EffectType.merge:
          world.add(
            _Burst(
              origin: at,
              color: SweetPalette.light(e.tier),
              count: 8 + e.tier * 2 + (e.chain - 1) * 4,
              power: 0.7 + e.tier * 0.08,
            ),
          );
          _floatText(
            '+${e.points}',
            at.dx,
            at.dy - 6,
            color: round.feverActive
                ? PlayfieldPalette.gold
                : PlayfieldPalette.cream,
            size: 18 + math.min(e.tier, 8) * 1.6,
          );
          if (e.chain >= 2) {
            _floatText(
              '${labels.perfect} x${e.chain}',
              at.dx,
              at.dy - 34,
              color: PlayfieldPalette.gold,
              size: 18 + math.min(e.chain, 5) * 2.0,
              life: 0.8,
            );
          }
          if (e.tier >= 6) {
            _shake = math.max(_shake, 0.25 + (e.tier - 6) * 0.08);
          }
        case EffectType.mega:
          world.add(
            _Burst(
              origin: at,
              color: PlayfieldPalette.gold,
              count: 46,
              power: 2,
            ),
          );
          _floatText(
            labels.mega,
            l.width / 2,
            l.jarTop + l.unit * 0.5,
            color: PlayfieldPalette.gold,
            size: 44,
            life: 1.2,
          );
          _shake = 1;
        case EffectType.spill:
          world.add(
            _Burst(
              origin: at,
              color: SweetPalette.of(e.tier),
              count: 10,
              power: 1.2,
            ),
          );
          _spillUntil = _clock + 0.45;
          _shake = 1;
        case EffectType.dissolve:
          world.add(
            _Burst(origin: at, color: const Color(0xFF5A3440), count: 14),
          );
          _floatText(
            labels.dodged,
            at.dx,
            at.dy - 10,
            color: PlayfieldPalette.mist,
            size: 18,
          );
        case EffectType.thaw:
          world.add(
            _Burst(origin: at, color: const Color(0xFFCFF3FF), count: 12),
          );
        case EffectType.coin:
          _floatText(
            labels.coin,
            at.dx,
            at.dy - 30,
            color: PlayfieldPalette.gold,
            size: 16,
          );
        case EffectType.wild:
          world.add(
            _Burst(
              origin: at,
              color: const Color(0xFFFFFFFF),
              count: 18,
              power: 1.3,
            ),
          );
        case EffectType.shake:
          _shake = 1;
          _floatText(
            labels.swap,
            l.width / 2,
            l.jarTop + l.unit * 0.42,
            color: PlayfieldPalette.coral,
            size: 34,
            life: 0.9,
          );
      }
    }
    if (round.feverActive && round.lastEvent == RoundEvent.merge) {
      // Fever text only on the merge that started it.
      if ((round.feverLeft - round.config.feverSeconds).abs() < 0.05) {
        _floatText(
          labels.fever,
          l.width / 2,
          l.jarTop + l.unit * 0.3,
          color: PlayfieldPalette.coral,
          size: 42,
          life: 1.1,
        );
      }
    }
  }

  void _floatText(
    String text,
    double x,
    double y, {
    required Color color,
    required double size,
    double life = 0.65,
  }) {
    world.add(
      _FloatingText(
        text: text,
        x: x,
        y: y,
        color: color,
        size: size,
        life: life,
      ),
    );
  }

  void _publish() {
    final RoundSnapshot next = round.snapshot();
    if (next != hud.value) {
      hud.value = next;
    }
  }
}

double _easeOutBack(double t) {
  const double c1 = 1.70158;
  const double c3 = c1 + 1;
  final double x = t - 1;
  return 1 + c3 * x * x * x + c1 * x * x;
}

/// Marker for short-lived effects that a restart clears.
mixin _Transient on Component {}

/// Catches the finger anywhere on the playfield.
class _TouchLayer extends PositionComponent
    with DragCallbacks, TapCallbacks, HasGameReference<SugarPlayfield> {
  _TouchLayer() : super(priority: 50);

  @override
  Future<void> onLoad() async {
    size.setValues(game.canvasSize.x, game.canvasSize.y);
  }

  @override
  bool containsLocalPoint(Vector2 point) => true;

  @override
  void onTapDown(TapDownEvent event) {
    game.pointerDown(event.pointerId, event.canvasPosition.x);
  }

  @override
  void onTapUp(TapUpEvent event) {
    game.pointerUp(event.pointerId);
  }

  @override
  void onTapCancel(TapCancelEvent event) {
    // A drag starting turns the tap into a drag; keep the pointer.
  }

  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    game.pointerDown(event.pointerId, event.canvasPosition.x);
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    game.pointerMove(event.pointerId, event.canvasEndPosition.x);
  }

  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    game.pointerUp(event.pointerId);
  }

  @override
  void onDragCancel(DragCancelEvent event) {
    super.onDragCancel(event);
    game.pointerCancel(event.pointerId);
  }
}

/// Field gradient, sugar-rush glow, and the red edge flash after a spill.
class _Backdrop extends Component with HasGameReference<SugarPlayfield> {
  _Backdrop() : super(priority: -1);

  final Paint _gradient = Paint();
  final Paint _glow = Paint();
  double _w = -1;
  double _h = -1;

  @override
  void render(Canvas canvas) {
    final double w = game.canvasSize.x;
    final double h = game.canvasSize.y;
    if (w <= 0 || h <= 0) {
      return;
    }
    if (_w != w || _h != h) {
      _w = w;
      _h = h;
      _gradient.shader = ui.Gradient.linear(Offset.zero, Offset(0, h), <Color>[
        game.presentation.background,
        game.presentation.backgroundBottom,
      ]);
    }
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), _gradient);
    if (game.round.feverActive) {
      final double pulse = 0.5 + 0.5 * math.sin(game.clock * 8);
      _glow
        ..color = PlayfieldPalette.gold.withValues(alpha: 0.18 + 0.14 * pulse)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14 + 6 * pulse;
      canvas.drawRect(Rect.fromLTWH(0, 0, w, h), _glow);
    } else if (game.showSpillFlash) {
      _glow
        ..color = PlayfieldPalette.coral.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 18;
      canvas.drawRect(Rect.fromLTWH(0, 0, w, h), _glow);
    }
  }
}

/// The inside of the jar: tinted glass, a motif, and the danger line.
class _JarBack extends Component with HasGameReference<SugarPlayfield> {
  _JarBack() : super(priority: 0);

  final Paint _danger = Paint()..strokeWidth = 3;

  @override
  void render(Canvas canvas) {
    final PlayfieldLayout l = game.layout;
    canvas.save();
    canvas.translate(game.shakeOffset, 0);
    final Rect jar = l.jarRect;
    final RRect body = RRect.fromRectAndCorners(
      jar.inflate(6),
      topLeft: Radius.circular(l.unit * 0.06),
      topRight: Radius.circular(l.unit * 0.06),
      bottomLeft: Radius.circular(l.unit * 0.12),
      bottomRight: Radius.circular(l.unit * 0.12),
    );
    canvas.drawRRect(body.shift(const Offset(0, 6)), PlayfieldPaints.shadow);
    canvas.drawRRect(
      body,
      Paint()..color = game.presentation.belt.withValues(alpha: 0.85),
    );
    canvas.save();
    canvas.clipRRect(body);
    _motif(canvas, jar, l);
    canvas.restore();
    // Danger line: dashed, red when something is close to spilling.
    final double danger = game.round.danger;
    final double y = l.jarTop + game.round.config.dangerLine * l.unit;
    final double pulse = danger > 0 ? 0.5 + 0.5 * math.sin(game.clock * 14) : 0;
    _danger.color = Color.lerp(
      PlayfieldPalette.mist.withValues(alpha: 0.45),
      PlayfieldPalette.coral,
      math.min(1, danger * 1.5 + pulse * danger),
    )!;
    _danger.strokeWidth = 3 + danger * 3;
    for (double x = jar.left + 6; x < jar.right - 6; x += 18) {
      canvas.drawLine(
        Offset(x, y),
        Offset(math.min(x + 10, jar.right - 6), y),
        _danger,
      );
    }
    canvas.restore();
  }

  void _motif(Canvas canvas, Rect jar, PlayfieldLayout l) {
    switch (game.presentation.backgroundMotif) {
      case BackgroundMotif.plain:
        return;
      case BackgroundMotif.dots:
        final math.Random rand = math.Random(4);
        final Paint p = Paint();
        const List<Color> colors = <Color>[
          Color(0x55FF8CC6),
          Color(0x557FD8FF),
          Color(0x55FFE27A),
          Color(0x558CF0B4),
        ];
        for (var i = 0; i < 70; i++) {
          final Offset o = Offset(
            jar.left + rand.nextDouble() * jar.width,
            jar.top + rand.nextDouble() * jar.height,
          );
          p.color = colors[i % colors.length];
          canvas.drawCircle(o, 2.4, p);
        }
      case BackgroundMotif.stripes:
        final Paint p = Paint()
          ..color = game.style.stripe.color.withValues(alpha: 0.55)
          ..strokeWidth = 14;
        for (double x = jar.left - jar.height; x < jar.right; x += 40) {
          canvas.drawLine(
            Offset(x, jar.bottom),
            Offset(x + jar.height, jar.top),
            p,
          );
        }
    }
  }
}

/// Glass walls, shine, and the rim, drawn over the sweets.
class _JarFront extends Component with HasGameReference<SugarPlayfield> {
  _JarFront() : super(priority: 3);

  final Paint _glass = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 5
    ..color = const Color(0x88FFFFFF);
  final Paint _shine = Paint()..color = const Color(0x0FFFFFFF);

  @override
  void render(Canvas canvas) {
    final PlayfieldLayout l = game.layout;
    canvas.save();
    canvas.translate(game.shakeOffset, 0);
    final Rect jar = l.jarRect.inflate(6);
    final bool slim = game.presentation.containerLook == ContainerLook.slim;
    _glass.strokeWidth = slim ? 3 : 6;
    final Path walls = Path()
      ..moveTo(jar.left, jar.top)
      ..lineTo(jar.left, jar.bottom - l.unit * 0.12)
      ..quadraticBezierTo(
        jar.left,
        jar.bottom,
        jar.left + l.unit * 0.12,
        jar.bottom,
      )
      ..lineTo(jar.right - l.unit * 0.12, jar.bottom)
      ..quadraticBezierTo(
        jar.right,
        jar.bottom,
        jar.right,
        jar.bottom - l.unit * 0.12,
      )
      ..lineTo(jar.right, jar.top);
    canvas.drawPath(walls, _glass);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          jar.left + l.unit * 0.05,
          jar.top + l.unit * 0.1,
          l.unit * 0.05,
          jar.height * 0.7,
        ),
        Radius.circular(l.unit * 0.03),
      ),
      _shine,
    );
    // Rim at the top, in the theme's accent.
    final double rimH = slim ? 6 : 12;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(jar.left - 8, jar.top - rimH / 2, jar.width + 16, rimH),
        Radius.circular(rimH / 2),
      ),
      game.style.rail,
    );
    canvas.restore();
  }
}

class _Sweets extends Component with HasGameReference<SugarPlayfield> {
  _Sweets() : super(priority: 2);

  @override
  void render(Canvas canvas) {
    final PlayfieldLayout l = game.layout;
    final Round round = game.round;
    canvas.save();
    canvas.translate(game.shakeOffset, 0);
    for (final Sweet s in round.sweets) {
      final double scale = game.sweetScale(s.id);
      SweetArt.draw(
        canvas,
        l.toScreen(s.x, s.y),
        s.radius * l.unit * scale,
        s.tier,
        s.kind,
        finish: game.presentation.objectShape,
        clock: game.clock,
        seed: s.id,
      );
    }
    canvas.restore();
  }
}

/// The sweet in the hand, its drop line, the next sweet, and the hurry bar.
class _Hand extends Component with HasGameReference<SugarPlayfield> {
  _Hand() : super(priority: 4);

  final Paint _line = Paint()
    ..strokeWidth = 2.5
    ..strokeCap = StrokeCap.round;
  final Paint _bar = Paint();
  final Paint _barBack = Paint()..color = const Color(0x33FFFFFF);
  final Paint _ring = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3
    ..color = const Color(0xCCFFFFFF);
  late final TextPainter _nextLabel = TextPainter(
    textDirection: TextDirection.ltr,
  );

  @override
  void render(Canvas canvas) {
    final Round round = game.round;
    if (round.isGameOver) {
      return;
    }
    final PlayfieldLayout l = game.layout;
    final HandPiece hand = round.hand;
    final double r = hand.radius * l.unit;
    final Offset at = l.toScreen(round.aim, round.config.dropY);
    final bool ready = round.canDrop;
    // Drop guide.
    _line.color = PlayfieldPalette.cream.withValues(alpha: ready ? 0.35 : 0.12);
    for (double y = at.dy + r + 6; y < l.jarBottom - 4; y += 16) {
      canvas.drawLine(Offset(at.dx, y), Offset(at.dx, y + 7), _line);
    }
    final double appear = ready
        ? 1
        : 1 - (round.cooldown / round.config.dropCooldown).clamp(0.0, 1.0);
    SweetArt.draw(
      canvas,
      at,
      r * (0.5 + 0.5 * appear),
      hand.tier,
      hand.kind,
      finish: game.presentation.objectShape,
      clock: game.clock,
    );
    if (game.guide && round.drops < 3) {
      final double pulse = 0.5 + 0.5 * math.sin(game.clock * 5);
      _ring.color = PlayfieldPalette.gold.withValues(alpha: 0.5 + 0.5 * pulse);
      canvas.drawCircle(at, r + 8 + 4 * pulse, _ring);
      // Arrows left and right: drag to aim.
      final double ax = r + 22 + 6 * pulse;
      for (final double side in <double>[-1, 1]) {
        final Offset tip = at + Offset(side * (ax + 12), 0);
        final Path arrow = Path()
          ..moveTo(tip.dx, tip.dy)
          ..lineTo(tip.dx - side * 12, tip.dy - 9)
          ..lineTo(tip.dx - side * 12, tip.dy + 9)
          ..close();
        canvas.drawPath(arrow, Paint()..color = PlayfieldPalette.gold);
      }
    }
    // Next sweet, top right above the jar.
    final double nr = math.min(round.next.radius * l.unit, l.unit * 0.055);
    final Offset nextAt = Offset(l.jarRight - nr - 4, l.jarTop - nr - 14);
    _nextLabel.text = TextSpan(
      text: game.labels.next,
      style: TextStyle(
        fontFamily: 'Roboto',
        color: PlayfieldPalette.mist.withValues(alpha: 0.8),
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 1,
      ),
    );
    _nextLabel.layout();
    _nextLabel.paint(
      canvas,
      Offset(
        nextAt.dx - nr - 8 - _nextLabel.width,
        nextAt.dy - _nextLabel.height / 2,
      ),
    );
    SweetArt.draw(
      canvas,
      nextAt,
      nr,
      round.next.tier,
      round.next.kind,
      finish: game.presentation.objectShape,
      clock: game.clock,
      face: false,
    );
    // Hurry bar, top left above the jar.
    if (round.hurryOn) {
      final double w = l.unit * 0.5;
      final Rect back = Rect.fromLTWH(l.jarLeft, l.jarTop - 22, w, 8);
      canvas.drawRRect(
        RRect.fromRectAndRadius(back, const Radius.circular(4)),
        _barBack,
      );
      final double left = round.slowMotionActive
          ? 1
          : (round.hurryLeft / round.hurrySeconds).clamp(0.0, 1.0);
      _bar.color = Color.lerp(
        PlayfieldPalette.coral,
        PlayfieldPalette.gold,
        left,
      )!;
      if (round.slowMotionActive) {
        _bar.color = const Color(0xFF7FD8FF);
      }
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(back.left, back.top, back.width * left, back.height),
          const Radius.circular(4),
        ),
        _bar,
      );
    }
    final double? warn = round.shakeWarningLeft;
    if (warn != null) {
      final double pulse = 0.5 + 0.5 * math.sin(game.clock * 20);
      _ring.color = PlayfieldPalette.coral.withValues(alpha: 0.4 + 0.6 * pulse);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          l.jarRect.inflate(12),
          Radius.circular(l.unit * 0.1),
        ),
        _ring,
      );
    }
  }
}

class _Burst extends Component with _Transient {
  _Burst({
    required Offset origin,
    required Color color,
    required int count,
    double power = 1,
  }) : _paint = Paint()..color = color,
       _xs = List<double>.filled(count, origin.dx),
       _ys = List<double>.filled(count, origin.dy),
       _vx = List<double>.filled(count, 0),
       _vy = List<double>.filled(count, 0),
       _r = List<double>.filled(count, 0),
       _color = color,
       super(priority: 18) {
    final math.Random random = math.Random();
    for (var i = 0; i < count; i++) {
      final double a = -math.pi * random.nextDouble();
      final double speed = (140 + random.nextDouble() * 160) * power;
      _vx[i] = math.cos(a) * speed;
      _vy[i] = math.sin(a) * speed;
      _r[i] = 3 + random.nextDouble() * 4;
    }
  }

  final Paint _paint;
  final Color _color;
  final List<double> _xs;
  final List<double> _ys;
  final List<double> _vx;
  final List<double> _vy;
  final List<double> _r;
  double _age = 0;
  static const double _life = 0.5;

  @override
  void update(double dt) {
    super.update(dt);
    _age += dt;
    for (var i = 0; i < _xs.length; i++) {
      _vy[i] += 600 * dt;
      _xs[i] += _vx[i] * dt;
      _ys[i] += _vy[i] * dt;
    }
    if (_age >= _life) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final double fade = (1 - _age / _life).clamp(0.0, 1.0);
    _paint.color = _color.withValues(alpha: fade);
    for (var i = 0; i < _xs.length; i++) {
      canvas.drawCircle(
        Offset(_xs[i], _ys[i]),
        _r[i] * (0.5 + fade * 0.5),
        _paint,
      );
    }
  }
}

class _FloatingText extends Component with _Transient {
  _FloatingText({
    required String text,
    required this.x,
    required this.y,
    required Color color,
    required double size,
    required this.life,
  }) : painter = TextPainter(
         text: TextSpan(
           text: text,
           style: TextStyle(
             fontFamily: 'Roboto',
             color: color,
             fontSize: size,
             fontWeight: FontWeight.w900,
             shadows: const <Shadow>[
               Shadow(
                 color: Color(0x88000000),
                 offset: Offset(0, 3),
                 blurRadius: 4,
               ),
             ],
           ),
         ),
         textDirection: TextDirection.ltr,
       )..layout(),
       super(priority: 20);

  final TextPainter painter;
  final double life;
  double x;
  double y;
  double _age = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _age += dt;
    y -= 40 * dt;
    if (_age >= life) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final double t = (_age / 0.18).clamp(0.0, 1.0);
    final double pop = _easeOutBack(t);
    final double fade = _age > life * 0.6
        ? (1 - (_age - life * 0.6) / (life * 0.4)).clamp(0.0, 1.0)
        : 1;
    canvas.save();
    canvas.translate(x, y);
    canvas.scale(pop.clamp(0.01, 2));
    if (fade < 1) {
      canvas.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, fade));
    }
    painter.paint(canvas, Offset(-painter.width / 2, -painter.height));
    if (fade < 1) {
      canvas.restore();
    }
    canvas.restore();
  }
}
