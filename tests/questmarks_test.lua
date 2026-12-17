local dir = arg[1]
local failed = false

local function check(label, ok)
    print((ok and "ok   " or "FAIL ") .. label)
    if not ok then
        failed = true
    end
end

local loaders = {}
local player = { level = 20, guid = "Creature-0-1-2-3-700-0001" }
local completed, log = {}, {}

UnitLevel = function() return player.level end
UnitRace = function() return "Human", "Human", 1 end
UnitClass = function() return "Warrior", "WARRIOR", 1 end
UnitName = function() return "Xivtest" end
UnitGUID = function() return player.guid end
UnitQuestTrivialLevelRange = function() return 5 end
C_Timer = { After = function() end }
C_QuestLog = {
    GetNumQuestLogEntries = function() return #log end,
    GetInfo = function(i) return { title = "Quest " .. log[i], questID = log[i], isHeader = false } end,
    IsQuestFlaggedCompleted = function(id) return completed[id] == true end,
    GetQuestTagInfo = function() return nil end,
    RequestLoadQuestByID = function() end,
}

local starts = {
    npc = { [700] = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 } },
    object = { [800] = { 11 } },
}
local quests = {
    [1] = { name = "Within Reach", requiredLevel = 22, questLevel = 22 },
    [2] = { name = "Too Far", requiredLevel = 25, questLevel = 25 },
    [3] = { name = "Next Step", requiredLevel = 18, questLevel = 20, preQuestSingle = { 50 } },
    [4] = { name = "Old Errand", requiredLevel = 18, questLevel = 20, preQuestSingle = { 51 } },
    [5] = { name = "Far Next Step", requiredLevel = 23, questLevel = 23, preQuestGroup = { 52, 50 } },
    [6] = { name = "Horde Only", requiredLevel = 22, questLevel = 22, requiredRaces = 2 },
    [7] = { name = "Open Now", requiredLevel = 18, questLevel = 20 },
    [8] = { name = "Done Already", requiredLevel = 22, questLevel = 22 },
    [9] = { name = "Small Favor", requiredLevel = 5, questLevel = 8, preQuestSingle = { 50 } },
    [10] = { name = "Daily Rounds", requiredLevel = 21, questLevel = 21, specialFlags = 1 },
    [11] = { name = "Sealed Letter", requiredLevel = 24, questLevel = 24 },
    [50] = { name = "Current Step" },
    [51] = { name = "Never Started" },
    [52] = { name = "Finished Step" },
}
completed[8], completed[52] = true, true
log[1] = 50

local function field(data)
    return setmetatable({}, { __index = function(_, key)
        return function(id) return data[id] and data[id][key] end
    end })
end
LibQuestieDB = {
    RequireContract = function(n) return n == 5 end,
    Enum = { sortKeys = { WARRIOR = -81, PALADIN = -141, HUNTER = -261, ROGUE = -162, PRIEST = -262, SHAMAN = -82,
        MAGE = -161, WARLOCK = -61, DRUID = -263, DEATHKNIGHT = -372, MONK = -395 },
        classKeys = { ALL_CLASSES = 1503 }, raceMaskById = { [1] = 1, [2] = 2 } },
    Quest = field(quests),
    Npc = { questStarts = function(id) return starts.npc[id] end },
    Object = { questStarts = function(id) return starts.object[id] end },
}

local ns = {
    isSecret = function() return false end,
    ask = function(fn, ...) return fn(...) end,
    on = function() end,
    onLoad = function(fn) loaders[#loaders + 1] = fn end,
}
assert(loadfile(dir .. "/QuestMarks.lua"))("XIVForever", ns)
for _, fn in ipairs(loaders) do
    fn()
end
local marks = ns.QuestMarks

local function titles(list)
    local names = {}
    for i, quest in ipairs(list) do
        names[i] = quest.title
    end
    return table.concat(names, " / ")
end

local function find(list, title)
    for _, quest in ipairs(list) do
        if quest.title == title then
            return quest
        end
    end
    return nil
end

check("with every kind off nothing is locked", titles(marks.locked("npc", 0, false, false)) == "")
local list = marks.locked("npc", 3, false, false)
check("level reach shows quests up to that many levels above you, nearest first",
    titles(list) == "Daily Rounds / Within Reach")
local reach = find(list, "Within Reach")
check("each one carries the level it needs and no other reason", reach.need == 22 and reach.after == nil
    and reach.state == "offer" and reach.kind == "side")
check("a repeatable one says so", find(list, "Daily Rounds").state == "again")

list = marks.locked("npc", 0, true, false)
check("chains show quests waiting on one you're on, naming it, even low ones",
    titles(list) == "Next Step / Small Favor" and list[1].after == "Current Step" and list[1].need == nil)
check("and flag the low ones", find(list, "Small Favor").low and not find(list, "Next Step").low)

list = marks.locked("npc", 0, false, true)
check("other prerequisites show quests waiting on one you haven't started", titles(list) == "Old Errand"
    and list[1].after == "Never Started")

list = marks.locked("npc", 3, true, false)
check("a quest locked twice shows only when both kinds are on", find(list, "Far Next Step") ~= nil
    and find(list, "Far Next Step").after == "Current Step" and find(list, "Far Next Step").need == 23)
check("never another race's quest, one done, one open to you now, or one too far above",
    find(list, "Horde Only") == nil and find(list, "Done Already") == nil and find(list, "Open Now") == nil
    and find(list, "Too Far") == nil)
check("a group prerequisite is met by its finished part and waits on the part you're on",
    find(marks.locked("npc", 3, false, false), "Far Next Step") == nil)

player.guid = "GameObject-0-1-2-3-800-0001"
check("objects give quests too", titles(marks.locked("npc", 5, false, false)) == "Sealed Letter")
player.guid = "Player-1-00000001"
check("and a unit that gives none has none", titles(marks.locked("npc", 5, true, true)) == "")

print(failed and "SOME FAILED" or "ALL PASSED")
os.exit(failed and 1 or 0)
