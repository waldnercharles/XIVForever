local _, xiv = ...

local health = {}
xiv.TargetHealth = health

health.BITS = 7
health.WINDOW = 8
health.SAMPLES = 48
health.SPAN = 1.5
health.DROP = 3

health.unit = nil
health.percent = nil
health.left = nil
health.limits = {}
health.doomed = {}
health.steady = nil
health.bits = {}
health.weights = {}
health.at = {}
health.shares = {}
health.first = 1
health.count = 0
health.asker = nil

local function newCurve(bit)
    local curve = C_CurveUtil.CreateCurve()
    curve:SetType(Enum.LuaCurveType.Step)
    for share = 0, 100 do
        curve:AddPoint(share / 100, bit and math.floor(share / bit) % 2 or 1)
    end
    return curve
end

local function shareThrough(curve)
    return function()
        return UnitHealthPercent(health.unit, true, curve)
    end
end

local function whole()
    return UnitHealth(health.unit)
end

local function ask()
    if not UnitExists(health.unit) then
        health.steady.over = nil
        return
    end
    xiv.Hidden.ask(health.steady, 0)
    for _, question in ipairs(health.bits) do
        xiv.Hidden.ask(question, 0)
    end
    for slot, question in ipairs(health.weights) do
        xiv.Hidden.ask(question, health.limits[slot])
    end
end

local function remember(now, share)
    if health.count == health.SAMPLES then
        health.first = health.first % health.SAMPLES + 1
        health.count = health.count - 1
    end
    local index = (health.first + health.count - 1) % health.SAMPLES + 1
    health.at[index], health.shares[index] = now, share
    health.count = health.count + 1
    while now - health.at[health.first] > health.WINDOW do
        health.first = health.first % health.SAMPLES + 1
        health.count = health.count - 1
    end
end

local function remaining(now, share)
    local span = now - health.at[health.first]
    local drop = health.shares[health.first] - share
    if span < health.SPAN or drop < health.DROP then
        return nil
    end
    return share * span / drop
end

local function heard(now)
    if not health.steady.over then
        health.percent, health.left = nil, nil
        wipe(health.doomed)
        return
    end
    local share, bit = 0, 1
    for _, question in ipairs(health.bits) do
        if question.over then
            share = share + bit
        end
        bit = bit * 2
    end
    health.percent = share
    remember(now, share)
    health.left = remaining(now, share)
    for slot, question in ipairs(health.weights) do
        health.doomed[slot] = not question.over and question.limit <= health.limits[slot]
    end
end

local function build()
    health.asker = xiv.Hidden.asker(ask, heard)
    health.steady = xiv.Hidden.question(shareThrough(newCurve(nil)), 1)
    for index = 1, health.BITS do
        health.bits[index] = xiv.Hidden.question(shareThrough(newCurve(2 ^ (index - 1))), 1)
    end
end

function health.reserve(slots)
    if not health.asker then
        build()
    end
    for slot = #health.weights + 1, slots do
        health.weights[slot] = xiv.Hidden.question(whole, 1)
        health.limits[slot] = 0
    end
end

function health.reset()
    health.percent, health.left = nil, nil
    health.first, health.count = 1, 0
    wipe(health.doomed)
    xiv.Hidden.restart()
end

function health.follow(unit)
    if unit == health.unit then
        return
    end
    health.unit = unit
    health.reset()
    xiv.Hidden.turn(health.asker, unit ~= nil)
end

function health.weigh(slot, damage)
    assert(health.weights[slot])
    local limit = math.max(0, math.floor(damage))
    health.limits[slot] = limit
    if limit < health.weights[slot].limit then
        health.doomed[slot] = false
    end
end

function health.dies(slot)
    return health.doomed[slot] == true
end
