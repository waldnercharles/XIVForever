local dir = arg[1]
local failed = false
local noop = function() end

local function eq(name, got, want)
    if got ~= want then
        failed = true
        print("FAIL " .. name .. ": expected " .. tostring(want) .. ", got " .. tostring(got))
    end
end

ITEMS, MOUNT, GROUP, TARGETICONS, NONE = "Items", "Mount", "Group", "Target Icons", "None"
for mark = 1, 8 do
    _G["RAID_TARGET_" .. mark] = "Icon " .. mark
end
MAXEMOTEINDEX = 3
EMOTE1_TOKEN, EMOTE1_CMD1, EMOTE3_TOKEN, EMOTE3_CMD1 = "WAVE", "/winken", "DRINK", "/trinken"

local bags, levels, cooldowns, unusable, unloaded = {}, {}, {}, {}, {}
local level, now, fighting, spec = 40, 1000, false, 1
local timers, listening = {}, {}
local special, watches, near, tracked = {}, {}, {}, 0
function UnitLevel() return level end
function GetTime() return now end
function InCombatLockdown() return fighting end
function CreateFrame() return setmetatable({}, { __index = function() return noop end }) end
function ClearCursor() end
C_Timer = { After = function(delay, fn) timers[#timers + 1] = { delay = delay, fn = fn } end }
C_SpecializationInfo = { GetActiveSpecGroup = function() return spec end }
C_Container = {
    GetContainerNumSlots = function(bag) return bag == 0 and #bags or 0 end,
    GetContainerItemID = function(_, slot) return bags[slot].id end,
    GetItemCooldown = function(id) return cooldowns[id] or 0, cooldowns[id] and 60 or 0, 1 end,
}
C_Item = {
    GetItemCount = function(id)
        for _, item in ipairs(bags) do
            if item.id == id then
                return item.count
            end
        end
        return 0
    end,
    GetItemInfo = function(id)
        if not unloaded[id] then
            return "Item " .. id, nil, nil, nil, levels[id] or 0
        end
    end,
    GetItemInfoInstant = function(link) return link end,
    IsUsableItem = function(id) return not unusable[id] end,
    GetItemIconByID = function(id) return id * 10 end,
    GetItemNameByID = function(id) return "Item " .. id end,
}
C_SuperTrack = { GetSuperTrackedQuestID = function() return tracked end }
C_QuestLog = {
    GetLogIndexForQuestID = function(id) return id end,
    GetNumQuestWatches = function() return #watches end,
    GetQuestIDForQuestWatchIndex = function(index) return watches[index] end,
    IsComplete = function() return false end,
}
function GetQuestLogSpecialItemInfo(id) return special[id], 1, 1, false end
function IsQuestLogSpecialItemInRange(id) return near[id] and 1 or 0 end

local store, held, header = {}, {}, { attributes = {} }
function header:SetAttribute(name, value) self.attributes[name] = value end
function header:GetAttribute(name) return name == "xiv-mode" and "none" or self.attributes[name] end
local ns = {
    MEDIA = "Media\\",
    text = function(text) return text end,
    on = function(event, fn) listening[event] = fn end,
    ask = function(fn, ...) return fn(...) end,
    isSecret = function() return false end,
    Log = { add = noop },
    Keybinds = { prepare = noop },
    Controls = { tapText = function(action) return "/tap " .. action.label end },
    Actions = { get = function(key) return { label = "Do " .. key, needs = key == "calendar" and "NoSuchThing" or nil } end },
    CrossbarView = { queue = noop, refreshSlots = noop },
    OwnPage = { refresh = noop },
    Crossbar = {
        header = header,
        store = function() return store end,
        holdsAction = function(slot) return held[slot] ~= nil end,
        pickup = function(slot) held[slot] = nil end,
        configureCycle = noop,
    },
}
for _, name in ipairs({ "OwnItems.lua", "OwnActions.lua" }) do
    assert(loadfile(dir .. "/" .. name))("XIVForever", ns)
end
local own = ns.OwnActions
local entries = own.byKey

local function carry(...)
    bags = { ... }
    own.scan()
end

local function item(id, count)
    return { id = id, count = count }
end

local function flush()
    local due = timers
    timers = {}
    for _, timer in ipairs(due) do
        timer.fn()
    end
end

local LESSER, HEALING, GREATER, MAJOR, STONE = 858, 929, 1710, 13446, 5512
levels[LESSER], levels[HEALING], levels[GREATER], levels[MAJOR] = 3, 12, 21, 45
carry()
eq("with nothing in the bags the button does nothing", own.text(entries.healing), own.NOTHING)
eq("and is dimmed", own.usable(entries.healing), false)
eq("under its own icon", own.icon(entries.healing), 134834)
eq("saying so", own.detail(entries.healing), NONE)
eq("without a number", own.amount(entries.healing), "")

carry(item(LESSER, 5))
eq("one kind is used by name", own.text(entries.healing), "/use item:858")
eq("with its icon", own.icon(entries.healing), 8580)
carry(item(LESSER, 2), item(GREATER, 1), item(HEALING, 1))
eq("the strongest first, then the next when that runs out", own.text(entries.healing),
    "/castsequence reset=combat item:1710, item:929, item:858, item:858")
eq("the number counts them all", own.amount(entries.healing), 4)
eq("the strongest is shown", own.detail(entries.healing), "Item 1710")
carry(item(MAJOR, 1), item(HEALING, 1))
eq("a potion above your level is left out", own.text(entries.healing), "/use item:929")
carry(item(STONE, 1), item(GREATER, 1))
eq("a healthstone goes before a potion", own.text(entries.healing), "/castsequence reset=combat item:5512, item:1710")
cooldowns[STONE], timers = now - 10, {}
own.scan()
eq("unless it's on cooldown", own.text(entries.healing), "/castsequence reset=combat item:1710, item:5512")
eq("and it comes back first when that ends", timers[1].delay, 50 + own.LATER)
cooldowns[STONE] = nil
flush()

unloaded[GREATER] = true
carry(item(GREATER, 1))
eq("an item the game hasn't loaded is asked for", own.asked[GREATER], true)
unloaded[GREATER] = nil
listening.GET_ITEM_INFO_RECEIVED(nil, GREATER)
eq("and looked at again when it comes", own.queued, true)
flush()

carry(item(1251, 3))
eq("a bandage goes on a friendly target, else on you", own.text(entries.bandage), "/use [@target,help,nodead][@player] item:1251")
carry(item(LESSER, 200))
carry(item(LESSER, 100), item(HEALING, 100))
eq("a long list still fits a macro", #own.text(entries.healing) <= own.LONGEST, true)

tracked, special = 0, { [7] = 501, [8] = 502 }
watches = { 7, 8 }
carry()
eq("the quest button takes the first tracked quest's item", own.text(entries.questItem), "/use item:501")
near[8] = true
own.scan()
eq("or the one in range", own.text(entries.questItem), "/use item:502")
near[8], tracked = nil, 8
own.scan()
eq("or the one you follow", own.text(entries.questItem), "/use item:502")

eq("an emote uses the client's own word", own.text(entries.wave), "/winken")
eq("the client's words decide which are offered", own.offered(entries.dance), false)
eq("a command presses what the keybind page presses", own.text(entries.map), "/tap Do map")
eq("a command its addon brings is only offered with it", own.offered(entries.calendar), false)
eq("a target icon", own.text(entries.mark8), "/tm 8")

carry(item(LESSER, 1))
own.put(180, "healing")
eq("a placed button is written for the hotbar", header.attributes["xiv-own-180"], "/use item:858")
held[180] = true
own.apply()
eq("a real action in the slot wins", header.attributes["xiv-own-180"], nil)
own.put(180, "wave")
eq("placing one takes that action off", held[180], nil)
fighting = true
carry(item(LESSER, 1))
own.apply()
eq("nothing is written in a fight", own.stale, true)
fighting = false
listening.PLAYER_REGEN_ENABLED()
flush()
eq("but right after it", own.stale, false)
spec = 2
own.apply()
eq("the other talent group has its own buttons", header.attributes["xiv-own-180"], nil)
spec = 1
own.apply()
eq("and going back brings the first ones back", header.attributes["xiv-own-180"], "/winken")

local media = io.open("XIVForever_Media/Textures/Actions/bags.blp", "rb")
for key, entry in pairs(entries) do
    local name = type(entry.art) == "string" and entry.art:match("Textures\\Actions\\(.+)$")
    local file = media and name and io.open("XIVForever_Media/Textures/Actions/" .. name .. ".blp", "rb")
    if media and name then
        eq("a picture for " .. key, file ~= nil, true)
    end
    if file then
        file:close()
    end
end

if failed then
    os.exit(1)
end
print("ok")
