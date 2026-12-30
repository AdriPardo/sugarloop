import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sugarloop/game/playfield_layout.dart';
import 'package:sugarloop/game/sugar_playfield.dart';
import 'package:sugarloop/rules/round.dart';

/// Real finger gestures on the playfield, as on a phone.
void main() {
  late Round round;
  late SugarPlayfield game;

  Future<void> frames(WidgetTester tester, int count) async {
    for (var i = 0; i < count; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  Future<PlayfieldLayout> setUpField(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    round = Round()..begin();
    game = SugarPlayfield(round: round);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PlayfieldTouch(
            game: game,
            child: GameWidget<SugarPlayfield>(game: game),
          ),
        ),
      ),
    );
    await frames(tester, 3);
    return game.layout;
  }

  Future<void> drag(
    WidgetTester tester,
    PlayfieldLayout l,
    double from,
    double to,
  ) async {
    final TestGesture g = await tester.startGesture(
      Offset(l.jarLeft + l.unit * from, 400),
    );
    await frames(tester, 1);
    const int steps = 12;
    for (var i = 1; i <= steps; i++) {
      await g.moveBy(Offset(l.unit * (to - from) / steps, 0));
      await frames(tester, 1);
      expect(
        round.aim,
        closeTo(from + (to - from) * i / steps, 0.01),
        reason: 'the hand follows the finger',
      );
    }
    await g.up();
    await frames(tester, 1);
  }

  testWidgets('dragging moves the hand and lifting drops it', (
    WidgetTester tester,
  ) async {
    final PlayfieldLayout l = await setUpField(tester);
    await drag(tester, l, 0.2, 0.75);
    expect(round.drops, 1);
    expect(round.sweets.last.x, closeTo(0.75, 0.01));
  });

  testWidgets('every drag works, also right after a drop', (
    WidgetTester tester,
  ) async {
    final PlayfieldLayout l = await setUpField(tester);
    await drag(tester, l, 0.3, 0.6);
    // Straight away, still cooling down: the release is kept, not lost.
    await drag(tester, l, 0.6, 0.35);
    expect(round.drops, 1);
    await frames(tester, 40);
    expect(round.drops, 2);
    expect(round.sweets.last.x, closeTo(0.35, 0.02));
    await frames(tester, 40);
    await drag(tester, l, 0.5, 0.65);
    expect(round.drops, 3);
  });

  testWidgets('a tap drops where it lands', (WidgetTester tester) async {
    final PlayfieldLayout l = await setUpField(tester);
    await tester.tapAt(Offset(l.jarLeft + l.unit * 0.4, 400));
    await frames(tester, 1);
    expect(round.drops, 1);
    expect(round.sweets.last.x, closeTo(0.4, 0.01));
  });

  testWidgets('a pending drop does not carry into a new round', (
    WidgetTester tester,
  ) async {
    final PlayfieldLayout l = await setUpField(tester);
    await drag(tester, l, 0.3, 0.6);
    // Lift during cooldown: the drop is kept for this round.
    await drag(tester, l, 0.6, 0.35);
    expect(round.drops, 1);
    game.restart();
    await frames(tester, 40);
    expect(round.drops, 0);
    expect(round.sweets, isEmpty);
  });

  testWidgets('a pending drop does not fire after game over or continue', (
    WidgetTester tester,
  ) async {
    final PlayfieldLayout l = await setUpField(tester);
    await drag(tester, l, 0.3, 0.6);
    await drag(tester, l, 0.6, 0.35);
    expect(round.drops, 1);
    round.endNow();
    await frames(tester, 40);
    expect(round.drops, 1);
    expect(round.continueOnce(), isTrue);
    // Continue starts with a 0.6 s cooldown; a leftover pending drop
    // would fire as soon as that ends.
    await frames(tester, 50);
    expect(round.drops, 1);
  });
}
