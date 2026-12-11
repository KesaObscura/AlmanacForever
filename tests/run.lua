-- lua5.1 tests/run.lua (from the addon folder): ends with "0 failed" and exit code 0; any failure
-- gives exit code 1, so a build that runs it stops
local failed, passed = 0, 0
local function check(name, ok)
  if ok then passed = passed + 1 else failed = failed + 1; print("FAIL " .. name) end
end
local now = 1800000000
time = function() return now end
dofile("Core.lua")
dofile("Data/Items.lua")
local DB = AlmanacForever
check("format is a number", type(DB.format) == "number")
check("api", DB.API == 1)
now = DB.builtTime + 86400
local items, built, fmt = DB:GetManaItems()
check("items", type(items) == "table" and built == DB.built and fmt == DB.format)
check("drinks", type(DB:GetDrinks()) == "table")
local WHEN = { use = true, equip = true, proc = true, resurrect = true, permanent = true }
local TARGET = { self = true, friendly = true, party = true, other = true, enemy = true }
local FACTS = { "min", "pct", "costCut", "costCutPct", "mp5", "regenPct", "castRegenPct", "spirit", "spiritPct",
                "int", "intPct", "maxMana", "save" }
for id, it in pairs(items) do
  local fact = false
  for _, t in ipairs({ it, it.equip or {}, it.proc or {}, it.stats or {} }) do
    for _, f in ipairs(FACTS) do fact = fact or type(t[f]) == "number" or t[f] == true end
  end
  for _, sub in ipairs({ "equip", "proc", "stats" }) do
    check("item " .. id .. " " .. sub .. " is a table", it[sub] == nil or type(it[sub]) == "table")
  end
  check("item " .. id .. " has a fact or a text", fact or (DB.format >= 2 and type(it.text) == "string"))
  check("item " .. id .. " min and max", (it.min == nil) == (it.max == nil) and (not it.min or it.min <= it.max))
  if DB.format >= 2 then
    check("item " .. id .. " when and target", (it.when == nil or WHEN[it.when]) and (it.target == nil or TARGET[it.target]))
  end
  check("item " .. id .. " seen", type(it.seen) == "string")
end
now = DB.builtTime + 400 * 86400
check("item data does not expire", type(DB:GetManaItems()) == "table" and type(DB:GetDrinks()) == "table")
-- a second copy of the addon: older item data loaded later does not replace the newer
local newer = DB.builtTime
local held = DB.items
DB.builtTime = newer + 86400
dofile("Data/Items.lua")
check("older item data is not loaded over newer", DB.items == held and DB.builtTime == newer + 86400)
DB.builtTime = newer
-- the worn module: empty or missing data never breaks a consumer, and it expires
local w, state = DB:GetWorn(now)
check("worn without data", w == nil and state == "nodata")
DB.worn = { format = 1, builtTime = 1800000000, windowDays = 14, items = {} }
w, state = DB:GetWorn(1800000000 + 86400)
check("worn ok", w == DB.worn and state == "ok")
check("worn ageing", select(2, DB:GetWorn(1800000000 + 8 * 86400)) == "ageing")
check("a clock far behind the build is not fresh", select(2, DB:GetWorn(1800000000 - 3 * 86400)) == "expired")
DB.worn = { format = 1, builtTime = 1800000000, windowDays = 14, items = {} }
w, state = DB:GetWorn(1800000000 + 15 * 86400)
check("worn expires", w == nil and state == "expired")
check("expired figures leave the table too", DB.worn.items == nil and DB.worn.builtTime == 1800000000)
-- the realm's clock counts, not the computer's: a computer clock set back keeps nothing fresh
DB.worn = { format = 1, builtTime = 1800000000, windowDays = 14, items = {} }
now = 1800000000 + 86400                          -- the computer says: one day old
GetServerTime = function() return 1800000000 + 30 * 86400 end   -- the realm: thirty days
check("the realm's clock counts", select(2, DB:GetWorn()) == "expired")
GetServerTime = function() return 0 end           -- no realm time yet: the computer's clock
DB.worn = { format = 1, builtTime = 1800000000, windowDays = 14, items = {} }
check("without the realm's time the computer's clock", select(2, DB:GetWorn()) == "ok")
GetServerTime = nil
DB.worn = nil
local f = io.open("Data/Worn.lua")
if f then
  f:close()
  dofile("Data/Worn.lua")   -- a stub (no data) or the daily file
  check("worn file loads", DB.worn == nil or type(DB.worn.items) == "table")
  if DB.worn then           -- a second copy with older data does not replace it
    local mine = DB.worn
    mine.builtTime = mine.builtTime + 86400
    dofile("Data/Worn.lua")
    check("older worn data is not loaded over newer", DB.worn == mine)
  end
  DB.worn = nil
end
-- the guilds module: only the client's own region loads, figures parse, the module expires
check("region unknown", DB:Region() == nil)
check("guild without data", select(2, DB:GetGuild("Any")) == "nodata")
DB.region = nil
GetCVar = function(name) return name == "portal" and "eu" or nil end
check("region from the portal", DB:Region() == "eu")
for _, format in ipairs({ 1, 2 }) do
  local data = { ["Night Watch"] = "210 40 15 60 0 1 - -", ["Small Band"] = "25 0 0 - - - - -", ["Broken"] = "1 2 3" }
  if format == 2 then
    data = "Night Watch\t210 40 15 60 0 1 - -\nSmall Band\t25 0 0 - - - - -\nBroken\t1 2 3\n"
  end
  local tag = " (format " .. format .. ")"
  DB.guilds = { format = format, builtTime = 1800000000, windowDays = 21, data = data }
  local g, gs = DB:GetGuild("Night Watch", 1800000000 + 86400)
  check("guild ok" .. tag, gs == "ok" and g.members == 210 and g.level60 == 40 and g.attuned == 15 and g.active == 60)
  check("guild ranges" .. tag, g.joined7 == 0 and g.left7 == 1 and g.joined30 == nil and g.left30 == nil)
  g, gs = DB:GetGuild("Small Band", 1800000000 + 86400)
  check("guild unknown parts are nil" .. tag, g.members == 25 and g.active == nil and g.joined7 == nil)
  check("the same guild keeps its table" .. tag, DB:GetGuild("Small Band", 1800000000 + 86400) == g)
  check("guild not listed" .. tag, select(2, DB:GetGuild("Nobody", 1800000000 + 86400)) == "unknown")
  check("guild broken line" .. tag, select(2, DB:GetGuild("Broken", 1800000000 + 86400)) == "unknown")
  check("guild ageing" .. tag, select(2, DB:GetGuild("Night Watch", 1800000000 + 11 * 86400)) == "ageing")
  g, gs = DB:GetGuild("Night Watch", 1800000000 + 22 * 86400)
  check("guild expires" .. tag, g == nil and gs == "expired")
  check("expired guilds leave the table too" .. tag, DB.guilds.data == nil and DB.guilds.builtTime == 1800000000)
end
DB.guilds = { format = 1, builtTime = 1800000000, windowDays = 21, data = { ["Small Band"] = "25 0 0 - - - - -" } }
local g = DB:GetGuild("Small Band", 1800000000 + 86400)
DB.guilds.data["Other Band"] = "25 0 0 - - - - -"   -- the same figures as Small Band
local other = DB:GetGuild("Other Band", 1800000000 + 86400)
check("guilds with equal figures get their own tables", other ~= g and other.members == 25)
DB.guilds.data = { ["Night Watch"] = "55 0 0 - - - - -" }
check("a replaced data table is read anew", DB:GetGuild("Night Watch", 1800000000).members == 55)
DB.guilds = { format = 2, builtTime = 1800000000, windowDays = 21, data = "Night Watch\t65 0 0 - - - - -\n" }
check("a replaced text is read anew", DB:GetGuild("Night Watch", 1800000000).members == 65)
-- the check at login removes what is past its window, nothing else
DB.worn = { format = 1, builtTime = 1800000000, windowDays = 14, items = {} }
DB:Expire(1800000000 + 86400)
check("login check keeps fresh data", DB.worn.items ~= nil and DB.guilds.data ~= nil)
DB:Expire(1800000000 + 30 * 86400)
check("login check removes old data", DB.worn.items == nil and DB.guilds.data == nil)
DB.worn, DB.guilds = nil, nil
-- the real files of both regions: each loads only in its own region and every line parses
for _, region in ipairs({ "eu", "us" }) do
  DB.guilds, DB.region = nil, nil
  GetCVar = function(name) return name == "portal" and region or nil end
  for _, file in ipairs({ "eu", "us" }) do
    local gf = io.open("Data/Guilds_" .. file .. ".lua")
    if gf then
      gf:close()
      dofile("Data/Guilds_" .. file .. ".lua")   -- a stub or the real file
    end
  end
  check("only the own region loads: " .. region, DB.guilds == nil or DB.guilds.region == region)
  if DB.guilds then
    local count = 0
    local names = {}
    if type(DB.guilds.data) == "table" then
      for name in pairs(DB.guilds.data) do names[#names + 1] = name end
    else
      for name in DB.guilds.data:gmatch("([^\t\n]+)\t[^\n]+") do names[#names + 1] = name end
    end
    for _, name in ipairs(names) do
      count = count + 1
      local one, state = DB:GetGuild(name, DB.guilds.builtTime)
      if not one or one.members < DB.guilds.minMembers - 2 or state ~= "ok" then
        check(region .. " guild line " .. name, false)
      end
    end
    -- an empty list is no error of the addon (how many guilds there should be: the build's own guard)
    check(region .. " guild file has its list", type(DB.guilds.data) == "table" or type(DB.guilds.data) == "string")
    local mine = DB.guilds                         -- a second copy with older data does not replace it
    mine.builtTime = mine.builtTime + 86400
    dofile("Data/Guilds_" .. region .. ".lua")
    check(region .. ": older guild data is not loaded over newer", DB.guilds == mine)
  end
end
-- an older Core loaded after this one keeps away from the functions (a second copy of the addon)
local mine = DB.GetGuild
DB.CORE = 99
dofile("Core.lua")
check("an older Core does not replace a newer one", DB.GetGuild == mine and DB.CORE == 99)
DB.CORE = nil
dofile("Core.lua")
check("a newer Core replaces an older one", DB.GetGuild ~= mine and DB.CORE == 2)
print(passed .. " passed, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
