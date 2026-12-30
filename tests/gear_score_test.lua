local dir = arg[1]
local failed = false

local function eq(name, got, want)
    if got ~= want then
        failed = true
        print("FAIL " .. name .. ": expected " .. tostring(want) .. ", got " .. tostring(got))
    end
end

INVSLOT_FIRST_EQUIPPED, INVSLOT_LAST_EQUIPPED, INVSLOT_MAINHAND, INVSLOT_OFFHAND, INVSLOT_RANGED = 1, 19, 16, 17, 18
local worn, stats, line, level = {}, {}, 1, 60
function UnitLevel() return level end
function GetInventoryItemLink(_, slot) return worn[slot] end
C_Item = { GetItemStats = function(link) return stats[link] end }
local ns = { talentLine = function() return line end }
for _, name in ipairs({ "GearWeights.lua", "GearScore.lua" }) do
    assert(loadfile(dir .. "/" .. name))("XIVForever", ns)
end
local score = ns.GearScore

local lines = 0
for tree, data in pairs(ns.GEAR_WEIGHTS) do
    lines = lines + 1
    for index = 2, #data.curve do
        eq("the curve of " .. tree .. " rises at " .. index, data.curve[index] > data.curve[index - 1], true)
    end
    for name in pairs(data.stats) do
        local read = name:match("Dps$") ~= nil
        for _, names in pairs(score.STATS) do
            for _, other in ipairs(names) do
                read = read or other == name
            end
        end
        eq("the game's items have a name for " .. name, read, true)
    end
end
eq("every talent tree has weights", lines, 27)

ns.GEAR_LEVELS = { first = 10, step = 10 }
ns.GEAR_WEIGHTS = {
    [1] = { stats = { Strength = 2, AttackPower = 1, HasteRating = -1, MainHandDps = 3, OffHandDps = 1 }, curve = { 100, 200, 400 } },
    [2] = { stats = { Intellect = 1, SpellDamage = 1, HealingPower = 2 }, curve = { 50, 100, 150 } },
}
eq("nothing worn scores nothing", score.worn(), 0)
stats.belt = { ITEM_MOD_STRENGTH_SHORT = 30, ITEM_MOD_ATTACK_POWER_SHORT = 40, ITEM_MOD_STAMINA_SHORT = 99 }
worn[6] = "belt"
eq("a value on the curve is its item level", score.worn(), 10)
stats.sword = { ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 50 }
worn[16] = "sword"
eq("a weapon counts for the hand that holds it", score.worn(), 22.5)
worn[17] = "sword"
eq("the other hand counts for less", score.worn(), 25)
stats.robe = { ITEM_MOD_STRENGTH_SHORT = 75 }
worn[5] = "robe"
eq("the curve goes on past its end", score.worn(), 32.5)
line = 2
eq("other talents see other stats", score.worn(), 0)
stats.robe = { ITEM_MOD_SPELL_POWER_SHORT = 25 }
eq("spell power counts as damage and healing", score.worn(), 15)
level = 59
eq("the weights only hold at level 60", score.worn(), nil)
level = 60
line, worn = 1, { [5] = "cursed" }
stats.cursed = { ITEM_MOD_HASTE_RATING_SHORT = 10 }
eq("a stat that hurts can't go below nothing", score.worn(), 0)
stats.cursed = nil
eq("an item the game hasn't loaded counts for nothing", score.worn(), 0)
line = nil
eq("without talents there's no score", score.worn(), nil)

if failed then
    os.exit(1)
end
print("ok")
