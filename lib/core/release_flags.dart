import 'package:sugarloop/core/ad_config.dart';

/// Switches for a store build. Change a value here to bring a feature back.
///
/// [ads] covers AdMob: rewarded buttons on the results screen, interstitials
/// between rounds, and the ads privacy entry in settings. Ads only run on
/// Android and iOS, and only after the consent flow (UMP, then ATT on iOS).
///
/// [realMoney] shows the real-money shop (coin packs, bundles, remove-ads)
/// and "Restore purchases". Products appear only once the App Store or
/// Google Play returns a price for them, so a build without products set up
/// in the stores shows nothing. Remove-ads is listed only while [ads] is on.
///
/// The products still have to be created in App Store Connect and Google
/// Play (docs/in-app-purchases.md); until then the paid section stays hidden.
abstract final class ReleaseFlags {
  /// Ads show only when they are switched on and, in release builds, the
  /// real AdMob units exist. A store build never falls back to test ads.
  static bool get ads => _ads && AdConfig.ready;

  static const bool _ads = true;

  static bool get realMoney => _realMoney;

  static const bool _realMoney = true;
}
