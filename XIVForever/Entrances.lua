local _, xiv = ...
local tr = xiv.text

local entrances = {}
xiv.Entrances = entrances

local paper = xiv.PaperMap

entrances.DUNGEON = 1
entrances.RAID = 2
entrances.CAVE = 3
entrances.MINE = 4
entrances.CRYPT = 5
entrances.FIELDS = 4
entrances.LABELS = { tr("Dungeon"), tr("Raid"), tr("Cave"), tr("Mine"), tr("Crypt") }
entrances.PARTS = { "dungeon", "raid", "landmark", "landmark", "landmark" }
entrances.SETTINGS = { "mapDungeons", "mapDungeons", "mapCaves", "mapCaves", "mapCaves" }
entrances.TYPES = { party = entrances.DUNGEON, raid = entrances.RAID }
entrances.NONE = {}

entrances.known = {}
entrances.learned = {}
entrances.spot = nil
entrances.summoned = false

function entrances.instance(kind)
    return kind <= entrances.RAID
end

function entrances.name(kind, id)
    if not entrances.instance(kind) then
        return id ~= 0 and C_Map.GetAreaInfo(id) or nil
    end
    local door = not entrances.known[id] and xiv.db().entrances[id]
    return door and door.name or paper.mapName(-id)
end

function entrances.map(kind, id)
    local zone = entrances.instance(kind) and rawget(_G, "XIVForeverMaps")[-id]
    return zone and xiv.DungeonMap.first(-id, zone) or nil
end

function entrances.lists(ui)
    return xiv.ENTRANCE_LIST[ui] or entrances.NONE, entrances.learned[ui] or entrances.NONE
end

local function gather()
    local learned = {}
    for id, door in pairs(xiv.db().entrances or entrances.NONE) do
        if not entrances.known[id] then
            local list = learned[door.ui] or {}
            local at = #list
            learned[door.ui] = list
            list[at + 1], list[at + 2], list[at + 3], list[at + 4] = door.kind, id, door.u, door.v
        end
    end
    entrances.learned = learned
end

local function leave()
    local ui, zone, x, y = paper.where()
    if ui then
        local u, v = paper.coords(zone, x, y)
        entrances.spot = { ui = ui, u = u / 100, v = v / 100 }
    end
end

local function arrive()
    local spot, summoned = entrances.spot, entrances.summoned
    entrances.spot, entrances.summoned = nil, false
    local name, inside, _, _, _, _, _, id = GetInstanceInfo()
    local kind = entrances.TYPES[inside]
    if spot == nil or summoned or kind == nil or entrances.known[id] or IsPartyLFG() then
        return
    end
    spot.kind, spot.name = kind, name
    local db = xiv.db()
    db.entrances = db.entrances or {}
    db.entrances[id] = spot
    gather()
end

xiv.onLoad(function()
    for _, list in pairs(xiv.ENTRANCE_LIST) do
        for at = 1, #list, entrances.FIELDS do
            if entrances.instance(list[at]) then
                entrances.known[list[at + 1]] = true
            end
        end
    end
    gather()
end)
xiv.on("LOADING_SCREEN_ENABLED", leave)
xiv.on("PLAYER_LEAVING_WORLD", leave)
xiv.on("PLAYER_ENTERING_WORLD", arrive)
hooksecurefunc(C_SummonInfo, "ConfirmSummon", function()
    entrances.summoned = true
end)
