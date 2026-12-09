local dir = arg[1]
local handlers = {}
local combat = false
local style = 1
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
local temps = {}
local saves = 0
C_CVar = {
    GetCVar = function(name) return temps[name] or cvars[name] end,
    SetCVar = function(name, value) cvars[name] = tostring(value) saves = saves + 1 end,
    SetTempCVar = function(name, value) temps[name] = tostring(value) end,
}
InputUtil = { GetCurrentInterfaceStyle = function() return style end }
Enum = { InputDeviceInterfaceType = { Mkb = 0, Gamepad = 1 } }
local TREES = {
    MAGE = { 237, 8, 6 }, WARRIOR = { 26, 256, 257 }, PALADIN = { 594, 267, 184 }, PRIEST = { 613, 56, 78 },
    ROGUE = { 253, 38, 39 }, DRUID = { 574, 134, 573 }, SHAMAN = { 375, 373, 374 },
}
local class, points = "MAGE", { 0, 31, 0 }
local place, groupRole = "none", "NONE"
UnitClass = function() return "Class", class end
C_SpecializationInfo = {
    GetActiveSpecGroup = function() return 1 end,
    GetCombatConfigIDForSpecGroup = function(group) return points and 40 + group or nil end,
}
C_Traits = {
    GetConfigInfo = function(configID) return { ID = configID, treeIDs = { 1000 } } end,
    GetGroupDisplayInfoByTreeID = function()
        local groups = {}
        for i, line in ipairs(TREES[class]) do
            groups[i] = { groupID = 11000 + i, treeID = 1000, skillLineID = line, orderIndex = i - 1 }
        end
        return groups
    end,
    GetGroupCurrencyInfo = function(_, ids)
        local infos = {}
        for i, id in ipairs(ids) do
            infos[i] = { traitNodeGroupID = id, currencyInfos = { { spent = points[id - 11000] } } }
        end
        return infos
    end,
}
IsInInstance = function() return place ~= "none", place end
UnitGroupRolesAssigned = function() return groupRole end
InCombatLockdown = function() return combat end
C_Timer = { After = function(_, fn) timers[#timers + 1] = fn end }
GetTime = function() return 0 end
securecallfunction = function(fn, ...) return fn(...) end
CreateFrame = function()
    local frame = {}
    function frame:RegisterEvent(event) handlers[event] = true end
    function frame:SetScript(_, fn)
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
local function talents(who, spent)
    class, points = who, spent
    fire("TRAIT_CONFIG_UPDATED", 41)
end
local function flush()
    local list = timers
    timers = {}
    for _, fn in ipairs(list) do fn() end
end
local ns = {}
ns.Nameplates = { GROUPS = {} }
ns.FlyText = { LOOKS = { dealt = { glow = { 1, 0.45, 0.1 } }, taken = { glow = { 0.9, 0.12, 0.1 } },
    healed = { glow = { 0.3, 0.9, 0.25 } } } }
ns.loadFont = function() return true end
ns.watchFonts = function() end
for _, file in ipairs({ "Core.lua", "Appearance.lua", "Layout.lua", "GameSettings.lua", "Schema.lua" }) do
    local chunk = assert(loadfile(dir .. "/" .. file))
    chunk("XIVForever", ns)
end
local schema = ns.Schema
local function set(key, value) return schema.set(schema.byKey[key], value) end
local failed = false
local function check(label, cond) print((cond and "ok   " or "FAIL ") .. label) if not cond then failed = true end end

XIVForeverDB = {}
fire("PLAYER_ENTERING_WORLD")
flush()
check("off by default: nothing is written", saves == 0 and next(temps) == nil)

set("gamePreset", "legacy")
check("the Legacy preset uses Auto: a mage runs where the stick points and faces forward in combat", XIVForeverDB.gameMovement == nil
    and ns.setting("gameMoveAngleCombat") == 0 and ns.setting("gameTurnWithCamera") == 1)
check("and turns the camera pivot on", cvars.CameraFollowOnStick == "1" and cvars.GamepadCameraFollowOnStick == "1")
check("speeds are written in the game's units", cvars.GamePadCameraYawSpeed == "1.3" and cvars.CameraFollowGamepadAdjustDelay == "0.25")
check("targeting goes on the gamepad's temp layer", temps.SoftTargetEnemy == "1" and temps.TargetEnemyAttacker == "1" and cvars.SoftTargetEnemy == "1")
check("the game's own values are kept for later", XIVForeverDB.gameSaved.GamePadTurnWithCamera == "3" and XIVForeverDB.gameSaved.CameraFollowOnStick == "0")
check("auto-adjustment is left alone while the pivot is on", cvars.cameraSmoothStyle == "4")
check("the preset stays named", XIVForeverDB.gamePreset == "legacy")

talents("WARRIOR", { 5, 0, 31 })
check("Auto: a Protection warrior backpedals in combat", ns.setting("gameMoveAngle") == 0 and ns.setting("gameMoveAngleCombat") == 180
    and ns.setting("gameTurnWithCamera") == 1)
check("changing talents keeps the preset and movement type named", XIVForeverDB.gamePreset == "legacy" and XIVForeverDB.gameMovement == nil)
talents("WARRIOR", { 31, 5, 15 })
check("Auto: an Arms warrior uses plain 360", ns.setting("gameMoveAngleCombat") == 0 and ns.setting("gameTurnWithCamera") == 0)
talents("PALADIN", { 10, 31, 10 })
check("Auto: a Protection paladin backpedals in combat", ns.setting("gameMoveAngleCombat") == 180)
talents("PALADIN", { 31, 10, 10 })
check("Auto: a Holy paladin faces forward in combat only", ns.setting("gameMoveAngleCombat") == 0 and ns.setting("gameTurnWithCamera") == 1)
talents("PRIEST", { 0, 0, 31 })
check("Auto: a Shadow priest counts as ranged", ns.setting("gameTurnWithCamera") == 1)
talents("ROGUE", { 31, 5, 0 })
check("Auto: melee damage uses plain 360", ns.setting("gameMoveAngleCombat") == 0 and ns.setting("gameTurnWithCamera") == 0)
talents("SHAMAN", { 31, 0, 5 })
check("Auto: an Elemental shaman counts as ranged", ns.setting("gameTurnWithCamera") == 1)
talents("SHAMAN", { 5, 31, 0 })
check("Auto: an Enhancement shaman counts as melee", ns.setting("gameTurnWithCamera") == 0)
talents("SHAMAN", { 0, 5, 31 })
check("Auto: a Restoration shaman counts as a healer", ns.setting("gameTurnWithCamera") == 1)
talents("DRUID", { 31, 0, 0 })
check("Auto: a Balance druid counts as ranged", ns.setting("gameTurnWithCamera") == 1)
talents("DRUID", { 0, 31, 0 })
check("Auto: a Feral druid counts as melee", ns.setting("gameTurnWithCamera") == 0 and ns.setting("gameMoveAngleCombat") == 0)
talents("DRUID", { 0, 5, 31 })
check("Auto: a Restoration druid counts as a healer", ns.setting("gameMoveAngleCombat") == 0 and ns.setting("gameTurnWithCamera") == 1)
talents("MAGE", { 0, 0, 0 })
check("Auto: no talents yet goes by class", ns.setting("gameTurnWithCamera") == 1)
talents("WARRIOR", nil)
check("Auto: no talent tree loaded yet goes by class", ns.setting("gameTurnWithCamera") == 0)

talents("ROGUE", { 31, 5, 0 })
place, groupRole = "party", "TANK"
fire("PLAYER_ENTERING_WORLD")
check("Auto: the dungeon role is off by default", ns.setting("gameMoveAngleCombat") == 0 and XIVForeverDB.gameMovementRole == nil)
set("gameMovementRole", true)
check("Auto: in a dungeon, a rogue who joined as a tank backpedals", ns.setting("gameMoveAngleCombat") == 180)
combat = true
groupRole = "HEALER"
fire("PLAYER_ROLES_ASSIGNED")
check("Auto: a role change mid-fight leaves movement alone", ns.setting("gameMoveAngleCombat") == 180)
combat = false
fire("PLAYER_REGEN_ENABLED")
check("and applies once the fight ends", ns.setting("gameMoveAngleCombat") == 0 and ns.setting("gameTurnWithCamera") == 1)
groupRole = "TANK"
fire("PLAYER_ROLES_ASSIGNED")
check("Auto: a role change out of a fight follows at once", ns.setting("gameMoveAngleCombat") == 180)
groupRole = "DAMAGER"
fire("PLAYER_ROLES_ASSIGNED")
check("Auto: a damage role goes by talents", ns.setting("gameTurnWithCamera") == 0)
place, groupRole = "raid", "TANK"
fire("PLAYER_ENTERING_WORLD")
check("Auto: raids use the group role too", ns.setting("gameMoveAngleCombat") == 180)
set("gameMovementRole", false)
check("Auto: with the group role off, talents decide", ns.setting("gameMoveAngleCombat") == 0 and ns.setting("gameTurnWithCamera") == 0)
set("gameMovementRole", true)
place = "none"
fire("PLAYER_ENTERING_WORLD")
check("Auto: outside dungeons the group role is ignored", ns.setting("gameMoveAngleCombat") == 0 and ns.setting("gameTurnWithCamera") == 0)
place, groupRole = "party", "NONE"
fire("PLAYER_ENTERING_WORLD")
check("Auto: a dungeon with no role picked goes by talents", ns.setting("gameTurnWithCamera") == 0)
place = "none"
fire("PLAYER_ENTERING_WORLD")
check("the dungeon role row is on while Movement type is Auto", schema.byKey.gameMovementRole.needs() == nil)
set("gameMovement", "facing")
check("360 Face Forward turns you with the camera always", ns.setting("gameTurnWithCamera") == 2 and ns.setting("gameMoveAngleCombat") == 0)
set("gameMovement", "tank")
check("Tank backpedals in combat", ns.setting("gameMoveAngleCombat") == 180)
check("out of a fight Tank writes its out-of-fight angle to both strafe angles and turns with the camera only when moving",
    cvars.GamePadFaceMovementMaxAngle == "0" and cvars.GamePadFaceMovementMaxAngleCombat == "0" and cvars.GamePadTurnWithCamera == "0")
fire("PLAYER_REGEN_DISABLED")
check("a fight starting writes the fight's angle to both and always turns with the camera, so the game's own combat switch doesn't matter",
    cvars.GamePadFaceMovementMaxAngle == "180" and cvars.GamePadFaceMovementMaxAngleCombat == "180" and cvars.GamePadTurnWithCamera == "2")
fire("PLAYER_REGEN_ENABLED")
check("and the fight ending writes the out-of-fight values back", cvars.GamePadFaceMovementMaxAngle == "0"
    and cvars.GamePadFaceMovementMaxAngleCombat == "0" and cvars.GamePadTurnWithCamera == "0")
set("gameTurnWithCamera", 3)
check("moving, fighting or casting turns with the camera only when moving out of a fight", cvars.GamePadTurnWithCamera == "0")
fire("PLAYER_REGEN_DISABLED")
check("and always in one", cvars.GamePadTurnWithCamera == "2")
fire("PLAYER_REGEN_ENABLED")
set("gameMovement", "tank")
check("the dungeon role row is off for other movement types", schema.byKey.gameMovementRole.needs() ~= nil)
place, groupRole = "party", "HEALER"
fire("PLAYER_ENTERING_WORLD")
check("a chosen movement type ignores the dungeon role", ns.setting("gameMoveAngleCombat") == 180)
place, groupRole = "none", "NONE"

set("gameYawSpeed", 150)
check("changing a setting writes it", cvars.GamePadCameraYawSpeed == "1.5")
check("and turns the preset to Custom", XIVForeverDB.gamePreset == "custom")

set("gamePreset", "standard")
check("the Standard preset strafes through Custom", XIVForeverDB.gameMovement == "custom" and cvars.GamePadFaceMovementMaxAngle == "180"
    and ns.setting("gameTurnWithCamera") == 2)
set("gameMoveAngle", 90)
check("a strafe angle of your own turns the movement type to Custom", XIVForeverDB.gameMovement == "custom" and cvars.GamePadFaceMovementMaxAngle == "90")

set("gamePivotOff", true)
check("disabling the pivot lets auto-adjustment apply", cvars.CameraFollowOnStick == "0" and cvars.cameraSmoothStyle == "1")
set("gameCameraY", true)
check("with Y-axis auto-adjustment it levels the height too", cvars.cameraSmoothStyle == "4")

combat = true
set("gameSoftForce", 1)
check("in a fight, targeting waits", temps.SoftTargetForce == "0")
set("gameInvertY", true)
check("camera settings still change in a fight", cvars.gamepadInvertPitch == "1")
combat = false
fire("PLAYER_REGEN_ENABLED")
check("after the fight the targeting change lands", temps.SoftTargetForce == "1")

combat = true
set("gamePreset", "off")
set("gamePreset", "legacy")
combat = false
fire("PLAYER_REGEN_ENABLED")
check("turning the preset off and on again in a fight keeps it on after the fight", XIVForeverDB.gameSaved ~= nil
    and cvars.CameraFollowOnStick == "1")

style = 0
set("gameSoftEnemy", 3)
check("with keyboard and mouse, the gamepad's temp layer is left alone", temps.SoftTargetEnemy == "1")
style = 1
fire("INPUT_DEVICE_INTERFACE_TRANSITION", 1, 0)
flush()
check("back on the gamepad, it is applied after the game's own setup", temps.SoftTargetEnemy == "3")

set("gamePreset", "off")
check("Off puts back the game's values", cvars.GamePadTurnWithCamera == "3" and cvars.GamePadFaceMovementMaxAngleCombat == "105" and cvars.CameraFollowOnStick == "0" and cvars.GamePadCameraYawSpeed == "1.3")
check("and the gamepad's own temp values", temps.SoftTargetEnemy == "1" and temps.SoftTargetForce == "0" and temps.CameraFollowYawSpeed == "1")
check("and forgets what it kept", XIVForeverDB.gameSaved == nil)
local before = saves
fire("PLAYER_ENTERING_WORLD")
flush()
check("while off, logging in writes nothing", saves == before)

set("gamePreset", "wow")
check("Standard WoW uses the game's gamepad movement", ns.setting("gameMoveAngleCombat") == 105 and ns.setting("gameTurnWithCamera") == 3 and cvars.CameraFollowOnStick == "0")

XIVForeverDB.gameMovement = "standard"
fire("ADDON_LOADED", "XIVForever")
check("a saved Standard Type movement becomes Custom, keeping its angles", XIVForeverDB.gameMovement == "custom")
XIVForeverDB.gameMovement = "wow"
fire("ADDON_LOADED", "XIVForever")
check("and so does a saved Default movement", XIVForeverDB.gameMovement == "custom")

print(failed and "SOME FAILED" or "ALL PASSED")
if failed then
    os.exit(1)
end
