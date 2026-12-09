import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, DefaultCupertinoLocalizations;
import 'package:material_ui/material_ui.dart';

import 'package:sugarloop/notifications/reminder_plan.dart';
import 'package:sugarloop/online/online_models.dart';
import 'package:sugarloop/progression/achievements.dart';
import 'package:sugarloop/progression/challenges.dart';
import 'package:sugarloop/progression/cosmetics.dart';
import 'package:sugarloop/progression/missions.dart';
import 'package:sugarloop/rules/object_color.dart';
import 'package:sugarloop/rules/round_config.dart';

/// Every player-facing string, in Spanish and English.
///
/// The device language picks the set. Anything that is not Spanish uses
/// English. Keep the two lists in step: each getter has both.
class Strings implements ReminderCopy {
  const Strings._(this.es);

  static const Strings english = Strings._(false);
  static const Strings spanish = Strings._(true);

  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  static Strings of(BuildContext context) {
    final Locale? locale = Localizations.maybeLocaleOf(context);
    return forLocale(locale);
  }

  static Strings forLocale(Locale? locale) {
    return locale?.languageCode == 'es' ? spanish : english;
  }

  final bool es;

  String _t(String english, String spanish) => es ? spanish : english;

  // General.
  String get tagline => _t(
    'Merge the sweets. One more drop.',
    'Fusiona los dulces. Uno más y lo dejo.',
  );
  String get back => _t('Back', 'Atrás');
  String get letsGo => _t("Let's go", '¡A jugar!');
  String get loading => _t('Loading', 'Cargando');
  String get play => _t('Play', 'Jugar');
  String get playAgain => _t('Play again', 'Otra vez');
  String get menu => _t('Menu', 'Menú');
  String get resume => _t('Resume', 'Seguir');
  String get pause => _t('Pause', 'Pausa');
  String get paused => _t('Paused', 'Pausa');
  String get beltFrozen => _t('The jar is waiting.', 'El tarro te espera.');
  String get quitWarning => _t(
    'Leaving ends this round. Your coins and progress are saved.',
    'Si sales, la ronda termina. Tus monedas y tu progreso se guardan.',
  );
  String get settings => _t('Settings', 'Ajustes');
  String get shop => _t('Shop', 'Tienda');
  String notEnoughCoins(int missing) => _t(
    missing == 1 ? 'You need 1 more coin' : 'You need $missing more coins',
    missing == 1 ? 'Te falta 1 moneda' : 'Te faltan $missing monedas',
  );
  String get collection => _t('Looks', 'Estilos');
  String get challenges => _t('Challenges', 'Retos');
  String get missions => _t('Missions', 'Misiones');
  String get score => _t('Score', 'Puntos');
  String best(int value) => _t('Best $value', 'Récord $value');
  String get lives => _t('Lives', 'Vidas');
  String combo(int value) => _t('Combo $value', 'Combo $value');
  String levelLabel(int level) => _t('Level $level', 'Nivel $level');
  String xpLabel(int into, int need) =>
      _t('XP $into / $need', 'XP $into / $need');

  // Main menu.
  String get dailyReward => _t('Daily reward', 'Premio diario');
  String get claim => _t('Claim', 'Recoger');
  String get dailyClaimed =>
      _t('Daily reward claimed', 'Premio de hoy recogido');
  String day(int value) => _t('Day $value', 'Día $value');
  String streak(int days) => _t(
    days == 1 ? '1-day streak' : '$days-day streak',
    days == 1 ? 'Racha de 1 día' : 'Racha de $days días',
  );
  String get comeBackTomorrow => _t(
    'Come back tomorrow to keep your streak.',
    'Vuelve mañana para no perder la racha.',
  );
  String get boostersOnDay7 =>
      _t('Day 7 also gives boosters.', 'El día 7 también da potenciadores.');
  String missionsReady(int count) => _t(
    count == 1 ? '1 mission ready to claim' : '$count missions ready to claim',
    count == 1
        ? '1 misión lista para recoger'
        : '$count misiones listas para recoger',
  );
  String missionsLeft(int done, int total) =>
      _t('$done of $total done today', '$done de $total completadas hoy');
  String get dailyRun => _t('Daily run', 'Reto del día');
  String get dailyRunHint => _t(
    'Same sweets for everyone today.',
    'Los mismos dulces para todos hoy.',
  );
  String dailyRunBest(int value) =>
      _t('Today’s best: $value', 'Tu mejor hoy: $value');

  // Gameplay.
  String get secondChance => _t('Extra life', 'Vida extra');
  String get slow => _t('Calm', 'Calma');
  String get tutorialTap => _t(
    'Drag to aim, let go to drop. Two equal sweets merge into a bigger one.',
    'Arrastra para apuntar y suelta. Dos dulces iguales se fusionan en uno más grande.',
  );
  String get tutorialPerfect => _t(
    'Tip: a merge that sets off another one is a CHAIN and scores much more.',
    'Truco: si una fusión provoca otra, es una CADENA y vale mucho más.',
  );
  String get gotIt => _t('Got it', 'Entendido');
  String get perfect => _t('CHAIN', 'CADENA');
  String get fever => _t('SUGAR RUSH!', '¡SUBIDÓN!');
  String get dodged => _t('DISSOLVED', 'DISUELTO');
  String get megaCake => _t('MEGA CAKE!', '¡MEGATARTA!');
  String get nextSweet => _t('NEXT', 'SIGUIENTE');
  String get coinPlus => _t('+1 coin', '+1 moneda');
  String get feverOn =>
      _t('Sugar rush: double points', 'Subidón: puntos dobles');
  String get slowOn => _t('Calm: no rush', 'Calma: sin prisa');
  String nextMultiplier(int combo, int target) =>
      _t('$combo/$target', '$combo/$target');

  String colorName(ObjectColor color) {
    return switch (color) {
      ObjectColor.red => _t('pink', 'rosas'),
      ObjectColor.blue => _t('red', 'rojos'),
      ObjectColor.yellow => _t('orange', 'naranjas'),
      ObjectColor.green => _t('blue', 'azules'),
      ObjectColor.purple => _t('green', 'verdes'),
    };
  }

  /// Plural, lowercase name of a sweet tier, for missions.
  String sweetPlural(int tier) {
    const List<String> en = <String>[
      'sprinkle beans',
      'gumdrops',
      'wrapped candies',
      'gumballs',
      'lollipops',
      'bonbons',
      'donuts',
      'cupcakes',
      'macarons',
      'cakes',
      'mega cakes',
    ];
    const List<String> sp = <String>[
      'grajeas',
      'gominolas',
      'caramelos',
      'chicles bola',
      'piruletas',
      'bombones',
      'dónuts',
      'magdalenas',
      'macarons',
      'tartas',
      'megatartas',
    ];
    final int i = tier.clamp(0, en.length - 1);
    return _t(en[i], sp[i]);
  }

  /// Name of a sweet tier, smallest first.
  String sweetName(int tier) {
    const List<String> en = <String>[
      'Sprinkle bean',
      'Gumdrop',
      'Wrapped candy',
      'Gumball',
      'Lollipop',
      'Bonbon',
      'Donut',
      'Cupcake',
      'Macaron',
      'Cake',
      'Mega cake',
    ];
    const List<String> sp = <String>[
      'Grajea',
      'Gominola',
      'Caramelo',
      'Chicle bola',
      'Piruleta',
      'Bombón',
      'Dónut',
      'Magdalena',
      'Macaron',
      'Tarta',
      'Megatarta',
    ];
    final int i = tier.clamp(0, en.length - 1);
    return _t(en[i], sp[i]);
  }

  String get swapCue => _t('SHAKE!', '¡TEMBLOR!');

  String noveltyHeadline(Novelty novelty) => switch (novelty) {
    Novelty.bigger ||
    Novelty.biggest => _t('BIGGER SWEETS!', '¡DULCES MÁS GRANDES!'),
    Novelty.hurry => _t('IN A HURRY!', '¡CON PRISA!'),
    Novelty.shake => _t('WATCH OUT!', '¡CUIDADO!'),
    _ => _t('NEW!', '¡NUEVO!'),
  };

  String noveltyTitle(Novelty novelty) => switch (novelty) {
    Novelty.bigger => _t('Gumballs in the hand', 'Chicles en la mano'),
    Novelty.biggest => _t('Lollipops in the hand', 'Piruletas en la mano'),
    Novelty.coin => _t('Coin sweets', 'Dulces con moneda'),
    Novelty.hurry => _t('Drop timer', 'Tiempo para soltar'),
    Novelty.wild => _t('Rainbow sweet', 'Dulce arcoíris'),
    Novelty.licorice => _t('Licorice', 'Regaliz'),
    Novelty.frozen => _t('Frozen sweets', 'Dulces congelados'),
    Novelty.shake => _t('The jar shakes', 'El tarro tiembla'),
  };

  String noveltyBody(Novelty novelty) => switch (novelty) {
    Novelty.bigger || Novelty.biggest => _t(
      'Bigger sweets can now come in your hand. Plan where they go.',
      'Ahora te pueden tocar dulces más grandes. Piensa dónde los dejas.',
    ),
    Novelty.coin => _t(
      'Merge a sweet with a coin to keep the coin.',
      'Fusiona un dulce con moneda y te la quedas.',
    ),
    Novelty.hurry => _t(
      'Wait too long and the sweet drops by itself. The bar shows the time.',
      'Si tardas mucho, el dulce cae solo. La barra marca el tiempo.',
    ),
    Novelty.wild => _t(
      'It turns the first sweet it touches into the next size.',
      'Convierte el primer dulce que toca en el siguiente tamaño.',
    ),
    Novelty.licorice => _t(
      'It never merges. It dissolves after a few merges in the jar.',
      'No se fusiona nunca. Se disuelve tras unas fusiones en el tarro.',
    ),
    Novelty.frozen => _t(
      'Frozen sweets cannot merge. Merge something next to them to thaw them.',
      'No se fusionan congelados. Haz una fusión a su lado para descongelarlos.',
    ),
    Novelty.shake => _t(
      'When the jar glows red, it is about to shake. Everything moves!',
      'Cuando el tarro brilla en rojo, va a temblar. ¡Todo se mueve!',
    ),
  };

  // Results.
  String get gameOver => _t('Round over', 'Fin de la ronda');
  String livesLost({
    required int missed,
    required int wrong,
    required int bombs,
  }) {
    final int n = missed + wrong + bombs;
    return _t(
      n == 1 ? 'The jar spilled once' : 'The jar spilled $n times',
      n == 1 ? 'El tarro se desbordó 1 vez' : 'El tarro se desbordó $n veces',
    );
  }

  String get newBest => _t('NEW BEST!', '¡NUEVO RÉCORD!');
  String toBest(int points) => _t(
    'Only $points points from your best!',
    '¡Te faltaron $points puntos para tu récord!',
  );
  String get coinsEarned => _t('Coins', 'Monedas');
  String get xpEarned => _t('XP', 'XP');
  String levelUp(int level) => _t('Level $level!', '¡Nivel $level!');
  String get challengeDone => _t('Challenge complete', 'Reto completado');
  String get nextChallenge => _t('Next challenge', 'Siguiente reto');
  String get missionDone => _t('Mission complete', 'Misión completada');
  String get unlockedLook =>
      _t('New look unlocked', 'Nuevo aspecto desbloqueado');
  String get boostersAdded => _t('Boosters added', 'Potenciadores añadidos');
  String get continueLabel => _t('Continue', 'Continuar');
  String get doubleCoins =>
      _t('Double coins · watch ad', 'Doblar monedas · ver anuncio');

  // Ads.
  String get continueOfferTitle => _t('One more life?', '¿Una vida más?');
  String continueOfferBody(int score) => _t(
    'Watch a short video and keep going from $score points.',
    'Mira un vídeo corto y sigue desde $score puntos.',
  );
  String get continueWithAd =>
      _t('Continue · watch ad', 'Continuar · ver anuncio');
  String get adPrivacy => _t('Ad privacy', 'Privacidad de anuncios');
  String get adPrivacyBody => _t(
    'Change how ads may use your data.',
    'Cambia cómo pueden usar tus datos los anuncios.',
  );
  String get noThanks => _t('No, thanks', 'No, gracias');

  // Shop and collection.
  String get shopNote => _t(
    'Looks only. Nothing here changes score, speed, or lives.',
    'Solo aspecto. Nada cambia la puntuación, la velocidad ni las vidas.',
  );
  String buy(int price) => _t('Buy $price', 'Comprar $price');
  String get owned => _t('Owned', 'Tuyo');
  String get equip => _t('Use', 'Usar');
  String get selected => _t('Selected', 'En uso');
  String unlockAtLevel(int level) => _t('Level $level', 'Nivel $level');
  String get boosters => _t('Boosters', 'Potenciadores');
  String get themes => _t('Themes', 'Temas');
  String get skins => _t('Sweet skins', 'Dulces');
  String get containers => _t('Jars', 'Tarros');
  String get backgrounds => _t('Jar patterns', 'Fondos del tarro');
  String youHave(int count) => _t('You have $count', 'Tienes $count');
  String get secondChanceDetail => _t(
    'Restores one life, once per round.',
    'Recupera una vida, una vez por ronda.',
  );
  String get slowDetail => _t(
    'No drop timer and no shakes for 10 seconds.',
    'Sin prisa ni temblores durante 10 segundos.',
  );
  String get store => _t('Store', 'Tienda de pago');
  String get storeOffers => _t('Special offers', 'Ofertas especiales');
  String get storeCoins => _t('Coin packs', 'Packs de monedas');
  String get removeAdsTitle => _t('Remove ads', 'Quitar anuncios');
  String get removeAdsDetail => _t(
    'No more ads between rounds. Bonus videos stay optional.',
    'Sin anuncios entre rondas. Los vídeos con premio siguen siendo opcionales.',
  );
  String get starterPackTitle => _t('Starter pack', 'Pack de inicio');
  String get boosterCrateTitle => _t('Booster crate', 'Caja de potenciadores');
  String get onceOnly => _t('Only once', 'Solo una vez');
  String coinsAmount(int coins) => _t('$coins coins', '$coins monedas');
  String livesAmount(int count) =>
      _t('$count extra lives', '$count vidas extra');
  String slowAmount(int count) =>
      _t('$count slow-motions', '$count cámaras lentas');
  String bonusPercent(int percent) =>
      _t('+$percent% free', '+$percent% gratis');
  String get bestValue => _t('Best value', 'Más popular');
  String get purchaseBought =>
      _t('Purchase complete. Enjoy!', '¡Compra completada! A disfrutar.');
  String get purchasePending => _t(
    'Payment pending. You will get it as soon as it is approved.',
    'Pago pendiente. Lo recibirás en cuanto se apruebe.',
  );
  String get purchaseFailed => _t(
    'The purchase did not go through. You were not charged.',
    'La compra no se ha completado. No se te ha cobrado nada.',
  );
  String get purchasesRestored =>
      _t('Purchases restored', 'Compras restauradas');
  String get storeUnavailable => _t(
    'The store is not available right now.',
    'La tienda no está disponible ahora mismo.',
  );
  String get restorePurchases => _t('Restore purchases', 'Restaurar compras');
  String get adsRemovedNote =>
      _t('Ads removed. Thank you!', 'Anuncios quitados. ¡Gracias!');

  String cosmeticDetail(Cosmetic cosmetic) {
    if (!es) {
      return cosmetic.detail;
    }
    return switch (cosmetic.id) {
      CosmeticIds.themeInk => 'La fábrica de chocolate de siempre.',
      CosmeticIds.themeTide => 'Un campo fresco de arándano.',
      CosmeticIds.themeEmber => 'Un campo cálido de cereza.',
      CosmeticIds.themeNoir => 'Premio de nivel.',
      CosmeticIds.themeLagoon => 'Premio de nivel.',
      CosmeticIds.themeSolar => 'Premio de nivel.',
      CosmeticIds.themeCandy => 'Una nube de azúcar morada.',
      CosmeticIds.themeNeon => 'Turno de noche con raíles que brillan.',
      CosmeticIds.skinClassic => 'Dulces con brillo.',
      CosmeticIds.skinRound => 'Dulces rebozados en azúcar.',
      CosmeticIds.skinDiamond => 'Glaseado blanco que gotea.',
      CosmeticIds.skinHexagon => 'Medio bañados en chocolate.',
      CosmeticIds.skinStar => 'Llenos de virutas de colores.',
      CosmeticIds.containerClassic => 'Los tarros de siempre.',
      CosmeticIds.containerSlim => 'Borde fino. El área de toque no cambia.',
      CosmeticIds.backgroundInk => 'Un tarro tranquilo.',
      CosmeticIds.backgroundStripe =>
        'Rayas de bastón de caramelo en los lados.',
      CosmeticIds.backgroundDots => 'Un tarro lleno de virutas.',
      CosmeticIds.themeForest => 'Premio de nivel. Crema de té verde.',
      CosmeticIds.themeAurora => 'Premio de nivel. Luces de sorbete.',
      CosmeticIds.themeRoyal => 'Premio de nivel. Azul marino y oro.',
      CosmeticIds.themeSakura => 'Rosa de nata con fresa.',
      CosmeticIds.themeGlacier => 'Azul hielo con raíles escarchados.',
      CosmeticIds.themeVolcano => 'Fondo oscuro con borde picante.',
      CosmeticIds.themeGalaxy => 'Un tarro entre las estrellas.',
      CosmeticIds.themeMint => 'Menta fresca con raíles blancos.',
      CosmeticIds.themeSunset => 'Naranjada con burbujas.',
      CosmeticIds.themeOcean => 'Frambuesa azul intensa.',
      CosmeticIds.themeMidnight => 'Casi negro, con raíles plateados.',
      CosmeticIds.themeCyber => 'Rejilla magenta y raíles cian.',
      CosmeticIds.themeGold => 'Oro de miel. Para los más pacientes.',
      CosmeticIds.themeObsidian =>
        'Exclusivo. Glaseado negro con raíles violeta.',
      CosmeticIds.themePrism => 'Exclusivo. Raíles de arcoíris.',
      _ when cosmetic.slot == CosmeticSlot.title => unlockHint(cosmetic),
      _ => cosmetic.detail,
    };
  }

  // Achievements, titles, weekly missions, and the shop deal.
  String get achievements => _t('Achievements', 'Logros');
  String get roundChallenges => _t('Round challenges', 'Retos de ronda');
  String get achievementsSubtitle => _t(
    'Lifetime goals in five tiers. Higher tiers give titles.',
    'Metas de por vida en cinco niveles. Los niveles altos dan títulos.',
  );
  String get achievementReady => _t('Achievement reached', 'Logro conseguido');
  String get maxed => _t('Complete', 'Completo');
  String get titles => _t('Titles', 'Títulos');
  String get newTitle => _t('New title', 'Título nuevo');
  String get exclusiveReward => _t('Exclusive look', 'Estilo exclusivo');
  String get locked => _t('Locked', 'Bloqueado');
  String get weeklyMissions => _t('This week', 'Esta semana');
  String get dailyMissions => _t('Today', 'Hoy');
  String weekDaysLeft(int days) => _t(
    days == 1 ? 'Last day' : '$days days left',
    days == 1 ? 'Último día' : 'Quedan $days días',
  );
  String get weeklyDone =>
      _t('Weekly mission complete', 'Misión semanal completada');
  String get dailyDeal => _t('Deal of the day', 'Oferta del día');
  String get dealGone => _t(
    'Deal bought. A new one tomorrow.',
    'Oferta comprada. Mañana hay otra.',
  );
  String dealOff(int percent) => _t('-$percent%', '-$percent %');
  String packOf(int count) => _t('Pack of $count', 'Pack de $count');
  String get premiumThemes => _t('Premium themes', 'Temas premium');

  String achievementName(AchievementDefinition a) {
    return switch (a.id) {
      'sorted' => _t('Sweet maker', 'Máquina de dulces'),
      'perfects' => _t('Chain reaction', 'Reacción en cadena'),
      'fevers' => _t('Sugar high', 'Subidón de azúcar'),
      'bombs' => _t('Licorice melter', 'Derrite-regaliz'),
      'rounds' => _t('Veteran', 'Veterano'),
      'missions' => _t('Mission control', 'Control de misiones'),
      'daily_runs' => _t('Daily regular', 'Fiel al reto'),
      'streak' => _t('Loyal', 'Incondicional'),
      'looks' => _t('Collector', 'Coleccionista'),
      'score' => _t('High scorer', 'Récord tras récord'),
      'combo' => _t('Combo master', 'Maestro del combo'),
      'coins' => _t('Saver', 'Ahorrador'),
      _ => a.id,
    };
  }

  String achievementGoal(AchievementDefinition a, int n) {
    return switch (a.stat) {
      LifetimeStat.sorted => _t('Merge $n sweets', 'Fusiona $n dulces'),
      LifetimeStat.perfects => _t('Make $n chains', 'Haz $n cadenas'),
      LifetimeStat.fevers => _t(
        'Start $n sugar rushes',
        'Consigue $n subidones',
      ),
      LifetimeStat.bombsDodged => _t(
        'Dissolve $n licorices',
        'Disuelve $n regalices',
      ),
      LifetimeStat.rounds => _t('Play $n rounds', 'Juega $n rondas'),
      LifetimeStat.missions => _t('Claim $n missions', 'Recoge $n misiones'),
      LifetimeStat.dailyRuns => _t(
        'Play the daily run $n times',
        'Juega $n veces el reto del día',
      ),
      LifetimeStat.bestStreak => _t(
        'Reach a $n-day streak',
        'Consigue una racha de $n días',
      ),
      LifetimeStat.looksOwned => _t('Own $n looks', 'Ten $n estilos'),
      LifetimeStat.bestScore => _t(
        'Score $n in one round',
        'Consigue $n puntos en una ronda',
      ),
      LifetimeStat.bestCombo => _t('Reach a combo of $n', 'Haz un combo de $n'),
      LifetimeStat.coinsEarned => _t(
        'Earn $n coins in total',
        'Gana $n monedas en total',
      ),
    };
  }

  String cosmeticName(Cosmetic cosmetic) {
    if (!es) {
      return cosmetic.name;
    }
    return switch (cosmetic.id) {
      CosmeticIds.skinRound => 'Azucarado',
      CosmeticIds.skinDiamond => 'Glaseado',
      CosmeticIds.skinHexagon => 'Bañado',
      CosmeticIds.skinStar => 'Confeti',
      CosmeticIds.skinClassic => 'Brillo',
      CosmeticIds.containerClassic => 'Tarro de cristal',
      CosmeticIds.containerSlim => 'Tarro fino',
      CosmeticIds.backgroundInk => 'Lisa',
      CosmeticIds.backgroundStripe => 'Bastón',
      CosmeticIds.backgroundDots => 'Virutas',
      CosmeticIds.themeForest => 'Matcha',
      CosmeticIds.themeGlacier => 'Yogur helado',
      CosmeticIds.themeVolcano => 'Canela picante',
      CosmeticIds.themeGalaxy => 'Chicle galáctico',
      CosmeticIds.themeRoyal => 'Glaseado real',
      CosmeticIds.themeMint => 'Hierbabuena',
      CosmeticIds.themeSunset => 'Naranjada',
      CosmeticIds.themeOcean => 'Frambuesa azul',
      CosmeticIds.themeMidnight => 'Cacao puro',
      CosmeticIds.themeGold => 'Miel dorada',
      CosmeticIds.themeObsidian => 'Cereza negra',
      CosmeticIds.themePrism => 'Arcoíris',
      CosmeticIds.themeCandy => 'Algodón de azúcar',
      CosmeticIds.themeEmber => 'Cereza',
      CosmeticIds.themeTide => 'Arándano',
      CosmeticIds.themeLagoon => 'Pistacho',
      CosmeticIds.themeInk => 'Chocolate',
      CosmeticIds.titleRookie => 'Novato',
      CosmeticIds.titleOperator => 'Confitero',
      CosmeticIds.titleForeman => 'Maestro confitero',
      CosmeticIds.titleChief => 'Jefe de fábrica',
      CosmeticIds.titleSorter => 'Pastelero',
      CosmeticIds.titleBeltLegend => 'Leyenda dulce',
      CosmeticIds.titlePerfectionist => 'Rey de las cadenas',
      CosmeticIds.titleFever => 'Puro azúcar',
      CosmeticIds.titleDefuser => 'Derrite-regaliz',
      CosmeticIds.titleVeteran => 'Veterano',
      CosmeticIds.titleDutiful => 'Cumplidor',
      CosmeticIds.titleDailyFan => 'Fiel al reto',
      CosmeticIds.titleLoyal => 'Incondicional',
      CosmeticIds.titleCollector => 'Coleccionista',
      CosmeticIds.titleComboMaster => 'Maestro del combo',
      CosmeticIds.titleRecord => 'Récord viviente',
      CosmeticIds.titleTycoon => 'Magnate',
      CosmeticIds.titleFan => 'Goloso',
      CosmeticIds.titleNightOwl => 'Búho nocturno',
      CosmeticIds.titleBigBoss => 'Gran jefe',
      CosmeticIds.themeNoir => 'Regaliz',
      CosmeticIds.themeSolar => 'Tofe',
      CosmeticIds.themeNeon => 'Ácido neón',
      CosmeticIds.themeAurora => 'Sorbete',
      CosmeticIds.themeSakura => 'Fresa',
      CosmeticIds.themeCyber => 'Chispas',
      _ => cosmetic.name,
    };
  }

  /// How a locked look is earned, for the collection.
  String unlockHint(Cosmetic cosmetic) {
    final int? level = cosmetic.unlockLevel;
    final String? achievement = cosmetic.achievementId;
    if (level != null) {
      return _t('Reach level $level', 'Llega al nivel $level');
    }
    if (achievement != null) {
      final AchievementDefinition? a = achievementById(achievement);
      final int tier = cosmetic.achievementTier ?? 1;
      if (a != null) {
        return '${achievementName(a)} ${tierNumeral(tier)}';
      }
    }
    final int? price = cosmetic.coinPrice;
    if (price != null) {
      return _t('In the shop: $price coins', 'En la tienda: $price monedas');
    }
    return '';
  }

  // Settings.
  String get music => _t('Music', 'Música');
  String get effects => _t('Effects', 'Efectos');
  String get vibration => _t('Vibration', 'Vibración');
  String get statsSharing =>
      _t('Share anonymous stats', 'Compartir estadísticas anónimas');
  String get notificationsSetting => _t('Notifications', 'Notificaciones');
  String get notificationsBlocked => _t(
    'Notifications are off for Sugarloop in your phone settings.',
    'Las notificaciones de Sugarloop están desactivadas en los ajustes del teléfono.',
  );
  @override
  String get notificationChannel =>
      _t('Reminders and leagues', 'Recordatorios y ligas');
  @override
  String reminderTitle(PlannedReminder r) => switch (r.kind) {
    ReminderKind.streak => _t(
      'Your ${r.streak}-day streak 🔥',
      'Tu racha de ${r.streak} días 🔥',
    ),
    ReminderKind.leagueClosing => _t(
      'The league closes in a few hours',
      'La liga cierra en unas horas',
    ),
    ReminderKind.weeklyMissions => _t(
      'New weekly missions',
      'Misiones semanales nuevas',
    ),
    ReminderKind.comeBack1 => _t('One more round?', '¿Otra ronda?'),
    ReminderKind.comeBack3 => _t(
      'Your sweets miss you',
      'Tus dulces te echan de menos',
    ),
    ReminderKind.comeBack7 => _t('Been a while!', '¡Cuánto tiempo!'),
  };
  @override
  String reminderBody(PlannedReminder r, {required int bestScore}) =>
      switch (r.kind) {
        ReminderKind.streak => _t(
          'Claim today\'s reward before midnight to keep it going.',
          'Recoge el premio de hoy antes de medianoche para no perderla.',
        ),
        ReminderKind.leagueClosing => _t(
          'Play a round and climb before the week ends.',
          'Juega una ronda y sube puestos antes del cierre.',
        ),
        ReminderKind.weeklyMissions => _t(
          'Fresh rewards are waiting for you this week.',
          'Hay recompensas nuevas esperándote esta semana.',
        ),
        ReminderKind.comeBack1 =>
          bestScore > 0
              ? _t(
                  'Your best is $bestScore. Can you beat it today?',
                  'Tu récord es $bestScore. ¿Lo superas hoy?',
                )
              : _t('The jar is waiting for you.', 'El tarro te espera.'),
        ReminderKind.comeBack3 => _t(
          'Your daily reward is waiting. One quick round and done.',
          'Tu premio diario te espera. Una ronda rápida y listo.',
        ),
        ReminderKind.comeBack7 => _t(
          'Your coins and progress are still here. Come back any time.',
          'Tus monedas y tu progreso siguen aquí. Vuelve cuando quieras.',
        ),
      };
  String get consentTitle =>
      _t('Help improve Sugarloop?', '¿Nos ayudas a mejorar Sugarloop?');
  String get consentBody => _t(
    'Share anonymous game stats, like how long rounds last. No name, no ads, no tracking. You can change it in Settings.',
    'Comparte estadísticas anónimas del juego, como cuánto duran las rondas. Sin nombre, sin anuncios y sin rastreo. Puedes cambiarlo en Ajustes.',
  );
  String get consentYes => _t('Yes, share', 'Sí, compartir');
  String get consentNo => _t('No, thanks', 'No, gracias');

  // Splash and permission cards.
  String get splashTapToSkip => _t('Tap to skip', 'Toca para saltar');
  String permissionStep(int index, int count) =>
      _t('$index of $count', '$index de $count');
  String get permissionContinue => _t('Continue', 'Continuar');
  String get analyticsPermissionTitle =>
      _t('Help us make Sugarloop better', 'Ayúdanos a mejorar Sugarloop');
  String get analyticsPermissionBody => _t(
    'Share anonymous game stats, like how long rounds last, so we can tune the difficulty. No name and no tracking. You can change it in Settings.',
    'Comparte estadísticas anónimas, como cuánto duran las rondas, para ajustar la dificultad. Sin nombre y sin rastreo. Puedes cambiarlo en Ajustes.',
  );
  String get notificationsPermissionTitle =>
      _t('Want a heads-up?', '¿Te avisamos?');
  String get notificationsPermissionBody => _t(
    'We let you know when your streak is in danger, new missions arrive or someone passes you in your league. Few alerts, never spam.',
    'Te avisamos cuando tu racha esté en peligro, lleguen misiones nuevas o alguien te adelante en la liga. Pocos avisos y nunca spam.',
  );
  String get notificationsPermissionYes =>
      _t('Yes, let me know', 'Sí, avísame');
  String get adsPermissionTitle =>
      _t('Free thanks to ads', 'Gratis gracias a los anuncios');
  String get adsPermissionBody => _t(
    'Sugarloop is free because it shows some ads. Next, you can choose whether they fit your tastes. Whatever you pick, you will not see more ads.',
    'Sugarloop es gratis porque muestra algunos anuncios. A continuación puedes elegir si se ajustan a tus gustos. Elijas lo que elijas, no verás más anuncios.',
  );
  String get replayTutorial =>
      _t('Show the tutorial again', 'Ver el tutorial otra vez');
  String get tutorialReset => _t(
    'The tutorial will show in your next round.',
    'El tutorial saldrá en tu próxima ronda.',
  );
  String get stats => _t('Your stats', 'Tus números');
  String get gamesPlayed => _t('Rounds played', 'Rondas jugadas');
  String get bestScore => _t('Best score', 'Récord');
  String get bestCombo => _t('Best combo', 'Mejor combo');
  String get challengesDone => _t('Challenges done', 'Retos completados');

  // Challenges and missions.
  String get done => _t('Done', 'Hecho');
  String reward(int coins) => _t('$coins coins', '$coins monedas');
  String get missionsSubtitle => _t(
    'New missions every day, and bigger ones every Monday.',
    'Misiones nuevas cada día, y más grandes cada lunes.',
  );

  String challengeTitle(ChallengeDefinition c) {
    if (!es) {
      return c.title;
    }
    final int n = c.target;
    return switch (c.kind) {
      ChallengeKind.score => 'Consigue $n puntos',
      ChallengeKind.combo => 'Fusiona en $n tiradas seguidas',
      ChallengeKind.cleanSorts =>
        c.id == 'clean.10'
            ? 'Fusiona 10 sin desbordar'
            : 'Fusiona $n sin desbordar',
      ChallengeKind.objectsSorted => 'Fusiona $n dulces en una ronda',
      ChallengeKind.scoreWithin =>
        'Consigue $n puntos en ${(c.withinSeconds ?? 0).round()} segundos',
      ChallengeKind.scoreWithMistakes =>
        (c.maxMistakes ?? 0) == 0
            ? 'Consigue $n puntos sin desbordar'
            : 'Consigue $n puntos desbordando ${c.maxMistakes} vez como mucho',
      ChallengeKind.gamesPlayed =>
        n == 1 ? 'Termina una ronda' : 'Termina $n rondas',
      ChallengeKind.perfectSorts => 'Haz $n cadenas en una ronda',
      ChallengeKind.bombsDodged => 'Disuelve $n regalices en una ronda',
      ChallengeKind.fevers =>
        n == 1 ? 'Consigue un subidón' : 'Consigue $n subidones en una ronda',
      ChallengeKind.surviveSeconds =>
        n == 60
            ? 'Aguanta 1 minuto en una ronda'
            : n % 60 == 0
            ? 'Aguanta ${n ~/ 60} minutos en una ronda'
            : 'Aguanta ${(n / 60).toStringAsFixed(1).replaceAll('.', ',')} minutos en una ronda',
    };
  }

  String missionTitle(MissionDefinition m) {
    final int n = m.target;
    final String color = m.color == null ? '' : sweetPlural(m.color!.index + 1);
    return switch (m.kind) {
      MissionKind.playRounds => _t('Play $n rounds', 'Juega $n rondas'),
      MissionKind.sortTotal => _t('Merge $n sweets', 'Fusiona $n dulces'),
      MissionKind.scoreBest => _t(
        'Score $n in one round',
        'Consigue $n puntos en una ronda',
      ),
      MissionKind.comboBest => _t('Reach a combo of $n', 'Haz un combo de $n'),
      MissionKind.perfectTotal => _t('Make $n chains', 'Haz $n cadenas'),
      MissionKind.dodgeTotal => _t(
        'Dissolve $n licorices',
        'Disuelve $n regalices',
      ),
      MissionKind.sortColorTotal => _t('Make $n $color', 'Crea $n $color'),
      MissionKind.surviveBest => _t(
        'Last $n seconds in one round',
        'Aguanta $n segundos en una ronda',
      ),
      MissionKind.coinsTotal => _t(
        'Merge $n coin sweets',
        'Fusiona $n dulces con moneda',
      ),
    };
  }

  // Online: rankings, leagues and the account.
  String get rankings => _t('Leagues & ranking', 'Ligas y ranking');
  String get leaguesShort => _t('Leagues', 'Ligas');
  String get rankingsConsentBody => _t(
    'Your score and a public player name will be sent to the rankings. '
        'You can leave and delete your data at any time.',
    'Tu puntuación y un nombre público se enviarán a los rankings. '
        'Puedes salir y borrar tus datos cuando quieras.',
  );
  String get rankingsJoin => _t('Join', 'Participar');
  String get notNow => _t('Not now', 'Ahora no');
  String get rankingsOff => _t(
    'Rankings are off. Your rounds stay on this device.',
    'Los rankings están apagados. Tus rondas se quedan en este dispositivo.',
  );
  String get deleteOnlineData =>
      _t('Delete my online data', 'Eliminar mis datos online');
  String get deleteOnlineDataWarning => _t(
    'This removes your rankings, your league place, and the cloud copy. '
        'It cannot be undone.',
    'Esto borra tus rankings, tu puesto en la liga y la copia en la nube. '
        'No se puede deshacer.',
  );
  String get leagueInviteTitle =>
      _t('Compete in the weekly league!', '¡Compite en la liga semanal!');
  String leagueInviteBody(int score) => _t(
    'Your $score points could already climb a group of real players. '
        'Move up a division each week and win coins.',
    'Con tus $score puntos ya podrías escalar en un grupo de jugadores '
        'reales. Sube de división cada semana y gana monedas.',
  );
  String get leagueInviteCta => _t('Join the league', 'Entrar en la liga');
  String get leaguePlayToJoin => _t('Play to join', 'Juega para entrar');
  String get newTag => _t('NEW', 'NUEVO');
  String get leagueTab => _t('League', 'Liga');
  String get weekTab => _t('Week', 'Semana');
  String get allTimeTab => _t('All time', 'Siempre');
  String get dailyTab => _t('Daily run', 'Ronda diaria');
  String divisionName(Division d) => switch (d) {
    Division.bronze => _t('Bronze', 'Bronce'),
    Division.silver => _t('Silver', 'Plata'),
    Division.gold => _t('Gold', 'Oro'),
    Division.sapphire => _t('Sapphire', 'Zafiro'),
    Division.ruby => _t('Ruby', 'Rubí'),
    Division.diamond => _t('Diamond', 'Diamante'),
  };
  String leagueTitle(Division d) =>
      _t('${divisionName(d)} league', 'Liga ${divisionName(d)}');
  String leagueEndsIn(Duration left) {
    final int days = left.inDays;
    final int hours = left.inHours % 24;
    if (days > 0) {
      return _t('Ends in ${days}d ${hours}h', 'Termina en ${days}d ${hours}h');
    }
    final int minutes = left.inMinutes % 60;
    return _t(
      'Ends in ${hours}h ${minutes}m',
      'Termina en ${hours}h ${minutes}m',
    );
  }

  String get leagueNotJoined => _t(
    'Play a round to join this week\'s league. Your points are the sum of '
        'every round this week.',
    'Juega una ronda para entrar en la liga de esta semana. Tus puntos son la '
        'suma de todas tus rondas de la semana.',
  );
  String leagueRules(int up, int down) => _t(
    'Top $up move up${down > 0 ? ', bottom $down move down' : ''}. '
        'The week closes Monday 00:00 UTC and you start the next one in your '
        'new league automatically.',
    'Los $up primeros suben${down > 0 ? ' y los $down últimos bajan' : ''}. '
        'La semana cierra el lunes a las 00:00 UTC y empiezas la siguiente en '
        'tu nueva liga sin hacer nada.',
  );
  String get promotionZone => _t('Promotion zone', 'Zona de ascenso');
  String get demotionZone => _t('Demotion zone', 'Zona de descenso');
  String get boardEmpty => _t(
    'No scores yet. Be the first!',
    'Aún no hay puntuaciones. ¡Sé el primero!',
  );
  String get boardYou => _t('You', 'Tú');
  String get offlineRankings => _t(
    'Rankings need an internet connection. Your rounds still count for '
        'missions and coins.',
    'Los rankings necesitan conexión. Tus rondas siguen contando para '
        'misiones y monedas.',
  );
  String get retry => _t('Retry', 'Reintentar');
  String weekResultTitle(LeagueOutcome outcome, Division next) =>
      switch (outcome) {
        LeagueOutcome.up => _t(
          'Promoted to ${divisionName(next)}!',
          '¡Subes a ${divisionName(next)}!',
        ),
        LeagueOutcome.down => _t(
          'Down to ${divisionName(next)}',
          'Bajas a ${divisionName(next)}',
        ),
        LeagueOutcome.stay => _t(
          'You stay in ${divisionName(next)}',
          'Sigues en ${divisionName(next)}',
        ),
      };
  String weekResultBody(int rank, int size) => _t(
    'Last week you finished #$rank of $size.',
    'La semana pasada quedaste $rankº de $size.',
  );
  String claimCoins(int coins) => _t('Claim $coins', 'Cobrar $coins');

  // Account.
  String get account => _t('Account', 'Cuenta');
  String get playerName => _t('Player name', 'Nombre de jugador');
  String get editName => _t('Change name', 'Cambiar nombre');
  String get save => _t('Save', 'Guardar');
  String get cancel => _t('Cancel', 'Cancelar');
  String nameError(String reason) => switch (reason) {
    'length' => _t('Use 3 to 16 characters.', 'Usa de 3 a 16 caracteres.'),
    'characters' => _t(
      'Use letters, numbers, spaces, dots and dashes.',
      'Usa letras, números, espacios, puntos y guiones.',
    ),
    'blocked' => _t('Pick another name.', 'Elige otro nombre.'),
    _ => _t('No connection. Try again.', 'Sin conexión. Inténtalo otra vez.'),
  };
  String get guestAccount => _t(
    'Playing as a guest. Sign in to keep your progress if you change or '
        'reset your phone.',
    'Juegas como invitado. Inicia sesión para no perder tu progreso si '
        'cambias de móvil o lo restableces.',
  );
  String linkedAccount(String provider) => _t(
    'Signed in with $provider. Your progress is saved in the cloud.',
    'Sesión iniciada con $provider. Tu progreso se guarda en la nube.',
  );
  String get signInGoogle => _t('Continue with Google', 'Continuar con Google');
  String get signInApple => _t('Continue with Apple', 'Continuar con Apple');
  String get signInSoon => _t(
    'Sign-in with Google and Apple is coming soon.',
    'El inicio de sesión con Google y Apple llegará pronto.',
  );
  String get signInFailed => _t(
    'Could not sign in. Try again.',
    'No se pudo iniciar sesión. Inténtalo otra vez.',
  );
  String get signedIn => _t('Signed in', 'Sesión iniciada');
  String get signOut => _t('Sign out', 'Cerrar sesión');
  String get signOutWarning => _t(
    'Your progress stays on this phone and in your account.',
    'Tu progreso se queda en este móvil y en tu cuenta.',
  );
  String get deleteAccount => _t('Delete account', 'Eliminar cuenta');
  String get deleteAccountWarning => _t(
    'This deletes your account, your cloud save and your scores on every '
        'board. Progress on this phone stays. This cannot be undone.',
    'Se borrarán tu cuenta, tu progreso en la nube y tus puntuaciones en '
        'todos los rankings. El progreso de este móvil se queda. No se puede '
        'deshacer.',
  );
  String get accountDeleted => _t('Account deleted', 'Cuenta eliminada');
  String get somethingFailed =>
      _t('Something went wrong. Try again.', 'Algo falló. Inténtalo otra vez.');
  String get saveConflictTitle =>
      _t('Which progress do you keep?', '¿Qué progreso quieres conservar?');
  String get saveConflictBody => _t(
    'This account already has progress saved. The one you do not pick is '
        'replaced.',
    'Esta cuenta ya tiene progreso guardado. El que no elijas se sustituye.',
  );
  String get cloudProgress => _t('Account', 'Cuenta');
  String get deviceProgress => _t('This phone', 'Este móvil');
  String progressSummary(int level, int coins) =>
      _t('Level $level · $coins coins', 'Nivel $level · $coins monedas');
}

/// Material and widget localizations for every supported language.
///
/// The app's own strings live in [Strings]. Framework strings such as
/// tooltips fall back to the built-in English set.
class FallbackMaterialLocalizationsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const FallbackMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      DefaultMaterialLocalizations.load(locale);

  @override
  bool shouldReload(FallbackMaterialLocalizationsDelegate old) => false;
}

class FallbackWidgetsLocalizationsDelegate
    extends LocalizationsDelegate<WidgetsLocalizations> {
  const FallbackWidgetsLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<WidgetsLocalizations> load(Locale locale) =>
      DefaultWidgetsLocalizations.load(locale);

  @override
  bool shouldReload(FallbackWidgetsLocalizationsDelegate old) => false;
}

class FallbackCupertinoLocalizationsDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const FallbackCupertinoLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      DefaultCupertinoLocalizations.load(locale);

  @override
  bool shouldReload(FallbackCupertinoLocalizationsDelegate old) => false;
}
