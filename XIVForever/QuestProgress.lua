local _, xiv = ...

local progress = {}
xiv.QuestProgress = progress

local function rgb(r, g, b)
    return { r / 255, g / 255, b / 255 }
end

progress.FONT = xiv.MEDIA .. "Fonts\\AxisRegular.ttf"
progress.SIZE = 16.1
progress.PALETTE = { core = rgb(160, 215, 255), glow = rgb(15, 60, 110) }
progress.GLOW_SHADE = 0.3
progress.RINGS = { { key = "glow", r = 1.2, a = 0.55 }, { key = "glow", r = 2.6, a = 0.5 } }
progress.FADE_IN = 0.1
progress.FADE_OUT = 0.1
progress.STACK = 3
progress.PITCH = 1.5
progress.TYPES = { "QUEST_ADD_KILL_SII", "QUEST_ADD_ITEM_SII", "QUEST_ADD_FOUND_SII", "QUEST_ADD_PLAYER_KILL_SII",
    "QUEST_OBJECTIVE_COMPLETE_S", "QUEST_UNKNOWN_COMPLETE", "QUEST_COMPLETE_S" }
progress.FINISHED = "QUEST_COMPLETE_S"
progress.DAYLIGHT = "progress"
progress.LOGIN_DELAY = 1
progress.SAMPLES = { "Kobold Vermin slain: 4/10", "Gold Dust: 2/10", "Kobold Camp Cleanup completed." }
progress.PANEL = { pad = 16, zoom = 2 }

progress.ids = {}
progress.mine = {}
progress.finished = nil
progress.written = {}
progress.lines = {}
progress.order = {}
progress.palette = { core = { 1, 1, 1 }, glow = { 1, 1, 1 } }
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
    local k = progress.GLOW_SHADE
    palette.glow[1], palette.glow[2], palette.glow[3] = r * k, g * k, b * k
    return palette
end

local function newLine(parent)
    local line = G.new(parent, progress.FONT, progress.SIZE, progress.RINGS, A.TEXT)
    G.paint(line, paletteOf())
    return { text = line, shownAt = nil }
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

local function stack(lines, order, count, parent, point, base)
    local pitch = A.scaled(progress.SIZE) * progress.PITCH
    for i = 1, count do
        local fs = lines[order[i]].text.fs
        fs:ClearAllPoints()
        fs:SetPoint("CENTER", parent, point, 0, base + (count - i) * pitch)
    end
end

function progress.layout()
    xiv.Layout.place(frame, "progress")
    local widest = 1
    for _, line in ipairs(progress.lines) do
        if line.shownAt then
            widest = math.max(widest, line.text.fs:GetStringWidth())
        end
    end
    frame:SetSize(widest, A.scaled(progress.SIZE))
end

local function alphaAt(line, now)
    local t = now - line.shownAt
    if t < progress.FADE_IN then
        return t / progress.FADE_IN
    end
    t = t - progress.FADE_IN - xiv.setting("progressHold")
    if t < 0 then
        return 1
    end
    return 1 - t / progress.FADE_OUT
end

local function drop(index)
    local order = progress.order
    G.show(progress.lines[order[index]].text, false)
    progress.lines[order[index]].shownAt = nil
    table.remove(order, index)
end

local function step()
    local now = GetTime()
    local order = progress.order
    local i = 1
    while i <= #order do
        local line = progress.lines[order[i]]
        local alpha = alphaAt(line, now)
        if alpha <= 0 then
            drop(i)
        else
            G.paint(line.text, paletteOf(), alpha)
            i = i + 1
        end
    end
    if #order == 0 then
        frame:SetScript("OnUpdate", nil)
        frame:Hide()
        return
    end
    stack(progress.lines, order, #order, frame, "CENTER", 0)
end

local function freeLine()
    for i = 1, progress.STACK do
        local line = lineAt(i)
        if not line.shownAt then
            return i
        end
    end
    return progress.order[1]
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
    local index = freeLine()
    local line = progress.lines[index]
    G.set(line.text, text)
    G.paint(line.text, paletteOf(), 0)
    G.show(line.text, true)
    line.shownAt = GetTime()
    order[#order + 1] = index
    progress.layout()
    stack(progress.lines, order, #order, frame, "CENTER", 0)
    frame:Show()
    frame:SetScript("OnUpdate", step)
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
    local panel = { root = root, lines = {}, order = {} }
    for i = 1, #progress.SAMPLES do
        panel.lines[i] = newLine(root)
        panel.order[i] = i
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
    local widest = 1
    for i, line in ipairs(panel.lines) do
        G.paint(line.text, paletteOf())
        G.show(line.text, i <= count)
        widest = math.max(widest, line.text.fs:GetStringWidth())
    end
    local P = progress.PANEL
    local size = A.scaled(progress.SIZE)
    stack(panel.lines, panel.order, count, panel.root, "BOTTOM", size / 2)
    local height = size + (count - 1) * size * progress.PITCH
    local unit = frame:GetEffectiveScale() / stage:GetEffectiveScale()
    local room = math.min((stage:GetWidth() - 2 * P.pad) / (widest * unit),
        (stage:GetHeight() - 2 * P.pad) / (height * unit))
    local zoom = room
    if room >= 1 then
        zoom = math.min(P.zoom, math.floor(room))
    end

    local root = panel.root
    root:SetSize(widest, height)
    root:SetScale(zoom * unit)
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
