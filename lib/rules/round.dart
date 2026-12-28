import 'dart:math';

import 'package:sugarloop/rules/adaptive_pace.dart';
import 'package:sugarloop/rules/object_color.dart';
import 'package:sugarloop/rules/round_config.dart';
import 'package:sugarloop/rules/round_event.dart';
import 'package:sugarloop/rules/round_result.dart';
import 'package:sugarloop/rules/round_snapshot.dart';

enum RoundStatus { ready, playing, paused, gameOver }

/// A sweet in the jar. Positions are in jar widths, y grows downward.
class Sweet {
  Sweet({
    required this.id,
    required this.tier,
    required this.kind,
    required this.x,
    required this.y,
    this.vx = 0,
    this.vy = 0,
    this.life = 0,
  });

  final int id;
  int tier;

  /// [ObjectKind.bomb] is licorice, [ObjectKind.chameleon] a frozen sweet.
  ObjectKind kind;
  double x;
  double y;
  double vx;
  double vy;
  double age = 0;

  /// Seconds this sweet has been sticking out over the danger line.
  double aboveFor = 0;

  /// Merges left before a licorice dissolves or a frozen sweet thaws.
  int life;
  bool removed = false;

  /// Has touched the jar or another sweet at least once.
  bool landed = false;

  /// Chain depth of the merge that made this sweet, and how long ago.
  int chain = 0;
  double chainAge = 99;

  bool get isLicorice => kind == ObjectKind.bomb;
  bool get isFrozen => kind == ObjectKind.chameleon;
  bool get isWild => kind == ObjectKind.wild;

  double get radius => sweetRadius(tier, kind);
}

/// Radius of a sweet of [tier] and [kind].
double sweetRadius(int tier, ObjectKind kind) => switch (kind) {
  ObjectKind.wild => sweetTiers[1].radius,
  ObjectKind.bomb => sweetTiers[2].radius,
  _ => sweetTiers[tier].radius,
};

/// The sweet waiting to be dropped, or the one after it.
class HandPiece {
  const HandPiece(this.tier, this.kind);

  final int tier;
  final ObjectKind kind;

  double get radius => sweetRadius(tier, kind);
}

enum EffectType { merge, mega, spill, dissolve, thaw, coin, wild, shake }

/// Something the playfield should show once: a pop, floating points, etc.
class RoundEffect {
  const RoundEffect(
    this.type,
    this.x,
    this.y, {
    this.tier = 0,
    this.points = 0,
    this.chain = 1,
  });

  final EffectType type;
  final double x;
  final double y;
  final int tier;
  final int points;
  final int chain;
}

/// One round of Sugarloop: drop sweets into the jar, merge equal ones into
/// bigger ones, and keep the jar from spilling over.
///
/// Pure Dart: no timers, no Flutter. The playfield calls [tick] every frame,
/// [aimAt] while the finger moves, and [drop] when it lifts.
class Round {
  Round({
    RoundConfig? config,
    Random? random,
    this.knownNovelties = const <String>{},
    List<int>? scriptedTiers,
  }) : config = config ?? const RoundConfig(),
       _random = random ?? Random(),
       _scripted = scriptedTiers {
    _reset(this.config.pace);
  }

  final RoundConfig config;
  final Random _random;
  final Set<String> knownNovelties;
  final List<int>? _scripted;

  final List<Sweet> sweets = <Sweet>[];
  final List<RoundEffect> _effects = <RoundEffect>[];
  final List<ScoreMark> _scoreMarks = <ScoreMark>[];
  final List<int> _sortedByColor = List<int>.filled(
    ObjectColor.values.length,
    0,
  );
  final Set<Novelty> unlocked = <Novelty>{};

  RoundStatus _status = RoundStatus.ready;
  late PaceConfig _pace;
  int _nextId = 0;
  int _scriptIndex = 0;
  late HandPiece hand;
  late HandPiece next;

  /// Where the hand is, in jar widths.
  double aim = 0.5;
  double cooldown = 0;

  int score = 0;
  int lives = 3;
  int combo = 0;
  int bestCombo = 0;
  int cleanStreak = 0;
  int bestCleanStreak = 0;
  int mistakes = 0;
  int objectsSorted = 0;
  int perfectSorts = 0;
  int bombsDodged = 0;
  int coinsCollected = 0;
  int feversReached = 0;
  int milestonesReached = 0;
  int drops = 0;
  int topTier = 0;
  int lastMergeTier = 0;
  double elapsed = 0;
  double clock = 0;
  double pace = 1;
  double _paceSum = 0;
  int eventSerial = 0;
  RoundEvent lastEvent = RoundEvent.none;
  bool lastEventMilestone = false;
  bool lastEventPerfect = false;
  bool secondChanceUsed = false;
  bool continueUsed = false;
  int livesLostToSpills = 0;

  int unlockSerial = 0;
  Novelty? lastNovelty;
  String? lastUnlockKey;
  bool lastUnlockAnnounced = false;
  int _stepIndex = 0;
  double _lastNoveltyAt = -999;

  int shakeSerial = 0;
  int shakeWarningSerial = 0;
  double _nextShakeAt = double.infinity;
  bool _shakeWarned = false;

  bool hurryOn = false;
  double _hurryStartedClock = 0;
  double hurryLeft = 0;
  double _feverUntil = -1;
  double _slowUntil = -1;
  bool _lastDropMerged = false;
  int _poolTiers = 3;
  int _mergesForPace = 0;

  RoundStatus get status => _status;
  bool get isGameOver => _status == RoundStatus.gameOver;
  bool get isPaused => _status == RoundStatus.paused;
  bool get isPlaying => _status == RoundStatus.playing;
  bool get feverActive => elapsed < _feverUntil;
  double get feverLeft => feverActive ? _feverUntil - elapsed : 0;
  bool get slowMotionActive => elapsed < _slowUntil;
  int get multiplier => config.combos.multiplierFor(combo);
  int get difficultyStep => _stepIndex;
  int get poolTiers => _poolTiers;
  bool get canDrop => isPlaying && cooldown <= 0;
  List<ScoreMark> get scoreMarks => List<ScoreMark>.unmodifiable(_scoreMarks);
  int sortedOf(ObjectColor color) => _sortedByColor[color.index];

  /// Seconds the player has to drop once the hurry timer is on.
  double get hurrySeconds {
    if (!hurryOn) {
      return config.hurryStart;
    }
    final double t = clock - _hurryStartedClock;
    return max(config.hurryMin, config.hurryStart - config.hurryGrowth * t);
  }

  /// How pressed the player is: 1 at the start, higher as the timer tightens.
  double get topSpeed => hurryOn ? config.hurryStart / hurrySeconds : 1;

  /// 0..1: how close the worst sweet is to spilling the jar.
  double get danger {
    double worst = 0;
    for (final Sweet s in sweets) {
      worst = max(worst, s.aboveFor / config.overflowSeconds);
    }
    return worst.clamp(0, 1).toDouble();
  }

  /// Seconds until the jar shakes, while the warning is up. Null otherwise.
  double? get shakeWarningLeft {
    if (!_shakeWarned || _nextShakeAt == double.infinity) {
      return null;
    }
    return max(0, _nextShakeAt - clock);
  }

  /// Effects since the last call, oldest first.
  List<RoundEffect> takeEffects() {
    final List<RoundEffect> out = List<RoundEffect>.of(_effects);
    _effects.clear();
    return out;
  }

  void begin() {
    if (_status == RoundStatus.ready) {
      _status = RoundStatus.playing;
    }
  }

  void restart({PaceConfig? pace}) {
    _reset(pace ?? _pace);
    _status = RoundStatus.playing;
  }

  void _reset(PaceConfig paceConfig) {
    _pace = paceConfig;
    sweets.clear();
    _effects.clear();
    _scoreMarks.clear();
    _sortedByColor.fillRange(0, _sortedByColor.length, 0);
    unlocked.clear();
    _status = RoundStatus.ready;
    _nextId = 0;
    _scriptIndex = 0;
    aim = 0.5;
    cooldown = 0;
    score = 0;
    lives = config.startingLives;
    combo = 0;
    bestCombo = 0;
    cleanStreak = 0;
    bestCleanStreak = 0;
    mistakes = 0;
    objectsSorted = 0;
    perfectSorts = 0;
    bombsDodged = 0;
    coinsCollected = 0;
    feversReached = 0;
    milestonesReached = 0;
    drops = 0;
    topTier = 0;
    lastMergeTier = 0;
    elapsed = 0;
    clock = paceConfig.headStartSeconds;
    pace = paceConfig.startPace;
    _paceSum = 0;
    eventSerial = 0;
    lastEvent = RoundEvent.none;
    lastEventMilestone = false;
    lastEventPerfect = false;
    secondChanceUsed = false;
    continueUsed = false;
    livesLostToSpills = 0;
    unlockSerial = 0;
    lastNovelty = null;
    lastUnlockKey = null;
    lastUnlockAnnounced = false;
    _stepIndex = 0;
    _lastNoveltyAt = -999;
    shakeSerial = 0;
    shakeWarningSerial = 0;
    _nextShakeAt = double.infinity;
    _shakeWarned = false;
    hurryOn = false;
    _hurryStartedClock = 0;
    hurryLeft = config.hurryStart;
    _feverUntil = -1;
    _slowUntil = -1;
    _lastDropMerged = false;
    _poolTiers = config.openingTiers;
    _mergesForPace = 0;
    // A head start skips the calm opening, so its novelties are already on.
    while (_stepIndex < config.noveltySteps.length &&
        config.noveltySteps[_stepIndex].atSeconds <= clock) {
      _apply(config.noveltySteps[_stepIndex].novelty);
      _stepIndex += 1;
    }
    hand = _roll();
    next = _roll();
  }

  bool pause() {
    if (_status != RoundStatus.playing) {
      return false;
    }
    _status = RoundStatus.paused;
    return true;
  }

  bool resume() {
    if (_status != RoundStatus.paused) {
      return false;
    }
    _status = RoundStatus.playing;
    return true;
  }

  /// Second-chance booster: one life back, once per round.
  bool restoreOneLife() {
    if (secondChanceUsed ||
        _status != RoundStatus.playing ||
        lives <= 0 ||
        lives >= config.startingLives) {
      return false;
    }
    secondChanceUsed = true;
    lives += 1;
    return true;
  }

  /// Calm booster: the hurry timer and the shakes stop for a while.
  bool startSlowMotion({double? seconds}) {
    if (_status != RoundStatus.playing || slowMotionActive) {
      return false;
    }
    _slowUntil = elapsed + (seconds ?? config.slowMotionSeconds);
    hurryLeft = hurrySeconds;
    return true;
  }

  /// Rewarded continue: after a game over, one life back and the top half of
  /// the jar emptied. Once per round.
  bool continueOnce() {
    if (!isGameOver || continueUsed) {
      return false;
    }
    continueUsed = true;
    lives = 1;
    _clearAbove(config.jarHeight * 0.55, effect: EffectType.spill);
    _status = RoundStatus.playing;
    cooldown = 0.6;
    hurryLeft = hurrySeconds;
    return true;
  }

  /// Moves the hand. Kept inside the jar for the current sweet.
  void aimAt(double x) {
    final double r = hand.radius;
    aim = x.clamp(r, 1 - r).toDouble();
  }

  /// Drops the sweet in the hand at [aim]. False while cooling down.
  bool drop() {
    if (!canDrop) {
      return false;
    }
    final HandPiece piece = hand;
    final double r = piece.radius;
    final Sweet sweet = Sweet(
      id: _nextId++,
      tier: piece.tier,
      kind: piece.kind,
      // A hair of jitter so sweets never balance in a perfect column.
      x: (aim + ((_nextId * 7919) % 9 - 4) * 0.0008).clamp(r, 1 - r).toDouble(),
      y: config.dropY,
      vy: 0.5,
      life: switch (piece.kind) {
        ObjectKind.bomb => config.licoriceLife,
        ObjectKind.chameleon => config.frozenLife,
        _ => 0,
      },
    );
    sweets.add(sweet);
    if (drops > 0 && !_lastDropMerged) {
      combo = 0;
    }
    _lastDropMerged = false;
    drops += 1;
    hand = next;
    next = _roll();
    aimAt(aim);
    cooldown = config.dropCooldown;
    hurryLeft = hurrySeconds;
    _event(RoundEvent.drop);
    return true;
  }

  void tick(double dt) {
    if (_status != RoundStatus.playing || dt <= 0) {
      return;
    }
    dt = min(dt, 1 / 20);
    elapsed += dt;
    clock += dt * pace;
    _paceSum += pace * dt;
    if (cooldown > 0) {
      cooldown = max(0, cooldown - dt);
    }
    _advanceNovelties();
    if (hurryOn && !slowMotionActive && cooldown <= 0) {
      hurryLeft -= dt;
      if (hurryLeft <= 0) {
        drop();
      }
    }
    _advanceShake();
    final int steps = max(1, (dt / (1 / 120)).ceil());
    final double h = dt / steps;
    for (var i = 0; i < steps; i++) {
      _step(h);
    }
    sweets.removeWhere((Sweet s) => s.removed);
    _checkOverflow(dt);
  }

  RoundSnapshot snapshot() {
    return RoundSnapshot(
      score: score,
      lives: lives,
      startingLives: config.startingLives,
      isGameOver: isGameOver,
      combo: combo,
      multiplier: multiplier,
      isPaused: isPaused,
      milestonesReached: milestonesReached,
      eventSerial: eventSerial,
      lastEvent: lastEvent,
      lastEventMilestone: lastEventMilestone,
      lastEventPerfect: lastEventPerfect,
      slowMotion: slowMotionActive,
      difficultyStep: difficultyStep,
      fever: feverActive,
      unlockSerial: unlockSerial,
      lastNovelty: lastNovelty,
      nextMilestone: _nextMilestone(),
      shakeSerial: shakeSerial,
      shakeWarningSerial: shakeWarningSerial,
      lastUnlockKey: lastUnlockKey,
      lastUnlockAnnounced: lastUnlockAnnounced,
      topTier: topTier,
      lastMergeTier: lastMergeTier,
    );
  }

  RoundResult toResult({String mode = 'endless'}) {
    return RoundResult(
      score: score,
      bestCombo: bestCombo,
      bestCleanStreak: max(bestCleanStreak, cleanStreak),
      mistakes: mistakes,
      objectsSorted: objectsSorted,
      durationSeconds: elapsed,
      difficultyStep: difficultyStep,
      scoreMarks: scoreMarks,
      gameOver: isGameOver,
      perfectSorts: perfectSorts,
      bombsDodged: bombsDodged,
      coinsCollected: coinsCollected,
      feversReached: feversReached,
      sortedByColor: List<int>.unmodifiable(_sortedByColor),
      mode: mode,
      difficultyClock: clock,
      averagePace: elapsed > 0 ? _paceSum / elapsed : pace,
      topSpeed: topSpeed,
      livesLostToMisses: livesLostToSpills,
    );
  }

  int? _nextMilestone() {
    int? best;
    for (final m in config.combos.milestones) {
      if (m.streak > combo && (best == null || m.streak < best)) {
        best = m.streak;
      }
    }
    return best;
  }

  void _event(
    RoundEvent event, {
    bool milestone = false,
    bool perfect = false,
  }) {
    eventSerial += 1;
    lastEvent = event;
    lastEventMilestone = milestone;
    lastEventPerfect = perfect;
  }

  HandPiece _roll() {
    final List<int>? script = _scripted;
    if (script != null && _scriptIndex < script.length) {
      return HandPiece(script[_scriptIndex++], ObjectKind.normal);
    }
    const List<double> weights = <double>[5, 4, 3, 2, 1.2];
    double total = 0;
    for (var t = 0; t < _poolTiers; t++) {
      total += weights[t];
    }
    double pick = _random.nextDouble() * total;
    int tier = 0;
    for (var t = 0; t < _poolTiers; t++) {
      pick -= weights[t];
      if (pick <= 0) {
        tier = t;
        break;
      }
    }
    final double roll = _random.nextDouble();
    double edge = 0;
    if (unlocked.contains(Novelty.wild)) {
      edge += config.wildChance;
      if (roll < edge) {
        return const HandPiece(0, ObjectKind.wild);
      }
    }
    if (unlocked.contains(Novelty.licorice)) {
      edge += config.licoriceChance;
      if (roll < edge) {
        return const HandPiece(0, ObjectKind.bomb);
      }
    }
    if (unlocked.contains(Novelty.frozen)) {
      edge += config.frozenChance;
      if (roll < edge && tier <= 3) {
        return HandPiece(tier, ObjectKind.chameleon);
      }
    }
    if (unlocked.contains(Novelty.coin)) {
      edge += config.coinChance;
      if (roll < edge) {
        return HandPiece(tier, ObjectKind.coin);
      }
    }
    return HandPiece(tier, ObjectKind.normal);
  }

  void _advanceNovelties() {
    if (_stepIndex >= config.noveltySteps.length) {
      return;
    }
    final NoveltyStep step = config.noveltySteps[_stepIndex];
    if (clock < step.atSeconds ||
        elapsed - _lastNoveltyAt < config.noveltyGap) {
      return;
    }
    _apply(step.novelty);
    _stepIndex += 1;
    _lastNoveltyAt = elapsed;
    unlockSerial += 1;
    lastNovelty = step.novelty;
    lastUnlockKey = step.novelty.name;
    lastUnlockAnnounced = !knownNovelties.contains(step.novelty.name);
  }

  void _apply(Novelty novelty) {
    unlocked.add(novelty);
    switch (novelty) {
      case Novelty.bigger:
        _poolTiers = max(_poolTiers, config.openingTiers + 1);
      case Novelty.biggest:
        _poolTiers = max(_poolTiers, config.openingTiers + 2);
      case Novelty.hurry:
        hurryOn = true;
        _hurryStartedClock = clock;
        hurryLeft = config.hurryStart;
      case Novelty.shake:
        _nextShakeAt = clock + config.shakeEvery * 0.5;
      case Novelty.coin:
      case Novelty.wild:
      case Novelty.licorice:
      case Novelty.frozen:
        break;
    }
  }

  void _advanceShake() {
    if (_nextShakeAt == double.infinity) {
      return;
    }
    if (slowMotionActive) {
      _nextShakeAt += (1 / 60) * pace;
      return;
    }
    if (!_shakeWarned && clock >= _nextShakeAt - config.shakeWarning) {
      _shakeWarned = true;
      shakeWarningSerial += 1;
    }
    if (clock >= _nextShakeAt) {
      _shakeWarned = false;
      shakeSerial += 1;
      final double strength = 0.7 + _random.nextDouble() * 0.3;
      final double dir = _random.nextBool() ? 1 : -1;
      for (final Sweet s in sweets) {
        s.vx += dir * strength * (0.6 + _random.nextDouble() * 0.6);
        s.vy -= strength * 0.9;
      }
      _effects.add(const RoundEffect(EffectType.shake, 0.5, 0.5));
      _nextShakeAt = clock + config.shakeEvery;
    }
  }

  void _step(double h) {
    final double g = config.gravity;
    final double floor = config.jarHeight;
    for (final Sweet s in sweets) {
      s.vy += g * h;
      s.x += s.vx * h;
      s.y += s.vy * h;
      s.age += h;
      s.chainAge += h;
      final double damp = 1 - 0.35 * h;
      s.vx *= damp;
      s.vy *= damp;
    }
    final List<(Sweet, Sweet)> merges = <(Sweet, Sweet)>[];
    for (var iteration = 0; iteration < 3; iteration++) {
      for (var i = 0; i < sweets.length; i++) {
        final Sweet a = sweets[i];
        if (a.removed) {
          continue;
        }
        for (var j = i + 1; j < sweets.length; j++) {
          final Sweet b = sweets[j];
          if (b.removed) {
            continue;
          }
          final double dx = b.x - a.x;
          final double dy = b.y - a.y;
          final double rr = a.radius + b.radius;
          final double d2 = dx * dx + dy * dy;
          if (d2 >= rr * rr) {
            continue;
          }
          a.landed = true;
          b.landed = true;
          if (iteration == 0 && _canMerge(a, b)) {
            merges.add((a, b));
            continue;
          }
          final double d = sqrt(d2) + 1e-9;
          final double nx = d < 1e-6 ? 0 : dx / d;
          final double ny = d < 1e-6 ? 1 : dy / d;
          final double pen = rr - d;
          final double ma = a.radius * a.radius;
          final double mb = b.radius * b.radius;
          final double total = ma + mb;
          a.x -= nx * pen * mb / total;
          a.y -= ny * pen * mb / total;
          b.x += nx * pen * ma / total;
          b.y += ny * pen * ma / total;
          final double rvx = b.vx - a.vx;
          final double rvy = b.vy - a.vy;
          final double rel = rvx * nx + rvy * ny;
          if (rel < 0) {
            final double j = -(1.1) * rel / (1 / ma + 1 / mb);
            a.vx -= j / ma * nx;
            a.vy -= j / ma * ny;
            b.vx += j / mb * nx;
            b.vy += j / mb * ny;
            // Friction along the contact so piles settle.
            final double tx = -ny;
            final double ty = nx;
            final double rt = rvx * tx + rvy * ty;
            final double f = rt * 0.12;
            a.vx += f * tx * mb / total;
            a.vy += f * ty * mb / total;
            b.vx -= f * tx * ma / total;
            b.vy -= f * ty * ma / total;
          }
          // A sweet resting dead-center on another one rolls off to a side,
          // like a real ball would.
          if (iteration == 0 && nx.abs() < 0.06) {
            final double side = dx.abs() > 1e-6
                ? dx.sign
                : (a.id.isEven ? 1.0 : -1.0);
            final double roll = 0.04 * (1 - nx.abs() / 0.06);
            if (a.y < b.y) {
              a.vx -= side * roll;
            } else {
              b.vx += side * roll;
            }
          }
        }
      }
      for (final Sweet s in sweets) {
        final double r = s.radius;
        if (s.x < r) {
          s.x = r;
          if (s.vx < 0) {
            s.vx = -s.vx * 0.2;
          }
          s.landed = true;
        } else if (s.x > 1 - r) {
          s.x = 1 - r;
          if (s.vx > 0) {
            s.vx = -s.vx * 0.2;
          }
          s.landed = true;
        }
        if (s.y > floor - r) {
          s.y = floor - r;
          if (s.vy > 0) {
            s.vy = -s.vy * 0.15;
          }
          s.vx *= 0.96;
          s.landed = true;
        }
      }
    }
    for (final (Sweet a, Sweet b) in merges) {
      if (a.removed || b.removed) {
        continue;
      }
      _merge(a, b);
    }
  }

  bool _canMerge(Sweet a, Sweet b) {
    if (a.isLicorice || b.isLicorice) {
      return false;
    }
    if (a.isWild || b.isWild) {
      return true;
    }
    if (a.isFrozen || b.isFrozen) {
      return false;
    }
    return a.tier == b.tier;
  }

  void _merge(Sweet a, Sweet b) {
    a.removed = true;
    b.removed = true;
    final double x = (a.x + b.x) / 2;
    final double y = (a.y + b.y) / 2;
    // A rainbow sweet upgrades whatever it touches.
    int tier;
    Sweet base;
    if (a.isWild && b.isWild) {
      tier = 2;
      base = a;
    } else if (a.isWild || b.isWild) {
      base = a.isWild ? b : a;
      tier = base.tier + 1;
      _effects.add(RoundEffect(EffectType.wild, base.x, base.y));
    } else {
      base = a;
      tier = a.tier + 1;
    }
    final int chain =
        1 + max(a.chainAge < 0.7 ? a.chain : 0, b.chainAge < 0.7 ? b.chain : 0);
    if (a.kind == ObjectKind.coin || b.kind == ObjectKind.coin) {
      coinsCollected += 1;
      _effects.add(RoundEffect(EffectType.coin, x, y));
    }
    if (!_lastDropMerged) {
      _lastDropMerged = true;
      combo += 1;
      bestCombo = max(bestCombo, combo);
      if (config.combos.isMilestone(combo)) {
        milestonesReached += 1;
      }
      if (combo % config.feverEvery == 0) {
        _feverUntil = elapsed + config.feverSeconds;
        feversReached += 1;
      }
    }
    final int fever = feverActive ? config.feverMultiplier : 1;
    final int chainFactor =
        1 + min(chain - 1, config.maxChain) * config.chainStep;
    int points;
    if (tier > maxTier) {
      points = config.megaBonus * fever;
      _effects.add(
        RoundEffect(EffectType.mega, x, y, tier: maxTier, points: points),
      );
      lastMergeTier = maxTier;
    } else {
      final double r = sweetTiers[tier].radius;
      final Sweet made =
          Sweet(
              id: _nextId++,
              tier: tier,
              kind: ObjectKind.normal,
              x: x.clamp(r, 1 - r).toDouble(),
              y: min(y, config.jarHeight - r),
              vx: (a.vx + b.vx) / 2,
              vy: min((a.vy + b.vy) / 2, 0) - 0.4,
            )
            ..landed = true
            ..age = max(a.age, b.age)
            ..chain = chain
            ..chainAge = 0;
      sweets.add(made);
      points = sweetTiers[tier].points * chainFactor * multiplier * fever;
      topTier = max(topTier, tier);
      lastMergeTier = tier;
      if (tier >= 1 && tier <= _sortedByColor.length) {
        // Missions by "color" count the first five merged sweets.
        _sortedByColor[tier - 1] += 1;
      }
      _effects.add(
        RoundEffect(
          EffectType.merge,
          x,
          y,
          tier: tier,
          points: points,
          chain: chain,
        ),
      );
      _thawAround(made);
    }
    score += points;
    objectsSorted += 1;
    cleanStreak += 1;
    bestCleanStreak = max(bestCleanStreak, cleanStreak);
    if (chain >= 2) {
      perfectSorts += 1;
    }
    _scoreMarks.add(ScoreMark(score: score, elapsedSeconds: elapsed));
    _mergesForPace += 1;
    if (_pace.adaptive && _mergesForPace % 8 == 0) {
      pace = min(_pace.maxPace, pace + 0.03);
    }
    _ageHazards();
    _event(
      RoundEvent.merge,
      milestone: config.combos.isMilestone(combo) && combo > 0,
      perfect: chain >= 2,
    );
  }

  void _thawAround(Sweet made) {
    for (final Sweet s in sweets) {
      if (!s.isFrozen || s.removed) {
        continue;
      }
      final double dx = s.x - made.x;
      final double dy = s.y - made.y;
      final double reach = s.radius + made.radius + 0.03;
      if (dx * dx + dy * dy <= reach * reach) {
        _thaw(s);
      }
    }
  }

  void _thaw(Sweet s) {
    s.kind = ObjectKind.normal;
    s.life = 0;
    _effects.add(RoundEffect(EffectType.thaw, s.x, s.y, tier: s.tier));
  }

  void _ageHazards() {
    for (final Sweet s in sweets) {
      if (s.removed || !(s.isLicorice || s.isFrozen)) {
        continue;
      }
      s.life -= 1;
      if (s.life > 0) {
        continue;
      }
      if (s.isLicorice) {
        s.removed = true;
        bombsDodged += 1;
        final int points = config.licoricePoints;
        score += points;
        _effects.add(
          RoundEffect(EffectType.dissolve, s.x, s.y, points: points),
        );
      } else {
        _thaw(s);
      }
    }
  }

  void _checkOverflow(double dt) {
    Sweet? spilled;
    for (final Sweet s in sweets) {
      final bool counts =
          s.landed &&
          s.age > config.overflowGrace &&
          s.y - s.radius < config.dangerLine;
      if (counts) {
        s.aboveFor += dt;
        if (s.aboveFor >= config.overflowSeconds) {
          spilled = s;
        }
      } else {
        s.aboveFor = 0;
      }
    }
    if (spilled != null) {
      _spill();
    }
  }

  void _spill() {
    lives -= 1;
    mistakes += 1;
    livesLostToSpills += 1;
    combo = 0;
    cleanStreak = 0;
    _clearAbove(config.dangerLine + 0.3, effect: EffectType.spill);
    if (_pace.adaptive) {
      pace = max(_pace.minPace, pace * 0.85);
    }
    hurryLeft = hurrySeconds;
    if (lives <= 0) {
      lives = 0;
      _status = RoundStatus.gameOver;
      _event(RoundEvent.gameOver);
    } else {
      cooldown = 0.6;
      _event(RoundEvent.overflow);
    }
  }

  /// Removes every sweet whose top is above [line].
  void _clearAbove(double line, {required EffectType effect}) {
    for (final Sweet s in sweets) {
      if (s.y - s.radius < line) {
        s.removed = true;
        _effects.add(RoundEffect(effect, s.x, s.y, tier: s.tier));
      }
      s.aboveFor = 0;
    }
    sweets.removeWhere((Sweet s) => s.removed);
  }

  /// Test hook: the jar spills on the last life right now.
  void endNow() {
    if (isGameOver) {
      return;
    }
    livesLostToSpills += lives;
    mistakes += lives;
    lives = 0;
    _status = RoundStatus.gameOver;
    _event(RoundEvent.gameOver);
  }

  /// Test hook: the jar spills once, as if a sweet stayed over the line.
  void spillForTest() {
    begin();
    _spill();
  }

  /// Test hook: merges two of the smallest sweets [times] times, as fast as
  /// the physics allows. The jar is emptied after each merge.
  void mergeForTest(int times, {int tier = 0}) {
    begin();
    final double r = sweetTiers[tier].radius;
    final double y = config.jarHeight - r;
    for (var i = 0; i < times; i++) {
      place(tier, 0.5 - r * 0.8, y);
      place(tier, 0.5 + r * 0.8, y);
      final int before = objectsSorted;
      for (var f = 0; f < 4 && objectsSorted == before; f++) {
        tick(1 / 60);
      }
      sweets.clear();
    }
  }

  /// Test hook: puts a sweet straight into the jar.
  Sweet place(
    int tier,
    double x,
    double y, {
    ObjectKind kind = ObjectKind.normal,
  }) {
    final Sweet s = Sweet(
      id: _nextId++,
      tier: tier,
      kind: kind,
      x: x,
      y: y,
      life: switch (kind) {
        ObjectKind.bomb => config.licoriceLife,
        ObjectKind.chameleon => config.frozenLife,
        _ => 0,
      },
    );
    sweets.add(s);
    return s;
  }
}
