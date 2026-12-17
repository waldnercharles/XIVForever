local _, xiv = ...

local scene = {}
xiv.QuestScene = scene

scene.WEIGHT = { [0] = 0, [4] = 1, [1] = 2, [2] = 3, [3] = 4 }
scene.ELITE = 2
scene.DROPS = 3
scene.SPAN = 0.45
scene.SCREEN = { aspect = 4 / 3, mid = 0.5 }
scene.BASE = { 0.16, 0.12, 0.1 }
scene.TINT = { map = { 0.8, 0.74, 0.66 }, screen = { 0.9, 0.9, 0.9 } }
scene.GROUND = { alpha = 0.45, reach = 0.6 }
scene.EDGE = { inner = 4, alpha = 0.6, outer = 1.5, outerAlpha = 0.3 }
scene.VIEW = 2.2
scene.SPREAD = 0.25
scene.DISTANCE = { pair = 2.6, single = 2.2 }
scene.FACING = 0.45
scene.RETRY = 0.25
scene.TRIES = 16

local function weight(db, npc)
    return scene.WEIGHT[db.Npc.rank(npc) or 0] or 0
end

local function target(db, id)
    local objectives = db.Quest.objectives(id)
    if not objectives then
        return nil, 0
    end
    local best, most = nil, -1
    for _, objective in ipairs(objectives[1] or {}) do
        local w = weight(db, objective[1])
        if w > most then
            best, most = objective[1], w
        end
    end
    if best then
        return best, most
    end
    local items = objectives[3]
    if not items or not items[1] then
        return nil, 0
    end
    local drops = db.Item.npcDrops(items[1][1])
    if not drops or #drops == 0 or #drops > scene.DROPS then
        return nil, 0
    end
    return drops[1], weight(db, drops[1])
end

local function screenOf(db, id, npc)
    local file = xiv.QUEST_SCREENS[db.Quest.zoneOrSort(id) or 0]
    if file or not npc then
        return file
    end
    return xiv.QUEST_SCREENS[db.Npc.zoneID(npc) or 0]
end

local function hasArt(map)
    return C_Map.GetMapArtLayers(map)[1] ~= nil
end

local function spawnSpot(db, npc)
    local best, list = nil, nil
    for zone, points in pairs(db.Npc.spawns(npc) or {}) do
        local map = xiv.QUEST_MAPS[zone]
        if map and (not list or #points > #list) then
            best, list = map, points
        end
    end
    if not best then
        return nil
    end
    local x, y, n = 0, 0, 0
    for _, point in ipairs(list) do
        if point[1] >= 0 then
            x, y, n = x + point[1], y + point[2], n + 1
        end
    end
    if n == 0 or not hasArt(best) then
        return nil
    end
    return best, x / n / 100, y / n / 100
end

local function hereSpot()
    local map = C_Map.GetBestMapForUnit("player")
    if not map or not hasArt(map) then
        return nil
    end
    local position = C_Map.GetPlayerMapPosition(map, "player")
    if not position then
        return nil
    end
    local x, y = position:GetXY()
    return map, x, y
end

local function giverShown()
    if not UnitExists("npc") or UnitIsUnit("npc", "player") or UnitIsPlayer("npc") then
        return false
    end
    local guid = UnitGUID("npc")
    return xiv.isSecret(guid) or not string.find(guid, "^GameObject")
end

function scene.compose(id)
    local db = xiv.QuestMarks.db
    local plan = { giver = giverShown() and "npc" or nil }
    local npc, w = nil, 0
    if db and id > 0 then
        npc, w = target(db, id)
        plan.screen = screenOf(db, id, npc)
        if not plan.screen and npc then
            plan.map, plan.x, plan.y = spawnSpot(db, npc)
        end
    end
    if not plan.screen and not plan.map then
        plan.map, plan.x, plan.y = hereSpot()
    end
    if npc and w >= scene.ELITE then
        plan.solo, plan.giver = npc, nil
    else
        plan.target = npc
    end
    if not (plan.screen or plan.map or plan.giver or plan.target or plan.solo) then
        return nil
    end
    return plan
end

local function shade(frame, layer, sublevel)
    local texture = frame:CreateTexture(nil, layer, nil, sublevel)
    texture:SetColorTexture(1, 1, 1, 1)
    return texture
end

local function fade(texture, orientation, from, to)
    texture:SetGradient(orientation, CreateColor(0, 0, 0, from), CreateColor(0, 0, 0, to))
end

local function strip(frame, layer, anchor, other, relative, otherRelative, thick, vertical, from, to)
    local texture = shade(frame, layer, 0)
    texture:SetPoint(anchor, frame, relative)
    texture:SetPoint(other, frame, otherRelative)
    if vertical then
        texture:SetHeight(thick)
        fade(texture, "VERTICAL", from, to)
    else
        texture:SetWidth(thick)
        fade(texture, "HORIZONTAL", from, to)
    end
    return texture
end

local function newEdges(banner)
    local E = scene.EDGE
    local holder, edges = banner.holder, banner.edges
    strip(edges, "OVERLAY", "TOPLEFT", "TOPRIGHT", "TOPLEFT", "TOPRIGHT", E.inner, true, 0, E.alpha)
    strip(edges, "OVERLAY", "BOTTOMLEFT", "BOTTOMRIGHT", "BOTTOMLEFT", "BOTTOMRIGHT", E.inner, true, E.alpha, 0)
    strip(edges, "OVERLAY", "TOPLEFT", "BOTTOMLEFT", "TOPLEFT", "BOTTOMLEFT", E.inner, false, E.alpha, 0)
    strip(edges, "OVERLAY", "TOPRIGHT", "BOTTOMRIGHT", "TOPRIGHT", "BOTTOMRIGHT", E.inner, false, 0, E.alpha)
    strip(holder, "BACKGROUND", "BOTTOMLEFT", "BOTTOMRIGHT", "TOPLEFT", "TOPRIGHT", E.outer, true, E.outerAlpha, 0)
    strip(holder, "BACKGROUND", "TOPLEFT", "TOPRIGHT", "BOTTOMLEFT", "BOTTOMRIGHT", E.outer, true, 0, E.outerAlpha)
    strip(holder, "BACKGROUND", "TOPRIGHT", "BOTTOMRIGHT", "TOPLEFT", "BOTTOMLEFT", E.outer, false, 0, E.outerAlpha)
    strip(holder, "BACKGROUND", "TOPLEFT", "BOTTOMLEFT", "TOPRIGHT", "BOTTOMRIGHT", E.outer, false, E.outerAlpha, 0)
end

local function apply(model)
    local want = model.want
    if want.unit then
        model:SetUnit(want.unit)
    else
        model:SetCreature(want.creature)
    end
    model:SetPortraitZoom(1)
    model:SetCamDistanceScale(want.distance)
    model:SetFacing(want.facing)
    model.tries = model.tries + 1
    model.at = GetTime()
end

local function tick(model)
    if model.tries == 0 then
        model:ClearModel()
        apply(model)
        return
    end
    if model.want.creature and not model:GetModelFileID() and model.tries < scene.TRIES
        and GetTime() - model.at >= scene.RETRY then
        apply(model)
    end
end

local function newModel(parent)
    local model = CreateFrame("PlayerModel", nil, parent)
    model.tries = 0
    model:SetScript("OnUpdate", tick)
    model:Hide()
    return model
end

function scene.new(parent)
    local banner = {}
    banner.holder = CreateFrame("Frame", nil, parent)
    banner.holder:SetFrameLevel(parent:GetFrameLevel() + 1)
    banner.clip = CreateFrame("Frame", nil, banner.holder)
    banner.clip:SetClipsChildren(true)
    banner.clip:SetAllPoints()
    banner.base = shade(banner.clip, "BACKGROUND", 0)
    banner.base:SetAllPoints()
    banner.base:SetVertexColor(scene.BASE[1], scene.BASE[2], scene.BASE[3], 1)
    banner.canvas = CreateFrame("Frame", nil, banner.clip)
    banner.canvas:SetAllPoints()
    banner.screen = banner.canvas:CreateTexture(nil, "BACKGROUND", nil, 1)
    banner.screen:SetAllPoints()
    banner.tiles = {}
    banner.ground = strip(banner.canvas, "ARTWORK", "BOTTOMLEFT", "BOTTOMRIGHT", "BOTTOMLEFT", "BOTTOMRIGHT", 1, true,
        scene.GROUND.alpha, 0)
    banner.models = { left = newModel(banner.clip), right = newModel(banner.clip), center = newModel(banner.clip) }
    banner.edges = CreateFrame("Frame", nil, banner.holder)
    banner.edges:SetAllPoints()
    banner.edges:SetFrameLevel(banner.clip:GetFrameLevel() + 2)
    newEdges(banner)
    banner.holder:Hide()
    return banner
end

function scene.hide(banner)
    banner.holder:Hide()
    for _, model in pairs(banner.models) do
        model:Hide()
    end
end

local function tileAt(banner, index)
    local tile = banner.tiles[index]
    if not tile then
        tile = banner.canvas:CreateTexture(nil, "BACKGROUND", nil, 1)
        banner.tiles[index] = tile
    end
    return tile
end

local function clamp(value, low, high)
    return math.max(low, math.min(high, value))
end

local function drawMap(banner, plan, w, h)
    local layer = C_Map.GetMapArtLayers(plan.map)[1]
    local files = C_Map.GetMapArtLayerTextures(plan.map, 1)
    local T = scene.TINT.map
    local cw = scene.SPAN * layer.layerWidth
    local ch = cw * h / w
    local left = clamp(plan.x * layer.layerWidth - cw / 2, 0, layer.layerWidth - cw)
    local top = clamp(plan.y * layer.layerHeight - ch / 2, 0, layer.layerHeight - ch)
    local k = w / cw
    local across = math.ceil(layer.layerWidth / layer.tileWidth)
    for i, file in ipairs(files) do
        local tile = tileAt(banner, i)
        local col, row = (i - 1) % across, math.floor((i - 1) / across)
        tile:SetTexture(file)
        tile:SetVertexColor(T[1], T[2], T[3], 1)
        tile:ClearAllPoints()
        tile:SetPoint("TOPLEFT", banner.canvas, "TOPLEFT", (col * layer.tileWidth - left) * k,
            -(row * layer.tileHeight - top) * k)
        tile:SetSize(layer.tileWidth * k, layer.tileHeight * k)
        tile:Show()
    end
end

local function drawScreen(banner, plan, w, h)
    local S, T = scene.SCREEN, scene.TINT.screen
    local half = S.aspect * h / w / 2
    banner.screen:SetTexture(plan.screen)
    banner.screen:SetTexCoord(0, 1, S.mid - half, S.mid + half)
    banner.screen:SetVertexColor(T[1], T[2], T[3], 1)
    banner.screen:Show()
end

local function same(a, b)
    return a.unit == b.unit and a.creature == b.creature and a.distance == b.distance and a.facing == b.facing
end

local function placeModel(model, banner, x, w, h, want)
    if not want then
        model:Hide()
        return
    end
    model:ClearAllPoints()
    model:SetPoint("TOPLEFT", banner.clip, "TOPLEFT", x, 0)
    model:SetSize(w, h)
    if model:IsShown() and same(model.want, want) then
        return
    end
    model.want = want
    model.tries = 0
    model:Show()
end

local function drawModels(banner, plan, w, h)
    local D, F = scene.DISTANCE, scene.FACING
    local models = banner.models
    local view = scene.VIEW * h
    local left, right, middle
    if plan.solo then
        middle = { creature = plan.solo, distance = D.single, facing = 0 }
    elseif plan.giver and plan.target then
        left = { unit = plan.giver, distance = D.pair, facing = F }
        right = { creature = plan.target, distance = D.pair, facing = -F }
    elseif plan.giver then
        middle = { unit = plan.giver, distance = D.single, facing = 0 }
    elseif plan.target then
        middle = { creature = plan.target, distance = D.single, facing = 0 }
    end
    placeModel(models.left, banner, scene.SPREAD * w - view / 2, view, h, left)
    placeModel(models.right, banner, (1 - scene.SPREAD) * w - view / 2, view, h, right)
    placeModel(models.center, banner, (w - view) / 2, view, h, middle)
end

function scene.draw(banner, plan, x, y, w, h)
    banner.holder:ClearAllPoints()
    banner.holder:SetPoint("TOPLEFT", banner.holder:GetParent(), "TOPLEFT", x, -y)
    banner.holder:SetSize(w, h)
    banner.screen:Hide()
    for _, tile in ipairs(banner.tiles) do
        tile:Hide()
    end
    if plan.screen then
        drawScreen(banner, plan, w, h)
    elseif plan.map then
        drawMap(banner, plan, w, h)
    end
    banner.ground:SetHeight(scene.GROUND.reach * h)
    drawModels(banner, plan, w, h)
    banner.holder:Show()
end
