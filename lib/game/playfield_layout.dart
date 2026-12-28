import 'dart:math' as math;
import 'dart:ui' show Offset, Rect;

/// Where the jar sits inside the playfield, in pixels.
///
/// The jar is 1 unit wide and [jarHeight] units tall. A band above it holds
/// the next sweet and the hurry bar. The jar is as big as fits, centered.
class PlayfieldLayout {
  PlayfieldLayout(double rawWidth, double rawHeight, {this.jarHeight = 1.45})
    : width = rawWidth.isFinite && rawWidth > 0 ? rawWidth : 1,
      height = rawHeight.isFinite && rawHeight > 0 ? rawHeight : 1 {
    const double topBand = 0.16;
    // Room at the top for the notices and banners of the gameplay screen,
    // so they never cover the hand or the top of the jar.
    const double noticeBand = 96;
    final double byWidth = width * 0.9;
    final double byHeight = (height - 14 - noticeBand) / (jarHeight + topBand);
    unit = math.max(1, math.min(byWidth, byHeight));
    jarLeft = (width - unit) / 2;
    jarTop = height - 14 - unit * jarHeight;
  }

  final double width;
  final double height;
  final double jarHeight;

  /// Pixels per jar unit.
  late final double unit;
  late final double jarLeft;
  late final double jarTop;

  double get jarRight => jarLeft + unit;
  double get jarBottom => jarTop + unit * jarHeight;
  Rect get jarRect => Rect.fromLTRB(jarLeft, jarTop, jarRight, jarBottom);

  /// Screen point of a jar position.
  Offset toScreen(double x, double y) =>
      Offset(jarLeft + x * unit, jarTop + y * unit);

  /// Jar x of a screen x. Not clamped.
  double toJarX(double screenX) => (screenX - jarLeft) / unit;
}
