local addon, xiv = ...

local marks = {}
xiv.QuestMarks = marks

marks.CONTRACT = 6
marks.OLD_CONTRACT = 5
marks.DELAY = 0.2
marks.HIGHER = 7
marks.REPEATABLE = 1
marks.MAIN_TAGS = { [1] = true, [62] = true, [81] = true, [88] = true, [89] = true }
marks.KIND_RANK = { main = 3, feature = 2, side = 1 }
marks.RANK = { report = 6, next = 5, offer = 4, again = 3 }
marks.LOCKED_RANK = { report = 2, offer = 1, again = 1 }
marks.CLASS_SORTS = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID",
    "DEATHKNIGHT", "MONK" }
marks.LOG_EVENTS = { "QUEST_LOG_UPDATE", "QUEST_ACCEPTED", "QUEST_REMOVED", "QUEST_TURNED_IN", "PLAYER_LEVEL_UP",
    "SKILL_LINES_CHANGED" }
marks.PATHS = { [202] = { 20219, 20222 } }

marks.db = nil
marks.classSorts = {}
marks.allClasses = 0
marks.titles = {}
marks.taken = {}
marks.kinds = {}
marks.asked = {}
marks.count = 0
marks.due = false
marks.watchers = {}
marks.me = { level = 0, race = 0, class = 0, name = "" }

local function hasBit(mask, bit)
    return math.floor(mask / bit) % 2 == 1
end

local function library()
    local ask = rawget(_G, "GetLibQuestieDB")
    if ask then
        return ask(marks.CONTRACT, addon)
    end
    local lib = rawget(_G, "LibQuestieDB")
    if type(lib) == "table" and lib.RequireContract(marks.OLD_CONTRACT) then
        return lib
    end
    return nil
end

local function connect()
    local lib = library()
    if lib == nil then
        return
    end
    marks.db = lib
    local sorts = lib.Enum.sortKeys
    for _, class in ipairs(marks.CLASS_SORTS) do
        marks.classSorts[sorts[class]] = true
    end
    marks.allClasses = lib.Enum.classKeys.ALL_CLASSES
    xiv.Holidays.connect(sorts)
end

local function readPlayer()
    local me = marks.me
    me.level = UnitLevel("player")
    me.race = select(3, UnitRace("player"))
    me.class = select(3, UnitClass("player"))
    me.name = UnitName("player")
end

local function readLog()
    local titles, taken = marks.titles, marks.taken
    for title in pairs(titles) do
        titles[title] = nil
    end
    for id in pairs(taken) do
        taken[id] = nil
    end
    marks.count = 0
    local entries = C_QuestLog.GetNumQuestLogEntries()
    if xiv.isSecret(entries) then
        return
    end
    for i = 1, entries do
        local info = C_QuestLog.GetInfo(i)
        if info and not info.isHeader and not xiv.isSecret(info.questID) then
            titles[info.title] = info.questID
            taken[info.questID] = true
            marks.count = marks.count + 1
        end
    end
end

local function classQuest(id)
    local Q = marks.db.Quest
    local classes = Q.requiredClasses(id)
    if classes and classes ~= 0 and classes ~= marks.allClasses then
        return true
    end
    return marks.classSorts[Q.zoneOrSort(id)] == true
end

local function kindOf(id)
    local kind = marks.kinds[id]
    if kind then
        return kind
    end
    local tag = C_QuestLog.GetQuestTagInfo(id)
    if not tag and not marks.asked[id] then
        marks.asked[id] = true
        C_QuestLog.RequestLoadQuestByID(id)
    end
    kind = "side"
    if tag and (tag.isElite or marks.MAIN_TAGS[tag.tagID]) then
        kind = "main"
    elseif marks.db and classQuest(id) then
        kind = "feature"
    end
    if tag then
        marks.kinds[id] = kind
    end
    return kind
end

marks.kind = kindOf

function marks.level(id)
    if not marks.db then
        return nil
    end
    local level = marks.db.Quest.questLevel(id)
    if level and level > 0 then
        return level
    end
    return nil
end


local function done(id)
    return C_QuestLog.IsQuestFlaggedCompleted(id)
end

local function taken(id)
    return marks.taken[id] == true
end

local function finished(id)
    return done(id) or taken(id)
end

local function any(list, test)
    for _, id in ipairs(list) do
        if test(id) then
            return true
        end
    end
    return false
end

local function every(list, test)
    for _, id in ipairs(list) do
        if not test(id) then
            return false
        end
    end
    return true
end

local function given(id)
    return id ~= nil and id ~= 0
end

local function known(spell)
    return C_SpellBook.IsSpellKnown(spell)
end

local function skilled(need)
    local line = C_SkillInfo.GetSkillLineInfoByID(need[1])
    return line ~= nil and line.rank >= need[2]
end

local function standing(faction)
    local data = C_Reputation.GetFactionDataByID(faction)
    return data and data.currentStanding
end

local function trained(spell)
    if spell < 0 then
        return not known(-spell)
    end
    return known(spell)
end

local function onPath(specialization)
    local paths = marks.PATHS[specialization]
    if paths then
        return not any(paths, known)
    end
    return known(specialization)
end

local function able(Q, id)
    local skill = Q.requiredSkill(id)
    if skill and not skilled(skill) then
        return false
    end

    local least, most = Q.requiredMinRep(id), Q.requiredMaxRep(id)
    if least then
        local now = standing(least[1])
        if now == nil or now < least[2] then
            return false
        end
    end
    if most then
        local now = standing(most[1])
        if now == nil or now >= most[2] then
            return false
        end
    end

    local spell, specialization = Q.requiredSpell(id), Q.requiredSpecialization(id)
    if given(spell) and not trained(spell) or given(specialization) and not onPath(specialization) then
        return false
    end
    return not Q.requiredRanks(id)
end

local function barred(Q, id, ui)
    local me = marks.me
    local races = Q.requiredRaces(id)
    if races and races ~= 0 and not hasBit(races, marks.db.Enum.raceMaskById[me.race]) then
        return true
    end
    local classes = Q.requiredClasses(id)
    if classes and classes ~= 0 and not hasBit(classes, 2 ^ (me.class - 1)) then
        return true
    end
    if not xiv.Holidays.open(id, Q.zoneOrSort(id), ui) or not able(Q, id) then
        return true
    end
    local parent = Q.parentQuest(id)
    if given(parent) and not taken(parent) then
        return true
    end
    local nextId = Q.nextQuestInChain(id)
    if given(nextId) and finished(nextId) then
        return true
    end
    local exclusive = Q.exclusiveTo(id)
    if exclusive and any(exclusive, finished) then
        return true
    end
    local leadsTo = Q.breadcrumbForQuestId(id)
    if given(leadsTo) and finished(leadsTo) then
        return true
    end
    local crumbs = Q.breadcrumbs(id)
    if crumbs and any(crumbs, taken) then
        return true
    end
    local disabledBy = Q.disabledByQuest(id)
    if given(disabledBy) and taken(disabledBy) then
        return true
    end
    local closedBy = Q.availableUntilCompleted(id)
    if given(closedBy) and done(closedBy) then
        return true
    end
    local most = Q.requiredMaxLevel(id)
    return given(most) and me.level > most
end

local function awaitedSingle(single)
    if any(single, done) then
        return nil, false
    end
    for _, q in ipairs(single) do
        if taken(q) then
            return q, true
        end
    end
    return single[1], false
end

local function awaitedGroup(group)
    local current = nil
    for _, q in ipairs(group) do
        if not done(q) then
            if not taken(q) then
                return q, false
            end
            current = current or q
        end
    end
    return current, current ~= nil
end

local function awaited(Q, id)
    local quest, current = nil, false
    local single = Q.preQuestSingle(id)
    if single and #single > 0 then
        quest, current = awaitedSingle(single)
    else
        local group = Q.preQuestGroup(id)
        if group then
            quest, current = awaitedGroup(group)
        end
    end
    if quest then
        return quest, current
    end
    local openedBy = Q.availableStartingWith(id)
    if given(openedBy) and not finished(openedBy) then
        return openedBy, false
    end
    return nil, false
end

local function trivial(Q, id, need)
    local level = Q.questLevel(id) or need
    return level > 0 and level < marks.me.level - UnitQuestTrivialLevelRange("player")
end

local function offered(id, ui)
    if finished(id) then
        return nil
    end
    local Q = marks.db.Quest
    if barred(Q, id, ui) or awaited(Q, id) then
        return nil
    end
    local me = marks.me
    local again = hasBit(Q.specialFlags(id) or 0, marks.REPEATABLE)
    local state = again and "again" or "offer"
    local need = Q.requiredLevel(id) or 0
    if need > me.level then
        if need - me.level > marks.HIGHER then
            return nil
        end
        return state, true
    end
    if trivial(Q, id, need) then
        return nil
    end
    return state, false
end

marks.offered = offered

local function startsAt(unit)
    local guid = xiv.ask(UnitGUID, unit)
    if not guid then
        return nil
    end
    local kind, id = string.match(guid, "^(%a+)%-%d+%-%d+%-%d+%-%d+%-(%d+)")
    if not id then
        return nil
    end
    if kind == "GameObject" then
        return marks.db.Object.questStarts(tonumber(id))
    end
    return marks.db.Npc.questStarts(tonumber(id))
end

local function lockedEntry(Q, id, above, chains, prereqs)
    local need = Q.requiredLevel(id) or 0
    local short = need - marks.me.level
    local prereq, current = awaited(Q, id)
    if short > above or (short <= 0 and not prereq) then
        return nil
    end
    if prereq and not (current and chains or not current and prereqs) then
        return nil
    end

    local title = Q.name(id)
    if not title then
        return nil
    end
    local again = hasBit(Q.specialFlags(id) or 0, marks.REPEATABLE)
    return { id = id, title = title, kind = kindOf(id), state = again and "again" or "offer",
        need = short > 0 and need or nil, after = prereq and Q.name(prereq), low = trivial(Q, id, need) }
end

local function byNeed(a, b)
    local x, y = a.need or 0, b.need or 0
    if x ~= y then
        return x < y
    end
    return a.id < b.id
end

function marks.locked(unit, above, chains, prereqs)
    local list = {}
    if not marks.db then
        return list
    end
    local starts = startsAt(unit)
    if not starts then
        return list
    end
    local Q = marks.db.Quest
    for _, id in ipairs(starts) do
        if not finished(id) and not barred(Q, id) then
            list[#list + 1] = lockedEntry(Q, id, above, chains, prereqs)
        end
    end
    table.sort(list, byNeed)
    return list
end


local function ready(id)
    return C_QuestLog.ReadyForTurnIn(id) or C_QuestLog.IsComplete(id)
end

function marks.npcId(unit)
    local guid = xiv.ask(UnitGUID, unit)
    if not guid then
        return nil
    end
    return tonumber(string.match(guid, "^%a+%-%d+%-%d+%-%d+%-%d+%-(%d+)"))
end

function marks.tip(unit)
    return xiv.ask(C_TooltipInfo.GetUnit, unit)
end

function marks.busy()
    return marks.count > 0
end

function marks.related(unit)
    return marks.count > 0 and xiv.ask(C_QuestLog.UnitIsRelatedToActiveQuest, unit) == true
end

local function mine(text)
    local me = marks.me.name
    local name = string.match(string.gsub(string.gsub(text, "|c%x%x%x%x%x%x%x%x", ""), "|r", ""), "^%s*(%S+)")
    return name == me
end

local function progressOf(text)
    local have, need = string.match(text, "(%d+)/(%d+)")
    if have and have ~= need then
        return have .. "/" .. need
    end
    local percent = string.match(text, "(%d+)%%")
    if percent and percent ~= "100" then
        return percent .. "%"
    end
    return nil
end

local function questOf(tip)
    if type(tip) ~= "table" or type(tip.lines) ~= "table" then
        return nil
    end
    local types = Enum.TooltipDataLineType
    local title, ours = nil, true
    for _, line in ipairs(tip.lines) do
        local kind, text = line.type, line.leftText
        if not xiv.isSecret(kind) and not xiv.isSecret(text) and type(text) == "string" then
            if kind == types.QuestTitle then
                title, ours = text, true
            elseif kind == types.QuestPlayer then
                ours = mine(text)
            elseif kind == types.QuestObjective and ours then
                local progress = progressOf(text)
                if progress then
                    return title, progress
                end
            end
        end
    end
    return title, nil
end

local function kindByTitle(title)
    local id = title and marks.titles[title]
    if not id then
        return "side"
    end
    return kindOf(id)
end

function marks.enemy(tip)
    local title, progress = questOf(tip)
    if not progress then
        return nil
    end
    return kindByTitle(title), progress
end

local best = { score = 0, kind = nil, state = nil }

local function consider(kind, state, locked)
    local rank = locked and marks.LOCKED_RANK[state] or marks.RANK[state]
    local score = rank * 10 + marks.KIND_RANK[kind]
    if score > best.score then
        best.score, best.kind, best.state = score, kind, locked and state .. "Locked" or state
    end
end

local function ends(id)
    local ending = false
    for _, q in ipairs(marks.db.Npc.questEnds(id) or {}) do
        if taken(q) then
            ending = true
            consider(kindOf(q), "report", not ready(q))
        end
    end
    return ending
end

local function starts(id)
    for _, q in ipairs(marks.db.Npc.questStarts(id) or {}) do
        local state, locked = offered(q)
        if state then
            consider(kindOf(q), state, locked)
        end
    end
end

function marks.npc(id, related, tip)
    best.score, best.kind, best.state = 0, nil, nil
    local ending = false
    if marks.db and id then
        ending = ends(id)
        starts(id)
    end
    if related and not ending then
        consider(kindByTitle(questOf(tip)), "next", false)
    end
    return best.kind, best.state
end

function marks.watch(fn)
    marks.watchers[#marks.watchers + 1] = fn
end

local function flush()
    marks.due = false
    readPlayer()
    readLog()
    if marks.db then
        xiv.Holidays.read()
    end
    for _, fn in ipairs(marks.watchers) do
        fn()
    end
end

local function queue()
    if marks.due then
        return
    end
    marks.due = true
    C_Timer.After(marks.DELAY, flush)
end


for _, event in ipairs(marks.LOG_EVENTS) do
    xiv.on(event, queue)
end

xiv.on("PLAYER_ENTERING_WORLD", function(_, login, reload)
    if marks.db and (login or reload) then
        xiv.Holidays.ask()
    end
end)

xiv.on("CALENDAR_UPDATE_EVENT_LIST", function()
    xiv.Holidays.expire()
    queue()
end)

xiv.on("UNIT_QUEST_LOG_CHANGED", function(_, unit)
    if unit == "player" then
        queue()
    end
end)

xiv.on("QUEST_DATA_LOAD_RESULT", function(_, id)
    if marks.asked[id] then
        queue()
    end
end)

xiv.onLoad(function()
    connect()
    readPlayer()
    readLog()
end)
