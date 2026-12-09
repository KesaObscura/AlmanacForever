## Almanac Forever 1.0.20261209

First release. Almanac Forever is a data library for WoW Forever with three modules:

- Mana: how much mana 45 items (potions, runes and more) and 70 drinks restore, read from the Battle.net API on December 9, 2026.
- Worn: what share of level 60 characters of each class and talent tree wears an item, per slot, rebuilt daily.
- Guilds: rounded figures per guild of 20 or more members (size, level 60, attuned, activity, joins and leaves): sizes rebuilt daily, activity and joins and leaves weekly.

No player names in any file. It does nothing on its own: Full Mana Forever uses the mana module to pick the right mana potion at the right moment, and other addon authors are welcome to use every module.
