local dir = arg[1]
local failed = false
local now = 100
local combat = false
local timers = {}
local said = {}
local cursor = nil
local actions = {}

local SPELLS = {
    [116] = { name = "Frostbolt", rank = "Rank 1" },
    [205] = { name = "Frostbolt", rank = "Rank 2" },
    [837] = { name = "Frostbolt", rank = "Rank 3" },
    [7322] = { name = "Frostbolt", rank = "Rank 4" },
    [133] = { name = "Fireball", rank = "Rank 1" },
    [2136] = { name = "Fire Blast", rank = "Rank 1" },
    [1953] = { name = "Blink", rank = "" },
    [6117] = { name = "Mage Armor", rank = "Rank 1", passive = true },
    [5019] = { name = "Shoot", rank = "" },
    [9999] = { name = "Slow Fall", rank = "", uncached = true },
    [3599] = { name = "Searing Totem", rank = "Rank 1", loose = true },
}
local book = { 116, 205, 837, 7322, 133, 2136, 1953, 6117, 9999, 3599 }

GetTime = function() return now end
InCombatLockdown = function() return combat end
securecallfunction = function(fn, ...) return fn(...) end
C_Timer = { After = function(delay, fn) timers[#timers + 1] = { at = now + delay, fn = fn } end }
GetCursorInfo = function() if cursor then return cursor[1], cursor[2] end return nil end
ClearCursor = function() cursor = nil end
GetActionInfo = function(slot) local a = actions[slot] if a then return "spell", a end return nil end
C_Spell = {
    GetSpellName = function(id) return SPELLS[id] and SPELLS[id].name end,
    GetSpellSubtext = function(id) return SPELLS[id] and (SPELLS[id].uncached and "" or SPELLS[id].rank) or "" end,
    IsSpellPassive = function(id) return SPELLS[id] and SPELLS[id].passive or false end,
    IsSpellDataCached = function(id) return not SPELLS[id].uncached end,
    RequestLoadSpellData = function(id) SPELLS[id].uncached = nil end,
    PickupSpell = function(id) cursor = { "spell", id } end,
}
C_ActionBar = { IsHighestSpellRank = function(id) return id ~= 116 and id ~= 205 and id ~= 837 or false end }
Enum = { SpellBookSpellBank = { Player = 0, Pet = 1 }, SpellBookItemType = { Spell = 1, Flyout = 2 } }
C_SpellBook = {
    GetNumSpellBookSkillLines = function() return 1 end,
    GetSpellBookSkillLineInfo = function(line) assert(line) return { itemIndexOffset = 0, numSpellBookItems = #book, isGuild = false, shouldHide = false } end,
    FindSpellBookSlotForSpell = function(id)
        for slot, known in ipairs(book) do if known == id then return slot, 0 end end
        return nil
    end,
    GetSpellBookItemInfo = function(slot)
        local id = book[slot]
        return { spellID = id, name = SPELLS[id].name, isPassive = SPELLS[id].passive or false, itemType = 1,
            skillLineIndex = not SPELLS[id].loose and 1 or nil }
    end,
}
local events = {}
CreateFrame = function()
    local f = { scripts = {} }
    function f:RegisterEvent(e) events[e] = true end
    function f:SetScript(k, fn) self.scripts[k] = fn end
    function f:Hide() end
    return f
end

local ns = {}
local function load(name)
    local chunk = assert(loadfile(dir .. "/" .. name))
    chunk("XIVForever", ns)
end
GetLocale = function() return "enUS" end
load("Core.lua")
load("Words.lua")
ns.loadFont = function() return true end
ns.watchFonts = function() end
load("Appearance.lua")
ns.say = function(text) said[#said + 1] = text end
ns.Log = { add = function() end }
ns.Pad = {
    LEFT_TRIGGER = "PADLTRIGGER", RIGHT_TRIGGER = "PADRTRIGGER",
    SLOT_KEYS = { "PADDUP", "PADDLEFT", "PADDRIGHT", "PADDDOWN", "PAD4", "PAD3", "PAD2", "PAD1" },
    keyName = function(key) return ({ PADLTRIGGER = "LT", PADRTRIGGER = "RT", PAD1 = "A", PAD3 = "X" })[key] or key end,
}
local map = { sets = {}, extra = {} }
for set = 1, 8 do
    map.sets[set] = {}
    for _, side in ipairs({ "L", "R" }) do
        map.sets[set][side] = {}
        for index = 1, 8 do
            map.sets[set][side][index] = set * 100 + (side == "L" and 0 or 50) + index
        end
    end
end
for bar = 1, 2 do
    map.extra[bar] = {}
    for index = 1, 8 do map.extra[bar][index] = 900 + bar * 10 + index end
end
local base = 1
ns.Crossbar = {
    SETS = 8, SIDES = { "L", "R" }, SLOTS = 8, EXTRA = 2, enabled = true,
    slotMap = function() return map end,
    slotFor = function(set, side, index) return map.sets[set][side][index] end,
    hasAction = function(slot) return actions[slot] ~= nil end,
    place = function(slot) local old = actions[slot] actions[slot] = cursor and cursor[2] cursor = old and { "spell", old } or nil end,
    baseSet = function() return base end,
}
load("Placement.lua")

local function check(label, cond) print((cond and "ok   " or "FAIL ") .. label) if not cond then failed = true end end
local function fire(event, ...)
    for _, fn in ipairs(ns.handlers[event]) do fn(event, ...) end
end
local function run(seconds)
    now = now + seconds
    local due = {}
    local keep = {}
    for _, t in ipairs(timers) do
        if t.at <= now then due[#due + 1] = t else keep[#keep + 1] = t end
    end
    timers = keep
    for _, t in ipairs(due) do t.fn() end
end
XIVForeverDB = {}
fire("ADDON_LOADED", "XIVForever")

actions[105] = 205
actions[208] = 116
fire("LEARNED_SPELL_IN_SKILL_LINE", 837)
check("nothing changes before the game's own placement settles", actions[105] == 205)
run(3)
check("a new rank replaces the rank just below it", actions[105] == 837)
check("but leaves a rank kept two below", actions[208] == 116)
check("and says so", said[#said]:find("Frostbolt is now rank 3") ~= nil)

fire("LEARNED_SPELL_IN_SKILL_LINE", 2136)
run(3)
check("a new spell goes in the first free slot: R2 + A on the set you're on", actions[158] == 2136 and said[#said]:find("RT %+ A") ~= nil)
fire("LEARNED_SPELL_IN_SKILL_LINE", 1953)
run(3)
check("the next one in R2 + X, the game's own gamepad order", actions[156] == 1953)
fire("LEARNED_SPELL_IN_SKILL_LINE", 6117)
fire("LEARNED_SPELL_IN_SKILL_LINE", 5019)
run(3)
check("passives and Shoot are skipped", actions[157] == nil)
fire("LEARNED_SPELL_IN_SKILL_LINE", 3599)
run(3)
check("so is a spell that belongs to no spellbook tab", actions[157] == nil)
actions[158] = nil
fire("LEARNED_SPELL_IN_SKILL_LINE", 133)
actions[105] = nil
actions[150] = 116
fire("LEARNED_SPELL_IN_SKILL_LINE", 205)
run(3)
check("a spell already on the bar in any rank isn't placed twice", actions[158] == 133 and actions[150] == 116)

fire("LEARNED_SPELL_IN_SKILL_LINE", 9999)
run(3)
check("a spell whose data isn't loaded yet waits", actions[157] == nil)
run(1)
check("and is placed once it is", actions[157] == 9999)

combat = true
fire("LEARNED_SPELL_IN_SKILL_LINE", 7322)
actions[304] = 837
run(3)
check("nothing changes in a fight", actions[304] == 837)
combat = false
fire("PLAYER_REGEN_ENABLED")
run(1)
check("it happens when the fight ends", actions[304] == 7322)

cursor = { "item", 6948 }
actions[301] = 837
fire("LEARNED_SPELL_IN_SKILL_LINE", 7322)
run(3)
check("it never drops what you're holding", cursor[1] == "item" and actions[301] == 837)
cursor = nil
run(1)
check("and tries again once your hands are free", actions[301] == 7322)

fire("ACTIVE_TALENT_GROUP_CHANGED")
fire("LEARNED_SPELL_IN_SKILL_LINE", 2136)
actions[156], actions[158] = nil, nil
run(3)
check("a spec change re-teaching spells places nothing", actions[158] == nil)

XIVForeverDB.xhbRankUp = false
XIVForeverDB.xhbAutoPlace = false
now = now + 10
actions[302] = 837
fire("LEARNED_SPELL_IN_SKILL_LINE", 7322)
fire("LEARNED_SPELL_IN_SKILL_LINE", 2136)
run(3)
check("both can be turned off", actions[302] == 837 and actions[158] == nil)

actions[303] = 116
check("/xiv ranks upgrades every slot to the best rank at once", ns.Placement.upgradeAll() >= 2 and actions[303] == 7322 and actions[302] == 7322)

print(failed and "SOME FAILED" or "ALL PASSED")
if failed then
    os.exit(1)
end
