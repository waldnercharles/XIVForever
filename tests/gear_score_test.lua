local dir = arg[1]
local failed = false

local function eq(name, got, want)
    if got ~= want then
        failed = true
        print("FAIL " .. name .. ": expected " .. tostring(want) .. ", got " .. tostring(got))
    end
end

local function near(name, got, want, slack)
    if type(got) ~= "number" or math.abs(got - want) > slack then
        failed = true
        print("FAIL " .. name .. ": expected about " .. want .. ", got " .. tostring(got))
    end
end

INVSLOT_FIRST_EQUIPPED, INVSLOT_LAST_EQUIPPED = 1, 19
for index, name in ipairs({ "HEAD", "NECK", "SHOULDER", "BODY", "CHEST", "WAIST", "LEGS", "FEET", "WRIST", "HAND", "FINGER1", "FINGER2",
    "TRINKET1", "TRINKET2", "BACK", "MAINHAND", "OFFHAND", "RANGED", "TABARD" }) do
    _G["INVSLOT_" .. name] = index
end
Enum = { InventoryType = {}, TooltipDataType = { Item = 0 },
    ItemClass = { Weapon = 2, Armor = 4 },
    ItemArmorSubclass = { Generic = 0, Cloth = 1, Plate = 4, Shield = 6 },
    ItemWeaponSubclass = { Axe1H = 0, Axe2H = 1, Bows = 2, Guns = 3, Mace1H = 4, Mace2H = 5, Polearm = 6, Sword1H = 7, Sword2H = 8, Staff = 10,
        Unarmed = 13, Dagger = 15, Thrown = 16, Crossbow = 18, Wand = 19 } }
for index, name in ipairs({ "Head", "Neck", "Shoulder", "Body", "Chest", "Waist", "Legs", "Feet", "Wrist", "Hand", "Finger", "Trinket", "Weapon", "Shield",
    "Ranged", "Cloak", "2Hweapon", "Bag", "Tabard", "Robe", "Weaponmainhand", "Weaponoffhand", "Holdable", "Ammo", "Thrown", "Rangedright",
    "Quiver", "Relic" }) do
    Enum.InventoryType["Index" .. name .. "Type"] = index
end
local kinds = Enum.InventoryType

local worn, items, clock, class, level, line, points = {}, {}, 0, "WARRIOR", 60, nil, {}
local handlers, db, jobs, dual, bags, sets, applied = {}, {}, {}, true, {}, {}, 0
function UnitClass() return class, class end
function UnitLevel() return level end
function GetTime() return clock end
function CanDualWield() return dual end
function CopyTable(from)
    local to = {}
    for key, value in pairs(from) do
        to[key] = value
    end
    return to
end
function GetInventoryItemLink(_, slot) return worn[slot] end
function EquipmentManager_GetLocationData(location)
    return location > 100 and { isBags = true, bag = 0, slot = location - 100 } or { isPlayer = true, slot = location }
end
CR_HIT_MELEE, CR_HIT_RANGED, CR_HIT_SPELL = 6, 7, 8
local innate = 0
function GetCombatRatingBonus() return 0 end
function GetHitModifier() return innate end
function GetRangedHitModifier() return innate end
function GetSpellHitModifier() return innate end
GameTooltip, ItemRefTooltip = {}, {}
GREEN_FONT_COLOR, RED_FONT_COLOR, HIGHLIGHT_FONT_COLOR = { r = 0, g = 1, b = 0 }, { r = 1, g = 0, b = 0 }, { r = 1, g = 1, b = 1 }
function GameTooltip:AddLine(text, r, g) self.line, self.good = text, g > r end
local addLine = nil
TooltipDataProcessor = { AddTooltipPostCall = function(_, fn) addLine = fn end }
TooltipUtil = { GetDisplayedItem = function(tooltip) return nil, tooltip.link end }
C_Spell = { GetSpellName = function(id) return "spell" .. id end }
C_Container = { GetContainerItemLink = function(_, slot) return bags[slot] end }
C_EquipmentSet = { GetItemIDs = function(id) return sets[id].items end, GetItemLocations = function(id) return sets[id].places end,
    GetEquipmentSetInfo = function(id) return sets[id].name end }
C_PlayerInfo = { CanUseItem = function(link) return not items[link].barred end }
function strlenutf8(text) return #text end
function InCombatLockdown() return false end
C_Timer = { After = function(_, fn) fn() end }
local missing, wants = {}, {}
C_Item = {
    IsItemDataCachedByID = function(link) return not missing[link] end,
    RequestLoadItemDataByID = function(link) wants[#wants + 1] = link end,
    GetItemStats = function(link) return items[link] and items[link].stats end,
    GetItemInfoInstant = function(link)
        local item = items[link]
        return item and (item.id or link), nil, nil, nil, nil, item and item.class or 4, item and item.group or 0
    end,
    GetItemInventoryTypeByID = function(link) return items[link] and items[link].kind end,
    GetItemInfo = function(link)
        return link, link, 1, 1, items[link].need or 0, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, items[link].set
    end,
}

local ns = {
    sense = function(text) return text end,
    DEFAULTS = {},
    text = function(text, ...)
        local values = { ... }
        return (string.gsub(text, "%%(%d)", function(index) return tostring(values[tonumber(index)]) end))
    end,
    db = function() return db end,
    isSecret = function() return false end,
    on = function(event, fn) handlers[event] = fn end,
    talentLine = function() return line end,
    talentPoints = function() return points end,
    Background = { breathe = function() end, add = function(run) return run end, wake = function(run) jobs[#jobs + 1] = run end },
}
function ns.setting(key)
    if db[key] ~= nil then
        return db[key]
    end
    return ns.DEFAULTS[key]
end
for _, name in ipairs({ "Character", "Inventory", "Bank", "Shop", "Loot", "Rolls" }) do
    ns[name] = { apply = function() applied = applied + 1 end }
end
local pages = 0
ns.QuestPage = { draw = function() pages = pages + 1 end }
ns.DEFAULTS.gearMarks, ns.DEFAULTS.gearTip = true, true

local function load(name)
    assert(loadfile(dir .. "/" .. name))("XIVForever", ns)
end
load("GearWeights.lua")
load("GearEffects.lua")
load("GearCurves.lua")
load("GearChoice.lua")
load("GearItems.lua")
load("GearCurve.lua")
load("GearScore.lua")
local choice, curve, score = ns.GearChoice, ns.GearCurve, ns.GearScore

local builds, roles = 0, {}
for _, role in ipairs(choice.ROLES) do
    roles[role.key] = role
end
for name, list in pairs(ns.GEAR_BUILDS) do
    local first = 0
    for _, build in ipairs(list) do
        builds = builds + 1
        first = first + (build.first and 1 or 0)
        for stat in pairs(build.stats) do
            local read = stat:match("Dps$") ~= nil or stat:match("Procs$") ~= nil
            for _, names in pairs(score.STATS) do
                for _, other in ipairs(names) do
                    read = read or other == stat
                end
            end
            eq("the game's items have a name for " .. stat, read, true)
            local listed = stat:match("Procs$") ~= nil
            for _, other in ipairs(choice.STATS) do
                listed = listed or other == stat
            end
            eq("the settings can change " .. stat, listed, true)
        end
        local role = roles[build.role]
        eq(name .. " " .. build.key .. " has a role", role ~= nil, true)
        eq("only a healer has no hit cap", build.cap == nil, build.role == "healer")
        eq("and procs count for the others", role.procs == nil or build.stats[role.procs] > 0, true)
        eq("against their own power", role.power == nil or build.stats[role.power] > 0, true)
        local marks = curve.of(name, build.stats)
        local early = curve.of(name, choice.early(name, build))
        for index = 1, #marks do
            local kept = ns.GEAR_CURVES[name][build.key]
            near(name .. " " .. build.key .. " ships its curve, mark " .. index, kept.full[index] / marks[index], 1, 0.0001)
            near("and the one for lower levels", kept.early[index] / early[index], 1, 0.0001)
        end
        for index = 2, #marks do
            eq("the curve of " .. name .. " " .. build.key .. " rises at " .. index, marks[index] > marks[index - 1], true)
        end
        for _, at in ipairs({ 10, 37, 60, 95 }) do
            local index = math.floor(at / 5)
            local value = marks[index] + (marks[math.min(#marks, index + 1)] - marks[index]) * (at / 5 - index)
            near(name .. " " .. build.key .. " reads its own curve at " .. at, curve.levelOf(value, marks), at, 0.01)
        end
    end
    eq(name .. " has one build for a character without talents", first, 1)
    eq(name .. " starts on the role of its talents", ns.DEFAULTS[choice.key(name)], choice.AUTO)
end
eq("every talent tree has weights, and four builds beyond them", builds, 27 - 1 + 4)
eq("a value past the curve's end goes on in a straight line", curve.levelOf(30, { 10, 20 }), 15)
eq("nothing is worth nothing", curve.levelOf(-5, { 10, 20 }), 0)

for tick = 0, choice.MOST do
    eq("tick " .. tick .. " comes back from its weight", choice.tickOf(choice.weightAt(tick)), tick)
end
eq("the last tick is 30", choice.weightAt(choice.MOST), 30)

local WEIGHTS = { Strength = 2, AttackPower = 1, HasteRating = -1, MainHandDps = 3, OffHandDps = 1 }
local function two()
    ns.GEAR_BUILDS.WARRIOR = { { key = "arms", line = 26, role = "melee", stats = WEIGHTS }, { key = "guard", line = 257, role = "tank", first = true, stats = { Agility = 1 } } }
end
two()
ns.GEAR_CURVES.WARRIOR = { arms = {}, guard = {} }
local function later()
    clock = clock + 1
    while #jobs > 0 do
        table.remove(jobs)()
    end
    clock = clock + 1
end
curve.of = function() return { 100, 200, 400 } end
curve.LEVELS = { first = 10, step = 10, count = 3 }

line = 26
eq("the first look has no number yet", score.now().points, nil)
later()
eq("nothing worn scores nothing", score.now().points, 0)
eq("the role goes by the talents", score.now().build.name, "Melee DPS")
items.belt = { kind = kinds.IndexWaistType, stats = { ITEM_MOD_STRENGTH_SHORT = 30, ITEM_MOD_ATTACK_POWER_SHORT = 40, ITEM_MOD_STAMINA_SHORT = 99 } }
items.sword = { kind = kinds.IndexWeaponType, class = 2, group = 7, stats = { ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 50 } }
items.dagger = { kind = kinds.IndexWeaponType, class = 2, group = 15, stats = { ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 60 } }
items.axe = { kind = kinds.Index2HweaponType, class = 2, group = 1, stats = { ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 60 } }
items.robe = { kind = kinds.IndexRobeType, group = 1, stats = { ITEM_MOD_STRENGTH_SHORT = 75 } }
items.cursed = { kind = kinds.IndexChestType, group = 4, stats = { ITEM_MOD_HASTE_RATING_SHORT = 10 } }
items.small = { kind = kinds.IndexFingerType, stats = { ITEM_MOD_STRENGTH_SHORT = 5 } }
items.large = { kind = kinds.IndexFingerType, stats = { ITEM_MOD_STRENGTH_SHORT = 20 } }
items.medium = { kind = kinds.IndexFingerType, stats = { ITEM_MOD_STRENGTH_SHORT = 10 } }
items.potion = { kind = 0, stats = {} }

local function now()
    clock = clock + 1
    return score.now().points
end
worn[6] = "belt"
eq("a value on the curve is ten points per item level", now(), 100)
worn[16] = "sword"
eq("a weapon counts for the hand that holds it", now(), 225)
worn[17] = "sword"
eq("the other hand counts for less", now(), 250)
worn[5] = "robe"
eq("the curve goes on past its end", now(), 325)
worn = { [5] = "cursed" }
eq("a stat that hurts can't go below nothing", now(), 0)
worn = { [5] = "unknown" }
eq("an item the game hasn't loaded counts for nothing", now(), 0)

items.late = items.belt
worn, missing.late = { [6] = "late" }, true
now()
now()
eq("the game is asked once for an item it hasn't loaded", table.concat(wants, " "), "late")
missing.late = nil
applied = 0
handlers.ITEM_DATA_LOAD_RESULT(nil, "robe", true)
eq("another item's arrival changes nothing", applied, 0)
handlers.ITEM_DATA_LOAD_RESULT(nil, "late", true)
eq("its own repaints the windows", applied, 6)
eq("and the quest page", pages, 1)
eq("and then it counts", now(), 100)

local function gain(link, only)
    clock = clock + 1
    local value = score.gain(link, only)
    return value and math.floor(value + 0.5)
end
worn = { [11] = "small", [12] = "large" }
eq("a ring replaces the worse of the two", gain("medium"), 10)
eq("or the one in the slot asked for", gain("medium", 12), -20)
worn = { [16] = "sword", [17] = "sword" }
eq("a two-handed weapon costs both hands", gain("axe"), 180 - 200)
eq("a one-handed weapon goes where it helps most", gain("dagger"), 30)
dual = false
worn = { [16] = "axe" }
eq("without dual wield only the main hand counts", gain("dagger"), 0)
items.orb = { kind = kinds.IndexHoldableType, stats = { ITEM_MOD_STRENGTH_SHORT = 100 } }
eq("an off hand costs the two-handed weapon", gain("orb"), 200 - 180)
dual = true
eq("a potion has no slot", gain("potion"), nil)
items.robe.barred = true
eq("an item you can't use has no gain", gain("robe"), nil)
items.robe.need, level = 61, 60
eq("unless you'll grow into it", gain("robe"), 150)
eq("but it gets no arrow before that", score.raises("robe"), false)
items.robe.barred, items.robe.need = nil, nil
clock = clock + 1
eq("an upgrade gets the arrow", score.raises("robe"), true)
db.gearMarks = false
eq("unless arrows are off", score.raises("robe"), false)
eq("an empty slot gets none", score.raises(nil), false)
db.gearMarks = nil
items.shield = { kind = kinds.IndexShieldType, group = 6, barred = true, need = 61, stats = { ITEM_MOD_STRENGTH_SHORT = 100 } }
items.wand = { kind = kinds.IndexRangedrightType, class = 2, group = 19, barred = true, need = 61, stats = { ITEM_MOD_STRENGTH_SHORT = 100 } }
worn = {}
eq("a warrior grows into a shield", gain("shield"), 200)
eq("but never into a wand", gain("wand"), nil)

worn = { [6] = "belt" }
clock = clock + 1
GameTooltip.link = "robe"
handlers.PLAYER_LOGIN()
addLine(GameTooltip)
eq("a tooltip shows what the score would gain", GameTooltip.line, "Gear score: +125")
eq("in green", GameTooltip.good, true)
GameTooltip.link, GameTooltip.line = "belt", nil
addLine(GameTooltip)
eq("but not on what you wear", GameTooltip.line, nil)
GameTooltip.link, db.gearTip = "robe", false
addLine(GameTooltip)
eq("nor when it's off", GameTooltip.line, nil)
db.gearTip = nil

items.rags = { kind = kinds.IndexFeetType, stats = { Armor = 12 } }
items.boots = { kind = kinds.IndexFeetType, stats = { Armor = 40 } }
items.pair = { kind = kinds.IndexFeetType, stats = { Armor = 40 } }
items.swift = { kind = kinds.IndexFeetType, stats = { ITEM_MOD_STRENGTH_SHORT = 5 } }
items.charm = { kind = kinds.IndexTrinketType, stats = {} }
items.token = { kind = kinds.IndexTrinketType, stats = {} }
score.STATS.RESISTANCE0_NAME = score.STATS.RESISTANCE0_NAME or { "Armor" }
for _, name in ipairs({ "rags", "boots", "pair" }) do
    items[name].stats = { RESISTANCE0_NAME = items[name].stats.Armor }
end
local function raises(link)
    clock = clock + 1
    return score.raises(link)
end
local function tipOn(link)
    clock = clock + 1
    GameTooltip.link, GameTooltip.line = link, nil
    addLine(GameTooltip)
    return GameTooltip.line
end
worn = {}
eq("armor your role doesn't count still fills an empty slot", raises("rags"), true)
eq("so does a trinket without stats", raises("charm"), true)
eq("and the tooltip says so", tipOn("rags"), "Gear score: +0 (fills an empty slot)")
eq("in green", GameTooltip.good, true)
worn = { [8] = "rags", [13] = "charm", [14] = "charm" }
eq("more armor wins when the stats are equal", raises("boots"), true)
eq("and the tooltip says that", tipOn("boots"), "Gear score: +0 (more armor)")
eq("a trinket as bare as the worn ones gets no arrow", raises("token"), false)
worn = { [8] = "boots" }
eq("less armor gets no arrow", raises("rags"), false)
eq("nor does the same armor", raises("pair"), false)
eq("nor a word in the tooltip", tipOn("pair"), "Gear score: +0")
eq("a stat beats any armor", raises("swift"), true)
worn = { [8] = "swift" }
eq("and armor never beats a stat", raises("boots"), false)
items.stick = { kind = kinds.IndexRangedType, class = 2, group = 2, stats = { ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 1.4 } }
items.bow = { kind = kinds.IndexRangedType, class = 2, group = 2, stats = { ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 1.9 } }
worn = { [18] = "stick" }
eq("a weapon with more damage wins though your role doesn't count it", raises("bow"), true)
eq("and the tooltip says why", tipOn("bow"), "Gear score: +0 (more weapon damage)")
worn = { [18] = "bow" }
eq("less damage gets no arrow", raises("stick"), false)
worn = {}
clock = clock + 1
local prizes = { { link = "rags" }, { link = "boots" }, { link = "swift", cannot = true }, {} }
score.markBest(prizes)
eq("only the best reward you can use is marked", tostring(prizes[1].upgrade) .. tostring(prizes[2].upgrade) .. tostring(prizes[3].upgrade), "niltruenil")
worn = { [6] = "belt" }

bags[3], items["item:7"] = "robe", { kind = kinds.IndexNeckType, stats = { ITEM_MOD_STRENGTH_SHORT = 25 } }
sets[1] = { items = { [5] = "saved", [6] = "belt", [2] = 7, [4] = 0 }, places = { [5] = 103, [6] = 6, [2] = -1, [4] = 1 } }
for slot, item in pairs({ [5] = 1, [6] = 2 }) do
    sets[1].items[slot] = item
end
eq("a gear set scores its own items, in your bags, worn or lost", score.ofSet(1), 250)

line = nil
handlers.PLAYER_TALENT_UPDATE()
eq("new talents repaint every window", applied > 5, true)
later()
eq("without talents the class's usual role counts", score.now().build.stats.Agility, 1)
line = 26
choice.forget()
level = 30
local early = choice.current()[1].stats
near("below 60 stamina counts too", early.Stamina, 0.8, 0.001)
eq("but spirit doesn't for a warrior", early.Spirit, nil)
level = 60

db[choice.key("WARRIOR")] = "tank"
choice.forget()
eq("another role can be picked", choice.current()[1].stats.Agility, 1)
db[choice.key("WARRIOR")] = "own"
choice.forget()
near("your own weights start from the talents'", choice.current()[1].stats.Strength, 1, 0.001)
db[choice.statKey("WARRIOR", "Strength")] = choice.tickOf(3)
db[choice.statKey("WARRIOR", "HitRating")] = choice.tickOf(10)
choice.forget()
eq("and change a stat at a time", choice.current()[1].stats.Strength, 3)
eq("ratings are set per percent", choice.current()[1].stats.HitRating, nil)

db[choice.key("WARRIOR")] = nil
ns.GEAR_BUILDS.WARRIOR = { { key = "arms", line = 134, role = "melee", first = true, stats = { Agility = 1 } }, { key = "guard", line = 134, role = "tank", stats = { Stamina = 1 } } }
ns.GEAR_CURVES.WARRIOR = { arms = { full = { 100, 200, 400 } }, guard = { full = { 100, 200, 400 } } }
items.hide = { kind = kinds.IndexChestType, stats = { ITEM_MOD_STAMINA_SHORT = 100, ITEM_MOD_AGILITY_SHORT = 20 } }
items.claws = { kind = kinds.IndexHandType, stats = { ITEM_MOD_AGILITY_SHORT = 150 } }
line, worn = 134, { [5] = "hide" }
choice.forget()
eq("two roles on one tree: the gear decides", now(), 100)
eq("and the name says which", score.now().build.name, "Tank")
worn[10] = "claws"
eq("other gear picks the other", now(), 170)
eq("under its own name", score.now().build.name, "Melee DPS")

local marks = { full = { 100, 200, 400 } }
ns.GEAR_BUILDS.WARRIOR = { { key = "arms", line = 26, role = "melee", first = true, stats = { Agility = 1 } }, { key = "fury", line = 256, role = "melee", stats = { Agility = 2 } },
    { key = "shock", line = 257, role = "melee", other = true, stats = { Agility = 3 } }, { key = "guard", line = 257, role = "tank", stats = { Stamina = 1 } } }
ns.GEAR_CURVES.WARRIOR = { arms = marks, fury = marks, shock = marks, guard = marks }
line, points = 257, { { line = 26, spent = 0 }, { line = 256, spent = 5 }, { line = 257, spent = 20 } }
choice.forget()
eq("a tree's odd build is never its automatic role", choice.current()[1].name, "Tank")
db[choice.key("WARRIOR")] = "melee"
choice.forget()
eq("but it stands in when you ask for its role", choice.current()[1].stats.Agility, 3)
points[3].spent = 0
choice.forget()
eq("a role takes the build with the most points", choice.current()[1].stats.Agility, 2)
points[2].spent = 0
choice.forget()
eq("or the usual one without any", choice.current()[1].stats.Agility, 1)
local named = {}
for index, plan in ipairs(choice.plans()) do
    named[index] = plan.key .. "=" .. plan.name
end
eq("every role of the class is offered", table.concat(named, " "), "tank=Tank melee=Melee DPS")
eq("a set named after a role counts for that role", choice.named("Tank")[1].role, "tank")
eq("one with a name of its own counts for yours", choice.named("Sunday best"), nil)
for _, role in ipairs(choice.ROLES) do
    eq("the game takes the set name " .. role.set, #role.set <= choice.LONGEST, true)
end
db[choice.key("WARRIOR")], points = nil, {}

ns.GEAR_ENCHANTS[9001], ns.GEAR_ENCHANTS[9002] = "A10Q20", "z4"
ns.GEAR_EFFECTS.fang, ns.GEAR_EFFECTS.sash = "d3", "Q10"
ns.GEAR_BONUSES[77] = "2:A5 3:Q10"
ns.GEAR_BUILDS.WARRIOR = { { key = "arms", line = 26, role = "melee", first = true, cap = { at = 8, past = 0.5 },
    stats = { Strength = 1, HitRating = 2, MeleeProcs = 4, MainHandDps = 3 } } }
line = 26
local function total(links, bare)
    choice.forget()
    clock = clock + 1
    return score.total(links, choice.current()[1], bare)
end
items["item:1:9001"] = { kind = kinds.IndexChestType, stats = { ITEM_MOD_STRENGTH_SHORT = 7 } }
eq("an enchant counts, hit and all", total({ [5] = "item:1:9001" }), 7 + 10 + 40)
eq("but not when two items are compared", total({ [5] = "item:1:9001" }, true), 7)
items["item:2:9002"] = { kind = kinds.IndexWeaponType, class = 2, group = 7, stats = { ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 10 } }
eq("weapon damage counts for the hand", total({ [16] = "item:2:9002" }), 42)
items.fang = { kind = kinds.IndexTrinketType, stats = {} }
eq("a proc counts by its damage per second", total({ [13] = "fang" }), 12)
items.sash = { kind = kinds.IndexWaistType, stats = {} }
eq("hit the game doesn't list counts too", total({ [6] = "sash" }), 20)
for index, name in ipairs({ "one", "two", "three" }) do
    items[name] = { id = name, kind = kinds.IndexLegsType, set = 77, stats = { ITEM_MOD_STRENGTH_SHORT = index } }
end
eq("one piece of a set brings no bonus", total({ [5] = "one" }), 1)
eq("two bring the first", total({ [5] = "one", [6] = "two" }), 3 + 5)
eq("three both", total({ [5] = "one", [6] = "two", [7] = "three" }), 6 + 5 + 20)
eq("the same piece twice counts once", total({ [11] = "one", [12] = "one" }), 2)
items.eagle = { kind = kinds.IndexHeadType, stats = { ITEM_MOD_HIT_RATING_SHORT = 60 } }
items.hawk = { kind = kinds.IndexHandType, stats = { ITEM_MOD_HIT_RATING_SHORT = 40 } }
eq("hit counts in full up to the cap", total({ [1] = "eagle" }), 120)
eq("and for less past it", total({ [1] = "eagle", [10] = "hawk" }), 80 * 2 + 20 * 0.5)
innate = 5
handlers.PLAYER_TALENT_UPDATE()
eq("hit from talents fills the cap first", total({ [1] = "eagle", [10] = "hawk" }), 30 * 2 + 70 * 0.5)
innate, level = 0, 50
handlers.PLAYER_TALENT_UPDATE()
eq("enemies of your own level need less", total({ [1] = "eagle" }), 50 * 2 + 10 * 0.5)
level = 60
two()
ns.GEAR_CURVES.WARRIOR = { arms = marks, guard = marks }
line, worn = 26, {}
handlers.PLAYER_TALENT_UPDATE()

PawnIsInitialized = true
function PawnGetAllScalesEx()
    return { { Name = "Mine", LocalizedName = "My scale", IsVisible = true }, { Name = "Other", LocalizedName = "Other", IsVisible = false } }
end
function PawnGetAllStatValues() return { Strength = 1, Ap = 0.5, Rap = 0.2, HitRating = 20, MeleeDps = 4, Dps = 1, SpellDamage = 2 } end
db[choice.key("WARRIOR")] = "pawn:Mine"
choice.forget()
local pawn = choice.current()[1]
eq("a Pawn scale keeps its name", pawn.name, "My scale")
near("melee attack power leaves out what counts as ranged", pawn.stats.AttackPower, 0.3, 0.001)
eq("Pawn's ratings are per percent", pawn.stats.HitRating, 2)
eq("a weapon takes its plain and its melee value", pawn.stats.MainHandDps, 5)
local labels = {}
for _, value in ipairs(choice.values()) do
    labels[#labels + 1] = value.value
end
eq("the choices are the role of the talents, the roles, the scales Pawn shows and your own", table.concat(labels, " "), "auto tank melee pawn:Mine own")
db[choice.key("WARRIOR")] = "pawn:Gone"
choice.forget()
eq("a scale that's gone falls back to the talents", choice.current()[1].name, "Melee DPS")

if failed then
    os.exit(1)
end
print("ok")
