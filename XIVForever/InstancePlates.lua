local _, xiv = ...

local instancePlates = {}
xiv.InstancePlates = instancePlates

instancePlates.PLACES = { party = true, raid = true }
instancePlates.HIDE_CVARS = {
    "nameplateShowFriendlyPlayers", "nameplateShowFriendlyPlayerPets", "nameplateShowFriendlyPlayerGuardians",
    "nameplateShowFriendlyPlayerMinions", "nameplateShowFriendlyPlayerTotems",
}
instancePlates.NAMES_CVAR = "nameplateShowOnlyNameForFriendlyPlayerUnits"
instancePlates.PLAIN_CVAR = "UnitNameFriendlyPlayerName"
instancePlates.HIDING = { hide = true, plain = true }
instancePlates.FONTS = { "SystemFont_NamePlate", "SystemFont_NamePlate_Outlined" }
instancePlates.GAME = "game"

instancePlates.mode = instancePlates.GAME
instancePlates.pending = false
instancePlates.saved = {}
instancePlates.face = nil

function instancePlates.wanted()
    if not xiv.Nameplates.shows() then
        return instancePlates.GAME
    end
    local _, place = IsInInstance()
    if not instancePlates.PLACES[place] then
        return instancePlates.GAME
    end
    return xiv.setting("platePartyInstance")
end

local function restyle(path)
    for _, name in ipairs(instancePlates.FONTS) do
        local font = _G[name]
        local saved = instancePlates.saved[name]
        if not saved then
            saved = { font:GetFont() }
            instancePlates.saved[name] = saved
        end
        font:SetFont(path, saved[2], saved[3])
    end
end

local function restore()
    for name, saved in pairs(instancePlates.saved) do
        _G[name]:SetFont(saved[1], saved[2], saved[3])
        instancePlates.saved[name] = nil
    end
end

local function dress(mode)
    if mode ~= "names" then
        instancePlates.face = nil
        restore()
        return
    end
    local path = xiv.Appearance.namePath()
    instancePlates.face = path
    if xiv.loadFont(path) then
        restyle(path)
    end
end

function instancePlates.apply()
    if InCombatLockdown() then
        instancePlates.pending = true
        return
    end
    instancePlates.pending = false
    local mode = instancePlates.wanted()

    for _, name in ipairs(instancePlates.HIDE_CVARS) do
        if instancePlates.HIDING[mode] then
            xiv.setTempCVar(name, "0")
        else
            xiv.clearTempCVar(name)
        end
    end
    if mode == "names" then
        xiv.setTempCVar(instancePlates.NAMES_CVAR, "1")
    else
        xiv.clearTempCVar(instancePlates.NAMES_CVAR)
    end
    if mode == "plain" then
        xiv.setTempCVar(instancePlates.PLAIN_CVAR, "1")
    else
        xiv.clearTempCVar(instancePlates.PLAIN_CVAR)
    end
    dress(mode)

    instancePlates.mode = mode
end

xiv.watchFonts(function(path)
    if path == instancePlates.face then
        restyle(path)
    end
end)

xiv.Appearance.watch(function()
    if instancePlates.mode == "names" then
        dress("names")
    end
end)

hooksecurefunc(xiv.Nameplates, "refresh", instancePlates.apply)

xiv.on("PLAYER_ENTERING_WORLD", instancePlates.apply)

xiv.on("PLAYER_REGEN_ENABLED", function()
    if instancePlates.pending then
        instancePlates.apply()
    end
end)
