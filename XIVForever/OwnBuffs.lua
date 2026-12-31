local _, xiv = ...

local tr = xiv.text

local buffs = {}
xiv.OwnBuffs = buffs

buffs.AUTO = "auto"
buffs.NONE = "none"
buffs.USUAL = "usual"
buffs.PREFER = "prefer"
buffs.NEVER = "never"
buffs.WISHES = "itemWishes"
buffs.LEAST = 0.08
buffs.TASTE = 0.001
buffs.SOON = 300
buffs.LURE_SOON = 30
buffs.SHARE = 6
buffs.WEAPON = 2
buffs.HANDS = { main = 16, off = 17 }
buffs.SEQUENCE = "/castsequence [@player] reset=combat/60 "
buffs.LAST_STEP = ", xiv"
buffs.SIT = "/sit"
buffs.REST = 1229741
buffs.WARMTH = { 1229739, 1283391, 1289723 }
buffs.CLASS_BUFFS = { stamina = { 1243, 21562 }, intellect = { 1459, 23028 }, spirit = { 14752, 27681 } }
buffs.ATTRIBUTES = { "strength", "agility", "stamina", "intellect", "spirit" }

buffs.ASPECTS = {
    strength = { label = ITEM_MOD_STRENGTH_SHORT, stat = "Strength", most = 25 },
    agility = { label = ITEM_MOD_AGILITY_SHORT, stat = "Agility", most = 25 },
    stamina = { label = ITEM_MOD_STAMINA_SHORT, stat = "Stamina", most = 25, always = true },
    intellect = { label = ITEM_MOD_INTELLECT_SHORT, stat = "Intellect", most = 25 },
    spirit = { label = ITEM_MOD_SPIRIT_SHORT, stat = "Spirit", most = 25 },
    attack = { label = ITEM_MOD_ATTACK_POWER_SHORT, stat = "AttackPower", other = "RangedAttackPower", most = 35 },
    crit = { label = ITEM_MOD_CRIT_RATING_SHORT, stat = "CritRating", per = 14, most = 2 },
    hit = { label = ITEM_MOD_HIT_RATING_SHORT, stat = "HitRating", per = 10, most = 2 },
    expertise = { label = ITEM_MOD_EXPERTISE_RATING_SHORT, stat = "ExpertiseRating", per = 10, most = 2 },
    haste = { label = ITEM_MOD_HASTE_RATING_SHORT, stat = "HasteRating", per = 10, most = 2 },
    spell = { label = ITEM_MOD_SPELL_DAMAGE_DONE_SHORT, stat = "SpellDamage", most = 35 },
    fire = { label = ITEM_MOD_FIRE_DAMAGE_DONE_SHORT, stat = "FireDamage", most = 40 },
    frost = { label = ITEM_MOD_FROST_DAMAGE_DONE_SHORT, stat = "FrostDamage", most = 40 },
    shadow = { label = ITEM_MOD_SHADOW_DAMAGE_DONE_SHORT, stat = "ShadowDamage", most = 40 },
    nature = { label = ITEM_MOD_NATURE_DAMAGE_DONE_SHORT, stat = "NatureDamage", most = 40 },
    holy = { label = ITEM_MOD_HOLY_DAMAGE_DONE_SHORT, stat = "HolyDamage", most = 40 },
    healing = { label = ITEM_MOD_SPELL_HEALING_DONE_SHORT, stat = "HealingPower", most = 40 },
    health = { label = tr("Maximum HP"), stat = "Stamina", per = 0.1, most = 400, always = true },
    armor = { label = RESISTANCE0_NAME, stat = "Armor", most = 450, always = true },
    healthRegen = { label = ITEM_MOD_HEALTH_REGENERATION_SHORT, stat = "HP5", most = 20 },
    mana = { label = tr("Maximum MP"), stat = "Intellect", per = 1 / 15, most = 2000 },
    manaRegen = { label = ITEM_MOD_MANA_REGENERATION_SHORT, stat = "MP5", most = 12 },
    resist = { label = tr("Resistances"), always = true, most = 25 },
}
buffs.OFFERS = {
    elixir = { "strength", "agility", "attack", "spell", "fire", "frost", "shadow", "nature", "holy", "healing", "intellect", "spirit",
        "stamina", "health", "armor", "healthRegen", "manaRegen" },
    scroll = { "strength", "agility", "intellect", "spirit", "stamina", "armor" },
    flask = { "health", "mana", "spell", "hit", "crit", "expertise", "haste", "resist" },
    meal = { "strength", "agility", "attack", "spell", "healing", "crit", "intellect", "spirit", "stamina" },
}
buffs.COATINGS = {
    instant = tr("Instant Poison"), deadly = tr("Deadly Poison"), crippling = tr("Crippling Poison"), numbing = tr("Mind-numbing Poison"),
    wound = tr("Wound Poison"), stone = tr("Sharpening Stone or Weightstone"), keen = tr("Elemental Sharpening Stone"),
    consecrated = tr("Consecrated Sharpening Stone"), wizard = tr("Wizard Oil"), mana = tr("Mana Oil"), blessed = tr("Blessed Wizard Oil"),
    frost = tr("Frost Oil"), shadow = tr("Shadow Oil"),
}
buffs.POISONS = { "instant", "deadly", "crippling", "numbing", "wound" }
buffs.COATS = { "stone", "keen", "consecrated", "wizard", "mana", "blessed", "frost", "shadow" }
buffs.BY_ROLE = {
    tank = { "keen", "stone" }, melee = { "keen", "stone" }, ranged = { "keen", "stone" }, magic = { "wizard", "mana" }, healer = { "mana", "wizard" },
}
buffs.ROGUE = { main = { "instant", "deadly", "wound", "keen", "stone" }, off = { "deadly", "instant", "wound", "keen", "stone" } }

local class = xiv.GearChoice.class()
local byAura = { elixir = {}, scroll = {}, flask = {}, meal = {} }
local eating = {}
local relevant = { [buffs.REST] = true }
local shields = nil
local active = { spells = {}, names = {}, ids = {} }

for group, auras in pairs(byAura) do
    for _, buff in pairs(xiv.OWN_BUFFS[group]) do
        auras[buff.aura], relevant[buff.aura] = buff, true
    end
end
for _, buff in pairs(xiv.OWN_BUFFS.meal) do
    eating[buff.eating], relevant[buff.eating] = true, true
end
for _, spell in ipairs(buffs.WARMTH) do
    relevant[spell] = true
end

function buffs.key(group, aspect)
    return "buff" .. class .. "_" .. group .. (aspect and "_" .. aspect or "")
end

function buffs.offered(group)
    local used, list = {}, {}
    for _, stat in ipairs(xiv.GearChoice.statsOf(class)) do
        used[stat] = true
    end
    for _, name in ipairs(buffs.OFFERS[group]) do
        local aspect = buffs.ASPECTS[name]
        if aspect.always or used[aspect.stat] or aspect.other and used[aspect.other] then
            list[#list + 1] = name
        end
    end
    return list
end

local offered = { elixir = buffs.offered("elixir"), scroll = buffs.offered("scroll"), flask = buffs.offered("flask"), meal = buffs.offered("meal") }

for _, group in ipairs({ "elixir", "scroll" }) do
    for _, name in ipairs(offered[group]) do
        xiv.DEFAULTS[buffs.key(group, name)] = buffs.USUAL
    end
end
for _, group in ipairs({ "flask", "meal", "main", "off" }) do
    xiv.DEFAULTS[buffs.key(group)] = buffs.AUTO
end

local function weights()
    return xiv.GearChoice.current()[1].stats
end

local function worth(stats, name, amount)
    local aspect = buffs.ASPECTS[name]
    local weight = (stats[aspect.stat] or 0) + (stats[aspect.other] or 0)
    return weight * (aspect.per or 1) * amount
end

function buffs.worth(buff)
    local stats, total = weights(), 0
    for name in pairs(buffs.ASPECTS) do
        if buff[name] then
            total = total + worth(stats, name, buff[name])
        end
    end
    for _, name in ipairs(buff.all and buffs.ATTRIBUTES or {}) do
        total = total + worth(stats, name, buff.all)
    end
    return total
end

local function topOf(stats, group)
    local top = 0
    for _, name in ipairs(offered[group]) do
        top = math.max(top, worth(stats, name, buffs.ASPECTS[name].most))
    end
    return top
end

function buffs.usual(group, name)
    local stats = weights()
    return worth(stats, name, buffs.ASPECTS[name].most) >= buffs.LEAST * topOf(stats, group)
end

local function chosen(group)
    local stats, db, list = weights(), xiv.db(), {}
    local least = buffs.LEAST * topOf(stats, group)
    for _, name in ipairs(offered[group]) do
        local wanted = db[buffs.key(group, name)]
        if wanted == nil then
            wanted = worth(stats, name, buffs.ASPECTS[name].most) >= least
        end
        if wanted then
            list[#list + 1] = name
        end
    end
    return list
end

function buffs.wish(id)
    local wishes = xiv.db()[buffs.WISHES]
    return wishes and wishes[id]
end

function buffs.setWish(id, wish)
    local wishes = CopyTable(xiv.db()[buffs.WISHES] or {})
    wishes[id] = wish
    if next(wishes) == nil then
        wishes = nil
    end
    xiv.Schema.put(xiv.Schema.byKey[buffs.WISHES], wishes)
end

local function classBuffs()
    if shields then
        return shields
    end
    shields = {}
    for aspect, spells in pairs(buffs.CLASS_BUFFS) do
        for _, spell in ipairs(spells) do
            shields[C_Spell.GetSpellName(spell)] = aspect
        end
    end
    return shields
end

local function matters(aura)
    return not xiv.isSecret(aura.spellId) and (relevant[aura.spellId] or classBuffs()[aura.name]) ~= nil
end

local function readAuras()
    local seen, index = { spells = {}, names = {}, ids = {} }, 1
    local aura = C_UnitAuras.GetAuraDataByIndex("player", index, "HELPFUL")
    while aura do
        if matters(aura) then
            local left, soon = math.huge, 0
            if aura.expirationTime > 0 then
                left, soon = aura.expirationTime - GetTime(), math.min(buffs.SOON, aura.duration / buffs.SHARE)
            end
            local known = { left = left, wake = left - soon }
            seen.spells[aura.spellId], seen.names[aura.name], seen.ids[aura.auraInstanceID] = known, known, true
        end
        index = index + 1
        aura = C_UnitAuras.GetAuraDataByIndex("player", index, "HELPFUL")
    end
    return seen
end

function buffs.look()
    local ok, seen = pcall(readAuras)
    active = ok and seen or active
end

local function anyKnown(ids)
    for _, id in ipairs(ids or {}) do
        if active.ids[id] then
            return true
        end
    end
    return false
end

function buffs.touches(change)
    if not change or change.isFullUpdate then
        return true
    end
    for _, aura in ipairs(change.addedAuras or {}) do
        if matters(aura) then
            return true
        end
    end
    return anyKnown(change.removedAuraInstanceIDs) or anyKnown(change.updatedAuraInstanceIDs)
end

local function held(aura)
    if not aura or aura.wake <= 0 then
        return false
    end
    if aura.wake < math.huge then
        xiv.OwnActions.wakeAfter(aura.wake)
    end
    return true
end

local function classBuff(aspect)
    for name, given in pairs(classBuffs()) do
        if given == aspect and held(active.names[name]) then
            return active.names[name]
        end
    end
    return nil
end

local function coverOf(group, aspect)
    local best, most = nil, 0
    for spell, aura in pairs(active.spells) do
        local buff = byAura[group][spell] or group == "scroll" and byAura.elixir[spell]
        local amount = buff and buff[aspect] or 0
        if amount > most and held(aura) then
            best, most = aura, amount
        end
    end
    local shield = group == "scroll" and classBuff(aspect)
    if shield then
        return shield, math.huge
    end
    return best, most
end

local function carried(group, found)
    local list = {}
    for id in pairs(found) do
        local buff = xiv.OWN_BUFFS[group][id]
        local item = buff and xiv.OwnActions.candidate(id)
        if item then
            item.buff = buff
            list[#list + 1] = item
        end
    end
    return list
end

local function breadth(buff)
    local count = 0
    for _ in pairs(buff) do
        count = count + 1
    end
    return count
end

local function beats(a, b)
    if not b then
        return true
    elseif a.able ~= b.able then
        return a.able > b.able
    elseif a.order ~= b.order then
        return a.order < b.order
    elseif a.worth ~= b.worth then
        return a.worth > b.worth
    end
    local wide, narrow = breadth(a.buff), breadth(b.buff)
    if wide ~= narrow then
        return wide > narrow
    elseif a.count ~= b.count then
        return a.count < b.count
    end
    return a.id < b.id
end

local function bestOf(list, worthOf)
    local best = nil
    for _, item in ipairs(list) do
        item.worth = worthOf(item.buff)
        if item.worth and beats(item, best) then
            best = item
        end
    end
    return best and { id = best.id, count = best.count, buff = best.buff, amount = best.worth }
end

local function useText(id)
    return "/use item:" .. id
end

local function sequence(list)
    if #list == 0 then
        return xiv.OwnActions.NOTHING
    end
    local steps = {}
    for index, item in ipairs(list) do
        steps[index] = "item:" .. item.id
    end
    local room = xiv.OwnActions.LONGEST - #buffs.SEQUENCE - #buffs.LAST_STEP
    while #table.concat(steps, ", ") > room do
        steps[#steps] = nil
    end
    return buffs.SEQUENCE .. table.concat(steps, ", ") .. buffs.LAST_STEP
end

function buffs.pickEach(entry, found)
    local group = entry.group
    local list, bag, used = { lines = {} }, carried(group, found), {}
    for _, name in ipairs(chosen(group)) do
        local best = bestOf(bag, function(buff) return buff[name] end)
        local cover, amount = coverOf(group, name)
        local done = cover ~= nil and (not best or amount >= best.amount)
        list.lines[#list.lines + 1] = { label = buffs.ASPECTS[name].label, left = done and cover.left, id = best and best.id }
        if done then
            list.idle = list.idle or best and best.id
        elseif best and not used[best.id] then
            used[best.id] = true
            list[#list + 1] = best
        end
    end
    list.text = sequence(list)
    return list
end

function buffs.pickOne(entry, found)
    local group, wanted = entry.group, xiv.setting(buffs.key(entry.group))
    local best = bestOf(carried(group, found), function(buff)
        if wanted ~= buffs.AUTO then
            return buff[wanted]
        end
        local value = buffs.worth(buff)
        if group == "meal" then
            return value + (buff.stamina or 0) * buffs.TASTE
        end
        return value > 0 and value or nil
    end)
    local list = {}
    for spell, aura in pairs(active.spells) do
        if byAura[group][spell] and held(aura) or group == "meal" and eating[spell] then
            list.left = aura.left
        end
    end
    if list.left then
        list.idle, list.text = best and best.id, xiv.OwnActions.NOTHING
    else
        list[1], list.text = best, best and useText(best.id) or xiv.OwnActions.NOTHING
    end
    return list
end

local function weaponIn(slot)
    local id = GetInventoryItemID("player", slot)
    if not id then
        return nil
    end
    local _, _, _, _, _, family, kind = C_Item.GetItemInfoInstant(id)
    return family == buffs.WEAPON and kind or nil
end

local function kindsFor(hand)
    local wanted = xiv.setting(buffs.key(hand))
    if wanted == buffs.NONE then
        return {}
    elseif wanted ~= buffs.AUTO then
        return { wanted }
    elseif class == "ROGUE" then
        return buffs.ROGUE[hand]
    end
    return buffs.BY_ROLE[xiv.GearChoice.current()[1].role]
end

local function coatFor(bag, kinds, weapon)
    local places = {}
    for index, kind in ipairs(kinds) do
        places[kind] = index
    end
    return bestOf(bag, function(buff)
        if not places[buff.kind] or buff.fits ~= 0 and bit.band(buff.fits, bit.lshift(1, weapon)) == 0 then
            return nil
        end
        return buff.rank - 100 * places[buff.kind]
    end)
end

function buffs.pickCoating(entry, found)
    local list, bag = { lines = {}, text = xiv.OwnActions.NOTHING }, carried("coating", found)
    local onMain, mainLeft, _, _, onOff, offLeft = GetWeaponEnchantInfo()
    local soon = entry.lure and buffs.LURE_SOON or buffs.SOON
    for _, hand in ipairs(entry.lure and { "main" } or { "main", "off" }) do
        local slot, weapon = buffs.HANDS[hand], weaponIn(buffs.HANDS[hand])
        local kinds = entry.lure and { "lure" } or kindsFor(hand)
        if weapon and #kinds > 0 then
            local best = coatFor(bag, kinds, weapon)
            local on, left = hand == "main" and onMain, mainLeft
            if hand == "off" then
                on, left = onOff, offLeft
            end
            left = on and left / 1000 or 0
            local done = left > soon
            list.lines[#list.lines + 1] = { label = hand == "main" and INVTYPE_WEAPONMAINHAND or INVTYPE_WEAPONOFFHAND, left = done and left,
                id = best and best.id }
            if done then
                xiv.OwnActions.wakeAfter(left - soon)
                list.idle = list.idle or best and best.id
            elseif best then
                list[#list + 1] = best
                list.text = #list == 1 and useText(best.id) .. "\n/use " .. slot or list.text
            end
        end
    end
    return list
end

local function ready(bag)
    local list = {}
    for _, item in ipairs(bag) do
        local left = xiv.OwnActions.waiting(item.id)
        if left > 0 then
            xiv.OwnActions.wakeAfter(left)
        else
            list[#list + 1] = item
        end
    end
    return list
end

local function warm()
    for _, spell in ipairs(buffs.WARMTH) do
        if active.spells[spell] then
            return true
        end
    end
    return false
end

local function rankOf(buff)
    return buff.rank
end

function buffs.pickCamp(_, found)
    local kits, near = carried("campfire", found), warm()
    local rest, fire = active.spells[buffs.REST], bestOf(ready(kits), rankOf)
    if held(rest) then
        return { left = rest.left, idle = fire and fire.id, text = xiv.OwnActions.NOTHING }
    end
    local next = fire
    if near or not fire then
        next = bestOf(ready(carried("camp", found)), function(buff) return buffs.worth(buff) + buff.rank * buffs.TASTE end)
    end
    if near and not next then
        return { act = "sit", text = buffs.SIT }
    end
    next = next or bestOf(kits, rankOf)
    return { next, text = next and useText(next.id) or xiv.OwnActions.NOTHING }
end

function buffs.addLines(list)
    for _, line in ipairs(list.lines) do
        if line.left then
            local left = line.left < math.huge and SecondsToTime(line.left, true) or tr("Active")
            GameTooltip:AddDoubleLine(line.label, left, 1, 1, 1, 0.5, 1, 0.5)
        elseif line.id then
            GameTooltip:AddDoubleLine(line.label, C_Item.GetItemNameByID(line.id) or "", 1, 1, 1, 1, 0.82, 0)
        else
            GameTooltip:AddDoubleLine(line.label, tr("None in your bags"), 1, 1, 1, 0.5, 0.5, 0.5)
        end
    end
end

function buffs.values(group)
    local list = { { value = buffs.AUTO, label = tr("Automatic"), text = tr("Use the item that suits your role best.") } }
    for _, name in ipairs(offered[group]) do
        local label = buffs.ASPECTS[name].label
        list[#list + 1] = { value = name, label = label, text = tr("Use only items that give %1.", label) }
    end
    return list
end

function buffs.coats()
    local list = {
        { value = buffs.AUTO, label = tr("Automatic"), text = class == "ROGUE"
            and tr("Use Instant Poison on the main hand and Deadly Poison on the off hand. Without poison, use a stone.")
            or tr("Use a stone for physical damage dealers and tanks, wizard oil for casters, and mana oil for healers.") },
        { value = buffs.NONE, label = tr("None"), text = tr("Leave this hand alone.") },
    }
    for _, group in ipairs(class == "ROGUE" and { buffs.POISONS, buffs.COATS } or { buffs.COATS }) do
        for _, kind in ipairs(group) do
            list[#list + 1] = { value = kind, label = buffs.COATINGS[kind], text = tr("Use only this kind, the strongest in your bags first.") }
        end
    end
    return list
end

local WISHES = {
    { value = buffs.AUTO, label = tr("Automatic"), text = tr("Let the button choose by the item's strength.") },
    { value = buffs.PREFER, label = tr("Use first"), text = tr("Use this item before any other of its kind.") },
    { value = buffs.NEVER, label = tr("Never use"), text = tr("Never use this item.") },
}

local function itemRow(id)
    return { id = "wish" .. id, kind = "choice", tab = "items", label = C_Item.GetItemNameByID(id) or tostring(id), values = WISHES,
        default = buffs.AUTO, text = tr("Choose whether the buttons on the Items page may use this item."),
        read = function() return buffs.wish(id) or buffs.AUTO end,
        write = function(value) buffs.setWish(id, value ~= buffs.AUTO and value or nil) end }
end

local function known(id)
    for _, group in pairs(xiv.OWN_ITEMS) do
        if group[id] then
            return true
        end
    end
    for _, group in pairs(xiv.OWN_BUFFS) do
        if group[id] then
            return true
        end
    end
    return false
end

local rows = nil

function buffs.forget()
    rows = nil
end

local function buildRows()
    local found, list = xiv.OwnActions.bagItems(), {}
    for id in pairs(xiv.db()[buffs.WISHES] or {}) do
        found[id] = true
    end
    for id in pairs(found) do
        if known(id) then
            list[#list + 1] = itemRow(id)
        end
    end
    table.sort(list, function(a, b) return a.label < b.label end)
    return list
end

function buffs.addRows(out)
    rows = rows or buildRows()
    if #rows == 0 then
        return
    end
    out[#out + 1] = { section = tr("Items in your bags") }
    for _, entry in ipairs(rows) do
        out[#out + 1] = { entry = entry }
    end
end

function buffs.reset()
    local any = xiv.db()[buffs.WISHES] ~= nil
    xiv.Schema.put(xiv.Schema.byKey[buffs.WISHES], nil)
    return any
end

function buffs.apply()
    xiv.OwnActions.queue()
end
