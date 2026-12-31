local _, xiv = ...

local tr = xiv.text

local view, hud, itemMenu = xiv.MenuView, xiv.HudMenu, xiv.ItemMenu

local menus = {}
xiv.ContextMenu = menus

menus.FONT = "XIVForeverContextMenuFont"
menus.TITLE_X = 9
menus.BOX = 16
menus.BOX_GAP = 4
menus.DIVIDER_H = 6
menus.LINE_H = 4
menus.LINE_LEFT = 1
menus.LINE_RIGHT = 0
menus.TITLE = view.GOLD
menus.WHITE = { r = 1, g = 1, b = 1 }
menus.NEAR = 0.02
menus.BOXES = {
    check = { part = view.PARTS.check, off = view.PARTS.check.box, on = view.PARTS.check.on },
    radio = { part = view.PARTS.radio, off = view.PARTS.radio.off, on = view.PARTS.radio.on },
}

menus.font = nil
menus.warm = nil
menus.setTextColor = nil
menus.fresh = {}
menus.boxes = {}
menus.owner = {}
menus.skins = {}
menus.marks = {}
menus.lit = nil

local function wanted()
    return xiv.setting("contextMenus") == "ffxiv"
end

local function near(r, g, b, color)
    local k = menus.NEAR
    return math.abs(r - color.r) < k and math.abs(g - color.g) < k and math.abs(b - color.b) < k
end

local function paint(fs, color, a)
    menus.setTextColor(fs, color[1], color[2], color[3], a)
end

local function anchorNine(pieces, frame, edge)
    pieces[1]:SetPoint("TOPLEFT", frame, "TOPLEFT")
    pieces[3]:SetPoint("TOPRIGHT", frame, "TOPRIGHT")
    pieces[7]:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT")
    pieces[9]:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT")
    pieces[1]:SetSize(edge, edge)
    pieces[3]:SetSize(edge, edge)
    pieces[7]:SetSize(edge, edge)
    pieces[9]:SetSize(edge, edge)

    pieces[2]:SetPoint("TOPLEFT", pieces[1], "TOPRIGHT")
    pieces[2]:SetPoint("BOTTOMRIGHT", pieces[3], "BOTTOMLEFT")
    pieces[4]:SetPoint("TOPLEFT", pieces[1], "BOTTOMLEFT")
    pieces[4]:SetPoint("BOTTOMRIGHT", pieces[7], "TOPRIGHT")
    pieces[5]:SetPoint("TOPLEFT", pieces[1], "BOTTOMRIGHT")
    pieces[5]:SetPoint("BOTTOMRIGHT", pieces[9], "TOPLEFT")
    pieces[6]:SetPoint("TOPLEFT", pieces[3], "BOTTOMLEFT")
    pieces[6]:SetPoint("BOTTOMRIGHT", pieces[9], "TOPRIGHT")
    pieces[8]:SetPoint("TOPLEFT", pieces[7], "TOPRIGHT")
    pieces[8]:SetPoint("BOTTOMRIGHT", pieces[9], "BOTTOMLEFT")
end

local function showBand(skin, row, alpha)
    local B, band = hud.BAND, skin.band
    if not row then
        band.left:Hide()
        band.rest:Hide()
        return
    end

    band.left:ClearAllPoints()
    band.left:SetPoint("TOPLEFT", row, "TOPLEFT", B.inset, 0)
    band.left:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", B.inset, 0)
    band.rest:ClearAllPoints()
    band.rest:SetPoint("TOPLEFT", band.left, "TOPRIGHT")
    band.rest:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -B.inset, 0)

    band.left:SetAlpha(B.alpha * alpha)
    band.rest:SetAlpha(B.alpha * alpha)
    band.left:Show()
    band.rest:Show()
end

local function track(skin)
    local lit = skin.lit
    if lit and not lit.highlight:IsShown() then
        lit = nil
    end
    for _, row in ipairs(skin.rows) do
        local shown = row.highlight:IsShown()
        if shown and (not skin.shown[row] or not lit) then
            lit = row
        end
        skin.shown[row] = shown
    end

    if lit and lit ~= skin.lit then
        menus.lit = lit
    elseif not lit and menus.lit == skin.lit then
        menus.lit = nil
    end

    local alpha = lit and lit.highlight:GetAlpha() or 0
    if lit == skin.lit and alpha == skin.alpha then
        return
    end

    skin.lit, skin.alpha = lit, alpha
    showBand(skin, lit, alpha)
end

local function hideHints(proxy)
    local legend = proxy.footer and proxy.footer.inputLegend
    if legend then
        legend:SetAlpha(wanted() and 0 or 1)
    end
end

function menus.panel(parent)
    local frame, pieces = CreateFrame("Frame", nil, parent), {}
    for i, rect in ipairs(hud.FRAME.pieces) do
        pieces[i] = view.draw.image(frame, "BACKGROUND", hud.ART, rect)
    end
    anchorNine(pieces, frame, hud.FRAME.edge)
    return frame
end

local function newSkin(proxy)
    local frame = menus.panel(proxy)
    frame:Hide()

    local band = xiv.Window.band(frame, 0)
    band.left:SetWidth(xiv.Window.BAND.cap)
    band.left:Hide()
    band.rest:Hide()

    local skin = { proxy = proxy, frame = frame, band = band, rows = {}, titles = {}, pending = {}, frames = {}, shown = {}, lit = nil, alpha = 0 }
    frame:SetScript("OnUpdate", function()
        track(skin)
    end)
    hooksecurefunc(proxy, "FocusGamepad", hideHints)
    menus.skins[proxy] = skin
    return skin
end

local function skinOf(frame)
    local skin = menus.owner[frame]
    if skin then
        return skin, false
    end

    local proxy = frame:GetParent()
    skin = menus.skins[proxy] or newSkin(proxy)
    menus.owner[frame] = skin
    skin.frames[#skin.frames + 1] = frame
    return skin, true
end

local function anchorLine(line, holder)
    local cap = line.ratio * menus.LINE_H
    line.left:SetPoint("LEFT", holder, "LEFT", menus.LINE_LEFT, 0)
    line.left:SetSize(cap, menus.LINE_H)
    line.right:SetPoint("RIGHT", holder, "RIGHT", menus.LINE_RIGHT, 0)
    line.right:SetSize(cap, menus.LINE_H)
    line.middle:SetPoint("TOPLEFT", line.left, "TOPRIGHT")
    line.middle:SetPoint("BOTTOMRIGHT", line.right, "BOTTOMLEFT")
end

local function marksOf(frame)
    local marks = menus.marks[frame]
    if marks then
        return marks
    end

    local draw, line = view.draw, view.PARTS.line

    local holder = CreateFrame("Frame", nil, frame)
    holder:SetAllPoints(frame)
    holder:Hide()

    marks = { frame = holder }
    marks.arrow = draw.image(holder, "ARTWORK", hud.ART, hud.ARROW.rect)
    marks.arrow:SetSize(hud.ARROW.size, hud.ARROW.size)
    marks.arrow:SetPoint("CENTER", holder, "RIGHT", -hud.SLOT, 0)
    marks.box = draw.image(holder, "ARTWORK", view.PARTS.check, view.PARTS.check.box)
    marks.box:SetSize(menus.BOX, menus.BOX)
    marks.box:SetPoint("LEFT", holder, "LEFT", hud.TEXT_X, 0)
    marks.line = draw.threeSlice(holder, "ARTWORK", line, line.rect, line.cap)
    anchorLine(marks.line, holder)

    menus.marks[frame] = marks
    return marks
end

local function hideMarks(frame)
    local marks = menus.marks[frame]
    if marks then
        marks.frame:Hide()
    end
end

local function clearMarks(marks)
    marks.arrow:Hide()
    marks.box:Hide()
    view.draw.showThree(marks.line, false)
end

local function setArt(texture, part, rect)
    texture:SetTexture(view.TEXTURES .. part.file)
    texture:SetTexCoord(rect[1] / part.w, rect[2] / part.w, rect[3] / part.h, rect[4] / part.h)
end

local function moveIcons(frame, region, ...)
    if not region then
        return
    end

    local point, relative = region:GetPoint(1)
    if point == "RIGHT" and relative == frame and region:IsObjectType("Texture") then
        region:ClearAllPoints()
        region:SetPoint("CENTER", frame, "RIGHT", -hud.SLOT, 0)
    end
    return moveIcons(frame, ...)
end

local function colorTitle(fs)
    local r, g, b = fs:GetTextColor()
    if near(r, g, b, NORMAL_FONT_COLOR) or near(r, g, b, menus.WHITE) then
        paint(fs, menus.TITLE, 1)
    end
end

local function fixTitles(skin, pad)
    for _, frame in ipairs(skin.pending) do
        local fs = frame.fontString
        frame:SetSize(2 * menus.TITLE_X + fs:GetUnboundedStringWidth() - pad, hud.ROW_H)
        colorTitle(fs)
    end
    wipe(skin.pending)
end

local function shape(frame)
    local skin, new = skinOf(frame)
    local fs = frame.fontString

    local old = fs:GetUnboundedStringWidth()
    local extra = frame:GetWidth() - old
    fs:SetFontObject(menus.font)
    fs:SetWidth(0)
    local text = fs:GetUnboundedStringWidth()

    local marks = marksOf(frame)
    clearMarks(marks)

    local x = hud.TEXT_X
    local left = frame.leftTexture1
    local box = menus.BOXES[menus.boxes[frame]]
    if box then
        local on = frame.leftTexture2 ~= nil or (left:GetAtlas() or ""):find("yellow", 1, true) ~= nil
        left:Hide()
        if frame.leftTexture2 then
            frame.leftTexture2:Hide()
        end
        setArt(marks.box, box.part, on and box.on or box.off)
        marks.box:Show()
        x = x + menus.BOX + menus.BOX_GAP
    elseif left then
        left:ClearAllPoints()
        left:SetPoint("LEFT", frame, "LEFT", x, 0)
        x = x + left:GetWidth() + menus.BOX_GAP
    end

    fs:ClearAllPoints()
    fs:SetPoint("LEFT", frame, "LEFT", x, view.TEXT_LIFT)

    if frame.arrow then
        frame.arrow:Hide()
        marks.arrow:Show()
    end
    moveIcons(frame, frame:GetRegions())
    frame.highlight:SetTexture(nil)
    marks.frame:Show()

    local pad = skin.proxy:GetChildExtentPadding().width
    frame:SetSize(math.max(x + text + hud.RIGHT, text + extra) - pad, hud.ROW_H)

    if new then
        skin.rows[#skin.rows + 1] = frame
    end
    fixTitles(skin, pad)
end

local function onHighlight(frame)
    hideMarks(frame)
    menus.boxes[frame] = nil
    menus.fresh[frame] = wanted()
end

local function onCheckbox(_, frame)
    menus.boxes[frame] = "check"
end

local function onRadio(_, frame)
    menus.boxes[frame] = "radio"
end

local function onEnabled(frame, enabled)
    local fresh = menus.fresh[frame]
    if not fresh and not menus.owner[frame] then
        return
    end

    local fs = frame.fontString
    local r, g, b, a = fs:GetTextColor()
    if fresh then
        menus.fresh[frame] = false
        shape(frame)
    end

    if not enabled then
        paint(fs, hud.OFF, a)
    elseif near(r, g, b, menus.WHITE) then
        paint(fs, hud.TEXT, a)
    else
        menus.setTextColor(fs, r, g, b, a)
    end
end

local function onTitle(frame)
    local skin, new = skinOf(frame)
    local fs = frame.fontString

    fs:SetFontObject(menus.font)
    fs:SetWidth(0)
    fs:SetHeight(hud.ROW_H)
    fs:ClearAllPoints()
    fs:SetPoint("LEFT", frame, "LEFT", menus.TITLE_X, view.TEXT_LIFT)

    skin.pending[#skin.pending + 1] = frame
    if new then
        skin.titles[#skin.titles + 1] = frame
    end
end

local function onDivider(frame)
    skinOf(frame)

    local divider = frame.divider
    divider:SetHeight(menus.DIVIDER_H)
    divider:SetAlpha(0)

    local marks = marksOf(frame)
    clearMarks(marks)
    view.draw.showThree(marks.line, true)
    marks.frame:Show()
end

local function onIgnored(frame)
    if not frame.GetElementDescription then
        return
    end

    hideMarks(frame)
    if not wanted() then
        return
    end

    if frame.divider then
        onDivider(frame)
    elseif frame.fontString then
        onTitle(frame)
    end
end

local function hideRegions(region, ...)
    if not region then
        return
    end

    region:Hide()
    return hideRegions(...)
end

local function addRow(proxy, row, font)
    local inset = proxy:GetInset()
    local least = proxy:GetWidth() - inset.left - inset.right
    local width = math.max(itemMenu.dress(font), least)

    row:ClearAllPoints()
    row:SetPoint("TOPLEFT", proxy, "BOTTOMLEFT", inset.left, inset.bottom)
    row:SetWidth(width)
    row:Show()
    return width - least
end

local function adopt(skin, row)
    menus.owner[row] = skin
    skin.frames[#skin.frames + 1] = row
    skin.rows[#skin.rows + 1] = row
end

local function onShow(_, proxy)
    hideHints(proxy)
    local row = itemMenu.open(proxy)
    if not wanted() then
        if row then
            addRow(proxy, row)
        end
        return
    end

    local skin = menus.skins[proxy] or newSkin(proxy)
    local inset = proxy:GetInset()
    local F = hud.FRAME

    hideRegions(proxy:GetRegions())
    rawget(proxy, "FrameGlow").GlowTexture:SetAlpha(0)
    for _, frame in ipairs(skin.titles) do
        colorTitle(frame.fontString)
    end

    local wider, taller = 0, 0
    if row then
        adopt(skin, row)
        wider, taller = addRow(proxy, row, menus.font), hud.ROW_H
    end

    local frame = skin.frame
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT", proxy, "TOPLEFT", inset.left - F.left, -(inset.top - hud.PAD - F.top))
    frame:SetPoint("BOTTOMRIGHT", proxy, "BOTTOMRIGHT", wider - inset.right + F.right, inset.bottom - hud.PAD - F.bottom - taller)
    frame:SetFrameLevel(proxy:GetFrameLevel())
    frame:Show()
end

local function onClose(_, proxy)
    itemMenu.close(proxy)
    local skin = menus.skins[proxy]
    if not skin then
        return
    end

    if menus.lit and menus.owner[menus.lit] == skin then
        menus.lit = nil
    end

    skin.frame:Hide()
    rawget(proxy, "FrameGlow").GlowTexture:SetAlpha(1)
    for _, frame in ipairs(skin.frames) do
        hideMarks(frame)
        menus.owner[frame] = nil
    end

    wipe(skin.frames)
    wipe(skin.rows)
    wipe(skin.titles)
    wipe(skin.pending)
    wipe(skin.shown)
    skin.lit, skin.alpha = nil, 0
    showBand(skin, nil, 0)
end

function menus.isRow(button)
    local skin = menus.owner[button]
    return skin ~= nil and skin.frame:IsShown()
end

local function setFont()
    local font = menus.font
    font:SetFont(view.FONT_BODY, hud.TEXT_SIZE, "")
    font:SetShadowColor(0, 0, 0, 0.85)
    font:SetShadowOffset(view.shadow, -view.shadow)
    font:SetTextColor(1, 1, 1)
    font:SetJustifyH("LEFT")
end

function menus.setup()
    menus.font = CreateFont(menus.FONT)
    setFont()
    xiv.watchFonts(function(path)
        if path == view.FONT_BODY then
            setFont()
        end
    end)

    local shelf = CreateFrame("Frame", nil, UIParent)
    shelf:SetSize(1, 1)
    shelf:SetPoint("BOTTOMRIGHT", UIParent, "TOPLEFT")
    local warm = shelf:CreateFontString(nil, "BACKGROUND")
    warm:SetFontObject(menus.font)
    warm:SetPoint("TOPLEFT")
    warm:SetText(tr("Set Focus"))
    warm:SetAlpha(0)
    menus.warm = warm
    menus.setTextColor = warm.SetTextColor

    hooksecurefunc(MenuVariants, "CreateHighlight", onHighlight)
    hooksecurefunc(MenuVariants, "CreateCheckbox", onCheckbox)
    hooksecurefunc(MenuVariants, "CreateRadio", onRadio)
    hooksecurefunc(MenuTemplates, "SetHierarchyEnabled", onEnabled)
    hooksecurefunc("SmartNavigation_MarkFrameIgnored", onIgnored)
    EventRegistry:RegisterCallback("MenuProxy.OnShow", onShow, menus)
    EventRegistry:RegisterCallback("MenuProxy.OnClose", onClose, menus)
end

xiv.on("PLAYER_LOGIN", function()
    menus.setup()
end)
