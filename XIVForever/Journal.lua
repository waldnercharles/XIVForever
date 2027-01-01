local _, xiv = ...

local tr = xiv.text

local journal = {}
xiv.Journal = journal

journal.ART = xiv.MEDIA .. "Textures\\Journal"
journal.MARKS = xiv.MEDIA .. "Textures\\QuestMarks"
journal.FONT = xiv.wordFont("AxisRegular.ttf")
journal.NUMBERS = xiv.MEDIA .. "Fonts\\TrumpGothicMedium.ttf"
journal.ATLAS_W = 1024
journal.ATLAS_H = 512
journal.PARTS = {
    topLeft = { 0, 314, 0, 168 },
    bottomLeft = { 0, 378, 184, 365 },
    top = { 336, 344, 0, 28 },
    bottom = { 352, 360, 0, 44 },
    side = { 368, 406, 0, 8 },
    disc = { 416, 492, 0, 76 },
    reward = { 500, 537, 0, 37 },
    description = { 544, 581, 0, 37 },
    underline = { 592, 716, 0, 14 },
    exp = { 736, 808, 0, 72 },
    gil = { 816, 888, 0, 72 },
    panel = { 0, 746, 372, 471 },
    line = { 0, 780, 480, 484 },
    vine = { 400, 470, 96, 288 },
    crest = { 480, 644, 96, 152 },
    upgrade = { 656, 704, 96, 147 },
    cross = { 896, 933, 0, 36 },
    picked = { 720, 792, 96, 168 },
    sack = { 808, 888, 96, 176 },
    objectives = { 940, 977, 0, 37 },
    chain = { 980, 1017, 0, 37 },
}
journal.TEXEL = 0.5
journal.STRETCH_INSET = 2
journal.ASCENT = 0.88
journal.CAP = 0.77

journal.REWARD = tr("Reward")
journal.BASE = tr("Base Reward")
journal.OPTIONS = tr("Options")
journal.DESCRIPTION = tr("Description")
journal.LEVEL = tr("Lv. %d")
journal.REQUEST = tr("Item Request")

journal.HEADS = { "objectives", "reward", "description", "chain" }

journal.W = 452
journal.OUT = 1.5
journal.TOP_BAR = 14
journal.SIDE = 19
journal.BOTTOM_BAR = 22
journal.BOTTOM_REACH = 89
journal.CREST_Y = -12.5
journal.CREST_TRIM = 1
journal.HALO_COPIES = 8
journal.PAGE = { inset = 10, top = { 237 / 255, 230 / 255, 222 / 255 }, bottom = { 226 / 255, 221 / 255, 211 / 255 } }
journal.EMBLEM = { size = 72, y = 1.5 }
journal.DISC = { x = 46.3, y = 45.8, size = 34, text = 20, color = { 0.92, 0.92, 0.92 } }
journal.TITLE = { size = 16, base = 56.3, room = 326, min = 11, color = { 0.15, 0.14, 0.13 } }
journal.RULE = { y = 86, inset = 26, h = 2 }
journal.HEAD = { after = 28.3, icon = 17, iconX = 33, rise = 5.6, x = 43.5, size = 14,
    fill = { 0.97, 0.97, 0.96 }, edge = { 0.1, 0.1, 0.1 }, halo = { { r = 0.5, a = 0.45 }, { r = 1, a = 0.2 }, { r = 1.6, a = 0.08 } } }
journal.SUB = { first = 21.3, after = 30.7, x = 41, size = 14 }
journal.PANEL = { x = 39.5, w = 373, h = 49.5, below = 5.5, belowSub = 6.5, cap = 8 }
journal.BODY = { first = 21.5, pitch = 20, x = 41, w = 370, size = 14, lines = 10, pad = 2,
    color = { 0.25, 0.23, 0.21 } }
journal.BANNER = { top = 11.3, h = 114.7, head = 19.7 }
journal.HINT = { key = "PADRSTICKAXIS", label = tr("Scroll"), h = 18.7, below = 16.7, left = 8.5, glyph = 18, gap = 5,
    right = 7.7, size = 12, alpha = 0.8, color = { 0.92, 0.92, 0.92 } }
journal.FOOT = { text = 14, panel = 26.2, tight = 0.3, button = 23.5, bottom = 43.7 }
journal.BUTTON = { w = 140, h = 28, gap = 38, mid = 12, size = 12, inset = 3, pill = 20, text = { 1, 1, 1 },
    off = { 0.475, 0.7 }, offText = { 0.5, 0.5, 0.5 } }
journal.ENTRY = { x = 15.2, icon = 36, gap = 2, mid = 26.9, right = 77.5, base = 39, pitch = 85.3, size = 23, barH = 7,
    barDrop = 1.3, fill = { 0.99, 0.99, 0.99 }, edge = { 0.1, 0.1, 0.1 }, halo = { { r = 0.6, a = 0.5 }, { r = 1.2, a = 0.25 }, { r = 2, a = 0.1 } } }
journal.TAG = { size = 13.5, x = -1, rise = 4.3, fill = { 1, 0.99, 0.89 }, edge = { 0.4, 0.31, 0.12 }, halo = journal.ENTRY.halo }
journal.SLOT = { size = 36, pitch = 34, mid = 26.5, count = 12, countRight = 45.25, countInset = 2.15, countBase = 44.3,
    ghost = 0.45 }
journal.PICKED = { x = -3.1, y = -4.1, size = 42.2 }
journal.PICK_GLOW = { file = "Interface\\QuestFrame\\UI-QuestItemHighlight", w = 256, h = 64, left = 8, right = 45, top = 8,
    bottom = 45, pad = 1, frame = { 2.75, 1.75, 45.25, 43.75 } }
journal.INLINE = { x = 18.2, gap = 10.6, limit = 290, row = 43.4, grow = 41.2 }
journal.MARK = { upgrade = { x = -1.5, y = -2, edge = 1.3, dark = 0.9 }, gil = { x = 29.5, y = -1.5, size = 20 }, cross = { x = 0, y = 30 } }
journal.DARK = { line = { x = 11.5, y = 33.1 },
    close = { right = 19, y = 20.5 } }
journal.ITEMS = { w = 252, x = 13.1, y = 48.4, size = 48, pitch = 45, button = 100.7, gap = 13.8, mid = 114.3, bottom = 31.9,
    shift = -1.9 }
journal.ASK = { w = 400, top = 22, side = 28, size = 14, gap = 24, bottom = 22, button = 140, buttonGap = 32,
    color = { 0.93, 0.93, 0.93 } }
journal.HAND = 37
journal.HAND_X = { button = -5.7, slot = -2 }
journal.HAND_DROP = 0.5
journal.HAND_LEVEL = 10
journal.SPOTS = {
    accept = { "CENTER", 0.78, 0.42 },
    result = { "TOP", 0.5, 0.1 },
    request = { "CENTER", 0.5, 0.45 },
    ask = { "CENTER", 0.5, 0.45 },
}
journal.MOVABLE = { accept = true, result = true, request = true }
journal.CLAIM = "journalScroll"
journal.STICK = { PADRSTICKUP = -1, PADRSTICKDOWN = 1 }

journal.main = nil
journal.asking = nil
journal.tipping = false
journal.stick = false
journal.stickButtons = nil

local function view()
    return xiv.MenuView
end

local function crisp(texture)
    texture:SetSnapToPixelGrid(false)
    texture:SetTexelSnappingBias(0)
end

local function track(panel, region)
    panel.all[#panel.all + 1] = region
    region:Hide()
    return region
end

local function coords(texture, rect, flip, insetU, insetV)
    local W, H = journal.ATLAS_W, journal.ATLAS_H
    local left, right = (rect[1] + insetU) / W, (rect[2] - insetU) / W
    if flip then
        left, right = right, left
    end
    texture:SetTexCoord(left, right, (rect[3] + insetV) / H, (rect[4] - insetV) / H)
end
journal.coords = coords

local function part(panel, layer, sublevel, rect, flip, insetU, insetV)
    local texture = panel.frame:CreateTexture(nil, layer, nil, sublevel)
    texture:SetTexture(journal.ART)
    coords(texture, rect, flip, insetU or 0, insetV or 0)
    crisp(texture)
    return track(panel, texture)
end

local function windowCoords(texture, rect)
    local W = xiv.Window
    texture:SetTexture(W.TEXTURES .. "Parts")
    texture:SetTexCoord(rect[1] / W.ATLAS_W, rect[2] / W.ATLAS_W, rect[3] / W.ATLAS_H, rect[4] / W.ATLAS_H)
end

local function windowPart(panel, layer, sublevel, rect)
    local texture = panel.frame:CreateTexture(nil, layer, nil, sublevel)
    windowCoords(texture, rect)
    crisp(texture)
    return track(panel, texture)
end

local function text(panel, path, size, sublevel)
    local fs = panel.frame:CreateFontString(nil, "OVERLAY")
    fs:SetDrawLayer("OVERLAY", sublevel or 1)
    fs:SetFont(path, size, "")
    fs:SetWordWrap(false)
    fs:SetShadowOffset(0, 0)
    return track(panel, fs)
end

local function edged(panel, path, size, style)
    local label = { copies = {} }
    local edge = style.edge
    for _, ring in ipairs(style.halo) do
        for _ = 1, journal.HALO_COPIES do
            local copy = text(panel, path, size, 0)
            copy:SetTextColor(edge[1], edge[2], edge[3], ring.a)
            label.copies[#label.copies + 1] = copy
        end
    end
    label.fs = text(panel, path, size, 1)
    label.fs:SetTextColor(style.fill[1], style.fill[2], style.fill[3])

    local n = journal.HALO_COPIES
    for k, ring in ipairs(style.halo) do
        local turn = (k - 1) % 2 / 2
        for i = 1, n do
            local angle = 2 * math.pi * (i - 1 + turn) / n
            local copy = label.copies[(k - 1) * n + i]
            copy:SetPoint("CENTER", label.fs, "CENTER", ring.r * math.cos(angle), ring.r * math.sin(angle))
        end
    end
    return label
end

local function setEdged(label, value)
    for _, copy in ipairs(label.copies) do
        copy:SetText(value)
        copy:Show()
    end
    label.fs:SetText(value)
    label.fs:Show()
end

local function place(region, panel, x, y, w, h)
    region:ClearAllPoints()
    region:SetPoint("TOPLEFT", panel.frame, "TOPLEFT", x, -y)
    region:SetSize(math.max(0.01, w), math.max(0.01, h))
    region:Show()
end

local function anchor(region, panel, point, x, y)
    region:ClearAllPoints()
    region:SetPoint(point, panel.frame, "TOPLEFT", x, -y)
    region:Show()
end

local function pixel(panel, units)
    return math.floor(units * panel.pixels + 0.5) / panel.pixels
end

local function placeOnPixels(region, panel, x, y, w, h)
    local left, top = pixel(panel, x), pixel(panel, y)
    place(region, panel, left, top, pixel(panel, x + w) - left, pixel(panel, y + h) - top)
end

local function capMiddle(base, size)
    return base - journal.CAP * size / 2
end

local function newHead(panel, rect)
    local H = journal.HEAD
    return { icon = part(panel, "ARTWORK", 2, rect), label = edged(panel, journal.FONT, H.size, H) }
end

local function newPanel(panel)
    local rect = journal.PARTS.panel
    local cap = journal.PANEL.cap / journal.TEXEL
    return {
        top = part(panel, "ARTWORK", 0, { rect[1], rect[2], rect[3], rect[3] + cap }),
        middle = part(panel, "ARTWORK", 0, { rect[1], rect[2], rect[3] + cap, rect[4] - cap }),
        bottom = part(panel, "ARTWORK", 0, { rect[1], rect[2], rect[4] - cap, rect[4] }),
    }
end

local function newEntry(panel, rect)
    local E = journal.ENTRY
    return {
        icon = part(panel, "ARTWORK", 2, rect),
        bar = part(panel, "ARTWORK", 1, journal.PARTS.underline),
        number = edged(panel, journal.NUMBERS, E.size, E),
    }
end

local function newRewards(panel, gold)
    gold.subs = { text(panel, journal.FONT, journal.SUB.size), text(panel, journal.FONT, journal.SUB.size) }
    for _, sub in ipairs(gold.subs) do
        sub:SetTextColor(journal.TITLE.color[1], journal.TITLE.color[2], journal.TITLE.color[3])
    end
    gold.panels = { newPanel(panel), newPanel(panel) }
    gold.entries = { newEntry(panel, journal.PARTS.exp), newEntry(panel, journal.PARTS.gil) }
end

local function newFrame(panel, gold)
    local P, G = journal.PARTS, journal.PAGE
    gold.page = track(panel, panel.frame:CreateTexture(nil, "BACKGROUND"))
    gold.page:SetColorTexture(1, 1, 1, 1)
    gold.page:SetGradient("VERTICAL", CreateColor(G.bottom[1], G.bottom[2], G.bottom[3], 1),
        CreateColor(G.top[1], G.top[2], G.top[3], 1))
    gold.topLeft = part(panel, "BORDER", 1, P.topLeft, false)
    gold.topRight = part(panel, "BORDER", 1, P.topLeft, true)
    gold.bottomLeft = part(panel, "BORDER", 1, P.bottomLeft, false)
    gold.bottomRight = part(panel, "BORDER", 1, P.bottomLeft, true)
    gold.vineLeft = part(panel, "BORDER", 0, P.vine, false)
    gold.vineRight = part(panel, "BORDER", 0, P.vine, true)
    gold.crest = part(panel, "BORDER", 0, P.crest, false, journal.CREST_TRIM, 0)
    gold.tops = { part(panel, "BORDER", -1, P.top, false, journal.STRETCH_INSET, 0),
        part(panel, "BORDER", -1, P.top, false, journal.STRETCH_INSET, 0) }
    gold.bottom = part(panel, "BORDER", -1, P.bottom, false, journal.STRETCH_INSET, 0)
    gold.left = part(panel, "BORDER", -1, P.side, false, 0, journal.STRETCH_INSET)
    gold.right = part(panel, "BORDER", -1, P.side, true, 0, journal.STRETCH_INSET)
    gold.emblem = track(panel, panel.frame:CreateTexture(nil, "OVERLAY", nil, 2))
    gold.emblem:SetTexture(journal.MARKS, nil, nil, "TRILINEAR")
    gold.disc = part(panel, "ARTWORK", 0, P.disc)
    gold.level = text(panel, journal.NUMBERS, journal.DISC.text)
    gold.level:SetTextColor(journal.DISC.color[1], journal.DISC.color[2], journal.DISC.color[3])
    gold.title = text(panel, journal.FONT, journal.TITLE.size)
    gold.title:SetTextColor(journal.TITLE.color[1], journal.TITLE.color[2], journal.TITLE.color[3])
    gold.rules = { part(panel, "BORDER", -2, P.line), part(panel, "BORDER", -2, P.line) }
end

local function newGold(panel)
    local gold = {}
    newFrame(panel, gold)
    newRewards(panel, gold)
    gold.heads = { newHead(panel, journal.PARTS.reward), newHead(panel, journal.PARTS.description) }
    gold.tag = edged(panel, journal.FONT, journal.TAG.size, journal.TAG)
    gold.clip = CreateFrame("Frame", nil, panel.frame)
    gold.clip:SetClipsChildren(true)
    gold.clip:Hide()
    gold.body = gold.clip:CreateFontString(nil, "OVERLAY")
    gold.body:SetFont(journal.FONT, journal.BODY.size, "")
    gold.body:SetShadowOffset(0, 0)
    gold.body:SetWordWrap(true)
    gold.body:SetJustifyH("LEFT")
    gold.body:SetJustifyV("TOP")
    gold.body:SetSpacing(journal.BODY.pitch - journal.BODY.size)
    gold.body:SetTextColor(journal.BODY.color[1], journal.BODY.color[2], journal.BODY.color[3])
    return gold
end

local function newDark(panel)
    local W = xiv.Window
    local dark = { window = W.frame(panel.frame, "BACKGROUND") }
    for _, texture in pairs(dark.window) do
        track(panel, texture)
    end
    dark.line = W.line(panel.frame, "BORDER")
    track(panel, dark.line.left)
    track(panel, dark.line.middle)
    track(panel, dark.line.right)
    dark.close = track(panel, W.close(panel.frame, "ARTWORK"))
    dark.title = text(panel, W.FONT_TITLE, W.TITLE.size)
    dark.title:SetTextColor(W.TITLE.color[1], W.TITLE.color[2], W.TITLE.color[3])
    dark.body = text(panel, journal.FONT, journal.ASK.size)
    dark.body:SetWordWrap(true)
    dark.body:SetJustifyH("CENTER")
    dark.body:SetSpacing(journal.BODY.pitch - journal.ASK.size)
    dark.body:SetTextColor(journal.ASK.color[1], journal.ASK.color[2], journal.ASK.color[3])
    dark.closeHit = CreateFrame("Button", nil, panel.frame)
    dark.closeHit:RegisterForClicks("LeftButtonUp")
    dark.closeHit:SetScript("OnClick", function()
        journal.back()
    end)
    return dark
end

local function newHint(panel)
    local H = journal.HINT
    local hint = { pill = xiv.Window.backdrop(panel.frame, "OVERLAY", 3) }
    track(panel, hint.pill.left)
    track(panel, hint.pill.middle)
    track(panel, hint.pill.right)
    hint.glyph = track(panel, panel.frame:CreateTexture(nil, "OVERLAY", nil, 4))
    crisp(hint.glyph)
    hint.label = text(panel, journal.FONT, H.size, 4)
    hint.label:SetTextColor(H.color[1], H.color[2], H.color[3])
    return hint
end

local function pickGlow(panel)
    local G = journal.PICK_GLOW
    local texture = panel.frame:CreateTexture(nil, "ARTWORK", nil, 4)
    texture:SetTexture(G.file)
    texture:SetTexCoord(G.left / G.w, G.right / G.w, G.top / G.h, G.bottom / G.h)
    texture:SetBlendMode("ADD")
    crisp(texture)
    return track(panel, texture)
end

local function newSlot(panel)
    local W = xiv.Window
    local S = journal.SLOT
    local slot = {
        icon = track(panel, panel.frame:CreateTexture(nil, "ARTWORK", nil, 2)),
        frame = windowPart(panel, "ARTWORK", 3, W.PARTS.tile),
        ring = part(panel, "ARTWORK", 1, journal.PARTS.picked),
        glow = pickGlow(panel),
        upgradeEdge = part(panel, "ARTWORK", 4, journal.PARTS.upgrade),
        upgrade = part(panel, "ARTWORK", 5, journal.PARTS.upgrade),
        cross = part(panel, "ARTWORK", 5, journal.PARTS.cross),
        gil = part(panel, "ARTWORK", 5, journal.PARTS.gil),
        count = edged(panel, journal.NUMBERS, S.count, journal.ENTRY),
    }
    crisp(slot.icon)
    slot.upgradeEdge:SetVertexColor(0, 0, 0, journal.MARK.upgrade.dark)
    return slot
end

local function newButton(panel)
    local B = journal.BUTTON
    local art = xiv.Window.button(panel.frame, "ARTWORK", 5)
    track(panel, art.left)
    track(panel, art.middle)
    track(panel, art.right)
    return { art = art, label = text(panel, journal.FONT, B.size, 2) }
end

local function unitsOf(frame)
    local k = frame:GetScale()
    local x = (frame:GetLeft() + frame:GetWidth() / 2) * k
    local y = UIParent:GetHeight() - frame:GetTop() * k
    return x, y
end

local function saveSpot(panel)
    local spots = xiv.setting("journalSpots") or {}
    local x, y = unitsOf(panel.frame)
    spots[panel.spec.kind] = { x, y }
    xiv.store("journalSpots", spots)
end

local function spot(panel, kind, k)
    local S = journal.SPOTS[kind]
    local saved = (xiv.setting("journalSpots") or {})[kind]
    if panel.moving then
        return
    end
    local w, h = panel.frame:GetSize()
    local x, top
    if saved then
        x, top = saved[1] / k, saved[2] / k
    else
        x, top = S[2] * UIParent:GetWidth() / k, S[3] * UIParent:GetHeight() / k
        if S[1] == "CENTER" then
            top = top - h / 2
        end
    end
    panel.frame:ClearAllPoints()
    panel.frame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", pixel(panel, x - w / 2), -pixel(panel, top))
end

local function makeMovable(panel)
    local frame = panel.frame
    frame:SetMovable(true)
    frame:SetClampedToScreen(true)
    frame:SetDontSavePosition(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", function(self)
        if journal.MOVABLE[panel.spec.kind] then
            panel.moving = true
            self:StartMoving()
        end
    end)
    frame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        if panel.moving then
            panel.moving = false
            saveSpot(panel)
            spot(panel, panel.spec.kind, self:GetScale())
        end
    end)
    frame:EnableMouseWheel(true)
    frame:SetScript("OnMouseWheel", function(_, delta)
        journal.scroll(panel, -delta)
    end)
end

local function newPage(frame)
    return { frame = frame, all = {}, slots = {}, buttons = {}, hits = {}, rows = {}, row = nil, col = nil, scroll = 0,
        scrollMax = 0, moving = false }
end

local function build(name, level)
    local frame = CreateFrame("Frame", "XIVForever" .. name, UIParent)
    frame:SetFrameStrata("DIALOG")
    frame:SetFrameLevel(level)
    frame:EnableMouse(true)
    frame:Hide()
    local panel = newPage(frame)
    panel.gold = newGold(panel)
    panel.dark = newDark(panel)
    panel.hint = newHint(panel)
    makeMovable(panel)
    panel.top = CreateFrame("Frame", nil, frame)
    panel.top:SetAllPoints(frame)
    panel.top:SetFrameLevel(level + journal.HAND_LEVEL)
    panel.cursor = xiv.Window.hand(panel.top, journal.HAND, 7)
    frame:SetScript("OnUpdate", function()
        journal.poke(panel)
    end)
    return panel
end

local function slotAt(panel, index)
    local slot = panel.slots[index]
    if not slot then
        slot = newSlot(panel)
        panel.slots[index] = slot
    end
    return slot
end

local function buttonAt(panel, index)
    local button = panel.buttons[index]
    if not button then
        button = newButton(panel)
        panel.buttons[index] = button
    end
    return button
end

local function hideControls(panel)
    for _, region in ipairs(panel.all) do
        region:Hide()
    end
    for _, hit in ipairs(panel.hits) do
        hit:Hide()
    end
end

local function hideAll(panel)
    hideControls(panel)
    panel.dark.closeHit:Hide()
    panel.gold.clip:Hide()
end

local function addControl(panel, line, control)
    local row = panel.rows[line]
    if not row then
        row = {}
        panel.rows[line] = row
    end
    row[#row + 1] = control
    return control
end

local function fillIcon(texture, item)
    if item.part then
        texture:SetTexture(journal.ART)
        coords(texture, item.part, false, 0, 0)
        return
    end
    texture:SetTexture(item.icon)
    texture:SetTexCoord(xiv.ICON_CROP, 1 - xiv.ICON_CROP, xiv.ICON_CROP, 1 - xiv.ICON_CROP)
end

local function placeMarks(slot, panel, x, y, k, item)
    local M, T = journal.MARK, journal.TEXEL
    if item.upgrade then
        local rect, edge = journal.PARTS.upgrade, M.upgrade.edge
        local w, h = (rect[2] - rect[1]) * T * k, (rect[4] - rect[3]) * T * k
        local left, top = x + M.upgrade.x * k, y + M.upgrade.y * k
        place(slot.upgradeEdge, panel, left - w * (edge - 1) / 2, top - h * (edge - 1) / 2, w * edge, h * edge)
        place(slot.upgrade, panel, left, top, w, h)
    end
    if item.best then
        place(slot.gil, panel, x + M.gil.x * k, y + M.gil.y * k, M.gil.size * k, M.gil.size * k)
    end
    if item.cannot then
        local rect = journal.PARTS.cross
        place(slot.cross, panel, x + M.cross.x * k, y + M.cross.y * k, (rect[2] - rect[1]) * T * k,
            (rect[4] - rect[3]) * T * k)
    end
end

local function placeSlot(slot, panel, x, y, size, item, picked)
    local W, S, K = xiv.Window, journal.SLOT, journal.PICKED
    local k = size / W.TILE
    place(slot.frame, panel, x, y, size, size)
    place(slot.icon, panel, x + W.ICON_X * k, y + W.ICON_Y * k, W.ICON * k, W.ICON * k)
    fillIcon(slot.icon, item)
    slot.icon:SetDesaturated(item.ghost == true)
    slot.icon:SetAlpha(item.ghost and S.ghost or 1)
    if item.count and item.count ~= "" then
        setEdged(slot.count, item.count)
        anchor(slot.count.fs, panel, "RIGHT", x + S.countRight * k - S.countInset, capMiddle(y + S.countBase * k, S.count))
    end
    placeMarks(slot, panel, x, y, k, item)
    if picked and xiv.setting("rewardPick") == "glow" then
        local G = journal.PICK_GLOW
        local f = G.frame
        local w, h = (f[3] - f[1]) * k, (f[4] - f[2]) * k
        local line = G.right - G.left - 2 * G.pad
        local padX, padY = G.pad * w / line, G.pad * h / line
        place(slot.glow, panel, x + f[1] * k - padX, y + f[2] * k - padY, w + 2 * padX, h + 2 * padY)
    elseif picked then
        assert(size == S.size)
        place(slot.ring, panel, x + K.x, y + K.y, K.size, K.size)
    end
end

local function placeEntry(entry, panel, x, top, value)
    local E = journal.ENTRY
    setEdged(entry.number, value)
    local base = top + E.base
    local right = math.max(x + E.right, x + E.icon + E.gap + entry.number.fs:GetStringWidth())
    local barX = x + E.icon / 2
    place(entry.icon, panel, x, top + E.mid - E.icon / 2, E.icon, E.icon)
    place(entry.bar, panel, barX, base + E.barDrop - E.barH, right - barX, E.barH)
    anchor(entry.number.fs, panel, "RIGHT", right, capMiddle(base, E.size))
    return math.max(x + E.pitch, right + E.pitch - E.right)
end

local function placePanel(box, panel, y, h)
    local P = journal.PANEL
    placeOnPixels(box.top, panel, P.x, y, P.w, P.cap)
    placeOnPixels(box.middle, panel, P.x, y + P.cap, P.w, h - 2 * P.cap)
    placeOnPixels(box.bottom, panel, P.x, y + h - P.cap, P.w, P.cap)
end

local function slotRow(panel, items, kind, x, top, picked, line, used)
    local S, P = journal.SLOT, journal.PANEL
    local limit = P.x + P.w - journal.ENTRY.x
    local wraps = 0
    for i, item in ipairs(items) do
        if x + S.size > limit then
            wraps = wraps + 1
            x = P.x + journal.ENTRY.x
        end
        local y = top + S.mid - S.size / 2 + wraps * S.pitch
        used = used + 1
        placeSlot(slotAt(panel, used), panel, x, y, S.size, item, picked == i)
        addControl(panel, line + wraps, { x = x, y = y, w = S.size, h = S.size, hand = journal.HAND_X.slot,
            tip = item.tip, choice = kind == "choice" and i or nil })
        x = x + S.pitch
    end
    return wraps, used, x
end

local function rewardPanel(panel, spec, top, line)
    local gold, E = panel.gold, journal.ENTRY
    local x = journal.PANEL.x + E.x
    if spec.exp > 0 then
        x = placeEntry(gold.entries[1], panel, x, top, tostring(spec.exp))
    end
    if spec.money > 0 then
        x = placeEntry(gold.entries[2], panel, x, top, xiv.Money.count(spec.money))
    end
    local wraps, used = slotRow(panel, spec.items, "reward", x, top, nil, line, 0)
    local h = journal.PANEL.h + wraps * journal.SLOT.pitch
    placePanel(gold.panels[1], panel, top, h)
    if used > 0 then
        line = line + wraps + 1
    end
    return top + h, line, used
end

local function choicePanel(panel, spec, top, line, used)
    local wraps = slotRow(panel, spec.choices, "reward", journal.PANEL.x + journal.ENTRY.x, top, nil, line, used)
    local h = journal.PANEL.h + wraps * journal.SLOT.pitch
    placePanel(panel.gold.panels[2], panel, top, h)
    return top + h, line + wraps + 1
end

local function placeHead(head, panel, label, base)
    local H = journal.HEAD
    place(head.icon, panel, H.iconX - H.icon / 2, base - H.rise - H.icon / 2, H.icon, H.icon)
    setEdged(head.label, label)
    anchor(head.label.fs, panel, "LEFT", H.x, capMiddle(base, H.size))
end

local function placeSub(sub, panel, label, base)
    sub:SetText(label)
    anchor(sub, panel, "LEFT", journal.SUB.x, capMiddle(base, journal.SUB.size))
end

local function hasBase(spec)
    return spec.exp > 0 or spec.money > 0 or #spec.items > 0
end

local function rewardSection(panel, spec, y, line)
    local gold, S, P = panel.gold, journal.SUB, journal.PANEL
    local base = y + journal.HEAD.after
    local split = hasBase(spec) and #spec.choices > 0
    local bottom, used = base, 0
    placeHead(panel.heads and panel.heads.reward or gold.heads[1], panel, journal.REWARD, base)
    if hasBase(spec) then
        local top = base + P.below
        if split then
            placeSub(gold.subs[1], panel, journal.BASE, base + S.first)
            top = base + S.first + P.belowSub
        end
        bottom, line, used = rewardPanel(panel, spec, top, line)
    end
    if #spec.choices > 0 then
        local sub = split and bottom + S.after or base + S.first
        placeSub(gold.subs[2], panel, journal.OPTIONS, sub)
        bottom, line = choicePanel(panel, spec, sub + P.belowSub, line, used)
    end
    return bottom, line
end

local function placeTag(panel, x, top)
    local T = journal.TAG
    setEdged(panel.gold.tag, journal.OPTIONS)
    anchor(panel.gold.tag.fs, panel, "LEFT", x + T.x, capMiddle(top + T.rise, T.size))
end

local function resultSection(panel, spec, y, line)
    local gold, S, P, E, I = panel.gold, journal.SLOT, journal.PANEL, journal.ENTRY, journal.INLINE
    local base = y + journal.HEAD.after
    local top = base + P.below
    local left = P.x + E.x
    local x = left
    placeHead(gold.heads[1], panel, journal.REWARD, base)
    if spec.exp > 0 then
        x = placeEntry(gold.entries[1], panel, x, top, tostring(spec.exp))
    end
    if spec.money > 0 then
        x = placeEntry(gold.entries[2], panel, x, top, xiv.Money.count(spec.money))
    end
    local wraps, used
    wraps, used, x = slotRow(panel, spec.items, "reward", x, top, nil, line, 0)
    local h = P.h + wraps * S.pitch
    local row = top + wraps * S.pitch
    if used > 0 then
        line = line + wraps
    end

    local n = #spec.choices
    if n > 0 then
        x = x > left and x + I.gap or P.x + I.x
        if x + (n - 1) * S.pitch + S.size > P.x + I.limit then
            x, row, h = P.x + I.x, row + I.row, h + I.grow
            if used > 0 then
                line = line + 1
            end
        end
        placeTag(panel, x, row + S.mid - S.size / 2)
        local more = slotRow(panel, spec.choices, "choice", x, row, spec.picked, line, used)
        line, h = line + more, h + more * S.pitch
    end
    if used > 0 or n > 0 then
        line = line + 1
    end

    placePanel(gold.panels[1], panel, top, h)
    return math.max(top + P.h + journal.FOOT.panel, top + h + journal.FOOT.tight), line
end

local function descriptionSection(panel, spec, y)
    local gold, B = panel.gold, journal.BODY
    local base = y + journal.HEAD.after
    placeHead(gold.heads[2], panel, journal.DESCRIPTION, base)
    local first = base + B.first
    gold.body:SetWidth(B.w)
    gold.body:SetText(spec.description)
    panel.lines = gold.body:GetNumLines()
    local shown = math.max(1, math.min(panel.lines, B.lines))
    panel.scrollMax = panel.lines - shown
    panel.scroll = math.max(0, math.min(panel.scrollMax, panel.scroll))
    place(gold.clip, panel, B.x, first - journal.ASCENT * B.size - B.pad, B.w, shown * B.pitch + B.pad)
    gold.body:ClearAllPoints()
    gold.body:SetPoint("TOPLEFT", gold.clip, "TOPLEFT", 0, -B.pad + panel.scroll * B.pitch)
    gold.body:Show()
    return first + (shown - 1) * B.pitch
end

local function placeButtons(panel, buttons, width, buttonW, gap, mid, line, shift)
    local B = journal.BUTTON
    local W = xiv.Window
    local left = (width - #buttons * buttonW - (#buttons - 1) * gap) / 2 + (shift or 0)
    for i, item in ipairs(buttons) do
        local button = buttonAt(panel, i)
        local x = left + (i - 1) * (buttonW + gap)
        W.layoutSlices(button.art, panel.frame, x, mid - B.mid, buttonW, B.h, 1)
        W.showSlices(button.art, true)
        local disabled = item.disabled or (item.needsPick and not panel.spec.picked)
        local dim = disabled and B.off[1] or 1
        W.tintSlices(button.art, dim, dim, dim, disabled and B.off[2] or 1)
        local color = disabled and B.offText or B.text
        button.label:SetText(item.label)
        button.label:SetTextColor(color[1], color[2], color[3])
        anchor(button.label, panel, "CENTER", x + buttonW / 2, mid)
        addControl(panel, line, { x = x + B.inset, y = mid - B.pill / 2, w = buttonW - 2 * B.inset, h = B.pill,
            hand = journal.HAND_X.button, run = item.run, disabled = disabled })
    end
end

journal.newPage = newPage
journal.placeButtons = placeButtons

local function markCoords(texture, mark)
    local art = xiv.NPC_ART.quest
    local cell = art.cells[mark[1]][mark[2]]
    texture:SetTexCoord(cell[1] / art.width, (cell[1] + art.cell) / art.width, cell[2] / art.height,
        (cell[2] + art.cell) / art.height)
end

local function fitTitle(title, value)
    local T = journal.TITLE
    title:SetFont(journal.FONT, T.size, "")
    title:SetText(value)
    local width = title:GetStringWidth()
    if width > T.room then
        title:SetFont(journal.FONT, math.max(T.min, T.size * T.room / width), "")
    end
end

local function placeBanner(panel, plan, y)
    local B, P = journal.BANNER, journal.PANEL
    local top = y + B.top
    panel.banner = panel.banner or xiv.QuestScene.new(panel.frame)
    xiv.QuestScene.draw(panel.banner, plan, P.x, top, P.w, B.h)
    return top + B.h + B.head - journal.HEAD.after
end

local function placeHint(panel, width, h)
    local H, V = journal.HINT, view()
    local hint = panel.hint
    local cell = V.CELLS[H.key]
    hint.glyph:SetTexture(V.TEXTURES .. (V.GLYPH_FILES[xiv.Pad.style()] or V.GLYPH_FILES.Letters))
    hint.glyph:SetTexCoord(cell[1] / V.GLYPH_TEXTURE_W, (cell[1] + cell[3]) / V.GLYPH_TEXTURE_W,
        cell[2] / V.GLYPH_TEXTURE_H, (cell[2] + cell[4]) / V.GLYPH_TEXTURE_H)
    hint.label:SetText(H.label)
    local w = H.left + H.glyph + H.gap + hint.label:GetStringWidth() + H.right
    local x = (width - w) / 2
    local mid = h + H.below
    xiv.Window.layoutSlices(hint.pill, panel.frame, x, mid - H.h / 2, w, H.h, 1)
    xiv.Window.tintSlices(hint.pill, 0, 0, 0, H.alpha)
    xiv.Window.showSlices(hint.pill, true)
    place(hint.glyph, panel, x + H.left, mid - H.glyph / 2, H.glyph, H.glyph)
    anchor(hint.label, panel, "LEFT", x + H.left + H.glyph + H.gap, mid)
end

local function layoutGold(panel, h)
    local gold, P, T, W, out = panel.gold, journal.PARTS, journal.TEXEL, journal.W, journal.OUT
    local cw, ch = (P.topLeft[2] - P.topLeft[1]) * T, (P.topLeft[4] - P.topLeft[3]) * T
    local bw, bh = (P.bottomLeft[2] - P.bottomLeft[1]) * T, (P.bottomLeft[4] - P.bottomLeft[3]) * T
    local vw, vh = (P.vine[2] - P.vine[1]) * T, (P.vine[4] - P.vine[3]) * T
    local sw, sh = (P.crest[2] - P.crest[1] - 2 * journal.CREST_TRIM) * T, (P.crest[4] - P.crest[3]) * T
    local low = h - journal.BOTTOM_REACH
    local sideTop = ch - out
    local vineBottom = sideTop + vh
    local side = low - vineBottom
    local topLeft = cw - out
    local crestLeft = (W - sw) / 2
    local inset = journal.PAGE.inset
    assert(low >= sideTop)
    assert(h >= vineBottom)
    place(gold.page, panel, inset, inset, W - 2 * inset, h - 2 * inset)
    placeOnPixels(gold.topLeft, panel, -out, -out, cw, ch)
    placeOnPixels(gold.topRight, panel, W + out - cw, -out, cw, ch)
    placeOnPixels(gold.bottomLeft, panel, -out, low, bw, bh)
    placeOnPixels(gold.bottomRight, panel, W + out - bw, low, bw, bh)
    placeOnPixels(gold.tops[1], panel, topLeft, 0, crestLeft - topLeft, journal.TOP_BAR)
    placeOnPixels(gold.tops[2], panel, crestLeft + sw, 0, crestLeft - topLeft, journal.TOP_BAR)
    placeOnPixels(gold.bottom, panel, bw - out, h - journal.BOTTOM_BAR, W - 2 * (bw - out), journal.BOTTOM_BAR)
    placeOnPixels(gold.left, panel, 0, vineBottom, journal.SIDE, side)
    placeOnPixels(gold.right, panel, W - journal.SIDE, vineBottom, journal.SIDE, side)
    gold.left:SetShown(side > 0)
    gold.right:SetShown(side > 0)
    placeOnPixels(gold.vineLeft, panel, -out, sideTop, vw, vh)
    placeOnPixels(gold.vineRight, panel, W + out - vw, sideTop, vw, vh)
    placeOnPixels(gold.crest, panel, crestLeft, journal.CREST_Y, sw, sh)
end

local function placeRule(rule, panel, y)
    local R = journal.RULE
    place(rule, panel, R.inset, y - R.h / 2, journal.W - 2 * R.inset, R.h)
end

local function drawTop(panel, spec)
    local gold, W, D, E = panel.gold, journal.W, journal.DISC, journal.EMBLEM
    markCoords(gold.emblem, spec.mark)
    place(gold.emblem, panel, W / 2 - E.size / 2, E.y - E.size / 2, E.size, E.size)
    if spec.level then
        place(gold.disc, panel, D.x - D.size / 2, D.y - D.size / 2, D.size, D.size)
        gold.level:SetText(string.format(journal.LEVEL, spec.level))
        anchor(gold.level, panel, "CENTER", D.x, D.y)
    end
    fitTitle(gold.title, spec.title)
    anchor(gold.title, panel, "CENTER", W / 2, capMiddle(journal.TITLE.base, journal.TITLE.size))
    placeRule(gold.rules[1], panel, journal.RULE.y)
end

local function renderGold(panel, spec)
    local gold, W = panel.gold, journal.W
    local line = 1
    local y, after = journal.RULE.y, journal.FOOT.panel
    drawTop(panel, spec)
    if spec.scene then
        y = placeBanner(panel, spec.scene, y)
    end

    local foot
    if spec.kind == "result" and (hasBase(spec) or #spec.choices > 0) then
        foot, line = resultSection(panel, spec, y, line)
    else
        if hasBase(spec) or #spec.choices > 0 then
            y, line = rewardSection(panel, spec, y, line)
        end
        if spec.description then
            y = descriptionSection(panel, spec, y)
            after = journal.FOOT.text
        end
        foot = y + after
    end

    local mid = foot + journal.FOOT.button
    local h = mid + journal.FOOT.bottom
    placeRule(gold.rules[2], panel, foot)
    placeButtons(panel, spec.buttons, W, journal.BUTTON.w, journal.BUTTON.gap, mid, line)
    layoutGold(panel, h)
    if panel.scrollMax > 0 then
        placeHint(panel, W, h)
    end
    return W, h
end

local function renderItems(panel, spec)
    local dark, I, D = panel.dark, journal.ITEMS, journal.DARK
    local W = xiv.Window
    local width = math.max(I.w, 2 * I.x + #spec.slots * I.pitch - (I.pitch - I.size))
    local h = I.mid + I.bottom

    W.layoutFrame(dark.window, panel.frame, 0, 0, width, h, 1)
    W.showFrame(dark.window, true)
    dark.title:SetText(journal.REQUEST)
    anchor(dark.title, panel, "LEFT", W.INNER + W.TITLE.x, capMiddle(W.INNER + W.TITLE.base, W.TITLE.size))
    W.layoutLine(dark.line, panel.frame, D.line.x, D.line.y, width - 2 * D.line.x, 1)
    W.showSlices(dark.line, true)
    place(dark.close, panel, width - D.close.right - W.CLOSE / 2, D.close.y - W.CLOSE / 2, W.CLOSE, W.CLOSE)
    dark.closeHit:SetAllPoints(dark.close)
    dark.closeHit:Show()

    for i, item in ipairs(spec.slots) do
        local x = I.x + (i - 1) * I.pitch
        placeSlot(slotAt(panel, i), panel, x, I.y, I.size, item, false)
        addControl(panel, 1, { x = x, y = I.y, w = I.size, h = I.size, hand = journal.HAND_X.slot, tip = item.tip })
    end
    placeButtons(panel, spec.buttons, width, I.button, I.gap, I.mid, #spec.slots > 0 and 2 or 1, I.shift)
    return width, h
end

local function renderAsk(panel, spec)
    local dark, A, B = panel.dark, journal.ASK, journal.BUTTON
    local W = xiv.Window
    dark.body:SetWidth(A.w - 2 * A.side)
    dark.body:SetText(spec.text)
    anchor(dark.body, panel, "TOP", A.w / 2, A.top)
    local top = A.top + dark.body:GetStringHeight() + A.gap
    local h = top + B.h + A.bottom
    W.layoutFrame(dark.window, panel.frame, 0, 0, A.w, h, 1)
    W.showFrame(dark.window, true)
    placeButtons(panel, spec.buttons, A.w, A.button, A.buttonGap, top + B.mid, 1)
    return A.w, h
end

local function hitAt(panel, index)
    local hit = panel.hits[index]
    if hit then
        return hit
    end
    hit = CreateFrame("Button", nil, panel.frame)
    hit:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    hit:SetScript("OnEnter", function(self)
        if panel.row ~= self.row or panel.col ~= self.col then
            journal.focus(panel, self.row, self.col)
        end
    end)
    hit:SetScript("OnClick", function(self, mouse)
        if mouse == "RightButton" then
            journal.back()
            return
        end
        journal.focus(panel, self.row, self.col)
        journal.confirm()
    end)
    panel.hits[index] = hit
    return hit
end

local function bindHits(panel)
    local index = 0
    for line, row in ipairs(panel.rows) do
        for col, control in ipairs(row) do
            index = index + 1
            local hit = hitAt(panel, index)
            hit.row, hit.col = line, col
            hit:ClearAllPoints()
            hit:SetPoint("TOPLEFT", panel.frame, "TOPLEFT", control.x, -control.y)
            hit:SetSize(control.w, control.h)
            hit:Show()
            control.hit = hit
        end
    end
end

local function startFocus(panel, spec)
    for line, row in ipairs(panel.rows) do
        for col, control in ipairs(row) do
            if spec.start == "choices" and control.choice then
                return line, col
            end
        end
    end
    if spec.start == "last" then
        return #panel.rows, #panel.rows[#panel.rows]
    end
    return #panel.rows, 1
end

local function settle(panel)
    if not panel.row then
        panel.row, panel.col = startFocus(panel, panel.spec)
    end
    panel.row = math.max(1, math.min(#panel.rows, panel.row))
    panel.col = math.max(1, math.min(#panel.rows[panel.row], panel.col))
end

local function render(panel)
    local spec = panel.spec
    local k = xiv.Layout.scale("talk")
    panel.frame:SetScale(k)
    panel.pixels = xiv.Layout.pixels(panel.frame)
    hideAll(panel)
    if panel.banner and not spec.scene then
        xiv.QuestScene.hide(panel.banner)
    end
    panel.rows = {}
    panel.lines = nil
    panel.scrollMax = 0
    local width, h
    if spec.kind == "accept" or spec.kind == "result" then
        width, h = renderGold(panel, spec)
    elseif spec.kind == "request" then
        width, h = renderItems(panel, spec)
    else
        width, h = renderAsk(panel, spec)
    end
    panel.frame:SetSize(width, h)
    spot(panel, spec.kind, k)
    bindHits(panel)
    settle(panel)
end

local function untip()
    if journal.tipping then
        GameTooltip:Hide()
        journal.tipping = false
    end
end

local function pokeHand(panel)
    local width = panel.cursor:GetWidth()
    local x = panel.handX - view().POKE.reach * width * (1 - view().poke(GetTime()))
    panel.cursor:ClearAllPoints()
    panel.cursor:SetPoint("RIGHT", panel.frame, "TOPLEFT", x, -panel.handY)
end

local function aim(panel)
    local control = panel.rows[panel.row][panel.col]
    panel.handX = control.x + control.hand
    panel.handY = control.y + control.h / 2 + journal.HAND_DROP
    pokeHand(panel)
    untip()
    if control.tip then
        GameTooltip:SetOwner(control.hit, "ANCHOR_RIGHT")
        control.tip()
        GameTooltip:Show()
        journal.tipping = true
    end
end

local function stickButtons()
    local buttons = {}
    for key, step in pairs(journal.STICK) do
        local button = CreateFrame("Button", "XIVForeverJournal" .. key, UIParent)
        button:RegisterForClicks("AnyDown")
        button:SetScript("OnClick", function()
            journal.scroll(journal.top(), step)
        end)
        buttons[key] = button
    end
    return buttons
end

local function syncStick()
    local top = journal.top()
    local want = top ~= nil and top.scrollMax > 0
    if want == journal.stick then
        return
    end
    journal.stick = want
    if not want then
        xiv.Binds.release(journal.CLAIM)
        return
    end
    journal.stickButtons = journal.stickButtons or stickButtons()
    local keys = {}
    for key, button in pairs(journal.stickButtons) do
        for _, variant in ipairs(xiv.Pad.allVariants(key)) do
            keys[variant] = button:GetName()
        end
    end
    xiv.Binds.claim(journal.CLAIM, keys, false, false, false, true)
end

function journal.render(panel)
    panel = panel or journal.main
    render(panel)
    aim(panel)
    syncStick()
end

function journal.poke(panel)
    if not panel.handX then
        return
    end
    if panel.lines and panel.lines ~= panel.gold.body:GetNumLines() then
        journal.render(panel)
        return
    end
    pokeHand(panel)
end

function journal.top()
    if journal.asking and journal.asking.frame:IsShown() then
        return journal.asking
    end
    if journal.main and journal.main.frame:IsShown() then
        return journal.main
    end
    return nil
end

function journal.isOpen()
    return journal.top() ~= nil
end

function journal.open(spec)
    local ask = spec.kind == "ask"
    local panel
    if ask then
        journal.asking = journal.asking or build("Ask", 60)
        panel = journal.asking
    else
        journal.main = journal.main or build("Journal", 50)
        panel = journal.main
    end
    panel.spec = spec
    panel.row, panel.col = nil, nil
    panel.scroll = 0
    xiv.loadFont(journal.FONT)
    xiv.loadFont(journal.NUMBERS)
    journal.render(panel)
    panel.frame:Show()
    syncStick()
    xiv.Sounds.ui("openWindow")
    return panel
end

local function shut(panel)
    if panel and panel.frame:IsShown() then
        panel.frame:StopMovingOrSizing()
        panel.moving = false
        panel.frame:Hide()
        if panel.banner then
            xiv.QuestScene.hide(panel.banner)
        end
        panel.handX = nil
        panel.spec = nil
    end
end

function journal.closeAsk()
    shut(journal.asking)
    untip()
    local panel = journal.top()
    if panel then
        aim(panel)
    end
    syncStick()
end

function journal.closeMain()
    shut(journal.main)
    untip()
    local panel = journal.top()
    if panel then
        aim(panel)
    end
    syncStick()
end

function journal.close()
    shut(journal.asking)
    shut(journal.main)
    untip()
    syncStick()
end

function journal.scroll(panel, step)
    local to = math.max(0, math.min(panel.scrollMax, panel.scroll + step))
    if to == panel.scroll then
        return false
    end
    panel.scroll = to
    journal.render(panel)
    return true
end

function journal.focus(panel, row, col)
    panel.row, panel.col = row, col
    aim(panel)
end

local function nearest(row, x)
    local best, distance = 1, math.huge
    for col, control in ipairs(row) do
        local d = math.abs(control.x + control.w / 2 - x)
        if d < distance then
            best, distance = col, d
        end
    end
    return best
end

function journal.move(dx, dy)
    local panel = journal.top()
    local control = panel.rows[panel.row][panel.col]
    local row, col = panel.row, panel.col + dx
    if dy ~= 0 then
        row = panel.row + dy
        if row < 1 or row > #panel.rows then
            return
        end
        col = nearest(panel.rows[row], control.x + control.w / 2)
    elseif col < 1 or col > #panel.rows[row] then
        return
    end
    journal.focus(panel, row, col)
    xiv.Sounds.cursor()
end

function journal.confirm()
    local panel = journal.top()
    local control = panel.rows[panel.row][panel.col]
    if control.choice then
        panel.spec.picked = control.choice
        xiv.Sounds.accept()
        journal.render(panel)
        return
    end
    if not control.run then
        return
    end
    if control.disabled then
        xiv.Sounds.blocked()
        return
    end
    xiv.Sounds.accept()
    control.run()
end

function journal.back()
    local panel = journal.top()
    xiv.Sounds.back()
    panel.spec.back()
end

function journal.pick(number)
    local panel = journal.top()
    for line, row in ipairs(panel.rows) do
        for col, control in ipairs(row) do
            if control.choice == number then
                journal.focus(panel, line, col)
                journal.confirm()
                return
            end
        end
    end
end

function journal.newDisc(frame)
    local texture = frame:CreateTexture(nil, "ARTWORK")
    texture:SetTexture(journal.ART)
    coords(texture, journal.PARTS.disc, false, 0, 0)
    crisp(texture)
    return texture
end

function journal.newSheet(frame)
    local sheet = newPage(frame)
    sheet.gold = {}
    newFrame(sheet, sheet.gold)
    return sheet
end

function journal.drawSheet(sheet, spec, h)
    local B, foot = journal.BUTTON, h - journal.FOOT.button - journal.FOOT.bottom
    sheet.pixels = xiv.Layout.pixels(sheet.frame)
    sheet.rows = {}
    hideControls(sheet)
    drawTop(sheet, spec)
    placeRule(sheet.gold.rules[2], sheet, foot)
    journal.placeButtons(sheet, spec.buttons, journal.W, spec.buttonW or B.w, spec.gap or B.gap, foot + journal.FOOT.button, 1)
    layoutGold(sheet, h)
end

function journal.newBody(frame)
    local body = newPage(frame)
    body.gold = {}
    newRewards(body, body.gold)
    body.heads = {}
    for _, name in ipairs(journal.HEADS) do
        body.heads[name] = newHead(body, journal.PARTS[name])
    end
    return body
end

function journal.clear(page)
    page.pixels = xiv.Layout.pixels(page.frame)
    page.rows = {}
    hideControls(page)
end

function journal.placeSection(body, name, label, y)
    local base = y + journal.HEAD.after
    placeHead(body.heads[name], body, label, base)
    return base
end

function journal.placeRewards(body, spec, y)
    return (rewardSection(body, spec, y, 1))
end
