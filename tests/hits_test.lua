local dir = arg[1]
local failed = false
local function check(what, ok)
    print((ok and "ok   " or "FAIL ") .. what)
    failed = failed or not ok
end
local function near(a, b) return math.abs(a - b) < 0.01 end

local db, after = {}, nil
local level, attack, power = 60, 1000, 200
UnitLevel = function() return level end
UnitAttackPower = function() return attack, 0, 0 end
local ns = { charDB = function() return db end, isSecret = function() return false end,
    Dots = { PHYSICAL = 1, power = function() return power end, critShare = function() return 0 end,
        afterFight = function(done) after = done end } }
assert(loadfile(dir .. "/ComboLists.lua"))("XIVForever", ns)
assert(loadfile(dir .. "/Hits.lua"))("XIVForever", ns)
local hits = ns.Hits

local EVISCERATE, FIRE_BLAST = 31016, 10199
local shipped = ns.HIT_SPELLS
ns.HIT_SPELLS = {
    [EVISCERATE] = { family = 2098, school = 1, base = 108, spread = 54, perPoint = 170, perLevel = 0, baseLevel = 60, maxLevel = 0, power = 0, attack = 0.0323 },
    [FIRE_BLAST] = { family = 2136, school = 4, base = 438, spread = 36.3447, perPoint = 0, perLevel = 3, baseLevel = 54, maxLevel = 59, power = 0.429, attack = 0 },
}
local five = 108 + 170 * 5 + 0.0323 * 5 * 1000
check("Eviscerate starts at its low roll through a guess at armor", near(hits.expect(EVISCERATE, 5), (five - 54) * 0.7))
check("each point adds to it", hits.expect(EVISCERATE, 3) < hits.expect(EVISCERATE, 4))
local blast = ns.HIT_SPELLS[FIRE_BLAST]
check("Fire Blast grows with level up to its cap and with spell power",
    near(hits.expect(FIRE_BLAST, 0), 438 - blast.spread + 3 * 5 + 0.429 * 200))
level = 54
check("and not under the level it's learned at", near(hits.expect(FIRE_BLAST, 0), 438 - blast.spread + 0.429 * 200))
level = 60

local function strike(points, times)
    for _ = 1, times do
        hits.onSent(EVISCERATE, points)
        hits.onCast(EVISCERATE)
    end
end
strike(5, 2)
hits.onCast(1752)
hits.fightOver()
after({ [EVISCERATE] = 2 * five * 0.5 })
check("a fight teaches what it really does", near(hits.expect(EVISCERATE, 5), (five - 54) * 0.5))
strike(5, 2)
hits.fightOver()
after({ [EVISCERATE] = 2 * five * 0.7 })
check("another fight counts as much as its casts", near(hits.expect(EVISCERATE, 5), (five - 54) * 0.6))
strike(5, 1)
hits.fightOver()
after({ [EVISCERATE] = 0 })
check("a fight of misses teaches nothing", near(hits.expect(EVISCERATE, 5), (five - 54) * 0.6))
after = nil
hits.fightOver()
check("a fight without finishers doesn't read the meter", after == nil)

local bad = 0
ns.HIT_SPELLS = shipped
for spell, hit in pairs(shipped) do
    if hit.base <= 1 and hit.perPoint <= 0 or hit.spread > hit.base or hits.expect(spell, 0) < 0 then
        bad = bad + 1
        print("  odd:", spell)
    end
end
check("every spell's data gives a sensible hit", bad == 0)

print(failed and "SOME FAILED" or "ALL PASSED")
os.exit(failed and 1 or 0)
