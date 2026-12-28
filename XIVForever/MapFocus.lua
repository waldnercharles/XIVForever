local _, xiv = ...

local focus = {}
xiv.MapFocus = focus

local paper = xiv.PaperMap

focus.WHOLE = 1.25
focus.CLOSE = 1.9
focus.OFF = 600
focus.BEYOND = { fade = 0.6, show = 0, hide = 0.96 }
focus.VEIL = { pages = 3, grain = 6 }
focus.BORDER = { 158 / 255, 116 / 255, 62 / 255 }
focus.EXIT = { size = 256, length = 105, fields = 5, color = { 150 / 255, 58 / 255, 40 / 255 }, alpha = 0.85 }
focus.RIBBON = { width = 1024, height = 256, scale = 0.5, drop = 2, rise = 19, hold = 2.2, fade = 0.5 }
focus.TITLE_COLOR = { 62 / 255, 50 / 255, 38 / 255 }

function focus.nearness(q)
    local t = math.max(0, math.min(1, (focus.CLOSE - q) / (focus.CLOSE - focus.WHOLE)))
    return t * t * (3 - 2 * t)
end

function focus.setOrder(page, order)
    local base = page.view:GetFrameLevel()
    page.order = order
    page.shroud:SetFrameLevel(base + page.level + 2 * (order - 1))
    page.frame:SetFrameLevel(base + page.level + 2 * (order - 1) + 1)
    page.ribbon:SetFrameLevel(base + page.top + order - 1)
end

function focus.newPage(view, level, top)
    local R, V, color = focus.RIBBON, focus.VEIL, focus.BORDER
    local page = { view = view, level = level, top = top, ui = nil, zone = nil, alpha = 0, order = 0, zoom = nil, arrows = {},
        exits = 0, since = 0, told = 0, cx = 0, cy = 0 }
    page.shroud = CreateFrame("Frame", nil, view)
    page.veil = page.shroud:CreateTexture(nil, "BACKGROUND")
    page.veil:SetAllPoints()
    page.veil:SetTexture(paper.BARE, "REPEAT", "REPEAT", "TRILINEAR")
    page.veil:SetTexCoord(0, V.grain, 0, V.grain)
    paper.loose(page.veil)
    page.outline = page.shroud:CreateMaskTexture()
    page.outline:SetAllPoints()
    page.veil:AddMaskTexture(page.outline)

    page.frame = CreateFrame("Frame", nil, view)
    page.border = page.frame:CreateTexture(nil, "ARTWORK")
    page.border:SetAllPoints()
    page.border:SetVertexColor(color[1], color[2], color[3])
    paper.loose(page.border)

    page.ribbon = CreateFrame("Frame", nil, view)
    page.ribbon:SetPoint("TOP", view, "TOP", 0, -R.drop)
    page.ribbon:SetSize(R.width * R.scale, R.height * R.scale)
    page.band = page.ribbon:CreateTexture(nil, "ARTWORK")
    page.band:SetAllPoints()
    page.band:SetTexture(paper.RIBBON, "CLAMP", "CLAMP", "TRILINEAR")
    page.text = page.ribbon:CreateFontString(nil, "OVERLAY")
    page.text:SetWordWrap(false)
    page.shroud:Hide()
    page.frame:Hide()
    page.ribbon:Hide()
    return page
end

function focus.write(text, ui, font, size, width)
    xiv.Window.font(text, size, font)
    text:SetText(paper.mapName(ui))
    local full = text:GetUnboundedStringWidth()
    if full > width then
        xiv.Window.font(text, size * width / full, font)
    end
end

function focus.title(page)
    local style, R, color = xiv.MapWindow.titleStyle(), focus.RIBBON, focus.TITLE_COLOR
    page.text:SetTextColor(color[1], color[2], color[3])
    page.text:ClearAllPoints()
    page.text:SetPoint("CENTER", page.ribbon, "CENTER", 0, (R.rise - style.lower) * R.scale)
    focus.write(page.text, page.ui, style.font, style.size * R.scale, style.width * R.scale)
end

local function newArrow(page)
    local color = focus.EXIT.color
    local art = page.frame:CreateTexture(nil, "OVERLAY")
    art:SetTexture(paper.EXIT, "CLAMP", "CLAMP", "TRILINEAR")
    art:SetVertexColor(color[1], color[2], color[3], focus.EXIT.alpha)
    paper.loose(art)
    return { art = art, x = 0, y = 0 }
end

local function loadExits(page)
    local all, fields, length = rawget(_G, "XIVForeverMapLabels"), focus.EXIT.fields, focus.EXIT.length
    local exits = all and all[page.ui] and all[page.ui].exits or {}
    page.exits = #exits / fields
    for index = 1, page.exits do
        local at = (index - 1) * fields
        local dx, dy = exits[at + 4], exits[at + 5]
        local arrow = page.arrows[index] or newArrow(page)
        page.arrows[index] = arrow
        arrow.x, arrow.y = exits[at + 2] - dx * length, exits[at + 3] - dy * length
        arrow.art:SetRotation(math.atan2(-dy, dx))
        arrow.art:Show()
    end
    for index = page.exits + 1, #page.arrows do
        page.arrows[index].art:Hide()
    end
end

function focus.load(page, ui, zone)
    page.ui, page.zone, page.zoom = ui, zone, nil
    page.border:SetShown(zone.dungeon == nil)
    if zone.dungeon == nil then
        page.outline:SetTexture(paper.veilMask(ui), "CLAMP", "CLAMP", "TRILINEAR")
        page.border:SetTexture(paper.borderTexture(ui), "CLAMP", "CLAMP", "TRILINEAR")
    end
    loadExits(page)
    focus.title(page)
end

local function announced(page)
    local R = focus.RIBBON
    return math.max(0, math.min(1, (page.since + R.hold + R.fade - GetTime()) / R.fade))
end

function focus.announcing(page)
    return announced(page) ~= page.told
end

local function veilOver(page, near, beyond)
    if page.zone.dungeon then
        return 0
    end
    local size = paper.ZONE_PX
    local off = math.max(0, -page.cx, page.cx - size, -page.cy, page.cy - size) / focus.OFF
    return focus.BEYOND[beyond] * (beyond == "hide" and 1 or near) * math.max(0, 1 - off)
end

local function stretch(page, zoom)
    local size, art = paper.ZONE_PX * zoom, focus.EXIT.size * zoom
    page.zoom = zoom
    page.frame:SetSize(size, size)
    page.shroud:SetSize(size * focus.VEIL.pages, size * focus.VEIL.pages)
    for index = 1, page.exits do
        local arrow = page.arrows[index]
        arrow.art:SetSize(art, art)
        arrow.art:ClearAllPoints()
        arrow.art:SetPoint("CENTER", page.frame, "TOPLEFT", arrow.x * zoom, -arrow.y * zoom)
    end
end

local function put(page, zoom, near, beyond, veil, left)
    if page.zoom ~= zoom then
        stretch(page, zoom)
    end
    local x, y = (paper.ZONE_PX / 2 - page.cx) * zoom, (page.cy - paper.ZONE_PX / 2) * zoom
    page.frame:ClearAllPoints()
    page.frame:SetPoint("CENTER", page.view, "CENTER", x, y)
    page.shroud:ClearAllPoints()
    page.shroud:SetPoint("CENTER", page.view, "CENTER", x, y)

    local detail = beyond == "hide" and 1 or near
    page.shroud:SetAlpha(veil)
    page.shroud:SetShown(veil > 0)
    page.frame:SetAlpha(page.alpha * detail)
    page.frame:SetShown(detail > 0)
    page.told = announced(page)
    page.ribbon:SetAlpha(page.alpha * math.max(near, page.told))
    page.ribbon:Show()
    page.text:SetAlpha(math.max(0, 2 * page.alpha - 1) * math.max(0, 2 * left - 1))
end

function focus.hide(page)
    page.shroud:Hide()
    page.frame:Hide()
    page.ribbon:Hide()
end

function focus.place(pages, look, fit)
    local beyond, left, above = xiv.setting("mapBeyond"), 1, 0
    for order = #pages, 1, -1 do
        for _, page in ipairs(pages) do
            if page.order == order and page.alpha == 0 then
                focus.hide(page)
            elseif page.order == order then
                local zoom = look(page)
                local near, weight = focus.nearness(zoom / fit), math.min(page.alpha, left)
                local strength = veilOver(page, near, beyond) * weight
                put(page, zoom, near, beyond, strength > 0 and strength / (1 - above) or 0, left)
                left, above = left - weight, above + strength
            end
        end
    end
end
