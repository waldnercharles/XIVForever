local dir = arg[1]
local failed = false

local function check(label, ok)
    print((ok and "ok   " or "FAIL ") .. label)
    if not ok then
        failed = true
    end
end

local art = { [1429] = true, [1436] = true }
local here = { map = 1429, x = 0.4, y = 0.6 }
C_Map = {
    GetBestMapForUnit = function() return here.map end,
    GetMapArtLayers = function(map)
        if not art[map] then
            return {}
        end
        return { { layerWidth = 1002, layerHeight = 668, tileWidth = 256, tileHeight = 256 } }
    end,
    GetPlayerMapPosition = function() return { GetXY = function() return here.x, here.y end } end,
}
local giver = { exists = true, guid = "Creature-0-1-2-3-4-5", player = false, self = false }
UnitExists = function() return giver.exists end
UnitIsUnit = function() return giver.self end
UnitIsPlayer = function() return giver.player end
UnitGUID = function() return giver.guid end

local quests = {
    [1] = { zone = 12, objectives = { { { 100 }, { 101 } } } },
    [2] = { zone = 1581, objectives = { { { 639 } } } },
    [3] = { zone = 40, objectives = { { { 102 } } } },
    [4] = { zone = 12, objectives = { nil, nil, { { 900 } } } },
    [5] = { zone = 12, objectives = { nil, nil, { { 901 } } } },
    [6] = { zone = 12, objectives = {} },
    [7] = { zone = -101, objectives = { { { 103 } } } },
}
local npcs = {
    [100] = { rank = 0, zone = 40, spawns = { [40] = { { 20, 30 }, { 40, 50 }, { -1, -1 } } } },
    [101] = { rank = 4, zone = 40, spawns = { [40] = { { 60, 70 } } } },
    [102] = { rank = 1, zone = 40, spawns = { [40] = { { 50, 50 } } } },
    [639] = { rank = 1, zone = 1581, spawns = { [1581] = { { -1, -1 } } } },
    [103] = { rank = 0, zone = 1581, spawns = {} },
    [200] = { rank = 0, zone = 12, spawns = { [12] = { { 10, 10 } } } },
}
local drops = { [900] = { 200 }, [901] = { 1, 2, 3, 4 } }

local ns = {
    isSecret = function() return false end,
    QUEST_SCREENS = { [1581] = 131833 },
    QUEST_MAPS = { [12] = 1429, [40] = 1436 },
    QuestMarks = { db = {
        Quest = {
            objectives = function(id) return quests[id] and quests[id].objectives end,
            zoneOrSort = function(id) return quests[id] and quests[id].zone end,
        },
        Npc = {
            rank = function(id) return npcs[id] and npcs[id].rank end,
            zoneID = function(id) return npcs[id] and npcs[id].zone end,
            spawns = function(id) return npcs[id] and npcs[id].spawns end,
        },
        Item = { npcDrops = function(id) return drops[id] end },
    } },
}
assert(loadfile(dir .. "/QuestScene.lua"))("XIVForever", ns)
local scene = ns.QuestScene

local plan = scene.compose(1)
check("a quest's foe is its strongest kill target, beside the quest giver", plan.target == 101 and plan.giver
    and not plan.solo)
check("over the map of the zone where it lives, at its spawn", plan.map == 1436 and plan.x == 0.6 and plan.y == 0.7)

plan = scene.compose(3)
check("an elite foe stands alone", plan.solo == 102 and not plan.giver and not plan.target)

plan = scene.compose(2)
check("a dungeon quest shows the dungeon's loading screen", plan.screen == 131833 and plan.map == nil
    and plan.solo == 639)

plan = scene.compose(7)
check("a quest filed under a sort finds the dungeon by where its foe lives", plan.screen == 131833
    and plan.target == 103 and plan.giver)

plan = scene.compose(4)
check("an item one foe drops brings that foe", plan.target == 200 and plan.map == 1429 and plan.x == 0.1)

plan = scene.compose(5)
check("an item many foes drop brings none, and the map is where you stand", plan.target == nil and plan.giver
    and plan.map == 1429 and plan.x == 0.4 and plan.y == 0.6)

plan = scene.compose(6)
check("a quest with no foe shows the quest giver over the map where you stand", plan.giver and plan.target == nil
    and plan.map == 1429)

local oldSpawns = npcs[100].spawns
npcs[100].spawns = { [40] = { { -1, -1 } } }
npcs[101].spawns = {}
plan = scene.compose(1)
check("a foe with no spot on a map falls back to where you stand", plan.map == 1429 and plan.x == 0.4)
npcs[100].spawns = oldSpawns

giver.guid = "GameObject-0-1-2-3-4-5"
plan = scene.compose(6)
check("an object never stands in as the quest giver", not plan.giver and plan.map == 1429)
giver.guid = "Creature-0-1-2-3-4-5"

giver.self = true
here.map = 9999
plan = scene.compose(6)
check("with nothing to show there is no banner", plan == nil)
giver.self = false
here.map = 1429

ns.QuestMarks.db = nil
plan = scene.compose(1)
check("without QuestieDB the quest giver stands over the map where you stand", plan.giver and plan.target == nil
    and plan.map == 1429)

if failed then
    print("SOME FAILED")
    os.exit(1)
end
print("ALL PASSED")
