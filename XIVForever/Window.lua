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
window.THUMB = 40
window.MENU_ROWS = 7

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

function window.band(parent, alpha)
    local list, B = xiv.MenuView.PARTS.list, window.BAND
    local band = { left = menuArt(parent, "BORDER", list, B.left), rest = menuArt(parent, "BORDER", list, B.rest) }
    band.left:SetAlpha(alpha)
    band.rest:SetAlpha(alpha)
    return band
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
