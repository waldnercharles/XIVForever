local _, xiv = ...

local score = {}
xiv.GearScore = score

score.STATS = {
    ITEM_MOD_STRENGTH_SHORT = { "Strength" },
    ITEM_MOD_AGILITY_SHORT = { "Agility" },
    ITEM_MOD_STAMINA_SHORT = { "Stamina" },
    ITEM_MOD_INTELLECT_SHORT = { "Intellect" },
    ITEM_MOD_SPIRIT_SHORT = { "Spirit" },
    ITEM_MOD_SPELL_POWER_SHORT = { "SpellDamage", "HealingPower" },
    ITEM_MOD_SPELL_DAMAGE_DONE_SHORT = { "SpellDamage" },
    ITEM_MOD_SPELL_HEALING_DONE_SHORT = { "HealingPower" },
    ITEM_MOD_ARCANE_DAMAGE_DONE_SHORT = { "ArcaneDamage" },
    ITEM_MOD_FIRE_DAMAGE_DONE_SHORT = { "FireDamage" },
    ITEM_MOD_FROST_DAMAGE_DONE_SHORT = { "FrostDamage" },
    ITEM_MOD_HOLY_DAMAGE_DONE_SHORT = { "HolyDamage" },
    ITEM_MOD_NATURE_DAMAGE_DONE_SHORT = { "NatureDamage" },
    ITEM_MOD_SHADOW_DAMAGE_DONE_SHORT = { "ShadowDamage" },
    ITEM_MOD_SPELL_PENETRATION_SHORT = { "SpellPiercing" },
    ITEM_MOD_ATTACK_POWER_SHORT = { "AttackPower", "RangedAttackPower" },
    ITEM_MOD_RANGED_ATTACK_POWER_SHORT = { "RangedAttackPower" },
    ITEM_MOD_HIT_RATING_SHORT = { "HitRating" },
    ITEM_MOD_CRIT_RATING_SHORT = { "CritRating" },
    ITEM_MOD_HASTE_RATING_SHORT = { "HasteRating" },
    ITEM_MOD_ARMOR_PENETRATION_RATING_SHORT = { "ArmorPenetration" },
    ITEM_MOD_EXPERTISE_RATING_SHORT = { "ExpertiseRating" },
    ITEM_MOD_DEFENSE_SKILL_RATING_SHORT = { "DefenseRating" },
    ITEM_MOD_BLOCK_RATING_SHORT = { "BlockRating" },
    ITEM_MOD_BLOCK_VALUE_SHORT = { "BlockValue" },
    ITEM_MOD_DODGE_RATING_SHORT = { "DodgeRating" },
    ITEM_MOD_PARRY_RATING_SHORT = { "ParryRating" },
    ITEM_MOD_MANA_REGENERATION_SHORT = { "MP5" },
    ITEM_MOD_POWER_REGEN0_SHORT = { "MP5" },
    ITEM_MOD_HEALTH_REGENERATION_SHORT = { "HP5" },
    ITEM_MOD_HEALTH_REGEN_SHORT = { "HP5" },
    RESISTANCE0_NAME = { "Armor" },
}
score.HANDS = { [INVSLOT_MAINHAND] = "MainHandDps", [INVSLOT_OFFHAND] = "OffHandDps", [INVSLOT_RANGED] = "RangedDps" }
score.FROM = 60
score.SPEED = "ITEM_MOD_DAMAGE_PER_SECOND_SHORT"

local function worth(link, weights, hand)
    local total = 0
    for key, amount in pairs(C_Item.GetItemStats(link) or {}) do
        for _, name in ipairs(score.STATS[key] or {}) do
            total = total + (weights[name] or 0) * amount
        end
        if key == score.SPEED and hand then
            total = total + (weights[hand] or 0) * amount
        end
    end
    return total
end

function score.levelOf(value, curve)
    local levels = xiv.GEAR_LEVELS
    if value <= curve[1] then
        return levels.first * math.max(0, value) / curve[1]
    end
    local index = 1
    while index < #curve - 1 and value > curve[index + 1] do
        index = index + 1
    end
    return levels.first + (index - 1 + (value - curve[index]) / (curve[index + 1] - curve[index])) * levels.step
end

function score.worn()
    local tree = xiv.GEAR_WEIGHTS[xiv.talentLine()]
    if not tree or UnitLevel("player") < score.FROM then
        return nil
    end
    local total = 0
    for slot = INVSLOT_FIRST_EQUIPPED, INVSLOT_LAST_EQUIPPED do
        local link = GetInventoryItemLink("player", slot)
        if link then
            total = total + worth(link, tree.stats, score.HANDS[slot])
        end
    end
    return score.levelOf(total, tree.curve)
end
