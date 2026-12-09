import 'package:material_ui/material_ui.dart';

import 'package:sugarloop/shell/sugar_colors.dart';

/// Night theme with chunky, rounded type.
ThemeData sugarTheme({String? fontFamily}) {
  final ColorScheme scheme =
      ColorScheme.fromSeed(
        seedColor: SugarColors.sun,
        brightness: Brightness.dark,
      ).copyWith(
        primary: SugarColors.sun,
        onPrimary: SugarColors.ink,
        secondary: SugarColors.mint,
        surface: SugarColors.ink,
        onSurface: SugarColors.cream,
      );

  return ThemeData(
    colorScheme: scheme,
    fontFamily: fontFamily,
    scaffoldBackgroundColor: SugarColors.ink,
    splashColor: const Color(0x1FFFF6F0),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: SugarColors.sun,
      selectionColor: Color(0x66FF8CC6),
      selectionHandleColor: SugarColors.sun,
    ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: SugarColors.sun,
      thumbColor: SugarColors.sun,
      inactiveTrackColor: SugarColors.surfaceHigh,
      trackHeight: 8,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (Set<WidgetState> states) => states.contains(WidgetState.selected)
            ? SugarColors.ink
            : SugarColors.mist,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (Set<WidgetState> states) => states.contains(WidgetState.selected)
            ? SugarColors.sun
            : SugarColors.surfaceHigh,
      ),
    ),
    // Dialogs, toasts, text actions and tabs match the night cards instead of
    // the stock Material look.
    dialogTheme: DialogThemeData(
      backgroundColor: SugarColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26),
        side: const BorderSide(color: SugarColors.stroke, width: 1.5),
      ),
      titleTextStyle: TextStyle(
        fontFamily: fontFamily,
        color: SugarColors.cream,
        fontSize: 22,
        fontWeight: FontWeight.w900,
      ),
      contentTextStyle: TextStyle(
        fontFamily: fontFamily,
        color: SugarColors.mist,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.4,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      backgroundColor: SugarColors.surfaceHigh,
      insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: SugarColors.stroke, width: 1.5),
      ),
      contentTextStyle: TextStyle(
        fontFamily: fontFamily,
        color: SugarColors.cream,
        fontSize: 15,
        fontWeight: FontWeight.w800,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: SugarColors.sun,
        minimumSize: const Size(48, 48),
      ),
    ),
    tabBarTheme: TabBarThemeData(
      indicatorColor: SugarColors.sun,
      indicatorSize: TabBarIndicatorSize.label,
      labelColor: SugarColors.cream,
      unselectedLabelColor: SugarColors.mist,
      dividerColor: Colors.transparent,
      overlayColor: WidgetStateProperty.all(const Color(0x14FFF6F0)),
      labelStyle: TextStyle(
        fontFamily: fontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w900,
      ),
      unselectedLabelStyle: TextStyle(
        fontFamily: fontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w800,
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: SugarColors.sun,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: SugarColors.sun,
        foregroundColor: SugarColors.ink,
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
      ),
    ),
  );
}
