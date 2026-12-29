local _, xiv = ...

local tr = xiv.text

local ask = {}
xiv.Ask = ask

ask.BOX = { width = 400, side = 28, top = 22, bottom = 22, size = 14, leading = 0.28, level = 60 }
ask.TEXT = { 1, 1, 1 }
ask.NOTE = { size = 12, box = 16, gap = 6, height = 20, above = 14, color = { 0.8, 0.8, 0.8 }, lit = 0.35 }
ask.BUTTON = { width = 140, gap = 32, above = 24 }

ask.box = nil

local W, G = xiv.Window, xiv.GameWindow
local cover = nil
local box = nil
local now = nil

local function padStyle()
    return InputUtil.IsGamepadUIEnabled() and not InCombatLockdown()
end

local function finish(answer)
    local asked, ticked = now, box.note.ticked
    cover:Hide()
    if asked.back and padStyle() then
        SmartNavigation:SetTargetButtonForFrame(asked.owner, asked.back)
    end
    if answer then
        asked.yes(ticked)
    end
end

local function tick(on)
    box.note.ticked = on
    box.note.mark:SetShown(on)
end

local function newNote()
    local N, draw, part = ask.NOTE, xiv.MenuView.draw, xiv.MenuView.PARTS.check
    local button = CreateFrame("Button", nil, box.frame)
    local note = { button = button, mark = nil, label = W.label(button, "LEFT"), ticked = false }
    local field, lit = draw.image(button, "ARTWORK", part, part.box), draw.image(button, "HIGHLIGHT", part, part.box)
    note.mark = draw.image(button, "OVERLAY", part, part.on)
    lit:SetBlendMode("ADD")
    lit:SetAlpha(N.lit)
    for _, art in ipairs({ field, lit, note.mark }) do
        art:SetSize(N.box, N.box)
        art:SetPoint("LEFT", button, "LEFT", 0, 0)
    end

    W.font(note.label, N.size)
    note.label:SetTextColor(N.color[1], N.color[2], N.color[3])
    note.label:SetPoint("LEFT", button, "LEFT", N.box + N.gap, 0)
    button:SetScript("OnClick", function()
        tick(not note.ticked)
        PlaySound(note.ticked and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON or SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF)
    end)
    return note
end

local function newButton(text, answer)
    local button = CreateFrame("Button", nil, box.frame)
    button:SetNormalFontObject("GameFontNormal")
    button:SetText(text)
    local skin = G.dressButton(button)
    button:SetScript("OnClick", function()
        finish(answer)
    end)
    return skin
end

local function linkCursor()
    local D = SMART_NAV_INPUT_DIRECTION
    local note, yes, no = box.note.button, box.yes.button, box.no.button
    local up = now.note and note or true
    for _, link in ipairs({
        { note, D.UP, true }, { note, D.DOWN, yes }, { note, D.LEFT, true }, { note, D.RIGHT, true },
        { yes, D.UP, up }, { yes, D.DOWN, true }, { yes, D.LEFT, true }, { yes, D.RIGHT, no },
        { no, D.UP, up }, { no, D.DOWN, true }, { no, D.LEFT, yes }, { no, D.RIGHT, true },
    }) do
        G.steerCursor(link[1], link[2], link[3])
    end
end

local function build()
    local B = ask.BOX
    cover = CreateFrame("Frame")
    cover:EnableMouse(true)
    cover:EnableMouseWheel(true)
    cover:Hide()
    cover:SetScript("OnHide", function()
        now = nil
        cover:Hide()
    end)

    local frame = CreateFrame("Frame", nil, cover)
    frame:EnableMouse(true)
    ask.box = { frame = frame, skin = G.dressPanel(frame, frame, {}), text = nil, note = nil, yes = nil, no = nil }
    box = ask.box
    box.text = W.label(box.skin.face, "CENTER")
    box.text:SetWordWrap(true)
    W.font(box.text, B.size)
    box.text:SetTextColor(ask.TEXT[1], ask.TEXT[2], ask.TEXT[3])
    box.text:SetWidth(B.width - 2 * B.side)
    box.text:SetPoint("TOP", box.skin.face, "TOP", 0, -B.top)
    box.note = newNote()
    box.yes = newButton(tr("Yes"), true)
    box.no = newButton(tr("No"), false)
end

local function write(text)
    local label = box.text
    label:SetSpacing(0)
    label:SetText(text)
    if label:GetNumLines() > 1 then
        label:SetSpacing(math.floor(ask.BOX.size * ask.BOX.leading + 0.5))
    end
end

local function arrange()
    local B, N, K = ask.BOX, ask.NOTE, ask.BUTTON
    cover:SetParent(now.face)
    cover:SetAllPoints(now.face)
    cover:SetFrameLevel(now.face:GetFrameLevel() + B.level)
    box.frame:SetFrameLevel(cover:GetFrameLevel() + 1)
    cover:Show()

    local y = B.top + box.text:GetStringHeight()
    box.note.button:SetShown(now.note ~= nil)
    if now.note then
        box.note.button:SetSize(N.box + N.gap + box.note.label:GetStringWidth(), N.height)
        box.note.button:ClearAllPoints()
        box.note.button:SetPoint("TOP", box.frame, "TOP", 0, -(y + N.above))
        y = y + N.above + N.height
    end

    y = y + K.above
    for index, skin in ipairs({ box.yes, box.no }) do
        G.layoutButton(skin, K.width)
        skin.button:ClearAllPoints()
        skin.button:SetPoint("TOP", box.frame, "TOP", (index - 1.5) * (K.width + K.gap), -y)
    end

    box.frame:ClearAllPoints()
    box.frame:SetPoint("CENTER", now.face, "CENTER")
    G.layoutPanel(box.skin, B.width, y + G.BUTTON.h + B.bottom)
    xiv.Layout.align(box.frame, "LEFT")
end

function ask.shown()
    return now ~= nil
end

function ask.open(question)
    if not cover then
        build()
    end
    now = question
    write(question.text)
    box.note.label:SetText(question.note or "")
    tick(false)
    arrange()
    if padStyle() then
        linkCursor()
        SmartNavigation:RefreshButtonGroups(question.owner)
        SmartNavigation:SetTargetButtonForFrame(question.owner, box.yes.button)
    end
end

function ask.cancel()
    if now then
        finish(false)
    end
end
