import 'package:sugarloop/rules/round_config.dart';
import 'package:sugarloop/rules/round_event.dart';

/// Immutable view of a round for the HUD. Equal snapshots do not rebuild.
class RoundSnapshot {
  const RoundSnapshot({
    required this.score,
    required this.lives,
    required this.startingLives,
    required this.isGameOver,
    this.combo = 0,
    this.multiplier = 1,
    this.isPaused = false,
    this.milestonesReached = 0,
    this.eventSerial = 0,
    this.lastEvent = RoundEvent.none,
    this.lastEventMilestone = false,
    this.lastEventPerfect = false,
    this.slowMotion = false,
    this.difficultyStep = 0,
    this.fever = false,
    this.unlockSerial = 0,
    this.lastNovelty,
    this.nextMilestone,
    this.shakeSerial = 0,
    this.shakeWarningSerial = 0,
    this.lastUnlockKey,
    this.lastUnlockAnnounced = false,
    this.topTier = 0,
    this.lastMergeTier = 0,
  });

  final int score;
  final int lives;
  final int startingLives;
  final bool isGameOver;
  final int combo;
  final int multiplier;
  final bool isPaused;
  final int milestonesReached;
  final int eventSerial;
  final RoundEvent lastEvent;
  final bool lastEventMilestone;

  /// The last merge was part of a chain.
  final bool lastEventPerfect;
  final bool slowMotion;
  final int difficultyStep;
  final bool fever;
  final int unlockSerial;
  final Novelty? lastNovelty;
  final int? nextMilestone;
  final int shakeSerial;
  final int shakeWarningSerial;
  final String? lastUnlockKey;
  final bool lastUnlockAnnounced;

  /// Biggest sweet made this round.
  final int topTier;
  final int lastMergeTier;

  @override
  bool operator ==(Object other) {
    return other is RoundSnapshot &&
        other.score == score &&
        other.lives == lives &&
        other.startingLives == startingLives &&
        other.isGameOver == isGameOver &&
        other.combo == combo &&
        other.multiplier == multiplier &&
        other.isPaused == isPaused &&
        other.milestonesReached == milestonesReached &&
        other.eventSerial == eventSerial &&
        other.lastEvent == lastEvent &&
        other.lastEventMilestone == lastEventMilestone &&
        other.lastEventPerfect == lastEventPerfect &&
        other.slowMotion == slowMotion &&
        other.difficultyStep == difficultyStep &&
        other.fever == fever &&
        other.unlockSerial == unlockSerial &&
        other.lastNovelty == lastNovelty &&
        other.nextMilestone == nextMilestone &&
        other.shakeSerial == shakeSerial &&
        other.shakeWarningSerial == shakeWarningSerial &&
        other.lastUnlockKey == lastUnlockKey &&
        other.lastUnlockAnnounced == lastUnlockAnnounced &&
        other.topTier == topTier &&
        other.lastMergeTier == lastMergeTier;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
    score,
    lives,
    startingLives,
    isGameOver,
    combo,
    multiplier,
    isPaused,
    milestonesReached,
    eventSerial,
    lastEvent,
    lastEventMilestone,
    lastEventPerfect,
    slowMotion,
    difficultyStep,
    fever,
    unlockSerial,
    lastNovelty,
    nextMilestone,
    shakeSerial,
    shakeWarningSerial,
    lastUnlockKey,
    lastUnlockAnnounced,
    topTier,
    lastMergeTier,
  ]);
}
