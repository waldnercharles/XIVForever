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

local worn, items, clock, class, level, line = {}, {}, 0, "WARRIOR", 60, nil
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
GameTooltip, ItemRefTooltip = {}, {}
GREEN_FONT_COLOR, RED_FONT_COLOR, HIGHLIGHT_FONT_COLOR = { r = 0, g = 1, b = 0 }, { r = 1, g = 0, b = 0 }, { r = 1, g = 1, b = 1 }
function GameTooltip:AddLine(text, r, g) self.line, self.good = text, g > r end
local addLine = nil
TooltipDataProcessor = { AddTooltipPostCall = function(_, fn) addLine = fn end }
TooltipUtil = { GetDisplayedItem = function(tooltip) return nil, tooltip.link end }
C_Spell = { GetSpellName = function(id) return "spell" .. id end }
C_Container = { GetContainerItemLink = function(_, slot) return bags[slot] end }
C_EquipmentSet = { GetItemIDs = function(id) return sets[id].items end, GetItemLocations = function(id) return sets[id].places end }
C_PlayerInfo = { CanUseItem = function(link) return not items[link].barred end }
function InCombatLockdown() return false end
C_Timer = { After = function(_, fn) fn() end }
local missing, wants = {}, {}
C_Item = {
    IsItemDataCachedByID = function(link) return not missing[link] end,
    RequestLoadItemDataByID = function(link) wants[#wants + 1] = link end,
    GetItemStats = function(link) return items[link] and items[link].stats end,
    GetItemInfoInstant = function(link)
        local item = items[link]
        return item and link, nil, nil, nil, nil, item and item.class or 4, item and item.group or 0
    end,
    GetItemInventoryTypeByID = function(link) return items[link] and items[link].kind end,
    GetItemInfo = function(link) return link, link, 1, 1, items[link].need or 0 end,
}

local ns = {
    DEFAULTS = {},
    text = function(text, ...)
        local values = { ... }
        return (string.gsub(text, "%%(%d)", function(index) return tostring(values[tonumber(index)]) end))
    end,
    db = function() return db end,
    isSecret = function() return false end,
    on = function(event, fn) handlers[event] = fn end,
    talentLine = function() return line end,
    talentTrees = function() return { { skillLineID = 134, displayName = "Feral" }, { skillLineID = 26, displayName = "Arms" }, { skillLineID = 267, displayName = "Protection" } } end,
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
ns.DEFAULTS.gearMarks, ns.DEFAULTS.gearTip = true, true

local function load(name)
    assert(loadfile(dir .. "/" .. name))("XIVForever", ns)
end
load("GearWeights.lua")
load("GearCurves.lua")
load("GearChoice.lua")
load("GearItems.lua")
load("GearCurve.lua")
load("GearScore.lua")
local choice, curve, score = ns.GearChoice, ns.GearCurve, ns.GearScore

local builds = 0
for name, list in pairs(ns.GEAR_BUILDS) do
    local first = 0
    for _, build in ipairs(list) do
        builds = builds + 1
        first = first + (build.first and 1 or 0)
        for stat in pairs(build.stats) do
            local read = stat:match("Dps$") ~= nil
            for _, names in pairs(score.STATS) do
                for _, other in ipairs(names) do
                    read = read or other == stat
                end
            end
            eq("the game's items have a name for " .. stat, read, true)
            local listed = false
            for _, other in ipairs(choice.STATS) do
                listed = listed or other == stat
            end
            eq("the settings can change " .. stat, listed, true)
        end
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
    eq(name .. " starts on its talents", ns.DEFAULTS[choice.key(name)], choice.TALENTS)
end
eq("every talent tree has weights, and four builds beyond them", builds, 27 - 1 + 4)
eq("a value past the curve's end goes on in a straight line", curve.levelOf(30, { 10, 20 }), 15)
eq("nothing is worth nothing", curve.levelOf(-5, { 10, 20 }), 0)

for tick = 0, choice.MOST do
    eq("tick " .. tick .. " comes back from its weight", choice.tickOf(choice.weightAt(tick)), tick)
end
eq("the last tick is 30", choice.weightAt(choice.MOST), 30)

local WEIGHTS = { Strength = 2, AttackPower = 1, HasteRating = -1, MainHandDps = 3, OffHandDps = 1 }
ns.GEAR_BUILDS.WARRIOR = { { key = "arms", line = 26, stats = WEIGHTS }, { key = "fury", line = 256, first = true, stats = { Agility = 1 } } }
ns.GEAR_CURVES.WARRIOR = { arms = {}, fury = {} }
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
eq("the first look has no number yet", score.now().level, nil)
later()
eq("nothing worn scores nothing", score.now().level, 0)
eq("the build goes by the talents", score.now().build.name, "Arms")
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
    return score.now().level
end
worn[6] = "belt"
eq("a value on the curve is its item level", now(), 10)
worn[16] = "sword"
eq("a weapon counts for the hand that holds it", now(), 22.5)
worn[17] = "sword"
eq("the other hand counts for less", now(), 25)
worn[5] = "robe"
eq("the curve goes on past its end", now(), 32.5)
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
eq("and then it counts", now(), 10)

local function gain(link, only)
    clock = clock + 1
    return (score.gain(link, only))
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
eq("a tooltip shows what the score would gain", GameTooltip.line, "Gear score: +12.5")
eq("in green", GameTooltip.good, true)
GameTooltip.link, GameTooltip.line = "belt", nil
addLine(GameTooltip)
eq("but not on what you wear", GameTooltip.line, nil)
GameTooltip.link, db.gearTip = "robe", false
addLine(GameTooltip)
eq("nor when it's off", GameTooltip.line, nil)
db.gearTip = nil

bags[3], items["item:7"] = "robe", { kind = kinds.IndexNeckType, stats = { ITEM_MOD_STRENGTH_SHORT = 25 } }
sets[1] = { items = { [5] = "saved", [6] = "belt", [2] = 7, [4] = 0 }, places = { [5] = 103, [6] = 6, [2] = -1, [4] = 1 } }
for slot, item in pairs({ [5] = 1, [6] = 2 }) do
    sets[1].items[slot] = item
end
eq("a gear set scores its own items, in your bags, worn or lost", score.ofSet(1), 25)

line = nil
handlers.PLAYER_TALENT_UPDATE()
eq("new talents repaint every window", applied > 5, true)
later()
eq("without talents the class's usual build counts", score.now().build.stats.Agility, 1)
line = 26
choice.forget()
level = 30
local early = choice.current()[1].stats
near("below 60 stamina counts too", early.Stamina, 0.8, 0.001)
eq("but spirit doesn't for a warrior", early.Spirit, nil)
level = 60

db[choice.key("WARRIOR")] = "fury"
choice.forget()
eq("another build can be picked", choice.current()[1].stats.Agility, 1)
db[choice.key("WARRIOR")] = "own"
choice.forget()
near("your own weights start from the talents'", choice.current()[1].stats.Strength, 1, 0.001)
db[choice.statKey("WARRIOR", "Strength")] = choice.tickOf(3)
db[choice.statKey("WARRIOR", "HitRating")] = choice.tickOf(10)
choice.forget()
eq("and change a stat at a time", choice.current()[1].stats.Strength, 3)
eq("ratings are set per percent", choice.current()[1].stats.HitRating, nil)

db[choice.key("WARRIOR")] = nil
ns.GEAR_BUILDS.WARRIOR = { { key = "arms", line = 134, spell = 768, first = true, stats = { Agility = 1 } }, { key = "fury", line = 134, spell = 5487, stats = { Stamina = 1 } } }
ns.GEAR_CURVES.WARRIOR = { arms = { full = { 100, 200, 400 } }, fury = { full = { 100, 200, 400 } } }
items.hide = { kind = kinds.IndexChestType, stats = { ITEM_MOD_STAMINA_SHORT = 100, ITEM_MOD_AGILITY_SHORT = 20 } }
items.claws = { kind = kinds.IndexHandType, stats = { ITEM_MOD_AGILITY_SHORT = 150 } }
line, worn = 134, { [5] = "hide" }
choice.forget()
eq("two builds on one tree: the gear decides", now(), 10)
eq("and the name says which", score.now().build.name, "Feral (spell5487)")
worn[10] = "claws"
eq("other gear picks the other", now(), 17)
eq("under its own name", score.now().build.name, "Feral (spell768)")
ns.GEAR_BUILDS.WARRIOR = { { key = "arms", line = 26, stats = WEIGHTS }, { key = "fury", line = 256, first = true, stats = { Agility = 1 } } }
line = 26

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
eq("the choices are the talents, the builds, the scales Pawn shows and your own", table.concat(labels, " "), "talents arms fury pawn:Mine own")
db[choice.key("WARRIOR")] = "pawn:Gone"
choice.forget()
eq("a scale that's gone falls back to the talents", choice.current()[1].name, "Arms")

if failed then
    os.exit(1)
end
print("ok")
