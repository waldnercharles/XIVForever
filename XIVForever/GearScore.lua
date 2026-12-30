local _, xiv = ...

local tr = xiv.text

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
score.SPEED = "ITEM_MOD_DAMAGE_PER_SECOND_SHORT"
score.MAIN, score.OFF, score.RANGED = INVSLOT_MAINHAND, INVSLOT_OFFHAND, INVSLOT_RANGED
score.HANDS = { [score.MAIN] = "MainHandDps", [score.OFF] = "OffHandDps", [score.RANGED] = "RangedDps" }

local T = Enum.InventoryType
score.BOTH = T.Index2HweaponType
score.TAKES = {
    [T.IndexHeadType] = { INVSLOT_HEAD }, [T.IndexNeckType] = { INVSLOT_NECK }, [T.IndexShoulderType] = { INVSLOT_SHOULDER },
    [T.IndexChestType] = { INVSLOT_CHEST }, [T.IndexRobeType] = { INVSLOT_CHEST }, [T.IndexWaistType] = { INVSLOT_WAIST },
    [T.IndexLegsType] = { INVSLOT_LEGS }, [T.IndexFeetType] = { INVSLOT_FEET }, [T.IndexWristType] = { INVSLOT_WRIST },
    [T.IndexHandType] = { INVSLOT_HAND }, [T.IndexCloakType] = { INVSLOT_BACK }, [T.IndexFingerType] = { INVSLOT_FINGER1, INVSLOT_FINGER2 },
    [T.IndexTrinketType] = { INVSLOT_TRINKET1, INVSLOT_TRINKET2 }, [T.IndexWeaponType] = { score.MAIN, score.OFF },
    [T.IndexWeaponmainhandType] = { score.MAIN }, [T.Index2HweaponType] = { score.MAIN }, [T.IndexWeaponoffhandType] = { score.OFF },
    [T.IndexShieldType] = { score.OFF }, [T.IndexHoldableType] = { score.OFF }, [T.IndexRangedType] = { score.RANGED },
    [T.IndexRangedrightType] = { score.RANGED }, [T.IndexThrownType] = { score.RANGED }, [T.IndexRelicType] = { score.RANGED },
}

local W = Enum.ItemWeaponSubclass
score.HELD = { [W.Axe1H] = 1, [W.Dagger] = 2, [W.Unarmed] = 3, [W.Mace1H] = 4, [W.Sword1H] = 9 }
score.LONG = { [W.Axe2H] = 1, [W.Mace2H] = 4, [W.Polearm] = 6, [W.Staff] = 8, [W.Sword2H] = 9 }
score.SHOT = { [W.Bows] = 1, [W.Crossbow] = 2, [W.Guns] = 3, [W.Thrown] = 4, [W.Wand] = 5 }
score.SHIELD = 7
score.LEAST = 0.05

local curves, queue, known, asked = {}, {}, {}, {}
local seen, held, due = nil, nil, false
local curve, choice, background = xiv.GearCurve, xiv.GearChoice, xiv.Background

local function wanted(key)
    for _, build in ipairs(choice.current()) do
        if build.key == key then
            return true
        end
    end
    return false
end

local worker = background.add(function()
    while #queue > 0 do
        local job = table.remove(queue)
        curves[job.key] = wanted(job.key) and curve.of(choice.class(), job.stats) or nil
        seen = nil
        xiv.Character.apply()
    end
end, function()
    return CharacterFrame:IsShown() or GameTooltip:IsShown()
end)

local function curveOf(build)
    if curves[build.key] == nil then
        curves[build.key] = false
        queue[#queue + 1] = build
        background.wake(worker)
    end
    return curves[build.key]
end

local function loaded(link)
    local id = C_Item.GetItemInfoInstant(link)
    if not id or C_Item.IsItemDataCachedByID(id) then
        return id ~= nil
    end
    if not asked[id] then
        asked[id] = true
        C_Item.RequestLoadItemDataByID(id)
    end
    return false
end

local function measure(link, stats, hand)
    local found = loaded(link) and C_Item.GetItemStats(link)
    if not found then
        return nil
    end
    local total = 0
    for key, amount in pairs(found) do
        for _, name in ipairs(score.STATS[key] or {}) do
            total = total + (stats[name] or 0) * amount
        end
        if key == score.SPEED and hand then
            total = total + (stats[hand] or 0) * amount
        end
    end
    return total
end

local function worth(link, build, slot)
    if not link then
        return 0
    end
    local hand = score.HANDS[slot]
    local shelf = build.key .. (hand or "")
    known[shelf] = known[shelf] or {}
    local value = known[shelf][link]
    if not value then
        value = measure(link, build.stats, hand)
        known[shelf][link] = value
    end
    return value or 0
end

local function total(links, build)
    local sum = 0
    for slot = INVSLOT_FIRST_EQUIPPED, INVSLOT_LAST_EQUIPPED do
        sum = sum + worth(links[slot], build, slot)
    end
    return sum
end

local function levelOf(value, build)
    local marks = build.marks or curveOf(build)
    return marks and curve.levelOf(value, marks) or nil
end

local function bestFor(links, builds)
    local best = nil
    for _, build in ipairs(builds) do
        local value = total(links, build)
        local level = levelOf(value, build)
        if not best or (level or 0) > (best.level or 0) then
            best = { build = build, value = value, level = level, links = links }
        end
    end
    return best
end

local function worn()
    local links = {}
    for slot = INVSLOT_FIRST_EQUIPPED, INVSLOT_LAST_EQUIPPED do
        links[slot] = GetInventoryItemLink("player", slot)
    end
    return links
end

function score.now()
    if seen ~= GetTime() then
        seen, held = GetTime(), bestFor(worn(), choice.current())
    end
    return held
end

function score.linkAt(location)
    if location and location > 1 then
        local place = EquipmentManager_GetLocationData(location)
        if place.isBags then
            return C_Container.GetContainerItemLink(place.bag, place.slot)
        end
        if place.isPlayer then
            return GetInventoryItemLink("player", place.slot)
        end
    end
    return nil
end

function score.ofSet(id)
    local links, places = {}, C_EquipmentSet.GetItemLocations(id) or {}
    for slot, item in pairs(C_EquipmentSet.GetItemIDs(id)) do
        links[slot] = item > 0 and (score.linkAt(places[slot]) or "item:" .. item) or nil
    end
    return bestFor(links, choice.current()).level
end

local function trained(link)
    local class = xiv.GEAR_CLASSES[choice.class()]
    local _, _, _, _, _, kind, group = C_Item.GetItemInfoInstant(link)
    if kind == Enum.ItemClass.Weapon then
        return class.held[score.HELD[group]] or class.long[score.LONG[group]] or class.ranged[score.SHOT[group]] or false
    end
    if group == Enum.ItemArmorSubclass.Shield then
        return class.held[score.SHIELD] or false
    end
    return group <= Enum.ItemArmorSubclass.Generic or group > Enum.ItemArmorSubclass.Plate or group <= class.armor
end

local function later(link)
    local need = select(5, C_Item.GetItemInfo(link))
    return need ~= nil and need > UnitLevel("player")
end

local function swapped(now, link, slot, kind)
    local value = now.value - worth(now.links[slot], now.build, slot) + worth(link, now.build, slot)
    local main = now.links[score.MAIN]
    if kind == score.BOTH then
        return value - worth(now.links[score.OFF], now.build, score.OFF)
    end
    if slot == score.OFF and main and C_Item.GetItemInventoryTypeByID(main) == score.BOTH then
        return value - worth(main, now.build, score.MAIN)
    end
    return value
end

function score.gain(link, only)
    local id = C_Item.GetItemInfoInstant(link)
    local kind = loaded(link) and C_Item.GetItemInventoryTypeByID(id)
    local slots = kind and score.TAKES[kind]
    if not slots then
        return nil
    end
    local now, usable = score.now(), C_PlayerInfo.CanUseItem(id)
    if not trained(link) or not usable and not later(link) then
        return nil
    end

    local best = nil
    for _, slot in ipairs(only and { only } or slots) do
        if slot ~= score.OFF or kind ~= T.IndexWeaponType or CanDualWield() then
            best = math.max(best or -math.huge, swapped(now, link, slot, kind))
        end
    end
    if not best then
        return nil
    end
    local level = levelOf(best, now.build)
    return best - now.value, level and level - now.level, usable
end

function score.raises(link, only)
    if not link or not xiv.setting("gearMarks") then
        return false
    end
    local value, _, usable = score.gain(link, only)
    return usable and value > score.LEAST or false
end

local function wears(link)
    for _, held in pairs(score.now().links) do
        if held == link then
            return true
        end
    end
    return false
end

local function addLine(tooltip)
    if tooltip ~= GameTooltip and tooltip ~= ItemRefTooltip or not xiv.setting("gearTip") then
        return
    end
    local _, link = TooltipUtil.GetDisplayedItem(tooltip)
    if xiv.isSecret(link) or not link or wears(link) then
        return
    end
    local _, level = score.gain(link)
    if level then
        level = math.floor(level * 10 + 0.5) / 10
        local color = level > 0 and GREEN_FONT_COLOR or level < 0 and RED_FONT_COLOR or HIGHLIGHT_FONT_COLOR
        tooltip:AddLine(tr("Gear score: %1", string.format("%+.1f", level + 0)), color.r, color.g, color.b)
    end
end

function score.explain(tooltip)
    local now, color = score.now(), HIGHLIGHT_FONT_COLOR
    tooltip:AddLine(now.build.name, color.r, color.g, color.b)
    tooltip:AddLine(tr("The item level at which gear made for these talents would carry the stats you wear. Procs, set bonuses and enchants don't count."), nil, nil, nil, true)
end

function score.apply()
    choice.forget()
    seen = nil
    if InCombatLockdown() then
        return
    end
    for _, module in ipairs({ "Character", "Inventory", "Bank", "Shop", "Loot", "Rolls" }) do
        xiv[module].apply()
    end
end

xiv.on("PLAYER_LOGIN", function()
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, addLine)
end)
xiv.on("PLAYER_ENTERING_WORLD", function()
    score.now()
end)
xiv.on("ITEM_DATA_LOAD_RESULT", function(_, id)
    if asked[id] and not due then
        due = true
        C_Timer.After(0, function()
            due = false
            score.apply()
        end)
    end
end)
xiv.on("PLAYER_EQUIPMENT_CHANGED", function()
    seen = nil
    xiv.Character.apply()
end)
for _, event in ipairs({ "PLAYER_TALENT_UPDATE", "TRAIT_CONFIG_UPDATED", "ACTIVE_TALENT_GROUP_CHANGED", "PLAYER_LEVEL_CHANGED" }) do
    xiv.on(event, score.apply)
end
