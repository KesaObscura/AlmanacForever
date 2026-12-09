# Privacy: Almanac Forever

Last changed: December 9, 2026

This page covers only the addon Almanac Forever, the data files that ship with it and where
their data comes from.

## The addon in your game

Almanac Forever collects nothing in your game. It has no saved variables and sends nothing
anywhere. It only checks your region to load the right guild file, and holds data tables that
other addons can read.

## What is in its files

- Item data of the game, for example how much mana a potion restores.
- **Worn**: what share of level 60 characters of each class and talent tree wears an item or
  has an enchant, in whole percents.
- **Guilds**: per guild of 20 or more members its name and a few rounded figures such as its
  size. Guild names, yes; player names, no.

The files contain no player names and no character lists. Figures in Worn and Guilds are
rounded. A class or talent tree appears in Worn only with 300 or more characters. An item or
enchant is listed for a class or tree once 20 of its characters wear it, and is dropped again
when fewer than 15 do. The addon's functions stop returning Worn figures 14 days and Guilds
figures 21 days after the file was built. Worn and Guilds are built from data fetched in the 30
days before the build; item data is static and has no such limit.

## Where the data comes from

The figures are built on a server from public game data of WoW Forever. The server asks two
public sources:

- **Blizzard's Battle.net API**: guild rosters and the public pages of characters, such as level,
  class, equipment, talents and achievements. The values in the files come from here, except a
  few item values read from the item's text in the game because the API lacks them.
- **The Warcraft Logs API**: only to find characters and guilds. Player names in public reports
  and guild names in the guild list, with report codes and guild ids to keep track, show what to
  look up at Blizzard. Fights, rankings and parses are not read, and no value in the files is
  taken from Warcraft Logs.

Game data: Blizzard Entertainment, via the Battle.net API. This project is not affiliated with or
endorsed by Blizzard Entertainment or Warcraft Logs. All data is provided "as is", without a
guarantee that it is complete or correct.

## No ads, no sale

The addon is free. Its data is not sold and not used for advertising. The developer's addons
receive CurseForge author rewards, which the platform pays by downloads.

## Contact

Questions about this data: KesaObscura, kesaobscura@gmail.com.

## Changes

Changes to this page are made here, with the date at the top.
