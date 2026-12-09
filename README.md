# LookingForBoost

A WoW Forever addon for finding and offering dungeon boosts.

This is a fresh start. The previous Looking For Boost attempt was abandoned,
and none of its code is carried over.

## Use

- `/lfb` opens or closes the main window.
- **Booster** opens the booster window.
- **Boostee** opens the boostee window.
- `/lfb booster` and `/lfb boostee` open a window directly.
- **Back** returns to the role picker.

## Booster window

- **Boostees In Queue**: queue counts for all 29 WoW Forever dungeons (20 Classic plus the 9 new Forever dungeons, marked New).
- **Dungeon List**: check the dungeons you boost and set Gold / Run,
  Total Mobs, Run Time (Min), and Notes for each. Entries save automatically.
- **List Self / Delist / Refresh**: listing controls.

## Boostee window

- **Dungeon List**: check the dungeons you want boosted.
- **Available Boosters**: booster listings will appear here.
- **Join Queue / Leave Queue / Refresh**: queue controls.

## Install

Copy the inner `LookingForBoost` folder (the one containing
`LookingForBoost.toc` and `Core.lua`) into your WoW `Interface/AddOns`
folder. Do not copy the repository folder itself, or the addon will be
nested one level too deep and WoW will not see it. Then log in or type
`/reload`.

## Status

v0.3.0: role picker, Booster and Boostee windows, saved entries and
selections, and local list/queue state. Player-to-player sync is not built
yet, so queue counts stay at 0 and Available Boosters stays empty.
