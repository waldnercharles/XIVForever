local _, xiv = ...

local weapon = {}
xiv.Weapon = weapon

weapon.SHEATHED = 1
weapon.MELEE = 2
weapon.RANGED = 3
weapon.TICK = 0.1
weapon.DRAW_AFTER = 0.3
weapon.SWAPS = 3
weapon.ARCHERS = { HUNTER = true }

weapon.drawn = false
weapon.fighting = false
weapon.clock = 0
weapon.restedAt = 0
weapon.drawAt = nil
weapon.swaps = 0
weapon.watchers = {}

function weapon.watch(fn)
    weapon.watchers[#weapon.watchers + 1] = fn
end

local function casting()
    local cast = UnitCastingInfo("player")
    local channel = UnitChannelInfo("player")
    return type(cast) ~= "nil" or type(channel) ~= "nil"
end

local function away()
    return IsMounted() or UnitInVehicle("player") or UnitIsDeadOrGhost("player") or UnitOnTaxi("player")
end

local function swap()
    weapon.swaps = weapon.swaps + 1
    ToggleSheath()
end

local function draw(state, now)
    if now < weapon.drawAt then
        return
    end
    local _, class = UnitClass("player")
    local goal = weapon.ARCHERS[class] and weapon.RANGED or weapon.MELEE
    local started = weapon.swaps > 0
    if not weapon.fighting or away() or state >= goal or not started and state ~= weapon.SHEATHED
        or weapon.swaps == weapon.SWAPS then
        weapon.drawAt = nil
        weapon.swaps = 0
        return
    end
    swap()
end

local function sheathe(state, now)
    if weapon.fighting or state == weapon.SHEATHED or casting() or not xiv.setting("weaponSheathe") then
        weapon.restedAt = now
        weapon.swaps = 0
        return
    end
    if now - weapon.restedAt < xiv.setting("weaponSheatheDelay") or weapon.swaps == weapon.SWAPS then
        return
    end
    swap()
end

function weapon.read()
    local state = GetSheathState() or weapon.SHEATHED
    local drawn = weapon.fighting or state ~= weapon.SHEATHED
    if drawn ~= weapon.drawn then
        weapon.drawn = drawn
        for _, fn in ipairs(weapon.watchers) do
            fn(drawn)
        end
    end
    return state
end

local driver = CreateFrame("Frame")
driver:Hide()
weapon.driver = driver

driver:SetScript("OnUpdate", function(_, elapsed)
    weapon.clock = weapon.clock + elapsed
    if weapon.clock < weapon.TICK then
        return
    end
    weapon.clock = 0

    local state, now = weapon.read(), GetTime()
    if weapon.drawAt then
        draw(state, now)
        return
    end
    sheathe(state, now)
end)

function weapon.refresh()
    driver:SetShown(xiv.setting("nav") or xiv.setting("weaponSheathe") or xiv.setting("weaponDraw"))
    weapon.read()
end

xiv.on("PLAYER_LOGIN", function()
    weapon.fighting = InCombatLockdown()
    weapon.refresh()
end)

xiv.on("PLAYER_REGEN_DISABLED", function()
    weapon.fighting = true
    weapon.swaps = 0
    if xiv.setting("weaponDraw") then
        weapon.drawAt = GetTime() + weapon.DRAW_AFTER
    end
    weapon.read()
end)

xiv.on("PLAYER_REGEN_ENABLED", function()
    weapon.fighting = false
    weapon.drawAt = nil
    weapon.swaps = 0
    weapon.restedAt = GetTime()
    weapon.read()
end)
