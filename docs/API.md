# Almanac Forever – API

Global: `AlmanacForever`. Every table it returns is shared and **read only**. With two copies of
the addon installed (both 1.0.20261211 or later), the newest code and the newest data are used,
whatever the load order.

Version fields: `API` (the functions), `format` (the mana data), `WORN_API`, `GUILDS_API`.
They only grow; a consumer that sees a higher number than it knows should check its
assumptions and fall back quietly.

## Mana

```lua
local items, built, format = AlmanacForever:GetManaItems()
local drinks, built, format = AlmanacForever:GetDrinks()
```

`built` is the date of the data (`"2026-12-11"`). `format` is `2` (was `1` until 10 Dec 2026).
When the data file is missing, both tables are empty (never `nil`) and `built` and `format` are
`nil`. The mana data does not expire.

**Which items are in it.** Rules decide, not a list of ids. An item is in the table when one of its
texts ("Use:", "Equip:", "Chance on hit:") speaks of mana, Spirit, Intellect, regeneration or spell
costs, or when a weapon or armour piece has Spirit, Intellect or mana per 5 sec. Every fact the
rules read goes in, without judging it: your addon decides what it uses.

`items[itemId]`: `when`, `kind` and `seen` are always set; every other field only when the text or
the stats have it.

**Top level: the use effect.** For an item without one, its "Equip:" texts are here instead, or
else its "Chance on hit:" texts.

| Field | Meaning |
|---|---|
| `when` | `"use"`, `"equip"`, `"proc"`, `"resurrect"` or `"permanent"` (enchants and the like) |
| `target` | whose mana or stat it is: `"self"`, `"friendly"` (a friendly target, may be you), `"party"`, `"other"` or `"enemy"` |
| `min`, `max` | mana restored |
| `pct` | instead of `min`/`max`: share of maximum mana (`0.2` = 20 %) |
| `over` | seconds the restore takes (missing = instant) |
| `costCut`, `costCutPct` | spells cost this much less mana per cast, or this share less (`1` = nothing) |
| `costCutFor` | which spells: `"all"`, or the words of the text (`"healing spells"`, `"Arcane Shot"`) |
| `costCutCasts` | for this many casts (`1` = your next spell); missing when it lasts `dur` |
| `mp5`, `regenPct`, `castRegenPct` | mana per 5 sec; share more regeneration; share of regeneration that continues while casting |
| `spirit`, `spiritPct`, `int`, `intPct`, `maxMana` | stat changes (a cut is negative) |
| `dur`, `cd` | duration and cooldown in seconds |
| `hpCost`, `hpCostPct` | health it costs (runes): up to this much, or this share of maximum health |
| `zone`, `requires` | limits named in the text: where it works; what it needs (`"Lei of Lillies"`) |
| `spell` | spell id of the use effect |
| `level`, `class`, `slot`, `pvp` | required level; only this class (`"MAGE"`); equipment slot (`"TRINKET"`); `true` = battlegrounds only |
| `kind` | `"potion"`, `"rune"`, `"gear"`, `"save"` or `"other"`: only a hint, because which items share a cooldown is only visible in the game |
| `seen` | the day the item was last read |
| `source` | `"game"`: the Battle.net API has no entry for this item, so the values were read in the game; `nil` = read from the API |
| `text` | the item's texts as the API gives them, one per line |

**Sub-tables**, with the same field names:

- `equip`: the numbers of the "Equip:" texts.
- `proc`: the numbers of the "Chance on hit:" texts, and of enchants that fire on hit.
- `stats`: `spirit`, `int` and `mp5` of a weapon or armour piece.

All shares are fractions (`0.05` = 5 %).

`drinks[itemId]` (food and drink, seated; unchanged since format 1):

| Field | Meaning |
|---|---|
| `mana` | mana over the whole duration |
| `pct` | instead of `mana`: share of health and mana per second |
| `dur` | seconds |
| `level`, `spell`, `seen` | as above |

The values come from the item texts and stats of the Battle.net API. A few items the API does not
list carry values read from the item's text in the game. The game itself is the truth: the data is
a hint.

## Worn

```lua
local worn, state, age = AlmanacForever:GetWorn([now])
```

`now` is a Unix time (default: the realm's time, `GetServerTime()`; `time()` where the game gives
none). Returns the table or `nil`, the state (`"ok"`, `"ageing"`
from 7 days, `"expired"` after `windowDays` = 14, `"nodata"`) and the age in days (fractional;
`nil` with `"nodata"`).

| Field | Meaning |
|---|---|
| `format`, `built`, `builtTime` | `1`, date and Unix time of the build |
| `oldestSource` | date of the oldest gear read that went into it |
| `windowDays` | after this many days the table is no longer returned, and at login its figures are removed from `AlmanacForever.worn` too (the dates stay) |
| `minGroup` | a class or talent tree table needs this many characters |
| `spec.minPoints`, `spec.margin` | a character counts for a talent tree with at least `minPoints` spent and a lead of `margin` over the second tree; others count for the class only |
| `n[classId]` | `{ all, tree1, tree2, tree3 }` characters, rounded to two significant digits: `n[classId][tree + 1]`; `0` = too few to show; a class missing from `n` has fewer than `minGroup` |
| `items[key]` | the most worn items of one group, most worn first |
| `ench[key]` | the same for permanent enchants |
| `enchAny[key]` | percent of the group with any permanent enchant in that slot group |

`key = classId * 1000 + tree * 100 + slotGroup`; `classId` is the class id (the third return of
`UnitClass`), `tree` 0 = the whole class, 1–3 = the talent tree in the order of the talent window.

Slot groups: 1 head, 2 neck, 3 shoulder, 4 back, 5 chest, 6 wrist, 7 hands, 8 waist, 9 legs,
10 feet, 11 rings (either ring slot), 12 trinkets (either slot), 13 main hand, 14 off hand,
15 ranged/relic.

A group string holds 6 characters per entry: the item (or enchant) id in 4 base-36 digits,
then the percent in 2 base-36 digits (`0-9a-z`). Item id `0` = nothing in this slot group,
`1` = off hand taken by a two-hand weapon. Rings and trinkets count "in either slot", so a group
adds up to about 200 %.

```lua
local s = worn.items[1 * 1000 + 0 * 100 + 1]      -- warriors, whole class, head
for p = 1, #(s or ""), 6 do
  local id = tonumber(s:sub(p, p + 3), 36)
  local percent = tonumber(s:sub(p + 4, p + 5), 36)
end
```

Counted: level 60 characters who logged in within the last 14 days (Battle.net API), with gear
read within 10 days and complete level 60 gear (empty core slots, fishing poles and mostly
low-level gear are left out). All regions together. An item or enchant worn by fewer than 20
characters of a group is not listed (once listed it stays while 15 or more wear it), and a tree
entry can be hidden so that no small number can be worked out by subtraction: a missing item
means "not shown", not 0 %.

## Guilds

```lua
local g, state, age = AlmanacForever:GetGuild(guildName [, now])
```

Only the file of the player's region (`AlmanacForever:Region()`, `"eu"` or `"us"`) is loaded.
States: `"ok"`, `"ageing"` from 10 days, `"expired"` after 21 days, `"nodata"` (no file for this
region, or the region could not be told), `"unknown"` (the guild is not in the file: fewer than 20
members, its roster was not read in the last 3 days, or its name is used by two guilds of the
region). The age is in days (fractional; `nil` with `"nodata"`). `now` as for Worn. After 21 days
the list is removed from `AlmanacForever.guilds` at login too. Read the figures through `GetGuild`:
the list in the file is one text (`format` 2) and its form may change.

| Field | Meaning |
|---|---|
| `members`, `level60` | rounded to 5 below 100, to 10 from 100 |
| `attuned` | attuned to Onyxia: a lower bound in steps of 5 (`0` = fewer than 5 known) |
| `active` | percent of the members who logged in within the last 14 days (Battle.net API), in steps of 10; `nil` for guilds under 40 members, when the last login is known for fewer than 80 % of the members, or when the guild is new to the file |
| `joined7`, `left7`, `joined30`, `left30` | members who joined or left in the last 7 or 30 days, as a range: `0` = fewer than 5, `1` = 5–10, `2` = 11–25, `3` = more than 25; `nil` = not known (guilds under 40 members, the roster has not been read for the whole 7 or 30 days yet, or the guild is new to the file) |

The table `GetGuild` returns holds only these eight figures. The file's own fields are on
`AlmanacForever.guilds`: `format`, `region`, `built`, `builtTime`, `windowDays`,
`slowBuilt`, `minMembers`, `minChange`, `minActive`, `activeDays`.

Two rhythms. `members`, `level60`, `attuned` and the list of guilds are rebuilt every day; a
published size changes only when the true count is at least 2 outside its step, so a guild at an
edge does not flip from day to day. `active` and the joined / left ranges are rebuilt once a week
and carried unchanged in between; `slowBuilt` (`"YYYY-MM-DD"`) is the day they are from. A guild
that enters the file between two weekly builds has `nil` there until the next one.

---

Game data: Blizzard Entertainment, via the Battle.net API. Not affiliated with or endorsed by
Blizzard Entertainment.
