local _, xiv = ...

local tr = xiv.text

local progress = {}
xiv.QuestProgress = progress

local function rgb(r, g, b)
    return { r / 255, g / 255, b / 255 }
end

progress.FONT = xiv.wordFont("AxisRegular.ttf")
progress.SIZE = 14.5
progress.ASCENT = 0.88
progress.PALETTE = { core = rgb(165, 241, 252), edge = rgb(173, 199, 255), band = rgb(17, 86, 128) }
progress.BAND_SHADE = 0.45
progress.RINGS = { { key = "edge", r = 0.86, a = 0.35 } }
progress.BAND = { rise = 0.391, solid = 0.17, fade = 0.588, pad = 0.095, ramp = 0.521 }
progress.BAND_ART = { w = 64, h = 32, cap = 16 }
progress.BAND_FILE = xiv.MEDIA .. "Textures\\ProgressBand"
progress.DELAY = 0.25
progress.FADE_IN = 0.2
progress.FADE_OUT = 0.1
progress.SLIDE = 0.1
progress.STACK = 3
progress.PITCH = 1.79
progress.TYPES = { "QUEST_ADD_KILL_SII", "QUEST_ADD_ITEM_SII", "QUEST_ADD_FOUND_SII", "QUEST_ADD_PLAYER_KILL_SII",
    "QUEST_OBJECTIVE_COMPLETE_S", "QUEST_UNKNOWN_COMPLETE", "QUEST_COMPLETE_S" }
progress.FINISHED = "QUEST_COMPLETE_S"
progress.DAYLIGHT = "progress"
progress.LOGIN_DELAY = 1
progress.SAMPLES = { tr("Kobold Vermin slain: 4/10"), tr("Gold Dust: 2/10"), tr("Kobold Camp Cleanup completed.") }
progress.PANEL = { pad = 16, zoom = 2 }

progress.ids = {}
progress.mine = {}
progress.finished = nil
progress.written = {}
progress.lines = {}
progress.order = {}
progress.palette = { core = { 1, 1, 1 }, edge = { 1, 1, 1 }, band = { 1, 1, 1 } }
progress.panel = nil

local A = xiv.Appearance
local G = xiv.GlowText

local frame = CreateFrame("Frame", "XIVForeverQuestProgress", UIParent)
frame:SetFrameStrata("MEDIUM")
frame:EnableMouse(false)
frame:SetSize(1, 1)
frame:Hide()
progress.frame = frame

for _, name in ipairs(progress.TYPES) do
    local id = rawget(_G, "LE_GAME_ERR_" .. name)
    if type(id) == "number" then
        progress.ids[#progress.ids + 1] = id
        progress.mine[id] = true
        if name == progress.FINISHED then
            progress.finished = id
        end
    end
end

local function paletteOf()
    local picked = xiv.setting("progressColor")
    if picked == A.XIV then
        return progress.PALETTE
    end
    local palette = progress.palette
    local r, g, b = A.soften(A.color(picked))
    palette.core[1], palette.core[2], palette.core[3] = r, g, b
    palette.edge[1], palette.edge[2], palette.edge[3] = r, g, b
    local k = progress.BAND_SHADE
    palette.band[1], palette.band[2], palette.band[3] = r * k, g * k, b * k
    return palette
end

local function newBand(parent)
    local cap = progress.BAND_ART.cap / progress.BAND_ART.w
    local band = {}
    for i, cut in ipairs({ { 0, cap }, { cap, 1 - cap }, { 1 - cap, 1 } }) do
        local piece = parent:CreateTexture(nil, "BACKGROUND")
        piece:SetTexture(progress.BAND_FILE)
        piece:SetTexCoord(cut[1], cut[2], 0, 1)
        band[i] = piece
    end
    return band
end

local function paint(line, palette, alpha, band)
    G.paint(line.text, palette, alpha)
    local c = palette.band
    local a = A.glowAlpha(band)
    for _, piece in ipairs(line.band) do
        piece:SetVertexColor(c[1], c[2], c[3], a)
    end
end

local function showLine(line, on)
    G.show(line.text, on)
    for _, piece in ipairs(line.band) do
        piece:SetShown(on)
    end
end

local function newLine(parent)
    local text = G.new(parent, progress.FONT, progress.SIZE, progress.RINGS, A.TEXT)
    G.justify(text, "LEFT", "TOP")
    local line = { text = text, band = newBand(parent), shownAt = nil, slot = 0, fromY = 0, movedAt = -math.huge }
    paint(line, paletteOf(), 1, 1)
    showLine(line, false)
    return line
end

local function lineAt(i)
    local line = progress.lines[i]
    if not line then
        line = newLine(frame)
        progress.lines[i] = line
    end
    return line
end

local function claim(on)
    local list = BLACK_LISTED_MESSAGE_TYPES
    for _, id in ipairs(progress.ids) do
        if on and not list[id] then
            list[id] = true
            progress.written[id] = true
        elseif not on and progress.written[id] then
            list[id] = nil
            progress.written[id] = nil
        end
    end
end

function progress.shows()
    return xiv.setting("questProgress")
end

local function bandWidth(width, size)
    return width + 2 * (progress.BAND.pad + progress.BAND.ramp) * size
end

local function bandHeight(size)
    return 2 * (progress.BAND.solid + progress.BAND.fade) * size
end

local function snapped(origin, offset, pixel)
    return math.floor((origin + offset) / pixel + 0.5) * pixel - origin
end

local function place(line, parent, base, size)
    local B = progress.BAND
    local fs = line.text.fs
    local pixel = 1 / xiv.Layout.pixels(parent)
    local x, y = parent:GetCenter()
    fs:ClearAllPoints()
    fs:SetPoint("TOPLEFT", parent, "CENTER", snapped(x, -fs:GetStringWidth() / 2, pixel),
        snapped(y, base + progress.ASCENT * size, pixel))

    local height = bandHeight(size)
    local left, middle, right = line.band[1], line.band[2], line.band[3]
    middle:ClearAllPoints()
    middle:SetPoint("CENTER", parent, "CENTER", 0, base + B.rise * size)
    middle:SetSize(fs:GetStringWidth() + 2 * B.pad * size, height)
    left:ClearAllPoints()
    left:SetPoint("RIGHT", middle, "LEFT")
    left:SetSize(B.ramp * size, height)
    right:ClearAllPoints()
    right:SetPoint("LEFT", middle, "RIGHT")
    right:SetSize(B.ramp * size, height)
end

local function slotBase(slot, size)
    return -(progress.BAND.rise + slot * progress.PITCH) * size
end

function progress.layout()
    local k = xiv.setting("progressScale") / 100
    frame:SetScale(k)
    xiv.Layout.anchor(frame, "progress", k)

    local size = A.scaled(progress.SIZE)
    local pixel = 1 / xiv.Layout.pixels(frame)
    local widest = 0
    for _, line in ipairs(progress.lines) do
        G.snap(line.text, pixel)
        if line.shownAt then
            widest = math.max(widest, line.text.fs:GetStringWidth())
        end
    end
    frame:SetSize(bandWidth(widest, size), bandHeight(size))
end

local function textAlpha(age, leaving)
    if age < progress.DELAY then
        return 0
    end
    if age < progress.DELAY + progress.FADE_IN then
        return (age - progress.DELAY) / progress.FADE_IN
    end
    if age < leaving then
        return 1
    end
    return 1 - (age - leaving) / progress.FADE_OUT
end

local function bandAlpha(age, leaving)
    if age < leaving then
        return 1
    end
    return 1 - (age - leaving) / progress.FADE_OUT
end

local function baseAt(line, now, size)
    local target = slotBase(line.slot, size)
    local t = (now - line.movedAt) / progress.SLIDE
    if t >= 1 then
        return target
    end
    return line.fromY + (target - line.fromY) * t
end

local function drop(index)
    local order = progress.order
    local line = progress.lines[order[index]]
    showLine(line, false)
    line.shownAt = nil
    table.remove(order, index)
end

local function step()
    local now = GetTime()
    local leaving = progress.DELAY + progress.FADE_IN + xiv.setting("progressHold")
    local life = leaving + progress.FADE_OUT
    local order = progress.order
    local i = 1
    while i <= #order do
        if now - progress.lines[order[i]].shownAt >= life then
            drop(i)
        else
            i = i + 1
        end
    end
    if #order == 0 then
        frame:SetScript("OnUpdate", nil)
        frame:Hide()
        return
    end

    local palette = paletteOf()
    local size = A.scaled(progress.SIZE)
    local slot = 0
    for _, index in ipairs(order) do
        local line = progress.lines[index]
        local age = now - line.shownAt
        if age < leaving then
            if line.slot ~= slot then
                line.fromY = baseAt(line, now, size)
                line.movedAt = now
                line.slot = slot
            end
            slot = slot + 1
        end
        paint(line, palette, textAlpha(age, leaving), bandAlpha(age, leaving))
        place(line, frame, baseAt(line, now, size), size)
    end
end

local function freeLine()
    for i = 1, progress.STACK do
        if not lineAt(i).shownAt then
            return i
        end
    end
    assert(false, "a free line after making room")
end

local function settled(now)
    local leaving = progress.DELAY + progress.FADE_IN + xiv.setting("progressHold")
    local count = 0
    for _, index in ipairs(progress.order) do
        if now - progress.lines[index].shownAt < leaving then
            count = count + 1
        end
    end
    return count
end

function progress.show(text)
    local order = progress.order
    if xiv.setting("progressStack") == "replace" then
        while #order > 0 do
            drop(1)
        end
    elseif #order == progress.STACK then
        drop(1)
    end
    local now = GetTime()
    local index = freeLine()
    local line = progress.lines[index]
    G.set(line.text, text)
    showLine(line, true)
    line.shownAt = now
    line.slot = settled(now)
    line.movedAt = -math.huge
    order[#order + 1] = index
    progress.layout()
    frame:Show()
    frame:SetScript("OnUpdate", step)
    step()
end

local function playSound(id)
    if not xiv.setting("progressSound") then
        return
    end
    local _, kit, voice = GetGameMessageInfo(id)
    if voice then
        C_Sound.PlayVocalErrorSound(voice)
    elseif kit then
        PlaySound(kit)
    end
end

local function wanted(id)
    if not progress.mine[id] then
        return false
    end
    return id ~= progress.finished or xiv.setting("progressKinds") == "all"
end

local function onInfo(_, id, text)
    if not progress.shows() or not progress.mine[id] or UIErrorsFrame:GetMessagesSuppressed() then
        return
    end
    if not wanted(id) then
        return
    end
    playSound(id)
    progress.show(text)
end

local function hideAll()
    while #progress.order > 0 do
        drop(1)
    end
    frame:SetScript("OnUpdate", nil)
    frame:Hide()
end

function progress.refresh()
    local on = progress.shows()
    xiv.holdDaylight("Quests", progress.DAYLIGHT, false, on)
    claim(on)
    if not on then
        hideAll()
    end
end

function progress.changed()
    xiv.forgetYield("Quests", progress.DAYLIGHT)
    progress.refresh()
end

function progress.preview()
    if not progress.shows() then
        return
    end
    local count = xiv.setting("progressStack") == "replace" and 1 or #progress.SAMPLES
    for i = 1, count do
        progress.show(progress.SAMPLES[i])
    end
end

local function newPanel(stage)
    local root = CreateFrame("Frame", nil, stage)
    root:SetSize(1, 1)
    root:SetPoint("CENTER", stage, "CENTER")
    local panel = { root = root, lines = {} }
    for i = 1, #progress.SAMPLES do
        panel.lines[i] = newLine(root)
        G.set(panel.lines[i].text, progress.SAMPLES[i])
    end
    return panel
end

function progress.sample(stage)
    if not progress.shows() then
        return nil
    end
    local panel = progress.panel
    if not panel then
        panel = newPanel(stage)
        progress.panel = panel
    end

    local count = xiv.setting("progressStack") == "replace" and 1 or #progress.SAMPLES
    local palette = paletteOf()
    local widest = 0
    for i, line in ipairs(panel.lines) do
        paint(line, palette, 1, 1)
        showLine(line, i <= count)
        if i <= count then
            widest = math.max(widest, line.text.fs:GetStringWidth())
        end
    end

    local P = progress.PANEL
    local size = A.scaled(progress.SIZE)
    local width = bandWidth(widest, size)
    local height = bandHeight(size) + (count - 1) * progress.PITCH * size
    local unit = frame:GetEffectiveScale() / stage:GetEffectiveScale()
    local room = math.min((stage:GetWidth() - 2 * P.pad) / (width * unit),
        (stage:GetHeight() - 2 * P.pad) / (height * unit))
    local zoom = room
    if room >= 1 then
        zoom = math.min(P.zoom, math.floor(room))
    end

    local root = panel.root
    root:SetSize(width, height)
    root:SetScale(zoom * unit)
    local pixel = 1 / xiv.Layout.pixels(root)
    local top = height / 2 - bandHeight(size) / 2
    for i = 1, count do
        G.snap(panel.lines[i].text, pixel)
        place(panel.lines[i], root, top + slotBase(i - 1, size), size)
    end
    return root, zoom
end

xiv.onLoad(function()
    progress.layout()
    progress.refresh()
end)

xiv.Layout.add("progress", frame)

xiv.on("UI_INFO_MESSAGE", onInfo)

xiv.on("PLAYER_LOGIN", function()
    C_Timer.After(progress.LOGIN_DELAY, progress.refresh)
end)

xiv.on("UI_SCALE_CHANGED", progress.layout)
xiv.on("DISPLAY_SIZE_CHANGED", progress.layout)
