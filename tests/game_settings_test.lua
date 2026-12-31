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
    RemoveTempCVar = function(name) temps[name] = nil end,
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
GetInstanceInfo = function() return "", "none", 0, "", 0, 0, false, 0 end
C_Map = { GetBestMapForUnit = function() return nil end }
securecallfunction = function(fn, ...) return fn(...) end
SetOverrideBinding = function() end
ClearOverrideBindings = function() end
local hooks = {}
hooksecurefunc = function(name, fn) hooks[name] = fn end
CreateFrame = function()
    local frame = {}
    function frame:RegisterEvent(event) handlers[event] = true end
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
CLASS_ICON_TCOORDS = {}
for _, class in ipairs({ "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID",
    "DEATHKNIGHT", "MONK", "DEMONHUNTER", "EVOKER" }) do
    CLASS_ICON_TCOORDS[class] = { 0, 0.25, 0, 0.25 }
end
GetLocale = function() return "enUS" end
for _, file in ipairs({ "Core.lua", "Words.lua", "Appearance.lua", "JobIcons.lua", "Layout.lua", "AutoRun.lua", "GameSettings.lua", "Actions.lua", "Controls.lua", "Music.lua", "MapCommand.lua", "GearWeights.lua", "GearEffects.lua", "GearCurves.lua", "GearChoice.lua", "OwnBuffItems.lua", "OwnBuffs.lua", "Schema.lua" }) do
    local chunk = assert(loadfile(dir .. "/" .. file))
    chunk("XIVForever", ns)
end
local schema = ns.Schema
local function set(key, value) return schema.set(schema.byKey[key], value) end
local failed = false
local function check(label, cond) print((cond and "ok   " or "FAIL ") .. label) if not cond then failed = true end end

local function now(name) return temps[name] or cvars[name] end
XIVForeverDB = {}
fire("PLAYER_ENTERING_WORLD")
flush()
check("the XIV Forever preset is on by default, on the temporary layer only", saves == 0 and ns.setting("gameTurnWithCamera") == 1
    and temps.GamePadTurnWithCamera == "0"
    and now("TargetPriorityCombatLock") == "2" and now("CameraFollowOnStick") == "0")
set("gamePreset", "off")
check("Off takes every value off the temporary layer and saves nothing", saves == 0 and temps.GamePadTurnWithCamera == nil
    and temps.TargetPriorityCombatLock == nil and now("CameraFollowOnStick") == "0" and now("GamePadTurnWithCamera") == "3")

set("gamePreset", "legacy")
check("the XIV Forever preset uses Auto: a mage runs where the stick points and faces forward in combat", XIVForeverDB.gameMovement == nil
    and ns.setting("gameMoveAngleCombat") == 0 and ns.setting("gameTurnWithCamera") == 1)
check("and disables the camera pivot", now("CameraFollowOnStick") == "0" and now("GamepadCameraFollowOnStick") == "0")
check("and stays on enemies fighting you", now("TargetPriorityCombatLock") == "2")
check("speeds are written in the game's units", now("GamePadCameraYawSpeed") == "1.3" and now("CameraFollowGamepadAdjustDelay") == "0.25")
check("targeting goes on the gamepad's temp layer", temps.SoftTargetEnemy == "1" and temps.TargetEnemyAttacker == "1" and now("SoftTargetEnemy") == "1")
check("the game's saved values never change", saves == 0 and cvars.GamePadTurnWithCamera == "3" and cvars.CameraFollowOnStick == "0"
    and XIVForeverDB.gameSaved == nil)
check("with the pivot disabled, auto-adjustment applies while moving", now("cameraSmoothStyle") == "1")
check("the preset stays named", ns.setting("gamePreset") == "legacy")

talents("WARRIOR", { 5, 0, 31 })
check("Auto: a Protection warrior backpedals in combat", ns.setting("gameMoveAngle") == 0 and ns.setting("gameMoveAngleCombat") == 180
    and ns.setting("gameTurnWithCamera") == 1)
check("changing talents keeps the preset and movement type named", ns.setting("gamePreset") == "legacy" and XIVForeverDB.gameMovement == nil)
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
    now("GamePadFaceMovementMaxAngle") == "0" and now("GamePadFaceMovementMaxAngleCombat") == "0" and now("GamePadTurnWithCamera") == "0")
fire("PLAYER_REGEN_DISABLED")
check("a fight starting writes the fight's angle to both and always turns with the camera, so the game's own combat switch doesn't matter",
    now("GamePadFaceMovementMaxAngle") == "180" and now("GamePadFaceMovementMaxAngleCombat") == "180" and now("GamePadTurnWithCamera") == "2")
fire("PLAYER_REGEN_ENABLED")
check("and the fight ending writes the out-of-fight values back", now("GamePadFaceMovementMaxAngle") == "0"
    and now("GamePadFaceMovementMaxAngleCombat") == "0" and now("GamePadTurnWithCamera") == "0")
check("the fight switches only touch the temporary layer", saves == 0 and cvars.GamePadFaceMovementMaxAngle == "0"
    and cvars.GamePadTurnWithCamera == "3")
set("gameTurnWithCamera", 3)
check("moving, fighting or casting turns with the camera only when moving out of a fight", now("GamePadTurnWithCamera") == "0")
fire("PLAYER_REGEN_DISABLED")
check("and always in one", now("GamePadTurnWithCamera") == "2")
fire("PLAYER_REGEN_ENABLED")
hooks.ToggleAutoRun()
check("auto-run turns you with the camera, so the right stick steers it", now("GamePadTurnWithCamera") == "2")
fire("PLAYER_STOPPED_MOVING")
check("stopping goes back to turning only when moving", now("GamePadTurnWithCamera") == "0")
hooks.StartAutoRun()
fire("PLAYER_REGEN_DISABLED")
fire("PLAYER_REGEN_ENABLED")
check("a fight during auto-run keeps the steering", now("GamePadTurnWithCamera") == "2")
hooks.StopAutoRun()
check("the stop binding ends it too", now("GamePadTurnWithCamera") == "0")
set("gameTurnWithCamera", 0)
fire("PLAYER_REGEN_DISABLED")
hooks.ToggleAutoRun()
check("auto-run steers in a fight even with When moving", now("GamePadTurnWithCamera") == "2")
fire("PLAYER_STOPPED_MOVING")
check("and stopping goes back to When moving", now("GamePadTurnWithCamera") == "0")
fire("PLAYER_REGEN_ENABLED")
set("gameTurnWithCamera", 3)
set("gameMovement", "tank")
check("the dungeon role row is off for other movement types", schema.byKey.gameMovementRole.needs() ~= nil)
place, groupRole = "party", "HEALER"
fire("PLAYER_ENTERING_WORLD")
check("a chosen movement type ignores the dungeon role", ns.setting("gameMoveAngleCombat") == 180)
place, groupRole = "none", "NONE"

set("gameYawSpeed", 150)
check("changing a setting writes it", now("GamePadCameraYawSpeed") == "1.5")
check("and turns the preset to Custom", XIVForeverDB.gamePreset == "custom")

set("gameMoveAngle", 90)
check("a strafe angle of your own turns the movement type to Custom", XIVForeverDB.gameMovement == "custom" and now("GamePadFaceMovementMaxAngle") == "90")

set("gamePivotOff", false)
check("turning the pivot on takes auto-adjustment off the temporary layer", now("CameraFollowOnStick") == "1"
    and temps.cameraSmoothStyle == nil and now("cameraSmoothStyle") == "4")
set("gamePivotOff", true)
check("disabling the pivot lets auto-adjustment apply", now("CameraFollowOnStick") == "0" and now("cameraSmoothStyle") == "1")
set("gameCameraY", true)
check("with Y-axis auto-adjustment it levels the height too", now("cameraSmoothStyle") == "4")

combat = true
set("gameSoftForce", 1)
check("in a fight, targeting waits", temps.SoftTargetForce == "0")
set("gameInvertY", true)
check("camera settings still change in a fight", now("gamepadInvertPitch") == "1")
combat = false
fire("PLAYER_REGEN_ENABLED")
check("after the fight the targeting change lands", temps.SoftTargetForce == "1")

local offered = false
for _, item in ipairs(schema.values(schema.byKey.gameSoftFriend)) do
    offered = offered or item.value == ns.GameSettings.SOFT_PEACE
end
check("Friendly soft target offers Out of fights", offered)
set("gameSoftFriend", ns.GameSettings.SOFT_PEACE)
check("Friendly soft target Out of fights picks out friends with a gamepad while you're out of a fight",
    ns.setting("gameSoftFriend") == ns.GameSettings.SOFT_PEACE and now("SoftTargetFriend") == "1")
fire("PLAYER_REGEN_DISABLED")
check("and stops as a fight starts", now("SoftTargetFriend") == "0")
fire("PLAYER_REGEN_ENABLED")
check("and starts again when it ends", now("SoftTargetFriend") == "1")
style = 0
fire("PLAYER_REGEN_DISABLED")
check("with keyboard and mouse, the fight switch leaves the gamepad's temp layer alone", temps.SoftTargetFriend == "1")
fire("PLAYER_REGEN_ENABLED")
style = 1
set("gameSoftFriend", 2)
fire("PLAYER_REGEN_DISABLED")
check("the other choices keep their value through a fight", now("SoftTargetFriend") == "2")
fire("PLAYER_REGEN_ENABLED")
set("gameSoftFriend", 0)

combat = true
set("gamePreset", "off")
set("gamePreset", "legacy")
combat = false
fire("PLAYER_REGEN_ENABLED")
check("turning the preset off and on again in a fight keeps it on after the fight", temps.TargetPriorityCombatLock == "2"
    and now("CameraFollowOnStick") == "0")

style = 0
set("gameSoftEnemy", 3)
check("with keyboard and mouse, the gamepad's temp layer is left alone", temps.SoftTargetEnemy == "1")
style = 1
fire("INPUT_DEVICE_INTERFACE_TRANSITION", 1, 0)
flush()
check("back on the gamepad, it is applied after the game's own setup", temps.SoftTargetEnemy == "3")

set("gamePreset", "off")
check("Off puts back the game's values", now("GamePadTurnWithCamera") == "3" and now("GamePadFaceMovementMaxAngleCombat") == "105" and now("CameraFollowOnStick") == "0" and now("GamePadCameraYawSpeed") == "1.3")
check("and the gamepad's own temp values", temps.SoftTargetEnemy == "1" and temps.SoftTargetForce == "0" and temps.CameraFollowYawSpeed == "1")
check("and never saved a value", saves == 0)
local before = saves
fire("PLAYER_ENTERING_WORLD")
flush()
check("while off, logging in writes nothing", saves == before)

set("gamePreset", "wow")
check("Game Default uses the game's gamepad movement", ns.setting("gameMoveAngleCombat") == 105 and ns.setting("gameTurnWithCamera") == 3 and now("CameraFollowOnStick") == "0")

XIVForeverDB.gameMovement = "standard"
fire("ADDON_LOADED", "XIVForever")
check("a saved Standard Type movement becomes Custom, keeping its angles", XIVForeverDB.gameMovement == "custom")
XIVForeverDB.gameMovement = "wow"
fire("ADDON_LOADED", "XIVForever")
check("and so does a saved Default movement", XIVForeverDB.gameMovement == "custom")

XIVForeverDB.gamePreset = "standard"
fire("ADDON_LOADED", "XIVForever")
check("a saved Standard preset becomes Custom, keeping its settings", XIVForeverDB.gamePreset == "custom")

XIVForeverDB.gameSaved = { GamePadTurnWithCamera = "3", CameraFollowOnStick = "0" }
cvars.GamePadTurnWithCamera, cvars.CameraFollowOnStick = "1", "1"
fire("PLAYER_ENTERING_WORLD")
flush()
check("values an earlier version saved go back to the game's own, once", cvars.GamePadTurnWithCamera == "3"
    and cvars.CameraFollowOnStick == "0" and XIVForeverDB.gameSaved == nil)

print(failed and "SOME FAILED" or "ALL PASSED")
if failed then
    os.exit(1)
end
