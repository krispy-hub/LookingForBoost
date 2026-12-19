# LookingForBoost

A WoW Forever addon for finding and offering dungeon boosts.
Boostees choose. Boosters get chosen. Nobody gets chased.

v2.0.0 is a complete fresh start, rebuilt from zero to match the
style 1 concept art: prompt window with Continue as Booster and
Continue as Boostee cards, Booster Board, and Dungeon List.

## Use

- `/lfb` opens the prompt window.
- **Continue as Booster** opens the Booster Board. Hit **Boost** on
  each dungeon you offer, set Gold Per Run, Run Time, and Boost
  Notes. You are visible to boostees automatically.
- **Continue as Boostee** opens the Dungeon List. Hit **Queue** to
  join anonymously, browse boosters, and hit **Choose** to request
  an invite. Boosters only see a count, never your name, until you
  choose them.
- Filter, search, and sort controls above the dungeon list work.
- `/lfb booster`, `/lfb boostee`, and `/lfb sample` also work.

## Install

Copy the inner `LookingForBoost` folder (the one containing
`LookingForBoost.toc` and `Core.lua`) into your WoW
`Interface/AddOns` folder. Do not copy the repository folder
itself. Then log in or type `/reload`.

## Ratings

- Only a boostee who chose a booster and joined their party can rate them.
- The rating prompt appears after leaving the party, 1 to 5 stars or Skip.
- Only the most recent rating from each person counts for a booster, so repeat runs cannot stack stars.
- Ratings show on booster cards after 3 ratings.
