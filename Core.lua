-- Almanac Forever: data only, no saved variables; one hidden frame for the check at login.
-- Other addons read it through the functions below; the data file is rebuilt by the server every
-- day and released only when it changed. built / builtTime: date of the data. The mana module is
-- static item data and never expires; the worn and guilds modules expire (see below).
AlmanacForever = AlmanacForever or {}
local DB = AlmanacForever

-- A second copy of the addon (two folders, an old one left behind): the newest code stays, in any
-- load order, between copies that have this check (from version 1.0.20261211); the data files keep
-- the newest data the same way (they compare builtTime). An older copy without it can still win.
local CORE = 2
if (DB.CORE or 0) > CORE then return end
DB.CORE = CORE

DB.API = 1               -- version of the functions below
-- empty until Data\Items.lua loads (a broken or missing data file never breaks a consumer's pairs())
DB.items = DB.items or {}
DB.drinks = DB.drinks or {}

-- The time the age of the data is counted from: the realm's clock. The computer's clock can be set
-- back, and old data would then count as fresh for ever. time() only where the game gives none.
local function clock(now)
  if now then return now end
  local t = GetServerTime and GetServerTime()
  if type(t) == "number" and t > 0 then return t end
  return time()
end

-- Age in days of a module table, and whether it is past its window. A build more than a day in the
-- future means the clock is wrong: that data counts as expired, never as fresh.
local function age_of(m, window, now)
  local age = (clock(now) - m.builtTime) / 86400
  return age, age > (m.windowDays or window) or age < -1
end

-- The returned tables are shared and READ ONLY: copy what you need, never change them.
-- items[id] = { spell, min, max, pct, over, cd, level, class, pvp, hpCost, hpCostPct, kind, save, seen, source }
-- seen: the day the value was last confirmed. source = "game": the Battle.net API has no entry for
-- this item, the value was read from the item's text in the game on that day (otherwise nil = API)
-- save = true: the item saves mana (min/max = about how much) instead of restoring it
-- kind: "potion", "rune", "gear", "save" or "other" (a guess: shared cooldowns are only visible in game)
function DB:GetManaItems()
  return self.items, self.built, self.format
end

-- drinks[id] = { spell, mana, pct, dur, level, seen }: food and drink, seated (for timers)
function DB:GetDrinks()
  return self.drinks, self.built, self.format
end

-- Module "worn" (Data\Worn.lua, rebuilt daily): what level 60 characters wear, as whole percents per
-- class, talent tree and slot group. Aggregates only, no names. Unlike the item data it EXPIRES:
-- past its window (windowDays after the build) GetWorn returns nothing, and at login the figures
-- are removed from AlmanacForever.worn too (its dates stay).
-- Returns the table (READ ONLY) or nil, then the state: "ok", "ageing" (7+ days), "expired", "nodata",
-- then the age in days.
DB.WORN_API = 1
local WORN_FIGURES = { "n", "items", "ench", "enchAny" }
function DB:GetWorn(now)
  local w = self.worn
  if type(w) ~= "table" or w.format ~= 1 or type(w.builtTime) ~= "number" then
    return nil, "nodata"
  end
  local age, expired = age_of(w, 14, now)
  if expired then
    for _, k in ipairs(WORN_FIGURES) do w[k] = nil end
    return nil, "expired", age
  end
  if type(w.items) ~= "table" then return nil, "nodata" end
  return w, age >= 7 and "ageing" or "ok", age
end

-- The region this client plays in: "eu", "us" or nil when it cannot be told. The per-region data
-- files load only for their own region.
local PORTALS = { EU = "eu", US = "us" }
local REGION_IDS = { [1] = "us", [3] = "eu" }
function DB:Region()
  if self.region == nil then
    local portal = GetCVar and GetCVar("portal")
    self.region = (type(portal) == "string" and PORTALS[portal:upper()])
      or (GetCurrentRegion and REGION_IDS[GetCurrentRegion()]) or false
  end
  return self.region or nil
end

-- Module "guilds" (Data\Guilds_<region>.lua): rounded figures per guild of 20 or more members,
-- found by the guild's name. No names of players. It EXPIRES like the worn module. The sizes are
-- rebuilt daily; active and joined / left once a week (DB.guilds.slowBuilt is their day).
-- Returns a table or nil, then the state: "ok", "ageing" (10+ days), "expired", "nodata" (no file for
-- this region, or the region could not be told), "unknown" (guild not in the file: fewer than 20
-- members, its roster was not read in the last 3 days, or its name is used by two guilds of the
-- region), then the age in days.
-- The table (READ ONLY):
--   members, level60     rounded to 5 below 100, to 10 from 100
--   attuned              attuned to Onyxia, a LOWER bound in steps of 5 (0 = fewer than 5 known)
--   active               percent of members seen in the last activeDays, in steps of 10, or nil
--                        (guilds under minActive members, logins not known, or new to the file)
--   joined7, left7, joined30, left30
--                        a range code or nil (not known for this guild): 0 = fewer than 5,
--                        1 = 5 to 10, 2 = 11 to 25, 3 = more than 25
-- The file holds its guilds as one text ("name<TAB>figures" per line, format 2): the game reads a
-- text fast and builds nothing for it; the lines are looked at only at the first GetGuild.
DB.GUILDS_API = 1
local parsed, lines, parsedFor = {}, {}, nil   -- per guild name: guilds with equal figures must not share one table
local function num(s) if s == "-" then return nil end return tonumber(s) end
local function line_of(data, name)
  if parsedFor ~= data then   -- another data table or text: nothing parsed is kept
    parsed, lines, parsedFor = {}, {}, data
    if type(data) == "string" then
      for n, figures in data:gmatch("([^\t\n]+)\t([^\n]+)") do lines[n] = figures end
    end
  end
  if type(data) == "table" then return data[name] end
  return lines[name]
end
function DB:GetGuild(name, now)
  local g = self.guilds
  if type(g) ~= "table" or (g.format ~= 1 and g.format ~= 2) or type(g.builtTime) ~= "number" then
    return nil, "nodata"
  end
  local age, expired = age_of(g, 21, now)
  if expired then
    g.data = nil
    parsed, lines, parsedFor = {}, {}, nil   -- nothing of the old list stays in the lookup either
    return nil, "expired", age
  end
  if type(g.data) ~= "table" and type(g.data) ~= "string" then return nil, "nodata" end
  local state = age >= 10 and "ageing" or "ok"
  local s = type(name) == "string" and line_of(g.data, name)
  if not s then return nil, "unknown", age end
  local t = parsed[name]
  if not t then
    local m, l, a, p, j7, l7, j30, l30 = s:match("^(%S+) (%S+) (%S+) (%S+) (%S+) (%S+) (%S+) (%S+)$")
    if not m then return nil, "unknown", age end
    t = { members = num(m), level60 = num(l), attuned = num(a), active = num(p),
          joined7 = num(j7), left7 = num(l7), joined30 = num(j30), left30 = num(l30) }
    parsed[name] = t
  end
  return t, state, age
end

-- At login the expired figures are removed from the tables as well: an addon that reads
-- AlmanacForever.worn or .guilds directly gets nothing past the window either.
function DB:Expire(now)
  self:GetWorn(now)
  self:GetGuild(nil, now)
end
if CreateFrame then
  local f = CreateFrame("Frame")
  f:RegisterEvent("PLAYER_LOGIN")
  f:SetScript("OnEvent", function(frame)
    frame:UnregisterAllEvents()
    DB:Expire()
  end)
end
