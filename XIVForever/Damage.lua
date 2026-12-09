local _, xiv = ...

local damage = {}
xiv.Damage = damage

damage.SPREAD = "floatingCombatTextCombatDamageDirectionalScale_v2"
damage.FLOAT = "floatingCombatTextFloatMode_v2"
damage.PLATES = "nameplateShowEnemies"
damage.PLATES_EVENT = "nameplateshowenemies"
damage.STRAIGHT = "0"
damage.DOWN = "2"
damage.OFF = "0"
damage.DAYLIGHT_FONTS = { "damage.font", "damage.sctFont" }
damage.DAYLIGHT_SPREAD = "damage.spread"
damage.DAYLIGHT_TEXT = "sct.enabled"
damage.MOTION = {
    { name = damage.SPREAD, value = damage.STRAIGHT, saved = "damageSpread" },
    { name = damage.FLOAT, value = damage.DOWN, saved = "damageFloat" },
}
damage.WORLD = {
    { name = "floatingCombatTextCombatDamage_v2", value = damage.OFF, saved = "damageWorld" },
    { name = "floatingCombatTextCombatHealing_v2", value = damage.OFF, saved = "damageWorldHealing" },
    { name = "floatingCombatTextPetMeleeDamage_v2", value = damage.OFF, saved = "damageWorldPetMelee" },
    { name = "floatingCombatTextPetSpellDamage_v2", value = damage.OFF, saved = "damageWorldPetSpell" },
}

damage.clientFont = nil
damage.clientCombat = nil
damage.pending = false
damage.face = nil
damage.grouped = false

local function daylightPresent()
    return xiv.daylight() ~= nil
end

function damage.mode()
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

function damage.dealt()
    if damage.mode() ~= "ffxiv" or not platesShown() then
        return false
    end
    return not (IsInGroup() and xiv.setting("damageGroups") == "game")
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
        DAMAGE_TEXT_FONT = path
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
        local now = xiv.readCVar(cvar.name)
        if now ~= nil then
            if on then
                if db[cvar.saved] == nil then
                    db[cvar.saved] = now
                end
                xiv.writeCVar(cvar.name, cvar.value)
            elseif db[cvar.saved] ~= nil then
                xiv.writeCVar(cvar.name, db[cvar.saved])
                db[cvar.saved] = nil
            end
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
        return "Enemy nameplates are off, so the usual numbers show over what you hit. Turn on enemy nameplates to see XIV Forever's."
    end
    if not daylightPresent() then
        return nil
    end
    if mode == "ffxiv" and xiv.setting("damageIncoming") and daylightText() then
        return "You turned DaylightUI's combat text back on, so XIV Forever's text about you steps aside until you change a setting here."
    end
    if xiv.daylightHeld("general", damage.DAYLIGHT_TEXT) then
        return "DaylightUI's damage-number font and spread follow this, and its combat text over you is off while XIV Forever's shows. Your DaylightUI settings stay as they are."
    end
    return "DaylightUI's damage-number font and spread follow this while it's on. Your DaylightUI settings stay as they are."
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
