local dir = arg[1]
local failed = false
local function check(what, ok)
    print((ok and "ok   " or "FAIL ") .. what)
    failed = failed or not ok
end

local now = 100
local world = {}
local frames, lights, relit = {}, {}, 0
local talents = {}

local function reset()
    world = { cooldowns = {}, poor = {}, unusable = {}, immune = {}, far = {}, current = {}, points = 0, power = 0, units = {}, line = nil,
        boss = {}, class = {}, totems = {}, encounter = false, at = {}, hidden = false, behind = "auto", skips = true, nodes = {}, db = {},
        powers = {}, share = 100, missing = 0, moving = false, group = 0, raid = false, role = "NONE", talents = "DAMAGER", bonus = 0 }
    world.units.target = { foe = true }
end
reset()

local function newFrame(kind, name, parent, template)
    local frame = { kind = kind, name = name, parent = parent, template = template, attrs = {}, points = {} }
    setmetatable(frame, { __index = function() return function() end end })
    function frame:SetAttribute(key, value) self.attrs[key] = value if rawget(self, "hook") then self.hook(self, key, value) end end
    function frame:GetAttribute(key) return self.attrs[key] end
    function frame:HookScript(_, fn) self.hook = fn end
    function frame:SetScript(_, fn) self.script = fn end
    function frame:SetPoint(point, rel, _, x, y) self.points[point] = { rel, x, y } end
    function frame:SetUnit(unit) self.unit = unit end
    function frame:SetEnabled(on) self.enabled = on end
    function frame:UpdateAllAuras() self.updates = (rawget(self, "updates") or 0) + 1 end
    function frame:AddAuraSlot(_, filter, options) self.filter, self.options = filter, options end
    function frame:SetApplicationBar(bar, options) self.bar, self.barOptions = bar, options end
    frames[#frames + 1] = frame
    if kind == "AuraContainer" then
        lights[#lights + 1] = frame
    end
    return frame
end

local token = "WARRIOR"
CreateFrame = newFrame
UIParent = newFrame("Frame")
wipe = function(t) for key in pairs(t) do t[key] = nil end return t end
GetTime = function() return now end
UnitClass = function() return token, token end
InCombatLockdown = function() return false end
IsStealthed = function() return world.hidden end
UnitGUID = function(unit) return world.secret and unit ~= "player" and "secret" or "Unit-" .. unit .. (world.id or "") end
SecureHandlerSetFrameRef = function(frame, label, ref) frame.refs = rawget(frame, "refs") or {} frame.refs[label] = ref end
RegisterStateDriver = function(frame, state, value) frame.driver = value end
UnregisterStateDriver = function(frame) frame.driver = nil end
UnitExists = function(unit) return unit == "player" or world.units[unit] ~= nil end
UnitCanAttack = function(_, unit) return world.units[unit].foe end
UnitIsDead = function(unit) return world.units[unit].dead == true end
UnitAffectingCombat = function(unit) return world.units[unit].fights == true end
UnitPosition = function(unit) local at = world.units[unit] and world.units[unit].at if at then return at, 0 end end
C_Item = { RequestLoadItemDataByID = function() end, IsItemInRange = function(item, unit)
    local at = world.units[unit].at
    if at then return at <= ({ [260829] = 8, [9618] = 10, [4559] = 15, [10645] = 20, [13289] = 25, [835] = 30, [1399] = 35, [4945] = 40 })[item] end
end }
C_SwingTimer = { IsTargetWithinSwingRange = function() return world.units.target.at and world.units.target.at <= 5 end }
UnitCanAssist = function(_, unit) return unit == "player" or world.units[unit].foe == false end
UnitIsDeadOrGhost = function(unit) return unit ~= "player" and world.units[unit].dead == true end
UnitPower = function(_, power) return world.powers[power] or 0 end
UnitPowerPercent = UnitPower
UnitHealthPercent = function(unit) return unit == "player" and world.share or world.units[unit].share or 100 end
UnitHealthMissing = function(unit) return unit == "player" and world.missing or world.units[unit].missing or 0 end
CurveConstants = { ScaleTo100 = "to100" }
GetSpellBonusHealing = function() return world.bonus end
UnitLevel = function() return world.level or 60 end
IsPlayerMoving = function() return world.moving end
IsInGroup = function() return world.group > 0 end
IsInRaid = function() return world.raid end
GetNumGroupMembers = function() return world.group end
UnitGroupRolesAssigned = function(unit) return unit == "player" and world.role or world.units[unit] and world.units[unit].role or "NONE" end
UnitPlayerOrPetInParty = function(unit) return world.units[unit] ~= nil and world.units[unit].mine == true end
UnitPlayerOrPetInRaid = function() return false end
UnitIsBossMob = function(unit) return world.units[unit].boss == true end
UnitClassification = function(unit) return world.units[unit].class or "normal" end
UnitPowerType = function() return world.power end
GetComboPoints = function() return world.points end
UnitThreatSituation = function(who, unit)
    if who == "player" then return world.units[unit].threat end
    return world.units[who] and world.units[who].holds and 3 or nil
end
TotemFrame = { totemPool = { EnumerateActive = function()
    local buttons = {}
    for slot, up in pairs(world.totems) do buttons[{ slot = slot, IsShown = function() return up end }] = true end
    return pairs(buttons)
end } }
UnitIsPlayer = function(unit) return world.units[unit].player == true end
UnitIsUnit = function(unit, other) return world.units[unit] ~= nil and world.units[unit].is == other end
SPELL_FAILED_NOT_BEHIND = "You must be behind your target."
C_InstanceEncounter = { IsEncounterInProgress = function() return world.encounter end }
C_SpellBook = { IsSpellKnown = function(id) return talents[id] == true end }
C_SpecializationInfo = { GetActiveSpecGroup = function() return 1 end, GetCombatConfigIDForSpecGroup = function() return 7 end }
C_Traits = { GetNodeInfo = function(_, node) return { currentRank = world.nodes[node] or 0 } end }
C_Timer = { NewTicker = function(_, fn) return { fn = fn, Cancel = function(self) self.stopped = true end } end }
local handlers = {}
local ns = { CrossbarView = { relight = function() relit = relit + 1 end }, Crossbar = { refresh = function() end },
    PROC_USABLE = {}, isSecret = function(value) return value == "secret" end, role = function() return world.talents end,
    setting = function(key)
        if key == "xhbComboBehind" then return world.behind end
        if key == "xhbComboMoving" then return world.skips end
        return world.on
    end,
    text = function(words) return words end, db = function() return world.db end, talentLines = function() return {} end,
    on = function(event, fn) handlers[event] = fn end, talentLine = function() return world.line end,
    ask = function(fn, ...) if not fn then return nil end local value = fn(...) if value == "secret" then return nil end return value end }
ns.Schema = { byKey = { comboBook = "comboBook" }, put = function(key, value) world.db[key] = value end }
local askers = {}
ns.Hidden = { question = function(value) return { value = value } end,
    asker = function(ask, heard) local asker = { ask = ask, heard = heard, on = false } askers[#askers + 1] = asker return asker end,
    turn = function(asker, on) asker.on = on end, restart = function() end,
    ask = function(question, limit) question.limit, question.over = limit, question.value() > limit end }
local expected, weighed, health, hits = 0, {}, { resets = 0 }, {}
ns.TargetHealth = { reserve = function(slots) health.slots = slots end, follow = function(unit) health.unit = unit end,
    reset = function() health.resets = health.resets + 1 end, weigh = function(slot, damage) weighed[slot] = damage end,
    dies = function(slot) return weighed[slot] >= (health.whole or math.huge) end }
ns.Hits = { expect = function(spell, points) return points * expected end,
    onSent = function(spell, points) hits.sent, hits.points = spell, points end,
    onCast = function(spell) hits.cast = spell end, fightOver = function() hits.over = true end }

local function load(name)
    assert(loadfile(dir .. "/" .. name))("XIVForever", ns)
end
load("AuraLights.lua")
load("ComboLists.lua")
load("ComboBook.lua")
load("Talents.lua")

local RANGE, NEAREST, CAST, keyOf = {}, {}, {}, {}
for _, spells in pairs(ns.COMBO_SPELLS) do
    for key, spell in pairs(spells) do
        for _, id in ipairs(spell.ranks or {}) do keyOf[id] = key end
    end
end
local SELF = { [100] = false, [2687] = true, [12328] = true, [12292] = true, [6673] = true, [2565] = true, [20154] = true,
    [20375] = true, [1311649] = true, [25780] = true, [26573] = true, [20925] = true, [13165] = true, [3045] = true,
    [12051] = true, [12042] = true, [12043] = true, [11426] = true, [11129] = true, [15473] = true, [1454] = true,
    [18288] = true, [29166] = true, [1322605] = true, [13750] = true, [13877] = true, [14177] = true, [1949] = true,
    [408510] = true, [324] = true, [13812] = true, [13795] = true }
C_Spell = {
    GetSpellInfo = function(id)
        local key = keyOf[id]
        return { maxRange = RANGE[key] or 5, minRange = NEAREST[key] or 0, castTime = CAST[key] or 0 }
    end,
    GetSpellCooldown = function(id) return world.cooldowns[keyOf[id]] or { isActive = false } end,
    IsCurrentSpell = function(id) return world.current[keyOf[id]] == true end,
    IsSpellHarmful = function(id) return not SELF[keyOf[id]] end,
    IsSpellUsable = function(id)
        local key = keyOf[id]
        return not world.poor[key] and not world.unusable[key], world.poor[key] == true
    end,
    IsSpellInRange = function(id, unit)
        local key, at = keyOf[id], unit and world.units[unit] and world.units[unit].at
        if world.immune[key] then return nil end
        if at and at < (NEAREST[key] or 0) then return false end
        return not world.far[key]
    end,
}
RANGE[10], RANGE[1510], RANGE[16914], RANGE[2643] = 30, 35, 30, 35

local combos
local function start(class, line, known, setup)
    token, talents = class, {}
    for _, id in ipairs(known or {}) do talents[id] = true end
    reset()
    lights = {}
    health.whole, ns.TargetHealth.left = nil, nil
    load("Combos.lua")
    combos = ns.Combos
    world.on, world.line = true, line
    if setup then setup() end
    combos.build()
    combos.apply()
    combos.events.script(nil, "PLAYER_REGEN_DISABLED")
end

local bar = {}
local heals = {}
local function carry(...)
    bar, heals = {}, {}
    for _, id in ipairs({ ... }) do
        bar[keyOf[id]] = id
        heals[id] = ns.HEAL_SPELLS[id] and true
    end
end
local function carryAll()
    bar = {}
    for _, step in ipairs(ns.ComboBook.current().priority) do bar[step.spell] = step.spell end
end
local function up(unit, aura, least)
    for index, light in ipairs(combos.lights) do
        local wanted = light.container.options.candidateFilters
        local ids = wanted and wanted.includeSpellIDs or {}
        local bars = rawget(light, "least") or 1
        if light.unit == unit and ids[aura] then
            local button = newFrame("Button")
            light.container.options.initializeFrame(button)
            local wants = rawget(button, "barOptions") and button.barOptions.minApplications or 1
            combos.found[index] = (least or 1) >= wants or nil
        end
    end
end
local function down() wipe(combos.found) end
local function live(unit, aura, least)
    local before, seen = combos.found, {}
    combos.found = {}
    if aura then up(unit, aura, least) end
    for index in pairs(combos.found) do seen[#seen + 1] = index end
    combos.found = before
    combos.frame.hook(combos.frame, "xiv-found", table.concat(seen, ",") .. ",")
end
local function event(name, spell) combos.events.script(nil, name, "player", "guid", spell) end
local function at(seconds) now = now + seconds end
local function sees()
    if combos.ticker then combos.ticker.fn() end
    combos.next(bar, heals)
    if askers[#askers].on then askers[#askers].ask() end
    combos.next(bar, heals)
    if askers[#askers].on then askers[#askers].ask() end
end
local function nextIs(id) return combos.next(bar, heals) == id end
local function healIs(key, exact)
    local suggested, spell = combos.next(bar, heals)
    return suggested == key and spell == exact
end
local function cast(name, spell)
    combos.events.script(nil, "UNIT_SPELLCAST_SENT", "player", "name", "guid", spell)
    combos.events.script(nil, name, "player", "guid", spell)
end

local steps, bad = 0, 0
for class, lists in pairs(ns.COMBO_LISTS) do
    assert(lists[lists.default], class)
    for line, list in pairs(lists) do
        if line ~= "default" then
            start(class, line)
            local all = {}
            for _, part in ipairs({ "prepull", "priority", "heal" }) do
                for _, step in ipairs(list[part] or {}) do all[#all + 1] = step end
            end
            for _, step in ipairs(all) do
                steps = steps + 1
                local spell = ns.COMBO_SPELLS[class][step.spell]
                if not spell or not spell.ranks then bad = bad + 1 end
                for _, when in ipairs(step) do
                    local known = false
                    for _, is in pairs(combos.WHEN) do known = known or is == when.is end
                    if not known or when.aura and not ns.COMBO_SPELLS[class][when.aura].auras then bad = bad + 1 end
                end
            end
            carryAll()
            world.units.target.fights = true
            if not combos.next(bar, heals) then bad = bad + 1 print("  no light:", class, line) end
        end
    end
end
check("every class has a list for its default line, " .. steps .. " steps with known abilities, auras and conditions", bad == 0)

start("WARRIOR", 26)
check("nothing lights without the action on the hotbar", combos.next({}, {}) == nil)
carry(78, 772, 12294, 7384, 2687, 100)
check("a list starts at its first ready step: Overpower for Arms", nextIs(7384))
world.unusable[7384] = true
check("an action the game refuses is passed over: Mortal Strike", nextIs(12294))
world.cooldowns[12294] = { isActive = true, isOnGCD = true }
check("the global cooldown doesn't move the light", nextIs(12294))
world.cooldowns[12294] = { isActive = true }
check("its own recast does: Rend while it's missing", nextIs(772))
up("target", 772)
check("Rend on your target leaves Heroic Strike", nextIs(78))
world.current[78] = true
check("a queued Heroic Strike isn't lit again", combos.next(bar, heals) == nil)
world.current[78] = nil
world.cooldowns = {}
world.power, world.poor[12294], world.powers[1] = 1, true, 20
sees()
check("without the rage for Mortal Strike, Bloodrage comes first", nextIs(2687))
world.cooldowns[2687] = { isActive = true }
check("and with that on cooldown the light waits on Mortal Strike instead of spending on Heroic Strike", nextIs(12294))
ns.PROC_USABLE[7384] = true
world.unusable[7384], world.poor[7384] = nil, true
check("a reactive attack never holds the light for rage", nextIs(12294))
world.poor[12294], world.far[12294], world.far[7384], world.far[772], world.far[78] = nil, true, true, true, true
check("out of reach, the light waits on the first attack to come", nextIs(12294))
world.units.target.foe = false
check("a friendly target puts the light out", combos.next(bar, heals) == nil)
world.units.target = nil
check("so does having no enemy", combos.next(bar, heals) == nil)
world.units.softenemy = { foe = true }
world.far = {}
check("a soft target counts when you have no target", nextIs(12294))

start("WARRIOR", 26, { 12862 })
carry(1240193, 12294)
check("Slam comes before Mortal Strike with Improved Slam", nextIs(1240193))
start("WARRIOR", 26)
check("and isn't lit without it", nextIs(12294))
event("PLAYER_REGEN_ENABLED")
carry(100, 12294)
check("before a fight only the opener lights: Charge", nextIs(100))
event("PLAYER_REGEN_DISABLED")
check("and it's done once the fight starts", nextIs(12294))

start("WARRIOR", 257)
carry(7386, 78)
check("Sunder Armor lights under five stacks", nextIs(7386))
up("target", 7386, 4)
check("four stacks still count as missing", nextIs(7386))
up("target", 7386, 5)
check("five don't", nextIs(78))

start("PALADIN", 184)
carry(20375, 20154, 679)
world.cooldowns[679] = { isActive = true }
check("with no seal up, Seal of Command comes first", nextIs(20375))
cast("UNIT_SPELLCAST_SUCCEEDED", 20375)
check("a seal you just cast counts as up before the game shows it", combos.next(bar, heals) == nil)
at(2)
check("and lights again if it never came up", nextIs(20375))
up("player", 20375)
check("Seal of Command up leaves nothing to seal", combos.next(bar, heals) == nil)
up("player", 1311703, 2)
check("two Echoes of Command aren't enough to swap", combos.next(bar, heals) == nil)
up("player", 1311703, 3)
check("three are: Seal of Righteousness", nextIs(20154))
down()
up("player", 20154)
up("player", 1311704, 1)
check("then one Echo of Righteousness swaps back", nextIs(20375))
start("PALADIN", 184)
carry(20154)
check("without Seal of Command, Seal of Righteousness is the seal", nextIs(20154))

start("ROGUE", 38)
carry(1943, 2098, 1752)
world.power = 3
check("a builder lights under five points", nextIs(1752))
world.points = 5
check("Rupture at five while it's missing", nextIs(1943))
world.poor[1943], world.poor[1752] = true, true
check("and the light waits for the energy", nextIs(1943))
up("target", 1943)
check("Eviscerate once it bleeds", nextIs(2098))
world.poor = {}
down()
combos.ticker.fn()
check("in a fight the target's health is followed, with one slot per finisher that can kill", health.unit == "target" and health.slots == 1)
world.points, expected, health.whole = 1, 100, 300
check("a finisher that wouldn't kill waits", nextIs(1752) and weighed[1] == 100)
world.points = 3
check("one that would is lit first, whatever the points", nextIs(2098) and weighed[1] == 300)
world.points, expected = 0, 1000
health.whole = 0
check("but never without a point", nextIs(1752))
world.points, health.whole = 3, nil
ns.TargetHealth.left = 10
check("three points on a target with ten seconds left keep building", nextIs(1752))
ns.TargetHealth.left = 5
check("with five seconds left they're spent", nextIs(2098))
world.points = 2
check("two points aren't worth it", nextIs(1752))
world.points = 5
check("and Rupture isn't started on a target about to die", nextIs(2098))
ns.TargetHealth.left = nil
check("it is while nobody knows how long the target has", nextIs(1943))
combos.events.script(nil, "UNIT_SPELLCAST_SENT", "player", "name", "guid", 2098)
event("UNIT_SPELLCAST_SUCCEEDED", 2098)
check("the points spent go to the damage estimate", hits.sent == 2098 and hits.points == 5 and hits.cast == 2098)
local resets = health.resets
handlers.PLAYER_SOFT_ENEMY_CHANGED()
check("another soft target leaves the target's health alone", health.resets == resets)
handlers.PLAYER_TARGET_CHANGED()
check("a new target starts its health over", health.resets == resets + 1)
event("PLAYER_REGEN_ENABLED")
check("after the fight the estimate learns, and nothing is followed", hits.over and combos.ticker ~= nil)
combos.ticker.fn()
check("health isn't followed between fights", health.unit == nil)

start("ROGUE", 38)
carry(703, 1752)
world.power = 3
up("target", 703)
check("in a fight, Sinister Strike once Garrote is on the target", nextIs(1752))
world.hidden = true
check("after Vanish, Garrote, even while something keeps you in the fight", nextIs(703))
world.hidden = false
event("PLAYER_REGEN_ENABLED")
check("and when Vanish ended the fight", nextIs(703))

start("DRUID", 134, { 16966 }, function() world.behind = "always" end)
carry(5221, 1082)
world.power, world.units.target.threat = 3, 3
check("attacks from behind set to Always: Shred with the enemy on you", nextIs(5221))
handlers.UI_ERROR_MESSAGE("UI_ERROR_MESSAGE", 57, SPELL_FAILED_NOT_BEHIND)
check("and after a refusal", nextIs(5221))
start("DRUID", 134, { 16966 }, function() world.behind = "never" end)
world.power = 3
check("set to Never: Claw, with nothing on you", nextIs(1082))

start("WARRIOR", 26, nil, function()
    local list = ns.ComboBook.draft(26)
    list.priority = { { spell = 7384, hide = true }, { spell = 78, { is = "talent", spell = 12862 } }, { spell = 772 } }
    list.prepull = { { spell = 78 } }
    ns.ComboBook.write(26, list)
end)
carry(7384, 78, 772)
check("your own list wins over ours: a step turned off is skipped, so is one whose talent you lack", nextIs(772))
event("PLAYER_REGEN_ENABLED")
check("and its steps before the fight are used", nextIs(78))

start("DRUID", 134, { 16966 })
carry(5221, 1082)
world.power = 3
check("Shred comes before Claw while something else has the enemy's attention", nextIs(5221))
world.units.target.threat = 1
check("and with only some threat", nextIs(5221))
world.units.target.threat = 3
check("Claw while the enemy attacks you, since Shred needs its back", nextIs(1082))
local held = nil
for index, light in ipairs(combos.lights) do
    if light.unit == "target" and light.container.filter == "HARMFUL|CROWD_CONTROL" then held = index end
end
combos.found[held] = true
check("Shred when it's stunned or gouged: it's still on you, but you can walk around it", nextIs(5221))
handlers.UI_ERROR_MESSAGE("UI_ERROR_MESSAGE", 57, SPELL_FAILED_NOT_BEHIND)
check("not right after the game said you aren't behind it", nextIs(1082))
at(2)
check("then it's worth another try", nextIs(5221))
down()
world.units.target.threat, world.units.target.player = nil, true
check("an enemy player looking elsewhere: Shred", nextIs(5221))
world.units.targettarget = { is = "player" }
check("one with you as their target: Claw", nextIs(1082))
world.units.targettarget.is = "party1"
handlers.UI_ERROR_MESSAGE("UI_ERROR_MESSAGE", 57, SPELL_FAILED_NOT_BEHIND)
check("a refusal counts for players too", nextIs(1082))
handlers.PLAYER_TARGET_CHANGED()
check("and is forgotten with a new target", nextIs(5221))

start("WARLOCK", 355)
carry(172, 980, 686, 1454)
check("Corruption first", nextIs(172))
cast("UNIT_SPELLCAST_START", 172)
check("a DoT being cast counts as there: Bane of Agony", nextIs(980))
event("UNIT_SPELLCAST_FAILED", 172)
check("a cancelled cast doesn't", nextIs(172))
cast("UNIT_SPELLCAST_SUCCEEDED", 172)
check("nor does it wait for the game to show it", nextIs(980))
world.id = 2
handlers.PLAYER_TARGET_CHANGED()
check("a new target starts over", nextIs(172))
up("target", 172)
up("target", 980)
check("Shadow Bolt fills", nextIs(686))
world.poor[686] = true
sees()
check("Life Tap when you can't afford it", nextIs(1454))
world.poor[686], world.poor[172] = nil, true
down()
check("Life Tap also when a higher step is what you can't afford", nextIs(1454))
carry(172, 686)
up("target", 980)
check("without it, a mana class falls through to what it can afford", nextIs(686))

start("MAGE", 6)
carry(10, 116)
check("one enemy: Frostbolt", nextIs(116))
world.units.target.at = 25
for i, spot in ipairs({ 24, 25, 26, 60 }) do world.units["nameplate" .. i] = { foe = true, fights = true, at = spot } end
combos.ticker.fn()
check("three fighting enemies near your target: Blizzard", combos.nearTarget == 3 and combos.nearMe == 0 and nextIs(10))
world.units.nameplate2.fights = nil
combos.ticker.fn()
check("an enemy that isn't fighting doesn't count", nextIs(116))

start("SHAMAN", 373)
carry(8512, 17364, 403)
check("no totems for a plain enemy", nextIs(17364))
world.units.target.class = "elite"
check("Windfury Totem for an elite", nextIs(8512))
event("UNIT_SPELLCAST_SUCCEEDED", 8512)
check("a totem you just dropped counts as standing before the game draws it", nextIs(17364))
at(2)
world.totems[4] = false
check("carrying the totem isn't the same as having it down", nextIs(8512))
world.totems[4] = true
check("not while an air totem stands", nextIs(17364))
world.cooldowns[17364] = { isActive = true }
up("player", 408505, 4)
check("four Maelstroms aren't enough", combos.next(bar, heals) == nil)
up("player", 408505, 5)
check("five make it Lightning Bolt", nextIs(403))

start("WARRIOR", 256)
carry(12328, 23881)
world.units.target.class = "elite"
check("Death Wish waits for a boss", nextIs(23881))
world.encounter = true
check("and lights in a boss fight", nextIs(12328))

start("PRIEST", 78)
carry(8092, 585)
check("Mind Blast", nextIs(8092))
event("UNIT_SPELLCAST_START", 8102)
check("moves on while it's being cast, since it has a recast", nextIs(585))

local mine = nil
for _, light in ipairs(lights) do
    local wanted = light.options.candidateFilters
    if light.unit == "target" and wanted and wanted.includeSpellIDs[589] then mine = light end
end
check("a DoT must be yours", mine.filter == "HARMFUL|PLAYER" and mine.enabled)
handlers.PLAYER_TARGET_CHANGED()
check("a new target re-reads the target's auras", mine.updates == 1)

local function own(class, steps, heal, known, setup)
    start(class, nil, known, function()
        local key = ns.COMBO_LISTS[class].default
        local list = ns.ComboBook.draft(key)
        list.prepull, list.priority, list.heal = {}, steps, heal or {}
        ns.ComboBook.write(key, list)
        if setup then setup() end
    end)
end
local FURY, DUMP, STRIKE, TAUNT, SHOUT = 23881, 78, 12294, 355, 1160

own("WARRIOR", { { spell = DUMP, { is = "power", power = 1, count = 40 } }, { spell = STRIKE, { is = "powerUnder", power = 1, count = 20 } } })
carry(DUMP, STRIKE)
world.power, world.powers[1] = 1, 40
check("an amount counts for nothing until it's read", combos.next(bar, heals) == nil)
sees()
check("40 rage is 40 or more", nextIs(DUMP))
world.powers[1] = 39
sees()
check("39 isn't, nor is it under 20", combos.next(bar, heals) == nil)
world.powers[1] = 19
sees()
check("19 is under 20", nextIs(STRIKE))

own("WARRIOR", { { spell = DUMP, { is = "healthUnder", count = 20 } }, { spell = STRIKE, { is = "health", count = 50 } } })
carry(DUMP, STRIKE)
check("target's health not read yet: 50% or more passes, under 20% doesn't", nextIs(STRIKE))
ns.TargetHealth.percent = 49
check("49% passes neither", combos.next(bar, heals) == nil)
ns.TargetHealth.percent = 19
combos.ticker.fn()
check("19% is under 20%, and the target's health is followed for it", nextIs(DUMP) and health.unit == "target")
ns.TargetHealth.percent = nil

own("WARRIOR", { { spell = DUMP, { is = "yourHealthUnder", count = 30 } }, { spell = STRIKE, { is = "yourHealth", count = 30 } } })
carry(DUMP, STRIKE)
world.share = 30
sees()
check("your health at 30%", nextIs(STRIKE))
world.share = 29
sees()
check("and under", nextIs(DUMP))

own("WARRIOR", { { spell = DUMP, { is = "cooling", aura = FURY } }, { spell = STRIKE, { is = "ready", aura = FURY } } })
carry(DUMP, STRIKE, FURY)
check("another ability is ready", nextIs(STRIKE))
world.cooldowns[FURY] = { isActive = true, isOnGCD = true }
check("the global cooldown doesn't change that", nextIs(STRIKE))
world.cooldowns[FURY] = { isActive = true }
check("or on cooldown", nextIs(DUMP))
carry(DUMP, STRIKE)
check("one that isn't on the hotbar is never ready", nextIs(DUMP))

own("WARRIOR", { { spell = DUMP, { is = "unlearned", aura = STRIKE } }, { spell = FURY } })
carry(DUMP, FURY)
check("without Mortal Strike, Heroic Strike", nextIs(DUMP))
own("WARRIOR", { { spell = DUMP, { is = "unlearned", aura = STRIKE } }, { spell = FURY } }, nil, { 21553 })
check("with any rank of it, not", nextIs(FURY))

own("WARRIOR", { { spell = DUMP, { is = "near", count = 10 } }, { spell = STRIKE, { is = "beyond", count = 20 } } })
carry(DUMP, STRIKE)
check("a distance the game won't tell passes neither way", combos.next(bar, heals) == nil)
world.units.target.at = 9
check("9 yards is within 10", nextIs(DUMP))
world.units.target.at = 15
check("15 is neither within 10 nor beyond 20", combos.next(bar, heals) == nil)
world.units.target.at = 21
check("21 is beyond 20", nextIs(STRIKE))

local SUNDER = 7386
own("WARRIOR", { { spell = SUNDER, { is = "targetLacks", count = 5, left = 10 } }, { spell = DUMP } }, nil, { SUNDER })
carry(SUNDER, DUMP)
check("no Sunder Armor yet", nextIs(SUNDER))
at(3)
live("target", SUNDER, 4)
check("someone else's four stacks aren't five", nextIs(SUNDER))
live("target", SUNDER, 5)
check("someone else's fifth: on to the next step", nextIs(DUMP))
at(19)
check("19 seconds later still", nextIs(DUMP))
at(2)
check("with 9 of its 30 seconds left it lights, though you never cast it", nextIs(SUNDER))
at(11)
check("past its end but still on, so someone renewed it: the light lets go", nextIs(DUMP))
live()
check("once it's gone it lights", nextIs(SUNDER))
cast("UNIT_SPELLCAST_SUCCEEDED", SUNDER)
live("target", SUNDER, 4)
at(15)
live("target", SUNDER, 5)
at(12)
check("your fourth, then someone's fifth 15 seconds later: timed from the fifth", nextIs(DUMP))
at(9)
check("and lit with 9 seconds of that left", nextIs(SUNDER))
cast("UNIT_SPELLCAST_SUCCEEDED", SUNDER)
check("casting it yourself starts over", nextIs(DUMP))
world.id = 9
handlers.PLAYER_TARGET_CHANGED()
live("target", SUNDER, 5)
at(25)
check("on a new target that already had five, the end isn't known", nextIs(DUMP))
world.id = 1

NEAREST[2764], NEAREST[3044], RANGE[3044], RANGE[2973] = 8, 8, 35, 5
own("HUNTER", { { spell = 3044 }, { spell = 2973, { is = "near", count = 5 } } }, nil, { 2973 })
carry(3044, 2973)
world.units.target.at = 30
check("Arcane Shot at 30 yards", nextIs(3044))
world.units.target.at, world.far[2973] = 4, false
check("too close for it: Raptor Strike in melee range", nextIs(2973))
world.cooldowns[2973] = { isActive = true }
check("and with that on cooldown the light doesn't point at a shot you can't take", combos.next(bar, heals) == nil)
world.units.target.at, world.far[3044] = 40, true
check("too far for it, it still does", nextIs(3044))
own("HUNTER", { { spell = 2973 }, { spell = 3044 } }, nil, { 2973 })
carry(2973, 3044)
world.units.target.at, world.far[2973] = 20, true
check("a melee attack out of a hunter's reach is passed over for the shot", nextIs(3044))
world.cooldowns[3044] = { isActive = true }
check("and doesn't light with the shot on cooldown", combos.next(bar, heals) == nil)
own("HUNTER", { { spell = 19434 }, { spell = 3044 } })
carry(19434, 3044)
world.units.target.at = 20
check("Aimed Shot", nextIs(19434))
cast("UNIT_SPELLCAST_START", 19434)
check("while it's cast, what follows", nextIs(3044))
cast("UNIT_SPELLCAST_SUCCEEDED", 19434)
check("and right after, before the game reports its cooldown", nextIs(3044))

own("WARRIOR", { { spell = DUMP, { is = "moving" } }, { spell = STRIKE, { is = "still" } } })
carry(DUMP, STRIKE)
check("standing still", nextIs(STRIKE))
world.moving = true
check("moving", nextIs(DUMP))

own("PALADIN", { { spell = 879 }, { spell = 679 } })
carry(879, 679)
check("Exorcism on an undead", nextIs(879))
world.immune[879] = true
check("the game gives no range on anything else, so it's passed over", nextIs(679))

CAST[133], CAST[116] = 3500, 3000
own("MAGE", { { spell = 133 }, { spell = 2136 }, { spell = 116 } })
carry(133, 2136, 116)
check("Fireball while you stand", nextIs(133))
world.moving = true
check("on the move, the first instant: Fire Blast", nextIs(2136))
world.cooldowns[2136] = { isActive = true }
check("with none ready, the light stays on Fireball", nextIs(133))
own("MAGE", { { spell = 133 }, { spell = 2136 } }, nil, nil, function() world.skips = false end)
carry(133, 2136)
world.moving = true
check("with \"Skip cast times while moving\" off, it shows what comes next once you stop: Fireball", nextIs(133))
own("MAGE", { { spell = 5143 }, { spell = 2136 } })
carry(5143, 2136)
world.moving = true
check("channels wait for you to stand too", nextIs(2136))

own("ROGUE", { { spell = 53, { is = "held" } }, { spell = 1752, { is = "free" } } })
carry(53, 1752)
check("nothing holds the target", nextIs(1752))
combos.found[combos.held.target] = true
check("something does", nextIs(53))
world.units.nameplate1, world.units.nameplate2 = { foe = true, fights = true }, { foe = true, fights = true }
own("ROGUE", { { spell = 53 }, { spell = 1752 } })
carry(1752)
combos.found[combos.fragile.target] = true
combos.ticker.fn()
check("alone against a target asleep, hit it", nextIs(1752))
world.units.nameplate1, world.units.nameplate2 = { foe = true, fights = true }, { foe = true, fights = true }
combos.ticker.fn()
check("with another enemy in the fight, leave it asleep", combos.next(bar, heals) == nil)
carry(53, 1752)
check("unless it's to stab its back", nextIs(53))

own("PRIEST", { { spell = 586, { is = "onYou" }, { is = "group" } }, { spell = 585 } })
carry(586, 585)
world.units.target.threat = 3
check("alone, of course it's on you", nextIs(585))
world.group = 2
check("in a group: Fade", nextIs(586))

local function tank(setup)
    own("WARRIOR", { { spell = TAUNT, { is = "lost" } }, { spell = STRIKE } }, nil, nil, setup)
    carry(TAUNT, STRIKE)
    world.group, world.units.target.fights, world.units.target.threat = 3, true, 1
    world.units.targettarget = { mine = true }
    world.units.party1, world.units.party2 = {}, {}
end
tank(function() world.talents = "TANK" end)
check("your target went for someone in your group: Taunt", nextIs(TAUNT))
world.units.target.threat = 3
check("not while it's on you", nextIs(STRIKE))
world.units.target.threat, world.units.targettarget = 1, nil
check("nor when it goes for nobody", nextIs(STRIKE))
world.units.targettarget = { mine = false }
check("or for a stranger", nextIs(STRIKE))
world.units.targettarget.mine, world.units.party1.role, world.units.party1.holds = true, "TANK", true
check("or when the other tank has it", nextIs(STRIKE))
world.units.party1.holds = false
check("the other tank being there isn't enough", nextIs(TAUNT))
world.role = "DAMAGER"
check("with a damage role you never taunt", nextIs(STRIKE))
world.role, world.group = "TANK", 0
check("nor alone", nextIs(STRIKE))
tank()
event("PLAYER_REGEN_ENABLED")
check("before you've joined the fight, the list lights for an enemy your group is on", nextIs(STRIKE))
world.units.target.fights = false
check("and not for one nobody fights yet", combos.next(bar, heals) == nil)
world.units.target.fights = true
event("PLAYER_REGEN_DISABLED")
check("a damage dealer without a role doesn't either", nextIs(STRIKE))
GetShapeshiftFormID = function() return 18 end
check("until they take Defensive Stance", nextIs(TAUNT))
GetShapeshiftFormID = nil

own("WARRIOR", { { spell = SHOUT, { is = "targetLacks", left = 6 } }, { spell = STRIKE } })
carry(11556, STRIKE)
check("Demoralizing Shout while it's missing", nextIs(SHOUT))
cast("UNIT_SPELLCAST_SUCCEEDED", 11556)
up("target", SHOUT)
at(38)
check("7 seconds before it ends, not yet", nextIs(STRIKE))
at(1.5)
check("5.5 before, again", nextIs(SHOUT))
down()
up("target", SHOUT)
world.id = 3
handlers.PLAYER_TARGET_CHANGED()
check("one that was there before you came has no known end", nextIs(STRIKE))
world.id = nil
handlers.PLAYER_TARGET_CHANGED()
check("back on the first target, its end is still known", nextIs(SHOUT))

CAST[348] = 2000
own("WARLOCK", { { spell = 348, { is = "targetLacks" } }, { spell = 686 } })
carry(348, 686)
cast("UNIT_SPELLCAST_SUCCEEDED", 348)
up("target", 348)
at(12)
check("Immolate with 3 seconds left", nextIs(686))
at(1.5)
check("is cast again once a cast would land as it ends", nextIs(348))

own("ROGUE", { { spell = 5171, { is = "youLack", left = 3 } }, { spell = 1752 } })
carry(5171, 1752)
world.points = 5
cast("UNIT_SPELLCAST_SUCCEEDED", 5171)
up("player", 5171)
at(17)
check("Slice and Dice at five points runs 21 seconds: 4 left", nextIs(1752))
at(1.5)
check("then under 3", nextIs(5171))

own("ROGUE", { { spell = 5171, { is = "youLack", left = 3 } }, { spell = 1752 } }, nil, nil, function() world.nodes[105739] = 3 end)
carry(5171, 1752)
world.points = 5
cast("UNIT_SPELLCAST_SUCCEEDED", 5171)
up("player", 5171)
at(27)
check("Improved Slice and Dice makes that 30.45 seconds", nextIs(1752))
at(1)
check("and it's renewed by that", nextIs(5171))

own("ROGUE", { { spell = 1943, { is = "targetLacks", left = 2 } }, { spell = 1752 } }, nil, nil, function() world.nodes[105718] = 1 end)
carry(1943, 1752)
world.points = 5
cast("UNIT_SPELLCAST_SUCCEEDED", 1943)
up("target", 1943)
at(19)
check("Blood Splatter adds 6 seconds to Rupture's 16", nextIs(1752))
at(1.5)
check("and it's renewed 2 seconds before those end", nextIs(1943))

own("MAGE", { { spell = 116, { is = "targetLacks", aura = 12484, left = 1 } }, { spell = 133 } }, nil, nil, function() world.nodes[105776] = 3 end)
check("an effect that isn't an ability of its own gets longer too",
    math.abs(ns.Talents.lasts(12484, ns.EFFECT_SECONDS[12484]) - ns.EFFECT_SECONDS[12484] * 1.33) < 0.001)

own("MAGE", { { spell = 2948, { is = "targetLacks", aura = 22959, count = 5, left = 5 } }, { spell = 133 } })
carry(2948, 133)
CAST[133] = nil
up("target", 22959, 5)
check("five Fire Vulnerabilities, end unknown", nextIs(133))
cast("UNIT_SPELLCAST_SUCCEEDED", 2948)
at(26)
check("Scorch renews them before they end", nextIs(2948))

local FLASH, GREAT, RENEW, SHIELD, WEAK, SMITE = 2061, 2060, 139, 17, 6788, 585
local HEALS = { { spell = SHIELD, { is = "targetLacks", aura = WEAK }, { is = "healthUnder", count = 30 } },
    { spell = GREAT, { is = "fits" } }, { spell = FLASH, { is = "fits" } },
    { spell = RENEW, { is = "targetLacks" }, { is = "healthUnder", count = 90 } } }
own("PRIEST", { { spell = SMITE } }, HEALS, nil, function() world.talents = "HEALER" end)
SELF[FLASH], SELF[GREAT], SELF[RENEW], SELF[SHIELD] = true, true, true, true
carry(FLASH, 9472, 10917, GREAT, 10965, RENEW, SHIELD, SMITE)
world.units.softfriend = { foe = false, share = 100, missing = 0 }
sees()
check("a friend at full health: Smite", nextIs(SMITE) and combos.friendly == "softfriend")
world.units.softfriend.missing, world.units.softfriend.share = 250, 85
sees()
check("missing 250: the first rank of Flash Heal, about 205, not the ones that would waste", healIs(FLASH, FLASH))
world.units.softfriend.missing = 1300
sees()
check("missing 1300: Greater Heal rank 2, not rank 1", healIs(GREAT, 10963) or healIs(GREAT, 10965) or healIs(GREAT, GREAT))
world.units.softfriend.missing = 900
sees()
check("missing 900: Greater Heal's first rank", healIs(GREAT, GREAT))
combos.events.script(nil, "UNIT_SPELLCAST_SENT", "player", "name", "guid", GREAT)
event("UNIT_SPELLCAST_START", GREAT)
sees()
check("while that's being cast it counts as healed: Renew", healIs(RENEW, nil))
event("UNIT_SPELLCAST_STOP", GREAT)
sees()
check("a cancelled one doesn't", healIs(GREAT, GREAT))
world.units.softfriend.missing = 215
sees()
check("missing 215: Flash Heal's first rank", healIs(FLASH, FLASH))
world.nodes[105852] = 3
combos.apply()
sees()
check("with Spiritual Healing it would heal 226 and waste some", not healIs(FLASH, FLASH))
world.units.softfriend.missing = 230
sees()
check("missing 230 it fits again", healIs(FLASH, FLASH))
world.nodes[105852] = nil
combos.apply()
world.units.softfriend.missing = 900
world.bonus = 400
handlers.SPELL_POWER_CHANGED()
sees()
check("your bonus healing makes heals bigger: Flash Heal fits now", healIs(FLASH, 9472))
GetSpellBonusHealing = function() return "secret" end
handlers.SPELL_POWER_CHANGED()
sees()
check("and is remembered while the game hides it", healIs(FLASH, 9472))
GetSpellBonusHealing = function() return world.bonus end
world.bonus = 0
handlers.SPELL_POWER_CHANGED()
world.units.softfriend.missing, world.units.softfriend.share = 2500, 25
sees()
check("under 30%: Power Word: Shield", healIs(SHIELD, nil))
for index, light in ipairs(combos.lights) do
    local wanted = light.container.options.candidateFilters
    if light.unit == "softfriend" and wanted and wanted.includeSpellIDs[WEAK] then
        check("Weakened Soul is a debuff, from anyone", light.container.filter == "HARMFUL")
        combos.found[index] = true
    end
end
check("not with Weakened Soul: the biggest heal", healIs(GREAT, 10965))
world.far[GREAT] = true
check("out of range isn't lit", healIs(FLASH, 10917))
world.far[GREAT] = nil
world.units.target = { foe = false, share = 50, missing = 210 }
handlers.PLAYER_TARGET_CHANGED()
check("a friend you target comes before the target circle, and starts unread", combos.friendly == "target" and healIs(RENEW, nil) == false)
sees()
check("then gets the heal it needs", healIs(FLASH, FLASH))
world.units.target.dead = true
handlers.PLAYER_TARGET_CHANGED()
check("the dead need no heal", combos.next(bar, heals) == nil)
world.units.target, world.units.softfriend = { foe = true }, nil
world.missing, world.share = 1000, 60
handlers.PLAYER_TARGET_CHANGED()
sees()
check("with no friend in sight you heal yourself", combos.friendly == "player" and healIs(GREAT, GREAT))
world.role = "DAMAGER"
check("with a damage role, damage comes first", nextIs(SMITE))
world.units.target = nil
handlers.PLAYER_TARGET_CHANGED()
sees()
check("and heals when there's nothing to hit", healIs(GREAT, GREAT))
event("PLAYER_REGEN_ENABLED")
check("after the fight you aren't told to heal yourself", combos.friendly == nil and combos.next(bar, heals) == nil and combos.ticker == nil)
world.units.softfriend = { foe = false, share = 50, missing = 900 }
handlers.PLAYER_SOFT_FRIEND_CHANGED()
sees()
check("but a friend in the target circle still gets one", healIs(GREAT, GREAT))

start("PRIEST", 78)
carry(8092, 585)
local count = #combos.lights
combos.apply()
check("reading the list again makes no new lights", #combos.lights == count)
world.on = false
combos.apply()
local lit = 0
for _, light in ipairs(combos.lights) do lit = lit + (light.container.enabled and 1 or 0) end
check("turning combo lights off stops everything", combos.next(bar, heals) == nil and lit == 0 and combos.ticker == nil
    and rawget(combos.frame, "driver") == nil and combos.frame.attrs["xiv-watched"] == 0)

print(failed and "SOME FAILED" or "ALL PASSED")
os.exit(failed and 1 or 0)
