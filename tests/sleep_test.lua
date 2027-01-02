local dir = arg[1]
local failed = false
local now = 100
local resting, fighting, moving = true, false, false
local zoom, yaw = 15, 0
local uiVisible = true
local bindings, bindCalls = {}, 0
local played, stopped = {}, {}
local cvars = { Sound_MusicVolume = "0.4", Sound_AmbienceVolume = "0.6", Sound_SFXVolume = "1", Sound_DialogVolume = "1" }
local temps = {}
local frames = {}

GetTime = function() return now end
IsResting = function() return resting end
InCombatLockdown = function() return fighting end
IsPlayerMoving = function() return moving end
IsInInstance = function() return false end
GetNumGroupMembers = function() return 0 end
SocialUIFrame = { IsShown = function() return false end, HookScript = function() end }
GetCameraZoom = function() return zoom end
CameraZoomIn = function(d) zoom = zoom - d end
CameraZoomOut = function(d) zoom = zoom + d end
FlipCameraYaw = function(d) yaw = yaw + d end
PlaySoundFile = function(path, channel) played[#played + 1] = { path = path, channel = channel } return true, #played end
StopSound = function(handle, fade) stopped[#stopped + 1] = { handle = handle, fade = fade } end
C_CVar = {
    GetCVar = function(name) if temps[name] ~= nil then return temps[name] end return cvars[name] end,
    SetCVar = function(name, value) cvars[name] = value end,
    SetTempCVar = function(name, value) temps[name] = value end,
    RemoveTempCVar = function(name) temps[name] = nil end,
}
C_Timer = { After = function() end }
C_ChatInfo = { PerformEmote = function() return true end }
securecallfunction = function(fn, ...) return fn(...) end
hooksecurefunc = function(a, b, c)
    local target, name, fn = _G, a, b
    if type(a) == "table" then target, name, fn = a, b, c end
    local orig = target[name]
    target[name] = function(...) local r = { orig(...) } fn(...) return unpack(r) end
end
ClearOverrideBindings = function(owner)
    for key, entry in pairs(bindings) do
        if entry.owner == owner then bindings[key] = nil end
    end
end
SetOverrideBindingClick = function(owner, priority, key, button)
    bindCalls = bindCalls + 1
    bindings[key] = { owner = owner, button = button, priority = priority }
end

local function newObject(name)
    local o = { name = name, shown = true, alpha = 1, scripts = {}, hooks = {}, attributes = {}, points = {} }
    function o:Show()
        local was = self.shown
        self.shown = true
        if not was then for _, fn in ipairs(self.hooks.OnShow or {}) do fn(self) end end
    end
    function o:Hide() self.shown = false end
    function o:IsShown() return self.shown end
    function o:SetAlpha(a) self.alpha = a end
    function o:GetAlpha() return self.alpha end
    function o:SetScale(s) self.scale = s end
    function o:SetFrameStrata(s) self.strata = s end
    function o:SetAllPoints(rel) self.allPoints = rel end
    function o:ClearAllPoints() self.points = {} end
    function o:SetPoint(point, rel, relPoint, x, y) self.points[point] = { rel = rel, relPoint = relPoint, x = x, y = y } end
    function o:SetSize(w, h) self.width, self.height = w, h end
    function o:SetColorTexture(...) self.color = { ... } end
    function o:SetTexture(t) self.texture = t end
    function o:SetTexCoord(...) self.coords = { ... } end
    function o:SetSnapToPixelGrid() end
    function o:SetTexelSnappingBias() end
    function o:SetWordWrap() end
    function o:SetFont(font, size) self.font, self.size = font, size end
    function o:SetTextColor() end
    function o:SetText(t) self.text = t end
    function o:GetStringWidth() return #self.text * 10 end
    function o:CreateTexture() return newObject() end
    function o:CreateFontString() return newObject() end
    function o:RegisterEvent() end
    function o:RegisterForClicks(...) self.clicks = { ... } end
    function o:SetAttribute(k, v) self.attributes[k] = v end
    function o:GetAttribute(k) return self.attributes[k] end
    function o:SetScript(k, fn) self.scripts[k] = fn end
    function o:HookScript(k, fn) self.hooks[k] = self.hooks[k] or {} table.insert(self.hooks[k], fn) end
    function o:GetName() return self.name end
    return o
end
CreateFrame = function(_, name)
    local o = newObject(name)
    if name then _G[name] = o end
    frames[#frames + 1] = o
    return o
end
UIParent = newObject("UIParent")
function UIParent:GetHeight() return 1080 end
function UIParent:GetScale() return 0.75 end
SetUIVisibility = function(visible)
    uiVisible = visible
    if not visible then UIParent:Hide() end
end

local ns = {}
local function load(name)
    local chunk = assert(loadfile(dir .. "/" .. name))
    chunk("XIVForever", ns)
end
Enum = { PlayerInteractionType = { MailInfo = 17, Merchant = 5, Trainer = 7, Banker = 8 } }
GetLocale = function() return "enUS" end
load("Core.lua")
load("Words.lua")
load("Media.lua")
load("Appearance.lua")
ns.SOUND_BY_KEY = { logOut = { key = "logOut" } }
ns.soundPath = function(s) return s.key end
load("Sounds.lua")
local commits = {}
ns.Binds = { onCommit = function(fn) commits[#commits + 1] = fn end }
ns.Pad = {
    style = function() return "Shapes" end,
    allVariants = function(key) return { key, "SHIFT-" .. key } end,
}
ns.MenuView = {
    TEXTURES = "Menu\\", GLYPH_FILES = { Letters = "ButtonsXbox", Shapes = "ButtonsPS" },
    GLYPH_TEXTURE_W = 512, GLYPH_TEXTURE_H = 256,
    CELLS = { PAD1 = { 120, 40, 40, 40 }, PAD2 = { 80, 40, 40, 40 } },
    FONT_MEDIUM = "AxisMedium.ttf", TEXT = { 0.94, 0.92, 0.88 },
}
local before = #frames
load("Sleep.lua")
local driver
for index = before + 1, #frames do
    if frames[index].scripts.OnUpdate then driver = frames[index] end
end

local sleep = ns.Sleep
local scene = _G.XIVForeverSleep
local logOut = _G.XIVForeverSleepLogOut
local wake = _G.XIVForeverSleepWake

local function check(label, cond) print((cond and "ok   " or "FAIL ") .. label) if not cond then failed = true end end
local function fire(event, ...) for _, fn in ipairs(ns.handlers[event] or {}) do fn(event, ...) end end
local function run(seconds)
    local stop = now + seconds - 1e-9
    while now < stop do
        now = now + 1 / 60
        for _, f in ipairs(frames) do
            if f.shown and f.scripts.OnUpdate then f.scripts.OnUpdate(f, 1 / 60) end
        end
    end
end
local function near(a, b) return math.abs(a - b) < 0.01 end
local function press(button, down)
    if button.scripts.PreClick then button.scripts.PreClick(button, "LeftButton", down) end
    if button.scripts.OnClick then button.scripts.OnClick(button, "LeftButton", down) end
end
local function emote(token) C_ChatInfo.PerformEmote(token, "") end
local function bound(key) return bindings[key] and bindings[key].button end

XIVForeverDB = {}
fire("ADDON_LOADED", "XIVForever")
fire("PLAYER_LOGIN")

resting = false
emote("SLEEP")
check("/sleep out in the world is only the emote", not scene.shown and not sleep.active and #played == 0)
resting = true
emote("WAVE")
check("other emotes at an inn do nothing", not scene.shown and not sleep.active)

emote("SLEEP")
check("/sleep at an inn starts the scene", sleep.active and scene.shown)
check("the logout music plays on the Master channel", played[#played].path == "logOut" and played[#played].channel == "Master")
check("A and Enter skip, B and Esc wake, with the triggers held too",
    bound("PAD1") == "XIVForeverSleepLogOut" and bound("SHIFT-PAD1") == "XIVForeverSleepLogOut" and bound("ENTER") == "XIVForeverSleepLogOut"
    and bound("PAD2") == "XIVForeverSleepWake" and bound("SHIFT-PAD2") == "XIVForeverSleepWake" and bound("ESCAPE") == "XIVForeverSleepWake")
check("A can't log out yet", logOut.attributes.type == nil)
check("the scene sits over the screen at the interface's scale", scene.allPoints == UIParent and scene.scale == 0.75 and scene.strata == "FULLSCREEN_DIALOG")
check("PlayStation glyphs for a PlayStation pad", sleep.glyphs[1].icon.texture == "Menu\\ButtonsPS" and near(sleep.glyphs[1].icon.coords[1], 120 / 512))
check("the prompt waits", not sleep.prompt.shown)
run(0.3)
check("the interface fades out", UIParent.alpha < 0.6 and UIParent.alpha > 0.4 and UIParent.shown)
run(0.4)
check("then hides, nameplates and all", not UIParent.shown and not uiVisible and UIParent.alpha == 1)
run(2)
check("the camera pushes in and turns", zoom < 15 and zoom > 5 and yaw > 0 and yaw < 40)
check("the screen is still lit", sleep.curtain.alpha == 0)
local temp = tonumber(C_CVar.GetCVar("Sound_MusicVolume"))
check("the game's music is down", temp == 0)
run(5.5)
check("the screen darkens toward the end", sleep.curtain.alpha > 0.3 and sleep.curtain.alpha < 1)
run(1.2)
check("at the end it's dark, the camera close in and turned", sleep.curtain.alpha == 1 and near(zoom, 5) and near(yaw, 40))
check("the prompt shows and A logs out", sleep.prompt.shown and logOut.attributes.type == "macro" and logOut.attributes.macrotext == "/logout")
check("the prompt is laid out as A Log Out, B Wake Up", sleep.glyphs[1].label.text == "Log Out" and sleep.glyphs[2].label.text == "Wake Up"
    and sleep.glyphs[1].icon.points.LEFT.x < sleep.glyphs[2].icon.points.LEFT.x and near(sleep.glyphs[1].icon.points.LEFT.y, 200))
run(0.5)
check("the prompt fades in and the scene stops updating", sleep.prompt.alpha == 1 and not driver.shown)

press(wake, true)
check("B wakes you: the interface comes back", UIParent.shown and uiVisible and not sleep.active)
check("the camera goes back where it was", near(zoom, 15) and near(yaw, 0))
check("the buttons go back to the game", next(bindings) == nil and logOut.attributes.type == nil)
check("the music stops with a fade", stopped[#stopped].handle == #played and stopped[#stopped].fade == 500)
check("the prompt goes", not sleep.prompt.shown)
run(0.25)
check("the dark lifts", sleep.curtain.alpha > 0.3 and sleep.curtain.alpha < 0.7 and scene.shown)
run(0.3)
check("then the scene is gone", not scene.shown)
run(1)
check("and the game's sound is back", next(temps) == nil)

emote("SLEEP")
run(2)
press(logOut, true)
check("A during the scene doesn't log out", logOut.attributes.type == nil)
run(1 / 60)
check("it skips to the end: dark, camera done, prompt up", sleep.curtain.alpha == 1 and near(zoom, 5) and near(yaw, 40) and not UIParent.shown
    and logOut.attributes.type == "macro")
press(logOut, false)
check("letting go of A does nothing", sleep.active and temps.Sound_MusicVolume ~= nil)
press(logOut, true)
check("A at the prompt puts the game's sound back before logging out", next(temps) == nil)
fire("PLAYER_LEAVING_WORLD")
check("leaving the world ends the scene behind a dark screen", not sleep.active and scene.shown and sleep.curtain.alpha == 1 and next(bindings) == nil)
check("with the interface back under it", UIParent.shown and uiVisible)
fire("PLAYER_ENTERING_WORLD")
check("a new world clears the dark", not scene.shown)

emote("SLEEP")
run(1)
fire("PLAYER_STARTED_MOVING")
check("moving wakes you", not sleep.active and UIParent.shown and near(zoom, 15) and near(yaw, 0))
run(2)

emote("SLEEP")
run(1)
fire("PLAYER_REGEN_DISABLED")
check("a fight wakes you", not sleep.active and UIParent.shown)
run(2)

emote("SLEEP")
run(1)
UIParent:Show()
check("the game showing the interface (Alt-Z) wakes you", not sleep.active and near(zoom, 15))
run(2)

emote("SLEEP")
run(0.2)
fire("PLAYER_STARTED_MOVING")
check("waking during the fade brings the interface straight back", UIParent.shown and UIParent.alpha == 1)
run(2)

emote("SLEEP")
local calls = bindCalls
bindings.PAD2 = nil
for _, fn in ipairs(commits) do fn() end
check("XIV Forever's own bindings changing puts the scene's back on top", bindCalls > calls and bound("PAD2") == "XIVForeverSleepWake")
press(wake, true)
run(2)

zoom = 3
emote("SLEEP")
run(10)
check("a camera already close stays put", zoom == 3 and near(yaw, 40))
press(wake, true)
run(2)
zoom = 15

fighting = true
emote("SLEEP")
check("not in a fight", not sleep.active)
fighting = false
moving = true
emote("SLEEP")
check("not on the move", not sleep.active)
moving = false
XIVForeverDB.sleepScene = false
emote("SLEEP")
check("not with Sleep to log out off", not sleep.active)
XIVForeverDB.sleepScene = nil
XIVForeverDB.sound_camp = "none"
local count = #played
emote("SLEEP")
run(3)
check("with the logout sound Silent the scene plays without it", sleep.active and #played == count and next(temps) == nil)
press(wake, true)
XIVForeverDB.sound_camp = nil

local key = _G.XIVForeverLogOut
check("Log Out has a button for the game's Key Bindings", key.attributes.type == "macro" and key.attributes.macrotext == "/logout"
    and key.attributes.useOnKeyDown == true and _G["BINDING_NAME_CLICK XIVForeverLogOut:LeftButton"] == "Log Out")
press(key, true)
check("at an inn it goes to sleep", key.attributes.macrotext == "/sleep")
key.scripts.PostClick(key, "LeftButton", true)
check("and goes back to logging out after", key.attributes.macrotext == "/logout")
resting = false
press(key, true)
check("out in the world it logs out", key.attributes.macrotext == "/logout")
resting = true
moving = true
press(key, true)
check("on the move it logs out", key.attributes.macrotext == "/logout")
moving = false
XIVForeverDB.sleepScene = false
press(key, true)
check("with Sleep to log out off it logs out", key.attributes.macrotext == "/logout")
XIVForeverDB.sleepScene = nil
fighting = true
press(key, true)
check("in a fight it leaves the button alone, which holds /logout", key.attributes.macrotext == "/logout")
fighting = false
emote("SLEEP")
press(key, true)
check("asleep already, it logs out", key.attributes.macrotext == "/logout")
press(wake, true)

print(failed and "SOME FAILED" or "ALL PASSED")
if failed then
    os.exit(1)
end
