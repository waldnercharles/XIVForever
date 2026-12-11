local _, xiv = ...

local window = {}
xiv.Window = window

window.TEXTURES = xiv.MEDIA .. "Textures\\Window\\"
window.ATLAS_W = 512
window.ATLAS_H = 256
window.PARTS = {
    topLeft = { 0, 32, 0, 128 },
    topRight = { 32, 64, 0, 128 },
    bottomLeft = { 64, 96, 0, 64 },
    bottomRight = { 96, 128, 0, 64 },
    close = { 64, 120, 64, 120 },
    tile = { 128, 224, 0, 96 },
    glow = { 224, 368, 0, 144 },
    inset = { 368, 420, 0, 48 },
    line = { 368, 432, 48, 56 },
    button = { 0, 200, 144, 200 },
    backdrop = { 208, 336, 144, 192 },
}
window.TEXELS = 2
window.CORNER = 16
window.TOP = 64
window.BOTTOM = 32
window.REPEAT = 32
window.LINE_H = 4
window.LINE_CAP = 12
window.INSET_CAP = 6
window.BUTTON_CAP = 16
window.BACKDROP_CAP = 16
window.CLOSE = 28
window.TILE = 48
window.ICON = 40
window.ICON_X = 4
window.ICON_Y = 3
window.FLASH_Y = 4
window.GLOW = 72
window.GLOW_OUT = 12
window.SECTION = 80
window.SECTION_COLUMNS = 3
window.SECTIONS_W = 256

local P = window.PARTS

local function crisp(texture)
    texture:SetSnapToPixelGrid(false)
    texture:SetTexelSnappingBias(0)
end

local function place(region, parent, x, y)
    region:ClearAllPoints()
    region:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
end

local function atlas(parent, layer, rect, sublevel)
    local texture = parent:CreateTexture(nil, layer, nil, sublevel or 0)
    texture:SetTexture(window.TEXTURES .. "Parts")
    texture:SetTexCoord(rect[1] / window.ATLAS_W, rect[2] / window.ATLAS_W, rect[3] / window.ATLAS_H, rect[4] / window.ATLAS_H)
    crisp(texture)
    return texture
end

local function tiled(parent, layer, name, across, down, sublevel)
    local texture = parent:CreateTexture(nil, layer, nil, sublevel or 0)
    texture:SetTexture(window.TEXTURES .. name, across, down)
    crisp(texture)
    return texture
end

local function sized(region, parent, x, y, width, height)
    place(region, parent, x, y)
    region:SetSize(math.max(0.01, width), math.max(0.01, height))
end

function window.frame(parent, layer, sublevel)
    return {
        topLeft = atlas(parent, layer, P.topLeft, sublevel),
        top = tiled(parent, layer, "WindowTop", "REPEAT", "CLAMP", sublevel),
        topRight = atlas(parent, layer, P.topRight, sublevel),
        left = tiled(parent, layer, "WindowLeft", "CLAMP", "REPEAT", sublevel),
        fill = tiled(parent, layer, "WindowFill", "REPEAT", "REPEAT", sublevel),
        right = tiled(parent, layer, "WindowRight", "CLAMP", "REPEAT", sublevel),
        bottomLeft = atlas(parent, layer, P.bottomLeft, sublevel),
        bottom = tiled(parent, layer, "WindowBottom", "REPEAT", "CLAMP", sublevel),
        bottomRight = atlas(parent, layer, P.bottomRight, sublevel),
    }
end

function window.layoutFrame(frame, parent, x, y, width, height, unit)
    local corner = window.CORNER * unit
    local top = window.TOP * unit
    local bottom = window.BOTTOM * unit
    local middle = width - 2 * corner
    local side = height - top - bottom
    local across = middle / (window.REPEAT * unit)
    local down = side / (window.REPEAT * unit)
    local right = x + width - corner
    local low = y + height - bottom

    sized(frame.topLeft, parent, x, y, corner, top)
    sized(frame.top, parent, x + corner, y, middle, top)
    sized(frame.topRight, parent, right, y, corner, top)
    sized(frame.left, parent, x, y + top, corner, side)
    sized(frame.fill, parent, x + corner, y + top, middle, side)
    sized(frame.right, parent, right, y + top, corner, side)
    sized(frame.bottomLeft, parent, x, low, corner, bottom)
    sized(frame.bottom, parent, x + corner, low, middle, bottom)
    sized(frame.bottomRight, parent, right, low, corner, bottom)

    frame.top:SetTexCoord(0, across, 0, 1)
    frame.bottom:SetTexCoord(0, across, 0, 1)
    frame.left:SetTexCoord(0, 1, 0, down)
    frame.right:SetTexCoord(0, 1, 0, down)
    frame.fill:SetTexCoord(0, across, 0, down)
end

function window.showFrame(frame, shown)
    for _, texture in pairs(frame) do
        texture:SetShown(shown)
    end
end

local function slices(parent, layer, rect, cap, sublevel)
    local left, right, top, bottom = rect[1], rect[2], rect[3], rect[4]
    local texels = cap * window.TEXELS
    return {
        left = atlas(parent, layer, { left, left + texels, top, bottom }, sublevel),
        middle = atlas(parent, layer, { left + texels, right - texels, top, bottom }, sublevel),
        right = atlas(parent, layer, { right - texels, right, top, bottom }, sublevel),
        cap = cap,
    }
end

function window.layoutSlices(slice, parent, x, y, width, height, unit)
    local cap = math.min(width / 2, slice.cap * unit)
    sized(slice.left, parent, x, y, cap, height)
    sized(slice.middle, parent, x + cap, y, width - 2 * cap, height)
    sized(slice.right, parent, x + width - cap, y, cap, height)
end

function window.showSlices(slice, shown)
    slice.left:SetShown(shown)
    slice.middle:SetShown(shown)
    slice.right:SetShown(shown)
end

function window.tintSlices(slice, r, g, b, a)
    slice.left:SetVertexColor(r, g, b, a)
    slice.middle:SetVertexColor(r, g, b, a)
    slice.right:SetVertexColor(r, g, b, a)
end

function window.blendSlices(slice, mode)
    slice.left:SetBlendMode(mode)
    slice.middle:SetBlendMode(mode)
    slice.right:SetBlendMode(mode)
end

function window.line(parent, layer, sublevel)
    return slices(parent, layer, P.line, window.LINE_CAP, sublevel)
end

function window.layoutLine(line, parent, x, y, width, unit)
    window.layoutSlices(line, parent, x, y, width, window.LINE_H * unit, unit)
end

function window.button(parent, layer, sublevel)
    return slices(parent, layer, P.button, window.BUTTON_CAP, sublevel)
end

function window.backdrop(parent, layer, sublevel)
    return slices(parent, layer, P.backdrop, window.BACKDROP_CAP, sublevel)
end

function window.close(parent, layer, sublevel)
    return atlas(parent, layer, P.close, sublevel)
end

function window.inset(parent, layer, sublevel)
    local rect = P.inset
    local cap = window.INSET_CAP * window.TEXELS
    local xs = { rect[1], rect[1] + cap, rect[2] - cap, rect[2] }
    local ys = { rect[3], rect[3] + cap, rect[4] - cap, rect[4] }
    local pieces = {}
    for row = 1, 3 do
        for col = 1, 3 do
            pieces[#pieces + 1] = atlas(parent, layer, { xs[col], xs[col + 1], ys[row], ys[row + 1] }, sublevel)
        end
    end
    return pieces
end

function window.layoutInset(pieces, parent, x, y, width, height, unit)
    local cap = window.INSET_CAP * unit
    local xs = { x, x + cap, x + width - cap }
    local ws = { cap, width - 2 * cap, cap }
    local ys = { y, y + cap, y + height - cap }
    local hs = { cap, height - 2 * cap, cap }
    local index = 0
    for row = 1, 3 do
        for col = 1, 3 do
            index = index + 1
            sized(pieces[index], parent, xs[col], ys[row], ws[col], hs[row])
        end
    end
end

local function section(parent, layer, index, sublevel)
    local texture = parent:CreateTexture(nil, layer, nil, sublevel or 0)
    texture:SetTexture(window.TEXTURES .. "Sections")
    local size = window.SECTION / window.SECTIONS_W
    local col = (index - 1) % window.SECTION_COLUMNS
    local row = math.floor((index - 1) / window.SECTION_COLUMNS)
    texture:SetTexCoord(col * size, (col + 1) * size, row * size, (row + 1) * size)
    crisp(texture)
    return texture
end

function window.tile(parent, index)
    local tile = {}
    tile.icon = section(parent, "ARTWORK", index, 0)
    tile.flash = section(parent, "ARTWORK", index, 1)
    tile.flash:SetBlendMode("ADD")
    tile.frame = atlas(parent, "ARTWORK", P.tile, 2)
    tile.glow = atlas(parent, "ARTWORK", P.glow, 3)
    return tile
end

function window.layoutTile(tile, parent, x, y, unit)
    local icon = window.ICON * unit
    sized(tile.icon, parent, x + window.ICON_X * unit, y + window.ICON_Y * unit, icon, icon)
    sized(tile.flash, parent, x + window.ICON_X * unit, y + window.FLASH_Y * unit, icon, icon)
    sized(tile.frame, parent, x, y, window.TILE * unit, window.TILE * unit)
    local out = window.GLOW_OUT * unit
    sized(tile.glow, parent, x - out, y - out, window.GLOW * unit, window.GLOW * unit)
end
