import 'package:material_ui/material_ui.dart';

import 'package:sugarloop/shell/strings.dart';
import 'package:sugarloop/shell/sugar_colors.dart';
import 'package:sugarloop/shell/sugar_scope.dart';
import 'package:sugarloop/shell/sugar_widgets.dart';

/// A titled screen with a round back control, the coin count, and the night
/// background.
class SugarPage extends StatelessWidget {
  const SugarPage({
    required this.title,
    required this.child,
    this.showCoins = true,
    super.key,
  });

  final String title;
  final Widget child;
  final bool showCoins;

  @override
  Widget build(BuildContext context) {
    final services = SugarScope.watch(context);
    return Scaffold(
      backgroundColor: SugarColors.inkDeep,
      body: NightBackground(
        shapes: 5,
        child: SafeArea(
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 16, 4),
                child: Row(
                  children: <Widget>[
                    RoundIconButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: Strings.of(context).back,
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: SugarColors.cream,
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    if (showCoins && services != null)
                      CoinPill(coins: services.progress.save.coins),
                  ],
                ),
              ),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}
