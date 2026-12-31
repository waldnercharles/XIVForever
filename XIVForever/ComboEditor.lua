local _, xiv = ...

local tr = xiv.text

local editor = {}
xiv.ComboEditor = editor

local book = xiv.ComboBook
local combos = xiv.Combos
local WHEN = combos.WHEN

editor.CONDITIONS = 2
editor.POINTS = 5
editor.ENEMIES = 8
editor.SECONDS = { 2, 3, 4, 5, 6, 8, 10, 15, 20, 30 }
editor.LEFT = { 1, 2, 3, 4, 5, 6, 8, 10, 15 }
editor.HEALTH = { 5, 10, 15, 20, 25, 30, 35, 40, 50, 60, 70, 80, 90 }
editor.AMOUNTS = { 10, 15, 20, 25, 30, 35, 40, 45, 50, 60, 70, 80, 90, 100 }
editor.YARDS = { 5, 8, 10, 15, 20, 25, 30, 35, 40 }
editor.CROP = { 0.07, 0.93, 0.07, 0.93 }
editor.ADD = "Add"
editor.OTHER_PART = { prepull = "priority", priority = "prepull" }
editor.SECTIONS = {
    prepull = { section = tr("Before the fight") },
    priority = { section = tr("In the fight, first to last") },
    heal = { section = tr("Healing, first to last") },
}
editor.HAS_POINTS = { ROGUE = true, DRUID = true }
editor.POWERS = { WARRIOR = { 1 }, ROGUE = { 3 }, DRUID = { 0, 1, 3 } }
editor.MANA = { 0 }
editor.POWER = {
    [0] = {
        name = tr("Mana"), text = tr("Check how much of your mana you have."),
        over = function(count) return tr("%1%+ mana", count), tr("You have at least %1% of your mana.", count) end,
        under = function(count) return tr("Under %1% mana", count), tr("You have less than %1% of your mana.", count) end,
    },
    [1] = {
        name = tr("Rage"), text = tr("Check how much rage you have."),
        over = function(count) return tr("%1+ rage", count), tr("You have at least %1 rage.", count) end,
        under = function(count) return tr("Under %1 rage", count), tr("You have less than %1 rage.", count) end,
    },
    [3] = {
        name = tr("Energy"), text = tr("Check how much energy you have."),
        over = function(count) return tr("%1+ energy", count), tr("You have at least %1 energy.", count) end,
        under = function(count) return tr("Under %1 energy", count), tr("You have less than %1 energy.", count) end,
    },
}
editor.NONE = {
    sting = { on = "target", label = tr("No sting on target"), text = tr("The target has none of your stings.") },
    curse = { on = "target", label = tr("No curse on target"), text = tr("The target has none of your curses.") },
    bane = { on = "target", label = tr("No bane on target"), text = tr("The target has none of your banes.") },
    seal = { on = "you", label = tr("No seal on you"), text = tr("You have no seal.") },
    aspect = { on = "you", label = tr("No aspect on you"), text = tr("You have no aspect.") },
    shield = { on = "you", label = tr("No shield on you"), text = tr("You have none of your elemental shields.") },
    armor = { on = "you", label = tr("No armor on you"), text = tr("You have none of your armor spells.") },
    totem = { on = "you", label = tr("No such totem"), text = tr("No totem of this element is standing.") },
}

editor.cache = {}

local function icon(spell)
    return { file = C_Spell.GetSpellTexture(spell), coords = editor.CROP }
end

local function nameOf(spell)
    return C_Spell.GetSpellName(spell) or tostring(spell)
end

local function noneOf(spell)
    return editor.NONE[spell.totem and "totem" or spell.kind]
end

local function endingLabel(when, name)
    if when.count then
        return tr("Under %1, or %2 s left", when.count, when.left),
            tr("%1 is there fewer than %2 times, or ends within %3 seconds. Only effects you cast yourself are timed.", name, when.count, when.left)
    end
    return tr("Under %1 s left", when.left),
        tr("%1 is missing, or ends within %2 seconds. Only effects you cast yourself are timed.", name, when.left)
end

local LABELS = {
    [WHEN.TARGET_LACKS] = function(when, name)
        if when.left then
            return endingLabel(when, name)
        end
        if when.count then
            return when.aura and tr("Under %1 %2 on target", when.count, name) or tr("Under %1 on target", when.count),
                tr("%1 is on the target fewer than %2 times.", name, when.count)
        end
        return when.aura and tr("No %1 on target", name) or tr("Not on target"), tr("%1 is not on the target.", name)
    end,
    [WHEN.TARGET_HAS] = function(when, name)
        if when.count then
            return tr("%1+ %2 on target", when.count, name), tr("%1 is on the target at least %2 times.", name, when.count)
        end
        return tr("%1 on target", name), tr("%1 is on the target.", name)
    end,
    [WHEN.YOU_LACK] = function(when, name)
        if when.left then
            return endingLabel(when, name)
        end
        if when.count then
            return when.aura and tr("Under %1 %2 on you", when.count, name) or tr("Under %1 on you", when.count),
                tr("You have %1 fewer than %2 times.", name, when.count)
        end
        return when.aura and tr("No %1 on you", name) or tr("Not on you"), tr("You do not have %1.", name)
    end,
    [WHEN.YOU_HAVE] = function(when, name)
        if when.count then
            return tr("%1+ %2 on you", when.count, name), tr("You have %1 at least %2 times.", name, when.count)
        end
        return tr("%1 on you", name), tr("You have %1.", name)
    end,
    [WHEN.TARGET_NONE] = function(_, _, spell)
        return noneOf(spell).label, noneOf(spell).text
    end,
    [WHEN.YOU_NONE] = function(_, _, spell)
        return noneOf(spell).label, noneOf(spell).text
    end,
    [WHEN.ENEMIES] = function(when)
        return tr("%1+ enemies", when.count),
            tr("At least %1 enemies fight near you, or near the target for a ranged ability.", when.count)
    end,
    [WHEN.POINTS] = function(when)
        return when.count == editor.POINTS and tr("%1 combo points", when.count) or tr("%1+ combo points", when.count),
            tr("You have at least %1 combo points on the target.", when.count)
    end,
    [WHEN.ELITE] = function()
        return tr("Elite or boss"), tr("The target is an elite, a rare elite or a boss.")
    end,
    [WHEN.BOSS] = function()
        return tr("Boss"), tr("The target is a boss, or you are in a boss fight.")
    end,
    [WHEN.SHORT] = function()
        return tr("Too little power"),
            tr("You cannot afford the step that would light next. You have too little mana, rage or energy.")
    end,
    [WHEN.KILLS] = function()
        return tr("Would kill the target"),
            tr("This ability should kill the target. The estimate starts from its numbers and learns from your fights.")
    end,
    [WHEN.DYING] = function(when)
        return tr("Dies within %1 s", when.count),
            tr("The target dies within %1 seconds at the pace its health is falling.", when.count)
    end,
    [WHEN.HEALTH] = function(when)
        return tr("Target: %1%+ health", when.count), tr("The target has at least %1% of its health.", when.count)
    end,
    [WHEN.HEALTH_UNDER] = function(when)
        return tr("Target: under %1% health", when.count), tr("The target has less than %1% of its health.", when.count)
    end,
    [WHEN.YOUR_HEALTH] = function(when)
        return tr("You: %1%+ health", when.count), tr("You have at least %1% of your health.", when.count)
    end,
    [WHEN.YOUR_HEALTH_UNDER] = function(when)
        return tr("You: under %1% health", when.count), tr("You have less than %1% of your health.", when.count)
    end,
    [WHEN.POWER] = function(when)
        return editor.POWER[when.power].over(when.count)
    end,
    [WHEN.POWER_UNDER] = function(when)
        return editor.POWER[when.power].under(when.count)
    end,
    [WHEN.READY] = function(_, name)
        return tr("%1 ready", name), tr("%1 is on your hotbar and off cooldown.", name)
    end,
    [WHEN.COOLING] = function(_, name)
        return tr("%1 on cooldown", name), tr("%1 is on cooldown, or not on your hotbar.", name)
    end,
    [WHEN.UNLEARNED] = function(_, name)
        return tr("Without %1", name), tr("You have not learned %1.", name)
    end,
    [WHEN.NEAR] = function(when)
        if when.count == combos.TOUCH then
            return tr("In melee range"), tr("The target is close enough for melee attacks.")
        end
        return tr("Within %1 yards", when.count), tr("The target is within %1 yards.", when.count)
    end,
    [WHEN.BEYOND] = function(when)
        if when.count == combos.TOUCH then
            return tr("Out of melee range"), tr("The target is too far for melee attacks.")
        end
        return tr("Beyond %1 yards", when.count), tr("The target is farther than %1 yards.", when.count)
    end,
    [WHEN.MOVING] = function()
        return tr("While moving"), tr("You are moving.")
    end,
    [WHEN.STILL] = function()
        return tr("Standing still"), tr("You are not moving.")
    end,
    [WHEN.HELD] = function()
        return tr("Crowd controlled"), tr("The target is stunned, asleep, rooted, feared or otherwise under crowd control.")
    end,
    [WHEN.FREE] = function()
        return tr("Not crowd controlled"), tr("The target is not under any crowd control.")
    end,
    [WHEN.ON_YOU] = function()
        return tr("Attacking you"), tr("The target is attacking you.")
    end,
    [WHEN.LOST] = function()
        return tr("Attacking your group"),
            tr("You are the tank, and the target is attacking someone else in your group. This never lights for a damage or healer role, or while another tank has the target.")
    end,
    [WHEN.GROUP] = function()
        return tr("In a group"), tr("You are in a party or raid.")
    end,
    [WHEN.FITS] = function()
        return tr("Heals without waste"),
            tr("The target is missing at least as much health as this ability heals. With several ranks on your hotbar, the largest one that fits lights.")
    end,
    [WHEN.TALENT] = function(when)
        return tr("With %1", nameOf(when.spell)), tr("You have the talent %1.", nameOf(when.spell))
    end,
}

function editor.describe(step, when)
    return LABELS[when.is](when, nameOf(when.aura or step.spell), combos.spells[step.spell])
end

local function hotbar()
    local found = {}
    for _, slot in ipairs(xiv.Placement.slots()) do
        local kind, id, subType = GetActionInfo(slot)
        if not xiv.isSecret(id) and (kind == "spell" or kind == "macro" and subType == "spell") and combos.keyOf[id] then
            found[combos.keyOf[id]] = true
        end
    end
    return found
end

local function edit(change)
    local key = book.key()
    local list = book.draft(key)
    change(list)
    book.write(key, list)
end

local function show(part, index)
    xiv.Menu.select(part .. index)
end

local function compact(step)
    if not step[1] then
        step[1], step[2] = step[2], nil
    end
end

local function fits(when, spell)
    if when.is == WHEN.KILLS then
        return xiv.HIT_SPELLS[combos.spells[spell].ranks[1]] ~= nil
    end
    if when.is == WHEN.FITS then
        return xiv.HEAL_SPELLS[combos.spells[spell].ranks[1]] ~= nil
    end
    if when.is == WHEN.TARGET_NONE or when.is == WHEN.YOU_NONE then
        return noneOf(combos.spells[spell]) ~= nil
    end
    local own = when.is == WHEN.TARGET_LACKS or when.is == WHEN.TARGET_HAS or when.is == WHEN.YOU_LACK or when.is == WHEN.YOU_HAVE
    return not own or when.aura ~= nil or combos.spells[spell].auras ~= nil
end

local function setCondition(entry, slot, when)
    edit(function(list)
        local step = list[entry.part][entry.index]
        step[slot] = when
        compact(step)
        if when and step[1] == when then
            xiv.Menu.state.slot = 2
        end
    end)
end

local function setAbility(entry, spell)
    edit(function(list)
        local step = list[entry.part][entry.index]
        step.spell = spell
        for index = 1, editor.CONDITIONS do
            if step[index] and not fits(step[index], spell) then
                step[index] = nil
            end
        end
        compact(step)
    end)
end

local function insert(part, index, step)
    edit(function(list) table.insert(list[part], index, step) end)
    show(part, index)
end

local function byLabel(a, b)
    return a.label < b.label
end

local function addAll(out, items, group)
    table.sort(items, byLabel)
    for _, item in ipairs(items) do
        item.group = group
        out[#out + 1] = item
    end
end

local function abilityMenu(title, current, helpful, choose)
    local bars, placed, learned, other, listed = hotbar(), {}, {}, {}, {}
    for _, list in pairs(book.shipped()) do
        for _, part in ipairs(type(list) == "table" and book.parts() or {}) do
            for _, step in ipairs(list[part]) do
                listed[step.spell] = true
            end
        end
    end
    for key, spell in pairs(combos.spells) do
        if spell.ranks and (not helpful or C_Spell.IsSpellHelpful(key)) then
            local item = { label = nameOf(key), value = key, icon = icon(key), current = key == current }
            if bars[key] then
                item.text = tr("This ability is on your hotbar.")
                placed[#placed + 1] = item
            elseif combos.known(key) then
                item.text = tr("You know this ability, but it is not on your hotbar. A step lights only while its ability is on the hotbar.")
                item.dim = true
                learned[#learned + 1] = item
            elseif listed[key] or item.current then
                item.text = tr("You have not learned this ability. The list skips the step until you learn it.")
                item.dim = true
                other[#other + 1] = item
            end
        end
    end

    local items = {}
    addAll(items, placed, 1)
    addAll(items, learned, 2)
    addAll(items, other, 3)
    return { title = title, help = tr("Abilities on your hotbar come first, then the rest of what you have learned."), items = items,
        choose = choose }
end

local function countMenu(title, text, help, counts, current, choose)
    local items = {}
    for _, count in ipairs(counts) do
        items[#items + 1] = { label = count.label, value = count.value, current = count.value == current }
    end
    return { title = title, text = text, help = help, items = items, choose = choose }
end

local function same(a, b)
    return b ~= nil and a.is == b.is and a.count == b.count and a.power == b.power and a.left == b.left
end

local function oneOf(title, text, help, groups, was, choose)
    local items = {}
    for group, whens in ipairs(groups) do
        for _, when in ipairs(whens) do
            local label, about = LABELS[when.is](when, when.aura and nameOf(when.aura))
            items[#items + 1] = { group = group, label = label, text = about, value = when, current = same(when, was) }
        end
    end
    return { title = title, text = text, help = help, items = items, choose = choose }
end

local function each(is, counts, power)
    local out = {}
    for _, count in ipairs(counts) do
        out[#out + 1] = { is = is, count = count, power = power }
    end
    return out
end

local function leftMenu(title, text, key, count, was, choose)
    local counts = {}
    for _, seconds in ipairs(editor.LEFT) do
        if seconds < xiv.EFFECT_SECONDS[key] then
            counts[#counts + 1] = { value = seconds, label = tr("%1 seconds", seconds) }
        end
    end
    return countMenu(title, text, tr("With how many seconds left?"), counts, was and was.left, function(left) choose(count, left) end)
end

local function upTo(low, high, label)
    local out = {}
    for value = low, high do
        out[#out + 1] = { value = value, label = label(value) }
    end
    return out
end

local function orMore(value)
    return tr("%1 or more", value)
end

local function under(value)
    return value == 1 and tr("None") or tr("Fewer than %1", value)
end

local function stacksMenu(key, lacks, was, choose)
    return countMenu(nameOf(key), tr("It stacks up to %1 times.", combos.spells[key].stacks),
        lacks and tr("How few of it?") or tr("How many of it?"),
        upTo(1, combos.spells[key].stacks, lacks and under or orMore), was or 1,
        function(value)
            choose(value > 1 and value or nil)
        end)
end

local function auraSide(key, spell)
    if spell.on then
        return spell.on
    end
    return C_Spell.IsSpellHarmful(key) and "target" or "you"
end

local function offered(key, spell, side)
    if side == "friend" then
        return spell.on == "target" or not spell.on and C_Spell.IsSpellHelpful(key)
    end
    return auraSide(key, spell) == side
end

local function auraMenu(title, text, side, lacks, was, choose)
    local learned, other = {}, {}
    for key, spell in pairs(combos.spells) do
        if spell.auras and offered(key, spell, side) then
            local item = { label = nameOf(key), value = key, icon = icon(key), current = was ~= nil and was.aura == key }
            if not spell.ranks or combos.known(key) then
                learned[#learned + 1] = item
            elseif item.current then
                item.dim = true
                other[#other + 1] = item
            end
        end
    end
    local items = {}
    addAll(items, learned, 1)
    addAll(items, other, 2)
    return { title = title, text = text, help = tr("Which effect?"), items = items, choose = function(key)
        if combos.spells[key].stacks then
            return stacksMenu(key, lacks, was and was.aura == key and was.count, function(count) choose(key, count) end)
        end
        return choose(key, nil)
    end }
end

local function abilityState(was, set)
    return abilityMenu(tr("Another ability"), was and was.aura, false, function(key)
        return oneOf(nameOf(key), nil, tr("What about it?"), { { { is = WHEN.READY, aura = key }, { is = WHEN.COOLING, aura = key },
            { is = WHEN.UNLEARNED, aura = key } } }, was and was.aura == key and was or nil, set)
    end)
end

local function conditionMenu(entry, slot)
    local step, healing = entry.step, entry.part == "heal"
    local spell = combos.spells[step.spell]
    local was = step[slot]
    local name = nameOf(step.spell)
    local side = spell.auras and auraSide(step.spell, spell)
    if healing and side == "you" then
        side = "target"
    end
    local items = {}

    local function set(when)
        setCondition(entry, slot, when)
        return nil
    end
    local function now(is, onAura)
        return was ~= nil and was.is == is and (onAura == nil or (was.aura ~= nil) == onAura)
    end
    local function item(group, label, text, current, run)
        items[#items + 1] = { group = group, label = label, text = text, current = current, value = run }
    end
    local function plain(group, is)
        local label, text = editor.describe(step, { is = is })
        item(group, label, text, now(is), function() return set({ is = is }) end)
    end
    local function own(group, is)
        local label, text = editor.describe(step, { is = is })
        item(group, label, text, now(is, false) and not was.left, function()
            if spell.stacks then
                return stacksMenu(step.spell, true, now(is, false) and was.count, function(count)
                    return set({ is = is, count = count })
                end)
            end
            return set({ is = is })
        end)
        if not xiv.EFFECT_SECONDS[step.spell] then
            return
        end
        local title, about = tr("Missing or running out"), tr("Set how early to refresh it. Only the time of your own cast counts.")
        local current = now(is, false) and was.left ~= nil
        item(group, title, about, current, function()
            local function choose(count, left)
                return set({ is = is, count = count, left = left })
            end
            if spell.stacks then
                return stacksMenu(step.spell, true, current and was.count, function(count)
                    return leftMenu(title, about, step.spell, count, current and was or nil, choose)
                end)
            end
            return leftMenu(title, about, step.spell, nil, current and was or nil, choose)
        end)
    end
    local function effect(group, is, on, lacks, label, text)
        item(group, label, text, now(is, true), function()
            return auraMenu(label, text, on, lacks, now(is, true) and was or nil, function(aura, count)
                return set({ is = is, aura = aura, count = count })
            end)
        end)
    end
    local function amount(group, is, label, text, help, counts)
        item(group, label, text, now(is), function()
            return countMenu(label, text, help, counts, now(is) and was.count, function(count)
                return set({ is = is, count = count })
            end)
        end)
    end
    local function several(group, label, text, help, ...)
        local groups, current = { ... }, false
        for _, whens in ipairs(groups) do
            current = current or now(whens[1].is) and was.power == whens[1].power
        end
        item(group, label, text, current, function() return oneOf(label, text, help, groups, was, set) end)
    end

    item(0, tr("No condition"), tr("Add no other condition."), was == nil, function() return set(nil) end)
    if now(WHEN.TALENT) then
        local label, text = editor.describe(step, was)
        item(0, label, text, true, function() return set(was) end)
    end

    if side == "target" then
        own(1, WHEN.TARGET_LACKS)
    end
    if healing and xiv.HEAL_SPELLS[spell.ranks[1]] then
        plain(1, WHEN.FITS)
    end
    if not healing and spell.kind and noneOf(spell).on == "target" then
        plain(1, WHEN.TARGET_NONE)
    end
    if not healing and xiv.HIT_SPELLS[spell.ranks[1]] then
        plain(1, WHEN.KILLS)
    end
    several(1, tr("Target's health"), tr("Check how much of its health the target has left."), tr("How much health?"),
        each(WHEN.HEALTH_UNDER, editor.HEALTH), each(WHEN.HEALTH, editor.HEALTH))
    if not healing then
        amount(1, WHEN.DYING, tr("Target dies soon"), tr("Check how fast the target's health is falling. This needs a second or two of fighting."),
            tr("Within how many seconds?"), (function()
                local out = {}
                for _, value in ipairs(editor.SECONDS) do
                    out[#out + 1] = { value = value, label = tr("%1 seconds", value) }
                end
                return out
            end)())
    end
    local effects = healing and "friend" or "target"
    effect(1, WHEN.TARGET_HAS, effects, false, tr("Effect on the target"), tr("Require one of your effects on the target."))
    effect(1, WHEN.TARGET_LACKS, effects, true, tr("Effect missing on the target"), tr("Require one of your effects to be missing from the target."))
    if not healing then
        several(1, tr("Distance"), tr("Check how far away the target is."), tr("How far?"), each(WHEN.NEAR, editor.YARDS), each(WHEN.BEYOND, editor.YARDS))
        several(1, tr("Who it attacks"), tr("Check whether the target is attacking you, or someone you should protect as the tank."), tr("Who?"),
            { { is = WHEN.ON_YOU }, { is = WHEN.LOST } })
        several(1, tr("Crowd control"), tr("Check whether the target is stunned, asleep or held in another way."), tr("Which one?"),
            { { is = WHEN.HELD }, { is = WHEN.FREE } })
        plain(1, WHEN.ELITE)
        plain(1, WHEN.BOSS)
    end

    if side == "you" then
        own(2, WHEN.YOU_LACK)
    end
    if (spell.kind or spell.totem) and noneOf(spell).on == "you" then
        plain(2, WHEN.YOU_NONE)
    end
    local class = select(2, UnitClass("player"))
    if editor.HAS_POINTS[class] and not healing then
        amount(2, WHEN.POINTS, tr("Combo points"), tr("Check how many combo points you have on the target."), tr("How many combo points?"),
            upTo(1, editor.POINTS, orMore))
    end
    for _, power in ipairs(editor.POWERS[class] or editor.MANA) do
        local P = editor.POWER[power]
        several(2, P.name, P.text, tr("How much?"), each(WHEN.POWER_UNDER, editor.AMOUNTS, power), each(WHEN.POWER, editor.AMOUNTS, power))
    end
    several(2, tr("Your health"), tr("Check how much of your own health you have left."), tr("How much health?"),
        each(WHEN.YOUR_HEALTH_UNDER, editor.HEALTH), each(WHEN.YOUR_HEALTH, editor.HEALTH))
    effect(2, WHEN.YOU_HAVE, "you", false, tr("Effect on you"), tr("Require one of your own effects on you, such as Clearcasting."))
    effect(2, WHEN.YOU_LACK, "you", true, tr("Effect missing on you"), tr("Require one of your own effects to be missing."))
    several(2, tr("Moving"), tr("Check whether you are moving or standing still."), tr("Which one?"),
        { { is = WHEN.MOVING }, { is = WHEN.STILL } })
    plain(2, WHEN.GROUP)
    if not healing then
        plain(2, WHEN.SHORT)
    end

    item(3, tr("Another ability"), tr("Check whether another ability is ready, on cooldown or not learned yet."),
        now(WHEN.READY) or now(WHEN.COOLING) or now(WHEN.UNLEARNED), function() return abilityState(was, set) end)
    amount(3, WHEN.ENEMIES, tr("Number of enemies"), tr("Count the enemies in the fight within %1 yards of you, or of the target for a ranged ability.", combos.NEAR),
        tr("How many enemies?"), upTo(1, editor.ENEMIES, orMore))
    return { title = name, help = tr("When may this step light?"), items = items, choose = function(run) return run() end }
end

local function stepMenu(entry)
    local part, index, step = entry.part, entry.index, entry.step
    local items = {
        { label = tr("Change ability"), text = tr("Put another ability in this place. Conditions that still make sense stay."), value = function()
            return abilityMenu(tr("Change ability"), step.spell, part == "heal", function(spell) setAbility(entry, spell) end)
        end },
        { label = tr("Move"), text = tr("Move the step up or down. When several steps are ready, the highest one lights."), value = function()
            xiv.Menu.startMove(part, index, xiv.db()[book.KEY], entry.id)
        end },
        { label = tr("Add a step below"), text = tr("Add another ability right after this one."), value = function()
            return abilityMenu(tr("Add a step below"), nil, part == "heal", function(spell) insert(part, index + 1, { spell = spell }) end)
        end },
        { label = tr("Copy"), text = tr("Add the same step again below, to light the same ability under other conditions."), value = function()
            insert(part, index + 1, book.copyStep(step))
        end },
        { label = step.hide and tr("Turn on") or tr("Turn off"), text = tr("Turn a step off to keep it in the list without lighting it."), value = function()
            entry.clear(1)
        end },
        { label = tr("Remove"), text = tr("Remove the step from the list."), value = function()
            edit(function(list) table.remove(list[part], index) end)
            local left = #book.steps(part)
            show(part, left == 0 and editor.ADD or math.min(index, left))
        end },
    }
    return { title = nameOf(step.spell), help = tr("What do you want to do with this step?"), items = items,
        choose = function(run) return run() end }
end

function editor.shift(part, index, step)
    local to, at = part, index + step
    local count = #book.steps(part)
    if at < 1 or at > count then
        if part == "heal" or (part == "prepull") ~= (step > 0) then
            return nil
        end
        to = editor.OTHER_PART[part]
        at = step > 0 and 1 or #book.steps(to) + 1
    end
    edit(function(list)
        local moved = table.remove(list[part], index)
        table.insert(list[to], at, moved)
    end)
    show(to, at)
    return to, at
end

local function reasonOff(entry)
    if entry.step.hide then
        return tr("This step is off.")
    end
    if not entry.known then
        return tr("You have not learned this ability, so the list skips the step.")
    end
    if not entry.placed then
        return tr("This ability is not on your hotbar, so it cannot light.")
    end
    return nil
end

local function detail(entry)
    local out = { title = entry.label, values = {} }
    for index = 1, editor.CONDITIONS do
        local when = entry.step[index]
        if when then
            local label, text = editor.describe(entry.step, when)
            out.values[#out.values + 1] = { label = label, text = text, current = xiv.Menu.state.slot == index + 1 }
        end
    end
    local note = #out.values > 0 and tr("The ability also has to be ready, affordable and in range, with no step above it lit.")
        or tr("This step lights whenever its ability is ready, affordable and in range, with no step above it lit.")
    local off = reasonOff(entry)
    out.note = off and xiv.MenuView.goldText(off) .. "\n\n" .. note or note
    return out
end

local function stepEntry(part, index, step, bars)
    local entry = { id = part .. index, kind = "step", tab = "combos", part = part, index = index, step = step,
        icon = icon(step.spell), known = combos.known(step.spell), placed = bars[step.spell] == true, cells = {} }
    entry.label = step.hide and tr("%1 (off)", nameOf(step.spell)) or nameOf(step.spell)
    for slot = 1, editor.CONDITIONS do
        entry.cells[slot] = step[slot] and (editor.describe(step, step[slot])) or nil
    end
    entry.needs = function() return reasonOff(entry) end
    entry.detail = function() return detail(entry) end
    entry.text = function()
        return xiv.Menu.state.slot > 1 and tr("Choose when this step may light. Both conditions have to be true.")
            or part == "heal" and tr("Light heals for the friend you target, the one in your target circle, or yourself in a fight. Healers see these first. Others see them only while they target no enemy.")
            or tr("The highest step that is ready lights up on your hotbar.")
    end
    entry.menu = function(slot)
        return slot > 1 and conditionMenu(entry, slot - 1) or stepMenu(entry)
    end
    entry.clears = function(slot) return slot == 1 or step[slot - 1] ~= nil end
    entry.clear = function(slot)
        if slot > 1 then
            setCondition(entry, slot - 1, nil)
            return
        end
        edit(function(list) list[part][index].hide = not step.hide or nil end)
    end
    return entry
end

local function listValues()
    local out = { { value = book.AUTO, label = tr("By talents: %1", book.name(book.byTalents())),
        text = tr("Follow the talent tree with the most points.") } }
    for _, list in ipairs(book.all()) do
        local text = nil
        if not book.isShipped(list.key) then
            text = tr("Use your own list.")
        elseif book.isChanged(list.key) then
            text = tr("You have changed this list.")
        end
        out[#out + 1] = { value = list.key, label = list.name, text = text,
            icon = list.icon and { file = list.icon, coords = editor.CROP } }
    end
    return out
end

local function listMenu()
    local key = book.key()
    local items = { { label = tr("Copy to a new list"), value = book.duplicate,
        text = tr("Make your own copy of this list and switch to it.") } }
    if book.isChanged(key) then
        items[2] = { label = tr("Undo all changes"), value = book.remove, text = tr("Put this list back to the way it came.") }
    elseif not book.isShipped(key) then
        items[2] = { label = tr("Delete this list"), value = book.remove,
            text = tr("Remove this list and go back to the one for your talents.") }
    end
    return { title = book.name(key), help = tr("What do you want to do with this list?"), items = items,
        choose = function(run) run(key) end }
end

editor.LIST = { id = "comboList", kind = "choice", tab = "combos", picker = true, swatches = true, label = tr("List"),
    values = listValues, default = book.AUTO, read = book.choice, write = book.choose,
    text = tr("Choose the list of abilities that light, from the first to the last. Each character chooses its own list. Your characters of the same class share the lists.") }
editor.OPTIONS = { id = "comboOptions", kind = "action", tab = "combos", label = tr("List options"), button = tr("Open"),
    text = tr("Copy this list, undo your changes to it, or delete a list of your own."), menu = listMenu }

local function addEntry(part)
    return { id = part .. editor.ADD, kind = "action", tab = "combos", label = tr("Add a step"), button = tr("Choose ability"),
        text = tr("Choose an ability, then move it to its place with up and down."), menu = function()
            return abilityMenu(tr("Add a step"), nil, part == "heal", function(spell)
                local was, index = xiv.db()[book.KEY], #book.steps(part) + 1
                insert(part, index, { spell = spell })
                xiv.Menu.startMove(part, index, was, part .. editor.ADD)
            end)
        end }
end

editor.ADDS = { prepull = addEntry("prepull"), priority = addEntry("priority"), heal = addEntry("heal") }

local function build(key)
    local list, bars = book.find(key), hotbar()
    local rows = { { entry = editor.LIST }, { entry = editor.OPTIONS } }
    for _, part in ipairs(book.parts()) do
        rows[#rows + 1] = editor.SECTIONS[part]
        for index, step in ipairs(list[part] or {}) do
            rows[#rows + 1] = { entry = stepEntry(part, index, step, bars) }
        end
        rows[#rows + 1] = { entry = editor.ADDS[part] }
    end
    return rows
end

function editor.addRows(out)
    local cache = editor.cache
    local saved, key = xiv.db()[book.KEY], book.key()
    if not cache.rows or cache.saved ~= saved or cache.key ~= key then
        cache.rows, cache.saved, cache.key = build(key), saved, key
    end
    for _, row in ipairs(cache.rows) do
        out[#out + 1] = row
    end
end

function editor.forget()
    editor.cache.rows = nil
end

function editor.reset()
    local saved, key = xiv.db()[book.KEY], book.key()
    if book.isChanged(key) then
        book.remove(key)
    end
    book.choose(book.AUTO)
    xiv.Menu.select(editor.LIST.id)
    return xiv.db()[book.KEY] ~= saved
end
