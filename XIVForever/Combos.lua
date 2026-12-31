local _, xiv = ...

local combos = {}
xiv.Combos = combos

combos.WHEN = {
    TARGET_LACKS = "targetLacks",
    TARGET_HAS = "targetHas",
    TARGET_NONE = "targetNone",
    YOU_LACK = "youLack",
    YOU_HAVE = "youHave",
    YOU_NONE = "youNone",
    ENEMIES = "enemies",
    POINTS = "points",
    ELITE = "elite",
    BOSS = "boss",
    SHORT = "short",
    TALENT = "talent",
    KILLS = "kills",
    DYING = "dying",
    HEALTH = "health",
    HEALTH_UNDER = "healthUnder",
    YOUR_HEALTH = "yourHealth",
    YOUR_HEALTH_UNDER = "yourHealthUnder",
    POWER = "power",
    POWER_UNDER = "powerUnder",
    READY = "ready",
    COOLING = "cooling",
    UNLEARNED = "unlearned",
    NEAR = "near",
    BEYOND = "beyond",
    MOVING = "moving",
    STILL = "still",
    HELD = "held",
    FREE = "free",
    ON_YOU = "onYou",
    LOST = "lost",
    GROUP = "group",
    FITS = "fits",
}
combos.READY, combos.POOR, combos.FAR = 1, 2, 3
combos.LANDS = 1.2
combos.SETTLES = 1
combos.LATE = 1
combos.EVERY = 0.25
combos.NEAR = 10
combos.MELEE = 8
combos.TOUCH = 5
combos.CLOSE = 15
combos.ITEMS = { [8] = 260829, [10] = 9618, [15] = 4559, [20] = 10645, [25] = 13289, [30] = 835, [35] = 1399, [40] = 4945 }
combos.MANA = 0
combos.TRUST = 0.01
combos.TANKING = 2
combos.REFUSED = 1.5
combos.WORTH = 6
combos.KEEPS, combos.FADES, combos.LEAST_SHARE = 32, 20, 0.1
combos.PLATES = 40
combos.GROUP = 40
combos.UNITS = { "target", "softenemy" }
combos.FRIENDS = { "target", "softfriend", "player" }
combos.BEHIND = { AUTO = "auto", ALWAYS = "always", NEVER = "never" }
combos.AIMS_AT = { target = "targettarget", softenemy = "softenemytarget" }
combos.CONTROLLED = "HARMFUL|CROWD_CONTROL"
combos.GUARDS = { [5] = true, [8] = true, [18] = true }
combos.ELITES = { elite = true, rareelite = true, worldboss = true }

combos.on = false
combos.fighting = false
combos.keyOf = {}
combos.spells = {}
combos.steps = {}
combos.openers = {}
combos.behind = "auto"
combos.made = {}
combos.watched = {}
combos.found = {}
combos.before = {}
combos.appeared = {}
combos.changed = {}
combos.mine = {}
combos.casts = {}
combos.lengths = {}
combos.casting = nil
combos.sentKey = nil
combos.sentTo = nil
combos.sentPoints = 0
combos.lights = {}
combos.nearMe = 0
combos.nearTarget = 0
combos.fightingFoes = 0
combos.weighs = 0
combos.follows = false
combos.held = {}
combos.fragile = {}
combos.healing = {}
combos.fitting = {}
combos.skipsCasts = true
combos.role = "DAMAGER"
combos.shoots = false
combos.friendly = nil
combos.pending = 0
combos.bonus = 0
combos.questions = {}
combos.missing = {}
combos.asked = {}
combos.friendAsked = {}
combos.heals = {}
combos.refusedAt = -math.huge

local WHEN, BEHIND = combos.WHEN, combos.BEHIND
local NOTHING = {}

local LOOK = [[
    if newstate ~= "idle" then
        return
    end
    local found = ""
    for i = 1, self:GetAttribute("xiv-watched") do
        local light = self:GetAttribute("xiv-watch-" .. i)
        if self:GetFrameRef("xiv-light-" .. light):IsUnderMouse(true) then
            found = found .. light .. ","
        end
    end
    if self:GetAttribute("xiv-found") ~= found then
        self:SetAttribute("xiv-found", found)
    end
    self:SetAttribute("state-xivlook", "tick")
]]

local LOOK_WHILE = "[combat] idle; [@target,harm,nodead] idle; [@softenemy,harm,nodead] idle; "
local LOOK_AT_FRIENDS = "[@target,help,nodead] idle; [@softfriend,help,nodead] idle; "

function combos.known(key)
    for _, rank in ipairs(combos.spells[key].ranks) do
        if C_SpellBook.IsSpellKnown(rank) then
            return true
        end
    end
    return false
end

local function findTouch()
    for _, spell in pairs(combos.spells) do
        for _, rank in ipairs(spell.ranks or NOTHING) do
            local range = C_SpellBook.IsSpellKnown(rank) and C_Spell.IsSpellHarmful(rank) and C_Spell.GetSpellInfo(rank)
            if range and range.maxRange > 0 and range.maxRange <= combos.TOUCH then
                return rank
            end
        end
    end
    return nil
end

local function readSpells()
    local _, class = UnitClass("player")
    combos.spells = xiv.COMBO_SPELLS[class]
    combos.shoots = class == "HUNTER"
    combos.kinds = {}
    for key, spell in pairs(combos.spells) do
        for _, id in ipairs(spell.ranks or {}) do
            combos.keyOf[id] = key
        end
        if spell.kind then
            combos.kinds[spell.kind] = combos.kinds[spell.kind] or {}
            table.insert(combos.kinds[spell.kind], key)
        end
    end
end

local function addAuras(ids, spell)
    local auras = spell.auras == true and spell.ranks or spell.auras
    for _, id in ipairs(auras) do
        ids[id] = true
    end
end

local function newLight(label, unit, filter, wanted, least)
    local holder, container = xiv.AuraLights.new(unit, filter, wanted, least)
    local index = #combos.lights + 1
    combos.lights[index] = { container = container, unit = unit }
    combos.made[label] = index
    SecureHandlerSetFrameRef(combos.frame, "xiv-light-" .. index, holder)
    return index
end

local function lightFor(unit, name, keys, filter, least)
    local label = unit .. " " .. filter .. " " .. name .. " " .. least
    if combos.made[label] then
        return combos.made[label]
    end
    local ids = {}
    for _, key in ipairs(keys) do
        addAuras(ids, combos.spells[key])
    end
    return newLight(label, unit, filter, { includeSpellIDs = ids }, least)
end

local function controlLight(unit)
    local label = unit .. " " .. combos.CONTROLLED
    return combos.made[label] or newLight(label, unit, combos.CONTROLLED, nil, 1)
end

local function fragileLight(unit)
    local label = unit .. " fragile"
    return combos.made[label] or newLight(label, unit, "HARMFUL", { includeSpellIDs = xiv.FRAGILE_AURAS }, 1)
end

local function watch(light)
    if not combos.watched[light] then
        combos.watched[light] = true
        combos.order[#combos.order + 1] = light
    end
    return light
end

local function filterFor(spell, kind, units)
    if units == combos.FRIENDS then
        return spell.ranks and "HELPFUL|PLAYER" or "HARMFUL"
    end
    return (spell.mine or kind) and "HARMFUL|PLAYER" or "HARMFUL"
end

local function auraCheck(step, when, units, want, kind)
    local key = when.aura or step.spell
    local spell = combos.spells[key]
    local name, keys = key, { key }
    if kind then
        name, keys = spell.kind, combos.kinds[spell.kind]
    end
    local check = { want = want, onYou = units == nil, least = when.count or 1, keys = keys, left = when.left,
        from = spell.ranks and key or step.spell, lights = {} }
    if not spell.ranks and xiv.EFFECT_SECONDS[key] then
        check.lasts = xiv.Talents.lasts(key, xiv.EFFECT_SECONDS[key])
    end
    for _, rank in ipairs(spell.ranks or NOTHING) do
        if C_SpellBook.IsSpellKnown(rank) then
            check.usual = xiv.EFFECT_SECONDS[rank] or check.usual
        end
    end
    if check.onYou then
        check.lights.player = watch(lightFor("player", name, keys, "HELPFUL", check.least))
        return check
    end
    for _, unit in ipairs(units) do
        check.lights[unit] = watch(lightFor(unit, name, keys, filterFor(spell, kind, units), check.least))
    end
    return check
end

local function needsBack(spell)
    return spell.behind and not (spell.front and C_SpellBook.IsSpellKnown(spell.front))
end

local function powerOf(power)
    if power == combos.MANA then
        return function() return UnitPowerPercent("player", power, false, CurveConstants.ScaleTo100) end
    end
    return function() return UnitPower("player", power) end
end

local function yourShare()
    return UnitHealthPercent("player", true, CurveConstants.ScaleTo100)
end

local function friendShare()
    return UnitHealthPercent(combos.friendly, true, CurveConstants.ScaleTo100)
end

local function friendMissing()
    return UnitHealthMissing(combos.friendly)
end

local function atLeast(made, asked, label, value, least, want)
    local question = combos.questions[label]
    if not question then
        question = xiv.Hidden.question(value, combos.TRUST)
        question.least = least - combos.TRUST
        combos.questions[label] = question
    end
    if not combos.asking[question] then
        combos.asking[question] = true
        asked[#asked + 1] = question
    end
    made.answers[#made.answers + 1] = { question = question, want = want }
end

local function compile(step, healing)
    local spell = combos.spells[step.spell]
    local range = C_Spell.GetSpellInfo(step.spell)
    local units = healing and combos.FRIENDS or combos.UNITS
    local made = { key = step.spell, swing = spell.swing, recast = spell.recast, channel = spell.channel, behind = needsBack(spell),
        positional = spell.behind, enemies = 0, points = 0, checks = {}, answers = {}, others = {},
        picky = spell.picky and range ~= nil and range.maxRange > 0, far = range ~= nil and range.maxRange > combos.MELEE, keepsAway = range ~= nil and range.minRange > 0 }
    for _, when in ipairs(step) do
        local is, count = when.is, when.count
        if is == WHEN.TARGET_LACKS then
            local check = auraCheck(step, when, units, false, false)
            if when.aura == nil and not healing then
                check.left = math.max(check.left or 0, range ~= nil and range.castTime / 1000 or 0)
                made.lingers = true
            end
            made.checks[#made.checks + 1] = check
        elseif is == WHEN.TARGET_HAS then
            made.checks[#made.checks + 1] = auraCheck(step, when, units, true, false)
        elseif is == WHEN.TARGET_NONE then
            made.checks[#made.checks + 1] = auraCheck(step, when, units, false, true)
            made.lingers = true
        elseif is == WHEN.YOU_LACK then
            made.checks[#made.checks + 1] = auraCheck(step, when, nil, false, false)
        elseif is == WHEN.YOU_HAVE then
            made.checks[#made.checks + 1] = auraCheck(step, when, nil, true, false)
        elseif is == WHEN.YOU_NONE and spell.totem then
            made.totem = spell.totem
        elseif is == WHEN.YOU_NONE then
            made.checks[#made.checks + 1] = auraCheck(step, when, nil, false, true)
        elseif is == WHEN.ENEMIES or is == WHEN.POINTS or is == WHEN.DYING or is == WHEN.NEAR or is == WHEN.BEYOND then
            made[is] = count
        elseif is == WHEN.KILLS then
            combos.weighs = combos.weighs + 1
            made.kills = combos.weighs
        elseif is == WHEN.HEALTH or is == WHEN.HEALTH_UNDER then
            if healing then
                atLeast(made, combos.friendAsked, "friend " .. count, friendShare, count, is == WHEN.HEALTH)
            else
                made[is] = count
                combos.follows = true
            end
        elseif is == WHEN.YOUR_HEALTH or is == WHEN.YOUR_HEALTH_UNDER then
            atLeast(made, combos.asked, "you " .. count, yourShare, count, is == WHEN.YOUR_HEALTH)
        elseif is == WHEN.POWER or is == WHEN.POWER_UNDER then
            atLeast(made, combos.asked, "power " .. when.power .. " " .. count, powerOf(when.power), count, is == WHEN.POWER)
        elseif is == WHEN.READY or is == WHEN.COOLING then
            made.others[#made.others + 1] = { key = when.aura, want = is == WHEN.READY }
        elseif is == WHEN.FITS then
            made.fits = true
            combos.fitting[step.spell] = true
        elseif is == WHEN.HELD or is == WHEN.FREE then
            made.held = is == WHEN.HELD
            combos.watchesControl = true
        else
            made[is] = true
        end
    end
    combos.follows = combos.follows or made.lingers or made.kills ~= nil or made.dying ~= nil
    return made
end

local function counts(step)
    if step.hide or combos.behind == BEHIND.NEVER and needsBack(combos.spells[step.spell]) then
        return false
    end
    for _, when in ipairs(step) do
        if when.is == WHEN.TALENT and not C_SpellBook.IsSpellKnown(when.spell)
            or when.is == WHEN.UNLEARNED and combos.known(when.aura) then
            return false
        end
    end
    return true
end

local function compiled(steps, healing)
    local out = {}
    for _, step in ipairs(steps) do
        if counts(step) then
            out[#out + 1] = compile(step, healing)
        end
    end
    return out
end

local function readBonus()
    combos.bonus = xiv.ask(GetSpellBonusHealing) or combos.bonus
end

local function readList()
    local book = xiv.ComboBook
    combos.short, combos.steps, combos.order = {}, {}, {}
    combos.weighs, combos.follows, combos.watchesControl = 0, false, false
    combos.behind = xiv.setting("xhbComboBehind")
    combos.role = xiv.role()
    combos.skipsCasts = xiv.setting("xhbComboMoving")
    combos.touch = findTouch()
    xiv.Talents.read()
    readBonus()
    combos.asked, combos.friendAsked, combos.asking = {}, {}, {}
    wipe(combos.fitting)
    wipe(combos.watched)
    wipe(combos.held)
    wipe(combos.fragile)

    combos.openers = compiled(book.steps("prepull"), false)
    combos.healing = compiled(book.steps("heal"), true)
    local turned = false
    for _, step in ipairs(compiled(book.steps("priority"), false)) do
        local steps = step.short and combos.short or combos.steps
        steps[#steps + 1] = step
        turned = turned or step.behind
    end

    for _, unit in ipairs(combos.UNITS) do
        if combos.watchesControl or turned and combos.behind == BEHIND.AUTO then
            combos.held[unit] = watch(controlLight(unit))
        end
        combos.fragile[unit] = watch(fragileLight(unit))
    end
    if combos.follows then
        xiv.TargetHealth.reserve(combos.weighs)
    end
end

local function relight()
    xiv.CrossbarView.relight()
end

local function spot(unit)
    local y, x = UnitPosition(unit)
    if type(y) ~= "number" or xiv.isSecret(y) or xiv.isSecret(x) then
        return nil, nil
    end
    return y, x
end

local function within(unit, yards)
    return xiv.ask(C_Item.IsItemInRange, combos.ITEMS[yards], unit)
end

local function touches(unit)
    if combos.touch then
        return xiv.ask(C_Spell.IsSpellInRange, combos.touch, unit)
    end
    return xiv.ask(C_SwingTimer.IsTargetWithinSwingRange, 0)
end

local function reaches(unit, yards)
    if yards == combos.TOUCH then
        return touches(unit)
    end
    return within(unit, yards)
end

local function count(near)
    local me, target, all = 0, 0, 0
    local ty, tx = nil, nil
    if near then
        ty, tx = spot(near)
    end

    local reach = combos.NEAR * combos.NEAR
    for index = 1, combos.PLATES do
        local unit = combos.plates[index]
        if UnitExists(unit) and UnitCanAttack("player", unit) and UnitAffectingCombat(unit) and not UnitIsDead(unit) then
            all = all + 1
            if within(unit, combos.NEAR) ~= false then
                me = me + 1
            end
            local uy, ux = spot(unit)
            if not ty or not uy or (uy - ty) ^ 2 + (ux - tx) ^ 2 <= reach then
                target = target + 1
            end
        end
    end
    combos.nearMe, combos.nearTarget, combos.fightingFoes = me, target, all
end

local function foe(unit)
    return UnitExists(unit) and UnitCanAttack("player", unit) and not UnitIsDead(unit)
end

function combos.aim()
    if UnitExists("target") then
        return foe("target") and "target" or nil
    end
    return foe("softenemy") and "softenemy" or nil
end

local function ally(unit)
    return UnitExists(unit) and UnitCanAssist("player", unit) and not UnitIsDeadOrGhost(unit)
end

function combos.friend()
    if UnitExists("target") and not UnitCanAttack("player", "target") then
        return ally("target") and "target" or nil
    end
    if ally("softfriend") then
        return "softfriend"
    end
    return combos.fighting and "player" or nil
end

local function forgetFriend()
    for _, question in ipairs(combos.friendAsked) do
        question.over = nil
    end
    for _, question in pairs(combos.missing) do
        question.over = nil
    end
    xiv.Hidden.restart()
end

local function engaged(unit)
    return combos.fighting or UnitAffectingCombat(unit)
end

local function follow()
    local unit = combos.on and combos.follows and combos.aim() or nil
    xiv.TargetHealth.follow(unit and engaged(unit) and unit or nil)
    local friend = combos.ticker and #combos.healing > 0 and combos.friend() or nil
    if friend ~= combos.friendly then
        combos.friendly = friend
        forgetFriend()
    end
    xiv.Hidden.turn(combos.asker, combos.ticker ~= nil and (#combos.asked > 0 or friend ~= nil))
end

local function tick()
    count(combos.aim())
    follow()
    relight()
end

local function wake()
    local want = combos.on and (combos.fighting or combos.aim() ~= nil or #combos.healing > 0 and combos.friend() ~= nil)
    if want == (combos.ticker ~= nil) then
        follow()
        return
    end
    if want then
        combos.ticker = C_Timer.NewTicker(combos.EVERY, tick)
        tick()
        return
    end
    combos.ticker:Cancel()
    combos.ticker = nil
    follow()
    relight()
end

local function onAttribute(_, name, value)
    if name ~= "xiv-found" then
        return
    end
    combos.found, combos.before = combos.before, combos.found
    wipe(combos.found)
    if value then
        local now = GetTime()
        for index in value:gmatch("%d+") do
            local light = tonumber(index)
            combos.found[light] = true
            if not combos.before[light] and now - (combos.changed[combos.lights[light].unit] or -math.huge) > combos.SETTLES then
                combos.appeared[light] = now
            end
        end
    end
    relight()
end

function combos.apply()
    local frame = combos.frame
    assert(not InCombatLockdown())

    local on = xiv.setting("xhbCombo") and true or false
    if not on and not combos.on then
        return
    end
    combos.on = on
    if combos.on then
        readList()
        for index, light in ipairs(combos.order) do
            frame:SetAttribute("xiv-watch-" .. index, light)
        end
        frame:SetAttribute("xiv-watched", #combos.order)
        RegisterStateDriver(frame, "xivlook", LOOK_WHILE .. (#combos.healing > 0 and LOOK_AT_FRIENDS or "") .. "rest")
    else
        wipe(combos.watched)
        UnregisterStateDriver(frame, "xivlook")
        frame:SetAttribute("xiv-watched", 0)
        frame:SetAttribute("xiv-found", nil)
    end
    for index, light in ipairs(combos.lights) do
        light.container:SetEnabled(combos.watched[index] == true)
        combos.changed[light.unit] = GetTime()
    end
    wipe(combos.appeared)
    wake()
end

function combos.build()
    local frame = CreateFrame("Frame", "XIVForeverCombos", UIParent, "SecureHandlerStateTemplate")
    frame:SetAttribute("_onstate-xivlook", LOOK)
    frame:SetAttribute("xiv-watched", 0)
    frame:HookScript("OnAttributeChanged", onAttribute)
    combos.frame = frame
    combos.plates = {}
    for index = 1, combos.PLATES do
        combos.plates[index] = "nameplate" .. index
    end
    combos.party, combos.raid = {}, {}
    for index = 1, combos.GROUP do
        combos.party[index], combos.raid[index] = "party" .. index, "raid" .. index
    end
    for _, item in pairs(combos.ITEMS) do
        C_Item.RequestLoadItemDataByID(item)
    end
    readSpells()
end

local function who(unit)
    return xiv.ask(UnitGUID, unit) or unit
end

local function castsOn(check, unit)
    if check.onYou then
        return combos.mine
    end
    return combos.casts[who(unit)] or NOTHING
end

local function justCast(casts, key, now)
    local at = casts[key]
    return at ~= nil and now - at < combos.LANDS
end

local function landing(check, unit, now)
    if check.least > 1 then
        return false
    end
    local casts = castsOn(check, unit)
    local casting = (check.onYou or combos.sentTo == who(unit)) and combos.casting or nil
    for _, key in ipairs(check.keys) do
        if key == casting or justCast(casts, key, now) then
            return true
        end
    end
    return false
end

local function running(check, light, unit, now)
    if not check.left or check.left == 0 then
        return false
    end
    local cast, appeared = castsOn(check, unit)[check.from], combos.appeared[light]
    local lasts = check.lasts or combos.lengths[check.from] or check.usual
    if not lasts or not cast and not appeared then
        return false
    end
    local left = math.max(cast or appeared, appeared or cast) + lasts - now
    return left <= check.left and left > -combos.LATE
end

local function passes(check, step, unit, now)
    local light = check.lights[check.onYou and "player" or unit]
    if not light then
        return false
    end
    local found = combos.found[light] == true
    if check.want then
        return found and not (check.least > 1 and combos.casting == step.key)
    end
    return (not found or running(check, light, unit, now)) and not landing(check, unit, now)
end

local function boss(unit)
    return unit ~= nil and (UnitIsBossMob(unit) or UnitClassification(unit) == "worldboss"
        or C_InstanceEncounter.IsEncounterInProgress())
end

local function elite(unit)
    return unit ~= nil and (combos.ELITES[UnitClassification(unit)] == true or boss(unit))
end

local function totemStands(slot)
    for button in TotemFrame.totemPool:EnumerateActive() do
        if button.slot == slot then
            return button:IsShown()
        end
    end
    return false
end

local function holdsFoe(member, unit)
    local threat = xiv.ask(UnitThreatSituation, member, unit)
    return threat ~= nil and threat >= combos.TANKING
end

local function attacksYou(unit)
    if UnitIsPlayer(unit) then
        return xiv.ask(UnitIsUnit, combos.AIMS_AT[unit], "player") == true
    end
    return holdsFoe("player", unit)
end

local function tankHolds(unit)
    local members = IsInRaid() and combos.raid or combos.party
    for index = 1, GetNumGroupMembers() do
        if UnitGroupRolesAssigned(members[index]) == "TANK" and holdsFoe(members[index], unit) then
            return true
        end
    end
    return false
end

local function guards()
    local role = UnitGroupRolesAssigned("player")
    if role == "NONE" then
        return combos.role == "TANK" or combos.GUARDS[xiv.ask(GetShapeshiftFormID)] == true
    end
    return role == "TANK"
end

local function lost(unit)
    if not IsInGroup() or not guards() or UnitIsPlayer(unit) or not UnitAffectingCombat(unit) or attacksYou(unit) then
        return false
    end
    local victim = combos.AIMS_AT[unit]
    if not xiv.ask(UnitPlayerOrPetInParty, victim) and not xiv.ask(UnitPlayerOrPetInRaid, victim) then
        return false
    end
    return not tankHolds(unit)
end

local function faces(unit, now)
    if now - combos.refusedAt < combos.REFUSED then
        return true
    end
    if not unit or combos.found[combos.held[unit]] then
        return false
    end
    return attacksYou(unit)
end

local function kills(step, spell, points)
    local health = xiv.TargetHealth
    health.weigh(step.kills, xiv.Hits.expect(spell, points))
    return health.dies(step.kills)
end

local function lastsUnder(seconds)
    local left = xiv.TargetHealth.left
    return left ~= nil and left < seconds
end

local function recasting(spell)
    local cooldown = C_Spell.GetSpellCooldown(spell)
    return cooldown.isActive and not cooldown.isOnGCD
end

local function stands(step, unit)
    if step.boss and not boss(unit) or step.elite and not elite(unit) then
        return false
    end
    if step.near and (not unit or reaches(unit, step.near) ~= true) then
        return false
    end
    if step.beyond and (not unit or reaches(unit, step.beyond) ~= false) then
        return false
    end
    if step.held ~= nil and (not unit or step.held ~= (combos.found[combos.held[unit]] == true)) then
        return false
    end
    if step.onYou and not (unit and attacksYou(unit)) or step.lost and not (unit and lost(unit)) then
        return false
    end
    local percent = xiv.TargetHealth.percent
    if step.health and percent and percent < step.health then
        return false
    end
    return not step.healthUnder or percent ~= nil and percent < step.healthUnder
end

local function holds(step, spell, unit, points, now)
    if step.points > points then
        return false
    end
    if step.enemies > 0 and step.enemies > (step.far and combos.nearTarget or combos.nearMe) then
        return false
    end
    if step.moving and not IsPlayerMoving() or step.still and IsPlayerMoving() or step.group and not IsInGroup() then
        return false
    end
    if not stands(step, unit) then
        return false
    end
    if step.totem and (justCast(combos.mine, step.key, now) or totemStands(step.totem)) then
        return false
    end
    if step.behind and combos.behind == BEHIND.AUTO and faces(unit, now) or step.lingers and lastsUnder(combos.WORTH) then
        return false
    end
    if step.dying and not lastsUnder(step.dying) or step.kills and not kills(step, spell, points) then
        return false
    end
    for _, answer in ipairs(step.answers) do
        if answer.question.over ~= answer.want then
            return false
        end
    end
    for _, other in ipairs(step.others) do
        local onBar = combos.onBar[other.key]
        if other.want ~= (onBar ~= nil and not recasting(onBar)) then
            return false
        end
    end
    for _, check in ipairs(step.checks) do
        if not passes(check, step, unit, now) then
            return false
        end
    end
    return true
end

local function spent(step, spell, now)
    return recasting(spell) or step.recast and (combos.casting == step.key or justCast(combos.mine, step.key, now))
end

local function standing(step, spell, unit, now)
    if spent(step, spell, now) or step.swing and C_Spell.IsCurrentSpell(spell) then
        return nil
    end
    local harmful = C_Spell.IsSpellHarmful(spell)
    if harmful then
        if not unit then
            return nil
        end
        if not step.positional and combos.found[combos.fragile[unit]] and combos.fightingFoes > 1 then
            return nil
        end
    end
    local usable, lacking = C_Spell.IsSpellUsable(spell)
    if not usable and (not lacking or xiv.PROC_USABLE[spell]) then
        return nil
    end
    local reach = harmful and C_Spell.IsSpellInRange(spell, unit)
    if reach == nil and step.picky then
        return nil
    end
    if harmful and reach == false then
        if step.keepsAway and within(unit, combos.CLOSE) or combos.shoots and not step.far then
            return nil
        end
        return combos.FAR
    end
    return usable and combos.READY or combos.POOR
end

local function needsToStand(step, spell)
    return step.channel or C_Spell.GetSpellInfo(spell).castTime > 0
end

local function refill(unit, points, now)
    for _, step in ipairs(combos.short) do
        local spell = combos.onBar[step.key]
        if spell and holds(step, spell, unit, points, now) and standing(step, spell, unit, now) == combos.READY then
            return step.key
        end
    end
    return nil
end

local function firstOf(steps, unit, points, now, refills)
    local waits = UnitPowerType("player") ~= combos.MANA
    local moving = combos.skipsCasts and IsPlayerMoving()
    local ready, planted, poor, far = nil, nil, nil, nil
    for _, step in ipairs(steps) do
        local spell = combos.onBar[step.key]
        if spell and holds(step, spell, unit, points, now) then
            local state = standing(step, spell, unit, now)
            if state == combos.READY then
                if not moving or not needsToStand(step, spell) then
                    ready = step.key
                    break
                end
                planted = planted or step.key
            elseif state == combos.POOR and not poor then
                poor = step.key
                if waits then
                    break
                end
            elseif state == combos.FAR then
                far = far or step.key
            end
        end
    end
    if poor then
        return refills and refill(unit, points, now) or ready or planted or poor
    end
    return ready or planted or far
end

local function nextHit(unit, points, now)
    local stealthed = IsStealthed()
    if not stealthed and combos.fighting then
        return firstOf(combos.steps, unit, points, now, true)
    end
    local opener = firstOf(combos.openers, unit, points, now, false)
    if opener or stealthed or not UnitAffectingCombat(unit) then
        return opener
    end
    return firstOf(combos.steps, unit, points, now, true)
end

function combos.amountOf(spell)
    local heal = xiv.HEAL_SPELLS[spell]
    local level, share = UnitLevel("player"), 1
    if heal.maxLevel > 0 then
        share = math.max(combos.LEAST_SHARE, math.min(1, (heal.maxLevel + combos.KEEPS - level) / combos.FADES))
        level = math.min(level, heal.maxLevel)
    end
    local amount = heal.base + heal.perLevel * math.max(0, level - heal.baseLevel) + heal.power * share * combos.bonus
    return xiv.Talents.heals(combos.keyOf[spell], amount)
end

local function missingAtLeast(spell)
    local question = combos.missing[spell]
    if not question then
        question = xiv.Hidden.question(friendMissing, 1)
        combos.missing[spell] = question
    end
    return question.over
end

local function largestFit(step)
    local best, most = nil, 0
    for _, spell in ipairs(combos.spells[step.key].ranks) do
        if combos.heals[spell] and missingAtLeast(spell) then
            local amount = combos.amountOf(spell)
            if amount > most then
                best, most = spell, amount
            end
        end
    end
    return best
end

local function heals(step, spell, friend, now)
    if C_Spell.IsSpellHarmful(spell) and combos.aim() or C_Spell.IsSpellInRange(spell, friend) == false then
        return false
    end
    return C_Spell.IsSpellUsable(spell) and not spent(step, spell, now)
end

local function nextHeal(friend, points, now)
    local moving = combos.skipsCasts and IsPlayerMoving()
    local key, exact = nil, nil
    for _, step in ipairs(combos.healing) do
        local spell = combos.onBar[step.key]
        if spell and step.fits then
            spell = largestFit(step)
        end
        if spell and heals(step, spell, friend, now) and holds(step, spell, friend, points, now) then
            if not moving or not needsToStand(step, spell) then
                return step.key, step.fits and spell or nil
            end
            if not key then
                key, exact = step.key, step.fits and spell or nil
            end
        end
    end
    return key, exact
end

local function healsFirst()
    local role = UnitGroupRolesAssigned("player")
    return role == "HEALER" or role == "NONE" and combos.role == "HEALER"
end

function combos.next(onBar, onBarHeals)
    if not combos.on then
        return nil, nil
    end
    combos.onBar, combos.heals = onBar, onBarHeals
    local unit = combos.aim()
    local now = GetTime()
    local points = xiv.ask(GetComboPoints, "player", unit or "target") or 0

    if combos.friendly and (not unit or healsFirst()) then
        local key, exact = nextHeal(combos.friendly, points, now)
        if key then
            return key, exact
        end
    end
    if not unit and (not combos.fighting or UnitExists("target")) then
        return nil, nil
    end
    return nextHit(unit, points, now), nil
end

local function askAll()
    for _, question in ipairs(combos.asked) do
        xiv.Hidden.ask(question, question.least)
    end
    if not combos.friendly or not UnitExists(combos.friendly) then
        return
    end
    for _, question in ipairs(combos.friendAsked) do
        xiv.Hidden.ask(question, question.least)
    end
    for spell in pairs(combos.heals) do
        if combos.fitting[combos.keyOf[spell]] and combos.missing[spell] then
            xiv.Hidden.ask(combos.missing[spell], math.max(0, math.floor(combos.amountOf(spell) + combos.pending) - 1))
        end
    end
end

local function onAnswers(_, changed)
    if changed then
        relight()
    end
end

combos.asker = xiv.Hidden.asker(askAll, onAnswers)

local function refreshUnit(unit)
    if not combos.on then
        return
    end
    combos.changed[unit] = GetTime()
    for index, light in ipairs(combos.lights) do
        if light.unit == unit then
            light.container:UpdateAllAuras()
            combos.appeared[index] = nil
        end
    end
    combos.casts[unit] = nil
    if combos.sentTo == unit then
        combos.sentTo = nil
    end
    if combos.friendly == unit then
        forgetFriend()
    end
    if unit == "target" or unit == "softenemy" and not UnitExists("target") then
        combos.refusedAt = -math.huge
        if combos.follows then
            xiv.TargetHealth.reset()
        end
    end
    wake()
end

local function onRefusal(_, _, message)
    if combos.on and not xiv.isSecret(message) and message == SPELL_FAILED_NOT_BEHIND then
        combos.refusedAt = GetTime()
        relight()
    end
end

local function onTalents()
    if combos.on then
        xiv.Crossbar.refresh()
    end
end

xiv.on("PLAYER_TARGET_CHANGED", function() refreshUnit("target") end)
xiv.on("PLAYER_SOFT_ENEMY_CHANGED", function() refreshUnit("softenemy") end)
xiv.on("PLAYER_SOFT_FRIEND_CHANGED", function() refreshUnit("softfriend") end)
xiv.on("UI_ERROR_MESSAGE", onRefusal)
xiv.on("TRAIT_CONFIG_UPDATED", onTalents)
xiv.on("PLAYER_TALENT_UPDATE", onTalents)
xiv.on("SPELL_POWER_CHANGED", readBonus)

local function onFight(fighting)
    combos.fighting = fighting
    if not fighting then
        readBonus()
        wipe(combos.casts)
        wipe(combos.mine)
    end
    wake()
    if combos.on and not fighting then
        xiv.Hits.fightOver()
    end
end

local function onSent(spell)
    combos.sentKey = combos.keyOf[spell]
    combos.sentPoints = xiv.ask(GetComboPoints, "player", combos.aim() or "target") or 0
    local unit = C_Spell.IsSpellHarmful(spell) and combos.aim() or combos.friend()
    combos.sentTo = unit and who(unit) or nil
    xiv.Hits.onSent(spell, combos.sentPoints)
end

local function onDone(spell, key)
    local now = GetTime()
    local points = combos.sentKey == key and combos.sentPoints or 0
    combos.mine[key] = now
    if combos.sentKey == key and combos.sentTo then
        combos.casts[combos.sentTo] = combos.casts[combos.sentTo] or {}
        combos.casts[combos.sentTo][key] = now
    end
    local lasts = xiv.EFFECT_SECONDS[spell]
    combos.lengths[key] = lasts and xiv.Talents.lasts(key, lasts + (xiv.EFFECT_SECONDS_PER_POINT[spell] or 0) * points)
    xiv.Hits.onCast(spell)
end

local events = CreateFrame("Frame")
combos.events = events
for _, event in ipairs({ "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_SUCCEEDED", "UNIT_SPELLCAST_STOP",
    "UNIT_SPELLCAST_FAILED", "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_SENT" }) do
    events:RegisterUnitEvent(event, "player")
end
for _, event in ipairs({ "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "PLAYER_STARTED_MOVING", "PLAYER_STOPPED_MOVING" }) do
    events:RegisterEvent(event)
end
events:SetScript("OnEvent", function(_, event, _, _, spell, sent)
    if event == "PLAYER_REGEN_DISABLED" or event == "PLAYER_REGEN_ENABLED" then
        onFight(event == "PLAYER_REGEN_DISABLED")
        return
    end
    if not combos.on then
        return
    end
    if event == "PLAYER_STARTED_MOVING" or event == "PLAYER_STOPPED_MOVING" then
        if combos.ticker then
            relight()
        end
        return
    end
    if event == "UNIT_SPELLCAST_SENT" then
        if not xiv.isSecret(sent) then
            onSent(sent)
        end
        return
    end

    local key = not xiv.isSecret(spell) and combos.keyOf[spell] or nil
    if event == "UNIT_SPELLCAST_START" then
        combos.casting = key
        combos.pending = key and xiv.HEAL_SPELLS[spell] and combos.amountOf(spell) or 0
    elseif key == combos.casting then
        combos.casting, combos.pending = nil, 0
    end
    if event == "UNIT_SPELLCAST_SUCCEEDED" and key then
        onDone(spell, key)
    end
    relight()
end)
