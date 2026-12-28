local dir = arg[1]
local now = 100
local combat, sheath, toggles, swapsTo = false, 1, 0, nil
local class = "WARRIOR"
local cast, channel, mounted = nil, nil, false
local settings = {}
local handlers = {}
local driver
local failed = false

local function check(label, cond) print((cond and "ok   " or "FAIL ") .. label) if not cond then failed = true end end

CreateFrame = function()
    driver = { shown = true }
    function driver:Hide() self.shown = false end
    function driver:SetShown(on) self.shown = on and true or false end
    function driver:SetScript(_, fn) self.tick = fn end
    return driver
end
GetTime = function() return now end
InCombatLockdown = function() return combat end
GetSheathState = function() return sheath end
ToggleSheath = function()
    toggles = toggles + 1
    sheath = swapsTo[sheath]
end
UnitClass = function() return class, class end
UnitCastingInfo = function() if cast then return cast end end
UnitChannelInfo = function() if channel then return channel end end
IsMounted = function() return mounted end
UnitInVehicle = function() return false end
UnitIsDeadOrGhost = function() return false end
UnitOnTaxi = function() return false end

local WITH_BOW = { 2, 3, 1 }
local NO_BOW = { 2, 1, 1 }
swapsTo = NO_BOW

local ns = { setting = function(key) return settings[key] end,
    on = function(event, fn) handlers[event] = fn end }
assert(loadfile(dir .. "/Weapon.lua"))("XIVForever", ns)
local weapon = ns.Weapon

local heard = {}
weapon.watch(function(drawn) heard[#heard + 1] = drawn end)

local function run(seconds)
    if not driver.shown then
        return
    end
    for _ = 1, math.floor(seconds / 0.05 + 0.5) do
        now = now + 0.05
        driver:tick(0.05)
    end
end
local function fight(on)
    if on then
        handlers.PLAYER_REGEN_DISABLED()
        combat = true
        return
    end
    combat = false
    handlers.PLAYER_REGEN_ENABLED()
end
local function set(key, value)
    settings[key] = value
    weapon.refresh()
end

handlers.PLAYER_LOGIN()
check("with everything off, nothing watches the weapon", not driver.shown)
set("weaponSheatheDelay", 5)
set("weaponSheathe", true)
set("weaponDraw", true)
check("either setting starts watching", driver.shown)
run(10)
check("a sheathed weapon is left alone", toggles == 0 and #heard == 0)

sheath = 2
run(0.2)
check("drawing it yourself is heard", #heard == 1 and heard[1] == true and weapon.drawn)
run(4.4)
check("it stays out until the delay is up", toggles == 0)
run(0.6)
check("then goes away with one toggle", toggles == 1 and sheath == 1 and heard[2] == false and #heard == 2)
run(20)
check("and nothing toggles after that", toggles == 1)

swapsTo = WITH_BOW
toggles = 0
sheath = 2
run(6)
check("with a bow, it toggles on through the bow until the weapon is away", toggles == 2 and sheath == 1)

swapsTo = { 2, 2, 2 }
toggles = 0
sheath = 2
run(30)
check("a weapon that can't be sheathed is tried three times, not forever", toggles == 3)
sheath = 1
run(0.2)
swapsTo = NO_BOW

toggles = 0
sheath = 2
run(3)
cast = "Hearthstone"
run(10)
check("casting holds it off", toggles == 0)
cast = nil
channel = "Fishing"
run(10)
check("and so does a channel such as fishing", toggles == 0)
channel = nil
run(4.8)
check("the wait starts over after it", toggles == 0)
run(0.4)
check("then it goes away", toggles == 1 and sheath == 1)

heard = {}
toggles = 0
fight(true)
check("a fight counts as drawn at once, before the game locks anything", heard[1] == true and not (toggles > 0))
run(0.2)
check("the weapon waits a moment, so an attack can draw it first", toggles == 0)
run(0.4)
check("then it's drawn", toggles == 1 and sheath == 2)
run(60)
check("and never toggles again in the fight", toggles == 1)
sheath = 1
run(10)
check("sheathing it yourself in a fight is respected", toggles == 1 and weapon.drawn and #heard == 1)
fight(false)
check("a fight ending with it sheathed is heard at once", heard[2] == false and #heard == 2)

toggles = 0
fight(true)
sheath = 2
run(5)
check("a weapon the game drew first isn't touched", toggles == 0)
fight(false)
check("after the fight it still counts as drawn", weapon.drawn)
run(4.8)
check("for the whole delay", toggles == 0 and weapon.drawn)
fight(true)
run(1)
fight(false)
run(4.8)
check("another fight starts the delay over", toggles == 0)
run(0.4)
check("and then it goes away", toggles == 1 and sheath == 1 and not weapon.drawn)

class = "HUNTER"
swapsTo = WITH_BOW
toggles = 0
fight(true)
run(1)
check("a hunter draws the bow", toggles == 2 and sheath == 3)
fight(false)
sheath = 1
run(0.2)
toggles = 0
fight(true)
sheath = 2
run(1)
check("but keeps a melee weapon already out", toggles == 0 and sheath == 2)
fight(false)
sheath = 1
run(0.2)
class = "WARRIOR"
swapsTo = NO_BOW

toggles = 0
mounted = true
fight(true)
run(2)
check("mounted, nothing is drawn", toggles == 0)
mounted = false
fight(false)
run(0.2)

fight(true)
run(0.1)
fight(false)
run(2)
check("a fight over before the draw leaves it sheathed", toggles == 0 and sheath == 1)

set("weaponDraw", false)
fight(true)
run(5)
check("with drawing off, a fight leaves it sheathed but still counts as drawn", toggles == 0 and weapon.drawn)
fight(false)
set("weaponSheathe", false)
check("with both off and no D-pad targeting, watching stops", not driver.shown)
set("nav", true)
sheath = 2
run(60)
check("with D-pad targeting alone, it only listens", toggles == 0 and weapon.drawn)

combat = true
handlers.PLAYER_LOGIN()
sheath = 1
run(1)
check("a reload in a fight counts as drawn", weapon.drawn)

print(failed and "SOME FAILED" or "ALL PASSED")
if failed then
    os.exit(1)
end
