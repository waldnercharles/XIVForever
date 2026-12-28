local _, xiv = ...

local ground = {}
xiv.MapGround = ground

local paper = xiv.PaperMap

ground.FILES = "Interface\\AddOns\\XIVForever_Maps\\Ground\\"
ground.WASH_FILES = "Interface\\AddOns\\XIVForever_Maps\\Wash\\"
ground.WASH_LEVEL = 4
ground.WASHES = { even = 0, soft = 0.55, full = 1 }
ground.ORIGIN = 32 * 1600 / 3
ground.LEVELS = {
    { side = 1600 / 3, count = 64, upTo = 1.3, sparse = true },
    { side = 2 * 1600 / 3, count = 32, upTo = 2.3 },
    { side = 4 * 1600 / 3, count = 16, upTo = 4.6 },
    { side = 8 * 1600 / 3, count = 8, upTo = 9.2 },
    { side = 16 * 1600 / 3, count = 4, upTo = math.huge },
}
ground.MARGIN = 48
ground.RATE = 9
ground.DONE = 0.01
ground.BAKED = 49
ground.ROW = 1000
ground.CITY_TILES = 4
ground.CITY_GRAIN = 2
ground.GRAINED = 2
ground.FINE = { side = 800 / 3, full = 0.35, none = 0.7 }

local function levelFor(u)
    for index, spec in ipairs(ground.LEVELS) do
        if u <= spec.upTo then
            return index
        end
    end
end

local function baked(map, index, row, col)
    local spec = ground.LEVELS[index]
    if row < 0 or col < 0 or row >= spec.count or col >= spec.count then
        return false
    end
    return string.byte(rawget(_G, "XIVForeverMapGround")[map][index - 1], row * spec.count + col + 1) == ground.BAKED
end

function ground.newGrain(frame, mask)
    local texture = frame:CreateTexture(nil, "ARTWORK")
    texture:SetTexture(ground.FILES .. "grain", "REPEAT", "REPEAT", "TRILINEAR")
    texture:SetAllPoints()
    paper.loose(texture)
    if mask then
        texture:AddMaskTexture(mask)
    end
    return texture
end

local function newLayer(view, index, level, files, sparse)
    local layer = { frame = CreateFrame("Frame", nil, view.frame), index = index, files = files, sparse = sparse, free = {}, held = {},
        alpha = 0, shown = false, u = nil, row = 0, col = 0, top = 0, left = 0, bottom = -1, right = -1 }
    layer.frame:SetAllPoints()
    layer.frame:SetFrameLevel(level)
    layer.frame:Hide()
    layer.sheet = CreateFrame("Frame", nil, layer.frame)
    layer.sheet:SetSize(1, 1)
    return layer
end

function ground.newView(parent, level, mask)
    local view = { frame = CreateFrame("Frame", nil, parent), layers = {}, grains = {}, mask = mask, map = nil, want = nil }
    view.frame:SetAllPoints()
    view.frame:SetFrameLevel(level)
    view.floors = xiv.MapFloors.newView(view.frame, level + #ground.LEVELS + 1, mask)
    view.cover = CreateFrame("Frame", nil, view.frame)
    view.cover:SetAllPoints()
    view.cover:SetFrameLevel(level + #ground.LEVELS + 2)
    for index = 1, #ground.LEVELS do
        view.grains[index] = ground.newGrain(view.cover, mask)
        view.grains[index]:Hide()
    end
    for index = #ground.LEVELS, 1, -1 do
        view.layers[index] = newLayer(view, index, level + #ground.LEVELS - index, ground.FILES, ground.LEVELS[index].sparse)
    end
    view.wash = newLayer(view, ground.WASH_LEVEL, level + #ground.LEVELS, ground.WASH_FILES, true)
    return view
end

local function release(layer, key)
    local tile = layer.held[key]
    layer.held[key] = nil
    layer.free[#layer.free + 1] = tile
    tile:Hide()
end

local function clear(layer)
    for key in pairs(layer.held) do
        release(layer, key)
    end
    layer.u, layer.bottom, layer.right = nil, layer.top - 1, layer.left - 1
end

local function take(view, layer)
    local tile = table.remove(layer.free)
    if tile == nil then
        tile = layer.frame:CreateTexture(nil, "ARTWORK")
        paper.loose(tile)
        if view.mask then
            tile:AddMaskTexture(view.mask)
        end
    end
    return tile
end

local function lay(layer, key, side)
    local tile = layer.held[key]
    local row, col = math.floor(key / ground.ROW), key % ground.ROW
    tile:ClearAllPoints()
    tile:SetPoint("TOPLEFT", layer.sheet, "TOPLEFT", (col - layer.col) * side, (layer.row - row) * side)
    tile:SetSize(side, side)
end

local function cover(view, layer, top, left, bottom, right, side)
    local index = layer.index
    for key in pairs(layer.held) do
        local row, col = math.floor(key / ground.ROW), key % ground.ROW
        if row < top or row > bottom or col < left or col > right then
            release(layer, key)
        end
    end
    for row = top, bottom do
        for col = left, right do
            local key = row * ground.ROW + col
            local drawn = baked(view.map, index, row, col)
            if layer.held[key] == nil and (drawn or not layer.sparse) then
                local tile = take(view, layer)
                layer.held[key] = tile
                local file = drawn and view.map .. "_" .. index - 1 .. "_" .. row .. "_" .. col or "sea"
                tile:SetTexture(layer.files .. file, "CLAMP", "CLAMP", "TRILINEAR")
                tile:Show()
                lay(layer, key, side)
            end
        end
    end
    layer.top, layer.left, layer.bottom, layer.right = top, left, bottom, right
end

local function placeLayer(view, layer)
    local whole = ground.LEVELS[layer.index].side
    local side = whole / view.u
    local px, py = (ground.ORIGIN - view.y) / whole, (ground.ORIGIN - view.x) / whole
    local across, down = (view.wide / 2 + ground.MARGIN) / side, (view.tall / 2 + ground.MARGIN) / side
    local top, left = math.max(0, math.floor(py - down)), math.max(0, math.floor(px - across))
    local bottom, right = math.max(top, math.floor(py + down)), math.max(left, math.floor(px + across))

    if layer.u ~= view.u then
        layer.u, layer.row, layer.col = view.u, math.floor(py), math.floor(px)
        for key in pairs(layer.held) do
            lay(layer, key, side)
        end
    end
    if top ~= layer.top or left ~= layer.left or bottom ~= layer.bottom or right ~= layer.right then
        cover(view, layer, top, left, bottom, right, side)
    end
    layer.sheet:ClearAllPoints()
    layer.sheet:SetPoint("TOPLEFT", view.frame, "CENTER", (layer.col - px) * side, (py - layer.row) * side)
end

local function placeGrain(view, index, share, side)
    local grain = view.grains[index]
    grain:SetShown(share > 0)
    if share > 0 then
        local left, top = (ground.ORIGIN - view.y - view.wide / 2 * view.u) / side, (ground.ORIGIN - view.x - view.tall / 2 * view.u) / side
        grain:SetTexCoord(left, left + view.wide * view.u / side, top, top + view.tall * view.u / side)
        grain:SetAlpha(share)
    end
end

local function reveal(layer, shown)
    if shown ~= layer.shown then
        layer.shown = shown
        layer.frame:SetShown(shown)
        if not shown then
            clear(layer)
        end
    end
end

local function show(view)
    local solid = #view.layers
    for index = #view.layers - 1, 1, -1 do
        if view.layers[index].alpha == 1 and not ground.LEVELS[index].sparse then
            solid = index
        end
    end
    local deepest = math.max(solid, view.want + 1)
    for index, layer in ipairs(view.layers) do
        local shown = layer.alpha > 0 and index <= deepest
        if shown then
            placeLayer(view, layer)
            layer.frame:SetAlpha(layer.alpha)
        end
        reveal(layer, shown)
    end
    local wash = view.wash
    if wash.alpha > 0 then
        placeLayer(view, wash)
        wash.frame:SetAlpha(wash.alpha)
    end
    reveal(wash, wash.alpha > 0)

    local F = ground.FINE
    local left = 1 - math.max(0, math.min(1, (F.none - view.u) / (F.none - F.full)))
    placeGrain(view, 1, 1 - left, F.side)
    for index = ground.GRAINED, #view.layers do
        local alpha = view.layers[index].alpha
        placeGrain(view, index, left * alpha, ground.LEVELS[index].side)
        left = left * (1 - alpha)
    end
end

local function aim(view, index)
    if index >= view.want then
        return 1
    end
    return 0
end

function ground.place(view, map, x, y, u, wide, tall)
    local cut = map ~= view.map
    if cut then
        for _, layer in ipairs(view.layers) do
            clear(layer)
        end
        clear(view.wash)
    end
    view.map, view.x, view.y, view.u, view.wide, view.tall = map, x, y, u, wide, tall
    view.want = levelFor(u)
    view.wash.alpha = ground.WASHES[xiv.setting("mapLand")]
    if cut then
        for index, layer in ipairs(view.layers) do
            layer.alpha = aim(view, index)
        end
    end
    show(view)
    xiv.MapFloors.place(view.floors, map, x, y, u, wide, tall)
end

function ground.fade(view, elapsed)
    if view.map == nil then
        return
    end
    local moved = false
    for index, layer in ipairs(view.layers) do
        local goal = aim(view, index)
        if layer.alpha ~= goal then
            layer.alpha = layer.alpha + (goal - layer.alpha) * math.min(1, elapsed * ground.RATE)
            if math.abs(goal - layer.alpha) < ground.DONE then
                layer.alpha = goal
            end
            moved = true
        end
    end
    if moved then
        show(view)
    end
    xiv.MapFloors.fade(view.floors, elapsed)
end

function ground.drop(view)
    for _, layer in ipairs(view.layers) do
        reveal(layer, false)
    end
    reveal(view.wash, false)
    for _, grain in ipairs(view.grains) do
        grain:Hide()
    end
    xiv.MapFloors.drop(view.floors)
    view.map = nil
end

function ground.newCity(parent, level, mask)
    local city = { frame = CreateFrame("Frame", nil, parent), tiles = {}, ui = nil, zoom = nil }
    city.frame:SetFrameLevel(level)
    city.frame:Hide()
    city.outline = city.frame:CreateMaskTexture()
    city.outline:SetAllPoints()
    for index = 1, ground.CITY_TILES ^ 2 do
        local tile = city.frame:CreateTexture(nil, "ARTWORK")
        paper.loose(tile)
        tile:AddMaskTexture(city.outline)
        if mask then
            tile:AddMaskTexture(mask)
        end
        city.tiles[index] = tile
    end

    city.cover = CreateFrame("Frame", nil, city.frame)
    city.cover:SetAllPoints()
    city.cover:SetFrameLevel(level + 1)
    city.grain = ground.newGrain(city.cover, mask)
    city.grain:AddMaskTexture(city.outline)
    city.grain:SetTexCoord(0, ground.CITY_GRAIN, 0, ground.CITY_GRAIN)
    return city
end

function ground.placeCity(city, ui, x, y, zoom)
    local count = ground.CITY_TILES
    if city.ui ~= ui then
        city.ui = ui
        city.outline:SetTexture(paper.landMask(ui), "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE", "TRILINEAR")
        for index, tile in ipairs(city.tiles) do
            tile:SetTexture(paper.tileTexture(ui, math.floor((index - 1) / count), (index - 1) % count), "CLAMP", "CLAMP", "TRILINEAR")
        end
    end
    if city.zoom ~= zoom then
        city.zoom = zoom
        local side = paper.ZONE_PX * zoom / count
        city.frame:SetSize(side * count, side * count)
        for index, tile in ipairs(city.tiles) do
            tile:ClearAllPoints()
            tile:SetPoint("TOPLEFT", city.frame, "TOPLEFT", (index - 1) % count * side, -math.floor((index - 1) / count) * side)
            tile:SetSize(side, side)
        end
    end
    city.frame:ClearAllPoints()
    city.frame:SetPoint("TOPLEFT", city.frame:GetParent(), "CENTER", -x * zoom, y * zoom)
end
