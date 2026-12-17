local _, xiv = ...

local ownPlate = {}
xiv.OwnPlate = ownPlate

ownPlate.MODE = "xiv"
ownPlate.CATEGORY = "self"
ownPlate.UNIT = "player"
ownPlate.NEAREST = 1
ownPlate.VIEW = 1.5
ownPlate.FOV = 90
ownPlate.GAP = -0.0427
ownPlate.RISE = 1.85
ownPlate.AHEAD = 0.27
ownPlate.NEAR = 0.907
ownPlate.CLOSEST = 1
ownPlate.TILT = math.rad(48)
ownPlate.LIFT = 0.41
ownPlate.RACE = {
    Human = { 0.82, 0.8 }, Orc = { 0.98, 0.76 }, Dwarf = { 0.54, 0.62 }, NightElf = { 1.04, 1 },
    Scourge = { 1, 0.8 }, Tauren = { 1.55, 1.14 }, Gnome = { 0.41, 0.42 }, Troll = { 1.26, 0.92 },
}
ownPlate.FORM = { [1] = 0.89 }
ownPlate.MOUNTED = 0.31
ownPlate.SHOULDER = 1
ownPlate.SHOULDER_RACE = {
    Human = { 1.25, 1.45 }, Orc = { 1, 1.26 }, Dwarf = { 1.13, 1.42 }, NightElf = { 1.2, 1.4 },
    Scourge = { 1.2, 1.4 }, Tauren = { 1, 1.15 }, Gnome = { 1.6, 1.62 }, Troll = { 0.98, 1.25 },
}
ownPlate.SHOULDER_MOUNTED = 6
ownPlate.CAMERA_CVAR = "cameraFov"
ownPlate.SHOULDER_CVAR = "test_cameraOverShoulder"
ownPlate.CENTERED_CVAR = "CameraKeepCharacterCentered"
ownPlate.CAMERA_CVARS = { cameraFov = true, test_cameraOverShoulder = true, CameraKeepCharacterCentered = true }
ownPlate.CARD = { fighting = false, targeted = false, hp = 1, plain = true }
ownPlate.view = xiv.Nameplates.newView(UIParent)
ownPlate.view.root:SetIgnoreParentScale(true)
ownPlate.view.root:SetFrameStrata("BACKGROUND")
ownPlate.zoom = -1
ownPlate.tilt = nil
ownPlate.race = nil
ownPlate.size = 1
ownPlate.reach = 1
ownPlate.on = false
ownPlate.driver = CreateFrame("Frame")
ownPlate.bars = CreateFrame("Frame")

local function wanted()
    return xiv.Nameplates.shows() and xiv.setting("plateOwnName") == ownPlate.MODE
        and not UnitOnTaxi(ownPlate.UNIT) and not UnitInVehicle(ownPlate.UNIT)
end

local function cvarNumber(name, fallback)
    return tonumber(xiv.readCVar(name)) or fallback
end

local function measure()
    local _, race = UnitRace(ownPlate.UNIT)
    if not xiv.isSecret(race) then
        ownPlate.race = race
    end
    local sex = UnitSex(ownPlate.UNIT) == 3 and 2 or 1
    local sizes = ownPlate.RACE[ownPlate.race]
    local size = sizes and sizes[sex] or 1
    local spans = ownPlate.SHOULDER_RACE[ownPlate.race]
    local span = spans and spans[sex] or 1

    if xiv.ask(IsMounted) then
        ownPlate.size = size * ownPlate.MOUNTED
        ownPlate.reach = ownPlate.SHOULDER / ownPlate.SHOULDER_MOUNTED
        return
    end
    ownPlate.size = size * (ownPlate.FORM[xiv.ask(GetShapeshiftFormID) or 0] or 1)
    ownPlate.reach = ownPlate.SHOULDER / span
end

local function depth(zoom)
    local fov = cvarNumber(ownPlate.CAMERA_CVAR, ownPlate.FOV)
    return math.max(zoom + ownPlate.NEAR, ownPlate.CLOSEST) * ownPlate.VIEW * math.tan(math.rad(fov) / 2)
end

ownPlate.depth = depth

local function spot(away, tilt, size, lift)
    local top = size + lift * ownPlate.LIFT
    local rise = top * ownPlate.RISE * (math.cos(tilt) + ownPlate.AHEAD * math.sin(tilt))
    return ownPlate.GAP + rise / away
end

ownPlate.spot = spot

local function lean()
    if xiv.readCVar(ownPlate.CENTERED_CVAR) == "1" then
        return 0
    end
    return cvarNumber(ownPlate.SHOULDER_CVAR, 0) * ownPlate.reach
end

local function place(view, zoom)
    local root = view.root
    local screen = WorldFrame:GetHeight() * WorldFrame:GetEffectiveScale() / root:GetEffectiveScale()
    local away = depth(zoom)
    local lift = xiv.setting("plateSelfLift") / 100
    local x = -lean() / away
    local y = spot(away, ownPlate.tilt or ownPlate.TILT, ownPlate.size, lift)
    local nudge = xiv.setting("plateY") * 100 / xiv.setting("plateScale")
    root:SetPoint("CENTER", WorldFrame, "CENTER", x * screen, y * screen + view.floor + nudge)
    root:SetShown(zoom >= ownPlate.NEAREST)
end

local function follow()
    local zoom = GetCameraZoom()
    if zoom == ownPlate.zoom then
        return
    end
    ownPlate.zoom = zoom
    place(ownPlate.view, zoom)
end

function ownPlate.aim(tilt)
    ownPlate.tilt = tilt
    ownPlate.zoom = -1
end

function ownPlate.moved()
    ownPlate.zoom = -1
end

local function draw(view)
    local unit = ownPlate.UNIT
    local name = UnitName(unit)
    local _, class = UnitClass(unit)
    local who = { form = "player", name = name, class = class, guild = GetGuildInfo(unit) }
    local card = ownPlate.CARD
    card.fighting = UnitAffectingCombat(unit) == true
    card.targeted = UnitIsUnit("target", unit) == true
    xiv.Nameplates.drawSample(view, who, card, ownPlate.CATEGORY)

    view.unit = unit
    xiv.Nameplates.health(view, Enum.StatusBarInterpolation.Immediate)
    xiv.Nameplates.predict(view)
end

function ownPlate.refresh()
    ownPlate.on = wanted()
    if not ownPlate.on then
        ownPlate.driver:SetScript("OnUpdate", nil)
        ownPlate.bars:UnregisterAllEvents()
        ownPlate.view.root:Hide()
        return
    end

    local view = ownPlate.view
    view.root:SetScale(xiv.Nameplates.scale())
    draw(view)
    measure()

    for _, event in ipairs(xiv.Nameplates.HEALTH_EVENTS) do
        ownPlate.bars:RegisterUnitEvent(event, ownPlate.UNIT)
    end
    for _, event in ipairs(xiv.Nameplates.PREDICT_EVENTS) do
        ownPlate.bars:RegisterUnitEvent(event, ownPlate.UNIT)
    end
    ownPlate.zoom = -1
    ownPlate.driver:SetScript("OnUpdate", follow)
end

local function onBars(_, event)
    local view = ownPlate.view
    if event == "UNIT_HEALTH" or event == "UNIT_MAXHEALTH" then
        xiv.Nameplates.health(view, Enum.StatusBarInterpolation.ExponentialEaseOut)
    end
    if event ~= "UNIT_HEALTH" and xiv.Nameplates.predicting then
        xiv.Nameplates.predict(view)
    end
end

local function playerOnly(_, unit)
    if unit == ownPlate.UNIT then
        ownPlate.refresh()
    end
end

local function resize()
    measure()
    ownPlate.zoom = -1
end

local function cameraChanged(_, name)
    if ownPlate.CAMERA_CVARS[name] then
        ownPlate.zoom = -1
    end
end

ownPlate.bars:SetScript("OnEvent", onBars)
xiv.onLoad(ownPlate.refresh)
hooksecurefunc(xiv.Nameplates, "refresh", ownPlate.refresh)
hooksecurefunc(xiv.Nameplates, "changed", ownPlate.refresh)
xiv.Appearance.watch(ownPlate.refresh)
xiv.on("PLAYER_ENTERING_WORLD", ownPlate.refresh)
xiv.on("PLAYER_REGEN_DISABLED", ownPlate.refresh)
xiv.on("PLAYER_REGEN_ENABLED", ownPlate.refresh)
xiv.on("PLAYER_TARGET_CHANGED", ownPlate.refresh)
xiv.on("PLAYER_GUILD_UPDATE", ownPlate.refresh)
xiv.on("PLAYER_CONTROL_LOST", ownPlate.refresh)
xiv.on("PLAYER_CONTROL_GAINED", ownPlate.refresh)
xiv.on("UNIT_ENTERED_VEHICLE", playerOnly)
xiv.on("UNIT_EXITED_VEHICLE", playerOnly)
xiv.on("PLAYER_MOUNT_DISPLAY_CHANGED", resize)
xiv.on("UPDATE_SHAPESHIFT_FORM", resize)
xiv.on("CVAR_UPDATE", cameraChanged)
