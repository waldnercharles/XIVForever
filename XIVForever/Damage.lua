local _, xiv = ...

local tr = xiv.text

local damage = {}
xiv.Damage = damage

damage.SPREAD = "floatingCombatTextCombatDamageDirectionalScale_v2"
damage.FLOAT = "floatingCombatTextFloatMode_v2"
damage.PLATES = "nameplateShowEnemies"
damage.PLATES_EVENT = "nameplateshowenemies"
damage.STRAIGHT = "0"
damage.DOWN = "2"
damage.OFF = "0"
damage.BLANK = xiv.MEDIA .. "Fonts\\Blank.ttf"
damage.DAYLIGHT_FONTS = { "damage.font", "damage.sctFont" }
damage.DAYLIGHT_SPREAD = "damage.spread"
damage.DAYLIGHT_TEXT = "sct.enabled"
damage.MOTION = {
    { name = damage.SPREAD, value = damage.STRAIGHT, saved = "damageSpread" },
    { name = damage.FLOAT, value = damage.DOWN, saved = "damageFloat" },
}
damage.SELF = {
    { name = "enableFloatingCombatText", value = damage.OFF },
}
damage.WORLD = {
    { name = "floatingCombatTextCombatDamage_v2", value = damage.OFF, saved = "damageWorld" },
    { name = "floatingCombatTextCombatHealing_v2", value = damage.OFF, saved = "damageWorldHealing" },
    { name = "floatingCombatTextPetMeleeDamage_v2", value = damage.OFF, saved = "damageWorldPetMelee" },
    { name = "floatingCombatTextPetSpellDamage_v2", value = damage.OFF, saved = "damageWorldPetSpell" },
}

damage.LOGIN_KEYS = { "damageHideXP", "damageNumbers", "damageGroups" }

damage.atLogin = {}
damage.clientFont = nil
damage.clientCombat = nil
damage.pending = false
damage.face = nil
damage.grouped = false
damage.blank = false

local function daylightPresent()
    return xiv.daylight() ~= nil
end

function damage.mode()
    if damage.blank then
        return "ffxiv"
    end
    return xiv.setting("damageNumbers")
end

function damage.styles()
    return damage.mode() ~= "game"
end

local function daylightText()
    if xiv.daylightHeld("general", damage.DAYLIGHT_TEXT) then
        return false
    end
    return xiv.daylightSetting("general", damage.DAYLIGHT_TEXT) == true
end

local function platesShown()
    return xiv.readCVar(damage.PLATES) ~= "0"
end

function damage.hidesXP()
    return xiv.setting("damageHideXP") and xiv.setting("damageNumbers") == "ffxiv"
        and xiv.setting("damageGroups") ~= "game" and platesShown()
end

function damage.dealt()
    if damage.mode() ~= "ffxiv" or not platesShown() then
        return false
    end
    return damage.blank or not (IsInGroup() and xiv.setting("damageGroups") == "game")
end

function damage.incoming()
    return damage.mode() == "ffxiv" and xiv.setting("damageIncoming") and not daylightText()
end

local function holdDaylight(styled, font, text)
    local key = font and ("lsm:" .. font) or nil
    for _, path in ipairs(damage.DAYLIGHT_FONTS) do
        xiv.holdDaylight("general", path, key, styled and key ~= nil)
    end
    xiv.holdDaylight("general", damage.DAYLIGHT_SPREAD, 0, styled)
    xiv.holdDaylight("general", damage.DAYLIGHT_TEXT, false, text)
end

local function setFonts(on, path)
    local combat = rawget(_G, "CombatTextFont")
    if on then
        damage.clientFont = damage.clientFont or DAMAGE_TEXT_FONT
        DAMAGE_TEXT_FONT = damage.hidesXP() and damage.BLANK or path
        if combat then
            damage.clientCombat = damage.clientCombat or { combat:GetFont() }
            combat:SetFont(path, damage.clientCombat[2], damage.clientCombat[3])
        end
        return
    end
    if damage.clientFont then
        DAMAGE_TEXT_FONT = damage.clientFont
        damage.clientFont = nil
    end
    if combat and damage.clientCombat then
        combat:SetFont(damage.clientCombat[1], damage.clientCombat[2], damage.clientCombat[3])
        damage.clientCombat = nil
    end
end

local function setCVars(list, on)
    local db = xiv.db()
    for _, cvar in ipairs(list) do
        if db[cvar.saved] ~= nil then
            xiv.writeCVar(cvar.name, db[cvar.saved])
            db[cvar.saved] = nil
        end
        if on then
            xiv.setTempCVar(cvar.name, cvar.value)
        else
            xiv.clearTempCVar(cvar.name)
        end
    end
end

local function applyCVars()
    if InCombatLockdown() then
        damage.pending = true
        return
    end
    damage.pending = false
    setCVars(damage.MOTION, damage.styles())
    setCVars(damage.WORLD, damage.dealt())
    setCVars(damage.SELF, damage.incoming())
end

function damage.refresh()
    local styled = damage.styles()
    local path, font = xiv.FlyText.font()
    damage.face = path
    holdDaylight(styled, font,
        damage.mode() == "ffxiv" and xiv.setting("damageIncoming"))
    setFonts(styled, path)

    damage.grouped = IsInGroup()
    applyCVars()
    xiv.FlyText.enable(damage.dealt(), damage.incoming())
end

local function fontLoaded()
    if damage.face ~= nil and xiv.FlyText.font() ~= damage.face then
        damage.refresh()
    end
end

xiv.watchFonts(fontLoaded)

function damage.changed()
    for _, path in ipairs(damage.DAYLIGHT_FONTS) do
        xiv.forgetYield("general", path)
    end
    xiv.forgetYield("general", damage.DAYLIGHT_SPREAD)
    xiv.forgetYield("general", damage.DAYLIGHT_TEXT)
    damage.refresh()
end

function damage.note()
    local mode = damage.mode()
    if mode == "game" then
        return nil
    end
    if mode == "ffxiv" and not platesShown() then
        return tr("Enemy nameplates are off, so the usual numbers show over what you hit. Turn on enemy nameplates to see XIV Forever's.")
    end
    if not daylightPresent() then
        return nil
    end
    if mode == "ffxiv" and xiv.setting("damageIncoming") and daylightText() then
        return tr("You turned DaylightUI's combat text back on, so XIV Forever's text about you steps aside until you change a setting here.")
    end
    if xiv.daylightHeld("general", damage.DAYLIGHT_TEXT) then
        return tr("DaylightUI's damage-number font and spread follow this, and its combat text over you is off while XIV Forever's shows. Your DaylightUI settings stay as they are.")
    end
    return tr("DaylightUI's damage-number font and spread follow this while it's on. Your DaylightUI settings stay as they are.")
end

function damage.loginNote()
    if not damage.blank then
        if damage.hidesXP() then
            return tr("The game's XP number hides the next time you log in.")
        end
        return nil
    end
    if not xiv.setting("damageHideXP") then
        return tr("The game's XP number stays hidden until you log out.")
    end
    if xiv.setting("damageNumbers") ~= "ffxiv" or xiv.setting("damageGroups") == "game" then
        return tr("The game's XP number is hidden until you log out, and the game's numbers over enemies with it, so XIV Forever's numbers stay until then.")
    end
    if not platesShown() then
        return tr("With enemy nameplates off, no numbers show over enemies until you log out, since the game's own are blank until then.")
    end
    return nil
end

function damage.preview()
    if damage.mode() == "ffxiv" then
        xiv.FlyText.preview()
    end
end

function damage.sample(stage)
    if damage.mode() ~= "ffxiv" then
        return nil
    end
    return xiv.FlyText.sample(stage)
end

xiv.onLoad(damage.refresh)

function damage.changedSinceLogin(key)
    return xiv.setting(key) ~= damage.atLogin[key]
end

local function loginSettings()
    local values = {}
    for _, key in ipairs(damage.LOGIN_KEYS) do
        values[key] = xiv.setting(key)
    end
    return values
end

xiv.on("PLAYER_ENTERING_WORLD", function(_, login, reload)
    local db = xiv.charDB()
    local blank = damage.blank
    if login then
        blank = DAMAGE_TEXT_FONT == damage.BLANK
        db.blankFont = blank or nil
        damage.atLogin = loginSettings()
        db.loginSettings = damage.atLogin
    elseif reload then
        blank = db.blankFont == true
        damage.atLogin = db.loginSettings or loginSettings()
    end
    if blank ~= damage.blank then
        damage.blank = blank
        damage.refresh()
    end
end)

xiv.on("PLAYER_REGEN_ENABLED", function()
    if damage.pending then
        applyCVars()
    end
end)

xiv.on("GROUP_ROSTER_UPDATE", function()
    if IsInGroup() ~= damage.grouped then
        damage.refresh()
    end
end)

xiv.on("CVAR_UPDATE", function(_, name)
    if type(name) == "string" and string.lower(name) == damage.PLATES_EVENT then
        damage.refresh()
    end
end)
