# Sugarloop — Game Design Document

**Tagline:** Merge the sweets. One more drop.
**Platforms:** iOS and Android, portrait, one finger.

## Core loop

The player drags to aim a sweet over a glass jar and lets go. It falls with simple circle physics. Two sweets of the same tier that touch merge into the next tier. Tiers: gumdrop, candy, gumball, lollipop, bonbon, donut, cupcake, macaron, cake, big cake, mega cake. Two mega cakes vanish with a big bonus.

- The hand and the "next" sweet are visible, so every drop can be planned.
- A sweet over the dashed line for `overflowSeconds` spills the jar: one life lost, the top of the jar is cleared. Three lives.
- Combo: drops in a row that cause a merge. Chain: a merge set off by another merge (scores more).
- Every `feverEvery` combo steps there is a sugar rush: double points for a few seconds.

## Novelties, one at a time

Never all at once (`RoundConfig.noveltyGap`): bigger sweets in the hand, coin sweets, hurry clock (drops for you), rainbow (upgrades what it touches), licorice (never merges, dissolves after some merges), the biggest hand sweets, frozen sweets (thaw after a merge next to them), and the jar shake. A banner shows each one the first time ever.

## Meta

Same as Tangle: levels and XP, daily missions and weekly missions, 7-day streak, achievements and titles, daily run, boosters (calm, extra life), high-priced shop with flavor themes, finishes, jars and backgrounds, weekly leagues and rankings, AdMob (rewarded continue, double coins, interstitial between rounds), in-app purchases.
