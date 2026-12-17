local dir = arg[1]
local failed = false

local function check(label, ok)
    print((ok and "ok   " or "FAIL ") .. label)
    if not ok then
        failed = true
    end
end

local now = 0
local zoom = 15
local temps = {}
local saved = { test_cameraOverShoulder = "0", CameraKeepCharacterCentered = "1", CameraReduceUnexpectedMovement = "0",
    test_cameraTargetFocusInteractEnable = "0", test_cameraTargetFocusInteractStrengthPitch = "0",
    test_cameraTargetFocusInteractStrengthYaw = "0", test_cameraHeadMovementStrength = "1" }
local handlers = {}
local away = false
local moves = 0
local gamepad = true
local settings = { dialogueCamera = true }
local warnings = { EXPERIMENTAL_CVAR_CONFIRMATION_NEEDED = true }
GameEvent = { UnregisterInternalEvent = function(event) warnings[event] = nil end }
XIVForeverDB = {}

GetTime = function() return now end
GetCameraZoom = function() return zoom end
CameraZoomIn = function(d) zoom = zoom - d end
CameraZoomOut = function(d) zoom = zoom + d end
CreateFrame = function()
    local f = { shown = true, scripts = {} }
    function f:Hide() self.shown = false end
    function f:Show() self.shown = true end
    function f:SetScript(k, fn) self.scripts[k] = fn end
    return f
end

local ns = {
    setting = function(key) return settings[key] end,
    on = function(event, fn) handlers[event] = fn end,
    db = function() return XIVForeverDB end,
    readCVar = function(name) return temps[name] ~= nil and tostring(temps[name]) or saved[name] end,
    setTempCVar = function(name, value) temps[name] = value end,
    clearTempCVar = function(name) temps[name] = nil end,
    GameSettings = { gamepad = function() return gamepad end },
    CrossbarView = { stepAway = function(on) away = on end },
    OwnPlate = { moved = function() moves = moves + 1 end },
}
temps.CameraKeepCharacterCentered = "1"
temps.CameraReduceUnexpectedMovement = "0"

assert(loadfile(dir .. "/DialogueCamera.lua"))("XIVForever", ns)
local camera = ns.DialogueCamera
local driver = camera.driver

camera.start()
check("talking lets the camera leave centre, aims it at the NPC and sends the cross hotbar away",
    temps.CameraKeepCharacterCentered == "0" and temps.test_cameraTargetFocusInteractEnable == "1" and away)
check("and zooms in to the talking distance", zoom == camera.ZOOM and XIVForeverDB.dialogueZoom == 15)
check("the game's experimental camera warning is switched off before the camera moves",
    warnings.EXPERIMENTAL_CVAR_CONFIRMATION_NEEDED == nil)
now = 0.5
driver.scripts.OnUpdate(driver)
local half = temps.test_cameraOverShoulder
check("the shoulder eases out", half > 0 and half < camera.SHOULDER and driver.shown)
check("and your own name follows it", moves == 1)
now = 1.2
driver.scripts.OnUpdate(driver)
check("and settles over your shoulder with the focus at full", temps.test_cameraOverShoulder == camera.SHOULDER
    and temps.test_cameraTargetFocusInteractStrengthYaw == camera.FOCUS_YAW and not driver.shown)
camera.start()
check("a second start changes nothing", XIVForeverDB.dialogueZoom == 15)

camera.stop()
check("your own name hears the camera go back", moves == 3)
check("ending puts the gamepad's own values back and drops ours", temps.CameraKeepCharacterCentered == "1"
    and temps.CameraReduceUnexpectedMovement == "0" and temps.test_cameraOverShoulder == nil
    and temps.test_cameraTargetFocusInteractEnable == nil)
check("and zooms back out, with the hotbar back", zoom == 15 and not away and XIVForeverDB.dialogueZoom == nil)

gamepad = false
zoom = 3
camera.start()
check("a camera already closer stays where it is", zoom == 3)
camera.stop()
check("without a gamepad no value of ours stays", temps.CameraKeepCharacterCentered == nil)

settings.dialogueCamera = false
camera.start()
check("with Camera off nothing moves", not camera.active and temps.CameraKeepCharacterCentered == nil)

XIVForeverDB.dialogueZoom = 12
temps.test_cameraOverShoulder = 1.5
warnings.EXPERIMENTAL_CVAR_CONFIRMATION_NEEDED = true
handlers.PLAYER_LOGIN()
check("a reload in the middle of a talk puts the camera back, with no warning", zoom == 12
    and temps.test_cameraOverShoulder == nil and XIVForeverDB.dialogueZoom == nil
    and warnings.EXPERIMENTAL_CVAR_CONFIRMATION_NEEDED == nil)

print(failed and "SOME FAILED" or "ALL PASSED")
os.exit(failed and 1 or 0)
