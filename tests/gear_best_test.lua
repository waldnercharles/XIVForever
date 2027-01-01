local dir = arg[1]
local failed = false

local function eq(name, got, want)
    if got ~= want then
        failed = true
        print("FAIL " .. name .. ": expected " .. tostring(want) .. ", got " .. tostring(got))
    end
end

INVSLOT_FIRST_EQUIPPED, INVSLOT_LAST_EQUIPPED = 1, 19
for index, name in ipairs({ "HEAD", "NECK", "SHOULDER", "BODY", "CHEST", "WAIST", "LEGS", "FEET", "WRIST", "HAND", "FINGER1", "FINGER2",
    "TRINKET1", "TRINKET2", "BACK", "MAINHAND", "OFFHAND", "RANGED", "TABARD" }) do
    _G["INVSLOT_" .. name] = index
end
BACKPACK_CONTAINER, NUM_BAG_SLOTS = 0, 1
Enum = { InventoryType = { IndexWeaponType = "weapon" } }
local TAKES = { head = { 1 }, chest = { 5 }, legs = { 7 }, ring = { 11, 12 }, trinket = { 13, 14 }, weapon = { 16, 17 }, both = { 16 }, off = { 17 } }

local items, worn, bag, dual, sets, clock, fight, asked, held = {}, {}, {}, true, {}, 0, false, nil, nil
function CanDualWield() return dual end
function InCombatLockdown() return fight end
function GetTime() return clock end
function CopyTable(from)
    local to = {}
    for key, value in pairs(from) do
        to[key] = value
    end
    return to
end
function GetInventoryItemLink(_, slot) return worn[slot] end
ItemLocation = {
    CreateFromEquipmentSlot = function(_, slot) return { list = worn, at = slot } end,
    CreateFromBagAndSlot = function(_, _, slot) return { list = bag, at = slot } end,
}
C_Container = { GetContainerNumSlots = function(id) return id == 0 and 20 or 0 end, GetContainerItemLink = function(_, slot) return bag[slot] end,
    PickupContainerItem = function(_, slot) held = { list = bag, at = slot } end }
C_Item = {
    GetItemGUID = function(place) return place.list[place.at] end,
    DoesItemExist = function(place) return place.list[place.at] ~= nil end,
    GetItemInfoInstant = function(link) return items[link].id or link end,
    GetItemInventoryTypeByID = function(link) return items[link].kind end,
    GetDetailedItemLevelInfo = function(link) return items[link].level or 1 end,
    GetItemUniquenessByID = function(link) return items[link].unique end,
}
C_PlayerInfo = { CanUseItem = function(id) return not (items[id] and items[id].barred) end }
local saved = {}
local skipped = {}
local function skips()
    local list = {}
    for slot = 1, 19 do
        list[#list + 1] = skipped[slot] and slot or nil
    end
    return #list > 0 and " without " .. table.concat(list, " ") or ""
end
C_EquipmentSet = { ClearIgnoredSlotsForSave = function() skipped = {} end, IgnoreSlotForSave = function(slot) skipped[slot] = true end,
    IsSlotIgnoredForSave = function(slot) return skipped[slot] or false end, GetIgnoredSlots = function(id) return { [4] = id == 3, [5] = false } end,
    GetEquipmentSetID = function(name) return saved[name] end, SaveEquipmentSet = function(id) saved.last = "save " .. id .. skips() end,
    CreateEquipmentSet = function(name, icon) saved.last = "new " .. name .. " " .. icon .. skips() end }
function PickupInventoryItem(slot) held = { list = worn, at = slot } end
function ClearCursor() held = nil end
local moves = {}
function EquipCursorItem(slot)
    local link = held.list[held.at]
    if items[link].stuck then
        return
    end
    moves[#moves + 1] = link .. ">" .. slot
    held.list[held.at], worn[slot] = worn[slot], link
    if items[link].kind == "both" and worn[17] then
        bag[20], worn[17] = worn[17], nil
    end
end
function StaticPopup_Visible(name) return name == asked end
local ticks = {}
C_Timer = { NewTicker = function(_, fn)
    ticks[1] = fn
    return { Cancel = function() ticks[1] = nil end }
end }

local score = { TAKES = TAKES, BOTH = "both" }
function score.setOf(link) return items[link].set end
function score.hasBonus(set) return sets[set] ~= nil end
function score.trained(link) return not items[link].foreign end
function score.total(links)
    local sum, tie, counts = 0, 0, {}
    for slot, link in pairs(links) do
        local item = items[link]
        tie = tie + 0.0005 + 0.0002 * (item.armor or 0)
        sum = sum + (slot == 17 and item.kind == "weapon" and item.worth / 2 or item.worth)
        if item.set then
            counts[item.set] = (counts[item.set] or 0) + 1
        end
    end
    for set, count in pairs(counts) do
        for need, bonus in pairs(sets[set] or {}) do
            sum = sum + (count >= need and bonus or 0)
        end
    end
    return sum, tie
end
function score.best(links) return { points = (score.total(links)) } end
local ns = { GearScore = score }
assert(loadfile(dir .. "/GearBest.lua"))("XIVForever", ns)
local best = ns.GearBest

local function shown(outfit)
    local parts = {}
    for slot = 1, 19 do
        if outfit[slot] then
            parts[#parts + 1] = slot .. "=" .. outfit[slot].link
        end
    end
    return table.concat(parts, " ")
end
local function reset()
    items, worn, bag, sets, dual = {}, {}, {}, {}, true
end
local function add(name, kind, worth, more)
    items[name] = more or {}
    items[name].kind, items[name].worth = kind, worth
    return name
end

worn[1], bag[1], bag[2] = add("cap", "head", 5), add("helm", "head", 9), add("crown", "head", 20, { barred = true })
bag[3], bag[4] = add("robe", "chest", 0), add("plate", "chest", 50, { foreign = true })
local found = best.find({})
eq("the better item wins, what you can't wear is left out, and an empty slot is filled", shown(found.outfit), "1=helm 5=robe")
eq("both are changes", found.changed, 2)
eq("with the score before", found.now, 5)
eq("and after", found.points, 9)

reset()
worn[1], bag[1], bag[2] = add("cap", "head", 5), add("twin", "head", 5), add("late", "head", 5, { level = 2 })
eq("between equals the higher item level wins", shown(best.find({}).outfit), "1=late")
items.twin.armor = 60
eq("unless another has more armor, as the arrows say", shown(best.find({}).outfit), "1=twin")
items.twin.armor = nil
bag[2] = nil
eq("and what you wear stays when that's equal too", shown(best.find({}).outfit), "1=cap")

reset()
worn[11], worn[12], bag[1] = add("band", "ring", 1), add("seal", "ring", 6), add("loop", "ring", 9)
eq("a ring takes the place of the worse one", shown(best.find({}).outfit), "11=loop 12=seal")
worn[11], worn[12] = "seal", "band"
eq("whichever side that is on", shown(best.find({}).outfit), "11=seal 12=loop")
reset()
worn[11], bag[1], bag[2] = add("seal", "ring", 6, { id = "seal", unique = true }), add("copy", "ring", 6, { id = "seal", unique = true }), add("band", "ring", 1)
eq("a unique ring is worn once", shown(best.find({}).outfit), "11=seal 12=band")

reset()
worn[16], worn[17] = add("sword", "weapon", 10), add("dirk", "weapon", 4)
bag[1], bag[2], bag[3] = add("axe", "both", 14), add("mace", "weapon", 12), add("orb", "off", 3)
eq("the best weapon goes in the main hand", shown(best.find({}).outfit), "16=mace 17=sword")
items.axe.worth = 18
eq("two hands win when they're worth more", shown(best.find({}).outfit), "16=axe")
dual, items.axe.worth = false, 14
eq("without dual wield the off hand holds something else", shown(best.find({}).outfit), "16=mace 17=orb")

reset()
worn[1], worn[5], worn[7] = add("cap", "head", 5), add("robe", "chest", 5), add("kilt", "legs", 5)
bag[1], bag[2], bag[3] = add("setHead", "head", 3, { set = 7 }), add("setChest", "chest", 3, { set = 7 }), add("setLegs", "legs", 3, { set = 7 })
sets[7] = { [3] = 10 }
eq("a set is worn for its bonus although each piece is worse", shown(best.find({}).outfit), "1=setHead 5=setChest 7=setLegs")
sets[7] = { [3] = 5 }
eq("but not for a small one", shown(best.find({}).outfit), "1=cap 5=robe 7=kilt")

math.randomseed(7)
local kinds = { "head", "chest", "legs", "ring", "ring", "weapon", "weapon", "both", "off" }
local function brute(pieces)
    local most, outfit, armed = 0, {}, false
    for _, name in ipairs(pieces) do
        armed = armed or items[name].kind == "weapon" or items[name].kind == "both"
    end
    local order = { 1, 5, 7, 11, 12, 16, 17 }
    local function try(index)
        if index > #order then
            most = math.max(most, score.total(outfit))
            return
        end
        local slot = order[index]
        if slot ~= 16 or not armed then
            try(index + 1)
        end
        for _, name in ipairs(pieces) do
            local fits, used = false, false
            for _, at in ipairs(TAKES[items[name].kind]) do
                fits = fits or at == slot
            end
            for _, other in pairs(outfit) do
                used = used or other == name
            end
            local blocked = slot == 17 and outfit[16] and items[outfit[16]].kind == "both"
            if fits and not used and not blocked then
                outfit[slot] = name
                try(index + 1)
                outfit[slot] = nil
            end
        end
    end
    try(1)
    return most
end
local short = 0
for round = 1, 150 do
    reset()
    local pieces = {}
    for index = 1, 10 do
        local name = "item" .. index
        bag[index] = add(name, kinds[math.random(#kinds)], math.random(1, 20), { set = math.random(4) == 1 and 7 or nil })
        pieces[index] = name
    end
    sets[7] = { [2] = 3, [3] = 9 }
    short = short + (brute(pieces) > best.find({}).points and 1 or 0)
end
eq("the search finds the best of every combination, or nearly always", short <= 3, true)

reset()
worn[16], worn[17], worn[1] = add("sword", "weapon", 10), add("dirk", "weapon", 4), add("cap", "head", 5)
bag[1], bag[2] = add("axe", "both", 30), add("helm", "head", 9)
found = best.find({})
local answer = nil
best.wear(found.outfit, function(all) answer = all end)
eq("the first item goes on at once", table.concat(moves, " "), "axe>16")
eq("and the rest waits its turn", best.busy(), true)
ticks[1]()
ticks[1]()
eq("then the next", table.concat(moves, " "), "axe>16 helm>1")
eq("and it says when all of it is on", answer, true)
eq("nothing is left running", ticks[1], nil)

reset()
moves, answer = {}, nil
worn[1], bag[1], bag[2] = add("cap", "head", 5), add("helm", "head", 9, { stuck = true }), add("robe", "chest", 9)
best.wear(best.find({}).outfit, function(all) answer = all end)
asked, clock = "EQUIP_BIND", 10
ticks[1]()
eq("an item that asks first is waited for", table.concat(moves, " "), "")
asked = nil
ticks[1]()
ticks[1]()
eq("an item that won't go on is passed over", table.concat(moves, " "), "robe>5")
eq("and the end says so", answer, false)
fight = true
moves = {}
best.wear(best.find({}).outfit, function(all) answer = all end)
eq("nothing moves in a fight", table.concat(moves, " "), "")
eq("and it's over at once", best.busy(), false)
fight = false

skipped[7] = true
best.save("Tank", 5)
eq("a new set gets the name and icon, and every slot", saved.last, "new Tank 5")
saved.Tank = 3
best.save("Tank", 5)
eq("an old one is saved over, without the slots it leaves alone", saved.last, "save 3 without 4")
eq("the slots picked in the game's own list stay picked", skips(), " without 7")

if failed then
    os.exit(1)
end
print("ok")
