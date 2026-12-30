local dir = arg[1]
local failed = false

local function check(name, ok, detail)
    if not ok then
        failed = true
        print("FAIL " .. name .. (detail and (": " .. tostring(detail)) or ""))
    end
end

local function near(name, got, want, slack)
    check(name, math.abs(got - want) <= slack, "expected " .. want .. " within " .. slack .. ", got " .. got)
end

local SIDES = { TOP = { 0, 1 }, BOTTOM = { 0, -1 }, LEFT = { -1, 0 }, RIGHT = { 1, 0 } }

local function newArt()
    local art = { points = {}, alpha = 1 }
    function art:SetAlpha(alpha) self.alpha = alpha end
    function art:SetShown(shown) self.shown = shown end
    function art:SetSize(w, h) self.w, self.h = w, h end
    function art:ClearAllPoints() self.points = {} end
    function art:SetPoint(point, to, side, x, y) self.points[point] = { to = to, side = side, x = x or 0, y = y or 0 } end
    function art:SetVertexColor(r, g, b) self.color = { r, g, b } end
    function art:GetAtlas() return self.atlas end
    return art
end

local function newButton(x, y)
    local button = { x = x, y = y, w = 40, h = 40 }
    function button:GetCenter() return self.x, self.y end
    function button:GetWidth() return self.w end
    function button:GetHeight() return self.h end
    function button:IsRectValid() return true end
    return button
end

local function newEdge(from, to)
    local edge = { Line = newArt(), ArrowHead = newArt(), GhostLine = newArt(), GhostArrowHead = newArt(), info = { isActive = false }, level = 0 }
    edge.Line.atlas = "talents-arrow-line-gray"
    function edge:GetStartButton() return from end
    function edge:GetEndButton() return to end
    function edge:GetEdgeInfo() return self.info end
    function edge:IsVisible() return true end
    function edge:SetFrameLevel(level) self.level = level end
    function edge:UpdateState() end
    return edge
end

function hooksecurefunc(object, name, hook)
    local before = object[name]
    object[name] = function(...)
        before(...)
        hook(...)
    end
end

local p, lights, made = 1, 0, {}
local ns = {
    Layout = { pixels = function() return p end },
    TalentMotion = { light = function() lights = lights + 1 end },
    Window = {
        link = function(edge, _, name)
            local art = { head = newArt(), shaft = newArt() }
            made[edge] = made[edge] or {}
            made[edge][name] = art
            return art
        end,
        turnLink = function(art, _, turned) art.turned = turned end,
    },
}
assert(loadfile(dir .. "/TalentLink.lua"))("XIVForever", ns)
local L = ns.TalentLink

local function side(part, name)
    local go = SIDES[name]
    return part.x + go[1] * part.w / 2, part.y + go[2] * part.h / 2
end

local function solve(part)
    for name, point in pairs(part.points) do
        local x, y = side(point.to, point.side)
        local go = SIDES[name]
        part.x, part.y = x + point.x - go[1] * part.w / 2, y + point.y - go[2] * part.h / 2
        break
    end
end

local function whole(name, value)
    near(name, value, math.floor(value + 0.5), 0.02)
end

local edges = {}
local frame = { ButtonsParent = { GetFrameLevel = function() return 7 end }, GetConfigID = function() return 1 end,
    edgePool = { EnumerateActive = function() return pairs(edges) end } }

local function measure(name, art, to, go)
    local head, shaft = art.head, art.shaft
    solve(head)
    local hold = shaft.points[go.far]
    check(name .. ": the line ends at the arrow", hold.to == head and hold.side == go.near and hold.x == 0 and hold.y == 0)
    local wide = go.x ~= 0 and head.h or head.w
    near(name .. ": line and arrow are equally wide", go.x ~= 0 and shaft.h or shaft.w, wide, 0.001)
    local core = wide / 7 * p
    whole(name .. ": line width", core)
    local middle = go.x ~= 0 and head.y or head.x
    whole(name .. ": line edge", middle * p - core / 2)
    near(name .. ": arrow over the icon's middle", middle, go.x ~= 0 and to.y or to.x, 0.51 / p)
    local start = shaft.points[go.near]
    near(name .. ": the line starts at the arrow's middle", go.x ~= 0 and start.y or start.x, middle - (go.x ~= 0 and to.y or to.x), 0.001)
    local joinX, joinY = side(head, go.near)
    whole(name .. ": join", (go.x ~= 0 and joinX or joinY) * p)
    local tipX, tipY = side(head, go.far)
    local into = go.x ~= 0 and (to.x + go.x * 20 - tipX) * go.x or (to.y + go.y * 20 - tipY) * go.y
    near(name .. ": arrow reaches the icon", into, L.SIZE.sink, 0.51 / p + 0.001)
end

for step = 0, 30 do
    p = 0.7 + step * 0.0937
    for name, at in pairs({ down = { 0, -58 }, up = { 0, 116 }, right = { 58, 0 }, left = { -116, 0 } }) do
        local from = newButton(311.37, 402.81)
        local to = newButton(311.37 + at[1], 402.81 + at[2])
        local edge = newEdge(from, to)
        edges = { [edge] = true }
        L.dress(frame)
        local go = L.WAYS[name]
        local art, other = made[edge][go.art], made[edge][go.art == "down" and "across" or "down"]
        check(name .. ": only its own art shows", art.head.shown and art.shaft.shown and not other.head.shown and not other.shaft.shown)
        check(name .. ": turned", art.turned == go.turned)
        check(name .. ": the game's line is hidden", edge.Line.alpha == 0 and edge.ArrowHead.alpha == 0)
        check(name .. ": below the icons", edge.level == 8)
        measure(string.format("%s at %.3f", name, p), art, to, go)
    end
end

local from, to = newButton(100, 100), newButton(100, 42)
local edge = newEdge(from, to)
edges = { [edge] = true }
L.dress(frame)
check("a grey line is grey", made[edge].down.head.color[1] == L.TINTS.gray[1])
edge.info = { isActive = true }
edge.Line.atlas = "talents-arrow-line-yellow"
edge:UpdateState()
check("a learned line has the frame's yellow", made[edge].down.shaft.color[1] == 1 and made[edge].down.shaft.color[3] == 0.36)
check("a line that turns active sends its light once", lights == 1, lights)
edge:UpdateState()
check("no second light", lights == 1, lights)
edge.level = 300
L.dress(frame)
check("a line the game raised goes below the icons again", edge.level == 8)

if failed then
    os.exit(1)
end
print("talent links ok")
