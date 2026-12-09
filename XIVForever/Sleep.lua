local _, xiv = ...

local sleep = {}
xiv.Sleep = sleep

sleep.EMOTE = "SLEEP"
sleep.LENGTH = 9
sleep.UI_FADE = 0.6
sleep.DARK_AT = 6
sleep.DARK_LENGTH = 3
sleep.PROMPT_FADE = 0.5
sleep.WAKE_FADE = 0.5
sleep.ZOOM_TO = 5
sleep.TURN = 40
sleep.SCREEN = 1080
sleep.GLYPH = 36
sleep.TEXT_SIZE = 24
sleep.LABEL_GAP = 8
sleep.CHOICE_GAP = 56
sleep.PROMPT_Y = 200
sleep.LOG_OUT = "XIVForeverSleepLogOut"
sleep.WAKE = "XIVForeverSleepWake"
sleep.LOG_OUT_KEY = "XIVForeverLogOut"
sleep.CHOICES = {
    { pad = "PAD1", keys = { "ENTER" }, button = sleep.LOG_OUT, label = "Log Out" },
    { pad = "PAD2", keys = { "ESCAPE" }, button = sleep.WAKE, label = "Wake Up" },
}

sleep.active = false
sleep.stage = "off"
sleep.started = 0
sleep.woke = 0
sleep.wakeAlpha = 0
sleep.progress = 0
sleep.zoom = 0
sleep.uiHidden = false

local scene = CreateFrame("Frame", "XIVForeverSleep")
scene:SetFrameStrata("FULLSCREEN_DIALOG")
scene:Hide()
sleep.scene = scene

local curtain = scene:CreateTexture(nil, "BACKGROUND")
curtain:SetAllPoints(scene)
curtain:SetColorTexture(0, 0, 0, 1)
sleep.curtain = curtain

local prompt = CreateFrame("Frame", nil, scene)
prompt:SetAllPoints(scene)
prompt:Hide()
sleep.prompt = prompt

sleep.glyphs = {}
for index, choice in ipairs(sleep.CHOICES) do
    local icon = prompt:CreateTexture(nil, "OVERLAY")
    icon:SetSnapToPixelGrid(false)
    icon:SetTexelSnappingBias(0)
    local label = prompt:CreateFontString(nil, "OVERLAY")
    label:SetWordWrap(false)
    sleep.glyphs[index] = { icon = icon, label = label }
end

local driver = CreateFrame("Frame")
driver:Hide()

local logOut = CreateFrame("Button", sleep.LOG_OUT, nil, "SecureActionButtonTemplate")
logOut:RegisterForClicks("AnyDown", "AnyUp")
logOut:SetAttribute("useOnKeyDown", true)

local wake = CreateFrame("Button", sleep.WAKE)
wake:RegisterForClicks("AnyDown", "AnyUp")

local logOutKey = CreateFrame("Button", sleep.LOG_OUT_KEY, nil, "SecureActionButtonTemplate")
logOutKey:RegisterForClicks("AnyDown")
logOutKey:SetAttribute("useOnKeyDown", true)
logOutKey:SetAttribute("type", "macro")
logOutKey:SetAttribute("macrotext", "/logout")
_G["BINDING_NAME_CLICK " .. sleep.LOG_OUT_KEY .. ":LeftButton"] = "Log Out"

local function smooth(t)
    if t <= 0 then
        return 0
    end
    if t >= 1 then
        return 1
    end
    return t * t * (3 - 2 * t)
end

local function layout()
    local view = xiv.MenuView
    local unit = UIParent:GetHeight() / sleep.SCREEN
    local file = view.TEXTURES .. (view.GLYPH_FILES[xiv.Pad.style()] or view.GLYPH_FILES.Letters)
    scene:SetScale(UIParent:GetScale())
    scene:ClearAllPoints()
    scene:SetAllPoints(UIParent)

    local widths = {}
    local total = sleep.CHOICE_GAP * unit * (#sleep.CHOICES - 1)
    for index, choice in ipairs(sleep.CHOICES) do
        local glyph = sleep.glyphs[index]
        local cell = view.CELLS[choice.pad]
        glyph.icon:SetTexture(file)
        glyph.icon:SetTexCoord(cell[1] / view.GLYPH_TEXTURE_W, (cell[1] + cell[3]) / view.GLYPH_TEXTURE_W,
            cell[2] / view.GLYPH_TEXTURE_H, (cell[2] + cell[4]) / view.GLYPH_TEXTURE_H)
        glyph.icon:SetSize(sleep.GLYPH * unit, sleep.GLYPH * unit)
        glyph.label:SetFont(view.FONT_MEDIUM, sleep.TEXT_SIZE * unit, "")
        glyph.label:SetTextColor(view.TEXT[1], view.TEXT[2], view.TEXT[3])
        glyph.label:SetText(choice.label)
        widths[index] = (sleep.GLYPH + sleep.LABEL_GAP) * unit + glyph.label:GetStringWidth()
        total = total + widths[index]
    end

    local x = -total / 2
    for index, glyph in ipairs(sleep.glyphs) do
        glyph.icon:ClearAllPoints()
        glyph.icon:SetPoint("LEFT", prompt, "BOTTOM", x, sleep.PROMPT_Y * unit)
        glyph.label:ClearAllPoints()
        glyph.label:SetPoint("LEFT", glyph.icon, "RIGHT", sleep.LABEL_GAP * unit, 0)
        x = x + widths[index] + sleep.CHOICE_GAP * unit
    end
end

local function bind()
    ClearOverrideBindings(scene)
    for _, choice in ipairs(sleep.CHOICES) do
        for _, key in ipairs(xiv.Pad.allVariants(choice.pad)) do
            SetOverrideBindingClick(scene, true, key, choice.button, "LeftButton")
        end
        for _, key in ipairs(choice.keys) do
            SetOverrideBindingClick(scene, true, key, choice.button, "LeftButton")
        end
    end
end

function sleep.ready()
    return not sleep.active and xiv.setting("sleepScene") and IsResting() and not InCombatLockdown() and not IsPlayerMoving()
end

function sleep.logOutText()
    if sleep.ready() then
        return "/sleep"
    end
    return "/logout"
end

function sleep.start()
    if not sleep.ready() then
        return
    end
    sleep.active = true
    sleep.stage = "scene"
    sleep.started = GetTime()
    sleep.progress = 0
    sleep.zoom = math.max(GetCameraZoom() - sleep.ZOOM_TO, 0)

    layout()
    curtain:SetAlpha(0)
    scene:Show()

    bind()
    xiv.Sounds.logOut()
    driver:Show()
end

function sleep.skip()
    sleep.started = GetTime() - sleep.LENGTH
end

local function restore()
    sleep.active = false
    ClearOverrideBindings(scene)
    logOut:SetAttribute("type", nil)
    logOut:SetAttribute("macrotext", nil)

    CameraZoomOut(sleep.zoom * sleep.progress)
    FlipCameraYaw(-sleep.TURN * sleep.progress)

    UIParent:SetAlpha(1)
    if sleep.uiHidden then
        sleep.uiHidden = false
        UIParent:Show()
        SetUIVisibility(true)
    end
    prompt:Hide()
end

function sleep.wake()
    if not sleep.active then
        return
    end
    restore()
    xiv.Sounds.stayIn()

    sleep.stage = "waking"
    sleep.woke = GetTime()
    sleep.wakeAlpha = curtain:GetAlpha()
    driver:Show()
end

function sleep.leave()
    if not sleep.active then
        return
    end
    xiv.Sounds.leave()
    curtain:SetAlpha(1)
    restore()

    sleep.stage = "off"
    driver:Hide()
end

function sleep.update(now)
    if sleep.stage == "waking" then
        local t = (now - sleep.woke) / sleep.WAKE_FADE
        if t >= 1 then
            sleep.stage = "off"
            scene:Hide()
            driver:Hide()
            return
        end
        curtain:SetAlpha(sleep.wakeAlpha * (1 - t))
        return
    end

    local t = now - sleep.started
    if not sleep.uiHidden then
        if t < sleep.UI_FADE then
            UIParent:SetAlpha(1 - t / sleep.UI_FADE)
        else
            sleep.uiHidden = true
            SetUIVisibility(false)
            UIParent:SetAlpha(1)
        end
    end

    local progress = smooth(t / sleep.LENGTH)
    local step = progress - sleep.progress
    if step > 0 then
        sleep.progress = progress
        CameraZoomIn(sleep.zoom * step)
        FlipCameraYaw(sleep.TURN * step)
    end
    curtain:SetAlpha(smooth((t - sleep.DARK_AT) / sleep.DARK_LENGTH))
    if t < sleep.LENGTH then
        return
    end

    if sleep.stage == "scene" then
        sleep.stage = "prompt"
        logOut:SetAttribute("type", "macro")
        logOut:SetAttribute("macrotext", "/logout")
        prompt:Show()
    end
    local fade = (t - sleep.LENGTH) / sleep.PROMPT_FADE
    if fade >= 1 then
        prompt:SetAlpha(1)
        driver:Hide()
        return
    end
    prompt:SetAlpha(fade)
end

driver:SetScript("OnUpdate", function()
    sleep.update(GetTime())
end)

logOut:SetScript("PreClick", function(_, _, down)
    if not down then
        return
    end
    if sleep.stage == "prompt" then
        xiv.Sounds.leave()
        return
    end
    sleep.skip()
end)

logOutKey:SetScript("PreClick", function(self)
    if not InCombatLockdown() then
        self:SetAttribute("macrotext", sleep.logOutText())
    end
end)

logOutKey:SetScript("PostClick", function(self)
    if not InCombatLockdown() then
        self:SetAttribute("macrotext", "/logout")
    end
end)

wake:SetScript("OnClick", function(_, _, down)
    if down then
        sleep.wake()
    end
end)

hooksecurefunc(C_ChatInfo, "PerformEmote", function(emote)
    if emote == sleep.EMOTE then
        sleep.start()
    end
end)

UIParent:HookScript("OnShow", sleep.wake)

xiv.Binds.onCommit(function()
    if sleep.active then
        bind()
    end
end)

xiv.on("PLAYER_STARTED_MOVING", sleep.wake)
xiv.on("PLAYER_REGEN_DISABLED", sleep.wake)
xiv.on("PLAYER_LEAVING_WORLD", sleep.leave)
xiv.on("PLAYER_ENTERING_WORLD", function()
    scene:Hide()
end)
