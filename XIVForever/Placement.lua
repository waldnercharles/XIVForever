local _, xiv = ...

local tr = xiv.text

local placement = {}
xiv.Placement = placement

placement.SETTLE = 3
placement.RETRY = 1
placement.TRIES = 3
placement.SPEC_QUIET = 5
placement.FIRST_SETS = { 1, 2, 3, 4 }
placement.ORDER = {
    { "R", 8 }, { "R", 6 }, { "R", 7 }, { "R", 5 }, { "L", 4 }, { "L", 2 }, { "L", 3 }, { "L", 1 },
    { "L", 8 }, { "L", 6 }, { "L", 7 }, { "L", 5 }, { "R", 4 }, { "R", 2 }, { "R", 3 }, { "R", 1 },
}
placement.WEAPON = { [2764] = true, [2480] = true, [7918] = true, [7919] = true, [5019] = true }

placement.queue = {}
placement.tries = {}
placement.pending = false
placement.scheduled = false
placement.quietUntil = 0

local crossbar = xiv.Crossbar

function placement.rank(id)
    local text = C_Spell.GetSpellSubtext(id)
    if type(text) ~= "string" then
        return nil
    end
    local number = string.match(text, "^%D*(%d+)%D*$")
    return number and tonumber(number)
end

function placement.slotSpell(slot)
    local kind, id = GetActionInfo(slot)
    if kind == "spell" and not xiv.isSecret(id) then
        return id
    end
    return nil
end

function placement.slots()
    local map = crossbar.slotMap()
    local list = {}
    for set = 1, crossbar.SETS do
        for _, side in ipairs(crossbar.SIDES) do
            for index = 1, crossbar.SLOTS do
                list[#list + 1] = map.sets[set][side][index]
            end
        end
    end
    for bar = 1, crossbar.EXTRA do
        for index = 1, crossbar.SLOTS do
            list[#list + 1] = map.extra[bar][index]
        end
    end
    return list
end

local function put(id, slot)
    C_Spell.PickupSpell(id)
    if GetCursorInfo() then
        crossbar.place(slot)
    end
    ClearCursor()
end

function placement.upgrade(slots, id, rank, name)
    local count = 0
    for _, slot in ipairs(slots) do
        local old = placement.slotSpell(slot)
        if old and old ~= id and placement.rank(old) == rank - 1 and C_Spell.GetSpellName(old) == name then
            put(id, slot)
            count = count + 1
        end
    end
    return count
end

local function onBars(slots, name)
    for _, slot in ipairs(slots) do
        local id = placement.slotSpell(slot)
        if id and C_Spell.GetSpellName(id) == name then
            return true
        end
    end
    return false
end

local function placeable(id)
    if placement.WEAPON[id] or C_Spell.IsSpellPassive(id) or C_ActionBar.IsHighestSpellRank(id) == false then
        return false
    end
    local slot, bank = C_SpellBook.FindSpellBookSlotForSpell(id, true, false)
    if not slot or bank ~= Enum.SpellBookSpellBank.Player then
        return false
    end
    local info = C_SpellBook.GetSpellBookItemInfo(slot, bank)
    if not info or info.isPassive or info.itemType ~= Enum.SpellBookItemType.Spell or not info.skillLineIndex then
        return false
    end
    local line = C_SpellBook.GetSpellBookSkillLineInfo(info.skillLineIndex)
    return not (line and (line.isGuild or line.shouldHide))
end

local function targetSets()
    local list = { crossbar.baseSet() }
    for _, set in ipairs(placement.FIRST_SETS) do
        if set ~= list[1] then
            list[#list + 1] = set
        end
    end
    return list
end

function placement.spot()
    for _, set in ipairs(targetSets()) do
        for _, entry in ipairs(placement.ORDER) do
            local slot = crossbar.slotFor(set, entry[1], entry[2])
            if slot and not crossbar.hasAction(slot) then
                return slot, set, entry[1], entry[2]
            end
        end
    end
    return nil
end

local function describe(set, side, index)
    local trigger = side == "L" and xiv.Pad.LEFT_TRIGGER or xiv.Pad.RIGHT_TRIGGER
    return tr("cross hotbar %1 (%2 + %3)", set, xiv.Pad.keyName(trigger), xiv.Pad.keyName(xiv.Pad.SLOT_KEYS[index]))
end

function placement.placeNew(slots, id, name)
    if onBars(slots, name) or not placeable(id) then
        return false
    end
    local slot, set, side, index = placement.spot()
    if not slot then
        return false
    end
    put(id, slot)
    xiv.Log.add("placed", name .. " " .. set .. side .. index)
    xiv.say(tr("put %1 on %2.", name, describe(set, side, index)))
    return true
end

local function byRank(a, b)
    return (placement.rank(a) or 0) < (placement.rank(b) or 0)
end

local function schedule(delay)
    if placement.scheduled then
        return
    end
    placement.scheduled = true
    C_Timer.After(delay, function()
        placement.scheduled = false
        placement.run()
    end)
end

function placement.run()
    if #placement.queue == 0 then
        return
    end
    if InCombatLockdown() then
        placement.pending = true
        return
    end
    if GetCursorInfo() then
        schedule(placement.RETRY)
        return
    end
    placement.pending = false
    local queue = placement.queue
    placement.queue = {}
    if not crossbar.enabled then
        return
    end

    table.sort(queue, byRank)
    local slots = placement.slots()
    local again = false
    for _, id in ipairs(queue) do
        local name = C_Spell.GetSpellName(id)
        local rank = placement.rank(id)
        if not name or not C_Spell.IsSpellDataCached(id) then
            C_Spell.RequestLoadSpellData(id)
            local tries = (placement.tries[id] or 0) + 1
            placement.tries[id] = tries
            if tries < placement.TRIES then
                placement.queue[#placement.queue + 1] = id
                again = true
            end
        elseif rank and rank > 1 then
            local count = xiv.setting("xhbRankUp") and placement.upgrade(slots, id, rank, name) or 0
            if count > 0 then
                xiv.Log.add("rank", name .. " " .. rank .. " x" .. count)
                xiv.say(tr("%1 is now rank %2 on the cross hotbar.", name, rank))
            end
        elseif xiv.setting("xhbAutoPlace") then
            placement.placeNew(slots, id, name)
        end
    end
    if again then
        schedule(placement.RETRY)
    end
end

function placement.learn(id)
    if type(id) ~= "number" or xiv.isSecret(id) or GetTime() < placement.quietUntil then
        return
    end
    placement.queue[#placement.queue + 1] = id
    schedule(placement.SETTLE)
end

function placement.ranks(name)
    local list = {}
    local bank = Enum.SpellBookSpellBank.Player
    for line = 1, C_SpellBook.GetNumSpellBookSkillLines() do
        local info = C_SpellBook.GetSpellBookSkillLineInfo(line)
        for slot = info.itemIndexOffset + 1, info.itemIndexOffset + info.numSpellBookItems do
            local item = C_SpellBook.GetSpellBookItemInfo(slot, bank)
            local rank = item and item.spellID and item.name == name and placement.rank(item.spellID)
            if rank then
                list[#list + 1] = { id = item.spellID, rank = rank }
            end
        end
    end
    table.sort(list, function(a, b)
        return a.rank < b.rank
    end)
    return list
end

function placement.topRanks()
    local top = {}
    local bank = Enum.SpellBookSpellBank.Player
    for line = 1, C_SpellBook.GetNumSpellBookSkillLines() do
        local info = C_SpellBook.GetSpellBookSkillLineInfo(line)
        for slot = info.itemIndexOffset + 1, info.itemIndexOffset + info.numSpellBookItems do
            local item = C_SpellBook.GetSpellBookItemInfo(slot, bank)
            local rank = item and item.spellID and placement.rank(item.spellID)
            if rank and (not top[item.name] or top[item.name].rank < rank) then
                top[item.name] = { id = item.spellID, rank = rank }
            end
        end
    end
    return top
end

function placement.upgradeAll()
    if InCombatLockdown() or GetCursorInfo() then
        return nil
    end
    local top = placement.topRanks()
    local count = 0
    for _, slot in ipairs(placement.slots()) do
        local id = placement.slotSpell(slot)
        local best = id and top[C_Spell.GetSpellName(id)]
        if best and best.id ~= id and (placement.rank(id) or 0) < best.rank then
            put(best.id, slot)
            count = count + 1
        end
    end
    return count
end

xiv.on("LEARNED_SPELL_IN_SKILL_LINE", function(_, id)
    placement.learn(id)
end)

xiv.on("ACTIVE_TALENT_GROUP_CHANGED", function()
    placement.quietUntil = GetTime() + placement.SPEC_QUIET
end)

xiv.on("PLAYER_REGEN_ENABLED", function()
    if placement.pending then
        schedule(placement.RETRY)
    end
end)
