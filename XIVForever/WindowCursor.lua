local _, xiv = ...

local cursor = {}
xiv.WindowCursor = cursor

cursor.HEIGHT = 32
cursor.TIP_DROP = 7.5 / 74
cursor.TIP_INSET = 6
cursor.ARROW = "gamepad-largecursor-white"
cursor.ARROW_SCALE = 0.8
cursor.PANEL = { pad = 16, zoom = 3, left = 40, w = 120, h = 22 }

cursor.panel = nil

local state = {
    frame = nil,
    hand = nil,
    override = false,
    vertical = false,
    lastButton = nil,
    lastFrame = nil,
    mouse = false,
    seenLit = nil,
}
cursor.state = state

local function wanted()
    return xiv.setting("windowCursor") == "ffxiv" and not state.override
end

local function length()
    local rect = xiv.MenuView.PARTS.cursor.rect
    return cursor.HEIGHT * (rect[2] - rect[1]) / (rect[4] - rect[3])
end

local function shape(frame, hand, vertical)
    local part = xiv.MenuView.PARTS.cursor
    local rect = part.rect
    local l, r, t, b = rect[1] / part.w, rect[2] / part.w, rect[3] / part.h, rect[4] / part.h
    local width = length()
    if vertical then
        hand:SetTexCoord(r, t, l, t, r, b, l, b)
        frame:SetSize(cursor.HEIGHT, width)
        return
    end
    hand:SetTexCoord(l, r, t, b)
    frame:SetSize(width, cursor.HEIGHT)
end

local function follow()
    local nav = SmartNavigation
    local frame = state.frame
    local scale = nav:GetEffectiveScale() / frame:GetEffectiveScale()
    local menu = xiv.MenuView
    local gap = menu.POKE.reach * length() * (1 - menu.poke(GetTime()))
    local button = nav.currentButton
    frame:ClearAllPoints()
    if not state.vertical and xiv.ContextMenu.isRow(button) then
        local k = button:GetEffectiveScale() / frame:GetEffectiveScale()
        local left, bottom, _, height = button:GetRect()
        local x = (left + xiv.HudMenu.HAND_X) * k - gap
        local y = (bottom + height / 2) * k - cursor.HEIGHT * cursor.TIP_DROP
        frame:SetPoint("RIGHT", UIParent, "BOTTOMLEFT", x, y)
        return
    end

    local left, bottom, width, height = nav:GetRect()
    if state.vertical then
        local x = (left + width / 2) * scale + cursor.HEIGHT * cursor.TIP_DROP
        local y = (bottom + height) * scale + cursor.TIP_INSET - gap
        frame:SetPoint("TOP", UIParent, "BOTTOMLEFT", x, y)
        return
    end
    local x = (left + width) * scale - cursor.TIP_INSET - gap
    local y = (bottom + height / 2) * scale - cursor.HEIGHT * cursor.TIP_DROP
    frame:SetPoint("RIGHT", UIParent, "BOTTOMLEFT", x, y)
end

local function watchMouse(button)
    local menus = xiv.ContextMenu
    if not menus.isRow(button) then
        state.mouse = false
        return
    end

    local lit = menus.lit
    if lit ~= state.seenLit then
        state.seenLit = lit
        state.mouse = state.mouse or (lit ~= nil and lit ~= button)
    end
end

local function showing()
    local nav = SmartNavigation
    return wanted() and not state.mouse and nav:IsVisible() and nav:GetAlpha() > 0 and nav.currentButton ~= nil and nav:GetLeft() ~= nil
end

local function update()
    local nav = SmartNavigation
    watchMouse(nav.currentButton)
    if not showing() then
        state.frame:Hide()
        return
    end
    nav.Pointer.Icon.Cursor:SetAlpha(0)
    state.frame:SetAlpha(nav:GetAlpha())
    follow()
end

function cursor.paint()
    local arrow = SmartNavigation.Pointer.Icon.Cursor
    if not wanted() then
        arrow:SetAlpha(1)
        state.frame:Hide()
        return
    end
    arrow:SetAlpha(0)
    if showing() then
        state.frame:Show()
        update()
    end
end

local function tint()
    if SpellIsTargeting() then
        state.hand:SetVertexColor(GAMEPAD_SMARTNAV_TARGETING_CURSOR_COLOR:GetRGB())
        return
    end
    state.hand:SetVertexColor(1, 1, 1)
end

local function moved(nav)
    local button = nav.currentButton
    local frame = nav.activeInfo and nav.activeInfo.frame
    if button and state.lastButton and button ~= state.lastButton and frame == state.lastFrame and wanted() then
        xiv.Sounds.cursor()
    end
    state.lastButton = button
    state.lastFrame = frame
    state.mouse = false
    state.seenLit = xiv.ContextMenu.lit
    cursor.paint()
end

local function newHand(frame)
    local hand = frame:CreateTexture(nil, "OVERLAY")
    hand:SetTexture(xiv.MenuView.TEXTURES .. xiv.MenuView.PARTS.cursor.file)
    hand:SetAllPoints(frame)
    hand:SetSnapToPixelGrid(false)
    hand:SetTexelSnappingBias(0)
    return hand
end

function cursor.setup()
    local nav = SmartNavigation
    assert(nav, "the game's window cursor is missing")
    local frame = CreateFrame("Frame", "XIVForeverWindowCursor", UIParent)
    frame:SetFrameStrata("FULLSCREEN_DIALOG")
    frame:SetFrameLevel(9000)
    frame:EnableMouse(false)
    frame:Hide()
    local hand = newHand(frame)
    frame:SetScript("OnUpdate", update)
    state.frame = frame
    state.hand = hand
    shape(frame, hand, state.vertical)
    tint()
    cursor.paint()

    hooksecurefunc(nav, "SetCursorArtHorizontal", function()
        state.vertical = false
        shape(state.frame, state.hand, false)
    end)
    hooksecurefunc(nav, "SetCursorArtVerical", function()
        state.vertical = true
        shape(state.frame, state.hand, true)
    end)
    hooksecurefunc(nav, "SetOverrideIconAtlas", function()
        state.override = true
        cursor.paint()
    end)
    hooksecurefunc(nav, "ClearOverrideIconAtlas", function()
        state.override = false
        cursor.paint()
    end)
    hooksecurefunc(nav, "UpdateCursorColor", tint)
    hooksecurefunc(nav, "SelectButton", moved)
    hooksecurefunc(nav, "ShowCursor", cursor.paint)
    hooksecurefunc(nav, "HideCursor", cursor.paint)
    hooksecurefunc(nav, "ShowCursorAsActive", cursor.paint)
    nav:HookScript("OnShow", cursor.paint)
    nav:HookScript("OnHide", cursor.paint)
end

local function newPanel(stage)
    local P = cursor.PANEL
    local nav = SmartNavigation

    local root = CreateFrame("Frame", nil, stage)
    root:SetSize(P.left + P.w, cursor.HEIGHT)
    root:SetPoint("CENTER", stage, "CENTER")

    local button = CreateFrame("Button", nil, root, "UIPanelButtonNoTooltipTemplate")
    button:SetSize(P.w, P.h)
    button:SetPoint("RIGHT", root, "RIGHT")
    button:SetText(OKAY)
    button:EnableMouse(false)

    local pointer = CreateFrame("Frame", nil, root)
    pointer:SetFrameLevel(button:GetFrameLevel() + 1)
    pointer:SetPoint("RIGHT", button, "LEFT", nav.cursorOffsetX - cursor.TIP_INSET,
        nav.cursorOffsetY - cursor.HEIGHT * cursor.TIP_DROP)
    local hand = newHand(pointer)
    shape(pointer, hand, false)

    local atlas = C_Texture.GetAtlasInfo(cursor.ARROW)
    local arrow = pointer:CreateTexture(nil, "OVERLAY")
    arrow:SetAtlas(cursor.ARROW)
    arrow:SetSize(atlas.width * cursor.ARROW_SCALE, atlas.height * cursor.ARROW_SCALE)
    arrow:SetVertexColor(GAMEPAD_SMARTNAV_CURSOR_COLOR:GetRGBA())
    arrow:SetPoint("LEFT", button, "LEFT", nav.cursorOffsetX - nav:GetWidth(), nav.cursorOffsetY)

    return { root = root, button = button, pointer = pointer, hand = hand, arrow = arrow }
end

function cursor.sample(stage)
    local panel = cursor.panel
    if not panel then
        panel = newPanel(stage)
        cursor.panel = panel
    end

    local ours = xiv.setting("windowCursor") == "ffxiv"
    panel.hand:SetShown(ours)
    panel.arrow:SetShown(not ours)

    local P = cursor.PANEL
    local unit = state.frame:GetEffectiveScale() / stage:GetEffectiveScale()
    local room = math.min((stage:GetWidth() - 2 * P.pad) / ((P.left + P.w) * unit),
        (stage:GetHeight() - 2 * P.pad) / (cursor.HEIGHT * unit))
    local zoom = room
    if room >= 1 then
        zoom = math.min(P.zoom, math.floor(room))
    end

    local root = panel.root
    root:SetScale(zoom * unit)
    return root, zoom
end

xiv.on("PLAYER_LOGIN", function()
    cursor.setup()
end)
