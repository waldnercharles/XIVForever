local dir = arg[1]
local failed = false
local function check(what, ok)
    print((ok and "ok   " or "FAIL ") .. what)
    failed = failed or not ok
end

local now, whole, most, exists = 100, 500, 500, true
local LATE = 3
local bars, driver = {}, nil

local function newBar()
    local bar = { min = 0, max = 1, value = 0, drawn = 0, wait = false }
    function bar:SetMinMaxValues(low, high) self.min, self.max, self.wait = low, high, LATE end
    function bar:SetValue(value) self.value, self.wait = value, LATE end
    function bar:GetStatusBarTexture() return self end
    bars[#bars + 1] = bar
    return setmetatable(bar, { __index = function() return function() end end })
end

CreateFrame = function(kind)
    if kind == "StatusBar" then
        return newBar()
    end
    local frame = { shown = true, scripts = {} }
    function frame:SetScript(event, fn) self.scripts[event] = fn end
    function frame:SetShown(on) self.shown = on end
    function frame:Hide() self.shown = false end
    function frame:SetPoint(_, rel) if rel.drawn then rel.edge = self end end
    driver = driver or frame
    return frame
end
UIParent = {}
GetTime = function() return now end
UnitExists = function() return exists end
UnitHealth = function() return whole end
UnitHealthPercent = function(_, _, curve) return curve.points[math.floor(whole / most * 100 + 1e-6)] end
wipe = function(t) for key in pairs(t) do t[key] = nil end return t end
Enum = { LuaCurveType = { Step = 1 } }
C_CurveUtil = { CreateCurve = function()
    return { points = {}, SetType = function() end,
        AddPoint = function(self, x, y) self.points[math.floor(x * 100 + 0.5)] = y end }
end }

local ns = {}
assert(loadfile(dir .. "/Hidden.lua"))("XIVForever", ns)
assert(loadfile(dir .. "/TargetHealth.lua"))("XIVForever", ns)
local health = ns.TargetHealth

local function frame()
    now = now + 1 / 60
    for _, bar in ipairs(bars) do
        if bar.wait then
            bar.wait = bar.wait - 1
            if bar.wait == 0 then
                bar.wait = false
                local fill = math.min(1, math.max(0, (bar.value - bar.min) / (bar.max - bar.min)))
                if fill ~= bar.drawn then
                    bar.drawn = fill
                    bar.edge.scripts.OnSizeChanged()
                end
            end
        end
    end
    if driver.shown then
        driver.scripts.OnUpdate()
    end
end
local function run(seconds) for _ = 1, seconds * 60 do frame() end end

health.follow(nil)
check("nothing is built until a list needs it", driver == nil)
health.reserve(2)
check("a list reserves its sensors", #health.weights == 2 and driver.shown == false)
health.follow("target")
health.weigh(1, 499)
health.weigh(2, 500)
check("nothing is known before the first look", health.percent == nil and not health.dies(1) and not health.dies(2))
run(0.5)
check("the share of health is read whole", health.percent == 100)
check("a hit one short doesn't kill, an exact one does", not health.dies(1) and health.dies(2))

local right = true
for share = 0, 100 do
    whole = share * 5
    run(0.4)
    right = right and health.percent == share
end
check("every percentage reads back", right)

health.reset()
check("a new target forgets the old", health.percent == nil and health.left == nil and not health.dies(2))
whole = 400
run(0.5)
check("a steady target has no end in sight", health.percent == 80 and health.left == nil)
for _ = 1, 40 do
    whole = whole - 5
    run(0.1)
end
check("ten percent a second at " .. health.percent .. "%: about " .. math.floor(health.left + 0.5) .. " s left",
    health.left > 3 and health.left < 5)
whole = 400
run(0.5)
check("a heal takes the estimate back", health.left == nil or health.left > 20)

whole = 200
health.weigh(1, 300)
run(0.5)
check("a bigger hit is weighed anew", health.dies(1))
health.weigh(1, 150)
check("a smaller one isn't trusted until it's read", not health.dies(1))
run(0.5)
check("and then it's known not to kill", not health.dies(1))
health.weigh(1, 0)
whole = 0
run(0.5)
check("nothing is left of a dead target", health.dies(1) and health.percent == 0)

health.follow(nil)
check("without a target the reader sleeps", driver.shown == false and health.percent == nil)
health.follow("target")
exists = false
run(0.5)
check("a target that's gone reads as nothing", health.percent == nil)
local count = #bars
health.reserve(1)
health.reserve(2)
check("sensors are made once", #bars == count)

print(failed and "SOME FAILED" or "ALL PASSED")
os.exit(failed and 1 or 0)
