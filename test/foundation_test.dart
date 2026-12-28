import 'package:flutter_test/flutter_test.dart';
import 'package:sugarloop/core/product_info.dart';
import 'package:sugarloop/core/release_flags.dart';
import 'package:sugarloop/core/route_names.dart';
import 'package:sugarloop/rules/round_config.dart';

void main() {
  test('product identity matches the specification', () {
    expect(ProductInfo.name, 'SUGARLOOP');
    expect(ProductInfo.tagline, 'Merge the sweets. One more drop.');
    expect(ProductInfo.saveVersion, 4);
    expect(ProductInfo.companyName, 'Sugarloop');
    expect(ProductInfo.applicationId, 'com.sugarloopapp.game');
  });

  test('ads and real money are on', () {
    expect(ReleaseFlags.ads, isTrue);
    expect(
      ReleaseFlags.realMoney,
      isTrue,
      reason: 'The shop hides store products until the store prices them.',
    );
  });

  test('reference layout is a portrait 1080 by 1920 frame', () {
    expect(ProductInfo.referenceWidth, 1080);
    expect(ProductInfo.referenceHeight, 1920);
    expect(
      ProductInfo.referenceHeight,
      greaterThan(ProductInfo.referenceWidth),
    );
    expect(ProductInfo.targetFrameRate, 60);
  });

  test('route names cover bootstrap, main menu, and gameplay', () {
    expect(RouteNames.bootstrap, '/');
    expect(RouteNames.mainMenu, '/menu');
    expect(RouteNames.gameplay, '/play');
    expect(<String>{
      RouteNames.bootstrap,
      RouteNames.mainMenu,
      RouteNames.gameplay,
    }, hasLength(3));
  });

  test('a round starts with 3 lives and eleven sweets to merge', () {
    const RoundConfig config = RoundConfig();
    expect(config.startingLives, 3);
    expect(sweetTiers, hasLength(maxTier + 1));
    expect(config.dangerLine, lessThan(config.jarHeight));
  });
}
