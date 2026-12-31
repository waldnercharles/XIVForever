local _, xiv = ...

local hits = {}
xiv.Hits = hits

hits.ARMOR = 0.7
hits.LEARN = { low = 0.3, high = 2.5, weight = 20 }

hits.points = {}
hits.tally = {}

local function saved()
    local db = xiv.charDB()
    if type(db.hits) ~= "table" then
        db.hits = { factors = {}, weights = {} }
    end
    return db.hits
end

local function attackPower()
    local ok, base, more, less = pcall(UnitAttackPower, "player")
    if not ok or xiv.isSecret(base) then
        return 0
    end
    return base + more + less
end

local function plain(hit, points)
    local level = UnitLevel("player")
    if hit.maxLevel > 0 then
        level = math.min(level, hit.maxLevel)
    end
    local damage = hit.base + hit.perPoint * points + hit.perLevel * math.max(0, level - hit.baseLevel)
    if hit.school == xiv.Dots.PHYSICAL then
        return damage + hit.attack * points * attackPower()
    end
    return damage + hit.power * xiv.Dots.power(hit.school)
end

function hits.expect(spell, points)
    local hit = xiv.HIT_SPELLS[spell]
    local factor = saved().factors[hit.family]
    if not factor then
        factor = hit.school == xiv.Dots.PHYSICAL and hits.ARMOR or 1
    end
    return (plain(hit, points) - hit.spread) * factor
end

function hits.onSent(spell, points)
    if xiv.HIT_SPELLS[spell] then
        hits.points[spell] = points
    end
end

function hits.onCast(spell)
    local hit = xiv.HIT_SPELLS[spell]
    if not hit then
        return
    end
    local t = hits.tally[hit.family]
    if not t then
        t = { spells = {}, school = hit.school, sum = 0, count = 0 }
        hits.tally[hit.family] = t
    end
    t.spells[spell] = true
    t.sum = t.sum + plain(hit, hits.points[spell] or 0)
    t.count = t.count + 1
end

function hits.learn(tally, totals)
    local store, L = saved(), hits.LEARN
    for family, t in pairs(tally) do
        local total = 0
        for spell in pairs(t.spells) do
            total = total + (totals[spell] or 0)
        end
        local ratio = total / (t.sum * (1 + xiv.Dots.critShare(t.school)))
        if ratio >= L.low and ratio <= L.high then
            local weight = math.min(store.weights[family] or 0, L.weight)
            local old = store.factors[family] or ratio
            store.factors[family] = (old * weight + ratio * t.count) / (weight + t.count)
            store.weights[family] = weight + t.count
        end
    end
end

function hits.fightOver()
    local tally = hits.tally
    hits.tally = {}
    if next(tally) == nil then
        return
    end
    xiv.Dots.afterFight(function(totals) hits.learn(tally, totals) end)
end
