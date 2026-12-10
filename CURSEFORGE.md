**The data library behind WoW Forever addons: what items and drinks do for mana, what level 60 characters wear, and a few figures per guild. No window, no commands: other addons read it.**

You only need Almanac Forever when an addon uses it, for example [Full Mana Forever](https://www.curseforge.com/wow/addons/full-mana-forever) from its version 1.0.3 on. An addon that lists it as a required dependency gets it installed by the CurseForge app. Keep it updated like any other addon: that is all.

![Almanac Forever: the data behind WoW Forever addons](https://raw.githubusercontent.com/KesaObscura/AlmanacForever/main/docs/images/almanac-forever-banner.png)

*From the author of [Full Mana Forever](https://www.curseforge.com/wow/addons/full-mana-forever) and [Last Breath Forever](https://www.curseforge.com/wow/addons/last-breath-forever).*

## What is inside

- **Mana:** what about 2,700 items do for mana (mana restored, cheaper spells, mana regeneration, Spirit, Intellect and maximum mana: potions, runes, mana gems, gear, enchants and more) and about 70 drinks. Read every day from the Blizzard Battle.net API; a few items the API does not list carry values read in the game.
- **Worn:** what share of level 60 characters of each class and talent tree wears an item or has an enchant, per slot, in whole percents. Rebuilt every day.
- **Guilds:** a few rounded figures per guild of 20 or more members: size, level 60s, attuned to Onyxia, activity, joins and leaves as ranges. EU and US; only your own region is loaded. Sizes are rebuilt every day, activity and joins and leaves every week.

![How the data gets to your addons](https://raw.githubusercontent.com/KesaObscura/AlmanacForever/main/docs/images/almanac-forever-how-it-works.png)

## No player names, nothing sent

- **No player names in any file**, no lists of characters. Worn and Guilds hold only rounded totals. The guild figures are found by the guild's name. Small groups are left out.
- **Nothing is collected in your game.** The addon has no saved variables and sends nothing anywhere; it only checks your region to load the right guild file.
- **No old numbers:** after 14 days (Worn) or 21 days (Guilds) the addon's functions stop returning these figures. If Almanac Forever is not updated, addons that use these functions show nothing rather than old numbers.
- **Light:** only data tables and one check at login, nothing else runs.

## Updates

A server builds the data every day. A new file appears here only when something changed, which for the Worn figures is most days. The CurseForge app updates it like any other addon.

## For addon authors

Add `## Dependencies: AlmanacForever` (or `## OptionalDeps: AlmanacForever`) to your TOC and Almanac Forever to your project's **Relations** here (only a required relation is installed automatically), then read the global `AlmanacForever`:

```lua
local A = AlmanacForever
if not A then return end                -- not installed
local items, built = A:GetManaItems()   -- items[id] = { when, min, max, costCut, mp5, ... }
local drinks = A:GetDrinks()
local worn, state = A:GetWorn()         -- nil once the file is too old
local guild = A:GetGuild("Guild Name")  -- { members, level60, attuned, active, ... } or nil
```

All fields, the freshness states and the version numbers: [README and API on GitHub](https://github.com/KesaObscura/AlmanacForever). Need other data? Open an [issue](https://github.com/KesaObscura/AlmanacForever/issues).

## Privacy and data source

Game data: Blizzard Entertainment, via the Battle.net API. Not affiliated with or endorsed by Blizzard Entertainment. The Worn and Guilds figures are built on a server from public game data, and only their rounded totals ship in this addon. Questions about this data: kesaobscura@gmail.com. More: [privacy page](https://github.com/KesaObscura/AlmanacForever/blob/main/PRIVACY.md).

## More Forever addons

- [Full Mana Forever](https://www.curseforge.com/wow/addons/full-mana-forever): never waste a mana potion in WoW Forever: the right potion, rune, mana gem or mana spell lights up when it fits your missing mana.
- [Last Breath Forever](https://www.curseforge.com/wow/addons/last-breath-forever): time to die (TTD) for WoW Forever: about how many seconds your target, your focus and every enemy have left, live in combat, also beside their nameplates.
- [VertiCrop](https://www.curseforge.com/wow/addons/verticrop): 9:16 crop frame with YouTube Shorts, TikTok and Instagram Reels safe zones in WoW, also on WoW Forever: lay out your UI for vertical video before you record.

Source code and issues: [GitHub](https://github.com/KesaObscura/AlmanacForever).
