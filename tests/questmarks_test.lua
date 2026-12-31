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
local skills, factions, spells = {}, {}, {}
local calendar = { now = { year = 2026, month = 12, monthDay = 28, hour = 21, minute = 0 }, shown = { year = 2026, month = 12 }, days = {},
    hidden = {}, time = 1000, reads = 0, opened = 0 }
local handlers = {}

UnitLevel = function() return player.level end
UnitRace = function() return "Human", "Human", 1 end
UnitClass = function() return "Warrior", "WARRIOR", 1 end
UnitName = function() return "Xivtest" end
UnitGUID = function() return player.guid end
UnitQuestTrivialLevelRange = function() return 5 end
C_Timer = { After = function(_, fn) fn() end }
C_SkillInfo = { GetSkillLineInfoByID = function(id) return skills[id] and { rank = skills[id] } end }
C_Reputation = { GetFactionDataByID = function(id) return factions[id] and { currentStanding = factions[id] } end }
C_SpellBook = { IsSpellKnown = function(id) return spells[id] == true end }
GetCVarBool = function(name) return not calendar.hidden[name] end
GetServerTime = function() return calendar.time end
local function stamp(t)
    return (((t.year * 13 + t.month) * 32 + t.monthDay) * 24 + t.hour) * 60 + t.minute
end
C_DateAndTime = {
    GetCurrentCalendarTime = function() return calendar.now end,
    CompareCalendarTime = function(a, b)
        a, b = stamp(a), stamp(b)
        return a < b and 1 or a > b and -1 or 0
    end,
}
C_Calendar = {
    OpenCalendar = function() calendar.opened = calendar.opened + 1 end,
    SetMonth = function(offset) calendar.moved = offset end,
    GetMonthInfo = function() return calendar.shown end,
    GetNumDayEvents = function(offset, day)
        calendar.reads = calendar.reads + 1
        return #(calendar.days[offset .. ":" .. day] or {})
    end,
    GetDayEvent = function(offset, day, index) return calendar.days[offset .. ":" .. day][index] end,
}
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
    [20] = { name = "Easy Strider Living", requiredLevel = 10, questLevel = 20, requiredSkill = { 185, 10 } },
    [21] = { name = "Honored Guest", requiredLevel = 10, questLevel = 20, requiredMinRep = { 59, 9000 } },
    [22] = { name = "Before They Like You", requiredLevel = 10, questLevel = 20, requiredMinRep = { 59, 0 }, requiredMaxRep = { 59, 9000 } },
    [23] = { name = "Camping 101", requiredLevel = 10, questLevel = 20, requiredSpell = -700 },
    [24] = { name = "First Mount", requiredLevel = 10, questLevel = 20, requiredSpell = 701 },
    [25] = { name = "Gnome Engineering", requiredLevel = 10, questLevel = 20, requiredSpecialization = 202 },
    [26] = { name = "Goblin Renewal", requiredLevel = 10, questLevel = 20, requiredSpecialization = 20222 },
    [27] = { name = "By Rank", requiredLevel = 10, questLevel = 20, requiredRanks = { { 197, -4 } } },
    [30] = { name = "Elder", requiredLevel = 1, questLevel = 20, zoneOrSort = -366 },
    [31] = { name = "The Faire", requiredLevel = 1, questLevel = 20, zoneOrSort = -364 },
    [32] = { name = "Shadows of Doom", requiredLevel = 1, questLevel = 20, zoneOrSort = -368 },
    [6962] = { name = "Treats", requiredLevel = 1, questLevel = 20, zoneOrSort = -22 },
    [8768] = { name = "A Gift", requiredLevel = 1, questLevel = 20, zoneOrSort = -22 },
    [8860] = { name = "New Year", requiredLevel = 1, questLevel = 20, zoneOrSort = -22 },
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
        MAGE = -161, WARLOCK = -61, DRUID = -263, DEATHKNIGHT = -372, MONK = -395,
        AHN_QIRAJ_WAR = -365, INVASION = -368, LUNAR_FESTIVAL = -366, MIDSUMMER = -369, DARKMOON_FAIRE = -364 },
        classKeys = { ALL_CLASSES = 1503 }, raceMaskById = { [1] = 1, [2] = 2 } },
    Quest = field(quests),
    Npc = { questStarts = function(id) return starts.npc[id] end },
    Object = { questStarts = function(id) return starts.object[id] end },
}

local ns = {
    isSecret = function(value) return value == "secret" end,
    ask = function(fn, ...) return fn(...) end,
    on = function(event, fn) handlers[event] = fn end,
    onLoad = function(fn) loaders[#loaders + 1] = fn end,
}
assert(loadfile(dir .. "/Holidays.lua"))("XIVForever", ns)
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

local function open(id, ui)
    return marks.offered(id, ui) == "offer"
end

check("a profession quest waits for the profession", not open(20))
skills[185] = 9
check("and for the skill it asks", not open(20))
skills[185] = 10
check("and is offered from that skill on", open(20))

check("a reputation quest stays away from a faction you haven't met", not open(21) and not open(22))
factions[59] = 8999
check("and below the standing it asks", not open(21))
check("while one with a ceiling is offered under it", open(22))
factions[59] = 9000
check("at the standing the first opens and the other closes", open(21) and not open(22))

check("a quest for those without a spell is offered until you know it", open(23) and not open(24))
spells[700], spells[701] = true, true
check("and one that needs a spell once you do", not open(23) and open(24))
check("choosing a specialization is offered before you have one", open(25) and not open(26))
spells[20222] = true
check("and its own quests after", not open(25) and open(26))
check("a quest by profession ranks stays out", not open(27))

local function holiday(id, from, to)
    return { eventID = id, calendarType = "HOLIDAY", startTime = from, endTime = to }
end
local function at(month, day, hour)
    return { year = month == 1 and 2027 or 2026, month = month, monthDay = day, hour = hour or 10, minute = 0 }
end
local function calendarMoves()
    handlers.CALENDAR_UPDATE_EVENT_LIST()
end

check("the calendar isn't asked while the addon loads", calendar.opened == 0)
handlers.PLAYER_ENTERING_WORLD(nil, true, false)
check("but once the world is there, on the month it shows", calendar.opened == 1 and calendar.moved == 0)
handlers.PLAYER_ENTERING_WORLD(nil, false, false)
check("and not again at every loading screen", calendar.opened == 1)
calendarMoves()
check("with no holiday on, no holiday quest is offered", not open(30) and not open(31) and not open(6962) and not open(8768))

local veil = holiday(141, at(12, 15), at(1, 2))
calendar.days["0:28"] = { { eventID = 9, calendarType = "RAID_RESET" }, veil }
calendarMoves()
check("Winter Veil opens its own quests and its gifts, not the elders", open(6962) and open(8768) and not open(30))
check("but not New Year's", not open(8860))
calendar.now = at(12, 20)
calendar.days["0:20"] = { veil }
calendarMoves()
check("before the 25th there are no gifts", open(6962) and not open(8768))
calendar.now, calendar.shown = at(12, 31), { year = 2026, month = 10 }
calendar.days["2:31"] = { veil }
calendarMoves()
check("New Year's opens on the 31st, whichever month the calendar shows", open(8860) and open(8768))
calendar.now, calendar.shown = at(1, 1), { year = 2026, month = 12 }
calendar.days["1:1"] = { veil }
calendarMoves()
check("lasts through January 1st, and the gifts with it", open(8860) and open(8768) and open(6962))
calendar.now = at(1, 2, 9)
calendar.days["1:2"] = { veil }
calendarMoves()
check("and is over on the 2nd while the feast ends", not open(8860) and open(6962))
calendar.now = at(1, 2, 10)
calendarMoves()
check("which closes at its hour", not open(6962) and not open(8768))

calendar.now = at(1, 5)
calendar.days["1:5"] = { holiday(264, at(1, 4), at(1, 11)) }
calendarMoves()
check("the Faire is offered only where it stands", open(31) and open(31, 1412) and not open(31, 1429))
calendar.days["1:5"] = { holiday("secret", at(1, 4), at(1, 11)) }
calendarMoves()
check("a hidden calendar keeps what was known", open(31, 1412))

check("a world event the calendar never lists is offered beside its giver, not from afar", open(32) and not open(32, 1423))

calendar.hidden.calendarShowHolidays = true
check("with holidays filtered out of the calendar their quests stay offered", open(30) and open(6962) and not open(31, 1429))
calendar.hidden = {}

calendar.days["1:5"], calendar.time = {}, 3500
calendarMoves()
local reads = calendar.reads
handlers.QUEST_LOG_UPDATE()
check("quest news within the hour doesn't read the calendar again", calendar.reads == reads)
calendar.time = 3600
handlers.QUEST_LOG_UPDATE()
check("the next hour does", calendar.reads == reads + 1)

print(failed and "SOME FAILED" or "ALL PASSED")
os.exit(failed and 1 or 0)
