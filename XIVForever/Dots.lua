local _, xiv = ...

local dots = {}
xiv.Dots = dots

dots.WINDOW = 0.45
dots.ANCHORED = 0.3
dots.TRAVEL = 1.5
dots.OUTCOME = 0.4
dots.LOOKBACK = 0.25
dots.SENT_FOR = 10
dots.MISSES = 2
dots.UPKEEP = 0.2
dots.RAMP = { 0.5, 1, 1.5 }
dots.PHYSICAL = 1
dots.SCHOOLS = 7
dots.CRITICAL = "CRITICAL"
dots.AVOIDS = { MISS = true, RESIST = true, IMMUNE = true, EVADE = true, REFLECT = true, DODGE = true, PARRY = true,
    DEFLECT = true }
dots.LANDS = { WOUND = true, ABSORB = true, RESIST = true }
dots.AIMS = { "target", "mouseover", "focus", "softenemy" }
dots.CRIT = { spell = 1.5, melee = 2 }
dots.LEARN = { ticks = 3, low = 0.5, high = 2.5, weight = 20, tries = 20, wait = 0.5 }
dots.SHADE = { 0, 0, 0, 0.5 }
dots.CAST_EVENTS = { "UNIT_SPELLCAST_SENT", "UNIT_SPELLCAST_SUCCEEDED", "UNIT_SPELLCAST_FAILED",
    "UNIT_SPELLCAST_INTERRUPTED" }
dots.WORLD_EVENTS = { "PLAYER_REGEN_ENABLED", "NAME_PLATE_UNIT_REMOVED" }

dots.byMob = {}
dots.sent = {}
dots.watchers = {}
dots.wanted = {}
dots.tally = {}
dots.pending = nil
dots.listening = false
dots.hearing = false
dots.ticker = nil
dots.avoid = { key = nil, school = 0, at = -math.huge }

local events = CreateFrame("Frame")

local function saved()
    local db = xiv.charDB()
    if type(db.dots) ~= "table" then
        db.dots = { factors = {}, weights = {}, extra = {} }
    end
    return db.dots
end

dots.saved = saved

local AIMED = {}
for _, unit in ipairs(dots.AIMS) do
    AIMED[unit] = true
end

function dots.keyOf(unit)
    local guid = UnitGUID(unit)
    if type(guid) == "nil" then
        return nil
    end
    if not xiv.isSecret(guid) then
        return guid
    end
    if string.sub(unit, 1, 9) == "nameplate" then
        return unit
    end
    if not AIMED[unit] then
        return nil
    end
    local plate = C_NamePlate.GetNamePlateForUnit(unit)
    if plate then
        return plate:GetUnit()
    end
    return nil
end

function dots.watch(fn)
    dots.watchers[#dots.watchers + 1] = fn
end

local function changed(key)
    for _, fn in ipairs(dots.watchers) do
        fn(key)
    end
end

local function hasSchool(mask, index)
    return bit.band(mask, bit.lshift(1, index - 1)) ~= 0
end

function dots.power(school)
    local best = 0
    for index = 2, dots.SCHOOLS do
        if hasSchool(school, index) then
            best = math.max(best, xiv.ask(GetSpellBonusDamage, index) or 0)
        end
    end
    return best
end

function dots.critShare(school)
    if school == dots.PHYSICAL then
        return (xiv.ask(GetCritChance) or 0) / 100 * (dots.CRIT.melee - 1)
    end
    local best = 0
    for index = 2, dots.SCHOOLS do
        if hasSchool(school, index) then
            best = math.max(best, xiv.ask(GetSpellCritChance, index) or 0)
        end
    end
    return best / 100 * (dots.CRIT.spell - 1)
end

local function sizeOf(spell, points)
    local level = UnitLevel("player")
    if spell.maxLevel > 0 then
        level = math.min(level, spell.maxLevel)
    end
    local grown = spell.perLevel * math.max(0, level - spell.baseLevel)
    return spell.tick + spell.perPoint * points + grown + spell.power * dots.power(spell.school)
end

local function ramp(dot, index)
    if not dot.spell.ramp then
        return 1
    end
    return dots.RAMP[math.min(#dots.RAMP, math.floor((index - 1) * #dots.RAMP / dot.ticks) + 1)]
end

local function remaining(dot)
    local share = 0
    for index = dot.done + 1, dot.ticks do
        share = share + ramp(dot, index)
    end
    return share * dot.size * dot.stacks
end

function dots.left(key)
    local mob = dots.byMob[key]
    if not mob then
        return 0
    end
    local total = 0
    for _, dot in pairs(mob) do
        if not dot.doubtful or dot.seen > 0 then
            total = total + remaining(dot)
        end
    end
    return math.floor(total + 0.5)
end

local function tallyOf(spell)
    local t = dots.tally[spell.aura]
    if not t then
        t = { spells = { [spell.aura] = true }, ticks = 0, count = 0, hits = 0, clean = true }
        dots.tally[spell.aura] = t
    end
    return t
end

local function upkeep()
    dots.upkeep(GetTime())
end

local function hear(on)
    if on == dots.hearing then
        return
    end
    dots.hearing = on
    if on then
        events:RegisterEvent("UNIT_COMBAT")
        dots.ticker = C_Timer.NewTicker(dots.UPKEEP, upkeep)
        return
    end
    events:UnregisterEvent("UNIT_COMBAT")
    dots.ticker:Cancel()
    dots.ticker = nil
end

local function finisher(spell)
    return spell.perPoint > 0 or spell.pointTicks > 0
end

local function pointsFor(spell)
    if not finisher(spell) then
        return 0
    end
    return math.max(1, xiv.ask(GetComboPoints, "player", "target") or 1)
end

local function aimedAt(name)
    if type(name) ~= "string" or xiv.isSecret(name) or name == "" then
        return "target"
    end
    for _, unit in ipairs(dots.AIMS) do
        if xiv.ask(UnitName, unit) == name then
            return unit
        end
    end
    return "target"
end

function dots.onSent(name, guid, spellID)
    local spell = xiv.DOT_SPELLS[spellID]
    if not spell then
        return
    end
    dots.sent[guid] = { key = dots.keyOf(aimedAt(name)), points = pointsFor(spell), at = GetTime() }
    hear(true)
end

function dots.onStopped(guid)
    dots.sent[guid] = nil
end

local function newDot(spell, key, points, now, before)
    local store = saved()
    local base = sizeOf(spell, points)
    local dot = { spell = spell, key = key, points = points, base = base,
        size = base * (store.factors[spell.aura] or 1),
        ticks = spell.ticks + spell.pointTicks * points + (store.extra[spell.aura] or 0),
        stacks = 1, done = 0, seen = 0, last = 0, misses = 0, start = now, old = nil, doubtful = false,
        blind = false, ended = false, fedAt = -1, fedBy = nil, plain = 0, plainSum = 0 }
    if before then
        dot.stacks = math.min(before.stacks + 1, spell.stacks)
        if before.seen > 0 then
            dot.old = before.start
        end
    end
    return dot
end

local function outcomeWindow(dot)
    if dot.spell.flies then
        return dots.OUTCOME + dots.TRAVEL
    end
    return dots.OUTCOME
end

local function fits(dot, school, sameFrame)
    if school == dot.spell.school then
        return true
    end
    return sameFrame and school == dots.PHYSICAL
end

local function takeBack(pending)
    local dot = pending.dot
    dots.pending = nil
    if dot.spell.school == dots.PHYSICAL then
        dot.doubtful = true
        changed(dot.key)
        return
    end
    local mob = dots.byMob[dot.key]
    if mob[dot.spell.aura] == dot then
        mob[dot.spell.aura] = pending.before
    end
    changed(dot.key)
end

local function confirm(pending)
    dots.pending = nil
    local spell = pending.dot.spell
    if spell.hit == 0 then
        return
    end
    local hit = spell.hit + spell.hitPower * dots.power(spell.school)
    local t = tallyOf(spell)
    t.hits = t.hits + hit * (1 + dots.critShare(spell.school))
end

function dots.onCast(guid, spellID)
    local spell = xiv.DOT_SPELLS[spellID]
    if not spell then
        return
    end
    local sent = dots.sent[guid]
    dots.sent[guid] = nil
    local key, points = nil, 0
    if sent then
        key, points = sent.key, sent.points
    else
        key, points = dots.keyOf("target"), pointsFor(spell)
    end
    local t = tallyOf(spell)
    t.spells[spellID] = true
    if not key then
        t.clean = false
        return
    end

    local now = GetTime()
    if dots.pending then
        confirm(dots.pending)
    end
    local mob = dots.byMob[key]
    if not mob then
        mob = {}
        dots.byMob[key] = mob
    end
    local before = mob[spell.aura]
    local dot = newDot(spell, key, points, now, before)
    mob[spell.aura] = dot
    local pending = { dot = dot, before = before, at = now }
    dots.pending = pending

    local a = dots.avoid
    if a.key == key and now - a.at <= dots.LOOKBACK and fits(dot, a.school, a.at == now) then
        takeBack(pending)
    end
    hear(true)
    changed(key)
end

local function avoided(key, school, now)
    local a = dots.avoid
    a.key, a.school, a.at = key, school, now
    local pending = dots.pending
    if not pending or pending.dot.key ~= key or now - pending.at > outcomeWindow(pending.dot) then
        return false
    end
    if not fits(pending.dot, school, now == pending.at) then
        return false
    end
    takeBack(pending)
    return true
end

local function slot(dot, now)
    local every = dot.spell.every
    if dot.seen == 0 then
        local index = dot.done + 1
        local late = now - (dot.start + index * every)
        local reach = dots.WINDOW
        if dot.spell.flies then
            reach = reach + dots.TRAVEL
        end
        if late >= -dots.WINDOW and late <= reach then
            return index, math.abs(late)
        end
        if dot.old and now > dot.start and late <= dots.WINDOW then
            local phase = (now - dot.old) % every
            local away = math.min(phase, every - phase)
            if away <= dots.ANCHORED then
                return index, away
            end
        end
        return nil, nil
    end
    local index = math.floor((now - dot.start) / every + 0.5)
    local away = math.abs(now - (dot.start + index * every))
    if index > dot.done and index <= dot.ticks + 1 and away <= dots.ANCHORED then
        return index, away
    end
    return nil, nil
end

local function counted(dot, index)
    local t = tallyOf(dot.spell)
    t.ticks = t.ticks + dot.base * ramp(dot, index) * dot.stacks
    t.count = t.count + 1
end

local function readable(dot, index, amount, flag)
    if xiv.isSecret(amount) or type(amount) ~= "number" or flag == dots.CRITICAL then
        return
    end
    dot.plain = dot.plain + 1
    dot.plainSum = dot.plainSum + amount / (ramp(dot, index) * dot.stacks)
    dot.size = dot.plainSum / dot.plain
    if dot.plain > 1 then
        saved().factors[dot.spell.aura] = dot.size / dot.base
    end
end

local function tick(dot, index, unit, now, amount, flag)
    dot.fedAt, dot.fedBy = now, unit
    for passed = dot.done + 1, index - 1 do
        counted(dot, passed)
    end
    counted(dot, index)
    if index > dot.ticks then
        dot.ticks = index
    end
    dot.done = index
    dot.last = index
    dot.seen = dot.seen + 1
    dot.misses = 0
    dot.start = now - index * dot.spell.every
    readable(dot, index, amount, flag)
end

local function landed(mob, key, unit, school, amount, flag)
    local now = GetTime()
    local best, bestIndex, bestAway = nil, nil, nil
    for _, dot in pairs(mob) do
        if dot.spell.school == school then
            if dot.fedAt == now then
                if dot.fedBy ~= unit then
                    return
                end
            else
                local index, away = slot(dot, now)
                if index and (not bestAway or away < bestAway) then
                    best, bestIndex, bestAway = dot, index, away
                end
            end
        end
    end
    if not best then
        return
    end
    tick(best, bestIndex, unit, now, amount, flag)
    changed(key)
end

function dots.onCombat(unit, action, flag, amount, school)
    if xiv.isSecret(unit) or xiv.isSecret(action) or xiv.isSecret(school) then
        return
    end
    local key = dots.keyOf(unit)
    if not key then
        return
    end
    if dots.AVOIDS[action] and avoided(key, school, GetTime()) then
        return
    end
    local mob = dots.byMob[key]
    if mob and dots.LANDS[action] then
        landed(mob, key, unit, school, amount, flag)
    end
end

local function tokenFor(key)
    for _, unit in ipairs(dots.AIMS) do
        if dots.keyOf(unit) == key then
            return unit
        end
    end
    for _, plate in ipairs(C_NamePlate.GetNamePlates()) do
        local unit = plate:GetUnit()
        if dots.keyOf(unit) == key then
            return unit
        end
    end
    return nil
end

local function lateness(dot)
    if dot.seen > 0 then
        return dots.ANCHORED
    end
    if dot.spell.flies then
        return dots.WINDOW + dots.TRAVEL
    end
    return dots.WINDOW
end

local function lapse(dot, key, now)
    local moved = false
    while not dot.ended and now > dot.start + (dot.done + 1) * dot.spell.every + lateness(dot) do
        moved = true
        if dot.done >= dot.ticks then
            dot.ended = true
            return moved
        end
        local unit = tokenFor(key)
        local t = tallyOf(dot.spell)
        if not unit then
            dot.blind = true
            t.clean = false
        elseif xiv.ask(UnitIsDead, unit) then
            dot.ended, dot.blind = true, true
            return moved
        else
            dot.misses = dot.misses + 1
            t.clean = false
            if dot.misses >= dots.MISSES then
                dot.ended = true
                return moved
            end
        end
        dot.done = dot.done + 1
    end
    return moved
end

local function finish(dot)
    if dot.seen == 0 or dot.blind then
        return
    end
    local spell = dot.spell
    local length = dot.last
    if dot.misses == 0 then
        length = dot.ticks
    end
    saved().extra[spell.aura] = math.max(0, length - spell.ticks - spell.pointTicks * dot.points)
end

function dots.upkeep(now)
    local pending = dots.pending
    if pending and now - pending.at > outcomeWindow(pending.dot) then
        confirm(pending)
    end
    for guid, sent in pairs(dots.sent) do
        if now - sent.at > dots.SENT_FOR then
            dots.sent[guid] = nil
        end
    end
    for key, mob in pairs(dots.byMob) do
        local moved = false
        for aura, dot in pairs(mob) do
            moved = lapse(dot, key, now) or moved
            if dot.ended then
                mob[aura] = nil
                finish(dot)
            end
        end
        if next(mob) == nil then
            dots.byMob[key] = nil
        end
        if moved then
            changed(key)
        end
    end
    if next(dots.byMob) == nil and next(dots.sent) == nil and not dots.pending then
        hear(false)
    end
end

local function meterTotals()
    local source = C_DamageMeter.GetCombatSessionSourceFromType(Enum.DamageMeterSessionType.Current,
        Enum.DamageMeterType.DamageDone, UnitGUID("player"))
    if xiv.isSecret(source) or xiv.isSecret(source.combatSpells) then
        return nil
    end
    local totals = {}
    for _, spell in ipairs(source.combatSpells) do
        local id, amount = spell.spellID, spell.totalAmount
        if xiv.isSecret(id) or xiv.isSecret(amount) then
            return nil
        end
        totals[id] = (totals[id] or 0) + amount
    end
    return totals
end

function dots.learn(tally, totals)
    local store = saved()
    local L = dots.LEARN
    for aura, t in pairs(tally) do
        if t.clean and t.count >= L.ticks then
            local total = 0
            for spellID in pairs(t.spells) do
                total = total + (totals[spellID] or 0)
            end
            local ratio = (total - t.hits) / t.ticks
            if ratio >= L.low and ratio <= L.high then
                local weight = math.min(store.weights[aura] or 0, L.weight)
                local old = store.factors[aura] or ratio
                store.factors[aura] = (old * weight + ratio * t.count) / (weight + t.count)
                store.weights[aura] = weight + t.count
            end
        end
    end
end

local function readMeter(done, tries)
    if InCombatLockdown() then
        return
    end
    local ok, totals = pcall(meterTotals)
    if ok and totals then
        done(totals)
        return
    end
    if tries > 0 then
        C_Timer.After(dots.LEARN.wait, function() readMeter(done, tries - 1) end)
    end
end

function dots.afterFight(done)
    if C_DamageMeter then
        C_Timer.After(dots.LEARN.wait, function() readMeter(done, dots.LEARN.tries) end)
    end
end

function dots.forget()
    for key in pairs(dots.byMob) do
        dots.byMob[key] = nil
    end
    for guid in pairs(dots.sent) do
        dots.sent[guid] = nil
    end
    dots.pending = nil
    changed(nil)
end

function dots.fightOver()
    local tally = dots.tally
    dots.tally = {}
    dots.forget()
    if next(tally) == nil then
        return
    end
    dots.afterFight(function(totals) dots.learn(tally, totals) end)
end

function dots.plateGone(unit)
    local key = dots.keyOf(unit)
    if not key or not dots.byMob[key] then
        return
    end
    if key == unit or xiv.ask(UnitIsDead, unit) then
        dots.byMob[key] = nil
        changed(key)
    end
end

events:SetScript("OnEvent", function(_, event, a, b, c, d, e)
    if event == "UNIT_COMBAT" then
        dots.onCombat(a, b, c, d, e)
    elseif event == "UNIT_SPELLCAST_SENT" then
        if not xiv.isSecret(c) and not xiv.isSecret(d) then
            dots.onSent(b, c, d)
        end
    elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
        if not xiv.isSecret(b) and not xiv.isSecret(c) then
            dots.onCast(b, c)
        end
    elseif event == "UNIT_SPELLCAST_FAILED" or event == "UNIT_SPELLCAST_INTERRUPTED" then
        if not xiv.isSecret(b) then
            dots.onStopped(b)
        end
    elseif event == "PLAYER_REGEN_ENABLED" then
        dots.fightOver()
    elseif event == "NAME_PLATE_UNIT_REMOVED" then
        dots.plateGone(a)
    end
end)

local function listen(on)
    if on == dots.listening then
        return
    end
    dots.listening = on
    if on then
        for _, event in ipairs(dots.CAST_EVENTS) do
            events:RegisterUnitEvent(event, "player")
        end
        for _, event in ipairs(dots.WORLD_EVENTS) do
            events:RegisterEvent(event)
        end
        return
    end
    for _, event in ipairs(dots.CAST_EVENTS) do
        events:UnregisterEvent(event)
    end
    for _, event in ipairs(dots.WORLD_EVENTS) do
        events:UnregisterEvent(event)
    end
    dots.tally = {}
    dots.forget()
    hear(false)
end

function dots.want(who, on)
    dots.wanted[who] = on or nil
    listen(next(dots.wanted) ~= nil)
end

function dots.newShade(clip, fill, width)
    local shade = CreateFrame("StatusBar", nil, clip)
    shade:SetPoint("TOPRIGHT", fill:GetStatusBarTexture(), "TOPRIGHT", 0, 0)
    shade:SetPoint("BOTTOMRIGHT", fill:GetStatusBarTexture(), "BOTTOMRIGHT", 0, 0)
    shade:SetWidth(width)
    shade:SetReverseFill(true)
    shade:SetStatusBarTexture(xiv.TargetBar.WHITE)
    local S = dots.SHADE
    shade:SetStatusBarColor(S[1], S[2], S[3], S[4])
    shade:SetMinMaxValues(0, 1)
    shade:SetValue(0)
    return shade
end

function dots.paint(shade, unit, key)
    shade:SetMinMaxValues(0, UnitHealthMax(unit))
    shade:SetValue(dots.left(key))
end
