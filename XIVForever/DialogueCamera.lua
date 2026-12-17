local _, xiv = ...

local camera = {}
xiv.DialogueCamera = camera

camera.ZOOM = 4
camera.SHOULDER = 1.5
camera.FOCUS_PITCH = 1
camera.FOCUS_YAW = 1
camera.EASE = 1
camera.HOLD = {
    CameraKeepCharacterCentered = "0",
    CameraReduceUnexpectedMovement = "0",
    test_cameraTargetFocusInteractEnable = "1",
    test_cameraHeadMovementStrength = "0",
}
camera.EASED = { "test_cameraOverShoulder", "test_cameraTargetFocusInteractStrengthPitch",
    "test_cameraTargetFocusInteractStrengthYaw" }
camera.GAMEPAD = { CameraKeepCharacterCentered = "1", CameraReduceUnexpectedMovement = "0" }
camera.WARNING = "EXPERIMENTAL_CVAR_CONFIRMATION_NEEDED"

camera.active = false
camera.started = 0
camera.from = 0
camera.driver = CreateFrame("Frame")
camera.driver:Hide()

local function ease(t)
    return math.sin(math.min(1, t / camera.EASE) * math.pi / 2)
end

camera.driver:SetScript("OnUpdate", function(self)
    local e = ease(GetTime() - camera.started)
    xiv.setTempCVar("test_cameraOverShoulder", camera.from + (camera.SHOULDER - camera.from) * e)
    xiv.setTempCVar("test_cameraTargetFocusInteractStrengthPitch", camera.FOCUS_PITCH * e)
    xiv.setTempCVar("test_cameraTargetFocusInteractStrengthYaw", camera.FOCUS_YAW * e)
    xiv.OwnPlate.moved()
    if e >= 1 then
        self:Hide()
    end
end)

local function release(name)
    local value = camera.GAMEPAD[name]
    if value and xiv.GameSettings.gamepad() then
        xiv.setTempCVar(name, value)
        return
    end
    xiv.clearTempCVar(name)
end

local function zoomTo(goal)
    local now = GetCameraZoom()
    if now > goal then
        CameraZoomIn(now - goal)
    elseif now < goal then
        CameraZoomOut(goal - now)
    end
end

local function restore(zoom)
    camera.driver:Hide()
    for name in pairs(camera.HOLD) do
        release(name)
    end
    for _, name in ipairs(camera.EASED) do
        release(name)
    end
    xiv.OwnPlate.moved()
    zoomTo(zoom)
end

function camera.start()
    if camera.active or not xiv.setting("dialogueCamera") then
        return
    end
    camera.active = true
    GameEvent.UnregisterInternalEvent(camera.WARNING)
    local zoom = GetCameraZoom()
    xiv.db().dialogueZoom = zoom
    camera.from = tonumber(xiv.readCVar("test_cameraOverShoulder")) or 0
    for name, value in pairs(camera.HOLD) do
        xiv.setTempCVar(name, value)
    end
    camera.started = GetTime()
    camera.driver:Show()
    if zoom > camera.ZOOM then
        zoomTo(camera.ZOOM)
    end
    xiv.CrossbarView.stepAway(true)
end

function camera.stop()
    if not camera.active then
        return
    end
    camera.active = false
    local db = xiv.db()
    restore(db.dialogueZoom)
    db.dialogueZoom = nil
    xiv.CrossbarView.stepAway(false)
end

xiv.on("PLAYER_LOGIN", function()
    local db = xiv.db()
    if db.dialogueZoom then
        GameEvent.UnregisterInternalEvent(camera.WARNING)
        restore(db.dialogueZoom)
        db.dialogueZoom = nil
    end
end)
