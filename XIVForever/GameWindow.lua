local _, xiv = ...

local gameWindow = {}
xiv.GameWindow = gameWindow

gameWindow.EDGE = 2
gameWindow.CROSS = { x = 19, y = 20 }
gameWindow.ROUND = { x = 45, y = 20, size = 28, pitch = 26 }
gameWindow.TITLE = { x = 7.2, y = 6.6 }
gameWindow.SEARCH = { left = 92, right = 61 }
gameWindow.TITLE_LINE = { x = 10, y = 33 }
gameWindow.BAR = { height = 24, left = 24, right = 16, text = 25, size = 12, color = { 0, 0, 0 }, file = "MailList", w = 512, h = 128,
    parts = { left = { 0, 48, 0, 48 }, middle = { 48, 432, 0, 48 }, right = { 432, 464, 0, 48 } } }
gameWindow.SCREEN_GAP = 60
gameWindow.PANEL_TOP = 116
gameWindow.REACH = 80
gameWindow.LEVEL = 0.5
gameWindow.TAB = { height = 26, cap = 15, middle = 12, top = 41, text = 12, pad = 11, narrow = 30, icon = 22, color = { 1, 1, 1 }, off = 0.4,
    pouch = { 0, 13 }, crystal = { 1.5, 14.5 }, symbol = 16, gap = 2 }
gameWindow.KEYS = { x = 199, w = 51, h = 26, lit = 0.35 }
gameWindow.SHOULDER = { x = 16, y = 41.5, glyph = 20, w = 38, h = 18, shade = 0.85, level = 20 }
gameWindow.COUNT = { size = 13.4, rings = { { r = 0.8, key = "glow", a = 0.24 }, { r = 1.7, key = "glow", a = 0.13 } },
    palette = { core = { 1, 1, 1 }, glow = { 240 / 255, 142 / 255, 55 / 255 } } }
gameWindow.MONEY = { size = 12, color = { 238 / 255, 225 / 255, 197 / 255 } }
gameWindow.BUTTON = { h = 28, size = 12, lift = 1.5, lit = 0.22, on = { 1, 1, 1 }, off = { 0.5, 0.5, 0.5 }, shade = 0.475, fade = 0.7 }
gameWindow.GOLD = { h = 36, size = 14, lift = 1, cap = 20 }
gameWindow.GAUGE = { cap = 8 }
gameWindow.KEY = { size = 19, gap = 5 }
gameWindow.PROMPT = { size = 12, glyph = 19, height = 28, middle = 13.75, edge = 4, level = 5, pad = 12, gap = 5, between = 12, dim = 0.5,
    rings = { { key = "glow", r = 0.5, a = 0.1 }, { key = "glow", r = 1.2, a = 0.5 } },
    palette = { core = { 240 / 255, 233 / 255, 218 / 255 }, glow = { 100 / 255, 82 / 255, 50 / 255 } } }

gameWindow.SCROLL = { width = 6, glyph = 26, key = "PADRSTICKAXIS" }
gameWindow.JUMPS = { size = 26, names = { "LeftJumpHint", "RightJumpHint", "FocusJumpHint" } }

gameWindow.WAITING = "SuspendFooterinputLegend"
gameWindow.PRESS = "XIVForeverPress"

gameWindow.skins = {}
gameWindow.thumbs = {}

local W, F = xiv.Window, xiv.Field
local waiting = nil
local waitingAlpha = 1
local waitingLegend = nil

function gameWindow.free(frame)
    return not (InCombatLockdown() and frame:IsProtected())
end

function gameWindow.quiet(button)
    for _, getter in ipairs({ "GetNormalTexture", "GetPushedTexture", "GetHighlightTexture", "GetDisabledTexture" }) do
        local texture = button[getter](button)
        if texture then
            texture:SetAlpha(0)
        end
    end
end

local function dressCross(skin, button)
    gameWindow.quiet(button)
    skin.cross:SetAllPoints(button)
    button:SetSize(W.CLOSE, W.CLOSE)
    button:HookScript("OnEnter", function()
        skin.cross:SetVertexColor(1.25, 1.25, 1.25)
    end)
    button:HookScript("OnLeave", function()
        skin.cross:SetVertexColor(1, 1, 1)
    end)
end

function gameWindow.newKey(frame, key)
    for _, region in ipairs({ frame:GetRegions() }) do
        region:SetAlpha(0)
    end
    return { frame = frame, name = key, glyph = xiv.MenuView.draw.makeGlyph(frame) }
end

function gameWindow.fitKey(key, height)
    local draw = xiv.MenuView.draw
    local width = draw.setGlyph(key.glyph, key.name, height)
    key.frame:SetSize(width, height)
    draw.placeGlyph(key.glyph, key.frame, 0, height / 2)
    return width
end

function gameWindow.dressJumps(frame)
    for _, name in ipairs(gameWindow.JUMPS.names) do
        local hint = frame[name]
        if hint then
            gameWindow.fitKey(gameWindow.newKey(hint, hint.mappedButtonKey), gameWindow.JUMPS.size)
        end
    end
end

function gameWindow.newSkin(frame, holder)
    local face = CreateFrame("Frame", nil, holder)
    face:SetAllPoints(frame)
    face:SetFrameLevel(frame:GetFrameLevel())

    local skin = { frame = frame, face = face, loose = false, window = W.frame(face, "BACKGROUND"), titleLine = nil, cross = nil, close = nil, title = nil }
    gameWindow.skins[frame] = skin
    return skin
end

function gameWindow.dressPanel(frame, holder, hidden)
    for _, part in ipairs(hidden) do
        part:SetAlpha(0)
    end
    gameWindow.dressJumps(frame)
    return gameWindow.newSkin(frame, holder)
end

function gameWindow.addTitleLine(skin)
    skin.titleLine = W.line(skin.face, "ARTWORK")
end

function gameWindow.dressClose(skin, button)
    skin.cross = W.close(skin.face, "ARTWORK")
    skin.close = button
    dressCross(skin, button)
end

function gameWindow.frameArt(frame, kept)
    local hidden = {}
    for _, region in ipairs({ frame:GetRegions() }) do
        if region ~= kept then
            hidden[#hidden + 1] = region
        end
    end
    for _, key in ipairs({ "NineSlice", "PortraitContainer", "TitleContainer", "FrameGlow", "Inset", "TabIndicators" }) do
        hidden[#hidden + 1] = frame[key]
    end
    return hidden
end

function gameWindow.addTitle(skin)
    skin.title = W.label(skin.face)
    gameWindow.dressClose(skin, skin.frame.CloseButton)
    gameWindow.keepFromCursor(skin.close)
end

function gameWindow.dress(frame, hidden)
    local skin = gameWindow.dressPanel(frame, frame, hidden)
    gameWindow.addTitle(skin)
    return skin
end

function gameWindow.keepFromCursor(frame)
    if not frame.smartNavigationIgnored and not InCombatLockdown() then
        SmartNavigation_MarkFrameIgnored(frame)
    end
end

function gameWindow.aimCursor(button, direction, degrees)
    local now = SmartNavigation_GetDirectionBufferThreshold(button, direction)
    if InCombatLockdown() or now == (degrees and math.rad(degrees)) then
        return
    end
    if degrees then
        SmartNavigation_SetDirectionBufferThreshold(button, direction, degrees)
    else
        SmartNavigation_ClearDirectionBufferThresholdInDirection(button, direction)
    end
end

function gameWindow.followRows(buttons, on)
    local D = SMART_NAV_INPUT_DIRECTION
    for _, button in ipairs(buttons) do
        for _, direction in ipairs({ D.LEFT, D.RIGHT }) do
            gameWindow.aimCursor(button, direction, on and gameWindow.LEVEL or nil)
        end
        for _, direction in ipairs({ D.UP, D.DOWN }) do
            gameWindow.aimCursor(button, direction, on and gameWindow.REACH or nil)
        end
    end
end

function gameWindow.widenBelow(buttons)
    local lowest, last = {}, {}
    for _, button in ipairs(buttons) do
        if button:IsShown() and button:GetNumPoints() > 0 then
            local _, _, _, x, y = button:GetPoint()
            local column = math.floor(x + 0.5)
            if not lowest[column] or y < lowest[column] then
                lowest[column], last[column] = y, button
            end
        end
    end

    local ends = {}
    for _, button in pairs(last) do
        ends[button] = true
    end
    for _, button in ipairs(buttons) do
        gameWindow.aimCursor(button, SMART_NAV_INPUT_DIRECTION.DOWN, ends[button] and gameWindow.REACH or nil)
    end
end

function gameWindow.steerCursor(button, direction, target)
    if not InCombatLockdown() then
        SmartNavigation_AddJumpNavigationOverride(button, direction, target)
    end
end

function gameWindow.chainRows(rows, below)
    local D = SMART_NAV_INPUT_DIRECTION
    for index, button in ipairs(rows) do
        gameWindow.aimCursor(button, D.LEFT, 0)
        gameWindow.aimCursor(button, D.RIGHT, 0)
        gameWindow.steerCursor(button, D.UP, rows[index - 1] or true)
        gameWindow.steerCursor(button, D.DOWN, rows[index + 1] or below[1] or true)
    end
    for index, button in ipairs(below) do
        gameWindow.steerCursor(button, D.UP, rows[#rows] or true)
        gameWindow.steerCursor(button, D.DOWN, true)
        gameWindow.steerCursor(button, D.LEFT, below[index - 1] or true)
        gameWindow.steerCursor(button, D.RIGHT, below[index + 1] or true)
    end
end

function gameWindow.linkRow(list, above, below, after)
    local D = SMART_NAV_INPUT_DIRECTION
    for index, button in ipairs(list) do
        gameWindow.steerCursor(button, D.LEFT, list[index - 1] or true)
        gameWindow.steerCursor(button, D.RIGHT, list[index + 1] or after or true)
        gameWindow.steerCursor(button, D.UP, above[index] or above[#above] or true)
        gameWindow.steerCursor(button, D.DOWN, below[index] or below[#below] or true)
    end
end

function gameWindow.shift(skin, x, y)
    local frame, face, moving = skin.frame, skin.face, false
    face:ClearAllPoints()
    face:SetPoint("TOPLEFT", frame, "TOPLEFT", -x, y)
    face:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -x, y)
    frame:SetHitRectInsets(-x, x, -y, y)
    hooksecurefunc(frame, "SetPoint", function()
        if moving then
            return
        end
        moving = true
        local point, relative, relativePoint, left, top = frame:GetPoint(1)
        frame:SetPoint(point, relative, relativePoint, left + x, top - y)
        moving = false
    end)
end

local function fitted(prefix, height)
    return math.min(xiv.Layout.scale(prefix), (UIParent:GetHeight() - gameWindow.SCREEN_GAP) / height)
end

function gameWindow.rescale(frame, prefix)
    if gameWindow.free(frame) then
        local height = frame:GetHeight()
        local largest = (UIParent:GetHeight() - gameWindow.SCREEN_GAP) / (height + gameWindow.PANEL_TOP)
        frame:SetScale(math.min(fitted(prefix, height), math.max(1, largest)))
    end
end

function gameWindow.place(frame, prefix, width, height)
    local k = fitted(prefix, height)
    frame:SetScale(k)
    xiv.Layout.anchor(frame, prefix, k)
    xiv.Layout.align(frame, "LEFT")
end

function gameWindow.loosen(skin)
    skin.loose = true
    skin.frame:EnableMouse(false)
    skin.face:EnableMouse(true)
    skin.face:ClearAllPoints()
    skin.face:SetPoint("TOPLEFT", skin.frame, "TOPLEFT")
end

function gameWindow.layoutPanel(skin, width, height)
    if gameWindow.free(skin.frame) then
        skin.frame:SetSize(width, height)
    end
    if skin.loose and gameWindow.free(skin.face) then
        skin.face:SetSize(width, height)
    end
    W.layoutFrame(skin.window, skin.face, 0, 0, width, height, 1, xiv.Layout.pixels(skin.face))
    if skin.titleLine then
        local R = gameWindow.TITLE_LINE
        W.layoutLine(skin.titleLine, skin.face, R.x, R.y, width - 2 * R.x, 1)
    end
end

function gameWindow.newBar(frame, width)
    local B = gameWindow.BAR
    local function piece(name, x, size)
        W.put(W.cut(frame, "ARTWORK", B.file, B.w, B.h, B.parts[name]), frame, x, 0, size, B.height)
    end
    piece("left", 0, B.left)
    piece("middle", B.left, width - B.left - B.right)
    piece("right", width - B.right, B.right)

    local label = W.text(frame, "LEFT", B.size, B.color)
    label:SetShadowColor(0, 0, 0, 0)
    label:SetPoint("LEFT", frame, "TOPLEFT", B.text, -B.height / 2)
    return label
end

function gameWindow.sortedRows(box)
    local found = {}
    for _, row in box:EnumerateFrames() do
        found[#found + 1] = row
    end
    table.sort(found, function(a, b)
        return box:FindFrameElementDataIndex(a) < box:FindFrameElementDataIndex(b)
    end)
    return found
end

function gameWindow.placeClose(skin)
    local C = gameWindow.CROSS
    skin.close:ClearAllPoints()
    skin.close:SetPoint("CENTER", skin.face, "TOPRIGHT", -C.x, -C.y)
end

function gameWindow.layout(skin, width, height, title)
    gameWindow.layoutPanel(skin, width, height)
    W.write(skin.title, skin.face, W.TITLE, title, gameWindow.TITLE.x, gameWindow.TITLE.y)
    gameWindow.placeClose(skin)
    skin.close:Show()
    gameWindow.keepFromCursor(skin.close)
end

function gameWindow.newTab(parent)
    local part, T, draw = xiv.MenuView.PARTS.tab, gameWindow.TAB, xiv.MenuView.draw
    local tab = {
        parent = parent,
        off = draw.threeSlice(parent, "ARTWORK", part, part.normal, part.cap, 1),
        on = draw.threeSlice(parent, "ARTWORK", part, part.selected, part.cap, 1),
        lit = draw.threeSlice(parent, "HIGHLIGHT", part, part.normal, part.cap),
        label = W.label(parent, "CENTER"),
        icon = nil,
        at = nil,
        symbol = nil,
        marked = false,
        solid = false,
    }
    for _, piece in ipairs({ tab.lit.left, tab.lit.middle, tab.lit.right }) do
        piece:SetBlendMode("ADD")
        piece:SetAlpha(0.35)
    end
    W.font(tab.label, T.text)
    tab.label:SetTextColor(T.color[1], T.color[2], T.color[3])
    return tab
end

function gameWindow.showSymbol(tab, name)
    if name and not tab.symbol then
        local size = gameWindow.TAB.symbol
        tab.symbol = W.symbol(tab.parent, "OVERLAY")
        tab.symbol:SetSize(size, size)
    end
    tab.marked = name ~= nil
    if name then
        W.setSymbol(tab.symbol, name)
    end
    if tab.symbol then
        tab.symbol:SetShown(tab.marked)
    end
end

function gameWindow.tabIcon(tab, name)
    local size = gameWindow.TAB.icon
    tab.icon = W.icon(tab.parent, "OVERLAY", name)
    tab.icon:SetSize(size, size)
    tab.at = gameWindow.TAB[name]
end

function gameWindow.showSolid(tab, solid)
    if tab.solid == solid then
        return
    end
    tab.solid = solid
    if tab.key then
        tab.key:SetShown(solid)
        tab.keyLit:SetShown(solid)
        tab.keyOn:SetShown(false)
    end
    xiv.MenuView.draw.showThree(tab.lit, not solid)
    tab.icon:SetShown(not solid)
end

local function newKeyArt(tab, layer)
    local art = W.item(tab.parent, layer, "keys", 2)
    art:SetAllPoints(tab.parent)
    return art
end

function gameWindow.layoutKeyTab(tab, face)
    local K = gameWindow.KEYS
    if not tab.key then
        tab.key = newKeyArt(tab, "ARTWORK")
        tab.keyOn = newKeyArt(tab, "OVERLAY")
        tab.keyLit = newKeyArt(tab, "HIGHLIGHT")
        for _, art in ipairs({ tab.keyOn, tab.keyLit }) do
            art:SetBlendMode("ADD")
            art:SetAlpha(K.lit)
        end
    end
    tab.parent:SetSize(K.w, K.h)
    tab.parent:ClearAllPoints()
    tab.parent:SetPoint("TOPLEFT", face, "TOPLEFT", K.x, -gameWindow.TAB.top)
    gameWindow.showSolid(tab, true)
end

local function fitLabel(tab, room)
    local T = gameWindow.TAB
    W.font(tab.label, T.text)
    local natural = tab.label:GetStringWidth()
    if room > T.narrow and natural > room then
        W.font(tab.label, T.text * room / natural)
    end
    return tab.label:GetStringWidth()
end

function gameWindow.layoutTab(tab, width)
    local T, draw = gameWindow.TAB, xiv.MenuView.draw
    tab.parent:SetSize(width, T.height)
    for _, slice in ipairs({ tab.off, tab.on, tab.lit }) do
        draw.layoutThree(slice, tab.parent, 0, 0, width, T.height)
    end
    if tab.icon then
        draw.placeCenter(tab.icon, tab.parent, width / 2 + tab.at[1], tab.at[2])
    end
    local mark = tab.marked and T.gap + T.symbol or 0
    local label = fitLabel(tab, width - 2 * T.pad - mark)
    local start = (width - label - mark) / 2
    draw.placeCenter(tab.label, tab.parent, start + label / 2, T.middle)
    if tab.marked then
        draw.placeCenter(tab.symbol, tab.parent, start + label + T.gap + T.symbol / 2, T.middle)
    end
    gameWindow.showSolid(tab, false)
end

function gameWindow.paintTab(tab, on, usable)
    local draw, alpha = xiv.MenuView.draw, usable and 1 or gameWindow.TAB.off
    draw.showThree(tab.off, not on and not tab.solid)
    draw.showThree(tab.on, on and not tab.solid)
    tab.label:SetAlpha(alpha)
    if tab.icon then
        tab.icon:SetAlpha(alpha)
    end
    if tab.symbol then
        tab.symbol:SetAlpha(alpha)
    end
    if tab.solid then
        tab.key:SetAlpha(alpha)
        tab.keyOn:SetShown(on)
    end
end

function gameWindow.layoutTabs(face, shown, T)
    local width = (T.right - T.left + T.overlap * (#shown - 1)) / #shown
    local x, top = T.left, T.top or gameWindow.TAB.top
    for _, tab in ipairs(shown) do
        gameWindow.layoutTab(tab, width)
        tab.parent:ClearAllPoints()
        tab.parent:SetPoint("TOPLEFT", face, "TOPLEFT", x, -top)
        x = x + width - T.overlap
    end
end

function gameWindow.newShoulder(face, key)
    local S = gameWindow.SHOULDER
    local holder = CreateFrame("Frame", nil, face)
    holder:SetSize(S.w, S.h)
    local pill = W.backdrop(holder, "ARTWORK")
    W.tintSlices(pill, 0, 0, 0, S.shade)
    W.layoutSlices(pill, holder, 0, 0, S.w, S.h, 1)

    return { frame = holder, key = key, glyph = xiv.MenuView.draw.makeGlyph(holder) }
end

function gameWindow.placeShoulder(shoulder, corner, x, y)
    local S, draw = gameWindow.SHOULDER, xiv.MenuView.draw
    local width = draw.setGlyph(shoulder.glyph, shoulder.key, S.glyph)
    draw.placeGlyph(shoulder.glyph, shoulder.frame, (S.w - width) / 2, S.h / 2)
    shoulder.frame:ClearAllPoints()
    shoulder.frame:SetPoint("CENTER", shoulder.frame:GetParent(), corner, x, -y)
end

function gameWindow.layoutShoulder(shoulder, side, y)
    local S = gameWindow.SHOULDER
    gameWindow.placeShoulder(shoulder, "TOP" .. side, side == "RIGHT" and -S.x or S.x, y or S.y)
end

function gameWindow.showShoulders(skin, shown, y)
    for side, shoulder in pairs(skin.shoulders) do
        shoulder.frame:SetShown(shown)
        if shown then
            gameWindow.layoutShoulder(shoulder, side, y)
        end
    end
end

function gameWindow.newShoulders(face, indicators, relay)
    local shoulders = { LEFT = gameWindow.newShoulder(face, "PADLSHOULDER"), RIGHT = gameWindow.newShoulder(face, "PADRSHOULDER") }
    for _, shoulder in pairs(shoulders) do
        shoulder.frame:SetFrameLevel(indicators:GetParent():GetFrameLevel() + gameWindow.SHOULDER.level)
    end
    indicators.LeftTabButton:EnableMouse(false)
    indicators.RightTabButton:EnableMouse(false)
    indicators:HookScript("OnShow", relay)
    indicators:HookScript("OnHide", relay)
    return shoulders
end

function gameWindow.dressShoulders(skin, relay)
    skin.shoulders = gameWindow.newShoulders(skin.face, skin.frame.TabIndicators, relay)
end

function gameWindow.dressTab(button, text, relay)
    for _, region in ipairs({ button:GetRegions() }) do
        xiv.park(region, xiv.hiddenParent)
    end
    local tab = gameWindow.newTab(button)
    tab.label:SetText(text)
    button:HookScript("OnShow", relay)
    return tab
end

local function placeArrow(button, face, P, side)
    button:SetSize(P.key, P.key)
    button:ClearAllPoints()
    button:SetPoint("CENTER", face, "TOPLEFT", P.x + side * P.reach, -P.y)
end

local function dressArrow(button, face, P, side)
    local part = xiv.MenuView.PARTS.drop
    for _, region in ipairs({ button:GetRegions() }) do
        region:SetAlpha(0)
    end
    local art = xiv.MenuView.draw.image(button, "ARTWORK", part, part.arrow)
    art:SetSize(P.arrow, P.arrow)
    art:SetPoint("CENTER")
    art:SetRotation(side * math.pi / 2)
    button:HookScript("OnEnter", function()
        art:SetVertexColor(1.25, 1.25, 1.25)
    end)
    button:HookScript("OnLeave", function()
        art:SetVertexColor(1, 1, 1)
    end)
    placeArrow(button, face, P, side)
    return { button = button, turns = button }
end

local function dressArrowKey(button, face, P, side, key, turns)
    gameWindow.fitKey(gameWindow.newKey(button, key), P.key)
    hooksecurefunc(button, "SetEnabled", function()
        button:GetNormalTexture():SetAlpha(0)
    end)
    placeArrow(button, face, P, side)
    return { button = button, turns = turns }
end

function gameWindow.dressPages(face, P, parts)
    return {
        dressArrow(parts.prev, face, P, -1),
        dressArrow(parts.next, face, P, 1),
        dressArrowKey(parts.prevKey, face, P, -1, "PADDLEFT", parts.prev),
        dressArrowKey(parts.nextKey, face, P, 1, "PADDRIGHT", parts.next),
    }
end

function gameWindow.paintPages(arrows, P, shown)
    local pad = InputUtil.IsGamepadUIEnabled()
    for _, arrow in ipairs(arrows) do
        arrow.button:SetShown(shown and (arrow.turns ~= arrow.button) == pad)
        arrow.button:SetAlpha(arrow.turns:IsEnabled() and 1 or P.off)
    end
end

function gameWindow.dressScroll(bar)
    local track, thumb, scroll = bar.Track, bar.Track.Thumb, gameWindow.SCROLL
    for _, part in ipairs({ bar.Back, bar.Forward, track.Begin, track.Middle, track.End, thumb.Begin, thumb.Middle, thumb.End }) do
        part:SetAlpha(0)
    end
    bar.Back:EnableMouse(false)
    bar.Forward:EnableMouse(false)
    track:ClearAllPoints()
    track:SetPoint("TOP", bar, "TOP", 0, 0)
    track:SetPoint("BOTTOM", bar, "BOTTOM", 0, 0)

    local art = W.thumb(thumb)
    local function fit()
        xiv.MenuView.draw.layoutVertical(art, thumb, (thumb:GetWidth() - scroll.width) / 2, 0, scroll.width, thumb:GetHeight())
    end
    thumb:HookScript("OnSizeChanged", fit)
    thumb:HookScript("OnShow", fit)
    fit()
    gameWindow.thumbs[thumb] = true
end

local function paintScrollHint(hint, owner)
    local key, ours = gameWindow.scrollKey, gameWindow.thumbs[owner] == true
    if ours and not key then
        key = { frame = CreateFrame("Frame", nil, hint), name = gameWindow.SCROLL.key }
        key.glyph = xiv.MenuView.draw.makeGlyph(key.frame)
        key.frame:SetPoint("CENTER", hint, "CENTER")
        gameWindow.scrollKey = key
    end
    hint.Texture:SetAlpha(ours and 0 or 1)
    if key then
        key.frame:SetShown(ours)
        gameWindow.fitKey(key, gameWindow.SCROLL.glyph)
    end
end

function gameWindow.watchScrollHint()
    if not gameWindow.watching then
        gameWindow.watching = true
        hooksecurefunc(GamepadScrollBarHint, "SetOwner", paintScrollHint)
    end
end

function gameWindow.newFont(name, size, color)
    local font = CreateFont(name)
    local function load()
        font:SetFont(W.FONT, size, "")
        font:SetTextColor(color[1], color[2], color[3])
        font:SetShadowColor(0, 0, 0, 0.85)
        font:SetShadowOffset(1, -1)
    end
    load()
    xiv.watchFonts(function(path)
        if path == W.FONT then
            load()
        end
    end)
    return font
end

local function shadeButton(art, enabled)
    local B = gameWindow.BUTTON
    local shade = enabled and 1 or B.shade
    W.tintSlices(art, shade, shade, shade, enabled and 1 or B.fade)
end

function gameWindow.watchEnabled(button, paint)
    for _, name in ipairs({ "Enable", "Disable", "SetEnabled" }) do
        hooksecurefunc(button, name, function()
            paint(button:IsEnabled())
        end)
    end
    paint(button:IsEnabled())
end

local function buttonFonts(look)
    local B = gameWindow.BUTTON
    look.fonts = look.fonts or { on = gameWindow.newFont("XIVForeverButtonFont" .. look.h, look.size, B.on),
        off = gameWindow.newFont("XIVForeverButtonFontOff" .. look.h, look.size, B.off) }
    return look.fonts
end

local function buttonArt(button, layer, look)
    if look == gameWindow.GOLD then
        return W.craftSlices(button, layer, "gold", look.cap)
    end
    return W.button(button, layer)
end

function gameWindow.centerLabel(skin)
    local label = skin.button:GetFontString()
    label:ClearAllPoints()
    label:SetPoint("CENTER", skin.button, "CENTER", 0, skin.look.lift)
end

function gameWindow.dressButton(button, gold)
    local B, look = gameWindow.BUTTON, gold and gameWindow.GOLD or gameWindow.BUTTON
    local fonts = buttonFonts(look)
    gameWindow.quiet(button)
    for _, key in ipairs({ "Left", "Middle", "Center", "Right" }) do
        if button[key] then
            button[key]:SetAlpha(0)
        end
    end
    button:SetNormalFontObject(fonts.on)
    button:SetHighlightFontObject(fonts.on)
    button:SetDisabledFontObject(fonts.off)
    button:SetPushedTextOffset(0, 0)

    local skin = { button = button, look = look, art = buttonArt(button, "BACKGROUND", look), glow = buttonArt(button, "HIGHLIGHT", look) }
    W.blendSlices(skin.glow, "ADD")
    W.tintSlices(skin.glow, 1, 1, 1, B.lit)
    gameWindow.centerLabel(skin)
    gameWindow.watchEnabled(button, function(enabled)
        shadeButton(skin.art, enabled)
    end)
    return skin
end

function gameWindow.layoutButton(skin, width)
    local height = skin.look.h
    skin.button:SetSize(width, height)
    W.layoutSlices(skin.art, skin.button, 0, 0, width, height, 1)
    W.layoutSlices(skin.glow, skin.button, 0, 0, width, height, 1)
end

function gameWindow.newButton(face, text, place, gold, run)
    local button = CreateFrame("Button", nil, face)
    button:SetNormalFontObject("GameFontNormal")
    button:SetText(text)
    button:SetScript("OnClick", run)
    local art = gameWindow.dressButton(button, gold)
    gameWindow.layoutButton(art, place.width)
    button:SetPoint("TOPLEFT", face, "TOPLEFT", place.x, -place.y)
    gameWindow.keepFromCursor(button)
    return art
end

function gameWindow.newPresser(parent, name, run)
    local button = CreateFrame("Button", name, parent)
    button:RegisterForClicks("AnyDown")
    button:SetScript("OnClick", run)
end

function gameWindow.newSecure(name, action)
    local button = CreateFrame("Button", name, UIParent, "SecureActionButtonTemplate")
    button:RegisterForClicks("AnyDown")
    button:SetAttribute("useOnKeyDown", true)
    button:SetAttribute("type", action)
    button:Hide()
    return button
end

function gameWindow.newGauge(face, B)
    local cap, gauge = gameWindow.GAUGE.cap, CreateFrame("Frame", nil, face)
    W.put(gauge, face, B.x, B.y, B.width, B.height)
    W.layoutSlices(W.craftSlices(gauge, "ARTWORK", "gauge", cap), gauge, 0, 0, B.width, B.height, 1)
    gauge.room, gauge.height, gauge.fill = B.width - 4, B.height - 4, W.craftSlices(gauge, "OVERLAY", B.kind or "progress", cap)
    return gauge
end

function gameWindow.fillGauge(gauge, share)
    W.showSlices(gauge.fill, share > 0)
    if share > 0 then
        W.layoutSlices(gauge.fill, gauge, 2, 2, math.max(2 * gameWindow.GAUGE.cap, gauge.room * share), gauge.height, 1)
    end
end

function gameWindow.alignLabel(label)
    local K = gameWindow.KEY
    local shift = label.key and label.key.frame:IsShown() and (label.wide + K.gap) / 2 or 0
    local text = label.button:GetFontString()
    text:ClearAllPoints()
    text:SetPoint("CENTER", label.button, "CENTER", shift, gameWindow.BUTTON.lift)
    if label.key then
        label.key.frame:ClearAllPoints()
        label.key.frame:SetPoint("RIGHT", text, "LEFT", -K.gap, 0)
    end
end

function gameWindow.holdKey(icon, button)
    xiv.park(icon.LoadBarGlow, xiv.hiddenParent)
    local key, light = gameWindow.newKey(icon, icon.mappedButtonKey), CreateFrame("Frame", nil, button)
    light:SetAllPoints(button)
    light:SetAlpha(0)

    local rise = light:CreateAnimationGroup()
    local fade = rise:CreateAnimation("Alpha")
    fade:SetFromAlpha(0)
    fade:SetToAlpha(1)
    icon.HoldAnim:HookScript("OnPlay", function()
        fade:SetDuration(icon.HoldAnim.LoadBarAnim:GetDuration())
        rise:Play()
    end)
    for _, script in ipairs({ "OnStop", "OnFinished" }) do
        icon.HoldAnim:HookScript(script, function()
            rise:Stop()
        end)
    end
    return key, light
end

function gameWindow.seatSearch(skin, box, left, right)
    skin.field = skin.field or F.search(box)
    F.seat(skin.field, skin.face, left, right)
end

function gameWindow.layoutSearch(skin, box, rounds)
    local S = gameWindow.SEARCH
    gameWindow.seatSearch(skin, box, S.left, skin.frame:GetWidth() - S.right - (rounds - 1) * gameWindow.ROUND.pitch)
end

function gameWindow.placeRound(button, face, place)
    local R = gameWindow.ROUND
    button:SetSize(R.size, R.size)
    button:ClearAllPoints()
    button:SetPoint("CENTER", face, "TOPRIGHT", -R.x - (place - 1) * R.pitch, -R.y)
end

function gameWindow.watchLit(button, art, paint)
    button:HookScript("OnEnter", function()
        art.lit = true
        paint(button)
    end)
    for _, script in ipairs({ "OnLeave", "OnHide" }) do
        button:HookScript(script, function()
            art.lit = false
            paint(button)
        end)
    end
end

function gameWindow.lightRound(button, art)
    art:SetAllPoints(button)
    button:HookScript("OnEnter", function()
        art:SetVertexColor(1.25, 1.25, 1.25)
    end)
    button:HookScript("OnLeave", function()
        art:SetVertexColor(1, 1, 1)
    end)
end

function gameWindow.dressModelControls(scene, face, place, level)
    local controls = scene.ControlFrame
    local button = controls.resetButton
    for _, key in ipairs({ "zoomInButton", "zoomOutButton", "rotateLeftButton", "rotateRightButton" }) do
        controls[key]:SetAlpha(0)
        controls[key]:EnableMouse(false)
    end
    controls:SetFrameLevel(level)
    controls:EnableMouse(false)
    button.Icon:SetAlpha(0)
    gameWindow.quiet(button)
    button:SetHitRectInsets(0, 0, 0, 0)
    gameWindow.lightRound(button, W.figure(button, "ARTWORK", "reset"))

    local function put()
        controls:SetAlpha(1)
        W.put(controls, face, place.x, place.y, place.size, place.size)
        button:ClearAllPoints()
        button:SetAllPoints(controls)
    end
    controls:HookScript("OnShow", put)
    controls:HookScript("OnLeave", put)
    put()
end

function gameWindow.dressRound(button, face, name)
    gameWindow.placeRound(button, face, 1)
    gameWindow.quiet(button)
    gameWindow.lightRound(button, W.item(button, "ARTWORK", name))
end

function gameWindow.pile(parent, size)
    local journal = xiv.Journal
    local rect, pile = journal.PARTS.gil, parent:CreateTexture(nil, "ARTWORK")
    pile:SetTexture(journal.ART)
    pile:SetTexCoord(rect[1] / journal.ATLAS_W, rect[2] / journal.ATLAS_W, rect[3] / journal.ATLAS_H, rect[4] / journal.ATLAS_H)
    pile:SetSize(size, size)
    return pile
end

function gameWindow.newPurse(skin, P)
    local color = gameWindow.MONEY.color
    skin.money = W.label(skin.face, "RIGHT")
    W.font(skin.money, P.size)
    skin.money:SetTextColor(color[1], color[2], color[3])
    skin.pile = gameWindow.pile(skin.face, P.pile)
    skin.pile:SetPoint("TOPLEFT", skin.face, "TOPLEFT", P.x, -P.top)
end

function gameWindow.paintPurse(skin, P)
    local gil = xiv.setting("money") == "gil"
    local right = gil and P.gil or P.coins
    skin.pile:SetShown(gil)
    skin.money:SetText(gil and xiv.Money.count(GetMoney()) or xiv.Money.text(GetMoney()))
    skin.money:ClearAllPoints()
    skin.money:SetPoint("RIGHT", skin.face, "TOPLEFT", right, -P.y)
    return right - skin.money:GetStringWidth()
end

function gameWindow.newCount(face, size)
    local C = gameWindow.COUNT
    local count = xiv.GlowText.new(face, xiv.MEDIA .. "Fonts\\MiedingerMedium.ttf", size or C.size, C.rings, xiv.Appearance.NUMBER)
    xiv.GlowText.paint(count, C.palette)
    return count
end

function gameWindow.newFooter(face)
    local M = gameWindow.MONEY
    return { count = gameWindow.newCount(face), money = W.text(face, "RIGHT", M.size, M.color) }
end

function gameWindow.layoutFooter(footer, face, L, bottom)
    footer.count.fs:ClearAllPoints()
    footer.count.fs:SetPoint("RIGHT", face, "TOPRIGHT", -L.right, -(bottom + L.count))
    footer.money:ClearAllPoints()
    footer.money:SetPoint("RIGHT", face, "TOPRIGHT", -L.right, -(bottom + L.money))
end

function gameWindow.writeFooter(footer, used, room, copper)
    xiv.GlowText.set(footer.count, used .. "/" .. room)
    footer.money:SetText(xiv.Money.signed(copper, gameWindow.MONEY.size, gameWindow.MONEY.color))
end

local function newPrompt(row)
    local P, glow = gameWindow.PROMPT, xiv.GlowText
    local prompt = { glyphs = { xiv.MenuView.draw.makeGlyph(row), xiv.MenuView.draw.makeGlyph(row) },
        text = glow.new(row, W.FONT, P.size, P.rings, xiv.Appearance.TEXT) }
    glow.justify(prompt.text, "LEFT", "MIDDLE")
    return prompt
end

local function showPrompt(prompt, shown)
    xiv.GlowText.show(prompt.text, shown)
    if not shown then
        for _, glyph in ipairs(prompt.glyphs) do
            xiv.MenuView.draw.hideGlyph(glyph)
        end
    end
end

local function promptWidth(prompt, entry)
    local P, draw = gameWindow.PROMPT, xiv.MenuView.draw
    local width = 0
    prompt.keys = #entry.keys
    for index, glyph in ipairs(prompt.glyphs) do
        local key = entry.keys[index]
        if key then
            width = width + draw.setGlyph(glyph, key, P.glyph) + P.gap
        else
            draw.hideGlyph(glyph)
        end
    end
    prompt.alpha = entry.dim and P.dim or 1
    xiv.GlowText.set(prompt.text, entry.text)
    return width + prompt.text.fs:GetStringWidth()
end

local function placePrompt(prompt, row, x)
    local P, draw = gameWindow.PROMPT, xiv.MenuView.draw
    for index = 1, prompt.keys do
        local glyph = prompt.glyphs[index]
        draw.placeGlyph(glyph, row, x, P.middle, prompt.alpha)
        x = x + glyph.width + P.gap
    end
    prompt.text.fs:ClearAllPoints()
    prompt.text.fs:SetPoint("LEFT", row, "TOPLEFT", x, -P.middle)
    xiv.GlowText.paint(prompt.text, P.palette, prompt.alpha)
    showPrompt(prompt, true)
end

local function placePrompts(prompts)
    local P, row, face, shift = gameWindow.PROMPT, prompts.row, prompts.face, 0
    if face:GetLeft() then
        local screen = UIParent:GetRight() * UIParent:GetEffectiveScale() / face:GetEffectiveScale()
        local middle, half = (face:GetLeft() + face:GetRight()) / 2, row:GetWidth() / 2 + P.edge
        shift = math.max(half, math.min(screen - half, middle)) - middle
    end
    row:ClearAllPoints()
    row:SetPoint("TOP", face, "BOTTOM", shift, P.middle)
end

function gameWindow.movePrompts(prompts, face)
    if prompts then
        prompts.face = face
        placePrompts(prompts)
        prompts.row:SetFrameLevel(face:GetFrameLevel() + gameWindow.PROMPT.level)
    end
end

function gameWindow.newPrompts(skin, parent)
    local P = gameWindow.PROMPT
    local row = W.child("Frame", parent)
    row:SetHeight(P.height)
    return { row = row, face = skin.face, pill = W.hints(row, "BACKGROUND"), list = {} }
end

function gameWindow.showPrompts(prompts, entries)
    local P, row, list = gameWindow.PROMPT, prompts.row, prompts.list
    row:SetShown(#entries > 0)

    local total, widths = 2 * P.pad - P.between, {}
    for index, entry in ipairs(entries) do
        list[index] = list[index] or newPrompt(row)
        widths[index] = promptWidth(list[index], entry)
        total = total + widths[index] + P.between
    end
    row:SetWidth(math.max(1, total))
    placePrompts(prompts)
    W.layoutSlices(prompts.pill, row, 0, 0, math.max(1, total), P.height, 1)

    local x = P.pad
    for index, prompt in ipairs(list) do
        if entries[index] then
            placePrompt(prompt, row, x)
            x = x + widths[index] + P.between
        else
            showPrompt(prompt, false)
        end
    end
end

local function gameEntries(legend)
    local entries = {}
    for _, name in ipairs(legend.promptFramesAddOrder) do
        local source = legend.promptFrames[name]
        if source:IsShown() then
            local entry = { keys = {}, text = source.ControlDescText.FontString:GetText() or "",
                dim = source.ControlDescText:GetAlpha() < 1 }
            for index, icon in ipairs(source.InputIcons) do
                entry.keys[index] = icon.mappedButtonKey
            end
            entries[#entries + 1] = entry
        end
    end
    return entries
end

function gameWindow.same(entries)
    return entries
end

function gameWindow.dressPrompts(skin, legend, revise)
    legend.promptContainerFrame:SetAlpha(0)
    skin.prompts = gameWindow.newPrompts(skin, legend)
    local function relay()
        gameWindow.showPrompts(skin.prompts, revise(gameEntries(legend)))
    end
    hooksecurefunc(legend, "ApplyDefaultPromptPositioning", relay)
    relay()
    return relay
end

local function fadeWaiting(alpha)
    waitingAlpha = alpha
    if waiting then
        waiting.row:SetAlpha(alpha)
    end
end

local function fadeJumps(frame, alpha)
    for _, name in ipairs(gameWindow.JUMPS.names) do
        if frame[name] then
            frame[name]:SetAlpha(alpha)
        end
    end
end

function gameWindow.dressOverPrompts(skin, legend)
    gameWindow.dressPrompts({ face = skin.face }, legend, gameWindow.same)
    legend:HookScript("OnShow", function()
        fadeWaiting(0)
        fadeJumps(skin.frame, 0)
    end)
    legend:HookScript("OnHide", function()
        fadeWaiting(1)
        fadeJumps(skin.frame, 1)
    end)
end

local function skinAround(frame)
    while frame and not gameWindow.skins[frame] do
        frame = frame:GetParent()
    end
    return frame and gameWindow.skins[frame]
end

local function layoutWaiting()
    waitingLegend = waitingLegend or UIParent[gameWindow.WAITING]
    if not waitingLegend then
        return
    end
    local legend = waitingLegend
    local skin = skinAround(legend:GetParent())
    if not waiting then
        waiting = gameWindow.newPrompts({ face = UIParent }, legend)
        hooksecurefunc(legend, "ApplyDefaultPromptPositioning", layoutWaiting)
    end
    legend.promptContainerFrame:SetAlpha(skin and 0 or 1)
    waiting.row:SetAlpha(waitingAlpha)
    if skin then
        gameWindow.movePrompts(waiting, skin.face)
        gameWindow.showPrompts(waiting, gameEntries(legend))
    else
        waiting.row:Hide()
    end
end

local function newPress()
    local button = CreateFrame("Button", gameWindow.PRESS, UIParent)
    button:RegisterForClicks("AnyDown")
    button:SetScript("OnClick", function()
        if SmartNavigation.currentButton then
            SmartNavigation.currentButton:Click()
        end
    end)
end

xiv.on("PLAYER_LOGIN", function()
    newPress()
    hooksecurefunc(InputPromptLegends, "CreateInputLegend", function(parent, key)
        if key == gameWindow.WAITING then
            waitingLegend = parent[key]
        end
    end)
    hooksecurefunc(GamepadSharedUtility, "ShowSuspendFooterOnFrame", layoutWaiting)
end)
