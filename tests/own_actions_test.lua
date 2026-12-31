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
local auras, coats, worn = {}, {}, {}
ITEM_MOD_STRENGTH_SHORT, ITEM_MOD_AGILITY_SHORT, ITEM_MOD_STAMINA_SHORT = "Strength", "Agility", "Stamina"
ITEM_MOD_ATTACK_POWER_SHORT = "Attack Power"
INVTYPE_WEAPONMAINHAND, INVTYPE_WEAPONOFFHAND = "Main Hand", "Off Hand"
bit = require("bit")
CopyTable = function(source)
    local out = {}
    for key, value in pairs(source) do
        out[key] = value
    end
    return out
end
C_UnitAuras = { GetAuraDataByIndex = function(_, index) return auras[index] end }
C_Spell = {
    GetSpellName = function(id) return "Spell " .. id end,
    GetSpellTexture = function(id) return id end,
    GetSpellInfo = function(name) return name == "Spell 7620" and {} or nil end,
}
function GetWeaponEnchantInfo() return coats.main ~= nil, coats.main, 0, 0, coats.off ~= nil, coats.off end
function GetInventoryItemID(_, slot) return worn[slot] end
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
    GetItemInfoInstant = function(link) return link, nil, nil, nil, nil, 2, link end,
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
local stats, role = { Strength = 2.2, Agility = 1.7, AttackPower = 1, CritRating = 2.3 }, "melee"
ns.DEFAULTS = {}
ns.db = function() return store end
ns.setting = function(key) return store[key] or ns.DEFAULTS[key] end
ns.GearChoice = {
    class = function() return "WARRIOR" end,
    statsOf = function() return { "Strength", "Agility", "Stamina", "AttackPower", "CritRating", "HP5" } end,
    current = function() return { { role = role, stats = stats } } end,
}
ns.Schema = { byKey = { itemWishes = "itemWishes" }, put = function(key, value) store[key] = value end }
for _, name in ipairs({ "OwnItems.lua", "OwnActions.lua", "OwnBuffItems.lua", "OwnBuffs.lua" }) do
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
eq("with a zero", own.amount(entries.healing), 0)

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

local function drink(spell, left, duration)
    auras[#auras + 1] = { spellId = spell, name = "Spell " .. spell, duration = duration, expirationTime = now + left, auraInstanceID = #auras + 1 }
end

local MONGOOSE, GIANTS, AGILITY, FORTITUDE = 13452, 9206, 9187, 3825
level = 60
carry(item(MONGOOSE, 2), item(GIANTS, 5), item(AGILITY, 3), item(FORTITUDE, 1))
eq("elixirs follow the role, one for each stat", own.text(entries.elixirs), "/castsequence [@player] reset=combat/60 item:9206, item:13452, xiv")
eq("counting the next one", own.amount(entries.elixirs), 5)
local tip = {}
GameTooltip = { SetOwner = noop, SetText = noop, Show = noop, AddDoubleLine = function(_, label, words) tip[#tip + 1] = label .. "=" .. words end }
own.tooltip(nil, entries.elixirs, "ANCHOR_RIGHT")
eq("the tooltip lists what the role wants", table.concat(tip, ", "), "Strength=Item 9206, Agility=Item 13452, Attack Power=None in your bags")
store.buffWARRIOR_elixir_health = true
own.scan()
eq("until it is turned on", own.text(entries.elixirs), "/castsequence [@player] reset=combat/60 item:9206, item:13452, item:3825, xiv")
drink(11405, 3000, 3600)
own.scan()
eq("a buff that's on is skipped", own.text(entries.elixirs), "/castsequence [@player] reset=combat/60 item:13452, item:3825, xiv")
eq("and looked at again five minutes before it ends", own.waking, now + 2700)
auras[1].expirationTime = now + 299
own.scan()
eq("then it's due", own.text(entries.elixirs):match("item:%d+"), "item:9206")
store.buffWARRIOR_elixir_health, auras = nil, {}
drink(11405, 3000, 3600)
drink(17538, 1700, 1800)
own.scan()
eq("with everything on, the button rests", own.text(entries.elixirs), own.NOTHING)
eq("dimmed", own.usable(entries.elixirs), false)
eq("saying so", own.detail(entries.elixirs), "Active")
eq("with its picture", own.icon(entries.elixirs), GIANTS * 10)
store.itemWishes = { [MONGOOSE] = "never", [AGILITY] = "prefer" }
auras = {}
own.scan()
eq("an item can be skipped", own.text(entries.elixirs), "/castsequence [@player] reset=combat/60 item:9206, item:9187, xiv")
store.itemWishes = { [LESSER] = "prefer" }
carry(item(LESSER, 1), item(GREATER, 1))
eq("or go first", own.text(entries.healing), "/castsequence reset=combat item:858, item:1710")
store.itemWishes = nil

local SCROLL_STRENGTH, SCROLL_AGILITY = 10310, 10309
carry(item(SCROLL_STRENGTH, 1), item(SCROLL_AGILITY, 1))
eq("scrolls go one for each stat", own.text(entries.scrolls), "/castsequence [@player] reset=combat/60 item:10310, item:10309, xiv")
drink(11405, 3000, 3600)
own.scan()
eq("and skip what an elixir gives already", own.text(entries.scrolls), "/castsequence [@player] reset=combat/60 item:10309, xiv")
auras = {}
store.buffWARRIOR_scroll_stamina = true
carry(item(10307, 1))
drink(1243, 1800, 1800)
own.scan()
eq("or a class buff", own.usable(entries.scrolls), false)
store.buffWARRIOR_scroll_stamina, auras = nil, {}

carry(item(13512, 1), item(13510, 1))
eq("no flask suits a fighter without Stamina", own.text(entries.flask), own.NOTHING)
store.buffWARRIOR_flask = "health"
own.scan()
eq("but one can be chosen", own.text(entries.flask), "/use item:13510")
store.buffWARRIOR_flask = nil

carry(item(13927, 2), item(20452, 1), item(12218, 1))
eq("food by the role", own.text(entries.buffFood), "/use item:20452")
carry(item(12218, 1))
eq("or whatever there is", own.text(entries.buffFood), "/use item:12218")
drink(1248394, 25, 30)
own.scan()
eq("not while eating", own.text(entries.buffFood), own.NOTHING)
auras = {}

worn = { [16] = 7, [17] = 4 }
carry(item(12404, 3), item(12643, 2), item(20749, 1))
eq("a sword takes a sharpening stone", own.text(entries.coating), "/use item:12404\n/use 16")
coats = { main = 1700 * 1000 }
own.scan()
eq("then the mace a weightstone", own.text(entries.coating), "/use item:12643\n/use 17")
coats.off = 1700 * 1000
own.scan()
eq("and that's all", own.usable(entries.coating), false)
coats = {}
store.buffWARRIOR_main, store.buffWARRIOR_off = "wizard", "none"
own.scan()
eq("a hand takes what it's told", own.text(entries.coating), "/use item:20749\n/use 16")
coats.main = 1700 * 1000
own.scan()
eq("or nothing", own.text(entries.coating), own.NOTHING)
store.buffWARRIOR_main, store.buffWARRIOR_off, coats = nil, nil, {}
carry(item(6533, 4))
eq("a lure needs a fishing pole", own.text(entries.lure), own.NOTHING)
worn = { [16] = 20 }
own.scan()
eq("and goes on it", own.text(entries.lure), "/use item:6533\n/use 16")

carry(item(279981, 1), item(279974, 1), item(279944, 1), item(279956, 1))
eq("the best campfire first", own.text(entries.camp), "/use item:279974")
cooldowns[279974], cooldowns[279981] = now - 10, now - 10
own.scan()
eq("while it's still being lit, the next thing is ready", own.text(entries.camp), "/use item:279944")
cooldowns[279974], cooldowns[279981] = nil, nil
drink(1229739, 60, 60)
own.scan()
eq("then what helps the role most", own.text(entries.camp), "/use item:279944")
cooldowns[279944], cooldowns[279956] = now - 10, now - 10
own.scan()
eq("then a seat", own.text(entries.camp), "/sit")
eq("which it says", own.detail(entries.camp), "Sit")
drink(1229741, 3600, 3600)
own.scan()
eq("until the benefits come", own.usable(entries.camp), false)
auras = {}

eq("a learned trade is offered", own.offered(entries.fishing), true)
eq("and cast by its name", own.text(entries.fishing), "/cast Spell 7620")
eq("one you lack isn't", own.offered(entries.alchemy), false)

eq("an aura that matters is noticed", ns.OwnBuffs.touches({ addedAuras = { { spellId = 11405, name = "x" } } }), true)
eq("another isn't", ns.OwnBuffs.touches({ addedAuras = { { spellId = 5, name = "x" } } }), false)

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
