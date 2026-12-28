import 'package:sugarloop/rules/round_result.dart';

/// What a challenge compares against a [RoundResult].
///
/// One evaluator handles every entry. New goals are new rows, not new classes.
enum ChallengeKind {
  score,
  combo,
  cleanSorts,
  objectsSorted,
  scoreWithin,
  scoreWithMistakes,
  gamesPlayed,
  perfectSorts,
  bombsDodged,
  fevers,
  surviveSeconds,
}

class ChallengeDefinition {
  const ChallengeDefinition({
    required this.id,
    required this.title,
    required this.kind,
    required this.target,
    required this.rewardCoins,
    this.withinSeconds,
    this.maxMistakes,
  });

  final String id;
  final String title;
  final ChallengeKind kind;
  final int target;
  final int rewardCoins;
  final double? withinSeconds;
  final int? maxMistakes;
}

/// One-round goals, sized for skilled play: the top ones take real mastery.
/// Ids carry the target, so an old, easier goal never counts for a new one.
const List<ChallengeDefinition> challengeCatalog = <ChallengeDefinition>[
  ChallengeDefinition(
    id: 'score.2000',
    title: 'Reach 2000 points',
    kind: ChallengeKind.score,
    target: 2000,
    rewardCoins: 20,
  ),
  ChallengeDefinition(
    id: 'score.5000',
    title: 'Reach 5000 points',
    kind: ChallengeKind.score,
    target: 5000,
    rewardCoins: 40,
  ),
  ChallengeDefinition(
    id: 'score.10000',
    title: 'Reach 10000 points',
    kind: ChallengeKind.score,
    target: 10000,
    rewardCoins: 70,
  ),
  ChallengeDefinition(
    id: 'score.15000',
    title: 'Reach 15000 points',
    kind: ChallengeKind.score,
    target: 15000,
    rewardCoins: 110,
  ),
  ChallengeDefinition(
    id: 'score.20000',
    title: 'Reach 20000 points',
    kind: ChallengeKind.score,
    target: 20000,
    rewardCoins: 160,
  ),
  ChallengeDefinition(
    id: 'score.30000',
    title: 'Reach 30000 points',
    kind: ChallengeKind.score,
    target: 30000,
    rewardCoins: 220,
  ),
  ChallengeDefinition(
    id: 'score.45000',
    title: 'Reach 45000 points',
    kind: ChallengeKind.score,
    target: 45000,
    rewardCoins: 320,
  ),
  ChallengeDefinition(
    id: 'combo.5',
    title: 'Merge on 5 drops in a row',
    kind: ChallengeKind.combo,
    target: 5,
    rewardCoins: 25,
  ),
  ChallengeDefinition(
    id: 'combo.8',
    title: 'Merge on 8 drops in a row',
    kind: ChallengeKind.combo,
    target: 8,
    rewardCoins: 50,
  ),
  ChallengeDefinition(
    id: 'combo.12',
    title: 'Merge on 12 drops in a row',
    kind: ChallengeKind.combo,
    target: 12,
    rewardCoins: 90,
  ),
  ChallengeDefinition(
    id: 'combo.16',
    title: 'Merge on 16 drops in a row',
    kind: ChallengeKind.combo,
    target: 16,
    rewardCoins: 140,
  ),
  ChallengeDefinition(
    id: 'combo.20',
    title: 'Merge on 20 drops in a row',
    kind: ChallengeKind.combo,
    target: 20,
    rewardCoins: 220,
  ),
  ChallengeDefinition(
    id: 'clean.30',
    title: 'Merge 30 without spilling',
    kind: ChallengeKind.cleanSorts,
    target: 30,
    rewardCoins: 20,
  ),
  ChallengeDefinition(
    id: 'clean.75',
    title: 'Merge 75 without spilling',
    kind: ChallengeKind.cleanSorts,
    target: 75,
    rewardCoins: 45,
  ),
  ChallengeDefinition(
    id: 'clean.150',
    title: 'Merge 150 without spilling',
    kind: ChallengeKind.cleanSorts,
    target: 150,
    rewardCoins: 90,
  ),
  ChallengeDefinition(
    id: 'clean.300',
    title: 'Merge 300 without spilling',
    kind: ChallengeKind.cleanSorts,
    target: 300,
    rewardCoins: 180,
  ),
  ChallengeDefinition(
    id: 'merges.100',
    title: 'Merge 100 sweets in one round',
    kind: ChallengeKind.objectsSorted,
    target: 100,
    rewardCoins: 25,
  ),
  ChallengeDefinition(
    id: 'merges.200',
    title: 'Merge 200 sweets in one round',
    kind: ChallengeKind.objectsSorted,
    target: 200,
    rewardCoins: 50,
  ),
  ChallengeDefinition(
    id: 'merges.300',
    title: 'Merge 300 sweets in one round',
    kind: ChallengeKind.objectsSorted,
    target: 300,
    rewardCoins: 90,
  ),
  ChallengeDefinition(
    id: 'merges.450',
    title: 'Merge 450 sweets in one round',
    kind: ChallengeKind.objectsSorted,
    target: 450,
    rewardCoins: 150,
  ),
  ChallengeDefinition(
    id: 'merges.600',
    title: 'Merge 600 sweets in one round',
    kind: ChallengeKind.objectsSorted,
    target: 600,
    rewardCoins: 240,
  ),
  ChallengeDefinition(
    id: 'within.1000.60',
    title: 'Score 1000 within 60 seconds',
    kind: ChallengeKind.scoreWithin,
    target: 1000,
    rewardCoins: 30,
    withinSeconds: 60,
  ),
  ChallengeDefinition(
    id: 'within.2500.120',
    title: 'Score 2500 within 120 seconds',
    kind: ChallengeKind.scoreWithin,
    target: 2500,
    rewardCoins: 60,
    withinSeconds: 120,
  ),
  ChallengeDefinition(
    id: 'within.4500.180',
    title: 'Score 4500 within 180 seconds',
    kind: ChallengeKind.scoreWithin,
    target: 4500,
    rewardCoins: 110,
    withinSeconds: 180,
  ),
  ChallengeDefinition(
    id: 'careful.5000',
    title: 'Score 5000 with at most 1 spill',
    kind: ChallengeKind.scoreWithMistakes,
    target: 5000,
    rewardCoins: 60,
    maxMistakes: 1,
  ),
  ChallengeDefinition(
    id: 'careful.8000',
    title: 'Score 8000 with no spills',
    kind: ChallengeKind.scoreWithMistakes,
    target: 8000,
    rewardCoins: 120,
    maxMistakes: 0,
  ),
  ChallengeDefinition(
    id: 'games.1',
    title: 'Finish a round',
    kind: ChallengeKind.gamesPlayed,
    target: 1,
    rewardCoins: 10,
  ),
  ChallengeDefinition(
    id: 'games.25',
    title: 'Finish 25 rounds',
    kind: ChallengeKind.gamesPlayed,
    target: 25,
    rewardCoins: 40,
  ),
  ChallengeDefinition(
    id: 'games.100',
    title: 'Finish 100 rounds',
    kind: ChallengeKind.gamesPlayed,
    target: 100,
    rewardCoins: 100,
  ),
  ChallengeDefinition(
    id: 'games.300',
    title: 'Finish 300 rounds',
    kind: ChallengeKind.gamesPlayed,
    target: 300,
    rewardCoins: 200,
  ),
  ChallengeDefinition(
    id: 'chains.30',
    title: 'Make 30 chains in one round',
    kind: ChallengeKind.perfectSorts,
    target: 30,
    rewardCoins: 30,
  ),
  ChallengeDefinition(
    id: 'chains.80',
    title: 'Make 80 chains in one round',
    kind: ChallengeKind.perfectSorts,
    target: 80,
    rewardCoins: 70,
  ),
  ChallengeDefinition(
    id: 'chains.150',
    title: 'Make 150 chains in one round',
    kind: ChallengeKind.perfectSorts,
    target: 150,
    rewardCoins: 140,
  ),
  ChallengeDefinition(
    id: 'licorice.5',
    title: 'Dissolve 5 licorices in one round',
    kind: ChallengeKind.bombsDodged,
    target: 5,
    rewardCoins: 25,
  ),
  ChallengeDefinition(
    id: 'licorice.15',
    title: 'Dissolve 15 licorices in one round',
    kind: ChallengeKind.bombsDodged,
    target: 15,
    rewardCoins: 60,
  ),
  ChallengeDefinition(
    id: 'licorice.30',
    title: 'Dissolve 30 licorices in one round',
    kind: ChallengeKind.bombsDodged,
    target: 30,
    rewardCoins: 130,
  ),
  ChallengeDefinition(
    id: 'rush.2',
    title: 'Start 2 sugar rushes in one round',
    kind: ChallengeKind.fevers,
    target: 2,
    rewardCoins: 30,
  ),
  ChallengeDefinition(
    id: 'rush.5',
    title: 'Start 5 sugar rushes in one round',
    kind: ChallengeKind.fevers,
    target: 5,
    rewardCoins: 70,
  ),
  ChallengeDefinition(
    id: 'rush.9',
    title: 'Start 9 sugar rushes in one round',
    kind: ChallengeKind.fevers,
    target: 9,
    rewardCoins: 140,
  ),
  ChallengeDefinition(
    id: 'survive.60',
    title: 'Last 1 minute in one round',
    kind: ChallengeKind.surviveSeconds,
    target: 60,
    rewardCoins: 15,
  ),
  ChallengeDefinition(
    id: 'survive.150',
    title: 'Last 2.5 minutes in one round',
    kind: ChallengeKind.surviveSeconds,
    target: 150,
    rewardCoins: 40,
  ),
  ChallengeDefinition(
    id: 'survive.300',
    title: 'Last 5 minutes in one round',
    kind: ChallengeKind.surviveSeconds,
    target: 300,
    rewardCoins: 120,
  ),
  ChallengeDefinition(
    id: 'survive.480',
    title: 'Last 8 minutes in one round',
    kind: ChallengeKind.surviveSeconds,
    target: 480,
    rewardCoins: 250,
  ),
];

ChallengeDefinition? challengeById(String id) {
  for (final ChallengeDefinition challenge in challengeCatalog) {
    if (challenge.id == id) {
      return challenge;
    }
  }
  return null;
}

bool challengeMet(
  ChallengeDefinition challenge,
  RoundResult result, {
  required int totalGames,
}) {
  return switch (challenge.kind) {
    ChallengeKind.score => result.score >= challenge.target,
    ChallengeKind.combo => result.bestCombo >= challenge.target,
    ChallengeKind.cleanSorts => result.bestCleanStreak >= challenge.target,
    ChallengeKind.objectsSorted => result.objectsSorted >= challenge.target,
    ChallengeKind.scoreWithin => result.reachedScoreWithin(
      challenge.target,
      challenge.withinSeconds ?? 0,
    ),
    ChallengeKind.scoreWithMistakes =>
      result.score >= challenge.target &&
          result.mistakes <= (challenge.maxMistakes ?? 0),
    ChallengeKind.gamesPlayed => totalGames >= challenge.target,
    ChallengeKind.perfectSorts => result.perfectSorts >= challenge.target,
    ChallengeKind.bombsDodged => result.bombsDodged >= challenge.target,
    ChallengeKind.fevers => result.feversReached >= challenge.target,
    ChallengeKind.surviveSeconds => result.durationSeconds >= challenge.target,
  };
}

/// Ids in [challengeCatalog] order that are newly met and not in [already].
List<String> newlyCompletedChallenges({
  required RoundResult result,
  required int totalGames,
  required Iterable<String> already,
}) {
  final Set<String> done = Set<String>.of(already);
  final List<String> fresh = <String>[];
  for (final ChallengeDefinition challenge in challengeCatalog) {
    if (done.contains(challenge.id)) {
      continue;
    }
    if (challengeMet(challenge, result, totalGames: totalGames)) {
      fresh.add(challenge.id);
    }
  }
  return fresh;
}
