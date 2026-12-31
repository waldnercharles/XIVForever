local _, xiv = ...
local tr = xiv.text

local mapMarks = {}
xiv.MapMarks = mapMarks

local mapWindow = xiv.MapWindow
local paper = xiv.PaperMap
local facts = xiv.QuestFacts
local entrances = xiv.Entrances

mapMarks.OFFER = 26
mapMarks.SERVICE = 22
mapMarks.CLEAR = 15
mapMarks.CROWD = 8
mapMarks.CAVES_FROM = 1.5
mapMarks.CAVE_GRAB = 5
mapMarks.CELLS = 65536
mapMarks.NONE = {}
mapMarks.FROM = { 0.7, 0.7, 0.7 }

mapMarks.marks = {}
mapMarks.count = 0
mapMarks.zoom = nil

local layer = CreateFrame("Frame", nil, mapWindow.view)
layer:SetAllPoints()
layer:SetFrameLevel(mapWindow.view:GetFrameLevel() + mapWindow.LEVELS.offers)
mapMarks.layer = layer

local function describe(mark)
    if mark.entrance then
        local name, kind = entrances.name(mark.entrance, mark.from), entrances.LABELS[mark.entrance]
        GameTooltip:AddDoubleLine(name or kind, name and kind or "", 1, 1, 1, mapMarks.FROM[1], mapMarks.FROM[2], mapMarks.FROM[3])
        return
    end
    if mark.service then
        local spec = facts.SERVICES[mark.service]
        GameTooltip:AddDoubleLine(facts.name(mark.from), spec.label, 1, 1, 1, mapMarks.FROM[1], mapMarks.FROM[2], mapMarks.FROM[3])
        return
    end
    local db = xiv.QuestMarks.db.Quest
    for _, id in ipairs(mark.ids) do
        local level = xiv.QuestMarks.level(id)
        GameTooltip:AddDoubleLine(db.name(id), level and string.format(xiv.Journal.LEVEL, level) or "", 1, 0.82, 0, 1, 1, 1)
    end
    GameTooltip:AddLine(facts.name(mark.from), mapMarks.FROM[1], mapMarks.FROM[2], mapMarks.FROM[3])
end

function mapMarks.enter(mark)
    GameTooltip:SetOwner(mark, "ANCHOR_RIGHT")
    describe(mark)
    for index, near in ipairs(mark.near) do
        if index > mapMarks.CROWD then
            break
        end
        describe(near)
    end
    GameTooltip:Show()
end

local function leave(mark)
    if GameTooltip:IsOwned(mark) then
        GameTooltip:Hide()
    end
end

local function title(mark)
    if mark.entrance then
        return entrances.name(mark.entrance, mark.from) or entrances.LABELS[mark.entrance]
    end
    return facts.name(mark.from)
end

function mapMarks.act(mark)
    xiv.Sounds.accept()
    xiv.Route.to(mark.ui, mark.u, mark.v, title(mark), nil)
end

local function addMap(items, mark)
    local ui = mark.entrance and entrances.map(mark.entrance, mark.from)
    if ui then
        items[#items + 1] = { label = tr("Map of %1", title(mark)), run = function()
            mapWindow.show(ui)
        end }
    end
end

function mapMarks.menu(mark)
    local items = { { label = tr("Go Here"), run = function()
        mapMarks.act(mark)
    end } }
    addMap(items, mark)
    for _, near in ipairs(mark.near) do
        addMap(items, near)
    end
    return items
end

local function newMark()
    local mark = CreateFrame("Button", nil, layer)
    mark.landmark, mark.near = true, {}
    mark.icon = mark:CreateTexture(nil, "ARTWORK")
    mark.icon:SetAllPoints()
    mark:SetScript("OnEnter", mapMarks.enter)
    mark:SetScript("OnLeave", leave)
    mark:SetScript("OnClick", mapMarks.act)
    return mark
end

local function take(place, from, u, v, size)
    mapMarks.count = mapMarks.count + 1
    local mark = mapMarks.marks[mapMarks.count]
    if mark == nil then
        mark = newMark()
        mapMarks.marks[mapMarks.count] = mark
    end
    local x, y = paper.texel(place.zone, u, v)
    mark.from, mark.ui, mark.u, mark.v, mark.service, mark.entrance = from, place.ui, u, v, nil, nil
    mark.x, mark.y = place.x + x * place.scale, place.y + y * place.scale
    mark:SetSize(size, size)
    mark:SetHitRectInsets(0, 0, 0, 0)
    mark:SetFrameLevel(layer:GetFrameLevel() + 1)
    return mark
end

local function loadOffers(place)
    for _, giver in ipairs(facts.givers(place.ui)) do
        local mark = take(place, giver.from, giver.x, giver.y, mapMarks.OFFER)
        mark.ids = giver.ids
        mark.icon:SetTexture(xiv.DutyList.MARKS, nil, nil, "TRILINEAR")
        mapWindow.mark(mark.icon, giver.lead, giver.state)
    end
end

local function loadServices(place)
    local talk = xiv.Dialogue
    local services = facts.ready and facts.services[place.ui] or {}
    for service, spec in ipairs(facts.SERVICES) do
        for at = 1, #services, facts.SERVICE_FIELDS do
            if services[at] == service then
                local mark = take(place, services[at + 3], services[at + 1], services[at + 2], mapMarks.SERVICE)
                local coords = talk.symbolCoords[talk.SYMBOL_CELLS[spec.symbol]]
                mark.service = service
                mark.icon:SetTexture(talk.SYMBOLS)
                mark.icon:SetTexCoord(coords[1], coords[2], coords[3], coords[4])
            end
        end
    end
end

local function loadEntrances(place, list)
    for at = 1, #list, entrances.FIELDS do
        local kind = list[at]
        if xiv.setting(entrances.SETTINGS[kind]) then
            local mark = take(place, list[at + 1], list[at + 2], list[at + 3], 0)
            mark.entrance = kind
            paper.art(mark.icon, entrances.PARTS[kind])
            paper.fit(mark, entrances.PARTS[kind])
            if entrances.instance(kind) then
                mark:SetFrameLevel(layer:GetFrameLevel())
            else
                local grab = -mapMarks.CAVE_GRAB
                mark:SetHitRectInsets(grab, grab, grab, grab)
            end
        end
    end
end

local function hostNear(cells, mark, reach, col, row)
    for down = row - 1, row + 1 do
        for across = col - 1, col + 1 do
            for _, other in ipairs(cells[down * mapMarks.CELLS + across] or mapMarks.NONE) do
                local dx, dy = other.x - mark.x, other.y - mark.y
                if dx * dx + dy * dy < reach * reach then
                    return other
                end
            end
        end
    end
    return nil
end

local function declutter()
    local zoom, people, doors = mapWindow.zoom, {}, {}
    local reach = mapMarks.CLEAR / zoom
    local caves = zoom * mapWindow.FIT / mapWindow.WIDTH >= mapMarks.CAVES_FROM
    for index = 1, mapMarks.count do
        local mark = mapMarks.marks[index]
        local col, row = math.floor(mark.x / reach), math.floor(mark.y / reach)
        local door = mark.entrance and entrances.instance(mark.entrance)
        local cave = mark.entrance and not door
        local cells = door and doors or people
        wipe(mark.near)
        local hidden, host = cave and not caves, nil
        if not hidden then
            host = hostNear(cells, mark, reach, col, row) or cave and hostNear(doors, mark, reach, col, row) or nil
        end
        mark.shown = not hidden and host == nil
        if host then
            host.near[#host.near + 1] = mark
        elseif mark.shown then
            local cell = row * mapMarks.CELLS + col
            cells[cell] = cells[cell] or {}
            cells[cell][#cells[cell] + 1] = mark
            mark:ClearAllPoints()
            mark:SetPoint("CENTER", mapWindow.canvas, "TOPLEFT", mark.x * zoom, -mark.y * zoom)
        end
        mark:SetShown(mark.shown)
    end
    mapMarks.zoom = zoom
end

function mapMarks.place()
    if mapMarks.count > 0 and mapMarks.zoom ~= mapWindow.zoom then
        declutter()
    end
end

local function loadPlace(place)
    if xiv.setting("mapOffers") then
        loadOffers(place)
    end
    if xiv.setting("mapServices") then
        loadServices(place)
    end
    local listed, learned = entrances.lists(place.ui)
    loadEntrances(place, listed)
    loadEntrances(place, learned)
end

function mapMarks.load()
    mapMarks.count, mapMarks.zoom = 0, nil
    if xiv.setting("mapIcons") and mapWindow.world == nil and mapWindow.zone.dungeon == nil then
        loadPlace({ ui = mapWindow.ui, zone = mapWindow.zone, x = 0, y = 0, scale = 1 })
        for _, near in ipairs(mapWindow.around) do
            if near.marked then
                loadPlace(near)
            end
        end
    end
    for index = mapMarks.count + 1, #mapMarks.marks do
        mapMarks.marks[index]:Hide()
    end
    mapMarks.place()
end

function mapMarks.nearest(reach)
    local best = nil
    for index = 1, mapMarks.count do
        local mark = mapMarks.marks[index]
        local dx = (mark.x - mapWindow.cx) * mapWindow.zoom
        local dy = (mark.y - mapWindow.cy) * mapWindow.zoom
        local distance = math.sqrt(dx * dx + dy * dy)
        if mark.shown and distance < reach then
            best, reach = mark, distance
        end
    end
    return best, reach
end

xiv.QuestMarks.watch(function()
    if mapWindow.root:IsShown() then
        mapMarks.load()
    end
end)
