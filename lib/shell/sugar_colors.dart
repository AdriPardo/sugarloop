import 'package:flutter/painting.dart';

/// Shell palette: dark chocolate, warm cream type, a bubblegum pink primary,
/// and the five sorting colors for decoration.
abstract final class SugarColors {
  static const Color ink = Color(0xFF2E1A1F);
  static const Color inkDeep = Color(0xFF170C10);
  static const Color surface = Color(0xFF4A2A33);
  static const Color surfaceHigh = Color(0xFF633945);
  static const Color stroke = Color(0x33FFFFFF);
  static const Color cream = Color(0xFFFFF6F0);
  static const Color mist = Color(0xFFF0C8D6);
  static const Color coral = Color(0xFFFF5C7A);
  static const Color sun = Color(0xFFFF8CC6);
  static const Color sunDeep = Color(0xFFE04F95);
  static const Color mint = Color(0xFF35E0A1);
  static const Color mintDeep = Color(0xFF15A86F);
  static const Color sky = Color(0xFF4D9BFF);
  static const Color skyDeep = Color(0xFF2563D9);
  static const Color grape = Color(0xFFB06CFF);
  static const Color gold = Color(0xFFFFD54A);

  static const List<Color> sorting = <Color>[
    Color(0xFFFF4D5E),
    Color(0xFF3D8BFF),
    Color(0xFFFFC83D),
    Color(0xFF2ED47A),
    Color(0xFFB06CFF),
  ];
}
