local dir = arg[1]
local handlers = {}
local combat = false
local timers = {}
local cvars = {
    GamePadFaceMovementMaxAngle = "0", GamePadFaceMovementMaxAngleCombat = "105", GamePadTurnWithCamera = "3",
    GamePadFaceMovementMount = "1", GamePadFaceMovementSwimming = "1", GamePadFaceMovementFreeFlying = "1",
    GamePadRunThreshold = "0.5", GamePadCameraYawSpeed = "1.3", GamePadCameraPitchSpeed = "1",
    gamepadInvertYaw = "0", gamepadInvertPitch = "0", cameraDistanceMaxZoomFactor = "1.9",
    CameraFollowOnStick = "0", GamepadCameraFollowOnStick = "0", CameraFollowGamepadAdjustDelay = "1",
    CameraFollowYawSpeed = "1", cameraSmoothStyle = "4", TargetEnemyAttacker = "1", TargetAutoEnemy = "1",
    TargetAutoFriend = "1", SoftTargetEnemyArc = "1", TargetNearestUseNew = "1", SoftTargetEnemy = "1",
    SoftTargetFriend = "0", SoftTargetForce = "0", TargetPriorityCombatLock = "0", stopAutoAttackOnTargetChange = "1",
    autoSelfCast = "1", GamePadCursorForTargeting = "1",
}
local original = {}
for name, value in pairs(cvars) do
    original[name] = value
end
local temps = {}
C_CVar = {
    GetCVar = function(name) return temps[name] or cvars[name] end,
    SetCVar = function(name, value) cvars[name] = tostring(value) end,
    SetTempCVar = function(name, value) temps[name] = tostring(value) end,
    RemoveTempCVar = function(name) temps[name] = nil end,
}
InputUtil = { GetCurrentInterfaceStyle = function() return 0 end }
Enum = { InputDeviceInterfaceType = { Mkb = 0, Gamepad = 1 } }
UnitClass = function() return "Mage", "MAGE" end
C_SpecializationInfo = {
    GetActiveSpecGroup = function() return 1 end,
    GetCombatConfigIDForSpecGroup = function() return nil end,
}
IsInInstance = function() return false, "none" end
UnitGroupRolesAssigned = function() return "NONE" end
InCombatLockdown = function() return combat end
C_Timer = { After = function(_, fn) timers[#timers + 1] = fn end }
local clock = 0
GetTime = function() return clock end
hooksecurefunc = function() end
securecallfunction = function(fn, ...) return fn(...) end
CreateFrame = function()
    local frame = {}
    function frame:RegisterEvent() end
    function frame:SetScript(name, fn)
        if name ~= "OnEvent" then
            return
        end
        frame.onEvent = fn
        handlers.frame = frame
    end
    function frame:Hide() end
    function frame:Show() end
    return frame
end
local function fire(event, ...)
    handlers.frame.onEvent(handlers.frame, event, ...)
end

local registered = 0
local function proxy(_, variable, kind, name, default, get, set)
    local setting = { variable = variable, kind = kind, name = name, default = default, callbacks = {} }
    function setting:GetValue() return get() end
    function setting:SetValue(value)
        if get() ~= value then
            set(value)
        end
        for _, fn in ipairs(self.callbacks) do
            fn(nil, value)
        end
    end
    function setting:SetValueChangedCallback(fn) self.callbacks[#self.callbacks + 1] = fn end
    registered = registered + 1
    return setting
end
local layout = { AddInitializer = function() end }
Settings = {
    RegisterVerticalLayoutCategory = function() return { GetID = function() return 1 end } end,
    RegisterProxySetting = proxy,
    RegisterAddOnCategory = function() end,
    CreateCheckbox = function() end,
    CreateSlider = function() end,
    CreateDropdown = function() end,
    CreateSliderOptions = function() return { SetLabelFormatter = function() end } end,
    CreateControlTextContainer = function()
        return { Add = function() end, GetData = function() return {} end }
    end,
}
SettingsPanel = { GetLayout = function() return layout end }
UIParent = { GetWidth = function() return 1920 end, GetHeight = function() return 1080 end,
    GetEffectiveScale = function() return 1 end, GetScale = function() return 1 end }
CreateSettingsListSectionHeaderInitializer = function() return {} end
CreateSettingsButtonInitializer = function() return {} end
SlashCmdList = {}
CANCEL = "Cancel"
local reloads = 0
ReloadUI = function() reloads = reloads + 1 end
local said = {}
print = (function(raw)
    return function(text, ...)
        if type(text) == "string" and text:find("^|cff9fc6ffXIV Forever|r") then
            said[#said + 1] = text
            return
        end
        raw(text, ...)
    end
end)(print)

local ns = {}
ns.Nameplates = { GROUPS = {} }
ns.FlyText = { LOOKS = { dealt = { glow = { 1, 0.45, 0.1 } }, taken = { glow = { 0.9, 0.12, 0.1 } },
    healed = { glow = { 0.3, 0.9, 0.25 } } } }
ns.loadFont = function() return true end
ns.watchFonts = function() end
local applied = {}
ns.Pad = { apply = function() applied[#applied + 1] = ns.Controls.value("xhbLeft") end }
ns.Menu = { isOpen = function() return true end }
CLASS_ICON_TCOORDS = {}
for _, class in ipairs({ "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID",
    "DEATHKNIGHT", "MONK", "DEMONHUNTER", "EVOKER" }) do
    CLASS_ICON_TCOORDS[class] = { 0, 0.25, 0, 0.25 }
end
GetLocale = function() return "enUS" end
for _, file in ipairs({ "Core.lua", "Words.lua", "Appearance.lua", "JobIcons.lua", "Layout.lua", "AutoRun.lua", "GameSettings.lua", "Actions.lua", "Controls.lua", "Music.lua", "MapCommand.lua", "GearWeights.lua", "GearEffects.lua", "GearCurves.lua", "GearChoice.lua", "OwnBuffItems.lua", "OwnBuffs.lua", "Schema.lua", "Options.lua" }) do
    local chunk = assert(loadfile(dir .. "/" .. file))
    chunk("XIVForever", ns)
end
for _, name in ipairs({ "CastBar", "Countdown", "Damage", "DutyList", "Nameplates", "Obtained" }) do
    ns[name] = ns[name] or {}
    ns[name].note = function() return nil end
end
ns.DutyList.polestarNote = function() return nil end
ns.Damage.loginNote = function() return nil end
ns.Damage.changedSinceLogin = function() return false end
local schema = ns.Schema
local options = ns.Options
local function set(key, value) return schema.set(schema.byKey[key], value) end
local failed = false
local function check(label, cond) print((cond and "ok   " or "FAIL ") .. label) if not cond then failed = true end end

XIVForeverDB = {}
fire("ADDON_LOADED", "XIVForever")
check("the Options window registers every setting", registered > 100 and options.settings.crossbar ~= nil)
local written = 0
for key in pairs(XIVForeverDB) do
    if ns.DEFAULTS[key] ~= nil then
        written = written + 1
    end
end
check("and writes none of their defaults", written == 0 and XIVForeverDB.settingsVersion == ns.SETTINGS_VERSION)
check("it reads each default through XIV Forever", options.settings.crossbar:GetValue() == true
    and options.settings.statusSort:GetValue() == "time")

options.settings.statusSort:SetValue("name")
check("a change in the Options window is saved", XIVForeverDB.statusSort == "name")
options.settings.statusSort:SetValue("time")
check("setting it back to the default saves nothing", XIVForeverDB.statusSort == nil and ns.setting("statusSort") == "time")
set("xhbFadeIdle", 20)
check("the settings menu saves a change", XIVForeverDB.xhbFadeIdle == 20 and options.settings.xhbFadeIdle:GetValue() == 20)
set("xhbFadeIdle", ns.DEFAULTS.xhbFadeIdle)
check("and drops it again at the default", XIVForeverDB.xhbFadeIdle == nil)
options.set("arrow", false)
check("commands save through the same rule", XIVForeverDB.arrow == false)
options.set("arrow", true)
check("and save nothing at the default", XIVForeverDB.arrow == nil)

XIVForeverDB = {
    crossbar = false, statusSort = "default", xhbFadeIdle = 75, paramX = 0, xhbAlways = false, xhbFadeActive = 10,
    menu = { section = "UI Settings" }, gameSaved = { cameraSmoothStyle = "2" }, layoutVersion = 3,
}
ns.dropDefaults()
check("a file from before drops values equal to the old defaults", XIVForeverDB.crossbar == nil and XIVForeverDB.statusSort == nil)
check("and values equal to the current defaults", XIVForeverDB.xhbFadeIdle == nil and XIVForeverDB.paramX == nil)
check("so the new defaults show", ns.setting("crossbar") == true and ns.setting("statusSort") == "time")
check("values chosen away from both stay", XIVForeverDB.xhbAlways == false and XIVForeverDB.xhbFadeActive == 10)
check("other saved state stays", XIVForeverDB.menu.section == "UI Settings" and XIVForeverDB.gameSaved.cameraSmoothStyle == "2"
    and XIVForeverDB.layoutVersion == 3)
XIVForeverDB.crossbar = false
ns.dropDefaults()
check("it runs once, so an old default picked later stays", XIVForeverDB.crossbar == false)
XIVForeverDB = { crossbar = false, soundCursor = "cursor074", soundAccept = "decide", settingsVersion = 1 }
ns.dropDefaults()
check("a newer version drops only the defaults changed since, so earlier picks stay", XIVForeverDB.crossbar == false
    and XIVForeverDB.soundCursor == "cursor074" and XIVForeverDB.soundAccept == nil and ns.setting("soundAccept") == "confirm"
    and XIVForeverDB.settingsVersion == ns.SETTINGS_VERSION)
XIVForeverDB = { soundAccept = "decide", plateEnemyBar = "hurt", settingsVersion = 2 }
ns.dropDefaults()
check("version 3 drops the enemies' old HP gauge default, When hurt, and keeps the version 2 pick",
    XIVForeverDB.plateEnemyBar == nil and XIVForeverDB.soundAccept == "decide")
XIVForeverDB = { partyPets = "none", settingsVersion = 5 }
ns.dropDefaults()
check("version 6 lists your pet unless None is picked after it", XIVForeverDB.partyPets == nil and ns.setting("partyPets") == "mine")
ns.store("partyPets", "none")
ns.dropDefaults()
check("and that pick stays", XIVForeverDB.partyPets == "none")

XIVForeverDB = { talkAt = "TOP", talkX = 12, talkY = -40, settingsVersion = 10 }
ns.dropDefaults()
check("version 11 gives yells their own place, starting where you had the text box", ns.setting("yellAt") == "TOP"
    and ns.setting("yellX") == 12 and ns.setting("yellY") == -40 and XIVForeverDB.yellScale == nil)

XIVForeverDB = { statusSplit = "split", settingsVersion = 7 }
ns.dropDefaults()
check("version 8 attaches the status bars to the top right corner, stacked", ns.setting("statusSpot") == "TOPRIGHT"
    and ns.setting("statusOtherSpot") == "under" and ns.setting("statusDebuffsSpot") == "under")
XIVForeverDB = { statusY = -90, statusDebuffsX = -280, statusOtherAt = "BOTTOMLEFT", statusOtherY = 40, settingsVersion = 7 }
ns.dropDefaults()
check("bars moved before it stay where they were", ns.setting("statusX") == -350 and ns.setting("statusY") == -90
    and ns.setting("statusDebuffsX") == -280 and ns.setting("statusDebuffsY") == -120
    and ns.setting("statusOtherX") == -350 and ns.setting("statusOtherY") == 40 and ns.setting("statusSpot") == "own"
    and ns.setting("statusOtherSpot") == "own" and ns.setting("statusDebuffsSpot") == "own")
XIVForeverDB = { statusScale = 120, statusX = -420, statusY = -84, statusDebuffsScale = 120, statusDebuffsX = -420,
    statusDebuffsY = -144, settingsVersion = 7 }
ns.dropDefaults()
check("bars that only grew take the corner as well", ns.setting("statusSpot") == "TOPRIGHT" and XIVForeverDB.statusX == nil
    and XIVForeverDB.statusY == nil and ns.setting("statusDebuffsSpot") == "under" and XIVForeverDB.statusDebuffsX == nil)
XIVForeverDB = { statusFill = "left", settingsVersion = 7 }
ns.dropDefaults()
check("and bars that ran rightward keep their place", ns.setting("statusSpot") == "own" and ns.setting("statusX") == -350
    and ns.setting("statusY") == -70 and ns.setting("statusFill") == "left")

XIVForeverDB = { soundWindow_bags = "none", settingsVersion = 9 }
ns.dropDefaults()
check("version 10 moves silent bags to the bags' own sounds", XIVForeverDB.sound_bags == "none"
    and XIVForeverDB.sound_bagsClose == "none" and XIVForeverDB.soundWindow_bags == nil)

XIVForeverDB = { menu = { section = "UI Settings" }, settingsVersion = ns.SETTINGS_VERSION }
XIVForeverCharDB = { crossbar = { sets = { [1] = { "slot" } } } }
set("gamePreset", "wow")
check("a preset puts the game's settings on the temporary layer", temps.GamePadTurnWithCamera ~= nil
    and cvars.GamePadTurnWithCamera == original.GamePadTurnWithCamera)
XIVForeverDB.gameSaved = { cameraSmoothStyle = "2" }
cvars.cameraSmoothStyle = "1"
set("statusSort", "name")
set("xhbAlways", false)
ns.Controls.assign("xhbLeft", 1, "PADLSHOULDER")

local resetRow = nil
for _, entry in ipairs(schema.list) do
    if entry.id == "resetAll" then
        resetRow = entry
    end
end
combat = true
resetRow.optionsRun()
check("Reset all waits out a fight", not options.resetArmed() and #said == 1 and reloads == 0)
combat = false
resetRow.optionsRun()
check("in the Options window the first click only asks for a second", options.resetArmed() and reloads == 0 and #said == 2
    and said[2]:find("click Reset again within 5 seconds", 1, true) ~= nil and XIVForeverDB.statusSort == "name")
check("the menu asks in its own box instead, so the row's button always says Reset", schema.button(resetRow) == "Reset"
    and resetRow.ask ~= nil)
clock = 6
check("5 seconds later the first click has lapsed", not options.resetArmed())
resetRow.optionsRun()
check("so the next click asks again", options.resetArmed() and reloads == 0)
clock = 9
resetRow.optionsRun()
local left = {}
for key in pairs(XIVForeverDB) do
    if ns.DEFAULTS[key] ~= nil then
        left[#left + 1] = key
    end
end
check("accepting clears every setting", #left == 0 and ns.setting("statusSort") == "time" and ns.setting("gamePreset") == "legacy")
check("and takes the game's settings off the temporary layer", next(temps) == nil
    and cvars.GamePadTurnWithCamera == original.GamePadTurnWithCamera)
check("and puts back a value an earlier version saved", cvars.cameraSmoothStyle == "2" and XIVForeverDB.gameSaved == nil)
check("the menu's place and the cross hotbar slots stay", XIVForeverDB.menu.section == "UI Settings"
    and XIVForeverCharDB.crossbar.sets[1][1] == "slot")
check("moved trigger buttons go back through the pad, so the game's modifier emulation follows",
    #applied == 1 and applied[1] == "PADLTRIGGER" and XIVForeverDB.bind_xhbLeft == nil)
check("then the interface reloads", reloads == 1)

clock = 20
SlashCmdList.XIVFOREVER("reset")
check("/xiv reset asks to be typed again", reloads == 1 and said[#said]:find("type /xiv reset again", 1, true) ~= nil)
SlashCmdList.XIVFOREVER("reset")
check("and resets the second time", reloads == 2)

do
    local laidOut, toggled = 0, 0
    local windowWas = ns.MapWindow
    ns.MapWindow = { relayout = function() laidOut = laidOut + 1 end, toggle = function() toggled = toggled + 1 end }
    SlashCmdList.XIVFOREVER("map journal")
    check("/xiv map journal hides the Journal beside the map", XIVForeverDB.mapLog == false and laidOut == 1 and toggled == 0
        and said[#said]:find("Journal beside the map: off.", 1, true) ~= nil)
    SlashCmdList.XIVFOREVER("map Journal")
    check("and shows it again, back at the default", XIVForeverDB.mapLog == nil and laidOut == 2
        and said[#said]:find("Journal beside the map: on.", 1, true) ~= nil)
    SlashCmdList.XIVFOREVER("map")
    check("/xiv map alone still opens the map", toggled == 1 and laidOut == 2)
    ns.MapWindow = windowWas
end

local lent = { GossipFrequency = 2, StopOnAccept = true }
ns.borrow(lent, "GossipFrequency", 1)
ns.borrow(lent, "GossipFrequency", 4)
check("another addon's setting can be borrowed", lent.GossipFrequency == 4)
ns.giveBack(lent, "GossipFrequency")
check("and given back as it was before the first loan", lent.GossipFrequency == 2)
ns.borrow(lent, "StopOnAccept", false)
lent.StopOnAccept = "theirs"
ns.giveBack(lent, "StopOnAccept")
check("a value the player changed in the other addon meanwhile is kept", lent.StopOnAccept == "theirs")
ns.borrow(lent, "GossipFrequency", 1)
fire("PLAYER_LOGOUT")
check("logging out or reloading hands every loan back, so the other addon never saves ours", lent.GossipFrequency == 2)

if failed then
    print("SOME FAILED")
    os.exit(1)
end
print("ALL PASSED")
