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
    pouch = { 440, 484, 52, 96 },
    crystal = { 440, 484, 98, 142 },
    minus = { 0, 56, 200, 256 },
    plus = { 60, 116, 200, 256 },
    number = { 120, 168, 200, 248 },
}
window.SYMBOL = { x = 344, y = 144, size = 32, columns = 5 }
window.SYMBOLS = { arrows = 0, bullets = 1, shard = 2, leather = 3, ink = 4, herbs = 5, gem = 6, gears = 7, ore = 8, mining = 9,
    fish = 10, food = 11 }
window.ITEMS_SIZE = 256
window.ITEMS = {
    empty = { 0, 88, 0, 88 },
    ring = { 92, 188, 0, 96 },
    sort = { 192, 248, 0, 56 },
    gear = { 124, 180, 112, 168 },
    name = { 184, 248, 112, 160 },
    lens = { 192, 224, 60, 92 },
    gil = { 228, 250, 60, 108 },
    field = { 0, 48, 92, 140 },
    fieldFocus = { 52, 100, 92, 140 },
    keys = { 0, 102, 142, 194 },
    hints = { 0, 120, 198, 254 },
    next = { 124, 180, 172, 228 },
    prev = { 180, 124, 172, 228 },
    point = { 184, 208, 164, 188 },
    list = { 188, 252, 190, 254 },
}
window.DEALS_W = 512
window.DEALS_H = 256
window.DEALS = {
    chosen = { 0, 128, 0, 128 },
    rolled = { 128, 256, 0, 128 },
    panel = { 256, 336, 0, 80 },
    band = { 336, 464, 0, 64 },
    bar = { 336, 464, 64, 96 },
    track = { 336, 464, 96, 128 },
    tick = { 256, 300, 82, 118 },
    check = { 0, 72, 128, 192 },
    never = { 80, 136, 128, 176 },
    cross = { 144, 188, 128, 172 },
}
window.PANEL_CAP = 15
window.BAND_CAP = 24
window.TOOLS = { all = 0, one = 1, guild = 2, junk = 3 }
window.TOOL = { size = 64, width = 256 }
window.TEXELS = 2
window.CORNER = 16
window.TOP = 64
window.BOTTOM = 32
window.REPEAT = 32
window.LINE_H = 4
window.LINE_CAP = 12
window.INSET_CAP = 6
window.FIELD_CAP = 10
window.FIELD_PAD = 4
window.HINTS_CAP = 20
window.NAME_CAP = 11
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
window.INNER = 8
window.FONT = xiv.wordFont("AxisRegular.ttf")
window.FONT_TITLE = xiv.wordFont("TrumpGothicMedium.ttf")
window.DESCENT = { body = 0.08, title = 0.17 }
window.TITLE = { size = 23, x = 6.5, base = 24.6, face = "title", color = { 0.8, 0.8, 0.8 } }
window.HEAD = {
    cap = 10, height = 28, disc = { x = 12.3, y = 13.8 },
    title = { size = 14, x = 23.2, base = 18.5, color = { 216 / 255, 216 / 255, 216 / 255 } },
    count = { size = 23, x = -13.7, base = 21, point = "BOTTOMRIGHT", face = "title", color = { 168 / 255, 151 / 255, 126 / 255 } },
}
window.BAND = { left = { 0.5, 32, 44.5, 87.5 }, rest = { 32, 127.5, 44.5, 87.5 }, cap = 16 }
window.GOLD_BAND = { left = { 0.5, 32, 0.5, 43.5 }, rest = { 32, 127.5, 0.5, 43.5 } }
window.THUMB = 40
window.MENU_ROWS = 7

local P, I = window.PARTS, window.ITEMS
local snap = xiv.Layout.snap

local function crisp(texture)
    texture:SetSnapToPixelGrid(false)
    texture:SetTexelSnappingBias(0)
end

local function place(region, parent, x, y)
    region:ClearAllPoints()
    region:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
end

function window.cut(parent, layer, name, w, h, rect, sublevel)
    local texture = parent:CreateTexture(nil, layer, nil, sublevel or 0)
    texture:SetTexture(window.TEXTURES .. name)
    texture:SetTexCoord(rect[1] / w, rect[2] / w, rect[3] / h, rect[4] / h)
    crisp(texture)
    return texture
end

local function atlas(parent, layer, rect, sublevel)
    return window.cut(parent, layer, "Parts", window.ATLAS_W, window.ATLAS_H, rect, sublevel)
end

local function items(parent, layer, rect, sublevel)
    return window.cut(parent, layer, "Items", window.ITEMS_SIZE, window.ITEMS_SIZE, rect, sublevel)
end

local function deals(parent, layer, rect, sublevel)
    return window.cut(parent, layer, "Deals", window.DEALS_W, window.DEALS_H, rect, sublevel)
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
window.put = sized
window.tiled = tiled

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

function window.layoutFrame(frame, parent, x, y, width, height, unit, pixels)
    local corner = window.CORNER * unit
    local top = window.TOP * unit
    local bottom = window.BOTTOM * unit
    local x2, x3, x4 = x + corner, x + width - corner, x + width
    local y2, y3, y4 = y + top, y + height - bottom, y + height
    if pixels then
        x, x2, x3, x4 = snap(x, pixels), snap(x2, pixels), snap(x3, pixels), snap(x4, pixels)
        y, y2, y3, y4 = snap(y, pixels), snap(y2, pixels), snap(y3, pixels), snap(y4, pixels)
    end
    local across = (x3 - x2) / (window.REPEAT * unit)
    local down = (y3 - y2) / (window.REPEAT * unit)

    sized(frame.topLeft, parent, x, y, x2 - x, y2 - y)
    sized(frame.top, parent, x2, y, x3 - x2, y2 - y)
    sized(frame.topRight, parent, x3, y, x4 - x3, y2 - y)
    sized(frame.left, parent, x, y2, x2 - x, y3 - y2)
    sized(frame.fill, parent, x2, y2, x3 - x2, y3 - y2)
    sized(frame.right, parent, x3, y2, x4 - x3, y3 - y2)
    sized(frame.bottomLeft, parent, x, y3, x2 - x, y4 - y3)
    sized(frame.bottom, parent, x2, y3, x3 - x2, y4 - y3)
    sized(frame.bottomRight, parent, x3, y3, x4 - x3, y4 - y3)

    frame.top:SetTexCoord(0, across, 0, 1)
    frame.bottom:SetTexCoord(0, across, 0, 1)
    frame.left:SetTexCoord(0, 1, 0, down)
    frame.right:SetTexCoord(0, 1, 0, down)
    frame.fill:SetTexCoord(0, across, 0, down)
end

function window.panel(parent, layer, sublevel)
    return {
        top = tiled(parent, layer, "WindowTop", "REPEAT", "CLAMP", sublevel),
        fill = tiled(parent, layer, "WindowFill", "REPEAT", "REPEAT", sublevel),
    }
end

function window.layoutPanel(panel, parent, x, y, width, height, unit)
    local step = window.REPEAT * unit
    local top = (window.TOP - window.INNER) * unit
    sized(panel.top, parent, x, y, width, top)
    sized(panel.fill, parent, x, y + top, width, height - top)
    panel.top:SetTexCoord(0, width / step, window.INNER / window.TOP, 1)
    panel.fill:SetTexCoord(0, width / step, 0, (height - top) / step)
end

function window.showFrame(frame, shown)
    for _, texture in pairs(frame) do
        texture:SetShown(shown)
    end
end

local function slices(cut, parent, layer, rect, cap, sublevel)
    local left, right, top, bottom = rect[1], rect[2], rect[3], rect[4]
    local texels = cap * window.TEXELS
    return {
        left = cut(parent, layer, { left, left + texels, top, bottom }, sublevel),
        middle = cut(parent, layer, { left + texels, right - texels, top, bottom }, sublevel),
        right = cut(parent, layer, { right - texels, right, top, bottom }, sublevel),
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
    return slices(atlas, parent, layer, P.line, window.LINE_CAP, sublevel)
end

function window.layoutLine(line, parent, x, y, width, unit)
    window.layoutSlices(line, parent, x, y, width, window.LINE_H * unit, unit)
end

function window.button(parent, layer, sublevel)
    return slices(atlas, parent, layer, P.button, window.BUTTON_CAP, sublevel)
end

function window.backdrop(parent, layer, sublevel)
    return slices(atlas, parent, layer, P.backdrop, window.BACKDROP_CAP, sublevel)
end

function window.hints(parent, layer, sublevel)
    return slices(items, parent, layer, I.hints, window.HINTS_CAP, sublevel)
end

function window.close(parent, layer, sublevel)
    return atlas(parent, layer, P.close, sublevel)
end

function window.icon(parent, layer, name, sublevel)
    return atlas(parent, layer, P[name], sublevel)
end

function window.item(parent, layer, name, sublevel)
    return items(parent, layer, I[name], sublevel)
end

function window.child(kind, parent)
    local frame = CreateFrame(kind)
    frame:SetParent(parent)
    return frame
end

function window.deal(parent, layer, name, sublevel)
    return deals(parent, layer, window.DEALS[name], sublevel)
end

function window.dealBand(parent, layer, sublevel)
    return slices(deals, parent, layer, window.DEALS.band, window.BAND_CAP, sublevel)
end

function window.setTool(texture, name)
    local T = window.TOOL
    local x = window.TOOLS[name] * T.size
    texture:SetTexture(window.TEXTURES .. "Tools", nil, nil, "TRILINEAR")
    texture:SetTexCoord(x / T.width, (x + T.size) / T.width, 0, 1)
    crisp(texture)
end

function window.symbol(parent, layer, sublevel)
    return atlas(parent, layer, P.pouch, sublevel)
end

function window.setSymbol(texture, name)
    local M, index = window.SYMBOL, window.SYMBOLS[name]
    local x, y = M.x + index % M.columns * M.size, M.y + math.floor(index / M.columns) * M.size
    texture:SetTexCoord(x / window.ATLAS_W, (x + M.size) / window.ATLAS_W, y / window.ATLAS_H, (y + M.size) / window.ATLAS_H)
end

local function nine(cut, parent, layer, rect, cap, sublevel)
    local texels = cap * window.TEXELS
    local xs = { rect[1], rect[1] + texels, rect[2] - texels, rect[2] }
    local ys = { rect[3], rect[3] + texels, rect[4] - texels, rect[4] }
    local pieces = { cap = cap }
    for row = 1, 3 do
        for col = 1, 3 do
            pieces[#pieces + 1] = cut(parent, layer, { xs[col], xs[col + 1], ys[row], ys[row + 1] }, sublevel)
        end
    end
    return pieces
end

function window.inset(parent, layer, sublevel)
    return nine(atlas, parent, layer, P.inset, window.INSET_CAP, sublevel)
end

function window.field(parent, layer, name, sublevel)
    return nine(items, parent, layer, I[name], window.FIELD_CAP, sublevel)
end

function window.dealPanel(parent, layer, sublevel)
    return nine(deals, parent, layer, window.DEALS.panel, window.PANEL_CAP, sublevel)
end

function window.number(parent, layer, sublevel)
    return nine(atlas, parent, layer, P.number, window.FIELD_CAP, sublevel)
end

function window.name(parent, layer, sublevel)
    return nine(items, parent, layer, I.name, window.NAME_CAP, sublevel)
end

function window.layoutInset(pieces, parent, x, y, width, height, unit)
    local cap = pieces.cap * unit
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

function window.tile(parent, icon)
    local tile = {}
    tile.icon = section(parent, "ARTWORK", icon, 0)
    tile.flash = section(parent, "ARTWORK", icon, 1)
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

function window.font(text, size, path)
    path = path or window.FONT
    if not xiv.loadFont(path) then
        path = STANDARD_TEXT_FONT
    end
    text:SetFont(path, size, "")
end

function window.base(text, parent, x, base, size, point, face)
    text:ClearAllPoints()
    text:SetPoint(point or "BOTTOMLEFT", parent, "TOPLEFT", x, -(base + window.DESCENT[face or "body"] * size))
end

function window.label(parent, justify)
    local label = parent:CreateFontString(nil, "OVERLAY")
    label:SetJustifyH(justify or "LEFT")
    label:SetWordWrap(false)
    label:SetShadowColor(0, 0, 0, 0.85)
    label:SetShadowOffset(1, -1)
    return label
end

function window.ink(label, color, alpha)
    label:SetTextColor(color[1], color[2], color[3], alpha or 1)
end

function window.text(parent, justify, size, color, path)
    local label = window.label(parent, justify)
    window.font(label, size, path)
    window.ink(label, color)
    return label
end

function window.write(label, parent, spec, text, x, y)
    local color = spec.color
    window.font(label, spec.size, spec.face == "title" and window.FONT_TITLE or window.FONT)
    label:SetText(text)
    label:SetTextColor(color[1], color[2], color[3])
    window.base(label, parent, (x or 0) + spec.x, (y or 0) + spec.base, spec.size, spec.point, spec.face)
end

local function mapArt(parent, layer, part)
    local texture = parent:CreateTexture(nil, layer)
    xiv.PaperMap.art(texture, part)
    crisp(texture)
    return texture
end

function window.head(parent)
    return {
        left = mapArt(parent, "BORDER", "groupLeft"),
        middle = mapArt(parent, "BORDER", "groupMiddle"),
        right = mapArt(parent, "BORDER", "groupRight"),
        disc = mapArt(parent, "ARTWORK", "disc"),
        title = window.label(parent),
        count = window.label(parent, "RIGHT"),
    }
end

function window.layoutHead(head, parent, x, y, width, title, count)
    local H = window.HEAD
    sized(head.left, parent, x, y, H.cap, H.height)
    sized(head.middle, parent, x + H.cap, y, width - 2 * H.cap, H.height)
    sized(head.right, parent, x + width - H.cap, y, H.cap, H.height)

    xiv.PaperMap.fit(head.disc, "disc")
    head.disc:ClearAllPoints()
    head.disc:SetPoint("CENTER", parent, "TOPLEFT", x + H.disc.x, -(y + H.disc.y))

    window.write(head.title, parent, H.title, title, x, y)
    window.write(head.count, parent, H.count, count, x + width, y)
end

local function menuArt(parent, layer, part, rect, sublevel)
    return xiv.MenuView.draw.image(parent, layer, part, rect, sublevel)
end

function window.band(parent, alpha, look)
    local list, B = xiv.MenuView.PARTS.list, look or window.BAND
    local band = { left = menuArt(parent, "BORDER", list, B.left), rest = menuArt(parent, "BORDER", list, B.rest) }
    band.left:SetAlpha(alpha)
    band.rest:SetAlpha(alpha)
    return band
end

function window.showBand(band, shown)
    band.left:SetShown(shown)
    band.rest:SetShown(shown)
end

function window.layoutBand(band, parent, x, y, width, height)
    local cap = window.BAND.cap
    sized(band.left, parent, x, y, cap, height)
    sized(band.rest, parent, x + cap, y, width - cap, height)
end

function window.handWidth(height)
    local rect = xiv.MenuView.PARTS.cursor.rect
    return height * (rect[2] - rect[1]) / (rect[4] - rect[3])
end

function window.hand(parent, height, sublevel)
    local part = xiv.MenuView.PARTS.cursor
    local hand = menuArt(parent, "OVERLAY", part, part.rect, sublevel)
    hand:SetSize(window.handWidth(height), height)
    return hand
end

function window.thumb(parent)
    local part = xiv.MenuView.PARTS.scroll
    return xiv.MenuView.draw.verticalThree(parent, "OVERLAY", part, part.rect, part.cap)
end

function window.layoutThumb(thumb, parent, x, y, width, room, part, at, least)
    local draw = xiv.MenuView.draw
    draw.showVertical(thumb, part < 1)
    if part < 1 then
        local size = math.max(least or window.THUMB, room * part)
        draw.layoutVertical(thumb, parent, x, y + (room - size) * at, width, size)
    end
end
