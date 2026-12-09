import 'package:sugarloop/rules/adaptive_pace.dart';
import 'package:sugarloop/rules/combo.dart';

/// One size of sweet. Two of the same tier merge into the next one.
class SweetTier {
  const SweetTier({required this.radius, required this.points});

  /// Radius in jar widths (the jar is 1 wide).
  final double radius;

  /// Points for making this tier by a merge, before multipliers.
  final int points;
}

/// The eleven sweets, smallest first:
/// sprinkle bean, gumdrop, wrapped candy, gumball, lollipop, bonbon, donut,
/// cupcake, macaron, cake, and the mega cake.
const List<SweetTier> sweetTiers = <SweetTier>[
  SweetTier(radius: 0.042, points: 1),
  SweetTier(radius: 0.054, points: 3),
  SweetTier(radius: 0.067, points: 6),
  SweetTier(radius: 0.082, points: 10),
  SweetTier(radius: 0.098, points: 15),
  SweetTier(radius: 0.116, points: 21),
  SweetTier(radius: 0.135, points: 28),
  SweetTier(radius: 0.155, points: 36),
  SweetTier(radius: 0.177, points: 45),
  SweetTier(radius: 0.2, points: 55),
  SweetTier(radius: 0.228, points: 66),
];

/// Highest tier. Two mega cakes vanish with [RoundConfig.megaBonus].
const int maxTier = 10;

/// Drops in a row that merge: 3 → x2, 6 → x3, 10 → x4.
const ComboTable mergeComboTable = ComboTable(<ComboMilestone>[
  ComboMilestone(streak: 3, multiplier: 2),
  ComboMilestone(streak: 6, multiplier: 3),
  ComboMilestone(streak: 10, multiplier: 4),
]);

/// What can change during a round. Each one arrives on its own, never two at
/// once (see [RoundConfig.noveltyGap]).
enum Novelty {
  /// A bigger sweet joins the ones that can come in the hand.
  bigger,

  /// Sweets carrying a coin.
  coin,

  /// A timer: if the player waits too long, the sweet drops by itself.
  hurry,

  /// Rainbow sweet: upgrades the first sweet it touches.
  wild,

  /// Licorice: never merges, dissolves after a few merges.
  licorice,

  /// A second bigger sweet joins the hand.
  biggest,

  /// Frozen sweets: cannot merge until a merge next to them thaws them.
  frozen,

  /// Now and then the jar shakes, after a warning.
  shake,
}

/// When a novelty starts, on the difficulty clock.
class NoveltyStep {
  const NoveltyStep(this.atSeconds, this.novelty);

  final double atSeconds;
  final Novelty novelty;
}

/// Opening order. Calm first, then one new thing at a time.
const List<NoveltyStep> defaultNoveltySteps = <NoveltyStep>[
  NoveltyStep(22, Novelty.bigger),
  NoveltyStep(42, Novelty.coin),
  NoveltyStep(66, Novelty.hurry),
  NoveltyStep(96, Novelty.wild),
  NoveltyStep(126, Novelty.licorice),
  NoveltyStep(160, Novelty.biggest),
  NoveltyStep(200, Novelty.frozen),
  NoveltyStep(250, Novelty.shake),
];

/// Balance for one round in the jar.
///
/// The jar is 1 wide and [jarHeight] tall, measured from its top edge down.
/// A sweet that stays above [dangerLine] for [overflowSeconds] spills the jar:
/// one life is lost and the top sweets fall out.
class RoundConfig {
  const RoundConfig({
    this.startingLives = 3,
    this.jarHeight = 1.45,
    this.dangerLine = 0.34,
    this.dropY = 0.13,
    this.gravity = 3.4,
    this.dropCooldown = 0.42,
    this.overflowSeconds = 1.8,
    this.overflowGrace = 0.9,
    this.combos = mergeComboTable,
    this.chainStep = 1,
    this.maxChain = 4,
    this.megaBonus = 500,
    this.feverEvery = 6,
    this.feverSeconds = 8,
    this.feverMultiplier = 2,
    this.slowMotionSeconds = 10,
    this.openingTiers = 3,
    this.noveltySteps = defaultNoveltySteps,
    this.noveltyGap = 8,
    this.hurryStart = 8,
    this.hurryMin = 2.0,
    this.hurryGrowth = 0.02,
    this.coinChance = 0.09,
    this.wildChance = 0.04,
    this.licoriceChance = 0.06,
    this.frozenChance = 0.08,
    this.licoriceLife = 4,
    this.frozenLife = 6,
    this.licoricePoints = 5,
    this.shakeEvery = 32,
    this.shakeWarning = 1.6,
    this.pace = PaceConfig.fixed,
  });

  final int startingLives;
  final double jarHeight;
  final double dangerLine;
  final double dropY;
  final double gravity;

  /// Seconds before the next sweet can drop.
  final double dropCooldown;
  final double overflowSeconds;

  /// A sweet younger than this never counts as spilling: it is still falling.
  final double overflowGrace;

  /// Drops in a row that merged something give this multiplier.
  final ComboTable combos;

  /// Each merge set off by the previous one in the same drop adds this much
  /// to the chain multiplier, up to [maxChain].
  final int chainStep;
  final int maxChain;
  final int megaBonus;

  /// Every this many merging drops in a row starts a sugar rush.
  final int feverEvery;
  final double feverSeconds;
  final int feverMultiplier;

  /// "Calm" booster: the hurry timer and the shakes stop for this long.
  final double slowMotionSeconds;

  /// How many of the smallest tiers can come in the hand at first.
  final int openingTiers;
  final List<NoveltyStep> noveltySteps;
  final double noveltyGap;

  /// Hurry timer: seconds to drop at first, the fastest it gets, and how fast
  /// it tightens per second of difficulty clock once it is on.
  final double hurryStart;
  final double hurryMin;
  final double hurryGrowth;

  final double coinChance;
  final double wildChance;
  final double licoriceChance;
  final double frozenChance;

  /// Merges anywhere in the jar before a licorice dissolves.
  final int licoriceLife;

  /// Merges anywhere in the jar before a frozen sweet thaws by itself.
  final int frozenLife;
  final int licoricePoints;
  final double shakeEvery;
  final double shakeWarning;
  final PaceConfig pace;

  /// Most points a single merge can give. backend/functions LIMITS mirrors it.
  int get maxPointsPerMerge =>
      sweetTiers.last.points *
      (1 + maxChain * chainStep) *
      combos.multiplierFor(1 << 20) *
      feverMultiplier;
}
