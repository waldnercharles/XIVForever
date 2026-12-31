local _, xiv = ...

local tr = xiv.text

local background = xiv.Background
local breathe = background.breathe

local facts = {}
xiv.QuestFacts = facts

facts.CHAIN = 40
facts.NAMES = 3
facts.QUEST_FIELDS = 4
facts.SERVICE_FIELDS = 4
facts.SOURCES = { tr("Dropped by %s"), tr("Found in %s"), tr("Sold by %s") }
facts.SERVICES = {
    { flag = "FLIGHT_MASTER", symbol = "flight", label = tr("Flight Master") },
    { flag = "INNKEEPER", symbol = "inn", label = tr("Innkeeper") },
    { flag = "BANKER", symbol = "bank", label = tr("Banker") },
    { flag = "AUCTIONEER", symbol = "market", label = tr("Auctioneer") },
    { flag = "BATTLEMASTER", symbol = "battlemaster", label = tr("Battlemaster") },
    { flag = "REPAIR", symbol = "repairs", label = tr("Repairs") },
}

facts.quests = {}
facts.services = {}
facts.unlocks = {}
facts.offers = {}
facts.ready = false
facts.asked = false

local function given(id)
    return id ~= nil and id ~= 0
end

local function listFor(lists, key)
    local list = lists[key]
    if list == nil then
        list = {}
        lists[key] = list
    end
    return list
end

local function addStarter(id, starter, spawns)
    for zone, list in pairs(spawns or {}) do
        local ui, point = xiv.QUEST_MAPS[zone], list[1]
        if ui and point[1] >= 0 then
            local quests = listFor(facts.quests, ui)
            local n = #quests
            quests[n + 1], quests[n + 2], quests[n + 3], quests[n + 4] = id, point[1] / 100, point[2] / 100, starter
        end
    end
end

local function addUnlock(before, id)
    local list = listFor(facts.unlocks, before)
    list[#list + 1] = id
end

local function indexQuests(db)
    for _, id in ipairs(db.Quest.GetAllIds()) do
        local starters = db.Quest.startedBy(id) or {}
        for _, npc in ipairs(starters[1] or {}) do
            addStarter(id, npc, db.Npc.spawns(npc))
        end
        for _, object in ipairs(starters[2] or {}) do
            addStarter(id, -object, db.Object.spawns(object))
        end
        for _, before in ipairs(db.Quest.preQuestSingle(id) or {}) do
            addUnlock(before, id)
        end
        for _, before in ipairs(db.Quest.preQuestGroup(id) or {}) do
            addUnlock(before, id)
        end
        breathe()
    end
end

local function serviceOf(flags, bits)
    for index, bit in ipairs(bits) do
        if math.floor(flags / bit) % 2 == 1 then
            return index
        end
    end
    return nil
end

local function addService(db, npc, service)
    for zone, list in pairs(db.Npc.spawns(npc) or {}) do
        local ui, point = xiv.QUEST_MAPS[zone], list[1]
        if ui and point[1] >= 0 then
            local services = listFor(facts.services, ui)
            local n = #services
            services[n + 1], services[n + 2], services[n + 3], services[n + 4] = service, point[1] / 100, point[2] / 100, npc
        end
    end
end

local function indexServices(db)
    local bits, side = {}, string.sub(UnitFactionGroup("player"), 1, 1)
    for index, service in ipairs(facts.SERVICES) do
        bits[index] = db.Enum.npcFlags[service.flag]
    end
    for _, npc in ipairs(db.Npc.GetAllIds()) do
        local flags = db.Npc.GetRaw(npc, "npcFlags") or 0
        local service = flags > 0 and serviceOf(flags, bits)
        if service and string.find(db.Npc.friendlyToFaction(npc) or "", side, 1, true) then
            addService(db, npc, service)
        end
        breathe()
    end
end

facts.worker = background.add(function()
    local db = xiv.QuestMarks.db
    indexQuests(db)
    indexServices(db)
    facts.ready = true
    xiv.Minimap.expire()
    xiv.MapWindow.refreshPins()
    xiv.MapLog.draw()
end, function()
    return xiv.MapWindow.root:IsShown()
end)

function facts.prepare()
    if xiv.QuestMarks.db and not facts.asked then
        facts.asked = true
        background.wake(facts.worker)
    end
end

local function rankOf(id, state)
    local marks = xiv.QuestMarks
    return marks.RANK[state] * 10 + marks.KIND_RANK[marks.kind(id)]
end

function facts.givers(ui)
    local givers = facts.offers[ui]
    if givers then
        return givers
    end
    givers = {}
    local quests, known = facts.ready and facts.quests[ui] or {}, {}
    for at = 1, #quests, facts.QUEST_FIELDS do
        local id, from = quests[at], quests[at + 3]
        local state, locked = xiv.QuestMarks.offered(id, ui)
        if state and not locked then
            local giver = known[from]
            if giver == nil then
                giver = { from = from, x = quests[at + 1], y = quests[at + 2], ids = {}, rank = 0 }
                known[from] = giver
                givers[#givers + 1] = giver
            end
            giver.ids[#giver.ids + 1] = id
            local rank = rankOf(id, state)
            if rank > giver.rank then
                giver.rank, giver.lead, giver.state = rank, id, state
            end
        end
    end
    if facts.ready then
        facts.offers[ui] = givers
    end
    return givers
end

function facts.name(who)
    local db = xiv.QuestMarks.db
    if who < 0 then
        return db.Object.name(-who)
    end
    return db.Npc.name(who)
end

local function standsAt(who)
    local db = xiv.QuestMarks.db
    local spawns = who < 0 and db.Object.spawns(-who) or who > 0 and db.Npc.spawns(who)
    local here = C_Map.GetBestMapForUnit("player")
    local ui, x, y = nil, nil, nil
    for zone, list in pairs(spawns or {}) do
        local map, point = xiv.QUEST_MAPS[zone], list[1]
        if map and point[1] >= 0 and (ui == nil or map == here) then
            ui, x, y = map, point[1] / 100, point[2] / 100
        end
    end
    return ui, x, y
end

local function person(ends)
    local who = ends and (ends[1] and ends[1][1] or ends[2] and ends[2][1] and -ends[2][1])
    if not who then
        return nil
    end
    local ui, x, y = standsAt(who)
    return { name = facts.name(who), ui = ui, x = x, y = y }
end

function facts.giver(id)
    local db = xiv.QuestMarks.db
    return db and person(db.Quest.startedBy(id))
end

function facts.finisher(id)
    local db = xiv.QuestMarks.db
    return db and person(db.Quest.finishedBy(id))
end

local function levels(db, npc)
    local low, high = db.Npc.minLevel(npc), db.Npc.maxLevel(npc)
    if not given(low) then
        return ""
    elseif low == high then
        return tr(" (Lv. %1)", low)
    end
    return tr(" (Lv. %1–%2)", low, high)
end

local function named(list, read)
    local names, seen, more = {}, {}, false
    for _, id in ipairs(list) do
        local name = read(id)
        if name and not seen[name] then
            seen[name] = true
            if #names == facts.NAMES then
                more = true
                break
            end
            names[#names + 1] = name
        end
    end
    if more then
        return tr("%1 and others", table.concat(names, tr(", ")))
    elseif #names > 1 then
        return tr("%1 and %2", table.concat(names, tr(", "), 1, #names - 1), names[#names])
    end
    return names[1]
end

local function itemSource(db, item)
    local drops = named(db.Item.npcDrops(item) or {}, function(npc)
        return db.Npc.name(npc) .. levels(db, npc)
    end)
    if drops then
        return string.format(facts.SOURCES[1], drops)
    end
    local holds = named(db.Item.objectDrops(item) or {}, db.Object.name)
    if holds then
        return string.format(facts.SOURCES[2], holds)
    end
    local sells = named(db.Item.vendors(item) or {}, db.Npc.name)
    return sells and string.format(facts.SOURCES[3], sells)
end

function facts.sources(id, objectives)
    local db, notes = xiv.QuestMarks.db, {}
    if db == nil then
        return notes
    end
    local known, slots = db.Quest.objectives(id) or {}, xiv.QuestAreas.SLOTS
    local seen = { 0, 0, 0 }
    for index, objective in ipairs(objectives) do
        local slot = slots[objective.type]
        if slot then
            seen[slot] = seen[slot] + 1
            local source = known[slot] and known[slot][seen[slot]]
            if source and slot == 3 then
                notes[index] = itemSource(db, source[1])
            end
        end
    end
    return notes
end

local function before(db, id)
    local single, group = db.Quest.preQuestSingle(id) or {}, db.Quest.preQuestGroup(id) or {}
    if #single == 1 and #group == 0 then
        return single[1]
    elseif #group == 1 and #single == 0 then
        return group[1]
    end
    return nil
end

local function after(db, id)
    local following = db.Quest.nextQuestInChain(id)
    if given(following) then
        return following
    end
    local unlocks = facts.unlocks[id]
    if unlocks and #unlocks == 1 then
        return unlocks[1]
    end
    return nil
end

function facts.chain(id)
    local db = xiv.QuestMarks.db
    if db == nil then
        return nil
    end
    local seen, place, count = { [id] = true }, 1, 1
    local at = before(db, id)
    while at and not seen[at] and place < facts.CHAIN do
        seen[at] = true
        place, count = place + 1, count + 1
        at = before(db, at)
    end
    local following = after(db, id)
    at = following
    while at and not seen[at] and count < facts.CHAIN do
        seen[at] = true
        count = count + 1
        at = after(db, at)
    end
    if count == 1 then
        return nil
    end
    return place, count, following and db.Quest.name(following)
end

function facts.standing(id)
    local db, gains = xiv.QuestMarks.db, {}
    for _, pair in ipairs(db and db.Quest.reputationReward(id) or {}) do
        local faction, value = C_Reputation.GetFactionDataByID(pair[1]), math.floor(pair[2])
        if faction and faction.name ~= "" and value ~= 0 then
            gains[#gains + 1] = string.format("%s %+d", faction.name, value)
        end
    end
    return gains
end

local function objectiveSpot(id)
    local db, here = xiv.QuestMarks.db, C_Map.GetBestMapForUnit("player")
    if db == nil or here == nil then
        return nil
    end
    local points = xiv.QuestAreas.points(id, here, {})
    if #points == 0 then
        return nil
    end
    local x, y = 0, 0
    for at = 1, #points, 2 do
        x, y = x + points[at], y + points[at + 1]
    end
    x, y = x * 2 / #points, y * 2 / #points
    local best, nearest = 1, math.huge
    for at = 1, #points, 2 do
        local dx, dy = points[at] - x, points[at + 1] - y
        if dx * dx + dy * dy < nearest then
            best, nearest = at, dx * dx + dy * dy
        end
    end
    return here, points[best], points[best + 1]
end

function facts.goal(id)
    local ui, x, y = xiv.DutyList.questPoint(id)
    if ui then
        return ui, x, y
    end
    if C_QuestLog.IsComplete(id) then
        local finisher = facts.finisher(id)
        if finisher and finisher.ui then
            return finisher.ui, finisher.x, finisher.y
        end
        return nil
    end
    return objectiveSpot(id)
end

local function forget()
    facts.offers = {}
end

xiv.QuestMarks.watch(forget)
