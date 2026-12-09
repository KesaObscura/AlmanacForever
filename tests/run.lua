-- lua5.1 tests/run.lua (from the addon folder): ends with "0 failed"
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
for id, it in pairs(items) do
  check("item " .. id .. " has mana", (it.min and it.max and it.min <= it.max) or it.pct or it.save)
  check("item " .. id .. " seen", type(it.seen) == "string")
end
now = DB.builtTime + 400 * 86400
check("item data does not expire", type(DB:GetManaItems()) == "table" and type(DB:GetDrinks()) == "table")
-- the worn module: empty or missing data never breaks a consumer, and it expires
local w, state = DB:GetWorn(now)
check("worn without data", w == nil and state == "nodata")
DB.worn = { format = 1, builtTime = 1800000000, windowDays = 14, items = {} }
w, state = DB:GetWorn(1800000000 + 86400)
check("worn ok", w == DB.worn and state == "ok")
check("worn ageing", select(2, DB:GetWorn(1800000000 + 8 * 86400)) == "ageing")
w, state = DB:GetWorn(1800000000 + 15 * 86400)
check("worn expires", w == nil and state == "expired")
DB.worn = nil
local f = io.open("Data/Worn.lua")
if f then
  f:close()
  dofile("Data/Worn.lua")   -- a stub (no data) or the daily file
  check("worn file loads", DB.worn == nil or type(DB.worn.items) == "table")
end
-- the guilds module: only the client's own region loads, figures parse, the module expires
check("region unknown", DB:Region() == nil)
check("guild without data", select(2, DB:GetGuild("Any")) == "nodata")
DB.region = nil
GetCVar = function(name) return name == "portal" and "eu" or nil end
check("region from the portal", DB:Region() == "eu")
DB.guilds = { format = 1, builtTime = 1800000000, windowDays = 21, data = {
  ["Night Watch"] = "210 40 15 60 0 1 - -", ["Small Band"] = "25 0 0 - - - - -", ["Broken"] = "1 2 3" } }
local g, gs = DB:GetGuild("Night Watch", 1800000000 + 86400)
check("guild ok", gs == "ok" and g.members == 210 and g.level60 == 40 and g.attuned == 15 and g.active == 60)
check("guild ranges", g.joined7 == 0 and g.left7 == 1 and g.joined30 == nil and g.left30 == nil)
g, gs = DB:GetGuild("Small Band", 1800000000 + 86400)
check("guild unknown parts are nil", g.members == 25 and g.active == nil and g.joined7 == nil)
DB.guilds.data["Other Band"] = "25 0 0 - - - - -"   -- the same figures as Small Band
local other = DB:GetGuild("Other Band", 1800000000 + 86400)
check("guilds with equal figures get their own tables", other ~= g and other.members == 25)
check("the same guild keeps its table", DB:GetGuild("Small Band", 1800000000 + 86400) == g)
check("guild not listed", select(2, DB:GetGuild("Nobody", 1800000000 + 86400)) == "unknown")
check("guild broken line", select(2, DB:GetGuild("Broken", 1800000000 + 86400)) == "unknown")
check("guild ageing", select(2, DB:GetGuild("Night Watch", 1800000000 + 11 * 86400)) == "ageing")
g, gs = DB:GetGuild("Night Watch", 1800000000 + 22 * 86400)
check("guild expires", g == nil and gs == "expired")
DB.guilds.data = { ["Night Watch"] = "55 0 0 - - - - -" }
check("a replaced data table is read anew", DB:GetGuild("Night Watch", 1800000000).members == 55)
DB.guilds = nil
for _, region in ipairs({ "eu", "us" }) do
  local gf = io.open("Data/Guilds_" .. region .. ".lua")
  if gf then
    gf:close()
    dofile("Data/Guilds_" .. region .. ".lua")   -- a stub or the weekly file
  end
end
check("only the own region loads", DB.guilds == nil or DB.guilds.region == "eu")
if DB.guilds then
  local count = 0
  for name, line in pairs(DB.guilds.data) do
    count = count + 1
    local one, state = DB:GetGuild(name, DB.guilds.builtTime)
    if not one or one.members < DB.guilds.minMembers - 2 or state ~= "ok" then
      check("guild line " .. name, false)
    end
  end
  check("guild file has guilds", count > 0)
end
print(passed .. " passed, " .. failed .. " failed")
