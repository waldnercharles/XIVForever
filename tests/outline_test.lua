local folder = arg[1] or "XIVForever"
local ns = {}
assert(loadfile(folder .. "/Outline.lua"))("XIVForever", ns)
local outline = ns.Outline

local failed = false
local function check(label, cond) print((cond and "ok   " or "FAIL ") .. label) if not cond then failed = true end end

local function inside(loops, x, y)
    local hit = false
    for _, loop in ipairs(loops) do
        local px, py = loop[#loop - 1], loop[#loop]
        for at = 1, #loop, 2 do
            local tx, ty = loop[at], loop[at + 1]
            if (py > y) ~= (ty > y) and x < (px - tx) * (y - ty) / (py - ty) + tx then hit = not hit end
            px, py = tx, ty
        end
    end
    return hit
end

local function filled(bands, x, y)
    local count = 0
    for at = 1, #bands, outline.BAND do
        local top, bottom, leftTop, leftBottom, rightTop, rightBottom = unpack(bands, at, at + 5)
        if y >= top and y < bottom then
            local share = (y - top) / (bottom - top)
            local left = leftTop + share * (leftBottom - leftTop)
            local right = rightTop + share * (rightBottom - rightTop)
            if x >= left and x < right then count = count + 1 end
        end
    end
    return count
end

local function sharpest(loop)
    local most = 0
    local count = #loop / 2
    for at = 0, count - 1 do
        local a, b, c = 2 * at, 2 * ((at + 1) % count), 2 * ((at + 2) % count)
        local ux, uy, vx, vy = loop[b + 1] - loop[a + 1], loop[b + 2] - loop[a + 2], loop[c + 1] - loop[b + 1], loop[c + 2] - loop[b + 2]
        most = math.max(most, math.abs(math.atan2(ux * vy - uy * vx, ux * vx + uy * vy)))
    end
    return math.deg(most)
end

local function area(bands)
    local sum = 0
    for at = 1, #bands, outline.BAND do
        local top, bottom, leftTop, leftBottom, rightTop, rightBottom = unpack(bands, at, at + 5)
        sum = sum + (bottom - top) * (rightTop - leftTop + rightBottom - leftBottom) / 2
    end
    return sum
end

local loops = outline.around({ 500, 500 })
local radius = math.sqrt(outline.size(loops[1]) / math.pi)
check("one spot gets one small round area", #loops == 1 and radius > outline.PAD * 0.75 and radius < outline.PAD * 1.1)

loops = outline.around({ 500, 500, 900, 500 })
check("spots far apart get their own", #loops == 2)

local bend = {}
for step = 0, 20 do
    bend[#bend + 1], bend[#bend + 2] = 200 + 40 * step, 300
    bend[#bend + 1], bend[#bend + 2] = 200, 300 + 40 * step
end
loops = outline.around(bend)
local covered = true
for at = 1, #bend, 2 do covered = covered and inside(loops, bend[at], bend[at + 1]) end
check("a bent line of spots shares one area that holds them all", #loops == 1 and covered)
check("and leaves out the empty ground in the bend, which a stretched outline wouldn't", not inside(loops, 550, 650))
check("with no sharp corner anywhere", sharpest(loops[1]) < 20)

local bands = outline.bands(loops, outline.FILL_FIT)
local once, wrong = true, 0
for x = 101, 1100, 13 do
    for y = 201, 1200, 13 do
        local count = filled(bands, x, y)
        once = once and count <= 1
        if (count == 1) ~= inside(loops, x, y) then wrong = wrong + 1 end
    end
end
check("the shading covers it once, without gaps", once and wrong <= 6 and math.abs(area(bands) / outline.size(loops[1]) - 1) < 0.01)
check("in fewer pieces than its outline has points", #bands / outline.BAND < #loops[1] / 2)

local ring = {}
for step = 0, 47 do
    ring[#ring + 1], ring[#ring + 2] = 1000 + 260 * math.cos(step / 24 * math.pi), 1000 + 260 * math.sin(step / 24 * math.pi)
end
loops = outline.around(ring)
bands = outline.bands(loops, outline.FILL_FIT)
check("a ring of spots leaves its middle open", #loops == 2 and outline.size(loops[1]) * outline.size(loops[2]) < 0
    and filled(bands, 1000, 1000) == 0 and filled(bands, 1260, 1000) == 1)

local many = {}
math.randomseed(7)
for at = 1, 40000, 2 do many[at], many[at + 1] = 2048 * math.random(), 2048 * math.random() end
local started = os.clock()
loops = outline.around(many)
local pieces = #outline.bands(loops, outline.FILL_FIT) / outline.BAND
check("twenty thousand spots cost no more than a full map", os.clock() - started < 0.5 and pieces < 400)
check("and make one solid area", #loops == 1 and inside(loops, 1024, 1024))

local asked = 0
local function square(x, y)
    asked = asked + 1
    return x > 400 and x < 700 and y > 300 and y < 480
end
loops = outline.within(square, 0, 0, 2283, 1522)
check("the game's area is found by asking it", #loops == 1 and asked < 16000 and math.abs(outline.size(loops[1]) / (300 * 180) - 1) < 0.03)
local flat = 0
for at = 1, #loops[1], 2 do
    local x, y = loops[1][at], loops[1][at + 1]
    if x > 480 and x < 620 then flat = math.max(flat, math.min(math.abs(y - 300), math.abs(y - 480))) end
end
check("its sides stay where they are", flat < 0.3)
check("and its corners come out round", sharpest(loops[1]) < 25 and not inside(loops, 402, 302) and inside(loops, 412, 312))
local function sliver(x, y)
    local across, along = math.cos(0.9), math.sin(0.9)
    return (x - 1500) ^ 2 + (y - 900) ^ 2 < 90000
        or (math.abs((x - 500) * across + (y - 500) * along) < 20 and math.abs((y - 500) * across - (x - 500) * along) < 5)
end
loops = outline.within(sliver, 0, 0, 2283, 1522)
check("a sliver too thin to outline is left out", #loops == 1 and #loops[1] > 4)
check("none is none", #outline.within(function() return false end, 0, 0, 2283, 1522) == 0)

if failed then
    print("SOME FAILED")
    os.exit(1)
end
print("ALL PASSED")
