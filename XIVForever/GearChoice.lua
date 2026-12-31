local _, xiv = ...

local tr = xiv.text

local choice = {}
xiv.GearChoice = choice

choice.AUTO = "auto"
choice.OWN = "own"
choice.PAWN = "pawn:"
choice.USUAL = "usual"
choice.FULL = 60
choice.EARLY = { Stamina = 0.4, Spirit = 0.2, RangedDps = 3.5 }
choice.DRY = { WARRIOR = true, ROGUE = true }
choice.WANDS = { PRIEST = true, MAGE = true, WARLOCK = true }
choice.ROLES = {
    { key = "tank", label = tr("Tank"), set = tr("Tank"), procs = "MeleeProcs", power = "AttackPower" },
    { key = "healer", label = tr("Healer"), set = tr("Healer") },
    { key = "melee", label = tr("Melee DPS"), set = xiv.sense("Melee DPS", "set"), procs = "MeleeProcs", power = "AttackPower" },
    { key = "ranged", label = tr("Physical Ranged DPS"), set = tr("Ranged DPS"), procs = "RangedProcs", power = "RangedAttackPower" },
    { key = "magic", label = tr("Magical Ranged DPS"), set = tr("Magic DPS"), procs = "SpellProcs", power = "SpellDamage" },
}
choice.TOP = { "Strength", "Agility", "HealingPower", "SpellDamage" }
choice.STATS = { "Strength", "Agility", "Stamina", "Intellect", "Spirit", "AttackPower", "RangedAttackPower", "MainHandDps", "OffHandDps", "RangedDps",
    "SpellDamage", "HealingPower", "ArcaneDamage", "FireDamage", "FrostDamage", "HolyDamage", "NatureDamage", "ShadowDamage", "SpellPiercing",
    "HitRating", "CritRating", "HasteRating", "ExpertiseRating", "ArmorPenetration", "MP5", "HP5", "Armor", "DefenseRating", "DodgeRating",
    "ParryRating", "BlockRating", "BlockValue" }
choice.PERCENT = { HitRating = 10, CritRating = 14, HasteRating = 10, ExpertiseRating = 10, DodgeRating = 12, ParryRating = 15, BlockRating = 5 }
choice.LABELS = {
    Strength = ITEM_MOD_STRENGTH_SHORT, Agility = ITEM_MOD_AGILITY_SHORT, Stamina = ITEM_MOD_STAMINA_SHORT, Intellect = ITEM_MOD_INTELLECT_SHORT,
    Spirit = ITEM_MOD_SPIRIT_SHORT, AttackPower = ITEM_MOD_ATTACK_POWER_SHORT, RangedAttackPower = ITEM_MOD_RANGED_ATTACK_POWER_SHORT,
    MainHandDps = tr("%1: %2", INVTYPE_WEAPONMAINHAND, ITEM_MOD_DAMAGE_PER_SECOND_SHORT), OffHandDps = tr("%1: %2", INVTYPE_WEAPONOFFHAND, ITEM_MOD_DAMAGE_PER_SECOND_SHORT),
    RangedDps = tr("%1: %2", INVTYPE_RANGED, ITEM_MOD_DAMAGE_PER_SECOND_SHORT), SpellDamage = ITEM_MOD_SPELL_DAMAGE_DONE_SHORT,
    HealingPower = ITEM_MOD_SPELL_HEALING_DONE_SHORT, ArcaneDamage = ITEM_MOD_ARCANE_DAMAGE_DONE_SHORT, FireDamage = ITEM_MOD_FIRE_DAMAGE_DONE_SHORT,
    FrostDamage = ITEM_MOD_FROST_DAMAGE_DONE_SHORT, HolyDamage = ITEM_MOD_HOLY_DAMAGE_DONE_SHORT, NatureDamage = ITEM_MOD_NATURE_DAMAGE_DONE_SHORT,
    ShadowDamage = ITEM_MOD_SHADOW_DAMAGE_DONE_SHORT, SpellPiercing = ITEM_MOD_SPELL_PENETRATION_SHORT, HitRating = ITEM_MOD_HIT_RATING_SHORT,
    CritRating = ITEM_MOD_CRIT_RATING_SHORT, HasteRating = ITEM_MOD_HASTE_RATING_SHORT, ExpertiseRating = ITEM_MOD_EXPERTISE_RATING_SHORT,
    ArmorPenetration = ITEM_MOD_ARMOR_PENETRATION_RATING_SHORT, MP5 = ITEM_MOD_MANA_REGENERATION_SHORT, HP5 = ITEM_MOD_HEALTH_REGENERATION_SHORT,
    Armor = RESISTANCE0_NAME, DefenseRating = ITEM_MOD_DEFENSE_SKILL_RATING_SHORT, DodgeRating = ITEM_MOD_DODGE_RATING_SHORT,
    ParryRating = ITEM_MOD_PARRY_RATING_SHORT, BlockRating = ITEM_MOD_BLOCK_RATING_SHORT, BlockValue = ITEM_MOD_BLOCK_VALUE_SHORT,
}
choice.SPOKEN = {
    Strength = "Strength", Agility = "Agility", Stamina = "Stamina", Intellect = "Intellect", Spirit = "Spirit", Armor = "Armor",
    HealingPower = "Healing", SpellDamage = "SpellDamage", ArcaneDamage = "ArcaneSpellDamage", FireDamage = "FireSpellDamage",
    FrostDamage = "FrostSpellDamage", HolyDamage = "HolySpellDamage", NatureDamage = "NatureSpellDamage", ShadowDamage = "ShadowSpellDamage",
    SpellPiercing = "SpellPenetration", RangedAttackPower = "Rap", HitRating = "HitRating", CritRating = "CritRating", HasteRating = "HasteRating",
    ExpertiseRating = "ExpertiseRating", ArmorPenetration = "ArmorPenetration", MP5 = "Mp5", HP5 = "Hp5", DefenseRating = "DefenseRating",
    DodgeRating = "DodgeRating", ParryRating = "ParryRating", BlockRating = "BlockRating", BlockValue = "BlockValue",
}
choice.TICKS = { { count = 20, step = 0.05 }, { count = 16, step = 0.25 }, { count = 25, step = 1 } }
choice.MOST = 61
choice.LEAST = 0.04
choice.LONGEST = 16

local class = select(2, UnitClass("player"))
local roles = {}
local seen, held = nil, nil
local asked, given = nil, nil

function choice.weightAt(tick)
    local total = 0
    for _, part in ipairs(choice.TICKS) do
        total = total + math.min(tick, part.count) * part.step
        tick = math.max(0, tick - part.count)
    end
    return total
end

function choice.tickOf(weight)
    local best, least = 0, math.huge
    for tick = 0, choice.MOST do
        local away = math.abs(choice.weightAt(tick) - weight)
        if away < least then
            best, least = tick, away
        end
    end
    return best
end

local function topOf(stats)
    local top = 0
    for _, name in ipairs(choice.TOP) do
        top = math.max(top, stats[name] or 0)
    end
    return top
end

local function shown(stats, name)
    return (stats[name] or 0) * (choice.PERCENT[name] or 1) / topOf(stats)
end

function choice.statsOf(name)
    local list = {}
    for _, stat in ipairs(choice.STATS) do
        local used = stat == "Stamina" or stat == "Spirit" and not choice.DRY[name] or stat == "RangedDps" and choice.WANDS[name]
        for _, build in ipairs(xiv.GEAR_BUILDS[name]) do
            used = used or shown(build.stats, stat) >= choice.LEAST
        end
        if used then
            list[#list + 1] = stat
        end
    end
    return list
end

function choice.key(name)
    return "gear" .. name
end

function choice.statKey(name, stat)
    return "gear" .. name .. "_" .. stat
end

for name in pairs(xiv.GEAR_BUILDS) do
    xiv.DEFAULTS[choice.key(name)] = choice.AUTO
    for _, stat in ipairs(choice.STATS) do
        xiv.DEFAULTS[choice.statKey(name, stat)] = choice.USUAL
    end
end

function choice.class()
    return class
end

function choice.forget()
    seen, asked = nil, nil
end

function choice.owns()
    return xiv.setting(choice.key(class)) == choice.OWN
end

function choice.label(stat)
    return choice.PERCENT[stat] and string.format("%s (1%%)", choice.LABELS[stat]) or choice.LABELS[stat]
end

function choice.written(tick)
    return string.format("%g", choice.weightAt(tick))
end

function choice.early(name, build)
    local stats, top = CopyTable(build.stats), topOf(build.stats)
    for stat, share in pairs(choice.EARLY) do
        if stat == "Stamina" or stat == "Spirit" and not choice.DRY[name] or stat == "RangedDps" and choice.WANDS[name] then
            stats[stat] = math.max(stats[stat] or 0, share * top)
        end
    end
    return stats
end

for _, role in ipairs(choice.ROLES) do
    roles[role.key] = role
end

local function ready(build)
    local grown, marks = UnitLevel("player") >= choice.FULL, xiv.GEAR_CURVES[class][build.key]
    return { role = build.role, name = roles[build.role].label, stats = grown and build.stats or choice.early(class, build),
        marks = marks[grown and "full" or "early"], cap = build.cap }
end

local function signature(build)
    local names = {}
    for name in pairs(build.stats) do
        names[#names + 1] = name
    end
    table.sort(names)
    for index, name in ipairs(names) do
        names[index] = name .. string.format("%.4g", build.stats[name])
    end
    return table.concat(names)
end

local function signed(list)
    for _, build in ipairs(list) do
        build.key = signature(build)
    end
    return list
end

local function spentIn(line)
    for _, tree in ipairs(xiv.talentPoints()) do
        if tree.line == line then
            return tree.spent
        end
    end
    return 0
end

local function buildFor(role)
    local best, most = nil, -1
    for _, build in ipairs(xiv.GEAR_BUILDS[class]) do
        local spent = spentIn(build.line) + (build.first and 0.5 or 0)
        if build.role == role and spent > most then
            best, most = build, spent
        end
    end
    return best
end

local function findTalents()
    local line, list, first = xiv.talentLine(), {}, nil
    for _, build in ipairs(xiv.GEAR_BUILDS[class]) do
        if line and build.line == line and not build.other then
            list[#list + 1] = ready(build)
        end
        first = build.first and build or first
    end
    return #list > 0 and list or { ready(first) }
end

local function byTalents()
    if asked ~= GetTime() then
        asked, given = GetTime(), findTalents()
    end
    return given
end

function choice.usual(stat)
    return choice.tickOf(shown(byTalents()[1].stats, stat))
end

local function lend(name, stats)
    local model = byTalents()[1]
    local role, cap = roles[model.role], model.cap
    if cap then
        local power, hit = stats[role.power] or 0, stats.HitRating or 0
        stats[role.procs] = model.stats[role.procs] * power / model.stats[role.power]
        cap = { at = cap.at, spell = cap.spell, past = (cap.past or 0) * hit / model.stats.HitRating }
    end
    return { role = model.role, name = name, stats = stats, cap = cap }
end

function choice.fromPawn(values)
    local stats, dps = {}, values.Dps or 0
    for name, spoken in pairs(choice.SPOKEN) do
        stats[name] = values[spoken] and values[spoken] / (choice.PERCENT[name] or 1)
    end
    stats.AttackPower = (values.Ap or 0) - (values.Rap or 0)
    stats.MainHandDps = dps + (values.MeleeDps or 0) + (values.MainHandDps or 0)
    stats.OffHandDps = dps + (values.MeleeDps or 0) + (values.OffHandDps or 0)
    stats.RangedDps = dps + (values.RangedDps or 0)
    return stats
end

local function pawnScales()
    local list = {}
    if PawnGetAllScalesEx and PawnIsInitialized then
        for _, scale in ipairs(PawnGetAllScalesEx()) do
            if scale.IsVisible then
                list[#list + 1] = scale
            end
        end
    end
    return list
end

local function ofPawn(name)
    for _, scale in ipairs(pawnScales()) do
        if scale.Name == name then
            return { lend(scale.LocalizedName, choice.fromPawn(PawnGetAllStatValues(name))) }
        end
    end
    return nil
end

local function owned()
    local stats = {}
    for _, stat in ipairs(choice.statsOf(class)) do
        local tick = xiv.db()[choice.statKey(class, stat)] or choice.usual(stat)
        stats[stat] = choice.weightAt(tick) / (choice.PERCENT[stat] or 1)
    end
    return { lend(tr("Your own"), stats) }
end

local function special()
    local value = xiv.setting(choice.key(class))
    if value == choice.OWN then
        return owned()
    end
    return string.sub(value, 1, #choice.PAWN) == choice.PAWN and ofPawn(string.sub(value, #choice.PAWN + 1)) or nil
end

local function chosen()
    local build = buildFor(xiv.setting(choice.key(class)))
    return special() or build and { ready(build) } or byTalents()
end

function choice.current()
    if seen ~= GetTime() then
        seen, held = GetTime(), signed(chosen())
    end
    return held
end

local function classRoles()
    local list = {}
    for _, role in ipairs(choice.ROLES) do
        if buildFor(role.key) then
            list[#list + 1] = role
        end
    end
    return list
end

local function setName(build)
    return strlenutf8(build.name) <= choice.LONGEST and build.name or roles[build.role].set
end

function choice.plans()
    local list, own = {}, special()
    if own then
        list[1] = { key = "special", name = own[1].name, set = setName(own[1]), role = own[1].role, builds = signed(own) }
    end
    for _, role in ipairs(classRoles()) do
        list[#list + 1] = { key = role.key, name = role.label, set = role.set, role = role.key, builds = signed({ ready(buildFor(role.key)) }) }
    end
    if #list == 1 then
        list[1].set = UnitClass("player")
    end
    return list
end

function choice.named(name)
    for _, plan in ipairs(choice.plans()) do
        if plan.set == name then
            return plan.builds
        end
    end
    return nil
end

function choice.values()
    local list = { { value = choice.AUTO, label = tr("Automatic"), text = class == "DRUID"
        and tr("Use the role of the talent tree with the most points. Feral uses tank or melee, whichever suits your gear better.")
        or tr("Use the role of the talent tree with the most points.") } }
    for _, role in ipairs(classRoles()) do
        list[#list + 1] = { value = role.key, label = role.label }
    end
    for _, scale in ipairs(pawnScales()) do
        list[#list + 1] = { value = choice.PAWN .. scale.Name, label = "Pawn: " .. scale.LocalizedName }
    end
    list[#list + 1] = { value = choice.OWN, label = tr("Your own"),
        text = tr("Use your own numbers. Set them in the rows below this one in XIV Forever's settings window. They start from the weights for your role.") }
    return list
end
