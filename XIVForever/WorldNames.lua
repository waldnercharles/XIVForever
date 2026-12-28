local _, xiv = ...

local tr = xiv.text

local worldNames = {}
xiv.WorldNames = worldNames

worldNames.OWN_CVAR = "UnitNameOwn"
worldNames.OWN_MODE = "game"
worldNames.clientFont = nil
worldNames.loginFont = nil

function worldNames.styles()
    return xiv.setting("nameplates") == "ffxiv"
end

local function setFont(on)
    if on then
        worldNames.clientFont = worldNames.clientFont or UNIT_NAME_FONT
        UNIT_NAME_FONT = xiv.Appearance.namePath()
        return
    end
    if worldNames.clientFont then
        UNIT_NAME_FONT = worldNames.clientFont
        worldNames.clientFont = nil
    end
end

function worldNames.refresh()
    local on = worldNames.styles()
    setFont(on)
    local own = xiv.setting("plateOwnName")
    if on and own == worldNames.OWN_MODE then
        xiv.setTempCVar(worldNames.OWN_CVAR, "1")
    elseif on and own == xiv.OwnPlate.MODE then
        xiv.setTempCVar(worldNames.OWN_CVAR, "0")
    else
        xiv.clearTempCVar(worldNames.OWN_CVAR)
    end
end

function worldNames.loginNote()
    if UNIT_NAME_FONT == worldNames.loginFont then
        return nil
    end
    return tr("Names the game draws, your own included, change font the next time you log in.")
end

hooksecurefunc(xiv.Nameplates, "refresh", worldNames.refresh)

xiv.on("PLAYER_ENTERING_WORLD", function(_, login, reload)
    local db = xiv.charDB()
    if login then
        db.nameFont = UNIT_NAME_FONT
    end
    if login or reload then
        worldNames.loginFont = db.nameFont
    end
end)

xiv.onLoad(worldNames.refresh)
xiv.Appearance.watch(worldNames.refresh)
