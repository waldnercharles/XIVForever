local _, xiv = ...

local tr = xiv.text

local countdown = {}
xiv.Countdown = countdown

countdown.ATLAS = xiv.MEDIA .. "Textures\\Countdown"
countdown.ATLAS_WIDTH = 1024
countdown.ATLAS_HEIGHT = 512
countdown.ART = {
    { 0, 0, 180, 240, 0.75 },
    { 181, 0, 180, 240, 0.75 },
    { 362, 0, 180, 240, 0.75 },
    { 543, 0, 180, 240, 0.75 },
    { 724, 0, 180, 240, 0.75 },
}
countdown.START = { 0, 242, 1020, 160, 0.6 }
countdown.SCREEN = 1080
countdown.HIGH_RES = 2
countdown.BIG = 5
countdown.DIGIT_SCALE = 1.76
countdown.DIGIT_SETTLE = 0.4
countdown.START_SCALE = 1.5
countdown.START_SETTLE = 0.3
countdown.START_HOLD = 2
countdown.START_FADE = 0.3
countdown.MARKS = { [20] = true, [15] = true, [10] = true, [5] = true }
countdown.MESSAGE = tr("Battle commencing in %d seconds!")
countdown.MESSAGE_HOLD = 3
countdown.MESSAGE_FADE = 0.3
countdown.MESSAGE_DROP = 0.1
countdown.MESSAGE_SIZE = 0.022
countdown.MESSAGE_PAD = 0.6
countdown.MESSAGE_FONT = xiv.wordFont("AxisMedium.ttf")
countdown.SAMPLE = 6
countdown.PANEL = { pad = 16, zoom = 1, digit = 5, slack = 1.03 }
countdown.DAYLIGHT = "pull.enabled"

countdown.endTime = nil
countdown.digit = nil
countdown.marked = nil
countdown.startAt = nil
countdown.popAt = 0
countdown.popFrom = 1
countdown.popTime = 1
countdown.messageAt = nil
countdown.starter = nil
countdown.hiding = false
countdown.veiled = nil

local function dress(view)
    local inner = CreateFrame("Frame", nil, view.holder)
    inner:SetPoint("CENTER", view.holder, "CENTER")
    inner:SetSize(1, 1)
    view.inner = inner

    local art = inner:CreateTexture(nil, "ARTWORK")
    art:SetAllPoints(inner)
    art:SetTexture(countdown.ATLAS)
    view.art = art

    local box = CreateFrame("Frame", nil, view.holder)
    box:EnableMouse(false)
    box:Hide()
    view.box = box

    local backing = box:CreateTexture(nil, "BACKGROUND")
    backing:SetAllPoints(box)
    backing:SetColorTexture(0, 0, 0, 0.55)

    local message = box:CreateFontString(nil, "OVERLAY")
    message:SetPoint("CENTER", box, "CENTER")
    message:SetTextColor(1, 0.93, 0.76, 1)
    message:SetShadowColor(0, 0, 0, 0.9)
    message:SetShadowOffset(1, -1)
    view.message = message
end

local holder = CreateFrame("Frame", "XIVForeverCountdown", UIParent)
holder:SetSize(1, 1)
holder:SetFrameStrata("HIGH")
holder:EnableMouse(false)
holder:Hide()
countdown.holder = holder

dress(countdown)
local inner = countdown.inner
local art = countdown.art
local box = countdown.box

function countdown.mode()
    return xiv.setting("countdown")
end

local function rival()
    if xiv.daylightHeld("UnitFrames", countdown.DAYLIGHT) then
        return false
    end
    return xiv.daylightSetting("UnitFrames", countdown.DAYLIGHT) == true
end

function countdown.shows()
    return countdown.mode() == "ffxiv" and not rival()
end

function countdown.hidesGame()
    return countdown.mode() ~= "game" and not rival()
end

function countdown.note()
    if rival() then
        return tr("DaylightUI shows its own pull timer, so this one steps aside. Change a setting here to take over again, or turn DaylightUI's off in DaylightUI > Unit Frames > Pull timer.")
    end
    if xiv.daylightHeld("UnitFrames", countdown.DAYLIGHT) then
        return tr("DaylightUI's pull timer is hidden while this isn't set to Default. Your DaylightUI settings stay as they are.")
    end
    return nil
end

local function scale()
    return countdown.SCREEN * xiv.setting("countdownSize") / 100
end

local function setPart(view, part, span)
    local k = span / countdown.SCREEN / (countdown.HIGH_RES * part[5])
    view.inner:SetSize(part[3] * k, part[4] * k)
    view.art:SetTexCoord(part[1] / countdown.ATLAS_WIDTH, (part[1] + part[3]) / countdown.ATLAS_WIDTH,
        part[2] / countdown.ATLAS_HEIGHT, (part[2] + part[4]) / countdown.ATLAS_HEIGHT)
end

local function place(part)
    setPart(countdown, part, scale())
    holder:ClearAllPoints()
    holder:SetPoint("CENTER", UIParent, "TOP", 0, -UIParent:GetHeight() * xiv.setting("countdownY") / 100)
end

local function pop(from, settle)
    countdown.popAt = GetTime()
    countdown.popFrom = from
    countdown.popTime = settle
    inner:SetScale(from)
    inner:SetAlpha(1)
    art:Show()
end

local function setMessage(view, text, span)
    local size = span * countdown.MESSAGE_SIZE
    local font = countdown.MESSAGE_FONT
    if not xiv.loadFont(font) then
        font = STANDARD_TEXT_FONT
    end
    view.message:SetFont(font, size, "")
    view.message:SetText(text)

    local top = -span * countdown.MESSAGE_DROP
    local height = view.message:GetStringHeight() + size * 2 * countdown.MESSAGE_PAD
    view.box:SetSize(view.message:GetStringWidth() + size * 4 * countdown.MESSAGE_PAD, height)
    view.box:ClearAllPoints()
    view.box:SetPoint("TOP", view.holder, "CENTER", 0, top)
    return top - height
end

local function say(seconds)
    if not xiv.setting("countdownMessages") then
        return
    end
    local text = string.format(countdown.MESSAGE, seconds)
    if countdown.starter then
        text = text .. " (" .. countdown.starter .. ")"
        countdown.starter = nil
    end
    setMessage(countdown, text, scale())
    box:SetAlpha(1)
    box:Show()
    countdown.messageAt = GetTime()
end

local function stop()
    countdown.endTime = nil
    countdown.digit = nil
    countdown.marked = nil
    countdown.startAt = nil
    countdown.messageAt = nil
    countdown.starter = nil
    holder:SetScript("OnUpdate", nil)
    holder:Hide()
    box:Hide()
end

local function settlePop(now)
    local p = math.min(1, (now - countdown.popAt) / countdown.popTime)
    inner:SetScale(countdown.popFrom + (1 - countdown.popFrom) * p)
end

local function fadeMessage(now)
    if not countdown.messageAt then
        return
    end
    local age = now - countdown.messageAt
    if age >= countdown.MESSAGE_HOLD + countdown.MESSAGE_FADE then
        countdown.messageAt = nil
        box:Hide()
        return
    end
    box:SetAlpha(math.min(1, (countdown.MESSAGE_HOLD + countdown.MESSAGE_FADE - age) / countdown.MESSAGE_FADE))
end

local function step()
    local now = GetTime()
    fadeMessage(now)
    local left = countdown.endTime - now
    if left > 0 then
        local digit = math.ceil(left)
        if countdown.MARKS[digit] and digit ~= countdown.marked then
            countdown.marked = digit
            say(digit)
        end
        if digit <= countdown.BIG and digit ~= countdown.digit then
            countdown.digit = digit
            xiv.Sounds.tick()
            place(countdown.ART[digit])
            pop(countdown.DIGIT_SCALE, countdown.DIGIT_SETTLE)
        end
        if countdown.digit then
            settlePop(now)
        end
        return
    end
    if not countdown.startAt then
        countdown.startAt = now
        place(countdown.START)
        pop(countdown.START_SCALE, countdown.START_SETTLE)
    end
    settlePop(now)
    local since = now - countdown.startAt
    if since >= countdown.START_HOLD + countdown.START_FADE then
        stop()
        return
    end
    if since > countdown.START_HOLD then
        inner:SetAlpha(1 - (since - countdown.START_HOLD) / countdown.START_FADE)
    end
end

function countdown.start(seconds, starter)
    stop()
    countdown.endTime = GetTime() + seconds
    countdown.starter = starter
    art:Hide()
    holder:Show()
    holder:SetScript("OnUpdate", step)
    step()
end

local function playerTimer()
    local tracker = rawget(_G, "TimerTracker")
    if type(tracker) ~= "table" or type(tracker.timerList) ~= "table" then
        return nil
    end
    for _, timer in pairs(tracker.timerList) do
        if timer.type == Enum.StartTimerType.PlayerCountdown and not timer.isFree then
            return timer
        end
    end
    return nil
end

function countdown.veil(hide)
    local timer = playerTimer()
    if countdown.veiled and countdown.veiled ~= timer then
        countdown.veiled:SetAlpha(1)
        countdown.veiled = nil
    end
    if not timer then
        return
    end
    if hide then
        timer:SetAlpha(0)
        countdown.veiled = timer
    elseif countdown.veiled == timer then
        timer:SetAlpha(1)
        countdown.veiled = nil
    end
end

function countdown.refresh()
    xiv.holdDaylight("UnitFrames", countdown.DAYLIGHT, false,
        countdown.mode() ~= "game")
    if not countdown.shows() then
        stop()
    end
end

function countdown.changed()
    xiv.forgetYield("UnitFrames", countdown.DAYLIGHT)
    countdown.refresh()
end

function countdown.preview()
    countdown.start(countdown.SAMPLE, nil)
end

local function noticeWidth(panel)
    if not panel.box:IsShown() then
        return 0
    end
    return panel.message:GetStringWidth()
end

local function drawPanel(panel)
    local P, stage = countdown.PANEL, panel.stage
    local span = scale()
    setPart(panel, countdown.ART[P.digit], span)
    local width, height = panel.inner:GetWidth(), panel.inner:GetHeight()
    local top, bottom = height / 2, -height / 2

    local notices = xiv.setting("countdownMessages")
    panel.box:SetShown(notices)
    if notices then
        bottom = math.min(bottom, setMessage(panel, string.format(countdown.MESSAGE, P.digit), span))
        width = math.max(width, panel.box:GetWidth())
    end
    panel.measured = noticeWidth(panel)

    local unit = holder:GetEffectiveScale() / stage:GetEffectiveScale()
    local room = math.min((stage:GetWidth() - 2 * P.pad) / (width * unit),
        (stage:GetHeight() - 2 * P.pad) / ((top - bottom) * unit))
    local zoom = room
    if room >= 1 then
        zoom = math.min(P.zoom, math.floor(room))
    end
    if panel.zoom and zoom > panel.zoom and zoom < panel.zoom * P.slack then
        zoom = panel.zoom
    end
    panel.zoom = zoom

    panel.root:SetScale(zoom * unit)
    panel.root:ClearAllPoints()
    panel.root:SetPoint("CENTER", stage, "CENTER")
    panel.holder:ClearAllPoints()
    panel.holder:SetPoint("CENTER", panel.root, "CENTER", 0, -(top + bottom) / 2)
    return zoom
end

local function settle(panel)
    if noticeWidth(panel) ~= panel.measured then
        drawPanel(panel)
    end
end

local function newPanel(stage)
    local root = CreateFrame("Frame", nil, stage)
    root:SetSize(1, 1)
    root:Hide()
    local panel = { stage = stage, root = root, holder = CreateFrame("Frame", nil, root), measured = 0 }
    panel.holder:SetSize(1, 1)
    dress(panel)

    root:SetScript("OnUpdate", function()
        settle(panel)
    end)
    xiv.watchFonts(function()
        if root:IsVisible() then
            drawPanel(panel)
        end
    end)
    return panel
end

function countdown.sample(stage)
    if not countdown.shows() then
        return nil
    end
    local panel = countdown.panel
    if not panel then
        panel = newPanel(stage)
        countdown.panel = panel
    end
    return panel.root, drawPanel(panel)
end

local function onCountdown(starter, seconds, name)
    if xiv.isSecret(seconds) or type(seconds) ~= "number" then
        countdown.hiding = false
        countdown.veil(false)
        return
    end
    countdown.hiding = countdown.hidesGame()
    countdown.veil(countdown.hiding)
    if not countdown.shows() then
        return
    end
    if xiv.isSecret(name) or type(name) ~= "string" or xiv.isSecret(starter) then
        name = nil
    end
    countdown.start(seconds, name)
end

if type(TimerTracker_StartTimerOfType) == "function" then
    hooksecurefunc("TimerTracker_StartTimerOfType", function(_, timerType)
        countdown.veil(timerType == Enum.StartTimerType.PlayerCountdown and countdown.hiding)
    end)
end

xiv.onLoad(countdown.refresh)

xiv.on("START_PLAYER_COUNTDOWN", function(_, starter, seconds, _, _, name)
    onCountdown(starter, seconds, name)
end)

xiv.on("CANCEL_PLAYER_COUNTDOWN", function()
    countdown.hiding = false
    countdown.veil(false)
    stop()
end)
