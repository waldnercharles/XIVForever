local _, xiv = ...

local mapRoute = {}
xiv.MapRoute = mapRoute

local mapWindow = xiv.MapWindow
local route = xiv.Route

mapRoute.GAP = 5
mapRoute.MOST = 240
mapRoute.EDGE = { width = 7, color = { 12 / 255, 40 / 255, 62 / 255 }, alpha = 0.55 }
mapRoute.CORE = { width = 3.5, color = { 96 / 255, 214 / 255, 250 / 255 }, alpha = 0.95 }
mapRoute.RIDE = 0.45
mapRoute.ROUGH = 0.35
mapRoute.TRAIL = {
    reach = 111,
    edge = { width = 5, color = mapRoute.EDGE.color, alpha = mapRoute.EDGE.alpha },
    core = { width = 2.5, color = mapRoute.CORE.color, alpha = mapRoute.CORE.alpha },
}

mapRoute.lines = {}
mapRoute.runs = {}
mapRoute.count = 0
mapRoute.first = 1
mapRoute.zoom = nil
mapRoute.x = nil
mapRoute.y = nil
mapRoute.trail = { lines = {}, runs = {}, count = 0, shown = 0, zone = nil, x = nil, y = nil, scale = nil }

local layer = CreateFrame("Frame", nil, mapWindow.view)
layer:SetAllPoints()
layer:SetFrameLevel(mapWindow.view:GetFrameLevel() + mapWindow.LEVELS.route)

local canvas = CreateFrame("Frame", nil, layer)
canvas:SetSize(1, 1)
mapRoute.canvas = canvas

local function newStroke(frame, spec, sublevel)
    local line = frame:CreateLine(nil, "ARTWORK", nil, sublevel)
    line:SetColorTexture(spec.color[1], spec.color[2], spec.color[3], 1)
    line:SetThickness(spec.width)
    return line
end

local function lineAt(index)
    local line = mapRoute.lines[index]
    if line == nil then
        line = { edge = newStroke(canvas, mapRoute.EDGE, 1), core = newStroke(canvas, mapRoute.CORE, 2) }
        mapRoute.lines[index] = line
    end
    return line
end

local function traceEvery(runs, zone, gap)
    local count, first = 0, 1
    local lastX, lastY = nil, nil
    for index = 1, route.count do
        local step = route.steps[index]
        if step.first then
            first, lastX, lastY = index, xiv.WorldMap.spot(zone, step.map, step.x, step.y)
        end
        if lastX then
            local x, y = xiv.WorldMap.spot(zone, step.map, step.toX, step.toY)
            if x == nil then
                lastX = nil
            elseif step.last or (x - lastX) ^ 2 + (y - lastY) ^ 2 >= gap * gap then
                count = count + 1
                local run = runs[count]
                if run == nil then
                    run = {}
                    runs[count] = run
                end
                run.x, run.y, run.toX, run.toY = lastX, lastY, x, y
                run.alpha = step.rough and mapRoute.ROUGH or step.ride and mapRoute.RIDE or 1
                run.first, run.last = first, index
                first, lastX, lastY = index + 1, x, y
            end
        end
    end
    return count
end

local function trace(runs, zone)
    if not xiv.setting("mapRoute") then
        return 0
    end
    local gap = mapRoute.GAP
    local count = traceEvery(runs, zone, gap)
    while count > mapRoute.MOST do
        gap = gap * 2
        count = traceEvery(runs, zone, gap)
    end
    return count
end

local function stretch()
    local zoom = mapWindow.zoom
    for index = 1, mapRoute.count do
        local line, run = mapRoute.lines[index], mapRoute.runs[index]
        for _, stroke in pairs(line) do
            stroke:SetStartPoint("TOPLEFT", canvas, run.x * zoom, -run.y * zoom)
            stroke:SetEndPoint("TOPLEFT", canvas, run.toX * zoom, -run.toY * zoom)
        end
    end
    mapRoute.zoom, mapRoute.x = zoom, nil
end

local function shownZone()
    if mapWindow.world then
        return nil
    end
    return mapWindow.zone
end

function mapRoute.trim()
    local instance, x, y = xiv.PaperMap.standing()
    if mapRoute.count == 0 or instance == nil then
        return
    end
    route.advance(instance, x, y)

    local runs, first = mapRoute.runs, 1
    while first <= mapRoute.count and runs[first].last < route.at do
        first = first + 1
    end
    if first ~= mapRoute.first then
        mapRoute.first = first
        stretch()
        for index = 1, mapRoute.count do
            mapRoute.lines[index].edge:SetShown(index >= first)
            mapRoute.lines[index].core:SetShown(index >= first)
        end
    end

    local px, py = xiv.WorldMap.spot(shownZone(), instance, x, y)
    if px and first <= mapRoute.count and runs[first].first <= route.at and (px ~= mapRoute.x or py ~= mapRoute.y) then
        mapRoute.x, mapRoute.y = px, py
        for _, stroke in pairs(mapRoute.lines[first]) do
            stroke:SetStartPoint("TOPLEFT", canvas, px * mapRoute.zoom, -py * mapRoute.zoom)
        end
    end
end

function mapRoute.place()
    if mapRoute.count == 0 then
        return
    end
    if mapRoute.zoom ~= mapWindow.zoom then
        stretch()
    end
    canvas:ClearAllPoints()
    canvas:SetPoint("TOPLEFT", mapWindow.view, "TOPLEFT", mapWindow.WIDTH / 2 - mapWindow.cx * mapWindow.zoom,
        mapWindow.cy * mapWindow.zoom - mapWindow.HEIGHT / 2)
end

function mapRoute.load()
    local count = trace(mapRoute.runs, shownZone())
    mapRoute.count, mapRoute.first, mapRoute.zoom = count, 1, nil
    for index = 1, count do
        local line, alpha = lineAt(index), mapRoute.runs[index].alpha
        line.edge:SetAlpha(mapRoute.EDGE.alpha * alpha)
        line.core:SetAlpha(mapRoute.CORE.alpha * alpha)
        line.edge:Show()
        line.core:Show()
    end
    for index = count + 1, #mapRoute.lines do
        mapRoute.lines[index].edge:Hide()
        mapRoute.lines[index].core:Hide()
    end
    mapRoute.place()
    mapRoute.trim()
end

local ring = CreateFrame("Frame", nil, xiv.Minimap.disc)
ring:SetPoint("CENTER")
ring:SetSize(1, 1)
ring:SetFrameLevel(xiv.Minimap.root:GetFrameLevel() + xiv.Minimap.LEVELS.route)
mapRoute.ring = ring

local function trailLine(index)
    local lines = mapRoute.trail.lines
    local line = lines[index]
    if line == nil then
        line = { edge = newStroke(ring, mapRoute.TRAIL.edge, 1), core = newStroke(ring, mapRoute.TRAIL.core, 2) }
        lines[index] = line
    end
    return line
end

local function within(ax, ay, dx, dy)
    local a = dx * dx + dy * dy
    local b = ax * dx + ay * dy
    local c = ax * ax + ay * ay - mapRoute.TRAIL.reach ^ 2
    local d = b * b - a * c
    if a == 0 or d <= 0 then
        return 1, 0
    end
    local root = math.sqrt(d)
    return math.max(0, (-b - root) / a), math.min(1, (-b + root) / a)
end

local function drawRun(line, ax, ay, dx, dy, from, to, alpha)
    for name, stroke in pairs(line) do
        stroke:SetStartPoint("CENTER", ring, ax + dx * from, -(ay + dy * from))
        stroke:SetEndPoint("CENTER", ring, ax + dx * to, -(ay + dy * to))
        stroke:SetAlpha(mapRoute.TRAIL[name].alpha * alpha)
        stroke:Show()
    end
end

function mapRoute.follow(zone, px, py, scale)
    local trail, shown = mapRoute.trail, 0
    if zone ~= trail.zone then
        trail.zone, trail.x = zone, nil
        trail.count = trace(trail.runs, zone)
    end
    if px == trail.x and py == trail.y and scale == trail.scale then
        return
    end
    trail.x, trail.y, trail.scale = px, py, scale

    for index = 1, trail.count do
        local run = trail.runs[index]
        if run.last >= route.at then
            local ax, ay = (run.x - px) * scale, (run.y - py) * scale
            if run.first <= route.at then
                ax, ay = 0, 0
            end
            local dx, dy = (run.toX - px) * scale - ax, (run.toY - py) * scale - ay
            local from, to = within(ax, ay, dx, dy)
            if from < to then
                shown = shown + 1
                drawRun(trailLine(shown), ax, ay, dx, dy, from, to, run.alpha)
            end
        end
    end
    for index = shown + 1, trail.shown do
        trail.lines[index].edge:Hide()
        trail.lines[index].core:Hide()
    end
    trail.shown = shown
end

function mapRoute.redraw()
    mapRoute.trail.zone = nil
    if mapWindow.root:IsShown() then
        mapRoute.load()
    end
end

route.watch(mapRoute.redraw)
