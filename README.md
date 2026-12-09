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

- **Tile board**: all 29 WoW Forever dungeons visible at once (20 Classic
  plus the 9 new Forever dungeons, marked New), each tile showing how many
  boostees are in queue for it.
- Click a tile to load it into the editor strip at the bottom, check
  **I boost this**, and set Gold / Run, Total Mobs, Run Time (Min), and
  Notes. Entries save automatically and show on the tile.
- **List Self / Delist / Refresh**: listing controls.

## Boostee window

- **Tile board**: all 29 dungeons visible at once, each tile showing how
  many boosters are available for it.
- Click tiles to select the dungeons you want boosted. Your selections
  are summarized in the strip at the bottom.
- **Join Queue / Leave Queue / Refresh**: queue controls.

## Install

Copy the inner `LookingForBoost` folder (the one containing
`LookingForBoost.toc` and `Core.lua`) into your WoW `Interface/AddOns`
folder. Do not copy the repository folder itself, or the addon will be
nested one level too deep and WoW will not see it. Then log in or type
`/reload`.

## Status

v0.4.0: role picker plus Booster and Boostee tile boards. All 29 dungeons
are visible at once, each tile shows its queue or booster count, and no
dungeon is listed twice. Clicking a Booster tile loads it into the editor
strip at the bottom. Entries, selections, and listed/queued state save. Player-to-player sync is not built
yet, so queue counts stay at 0 and Available Boosters stays empty.
