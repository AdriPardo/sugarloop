import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sugarloop/rules/object_color.dart';
import 'package:sugarloop/rules/round.dart';
import 'package:sugarloop/rules/round_config.dart';
import 'package:sugarloop/rules/round_event.dart';

const RoundConfig calm = RoundConfig(noveltySteps: <NoveltyStep>[]);

void settle(Round round, {double seconds = 2}) {
  for (var t = 0.0; t < seconds; t += 1 / 60) {
    round.tick(1 / 60);
  }
}

void main() {
  test('two equal sweets merge into the next size and score', () {
    final Round round = Round(config: calm)..begin();
    final double r = sweetTiers[2].radius;
    round.place(2, 0.3, calm.jarHeight - r);
    round.place(2, 0.3 + r * 1.9, calm.jarHeight - r);
    settle(round, seconds: 0.2);
    expect(round.objectsSorted, 1);
    expect(round.sweets, hasLength(1));
    expect(round.sweets.single.tier, 3);
    expect(round.score, sweetTiers[3].points);
    expect(round.lastEvent, RoundEvent.merge);
  });

  test('different sweets do not merge and stack up instead', () {
    final Round round = Round(config: calm)..begin();
    round.place(0, 0.5, 1.2);
    round.place(1, 0.5, 1.0);
    settle(round);
    expect(round.objectsSorted, 0);
    expect(round.sweets, hasLength(2));
    final Sweet top = round.sweets.firstWhere((Sweet s) => s.tier == 0);
    final Sweet bottom = round.sweets.firstWhere((Sweet s) => s.tier == 1);
    // Nothing overlaps once things settle.
    final double d = sqrt(pow(top.x - bottom.x, 2) + pow(top.y - bottom.y, 2));
    expect(d, greaterThan(top.radius + bottom.radius - 0.01));
  });

  test('a merge that sets off another is a chain and scores more', () {
    final Round round = Round(config: calm)..begin();
    final double r0 = sweetTiers[0].radius;
    final double r1 = sweetTiers[1].radius;
    final double floor = calm.jarHeight;
    // A gumdrop waits where the merged sweet will land.
    round.place(1, 0.5, floor - r1);
    round.place(0, 0.5 - r0 * 0.8, floor - r1 * 2 - r0);
    round.place(0, 0.5 + r0 * 0.8, floor - r1 * 2 - r0);
    settle(round, seconds: 1);
    expect(round.objectsSorted, 2);
    expect(round.perfectSorts, 1);
    expect(round.topTier, 2);
  });

  test('dropping follows the aim and the hand refills after a pause', () {
    final Round round = Round(config: calm, random: Random(1))..begin();
    round.aimAt(0.2);
    expect(round.drop(), isTrue);
    expect(round.sweets.single.x, closeTo(0.2, 0.005));
    expect(round.drop(), isFalse, reason: 'cooling down');
    settle(round, seconds: calm.dropCooldown + 0.05);
    expect(round.drop(), isTrue);
    expect(round.drops, 2);
  });

  test('a sweet over the line too long spills the jar and costs a life', () {
    final Round round = Round(config: calm)..begin();
    // Two columns of big sweets that fill the jar over the danger line.
    for (var i = 0; i < 6; i++) {
      round.place(9 - (i % 2), 0.25, calm.jarHeight - 0.2 - i * 0.4);
      round.place(8 + (i % 2), 0.75, calm.jarHeight - 0.2 - i * 0.4);
    }
    settle(round, seconds: 6);
    expect(round.lives, lessThan(calm.startingLives));
    expect(round.mistakes, greaterThan(0));
    for (final Sweet s in round.sweets) {
      expect(s.y - s.radius, greaterThan(calm.dangerLine - 0.05));
    }
  });

  test('losing every life ends the round, a continue brings one back', () {
    final Round round = Round(config: calm)..begin();
    round.spillForTest();
    round.spillForTest();
    round.spillForTest();
    expect(round.isGameOver, isTrue);
    expect(round.continueOnce(), isTrue);
    expect(round.lives, 1);
    expect(round.isPlaying, isTrue);
    expect(round.continueOnce(), isFalse);
  });

  test('licorice never merges and dissolves after some merges', () {
    final Round round = Round(config: calm)..begin();
    round.place(0, 0.1, calm.jarHeight - 0.1, kind: ObjectKind.bomb);
    round.place(0, 0.1, calm.jarHeight - 0.3, kind: ObjectKind.bomb);
    settle(round, seconds: 1);
    expect(round.sweets.where((Sweet s) => s.isLicorice), hasLength(2));
    for (var i = 0; i < calm.licoriceLife; i++) {
      final double r = sweetTiers[0].radius;
      final Sweet a = round.place(0, 0.8 - r * 0.8, calm.jarHeight - r);
      final Sweet b = round.place(0, 0.8 + r * 0.8, calm.jarHeight - r);
      settle(round, seconds: 0.1);
      round.sweets.removeWhere((Sweet s) => s.tier == 1 || s == a || s == b);
    }
    expect(round.sweets.where((Sweet s) => s.isLicorice), isEmpty);
    expect(round.bombsDodged, 2);
  });

  test('a frozen sweet does not merge until a merge next to it', () {
    final Round round = Round(config: calm)..begin();
    final double r = sweetTiers[1].radius;
    final double y = calm.jarHeight - r;
    round.place(1, 0.3, y, kind: ObjectKind.chameleon);
    round.place(1, 0.3 + r * 2, y);
    settle(round, seconds: 0.5);
    expect(round.objectsSorted, 0);
    final double r0 = sweetTiers[0].radius;
    round.place(0, 0.3 - r - r0, y - r);
    round.place(0, 0.3 - r - r0, y - r - r0 * 1.5);
    settle(round, seconds: 1.5);
    expect(round.sweets.where((Sweet s) => s.isFrozen), isEmpty);
    expect(round.objectsSorted, greaterThanOrEqualTo(2));
  });

  test('a rainbow sweet upgrades what it touches', () {
    final Round round = Round(config: calm)..begin();
    final double r = sweetTiers[4].radius;
    round.place(4, 0.5, calm.jarHeight - r);
    round.place(0, 0.5, calm.jarHeight - r * 2 - 0.05, kind: ObjectKind.wild);
    settle(round, seconds: 1);
    expect(round.sweets.single.tier, 5);
  });

  test('two mega cakes vanish with a big bonus', () {
    final Round round = Round(config: calm)..begin();
    final double r = sweetTiers[maxTier].radius;
    round.place(maxTier, r, calm.jarHeight - r);
    round.place(maxTier, r * 2.8, calm.jarHeight - r);
    settle(round, seconds: 0.5);
    expect(round.sweets, isEmpty);
    expect(round.score, greaterThanOrEqualTo(calm.megaBonus));
  });

  test('novelties arrive one at a time and the hurry timer drops for you', () {
    final Round round = Round(random: Random(3))..begin();
    final List<Novelty> seen = <Novelty>[];
    var lastSerial = 0;
    double lastAt = -100;
    while (round.elapsed < 300 && !round.isGameOver) {
      round.tick(1 / 30);
      if (round.unlockSerial != lastSerial) {
        lastSerial = round.unlockSerial;
        seen.add(round.lastNovelty!);
        expect(
          round.elapsed - lastAt,
          greaterThanOrEqualTo(round.config.noveltyGap - 0.05),
        );
        lastAt = round.elapsed;
      }
      // Keep the jar from spilling: empty it now and then.
      if (round.sweets.length > 8) {
        round.sweets.clear();
      }
    }
    expect(seen.first, Novelty.bigger);
    expect(seen, contains(Novelty.hurry));
    // Nobody pressed anything, yet sweets dropped once the timer was on.
    expect(round.drops, greaterThan(0));
  });

  test('a known novelty arrives without a banner', () {
    final Round round = Round(knownNovelties: <String>{'bigger'})..begin();
    while (round.unlockSerial == 0) {
      round.tick(1 / 30);
    }
    expect(round.lastNovelty, Novelty.bigger);
    expect(round.lastUnlockAnnounced, isFalse);
  });
}
