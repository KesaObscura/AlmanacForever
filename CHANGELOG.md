## Almanac Forever 1.0.20261216

Mana data for WoW Forever, updated from the Battle.net API on December 16, 2026: four items removed. Full Mana Forever uses the new values as soon as this addon is updated.

### Removed

- Item 11819: it was read in the game, not from the Battle.net API. Almanac now ships only Battle.net API data.
- Item 11832: it was read in the game, not from the Battle.net API. Almanac now ships only Battle.net API data.
- Item 18371: it was read in the game, not from the Battle.net API. Almanac now ships only Battle.net API data.
- Item 9397: it was read in the game, not from the Battle.net API. Almanac now ships only Battle.net API data.

## Almanac Forever 1.0.20261213

Mana data for WoW Forever, updated from the Battle.net API on December 13, 2026: two changes. Full Mana Forever uses the new values as soon as this addon is updated.

### Changed

- Razorlash Root: now restores 600 mana over 10 sec (was 750 mana over 10 sec).
- Tea with Sugar: now restores 1050 to 1750 mana (was 1313 to 2188 mana).

## Almanac Forever 1.0.20261211

Mana data for WoW Forever, read from the Battle.net API on December 11, 2026, in a new format: 2684 items (was 45) and 70 drinks. Besides mana restored, the module now holds cheaper spells, mana regeneration, Spirit, Intellect and maximum mana, from use, equip and chance-on-hit effects and from the stats of weapons and armour.

For addon authors: the data format is now 2 (was 1), check `AlmanacForever.format`. Full Mana Forever reads it from version 1.0.5 on.

## Almanac Forever 1.0.20261209

First release. Almanac Forever is a data library for WoW Forever with three modules:

- Mana: how much mana 45 items (potions, runes and more) and 70 drinks restore, read from the Battle.net API on December 9, 2026.
- Worn: what share of level 60 characters of each class and talent tree wears an item, per slot, rebuilt daily.
- Guilds: rounded figures per guild of 20 or more members (size, level 60, attuned, activity, joins and leaves): sizes rebuilt daily, activity and joins and leaves weekly.

No player names in any file. It does nothing on its own: Full Mana Forever uses the mana module to pick the right mana potion at the right moment, and other addon authors are welcome to use every module.
