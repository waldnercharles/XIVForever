local dir = arg[1]
local failed = false

local secretMeta = { __secret = true }
local secret = setmetatable({}, secretMeta)
issecretvalue = function(v) return type(v) == "table" and getmetatable(v) == secretMeta end

local function newObject(kind, parent)
    local o = { kind = kind, parent = parent, scripts = {}, events = {}, points = {}, min = 0, max = 1, value = 0 }
    setmetatable(o, { __index = function(_, k)
        if type(k) == "string" and k:match("^%u") then
            return function() end
        end
        return nil
    end })
    function o:SetScript(k, fn) self.scripts[k] = fn end
    function o:RegisterEvent(event) self.events[event] = true end
    function o:RegisterUnitEvent(event, unit) self.events[event] = unit end
    function o:UnregisterEvent(event) self.events[event] = nil end
    function o:SetPoint(point, rel, relPoint, x, y) self.points[point] = { rel, relPoint, x, y } end
    function o:SetWidth(w) self.width = w end
    function o:SetReverseFill(v) self.reverse = v end
    function o:SetStatusBarColor(r, g, b, a) self.color = { r, g, b, a } end
    function o:SetMinMaxValues(a, b) self.min, self.max = a, b end
    function o:SetValue(v) self.value = v end
    function o:GetStatusBarTexture()
        self.barTexture = self.barTexture or newObject("Texture", self)
        return self.barTexture
    end
    return o
end

CreateFrame = function(kind, _, parent) return newObject(kind, parent) end

local clock = 0
GetTime = function() return clock end
InCombatLockdown = function() return false end
securecallfunction = function(fn, ...) return fn(...) end

local units = {}
local function unitOf(u) return units[u] or {} end
UnitGUID = function(u) return unitOf(u).guid end
UnitName = function(u) return unitOf(u).name end
UnitIsDead = function(u) return unitOf(u).dead == true end
UnitHealthMax = function() return secret end
UnitLevel = function() return 60 end
GetSpellBonusDamage = function() return 100 end
GetSpellCritChance = function() return 10 end
GetCritChance = function() return 5 end
local combo = 0
GetComboPoints = function() return combo end

local plates = {}
C_NamePlate = {
    GetNamePlateForUnit = function(u) return plates[u] end,
    GetNamePlates = function()
        local list = {}
        for token in pairs(plates) do
            if token:match("^nameplate") then list[#list + 1] = plates[token] end
        end
        return list
    end,
}
local function plateOf(token) return { GetUnit = function() return token end } end

local tickers = 0
local later = {}
C_Timer = {
    NewTicker = function()
        tickers = tickers + 1
        return { Cancel = function() tickers = tickers - 1 end }
    end,
    After = function(_, fn) later[#later + 1] = fn end,
}
local meter = {}
Enum = { DamageMeterSessionType = { Current = 0 }, DamageMeterType = { DamageDone = 0 } }
C_DamageMeter = {
    GetCombatSessionSourceFromType = function()
        local spells = {}
        for id, amount in pairs(meter) do spells[#spells + 1] = { spellID = id, totalAmount = amount } end
        return { combatSpells = spells }
    end,
}

local ns = {}
local function load(name)
    local chunk = assert(loadfile(dir .. "/" .. name))
    chunk("XIVForever", ns)
end

GetLocale = function() return "enUS" end
load("Core.lua")
load("Words.lua")
ns.TargetBar = { WHITE = "white" }
load("DotSpells.lua")
load("Dots.lua")

local dots = ns.Dots
local function check(label, cond) print((cond and "ok   " or "FAIL ") .. label) if not cond then failed = true end end

local changes = {}
dots.watch(function(key) changes[#changes + 1] = key or "all" end)

local BOAR, WOLF = "Creature-0-1-1-1-1-BOAR", "Creature-0-1-1-1-2-WOLF"
local MOONFIRE, PAIN, AGONY, RAKE, RUPTURE, LACERATE, PYROBLAST = 8921, 589, 980, 1822, 1943, 414644, 11366
local ARCANE, SHADOW, FIRE, PHYSICAL = 64, 32, 4, 1

local function reset()
    XIVForeverCharDB = nil
    dots.forget()
    dots.tally = {}
    units = {
        target = { guid = BOAR, name = "Boar" },
        nameplate1 = { guid = BOAR, name = "Boar" },
        softenemy = { guid = BOAR, name = "Boar" },
        nameplate2 = { guid = WOLF, name = "Wolf" },
    }
    plates = { target = plateOf("nameplate1"), nameplate1 = plateOf("nameplate1"), nameplate2 = plateOf("nameplate2") }
    combo = 0
end

local casts = 0
local function cast(id, name)
    casts = casts + 1
    local guid = "Cast-" .. casts
    dots.onSent(name or "Boar", guid, id)
    dots.onCast(guid, id)
end

local function at(t)
    clock = t
    dots.upkeep(t)
end

local function hit(t, school, tokens, action, amount, flag)
    clock = t
    for _, token in ipairs(tokens or { "nameplate1", "target", "softenemy" }) do
        dots.onCombat(token, action or "WOUND", flag or "", amount or secret, school)
    end
end

local function dotOf(key, aura) return dots.byMob[key] and dots.byMob[key][aura] end

reset()
check("does nothing until a display wants DoTs", next(dots.wanted) == nil and not dots.listening)
dots.want("plates", true)
check("listens to your casts once a display wants DoTs", dots.listening)

clock = 10
cast(MOONFIRE)
check("Moonfire: three ticks of 4 plus 13% of 100 spell power", dots.left(BOAR) == 51)
check("listens to hits while a DoT runs", dots.hearing and tickers == 1)
check("tells the displays which mob changed", changes[#changes] == BOAR)
at(11)
hit(13, ARCANE)
check("one hit reported for the plate, the target and the soft target counts once", dots.left(BOAR) == 34)
hit(13.2, ARCANE)
check("a hit outside the next tick's window counts for nothing", dots.left(BOAR) == 34)
hit(16.05, ARCANE)
hit(19.1, ARCANE)
check("the last tick leaves nothing", dots.left(BOAR) == 0)
check("a finished DoT waits one more tick in case it lasts longer", dotOf(BOAR, MOONFIRE) ~= nil)
at(22.5)
check("then it ends", dotOf(BOAR, MOONFIRE) == nil)
check("and teaches that Moonfire lasts as long as the data says", dots.saved().extra[MOONFIRE] == 0)
check("hits go unheard once nothing runs", not dots.hearing and tickers == 0)

reset()
clock = 30
cast(PAIN)
cast(AGONY)
hit(32, SHADOW)
hit(33, SHADOW)
check("two Shadow DoTs each take their own ticks",
    dotOf(BOAR, PAIN).done == 1 and dotOf(BOAR, AGONY).done == 1)
hit(34, SHADOW)
clock = 36
dots.onCombat("target", "WOUND", "", secret, SHADOW)
dots.onCombat("nameplate1", "WOUND", "", secret, SHADOW)
dots.onCombat("target", "WOUND", "", secret, SHADOW)
dots.onCombat("nameplate1", "WOUND", "", secret, SHADOW)
check("two ticks in one instant feed both DoTs while copies are skipped",
    dotOf(BOAR, PAIN).done == 2 and dotOf(BOAR, AGONY).done == 3)
clock = 42
dots.onCombat("target", "WOUND", "", secret, SHADOW)
dots.onCombat("nameplate1", "WOUND", "", secret, SHADOW)
dots.onCombat("softenemy", "WOUND", "", secret, SHADOW)
check("one hit's copies never feed a second DoT due at the same moment",
    (dotOf(BOAR, PAIN).done == 4) ~= (dotOf(BOAR, AGONY).done == 6))

reset()
units.mouseover = { guid = WOLF, name = "Wolf" }
clock = 50
cast(MOONFIRE, "Wolf")
check("a cast at the mouseover lands on that mob", dots.left(WOLF) == 51 and dots.left(BOAR) == 0)
hit(50.1, ARCANE, { "nameplate2" }, "RESIST")
check("a resist right after the cast takes the DoT back", dots.left(WOLF) == 0)
hit(60, ARCANE, nil, "RESIST")
clock = 60.1
cast(MOONFIRE)
check("so does a resist that arrives just before the cast", dots.left(BOAR) == 0)

reset()
clock = 70
cast(MOONFIRE)
hit(70.1, PHYSICAL, nil, "DODGE")
check("a dodge is a swing's, never a spell DoT's", dots.left(BOAR) == 51)
hit(70.1, PHYSICAL, nil, "MISS")
check("so is a physical miss a moment after the cast", dots.left(BOAR) == 51)

reset()
clock = 72
cast(MOONFIRE)
hit(72, PHYSICAL, nil, "MISS")
check("a spell's miss comes as physical in its cast's frame and takes the DoT back", dots.left(BOAR) == 0)

reset()
hit(74, PHYSICAL, nil, "MISS")
cast(MOONFIRE)
check("also when the miss comes first in that frame", dots.left(BOAR) == 0)

reset()
clock = 80
cast(RAKE)
hit(80.1, PHYSICAL, nil, "DODGE")
check("a bleed with a dodge right after it waits for its first tick", dots.left(BOAR) == 0)
hit(83, PHYSICAL)
check("and counts once it ticks", dots.left(BOAR) == 40)

reset()
clock = 100
cast(PAIN)
at(103.5)
check("a tick missed in sight is counted as passed", dotOf(BOAR, PAIN).done == 1 and dotOf(BOAR, PAIN).misses == 1)
at(106.5)
check("two missed in sight and the DoT never landed", dotOf(BOAR, PAIN) == nil)

reset()
units.mouseover = { guid = WOLF, name = "Wolf" }
clock = 110
cast(PAIN, "Wolf")
check("Shadow Word: Pain: six ticks of 25", dots.left(WOLF) == 150)
units.mouseover, units.nameplate2, plates.nameplate2 = nil, nil, nil
at(116.5)
check("out of sight its ticks are taken as dealt", dots.left(WOLF) == 100 and dotOf(WOLF, PAIN).blind)
check("and that fight teaches nothing about it", not dots.tally[PAIN].clean)

reset()
clock = 200
cast(MOONFIRE)
hit(203, ARCANE)
hit(206, ARCANE)
hit(209, ARCANE)
hit(212, ARCANE)
check("a tick past the expected end makes the DoT longer", dotOf(BOAR, MOONFIRE).ticks == 4)
at(215.5)
check("and teaches the extra tick", dots.saved().extra[MOONFIRE] == 1)
clock = 300
cast(MOONFIRE)
check("the next cast counts it", dots.left(BOAR) == 68)
hit(303, ARCANE)
hit(306, ARCANE)
hit(309, ARCANE)
at(312.5)
at(315.5)
check("a cast that stops short teaches the shorter length", dots.saved().extra[MOONFIRE] == 0)

reset()
combo = 3
clock = 400
cast(RUPTURE)
local rupture = ns.DOT_SPELLS[RUPTURE]
check("Rupture with three points: six ticks, each bigger by the points",
    dots.left(BOAR) == math.floor(6 * (rupture.tick + rupture.perPoint * 3) + 0.5))

reset()
clock = 410
cast(AGONY)
check("Agony ticks a half, then whole, then one and a half", dots.left(BOAR) == 232)
for i = 1, 4 do
    hit(410 + 2 * i, SHADOW)
end
check("so its first third takes less off", dots.left(BOAR) == 193)

reset()
clock = 420
cast(LACERATE)
cast(LACERATE)
cast(LACERATE)
check("Lacerate stacks with each cast", dots.left(BOAR) == 150)

reset()
clock = 500
cast(PAIN)
hit(503, SHADOW)
clock = 504.5
cast(PAIN)
hit(506, SHADOW)
check("a refreshed DoT may keep ticking on its old beat", dotOf(BOAR, PAIN).done == 1 and dots.left(BOAR) == 125)

reset()
clock = 600
cast(PYROBLAST)
hit(604.6, FIRE)
check("a projectile's first tick may come late by its flight", dotOf(BOAR, PYROBLAST).done == 1)

reset()
clock = 700
cast(MOONFIRE)
hit(703, ARCANE, { "target" }, "WOUND", 20)
hit(706, ARCANE, { "target" }, "WOUND", 20)
check("readable ticks set the size", dots.left(BOAR) == 20)
check("and teach it for later casts", math.abs(dots.saved().factors[MOONFIRE] - 20 / 17) < 1e-6)

reset()
dots.learn({ [PAIN] = { spells = { [PAIN] = true }, ticks = 150, count = 6, hits = 0, clean = true } }, { [PAIN] = 180 })
check("the meter teaches a factor", math.abs(dots.saved().factors[PAIN] - 1.2) < 1e-6)
dots.learn({ [PAIN] = { spells = { [PAIN] = true }, ticks = 150, count = 6, hits = 0, clean = true } }, { [PAIN] = 150 })
check("later fights blend in", math.abs(dots.saved().factors[PAIN] - 1.1) < 1e-6)
dots.learn({ [PAIN] = { spells = { [PAIN] = true }, ticks = 150, count = 6, hits = 0, clean = false } }, { [PAIN] = 600 })
dots.learn({ [PAIN] = { spells = { [PAIN] = true }, ticks = 150, count = 6, hits = 0, clean = true } }, { [PAIN] = 600 })
check("an unclear fight or a wild ratio teaches nothing", math.abs(dots.saved().factors[PAIN] - 1.1) < 1e-6)
clock = 800
cast(PAIN)
check("a learned factor scales the next cast", math.abs(dots.left(BOAR) - 165) < 1)

reset()
clock = 900
cast(MOONFIRE)
at(900.5)
hit(903, ARCANE)
hit(906, ARCANE)
hit(909, ARCANE)
meter = { [MOONFIRE] = 23 * 1.05 + 51 * 1.1 }
later = {}
dots.fightOver()
check("leaving combat clears every DoT", next(dots.byMob) == nil)
for _, fn in ipairs(later) do fn() end
check("and reads the meter to learn Moonfire's real ticks", math.abs(dots.saved().factors[MOONFIRE] - 1.1) < 1e-3)

reset()
clock = 1000
cast(MOONFIRE)
units.target.dead, units.nameplate1.dead = true, true
at(1003.5)
check("a dead mob's DoTs end", dotOf(BOAR, MOONFIRE) == nil)
check("without teaching a length", dots.saved().extra[MOONFIRE] == nil)
clock = 1010
units.target.dead, units.nameplate1.dead = false, false
cast(MOONFIRE)
units.nameplate1.dead = true
dots.plateGone("nameplate1")
check("a plate leaving with its mob dead clears its DoTs", dotOf(BOAR, MOONFIRE) == nil)

local clip = newObject("Frame")
local fill = newObject("StatusBar")
local shade = dots.newShade(clip, fill, 120)
check("the shade rides the fill's moving end and grows back into it",
    shade.points.TOPRIGHT[1] == fill:GetStatusBarTexture() and shade.reverse and shade.width == 120)
reset()
clock = 1100
cast(MOONFIRE)
dots.paint(shade, "target", BOAR)
check("the shade measures the damage left against the mob's max HP",
    shade.max == secret and shade.value == 51)
dots.paint(shade, "target", nil)
check("no key, no shade", shade.value == 0)

dots.want("plates", false)
check("stops listening when no display wants DoTs", not dots.listening and next(dots.byMob) == nil)

if failed then
    print("dots_test: FAILED")
    os.exit(1)
end
print("dots_test: all passed")
