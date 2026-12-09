local _, xiv = ...

local progress = {}
xiv.QuestProgress = progress

local function rgb(r, g, b)
    return { r / 255, g / 255, b / 255 }
end

progress.FONT = xiv.MEDIA .. "Fonts\\AxisRegular.ttf"
progress.SIZE = 16.1
progress.PALETTE = { core = rgb(160, 215, 255), glow = rgb(15, 60, 110) }
progress.RINGS = { { key = "glow", r = 1.2, a = 0.55 }, { key = "glow", r = 2.6, a = 0.5 } }
progress.FADE_IN = 0.1
progress.HOLD = 3.4
progress.FADE_OUT = 0.1
progress.TYPES = { "QUEST_ADD_KILL_SII", "QUEST_ADD_ITEM_SII", "QUEST_ADD_FOUND_SII", "QUEST_ADD_PLAYER_KILL_SII",
    "QUEST_OBJECTIVE_COMPLETE_S", "QUEST_UNKNOWN_COMPLETE", "QUEST_COMPLETE_S" }
progress.DAYLIGHT = "progress"
progress.LOGIN_DELAY = 1
progress.SAMPLE = "Kobold Vermin slain: 4/10"
progress.PANEL = { pad = 16, zoom = 2 }

progress.ids = {}
progress.mine = {}
progress.written = {}
progress.shownAt = nil
progress.panel = nil

local A = xiv.Appearance
local G = xiv.GlowText

local frame = CreateFrame("Frame", "XIVForeverQuestProgress", UIParent)
frame:SetFrameStrata("MEDIUM")
frame:EnableMouse(false)
frame:SetSize(1, 1)
frame:Hide()
progress.frame = frame

local function newLine(parent)
    local line = G.new(parent, progress.FONT, progress.SIZE, progress.RINGS, A.TEXT)
    line.fs:SetPoint("CENTER", parent, "CENTER", 0, 0)
    G.paint(line, progress.PALETTE)
    return line
end

progress.line = newLine(frame)

for _, name in ipairs(progress.TYPES) do
    local id = rawget(_G, "LE_GAME_ERR_" .. name)
    if type(id) == "number" then
        progress.ids[#progress.ids + 1] = id
        progress.mine[id] = true
    end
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

local function fit()
    local width = math.max(1, progress.line.fs:GetStringWidth())
    frame:SetSize(width, A.scaled(progress.SIZE))
end

function progress.layout()
    xiv.Layout.place(frame, "progress")
    fit()
end

local function alphaAt(now)
    local t = now - progress.shownAt
    if t < progress.FADE_IN then
        return t / progress.FADE_IN
    end
    t = t - progress.FADE_IN - progress.HOLD
    if t < 0 then
        return 1
    end
    return 1 - t / progress.FADE_OUT
end

local function step()
    local alpha = alphaAt(GetTime())
    if alpha <= 0 then
        progress.shownAt = nil
        frame:SetScript("OnUpdate", nil)
        frame:Hide()
        return
    end
    frame:SetAlpha(alpha)
end

function progress.show(text)
    G.set(progress.line, text)
    progress.layout()
    progress.shownAt = GetTime()
    frame:SetAlpha(0)
    frame:Show()
    frame:SetScript("OnUpdate", step)
end

local function playSound(id)
    local _, kit, voice = GetGameMessageInfo(id)
    if voice then
        C_Sound.PlayVocalErrorSound(voice)
    elseif kit then
        PlaySound(kit)
    end
end

local function onInfo(_, id, text)
    if not progress.mine[id] or not progress.shows() or UIErrorsFrame:GetMessagesSuppressed() then
        return
    end
    playSound(id)
    progress.show(text)
end

function progress.refresh()
    local on = progress.shows()
    xiv.holdDaylight("Quests", progress.DAYLIGHT, false, on)
    claim(on)
    if not on then
        progress.shownAt = nil
        frame:SetScript("OnUpdate", nil)
        frame:Hide()
    end
end

function progress.changed()
    xiv.forgetYield("Quests", progress.DAYLIGHT)
    progress.refresh()
end

function progress.preview()
    if progress.shows() then
        progress.show(progress.SAMPLE)
    end
end

local function newPanel(stage)
    local root = CreateFrame("Frame", nil, stage)
    root:SetSize(1, 1)
    return { root = root, line = newLine(root) }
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
    G.set(panel.line, progress.SAMPLE)

    local P = progress.PANEL
    local width = math.max(1, panel.line.fs:GetStringWidth())
    local height = A.scaled(progress.SIZE)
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
