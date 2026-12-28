# Sugarloop

Merge the sweets. One more drop.

Sugarloop is a portrait casual merge puzzle for iOS and Android, built with Flutter and Flame. Drag to aim, let go, and the sweet falls into a jar. Two equal sweets merge into the next one up (gumdrop, candy, gumball, lollipop, bonbon, donut, cupcake, macaron, cake, mega cake). A sweet that stays over the line for too long spills the jar and costs a life.

It shares the style and the product decisions of Tangle: difficulties arrive one at a time (bigger sweets in the hand, coins, hurry clock, rainbow, licorice, bigger still, frozen sweets, jar shake), adaptive pace, combos and chains with a sugar rush, a daily run, daily and weekly missions, a 7-day streak, achievements and titles, a high-priced shop with lots of variety, weekly leagues and rankings (Firebase), AdMob ads, in-app purchases and a splash that asks for permissions.

## Layout

- `lib/rules/` pure Dart rules: `round.dart` (jar physics, merges, novelties), `round_config.dart` (tiers, timings, scoring)
- `lib/game/` Flame playfield (`sugar_playfield.dart`) and sweet art (`candy_art.dart`)
- `lib/shell/` screens, strings (es/en), splash
- `lib/progression/`, `lib/services/`, `lib/online/` meta systems, ads, purchases, leagues
- `backend/` Firebase functions and rules for leagues and rankings

## Before release

Ids: bundle/application id `com.sugarloopapp.game`; product ids `com.sugarloopapp.game.<id>` (see `lib/services/catalog.dart`). Firebase keys in `lib/core/firebase_config.dart` are empty, so online and analytics stay off until a Firebase project exists. Ads use Google test ids until real units go in `lib/core/ad_config.dart` and the app ids in `Info.plist` / `AndroidManifest.xml`. The setup guides in `docs/` still apply step by step. The privacy/support URLs in `fastlane/metadata` and `docs/` must point to a site you host.

The version is `1.0.0` (`1.0.0+1` in `pubspec.yaml`).

## Install Flutter

Use a current stable Flutter SDK. This foundation was built with **Flutter 3.50.1** (Dart 3.14.0, stable channel). The `pubspec.yaml` SDK constraint is `^3.14.0`.

1. Install Flutter for your OS from [https://docs.flutter.dev/get-started/install](https://docs.flutter.dev/get-started/install). Do not commit the SDK into this repository.
2. Confirm the toolchain:

```bash
flutter --version
flutter doctor
```

3. From the repository root:

```bash
flutter pub get
```

Flame resolves from pub. The lockfile pins Flame **1.38.2**. `material_ui` is the Material library the Flutter 3.50 template uses. `package:flutter/material.dart` is deprecated in that SDK. `flutter_lints` is a dev dependency so `flutter analyze` has a rule set. `path_provider` locates the save file. `audioplayers` plays the original tones in `assets/audio`. `flutter_launcher_icons` is a dev dependency that writes the iOS and Android icons from `assets/branding/app_icon.png`. Ads use `google_mobile_ads` and App Tracking Transparency. Purchases use `in_app_purchase`. Online leagues, analytics, sign-in and push use Firebase, and stay off until `lib/core/firebase_config.dart` has keys.

## Run

Connect a phone or start an emulator, then:

```bash
flutter run
```

The app is portrait only. The iOS target is iPhone and iPad (portrait, full screen). Android `applicationId` and the iOS bundle id are `com.sugarloopapp.game`. The company name is Sugarloop. The version is `1.0.0` (`1.0.0+1` in `pubspec.yaml`).

Desktop, web, and a checked-in Flutter SDK are out of scope. Generate those platforms later only if a decision says so.

## Test

```bash
flutter analyze
flutter test
```

Both must pass before a change is treated as done. The environment that landed this foundation ran both clean on Flutter 3.50.1, and also built `flutter build apk --debug` with Android SDK 36. The APK is not committed.

## Manual test

1. `flutter run`. The splash plays (sweets orbit the word) and asks for permissions on first launch.
2. **Play** starts the tutorial: drag to aim, let go to drop, and merge two equal sweets.
3. Keep playing: a new novelty arrives every so often, one at a time, with a banner the first time.
4. Fill the jar over the dashed line for a moment: it spills and a life is lost. Three spills end the round, with an optional "one more life" ad.
5. Results, missions, achievements, the shop, leagues and settings work as in Tangle.
