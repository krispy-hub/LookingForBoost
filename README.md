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
- The editor strip sits above the tiles. Click a tile to load it into
  the editor, check
  **I boost this**, and set Gold / Run, Total Mobs, Run Time (Min), and
  Notes. Entries save automatically and show on the tile.
- **List Self / Delist / Refresh**: listing controls.

## Boostee window

The Boostee window favors the boostee. Boosters only ever see anonymous
queue counts, never names, and cannot message boostees through the addon.

- **Dungeon List**: all 29 dungeons in a grouped, scrollable list
  (level bands, taller rows, dungeon art thumbnails). The checkbox queues
  you anonymously for that dungeon, the number shows how many boosters are
  available, and clicking a row browses that dungeon's boosters.
- **Booster cards**: name, level and class, gold per run, mob count, run
  time, notes, and party size (for example Party 3/5, 2 spots open), so
  the boostee can see how full a booster's party is before choosing.
- **Choose**: requests an invite from that booster. Only then does the
  booster learn who asked, and they invite if they accept.
- **Join Queue / Leave Queue / Refresh**: queue controls.
- `/lfb sample` toggles sample booster cards for layout testing.

## Install

Copy the inner `LookingForBoost` folder (the one containing
`LookingForBoost.toc` and `Core.lua`) into your WoW `Interface/AddOns`
folder. Do not copy the repository folder itself, or the addon will be
nested one level too deep and WoW will not see it. Then log in or type
`/reload`.

## Status

v1.0.0: presentation layer deleted and rebuilt from scratch to match the style 1 concept pictures. Earlier: role picker, Booster tile board (all 29 dungeons visible, queue
count per tile, bottom editor strip), and a Boostee window built around
boostee choice: anonymous queue checkboxes, booster cards with party size,
and a Choose button that requests an invite. Entries, selections, and
listed/queued state save. Player-to-player sync is not built
yet, so queue counts stay at 0 and Available Boosters stays empty.
