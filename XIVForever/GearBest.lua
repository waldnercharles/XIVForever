local _, xiv = ...

local best = {}
xiv.GearBest = best

best.SINGLE = { INVSLOT_HEAD, INVSLOT_NECK, INVSLOT_SHOULDER, INVSLOT_BACK, INVSLOT_CHEST, INVSLOT_WRIST, INVSLOT_HAND, INVSLOT_WAIST,
    INVSLOT_LEGS, INVSLOT_FEET, INVSLOT_FINGER1, INVSLOT_FINGER2, INVSLOT_TRINKET1, INVSLOT_TRINKET2, INVSLOT_RANGED }
best.TWINS = { { INVSLOT_FINGER1, INVSLOT_FINGER2 }, { INVSLOT_TRINKET1, INVSLOT_TRINKET2 } }
best.MAIN, best.OFF = INVSLOT_MAINHAND, INVSLOT_OFFHAND
best.SLOTS = { best.MAIN, best.OFF, unpack(best.SINGLE) }
best.ROUNDS = 6
best.NEWER = 0.0005
best.KEPT = 0.0001
best.MARGIN = 0.00001
best.BEAT = 0.1
best.PATIENCE = 2
best.QUESTIONS = { "EQUIP_BIND", "EQUIP_BIND_REFUNDABLE", "EQUIP_BIND_TRADEABLE", "CONVERT_TO_BIND_TO_ACCOUNT_CONFIRM" }

local score = xiv.GearScore

local function slotsOf(link)
    local kind = C_Item.GetItemInventoryTypeByID(link)
    local slots = {}
    for _, slot in ipairs(score.TAKES[kind] or {}) do
        if slot ~= best.OFF or kind ~= Enum.InventoryType.IndexWeaponType or CanDualWield() then
            slots[slot] = true
        end
    end
    return slots, kind == score.BOTH
end

local function pieceAt(location, link)
    local slots, both = slotsOf(link)
    return { guid = C_Item.GetItemGUID(location), link = link, id = C_Item.GetItemInfoInstant(link), slots = slots, both = both,
        level = C_Item.GetDetailedItemLevelInfo(link) or 0, unique = C_Item.GetItemUniquenessByID(link) or false, set = score.setOf(link) }
end

local function gather()
    local pieces, worn = {}, {}
    for _, slot in ipairs(best.SLOTS) do
        local link = GetInventoryItemLink("player", slot)
        if link then
            worn[slot] = pieceAt(ItemLocation:CreateFromEquipmentSlot(slot), link)
            worn[slot].slots[slot] = true
            pieces[#pieces + 1] = worn[slot]
        end
    end
    for bag = BACKPACK_CONTAINER, NUM_BAG_SLOTS do
        for index = 1, C_Container.GetContainerNumSlots(bag) do
            local link = C_Container.GetContainerItemLink(bag, index)
            if link and score.TAKES[C_Item.GetItemInventoryTypeByID(link)] and C_PlayerInfo.CanUseItem(C_Item.GetItemInfoInstant(link)) and score.trained(link) then
                pieces[#pieces + 1] = pieceAt(ItemLocation:CreateFromBagAndSlot(bag, index), link)
            end
        end
    end
    return pieces, worn
end

local function rate(outfit, worn, build)
    local links, extra = {}, 0
    for slot, piece in pairs(outfit) do
        links[slot] = piece.link
        extra = extra + piece.level * best.NEWER + (worn[slot] == piece and best.KEPT or 0)
    end
    local value, tie = score.total(links, build)
    return value + tie + extra
end

local function clashes(outfit, piece, slot)
    for other, held in pairs(outfit) do
        if other ~= slot and (held == piece or held.id == piece.id and piece.unique) then
            return true
        end
    end
    return false
end

local function improveSingle(search, outfit, value, slot)
    for _, piece in ipairs(search.pieces) do
        local before = outfit[slot]
        if piece.slots[slot] and piece ~= before and not clashes(outfit, piece, slot) then
            outfit[slot] = piece
            local now = rate(outfit, search.worn, search.build)
            if now > value + best.MARGIN then
                value = now
            else
                outfit[slot] = before
            end
        end
    end
    return value
end

local function tryHands(search, outfit, value, main, off)
    local oldMain, oldOff = outfit[best.MAIN], outfit[best.OFF]
    outfit[best.MAIN], outfit[best.OFF] = main, off
    local now = rate(outfit, search.worn, search.build)
    if now > value + best.MARGIN then
        return now
    end
    outfit[best.MAIN], outfit[best.OFF] = oldMain, oldOff
    return value
end

local function improveOff(search, outfit, value, main)
    for _, off in ipairs(search.offs) do
        if off ~= main and not (main and off.id == main.id and off.unique) then
            value = tryHands(search, outfit, value, main, off)
        end
    end
    return value
end

local function improveHands(search, outfit, value)
    if #search.mains == 0 then
        return improveOff(search, outfit, value, nil)
    end
    for _, main in ipairs(search.mains) do
        if main.both then
            value = tryHands(search, outfit, value, main, nil)
        else
            value = tryHands(search, outfit, value, main, outfit[best.OFF] ~= main and outfit[best.OFF] or nil)
            value = improveOff(search, outfit, value, main)
        end
    end
    return value
end

local function climb(search, outfit)
    local value = rate(outfit, search.worn, search.build)
    for _ = 1, best.ROUNDS do
        local before = value
        for _, slot in ipairs(best.SINGLE) do
            value = improveSingle(search, outfit, value, slot)
        end
        value = improveHands(search, outfit, value)
        if value <= before then
            break
        end
    end
    return outfit, value
end

local function starts(search)
    local list, sets = { CopyTable(search.worn, true) }, {}
    for _, piece in ipairs(search.pieces) do
        if piece.set and score.hasBonus(piece.set) then
            sets[piece.set] = sets[piece.set] or CopyTable(search.worn, true)
            for slot in pairs(piece.slots) do
                if not clashes(sets[piece.set], piece, slot) then
                    sets[piece.set][slot] = piece
                    break
                end
            end
        end
    end
    for _, outfit in pairs(sets) do
        if outfit[best.MAIN] and outfit[best.MAIN].both then
            outfit[best.OFF] = nil
        end
        list[#list + 1] = outfit
    end
    return list
end

local function keepSides(outfit, worn)
    for _, pair in ipairs(best.TWINS) do
        local one, two = pair[1], pair[2]
        if outfit[one] and outfit[one] == worn[two] or outfit[two] and outfit[two] == worn[one] then
            outfit[one], outfit[two] = outfit[two], outfit[one]
        end
    end
end

local function linksOf(outfit)
    local links = {}
    for slot, piece in pairs(outfit) do
        links[slot] = piece.link
    end
    return links
end

function best.find(build)
    local pieces, worn = gather()
    local search = { pieces = pieces, worn = worn, build = build, mains = {}, offs = {} }
    for _, piece in ipairs(pieces) do
        if piece.slots[best.MAIN] then
            table.insert(search.mains, piece)
        end
        if piece.slots[best.OFF] then
            table.insert(search.offs, piece)
        end
    end

    local found, most = nil, -math.huge
    for _, start in ipairs(starts(search)) do
        local outfit, value = climb(search, start)
        if value > most then
            found, most = outfit, value
        end
    end
    keepSides(found, worn)

    local changed = 0
    for _, slot in ipairs(best.SLOTS) do
        changed = changed + (found[slot] ~= worn[slot] and 1 or 0)
    end
    return { worn = worn, outfit = found, changed = changed, now = score.best(linksOf(worn), { build }).points, points = score.best(linksOf(found), { build }).points }
end

local job = nil

local function guidAt(slot)
    local place = ItemLocation:CreateFromEquipmentSlot(slot)
    return C_Item.DoesItemExist(place) and C_Item.GetItemGUID(place) or nil
end

local function pickUp(guid)
    for _, slot in ipairs(best.SLOTS) do
        if guidAt(slot) == guid then
            PickupInventoryItem(slot)
            return true
        end
    end
    for bag = BACKPACK_CONTAINER, NUM_BAG_SLOTS do
        for index = 1, C_Container.GetContainerNumSlots(bag) do
            local place = ItemLocation:CreateFromBagAndSlot(bag, index)
            if C_Item.DoesItemExist(place) and C_Item.GetItemGUID(place) == guid then
                C_Container.PickupContainerItem(bag, index)
                return true
            end
        end
    end
    return false
end

local function nextSlot()
    for _, slot in ipairs(best.SLOTS) do
        local piece = job.outfit[slot]
        if piece and not job.tried[slot] and guidAt(slot) ~= piece.guid then
            return slot, piece
        end
    end
    return nil
end

local function complete()
    for slot, piece in pairs(job.outfit) do
        if guidAt(slot) ~= piece.guid then
            return false
        end
    end
    return true
end

local function finish()
    local done, all = job.done, complete()
    job.ticker:Cancel()
    job = nil
    done(all)
end

function best.asking()
    for _, name in ipairs(best.QUESTIONS) do
        if StaticPopup_Visible(name) then
            return true
        end
    end
    return false
end

local function step()
    if InCombatLockdown() then
        finish()
        return
    end
    if job.slot and guidAt(job.slot) ~= job.outfit[job.slot].guid and (best.asking() or GetTime() < job.till) then
        return
    end

    local slot, piece = nextSlot()
    if not slot then
        finish()
        return
    end
    job.slot, job.till, job.tried[slot] = slot, GetTime() + best.PATIENCE, true
    ClearCursor()
    if pickUp(piece.guid) then
        EquipCursorItem(slot)
    end
end

function best.wear(outfit, done)
    if job then
        return
    end
    job = { outfit = outfit, done = done, tried = {}, slot = nil, till = 0, ticker = C_Timer.NewTicker(best.BEAT, step) }
    step()
end

function best.busy()
    return job ~= nil
end

local function skipSlots(skipped)
    C_EquipmentSet.ClearIgnoredSlotsForSave()
    for slot, skip in pairs(skipped) do
        if skip then
            C_EquipmentSet.IgnoreSlotForSave(slot)
        end
    end
end

local function saveWith(skipped, run)
    local before = {}
    for slot = INVSLOT_FIRST_EQUIPPED, INVSLOT_LAST_EQUIPPED do
        before[slot] = C_EquipmentSet.IsSlotIgnoredForSave(slot)
    end
    skipSlots(skipped)
    run()
    skipSlots(before)
end

function best.update(id)
    saveWith(C_EquipmentSet.GetIgnoredSlots(id), function()
        C_EquipmentSet.SaveEquipmentSet(id)
    end)
end

function best.save(name, icon)
    local id = C_EquipmentSet.GetEquipmentSetID(name)
    if id then
        best.update(id)
        return
    end
    saveWith({}, function()
        C_EquipmentSet.CreateEquipmentSet(name, icon)
    end)
end
