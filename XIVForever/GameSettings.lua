local _, xiv = ...

local game = {}
xiv.GameSettings = game


game.MOVEMENT = {
    tank = { gameMoveAngle = 0, gameMoveAngleCombat = 180, gameTurnWithCamera = 1 },
    legacy = { gameMoveAngle = 0, gameMoveAngleCombat = 0, gameTurnWithCamera = 0 },
    facing = { gameMoveAngle = 0, gameMoveAngleCombat = 0, gameTurnWithCamera = 2 },
}

game.AUTO_FACING = { gameMoveAngle = 0, gameMoveAngleCombat = 0, gameTurnWithCamera = 1 }
game.RANGED_CLASS = { MAGE = true, WARLOCK = true, PRIEST = true, HUNTER = true }
game.RANGED_LINE = { [375] = true, [574] = true }
game.ROLE_PLACES = { party = true, raid = true }
game.RETIRED_MOVEMENT = { standard = "custom", wow = "custom" }

game.PRESETS = {
    legacy = {
        gameMovement = "auto", gameFaceMount = true, gameRunThreshold = 50,
        gameYawSpeed = 130, gamePitchSpeed = 100, gamePivotOff = false, gamePivotDelay = 25, gamePivotSpeed = 100,
        gameFullAuto = true, gameAutoTarget = true, gameAutoPriority = 1, gameTargetType = 1,
        gameSoftEnemy = 1, gameSoftFriend = 0, gameSoftForce = 0, gameCombatLock = 0,
        gameKeepAttack = true, gameSelfCast = true, gameGroundCursor = 2,
    },
    standard = {
        gameMovement = "custom", gameMoveAngle = 180, gameMoveAngleCombat = 180, gameTurnWithCamera = 2,
        gameFaceMount = true, gameRunThreshold = 50,
        gameYawSpeed = 130, gamePitchSpeed = 100, gamePivotOff = true, gameCameraAdjust = "moving", gameCameraY = false,
        gameFullAuto = true, gameAutoTarget = true, gameAutoPriority = 1, gameTargetType = 1,
        gameSoftEnemy = 1, gameSoftFriend = 0, gameSoftForce = 0, gameCombatLock = 0,
        gameKeepAttack = true, gameSelfCast = true, gameGroundCursor = 2,
    },
    wow = {
        gameMovement = "custom", gameMoveAngle = 0, gameMoveAngleCombat = 105, gameTurnWithCamera = 3,
        gameRunThreshold = 50, gameYawSpeed = 130, gamePitchSpeed = 100,
        gamePivotOff = true, gamePivotSpeed = 100,
        gameFullAuto = true, gameAutoTarget = true, gameAutoPriority = 1,
        gameSoftEnemy = 1, gameSoftFriend = 0, gameSoftForce = 0,
    },
}

game.BLIZZARD = {
    CameraFollowYawSpeed = "1",
    TargetEnemyAttacker = "1",
    TargetAutoEnemy = "1",
    TargetAutoFriend = "1",
    SoftTargetEnemyArc = "1",
    SoftTargetEnemy = "1",
    SoftTargetFriend = "0",
    SoftTargetForce = "0",
}

game.MOVE_KEYS = { gameMoveAngle = true, gameMoveAngleCombat = true, gameTurnWithCamera = true }
game.TURN_OUT_OF_FIGHT = { [0] = 0, [1] = 0, [2] = 2, [3] = 0 }
game.TURN_IN_FIGHT = { [0] = 0, [1] = 2, [2] = 2, [3] = 2 }
game.fighting = false

game.SMOOTH = { moving = 1, always = 2, never = 0 }

local function smoothStyle(value)
    if value == "moving" and xiv.setting("gameCameraY") then
        return "4"
    end
    return tostring(game.SMOOTH[value] or 1)
end

local function pivotOff()
    return xiv.setting("gamePivotOff") and true or false
end

local function moveAngle()
    return tostring(xiv.setting(game.fighting and "gameMoveAngleCombat" or "gameMoveAngle"))
end

local function turnWithCamera(value)
    local turns = game.fighting and game.TURN_IN_FIGHT or game.TURN_OUT_OF_FIGHT
    return tostring(turns[value])
end

game.CVARS = {
    { key = "gameMoveAngle", cvars = { "GamePadFaceMovementMaxAngle", "GamePadFaceMovementMaxAngleCombat" }, value = moveAngle,
        fight = true, switch = true },
    { key = "gameTurnWithCamera", cvars = { "GamePadTurnWithCamera" }, value = turnWithCamera, fight = true, switch = true },
    { key = "gameFaceMount", cvars = { "GamePadFaceMovementMount", "GamePadFaceMovementSwimming", "GamePadFaceMovementFreeFlying" } },
    { key = "gameRunThreshold", cvars = { "GamePadRunThreshold" }, scale = 0.01, fight = true },
    { key = "gameYawSpeed", cvars = { "GamePadCameraYawSpeed" }, scale = 0.01, fight = true },
    { key = "gamePitchSpeed", cvars = { "GamePadCameraPitchSpeed" }, scale = 0.01, fight = true },
    { key = "gameInvertX", cvars = { "gamepadInvertYaw" }, fight = true },
    { key = "gameInvertY", cvars = { "gamepadInvertPitch" }, fight = true },
    { key = "gameMaxZoom", cvars = { "cameraDistanceMaxZoomFactor" }, scale = 0.01, fight = true },
    { key = "gamePivotOff", cvars = { "CameraFollowOnStick", "GamepadCameraFollowOnStick" }, flip = true, fight = true },
    { key = "gamePivotDelay", cvars = { "CameraFollowGamepadAdjustDelay" }, scale = 0.01, fight = true },
    { key = "gamePivotSpeed", cvars = { "CameraFollowYawSpeed" }, scale = 0.01, temp = true, fight = true },
    { key = "gameCameraAdjust", cvars = { "cameraSmoothStyle" }, value = smoothStyle, when = pivotOff, fight = true },
    { key = "gameFullAuto", cvars = { "TargetEnemyAttacker" }, temp = true },
    { key = "gameAutoTarget", cvars = { "TargetAutoEnemy", "TargetAutoFriend" }, temp = true },
    { key = "gameAutoPriority", cvars = { "SoftTargetEnemyArc" }, temp = true },
    { key = "gameTargetType", cvars = { "TargetNearestUseNew" } },
    { key = "gameSoftEnemy", cvars = { "SoftTargetEnemy" }, temp = true },
    { key = "gameSoftFriend", cvars = { "SoftTargetFriend" }, temp = true },
    { key = "gameSoftForce", cvars = { "SoftTargetForce" }, temp = true },
    { key = "gameCombatLock", cvars = { "TargetPriorityCombatLock" } },
    { key = "gameKeepAttack", cvars = { "stopAutoAttackOnTargetChange" }, flip = true },
    { key = "gameSelfCast", cvars = { "autoSelfCast" } },
    { key = "gameGroundCursor", cvars = { "GamePadCursorForTargeting" } },
}

game.pending = false
game.pendingStop = false
game.guard = false
game.guardMove = false

function game.gamepad()
    return InputUtil.GetCurrentInterfaceStyle() == Enum.InputDeviceInterfaceType.Gamepad
end

function game.managed()
    return xiv.setting("gamePreset") ~= "off"
end

local function cvarValue(entry, value)
    if entry.value then
        return entry.value(value)
    end
    if type(value) == "boolean" then
        if entry.flip then
            value = not value
        end
        return value and "1" or "0"
    end
    if entry.scale then
        value = value * entry.scale
    end
    return tostring(value)
end

local function remember(name, current)
    local db = xiv.db()
    if type(db.gameSaved) ~= "table" then
        db.gameSaved = {}
    end
    if db.gameSaved[name] == nil then
        db.gameSaved[name] = current
    end
end

local function write(name, value, temp)
    local current = C_CVar.GetCVar(name)
    if current == nil then
        return
    end
    if temp then
        C_CVar.SetTempCVar(name, value)
        return
    end
    if current == value then
        return
    end
    remember(name, current)
    C_CVar.SetCVar(name, value)
end

local function writeEntry(entry)
    local value = cvarValue(entry, xiv.setting(entry.key))
    for _, name in ipairs(entry.cvars) do
        write(name, value, entry.temp)
    end
end

function game.apply()
    if not game.managed() then
        return
    end
    local gamepad = game.gamepad()
    local fighting = InCombatLockdown()
    game.pendingStop = false
    game.pending = false
    for _, entry in ipairs(game.CVARS) do
        if fighting and not entry.fight then
            game.pending = true
        elseif (gamepad or not entry.temp) and (not entry.when or entry.when()) then
            writeEntry(entry)
        end
    end
end

function game.switchFight(fighting)
    game.fighting = fighting
    if not game.managed() then
        return
    end
    for _, entry in ipairs(game.CVARS) do
        if entry.switch then
            writeEntry(entry)
        end
    end
end

function game.stop()
    if InCombatLockdown() then
        game.pendingStop = true
        return
    end
    game.pendingStop = false
    game.pending = false
    local db = xiv.db()
    if type(db.gameSaved) == "table" then
        for name, value in pairs(db.gameSaved) do
            C_CVar.SetCVar(name, value)
        end
    end
    db.gameSaved = nil
    if game.gamepad() then
        for name, value in pairs(game.BLIZZARD) do
            C_CVar.SetTempCVar(name, value)
        end
    end
end

local function setKey(key, value)
    xiv.Schema.set(xiv.Schema.byKey[key], value)
end

function game.usePreset(name)
    if name == "off" then
        game.stop()
        return
    end
    local preset = game.PRESETS[name]
    if preset then
        game.guard = true
        for key, value in pairs(preset) do
            setKey(key, value)
        end
        for key, value in pairs(game.movementValues(xiv.setting("gameMovement")) or {}) do
            setKey(key, value)
        end
        game.guard = false
    end
    game.apply()
end

function game.groupRole()
    if not xiv.setting("gameMovementRole") then
        return nil
    end
    local _, place = IsInInstance()
    if not game.ROLE_PLACES[place] then
        return nil
    end
    local role = UnitGroupRolesAssigned("player")
    if role == "NONE" then
        return nil
    end
    return role
end

function game.autoMovement()
    local line = xiv.talentLine()
    local role = game.groupRole() or xiv.TALENT_ROLE[line]
    if role == "TANK" then
        return "tank"
    end
    if role == "HEALER" then
        return "facing"
    end
    local _, class = UnitClass("player")
    if game.RANGED_CLASS[class] or game.RANGED_LINE[line] then
        return "facing"
    end
    return "legacy"
end

function game.movementValues(name)
    if name ~= "auto" then
        return game.MOVEMENT[name]
    end
    local pick = game.autoMovement()
    if pick == "facing" then
        return game.AUTO_FACING
    end
    return game.MOVEMENT[pick]
end

function game.useMovement(name)
    local movement = game.movementValues(name)
    if movement then
        game.guardMove = true
        for key, value in pairs(movement) do
            setKey(key, value)
        end
        game.guardMove = false
    end
    game.changed("gameMovement")
end

function game.changed(key)
    if not game.guard and xiv.setting("gamePreset") ~= "custom" then
        setKey("gamePreset", "custom")
    end
    if game.MOVE_KEYS[key] and not game.guard and not game.guardMove and xiv.setting("gameMovement") ~= "custom" then
        setKey("gameMovement", "custom")
    end
    game.apply()
end

function game.member(key)
    return function()
        game.changed(key)
    end
end

function game.refreshAuto()
    if xiv.setting("gameMovement") ~= "auto" then
        return
    end
    if InCombatLockdown() then
        game.autoPending = true
        return
    end
    game.autoPending = false
    local movement = game.movementValues("auto")
    game.guard = true
    game.guardMove = true
    for key, value in pairs(movement) do
        setKey(key, value)
    end
    game.guardMove = false
    game.guard = false
end

local function soon()
    C_Timer.After(0, game.apply)
end

xiv.onLoad(function()
    local db = xiv.db()
    local now = game.RETIRED_MOVEMENT[db.gameMovement]
    if now then
        db.gameMovement = now
    end
end)

xiv.on("PLAYER_ENTERING_WORLD", function()
    game.fighting = InCombatLockdown()
    game.refreshAuto()
    soon()
end)
xiv.on("TRAIT_CONFIG_LIST_UPDATED", game.refreshAuto)
xiv.on("TRAIT_CONFIG_UPDATED", game.refreshAuto)
xiv.on("PLAYER_TALENT_UPDATE", game.refreshAuto)
xiv.on("ACTIVE_TALENT_GROUP_CHANGED", game.refreshAuto)
xiv.on("PLAYER_ROLES_ASSIGNED", game.refreshAuto)
xiv.on("INPUT_DEVICE_INTERFACE_TRANSITION", soon)
xiv.on("PLAYER_REGEN_DISABLED", function()
    game.switchFight(true)
end)
xiv.on("PLAYER_REGEN_ENABLED", function()
    game.switchFight(false)
    if game.autoPending then
        game.refreshAuto()
    end
    if game.pendingStop then
        game.stop()
    elseif game.pending then
        game.apply()
    end
end)
