# Almanac Forever – data library for WoW Forever addons

[![Release](https://img.shields.io/github/v/release/KesaObscura/AlmanacForever)](https://github.com/KesaObscura/AlmanacForever/releases/latest)
[![CurseForge](https://img.shields.io/curseforge/dt/1862981?label=CurseForge)](https://www.curseforge.com/wow/addons/almanac-forever)
[![License: MIT](https://img.shields.io/github/license/KesaObscura/AlmanacForever)](LICENSE)

**Download:** [CurseForge](https://www.curseforge.com/wow/addons/almanac-forever), or the CurseForge app.

A data library for **WoW Forever** (World of Warcraft: Forever, "Classic+", client 1.60.1).
It has **no window and no commands**: it holds game data, and other addons read it.
[Full Mana Forever](https://www.curseforge.com/wow/addons/full-mana-forever) is the first addon
that reads it, from its version 1.0.3 on.

![Almanac Forever: the data behind WoW Forever addons](docs/images/almanac-forever-banner.png)

**Players:** you only need it when an addon asks for it. An addon that lists it as a required
dependency on CurseForge gets it installed by the CurseForge app. Keep it updated like any other
addon. That is all.

## What is inside

| Module | What it knows | Rebuilt |
|---|---|---|
| **Mana** | What about 2,700 items do for mana: mana restored, cheaper spells, mana regeneration, Spirit, Intellect and maximum mana (potions, runes, mana gems, gear, enchants and more), and about 70 drinks | daily, from the Battle.net API; a few items the API lacks carry values read in the game |
| **Worn** | What share of level 60 characters of each class and talent tree wears an item or has an enchant, per slot, in whole percents | daily |
| **Guilds** | A few rounded figures per guild of 20 or more members: size, level 60s, attuned to Onyxia, activity, joins and leaves as ranges (EU and US) | sizes daily, activity and joins/leaves weekly |

**No player names in any file** (the guild file is keyed by guild name). Small groups are left
out, and the Worn and Guilds figures are rounded. After 14 days (Worn) or 21 days (Guilds) the
addon's functions stop returning these figures, so addons that use these functions show nothing
rather than old numbers. The addon collects nothing in your game and sends nothing anywhere; it
only checks your region to load the right guild file.

![How the data gets to your addons](docs/images/almanac-forever-how-it-works.png)

## For addon authors

Add it to your TOC, as a hard or a soft dependency:

```
## Dependencies: AlmanacForever
```
```
## OptionalDeps: AlmanacForever
```

On CurseForge, add Almanac Forever to your project's **Relations**. Only a *required*
relation is installed automatically by the CurseForge app.

Then read it through the global `AlmanacForever`. Every returned table is shared and
**read only**: copy what you need, never change it.

```lua
local A = AlmanacForever
if not A then return end              -- not installed (OptionalDeps)

-- Mana: items and drinks, no expiry (static game data)
local items, built, format = A:GetManaItems()
for id, it in pairs(items) do
  -- it.when = "use" | "equip" | "proc" | "resurrect" | "permanent", it.min / it.max mana
  -- (or it.pct of maximum mana), it.costCut, it.mp5, it.spirit, it.int, it.cd, ...;
  -- it.equip / it.proc / it.stats = the same fields for equip, on-hit and the item's stats
end
local drinks = A:GetDrinks()          -- drinks[id] = { mana or pct, dur, level, ... }

-- Worn: shares per class, talent tree and slot
local worn, state, age = A:GetWorn()
if worn then
  -- worn.items, worn.n, worn.built ... (see docs/API.md)
end

-- Guilds: by the guild's name, only the player's own region is loaded
local g, gstate = A:GetGuild(GetGuildInfo("target") or "")
if g then
  print(g.members, g.level60, g.attuned, g.active)   -- rounded; nil = not known
end
```

| Call | Returns |
|---|---|
| `A:GetManaItems()` | `items`, `built` (date), `format` |
| `A:GetDrinks()` | `drinks`, `built`, `format` |
| `A:GetWorn([now])` | table or `nil`, state, age in days (fractional; `nil` with `nodata`) |
| `A:GetGuild(name [, now])` | `{ members, level60, attuned, active, joined7, left7, joined30, left30 }` or `nil`, state, age in days |
| `A:Region()` | `"eu"`, `"us"` or `nil` |

`now` is a Unix time and defaults to the realm's time (`GetServerTime()`; `time()` where the game
gives none). Versions: `A.API`, `A.WORN_API`, `A.GUILDS_API`
(the functions) and `A.format` (the mana data). A higher number than you know means something
changed: check it and fall back quietly.

The full field list is in [docs/API.md](docs/API.md).

### Freshness

| State | Meaning |
|---|---|
| `ok` | fresh |
| `ageing` | older than usual (Worn 7+ days, Guilds 10+ days): usable, maybe show the date |
| `expired` | too old (Worn after 14 days, Guilds after 21): nothing is returned, and at login the figures are removed from the module's table too |
| `nodata` | no data: an empty file, no file for this region, or the region could not be told |
| `unknown` | Guilds only: this guild is not in the file (fewer than 20 members, its roster was not read in the last 3 days, or its name is used by two guilds of the region) |

The mana data has no expiry: it is static game data.

## How the data is made

A server reads the public Blizzard Battle.net API for WoW Forever every day, builds the
figures and uploads a new file to CurseForge when the data changed (in practice most days).
The Worn and Guilds figures are counted on the server; only their rounded totals go into the
files. The server also asks a second public source, only to find which characters and guilds to
look up; both are named on the [privacy page](PRIVACY.md).

This repository holds the code and the mana data. Its Worn and Guilds files are empty: the
real ones ship **only in the CurseForge release**, so a copy straight from GitHub reports
`nodata` for them.

Game data: Blizzard Entertainment, via the Battle.net API. Not affiliated with or endorsed by
Blizzard Entertainment.

## Privacy

- The addon collects nothing in your game, has no saved variables and sends nothing.
- The files contain no player names and no character lists. Worn and Guilds hold only rounded
  totals, per class and talent tree (Worn) or per guild of 20 or more members (Guilds; guild
  names, yes; player names, no).
- After 14 days (Worn) or 21 days (Guilds) the addon's functions stop returning these figures.
- Questions about this data: **kesaobscura@gmail.com**.
- The full page: [PRIVACY.md](PRIVACY.md).

## FAQ

- **Do I have to install it?** Only if an addon you use asks for it. On its own it does nothing.
- **Why so many updates?** The Worn figures change most days. A new file is uploaded only when
  something in it changed.
- **Does it slow the game?** No: it holds tables, and one hidden frame does a single check at
  login, then stops listening. The guild file of the other region is not kept in memory.
- **Classic Era, Hardcore or retail?** No: it is made for WoW Forever.
- **Can I use it in my own addon?** Yes, that is what it is for. Open an issue if you need
  other data or fields.

## Development

Plain Lua 5.1, no libraries. Tests run outside the game:

```
lua5.1 tests/run.lua
```

They need the data files of a release (`Data/*.lua`). A failure ends with exit code 1. The `tests`
folder is not part of the release zip.

Bugs and wishes: [issues](https://github.com/KesaObscura/AlmanacForever/issues). Please give
the game version, the addon version and the dates of the data:
`/run local A=AlmanacForever print(A.built, A.worn and A.worn.built, A.guilds and A.guilds.built)`.

## More Forever addons

- [Full Mana Forever](https://www.curseforge.com/wow/addons/full-mana-forever): never waste a mana potion in WoW Forever: the right potion, rune, mana gem or mana spell lights up when it fits your missing mana.
- [Last Breath Forever](https://www.curseforge.com/wow/addons/last-breath-forever): time to die (TTD) for WoW Forever: about how many seconds your target, your focus and every enemy have left, live in combat, also beside their nameplates.
- [VertiCrop](https://www.curseforge.com/wow/addons/verticrop): 9:16 crop frame with YouTube Shorts, TikTok and Instagram Reels safe zones in WoW, also on WoW Forever: lay out your UI for vertical video before you record.

## License

Code: [MIT](LICENSE). The data files are figures derived from the Blizzard Battle.net API (a few
item values were read from the item's text in the game); Blizzard Entertainment keeps all rights
to its game data.
