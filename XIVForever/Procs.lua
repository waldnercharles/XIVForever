local _, xiv = ...

local procs = {}
xiv.Procs = procs

local function ready(spell)
    local cooldown = C_Spell.GetSpellCooldown(spell)
    return not cooldown.isActive or cooldown.isOnGCD
end

local function instant(spell)
    return C_Spell.GetSpellInfo(spell).castTime == 0
end

local function free(spell)
    for _, cost in ipairs(C_Spell.GetSpellPowerCost(spell)) do
        if cost.cost > 0 then
            return false
        end
    end
    return true
end

function procs.lit(spell)
    if C_SpellActivationOverlay.IsSpellOverlayed(spell) then
        return true
    end
    if xiv.PROC_USABLE[spell] then
        return C_Spell.IsSpellUsable(spell) and ready(spell)
    end
    if xiv.PROC_INSTANT[spell] and instant(spell) then
        return ready(spell)
    end
    if xiv.PROC_FREE[spell] and free(spell) then
        return ready(spell)
    end
    return false
end
