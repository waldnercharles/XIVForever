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
score.LEAST = 0.0004
score.TIE = { piece = 0.0005, armor = 0.0002, dps = 0.002 }
score.SCALE = 10
score.SET = 16
score.HIT = { spell = { rating = CR_HIT_SPELL, less = 12 }, ranged = { rating = CR_HIT_RANGED, less = 3 }, melee = { rating = CR_HIT_MELEE, less = 3 } }
score.RATING = 10
score.WHITE = 27
score.SETTLE = 1

local curves, queue, known, facts, asked = {}, {}, {}, {}, {}
local parsed, steps = {}, {}
local innate = {}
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

local function parse(text)
    if not parsed[text] then
        local stats, speed = {}, 0
        for letter, amount in string.gmatch(text, "(%a)(%-?[%d.]+)") do
            if letter == xiv.GEAR_SPEED then
                speed = speed + amount
            else
                stats[xiv.GEAR_STATS[letter]] = tonumber(amount)
            end
        end
        parsed[text] = { stats = stats, speed = speed }
    end
    return parsed[text]
end

local function grow(stats, more)
    for name, amount in pairs(more) do
        stats[name] = (stats[name] or 0) + amount
    end
end

local function study(link)
    local listed = loaded(link) and C_Item.GetItemStats(link)
    if not listed then
        return nil
    end

    local id, stats = C_Item.GetItemInfoInstant(link), {}
    for key, amount in pairs(listed) do
        for _, name in ipairs(score.STATS[key] or {}) do
            stats[name] = (stats[name] or 0) + amount
        end
    end
    if xiv.GEAR_EFFECTS[id] then
        grow(stats, parse(xiv.GEAR_EFFECTS[id]).stats)
    end
    local enchant = xiv.GEAR_ENCHANTS[tonumber(string.match(link, "item:%d+:(%d+)"))]
    local T, speed = score.TIE, listed[score.SPEED] or 0
    return { id = id, tie = T.piece + T.armor * (stats.Armor or 0) + T.dps * speed, set = select(score.SET, C_Item.GetItemInfo(link)),
        plain = { stats = stats, speed = speed }, enchant = enchant and parse(enchant) }
end

local function factsOf(link)
    facts[link] = facts[link] or study(link)
    return facts[link]
end

local function price(part, build, hand)
    local total, stats = hand and (build.stats[hand] or 0) * part.speed or 0, build.stats
    for name, amount in pairs(part.stats) do
        if name ~= "HitRating" or not build.cap then
            total = total + (stats[name] or 0) * amount
        end
    end
    return total
end

local function worth(link, build, slot)
    local hand = score.HANDS[slot]
    local shelf = build.key .. (hand or "")
    known[shelf] = known[shelf] or {}
    local value = known[shelf][link]
    if not value then
        local item = factsOf(link)
        if not item then
            return nil
        end
        value = { item = item, plain = price(item.plain, build, hand), enchant = item.enchant and price(item.enchant, build, hand) or 0,
            hit = item.plain.stats.HitRating or 0, more = item.enchant and item.enchant.stats.HitRating or 0 }
        known[shelf][link] = value
    end
    return value
end

local function kindOf(build)
    return build.cap.spell and score.HIT.spell or build.role == "ranged" and score.HIT.ranged or score.HIT.melee
end

local function wornHit()
    local total = 0
    for slot = INVSLOT_FIRST_EQUIPPED, INVSLOT_LAST_EQUIPPED do
        local link = GetInventoryItemLink("player", slot)
        local item = link and factsOf(link)
        if link and not item then
            return nil
        end
        if item then
            total = total + (item.plain.stats.HitRating or 0) + (item.enchant and item.enchant.stats.HitRating or 0)
        end
    end
    return total
end

local function shownHit(kind)
    local bonus = GetCombatRatingBonus(kind.rating)
    local more = kind == score.HIT.spell and GetSpellHitModifier() or kind == score.HIT.ranged and GetRangedHitModifier() or GetHitModifier()
    if xiv.isSecret(bonus) or xiv.isSecret(more) then
        return nil
    end
    return bonus + more
end

local function innateHit(kind)
    if not innate[kind] then
        local gear, all = wornHit(), shownHit(kind)
        if not gear or not all then
            return 0
        end
        innate[kind] = math.max(0, all - gear / score.RATING)
    end
    return innate[kind]
end

local function hitWorth(rating, build)
    local cap = build.cap
    if not cap then
        return 0
    end
    local kind = kindOf(build)
    local own = innateHit(kind)
    local room = math.max(0, cap.at - (UnitLevel("player") < choice.FULL and kind.less or 0) - own) * score.RATING
    local rest = math.max(room, (score.WHITE - own) * score.RATING)
    return (build.stats.HitRating or 0) * math.min(rating, room) + (cap.past or 0) * math.max(0, math.min(rating, rest) - room)
end

local function stepsOf(set)
    if not steps[set] then
        steps[set] = {}
        for count, text in string.gmatch(xiv.GEAR_BONUSES[set] or "", "(%d+):(%S+)") do
            table.insert(steps[set], { count = tonumber(count), part = parse(text) })
        end
    end
    return steps[set]
end

local function bonusOf(sets, build)
    local total, hit = 0, 0
    for set, count in pairs(sets) do
        for _, step in ipairs(stepsOf(set)) do
            if count >= step.count then
                total, hit = total + price(step.part, build), hit + (step.part.stats.HitRating or 0)
            end
        end
    end
    return total, hit
end

function score.total(links, build, bare)
    local sum, tie, hit, sets, counted = 0, 0, 0, {}, {}
    for slot = INVSLOT_FIRST_EQUIPPED, INVSLOT_LAST_EQUIPPED do
        local value = links[slot] and worth(links[slot], build, slot)
        if value then
            local set, id = value.item.set, value.item.id
            sum = sum + value.plain + (bare and 0 or value.enchant)
            tie = tie + value.item.tie
            hit = hit + value.hit + (bare and 0 or value.more)
            if set and not counted[id] then
                counted[id], sets[set] = true, (sets[set] or 0) + 1
            end
        end
    end
    local bonus, more = bonusOf(sets, build)
    return sum + bonus + hitWorth(hit + more, build), tie
end

function score.setOf(link)
    local item = factsOf(link)
    return item and item.set
end

function score.hasBonus(set)
    return #stepsOf(set) > 0
end

function score.pointsFor(value, build)
    local marks = build.marks or curveOf(build)
    return marks and curve.levelOf(value, marks) * score.SCALE or nil
end

function score.best(links, builds)
    local best = nil
    for _, build in ipairs(builds) do
        local value = score.total(links, build)
        local points = score.pointsFor(value, build)
        if not best or (points or 0) > (best.points or 0) then
            best = { build = build, points = points, links = links }
        end
    end
    return best
end

function score.worn()
    local links = {}
    for slot = INVSLOT_FIRST_EQUIPPED, INVSLOT_LAST_EQUIPPED do
        links[slot] = GetInventoryItemLink("player", slot)
    end
    return links
end

function score.now()
    if seen ~= GetTime() then
        seen, held = GetTime(), score.best(score.worn(), choice.current())
        held.bare, held.tie = score.total(held.links, held.build, true)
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
    return score.best(links, choice.named((C_EquipmentSet.GetEquipmentSetInfo(id))) or choice.current()).points
end

function score.trained(link)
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
    local links, main = CopyTable(now.links), now.links[score.MAIN]
    links[slot] = link
    if kind == score.BOTH then
        links[score.OFF] = nil
    elseif slot == score.OFF and main and C_Item.GetItemInventoryTypeByID(main) == score.BOTH then
        links[score.MAIN] = nil
    end
    return score.total(links, now.build, true)
end

function score.gain(link, only)
    local id = C_Item.GetItemInfoInstant(link)
    local kind = loaded(link) and C_Item.GetItemInventoryTypeByID(id)
    local slots = kind and score.TAKES[kind]
    if not slots then
        return nil
    end
    local now, usable = score.now(), C_PlayerInfo.CanUseItem(id)
    if not score.trained(link) or not usable and not later(link) then
        return nil
    end

    local most, best = -math.huge, nil
    for _, slot in ipairs(only and { only } or slots) do
        if slot ~= score.OFF or kind ~= T.IndexWeaponType or CanDualWield() then
            local value, tie = swapped(now, link, slot, kind)
            if value + tie > most then
                most, best = value + tie, value
            end
        end
    end
    if not best then
        return nil
    end
    local points = score.pointsFor(best, now.build)
    return most - now.bare - now.tie, points and points - score.pointsFor(now.bare, now.build), usable, most - best - now.tie
end

function score.raises(link, only)
    if not link or not xiv.setting("gearMarks") then
        return false
    end
    local value, _, usable = score.gain(link, only)
    return usable and value > score.LEAST or false
end

function score.markBest(list)
    local best, top = nil, score.LEAST
    for _, item in ipairs(list) do
        local gain = not item.cannot and item.link and score.gain(item.link) or 0
        if gain > top then
            best, top = item, gain
        end
    end
    if best then
        best.upgrade = true
    end
end

local function wears(link)
    for _, held in pairs(score.now().links) do
        if held == link then
            return true
        end
    end
    return false
end

local function tieLine(link)
    local links = score.now().links
    for _, slot in ipairs(score.TAKES[C_Item.GetItemInventoryTypeByID(link)]) do
        if not links[slot] then
            return tr("Gear score: +0 (fills an empty slot)")
        end
    end
    return factsOf(link).plain.speed > 0 and tr("Gear score: +0 (more weapon damage)") or tr("Gear score: +0 (more armor)")
end

local function addLine(tooltip)
    if tooltip ~= GameTooltip and tooltip ~= ItemRefTooltip or not xiv.setting("gearTip") then
        return
    end
    local _, link = TooltipUtil.GetDisplayedItem(tooltip)
    if xiv.isSecret(link) or not link or wears(link) then
        return
    end
    local value, points, _, tie = score.gain(link)
    if not points then
        return
    end
    points = math.floor(points + 0.5)
    local color = points > 0 and GREEN_FONT_COLOR or points < 0 and RED_FONT_COLOR or HIGHLIGHT_FONT_COLOR
    local line = tr("Gear score: %1", string.format("%+d", points))
    if points == 0 and value > score.LEAST and tie > score.LEAST then
        color, line = GREEN_FONT_COLOR, tieLine(link)
    end
    tooltip:AddLine(line, color.r, color.g, color.b)
end

function score.explain(tooltip)
    local now, color = score.now(), HIGHLIGHT_FONT_COLOR
    tooltip:AddLine(now.build.name, color.r, color.g, color.b)
    tooltip:AddLine(tr("Ten points are worth one item level of gear made for this role. Enchants, set bonuses and procs count, and hit counts up to its cap."), nil, nil, nil, true)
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
    xiv.QuestPage.draw()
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
    xiv.on(event, function()
        innate = {}
        score.apply()
        C_Timer.After(score.SETTLE, function()
            innate = {}
            score.apply()
        end)
    end)
end
