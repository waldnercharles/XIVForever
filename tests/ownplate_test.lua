local dir = arg[1]
local failed = false

local function check(label, cond)
    print((cond and "ok   " or "FAIL ") .. label)
    if not cond then
        failed = true
    end
end

local function near(a, b)
    return math.abs(a - b) < 1e-6
end

local function newFrame()
    local f = { shown = true, scale = 1, scripts = {}, point = nil, strata = nil, events = {} }
    function f:SetScript(name, fn) self.scripts[name] = fn end
    function f:SetShown(on) self.shown = on end
    function f:Show() self.shown = true end
    function f:Hide() self.shown = false end
    function f:IsShown() return self.shown end
    function f:SetScale(s) self.scale = s end
    function f:GetEffectiveScale() return self.scale end
    function f:SetIgnoreParentScale() end
    function f:SetFrameStrata(s) self.strata = s end
    function f:SetPoint(...) self.point = { ... } end
    function f:RegisterUnitEvent(event, unit) self.events[event] = unit end
    function f:UnregisterAllEvents() self.events = {} end
    return f
end

local loaders = {}
local watchers = {}
local hooks = {}
local handlers = {}
local drawn = {}
local healths = {}
local predicts = 0
local zoom = 10
local taxi = false
local vehicle = false
local fighting = false
local plates = true
local targeted = false
local settings = { plateOwnName = "xiv", plateY = 0, plateScale = 100, plateSelfLift = 100 }
local cvars = { cameraFov = "90" }
local sex = 3
local race = "NightElf"
local mounted = false
local form = nil

CreateFrame = function() return newFrame() end
WorldFrame = newFrame()
WorldFrame.GetHeight = function() return 1080 end
UIParent = newFrame()
GetCameraZoom = function() return zoom end
UnitOnTaxi = function() return taxi end
UnitInVehicle = function() return vehicle end
UnitAffectingCombat = function() return fighting end
UnitName = function() return "Xivtest", "Tester" end
UnitClass = function() return "Druid", "DRUID" end
GetGuildInfo = function() return nil end
UnitRace = function() return "Night Elf", race end
IsMounted = function() return mounted end
UnitSex = function() return sex end
GetShapeshiftFormID = function() return form end
UnitIsUnit = function(a, b) return a == "target" and b == "player" and targeted end
Enum = { StatusBarInterpolation = { Immediate = 0, ExponentialEaseOut = 1 } }
hooksecurefunc = function(target, name, fn) hooks[name] = fn end

local ns = {}
ns.setting = function(key) return settings[key] end
ns.readCVar = function(name) return cvars[name] end
ns.isSecret = function() return false end
ns.ask = function(fn, ...) return fn(...) end
ns.onLoad = function(fn) loaders[#loaders + 1] = fn end
ns.on = function(event, fn) handlers[event] = fn end
ns.Appearance = { watch = function(fn) watchers[#watchers + 1] = fn end }
ns.Nameplates = {
    shows = function() return plates end,
    scale = function() return 0.75 end,
    newView = function() return { root = newFrame(), floor = 9 } end,
    drawSample = function(view, who, card, category)
        drawn[#drawn + 1] = { view = view, who = who, fighting = card.fighting, targeted = card.targeted,
            category = category }
    end,
    health = function(view, interpolation) healths[#healths + 1] = { unit = view.unit, how = interpolation } end,
    predict = function() predicts = predicts + 1 end,
    predicting = true,
    HEALTH_EVENTS = { "UNIT_HEALTH", "UNIT_MAXHEALTH" },
    PREDICT_EVENTS = { "UNIT_HEAL_PREDICTION", "UNIT_ABSORB_AMOUNT_CHANGED", "UNIT_MAXHEALTH" },
    refresh = function() end,
    changed = function() end,
}

local chunk = assert(loadfile(dir .. "/OwnPlate.lua"))
chunk("XIVForever", ns)
local own = ns.OwnPlate
local root = own.view.root

local function tick()
    own.driver.scripts.OnUpdate(own.driver, 0.016)
end

local function lift()
    return root.point[5]
end

local SCREEN = 1080 / 0.75

local function expected(at, size, lift)
    return own.spot(own.depth(at), own.tilt or own.TILT, size, lift or 1) * SCREEN + 9
end

for _, fn in ipairs(loaders) do fn() end
check("on load your name is drawn by the plates' own code, in the You group", #drawn == 1
    and drawn[1].category == "self" and drawn[1].who.name == "Xivtest" and drawn[1].who.class == "DRUID")
check("with your real HP, shields and heals", own.view.unit == "player" and healths[1].unit == "player"
    and healths[1].how == 0 and predicts == 1)
check("kept up by your own health events only", own.bars.events.UNIT_HEALTH == "player"
    and own.bars.events.UNIT_HEAL_PREDICTION == "player")
own.bars.scripts.OnEvent(own.bars, "UNIT_HEALTH", "player")
check("a hit eases the gauge down without touching the prediction", #healths == 2 and healths[2].how == 1
    and predicts == 1)
own.bars.scripts.OnEvent(own.bars, "UNIT_ABSORB_AMOUNT_CHANGED", "player")
check("and a shield updates the prediction", predicts == 2)
check("at the nameplates' size, under the rest of the interface", root.scale == 0.75 and root.strata == "BACKGROUND")
tick()
local elf = own.RACE.NightElf[2]
local far = expected(10, elf)
check("its lowest edge sits on the spot over your head", root.shown and root.point[1] == "CENTER"
    and root.point[2] == WorldFrame and near(lift(), far) and root.point[4] == 0)

zoom = 4
tick()
local close = expected(4, elf)
check("zooming in lifts it further, as your head grows on screen", lift() > far and near(lift(), close))

settings.plateY = 20
settings.plateScale = 200
hooks.changed()
tick()
check("the nameplates' Y offset moves it too", near(lift(), close + 10))
settings.plateY = 0
settings.plateScale = 100

settings.plateSelfLift = 60
hooks.changed()
tick()
local lower = expected(4, elf, 0.6)
check("Height lowers it", lift() < close and near(lift(), lower))
settings.plateSelfLift = 0
hooks.changed()
tick()
local spotOnly = own.spot(own.depth(4), own.TILT, elf, 0)
local game = own.GAP + elf * own.RISE * (math.cos(own.TILT) + own.AHEAD * math.sin(own.TILT))
    / ((4 + own.NEAR) * own.VIEW * math.tan(math.rad(90) / 2))
check("0% puts it on the game's own name spot", near(lift(), expected(4, elf, 0)) and near(spotOnly, game))
settings.plateSelfLift = 100
hooks.changed()
tick()

cvars.cameraFov = "60"
handlers.CVAR_UPDATE("CVAR_UPDATE", "cameraFov")
tick()
check("a narrower field of view lifts it, as your head grows on screen", lift() > close
    and near(lift(), expected(4, elf)))
cvars.cameraFov = "90"
handlers.CVAR_UPDATE("CVAR_UPDATE", "cameraFov")

tick()

own.aim(0)
tick()
check("a camera that knows its tilt sets the spot", near(lift(), expected(4, elf)) and lift() ~= close)
own.aim(nil)
tick()
check("and handing it back returns to the usual tilt", near(lift(), close))

race = "Dwarf"
hooks.changed()
tick()
check("a dwarf's name sits lower", lift() < close and near(lift(), expected(4, own.RACE.Dwarf[2])))
local function gap(size)
    return expected(4, size, 1) - expected(4, size, 0)
end
check("but the gap over the head is the same for every race", near(gap(own.RACE.Dwarf[2]), gap(elf))
    and near(gap(own.RACE.Tauren[1]), gap(own.RACE.Gnome[1])))
check("100% for a gnome is twice the gnome's own name height",
    near(own.spot(own.depth(4), own.TILT, own.RACE.Gnome[1], 1), own.spot(own.depth(4), own.TILT, own.RACE.Gnome[1] * 2, 0)))
sex = 2
hooks.changed()
tick()
check("a male dwarf's lower still", near(lift(), expected(4, own.RACE.Dwarf[1])))
mounted = true
handlers.PLAYER_MOUNT_DISPLAY_CHANGED()
tick()
check("and lower again on a mount, where the camera aims higher", near(lift(), expected(4, own.RACE.Dwarf[1] * own.MOUNTED)))
mounted = false
race = "NightElf"
sex = 3
form = 1
handlers.UPDATE_SHAPESHIFT_FORM()
tick()
check("cat form lowers it", near(lift(), expected(4, elf * own.FORM[1])))
form = nil
handlers.UPDATE_SHAPESHIFT_FORM()

local function across()
    return root.point[4]
end

zoom = 4
cvars.CameraKeepCharacterCentered = "1"
cvars.test_cameraOverShoulder = "1.5"
own.moved()
tick()
check("a camera kept centred leaves it over the middle", across() == 0)
cvars.CameraKeepCharacterCentered = "0"
handlers.CVAR_UPDATE("CVAR_UPDATE", "CameraKeepCharacterCentered")
tick()
local side = -1.5 * own.SHOULDER / own.SHOULDER_RACE.NightElf[2] / own.depth(4) * SCREEN
check("over the right shoulder it moves left with you, by the game's own scale for your race",
    across() < 0 and near(across(), side) and near(lift(), close))
cvars.test_cameraOverShoulder = "0.75"
own.moved()
tick()
check("and follows the camera as it eases", near(across(), side / 2))
mounted = true
handlers.PLAYER_MOUNT_DISPLAY_CHANGED()
tick()
check("mounted, the game moves the camera far less", near(across(), -0.75 * own.SHOULDER / own.SHOULDER_MOUNTED
    / own.depth(4) * SCREEN))
mounted = false
handlers.PLAYER_MOUNT_DISPLAY_CHANGED()
cvars.test_cameraOverShoulder = nil
cvars.CameraKeepCharacterCentered = nil
own.moved()
tick()
check("with no shoulder it's back over the middle", across() == 0)

zoom = 0.5
tick()
check("first person hides it", not root.shown)
zoom = 6
tick()
check("and zooming out brings it back", root.shown)

taxi = true
handlers.PLAYER_CONTROL_LOST()
check("a flight path hides it", not root.shown and own.driver.scripts.OnUpdate == nil
    and own.bars.events.UNIT_HEALTH == nil)
taxi = false
handlers.PLAYER_CONTROL_GAINED()
tick()
check("landing brings it back", root.shown)

vehicle = true
handlers.UNIT_ENTERED_VEHICLE("UNIT_ENTERED_VEHICLE", "party1")
check("another unit's vehicle changes nothing", root.shown)
handlers.UNIT_ENTERED_VEHICLE("UNIT_ENTERED_VEHICLE", "player")
check("your own vehicle hides it", not root.shown)
vehicle = false
handlers.UNIT_EXITED_VEHICLE("UNIT_EXITED_VEHICLE", "player")
check("leaving it brings it back", own.on)

local count = #drawn
fighting = true
handlers.PLAYER_REGEN_DISABLED()
check("a fight redraws it in combat style", #drawn == count + 1 and drawn[#drawn].fighting)
fighting = false

targeted = true
handlers.PLAYER_TARGET_CHANGED()
check("targeting yourself redraws it as targeted", drawn[#drawn].targeted)
targeted = false

settings.plateOwnName = "game"
hooks.changed()
check("Game's name leaves the head to the game", not root.shown and own.driver.scripts.OnUpdate == nil)
settings.plateOwnName = "off"
hooks.changed()
check("and Off shows nothing", not root.shown)

settings.plateOwnName = "xiv"
plates = false
hooks.refresh()
check("Default nameplates hide it", not root.shown)
plates = true
hooks.refresh()
tick()
check("and XIV Forever's nameplates bring it back", root.shown)

print(failed and "SOME FAILED" or "ALL PASSED")
os.exit(failed and 1 or 0)
