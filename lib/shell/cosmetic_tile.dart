import 'package:material_ui/material_ui.dart';

import 'package:sugarloop/game/candy_art.dart';
import 'package:sugarloop/game/presentation.dart';
import 'package:sugarloop/progression/cosmetics.dart';
import 'package:sugarloop/rules/object_color.dart';
import 'package:sugarloop/shell/strings.dart';
import 'package:sugarloop/shell/sugar_colors.dart';
import 'package:sugarloop/shell/sugar_widgets.dart';

/// Small preview of a cosmetic: theme colors, an object shape, a bin, or a
/// belt pattern.
class CosmeticPreview extends StatelessWidget {
  const CosmeticPreview({required this.cosmetic, super.key});

  final Cosmetic cosmetic;

  @override
  Widget build(BuildContext context) {
    switch (cosmetic.slot) {
      case CosmeticSlot.theme:
        final ThemeColors? colors = themeColors[cosmetic.id];
        if (colors == null) {
          return const SizedBox(width: 48, height: 48);
        }
        return Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: SugarColors.cream, width: 2),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[colors.background, colors.backgroundBottom],
            ),
          ),
          alignment: Alignment.center,
          child: Container(
            width: 18,
            height: 36,
            decoration: BoxDecoration(
              color: colors.belt,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: colors.rail, width: 2),
            ),
            alignment: Alignment.center,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: SugarColors.sorting[0],
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
      case CosmeticSlot.objectSkin:
        return SizedBox(
          width: 48,
          height: 48,
          child: CustomPaint(painter: _ShapePainter(cosmetic.id)),
        );
      case CosmeticSlot.container:
        return Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: SugarColors.sorting[1],
            borderRadius: BorderRadius.circular(12),
            border: cosmetic.id == CosmeticIds.containerSlim
                ? Border.all(color: SugarColors.cream, width: 3)
                : null,
          ),
        );
      case CosmeticSlot.title:
        return Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: SugarColors.surfaceHigh,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: SugarColors.sun, width: 2),
          ),
          child: Icon(
            cosmetic.coinPrice != null
                ? Icons.workspace_premium_rounded
                : cosmetic.achievementId != null
                ? Icons.emoji_events_rounded
                : Icons.military_tech_rounded,
            color: SugarColors.sun,
          ),
        );
      case CosmeticSlot.background:
        return Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: SugarColors.surfaceHigh,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(switch (cosmetic.id) {
            CosmeticIds.backgroundDots => Icons.more_vert_rounded,
            CosmeticIds.backgroundStripe => Icons.view_week_rounded,
            _ => Icons.crop_portrait_rounded,
          }, color: SugarColors.mist),
        );
    }
  }
}

class _ShapePainter extends CustomPainter {
  _ShapePainter(this.id);

  final String id;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    SweetArt.draw(
      canvas,
      rect.center,
      rect.shortestSide * 0.36,
      3,
      ObjectKind.normal,
      finish: objectShapeForSkin(id),
    );
  }

  @override
  bool shouldRepaint(_ShapePainter oldDelegate) => oldDelegate.id != id;
}

/// One cosmetic row with its preview, name, detail, and action.
class CosmeticTile extends StatelessWidget {
  const CosmeticTile({
    required this.cosmetic,
    required this.action,
    this.highlight = false,
    this.onTap,
    this.detail,
    super.key,
  });

  /// Replaces the cosmetic's own detail line, e.g. with how to unlock it.
  final String? detail;

  final Cosmetic cosmetic;
  final Widget action;
  final bool highlight;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Strings s = Strings.of(context);
    return SugarCard(
      padding: const EdgeInsets.all(12),
      border: highlight ? SugarColors.sun : null,
      onTap: onTap,
      child: Row(
        children: <Widget>[
          CosmeticPreview(cosmetic: cosmetic),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  s.cosmeticName(cosmetic),
                  style: const TextStyle(
                    color: SugarColors.cream,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  detail ?? s.cosmeticDetail(cosmetic),
                  style: const TextStyle(
                    color: SugarColors.mist,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          action,
        ],
      ),
    );
  }
}

String slotTitle(Strings s, CosmeticSlot slot) {
  return switch (slot) {
    CosmeticSlot.theme => s.themes,
    CosmeticSlot.objectSkin => s.skins,
    CosmeticSlot.container => s.containers,
    CosmeticSlot.background => s.backgrounds,
    CosmeticSlot.title => s.titles,
  };
}
