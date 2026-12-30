local dir = arg[1]
local failed = false
local noop = function() end

local function check(name, ok, detail)
    if not ok then
        failed = true
        print("FAIL " .. name .. (detail and (": " .. tostring(detail)) or ""))
    end
end

local function near(name, got, want, slack)
    check(name, math.abs(got - want) <= slack, "expected " .. want .. " within " .. slack .. ", got " .. got)
end

local function newObject(parent)
    local o = { parent = parent, points = {}, scripts = {}, width = 0, height = 0, alpha = 1 }
    function o:SetAlpha(alpha) self.alpha = alpha end
    function o:SetSize(w, h) self.width, self.height = w, h end
    function o:GetWidth() return self.width end
    function o:GetHeight() return self.height end
    function o:ClearAllPoints() self.points = {} end
    function o:SetPoint(point, _, _, x, y) self.points[point] = { x = x, y = y } end
    function o:SetScript(name, fn) self.scripts[name] = fn end
    function o:HookScript(name, fn) self.scripts[name] = fn end
    function o:SetText(text) self.text = text end
    function o:SetTextColor() end
    function o:SetVertexColor() end
    function o:SetShown(shown) self.shown = shown end
    return o
end

local frames = {}
CreateFrame = function(_, _, parent)
    frames[#frames + 1] = newObject(parent)
    return frames[#frames]
end
SEARCH = "Search"

local screen = { scale = 1, p = 1 }
local fitted = {}
local ns = {
    GameWindow = { free = function() return true end },
    Layout = { pixels = function() return screen.p end },
    Window = { FIELD_PAD = 4, FIELD_CAP = 10, FONT = "Fonts\\AxisRegular.ttf", font = noop, item = function(parent) return newObject(parent) end,
        field = function(_, _, name) return { newObject(), name = name } end,
        layoutInset = function(art, _, x, y, width, height, unit) fitted[art.name] = { x = x, y = y, width = width, height = height, unit = unit } end },
}
assert(loadfile(dir .. "/Field.lua"))("XIVForever", ns)
local F = ns.Field

local function newBox(left, top)
    local box = newObject()
    box.clearButton = newObject(box)
    box.clearButton.Icon = newObject(box.clearButton)
    for _, key in ipairs({ "Left", "Middle", "Right", "searchIcon", "Instructions" }) do
        box[key] = newObject(box)
    end
    function box:GetLeft() return left end
    function box:GetTop() return top end
    function box:SetTextInsets(l, r, t, b) self.insets = { left = l, right = r, top = t, bottom = b } end
    function box:move(x, y) left, top = x, y end
    return box
end

local function whole(name, value)
    near(name, value, math.floor(value + 0.5), 0.02)
end

local function capitals(line, rows, face)
    local first = math.ceil(line)
    near("the line starts between two rows", line - math.floor(line), 0.5, 0.02)
    return first + math.floor(face.rise * rows + 0.5) - face.cap * rows / 2
end

local function measure(name, f, left, top)
    local p, box, face = screen.p, f.box, F.face(ns.Window.FONT)
    local down = -top * p
    local plate = fitted.field
    local edge, tall = down + plate.y * p, plate.height * p
    whole(name .. ": plate top", edge)
    whole(name .. ": plate height", tall)
    whole(name .. ": plate left", left * p + plate.x * p)
    whole(name .. ": plate width", plate.width * p)
    whole(name .. ": plate corner", plate.unit * 10 * p)

    local middle = edge + tall / 2
    local rows = math.floor(F.TEXT.size * p + 0.5)
    local typed = down + box.insets.top * p
    near(name .. ": typed text is one line", box:GetHeight() * p - (box.insets.top + box.insets.bottom) * p, rows, 0.02)
    near(name .. ": typed capitals sit just below the middle", capitals(typed, rows, face), middle + 0.75 * p, 0.76)

    if box.Instructions then
        local hint = box.Instructions
        near(name .. ": hint on the typed line", down - hint.points.TOPLEFT.y * p, typed, 0.02)
        near(name .. ": hint height", hint.height * p, rows, 0.02)
        near(name .. ": hint starts with the text", hint.points.TOPLEFT.x, box.insets.left, 0.02)
        local last = f.marks[#f.marks]
        local lens = down - last.region.points.TOPLEFT.y * p
        whole(name .. ": lens", lens)
        near(name .. ": lens middle", lens + F.LENS.middle * last.region.height * p, middle, 0.51)
        local icon = box.clearButton.Icon
        near(name .. ": clear middle", down - (box.clearButton.points.TOPLEFT.y - F.CLEAR.inset) * p + icon.height * p / 2, middle, 0.51)
    end
end

for _, font in ipairs({ "AxisRegular.ttf", "NotoSans-Medium.ttf", "NotoSansSC-Medium.ttf", "NotoSansTC-Medium.ttf", "NotoSansKR-Medium.ttf" }) do
    ns.Window.FONT = "Interface\\AddOns\\XIVForever_Media\\Fonts\\" .. font
    for step = 0, 30 do
        screen.p = 0.7 + step * 0.0937
        for _, at in ipairs({ { 0, 0 }, { 101.3, -47.77 }, { 640.5, -20.5 }, { 33.25, -8.111 } }) do
            local box = newBox(at[1], at[2])
            local f = F.search(box)
            F.layout(f, 150, 20)
            measure(string.format("%s at %.3f and %.2f", font, screen.p, at[2]), f, at[1], at[2])
        end
    end
end

ns.Window.FONT = "Fonts\\AxisRegular.ttf"
screen.p = 1.8
local box = newBox(100.2, -40.4)
local f = F.search(box)
local watch = frames[#frames]
F.layout(f, 150, 20)
local before = fitted.field
watch.scripts.OnUpdate()
check("nothing is drawn again while the box rests", fitted.field == before)
box:move(100.7, -41.1)
watch.scripts.OnUpdate()
check("a moved box is drawn again", fitted.field ~= before)
measure("after a move", f, 100.7, -41.1)
screen.p = 2.31
watch.scripts.OnUpdate()
measure("after a new scale", f, 100.7, -41.1)
box:SetSize(1, 20)
watch.scripts.OnUpdate()
near("a box the game narrowed gets its width back", box:GetWidth(), 150, 0)
measure("after the game resized it", f, 100.7, -41.1)
check("the hint reads the same everywhere", box.Instructions.text == "Search")

local plain = newBox(10.4, -10.4)
plain.Instructions, plain.clearButton = nil, nil
local g = F.new(plain, 6, 6)
F.put(g, newObject(), 20, 30, 320, 28)
measure("a plain field", g, 10.4, -10.4)
local sign = newObject()
local mark = F.mark(g, sign, { w = 8, h = 18, right = 7 })
F.layout(g, 160, 20)
near("a mark at the right", (sign.points.TOPLEFT.x + sign.width) * screen.p, math.floor(160 * screen.p + 0.5) - math.floor(7 * screen.p + 0.5) + (math.floor(10.4 * screen.p + 0.5) - 10.4 * screen.p), 0.02)
mark.left = 163
F.pads(g, 6, 3)
F.settle(g)
near("a mark beside the field", sign.points.TOPLEFT.x * screen.p, math.floor(163 * screen.p + 0.5) + (math.floor(10.4 * screen.p + 0.5) - 10.4 * screen.p), 0.02)

if failed then
    os.exit(1)
end
print("fields ok")
