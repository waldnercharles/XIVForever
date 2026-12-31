local dir = arg[1]
local failed = false

local function check(what, ok)
    print((ok and "ok   " or "FAIL ") .. what)
    failed = failed or not ok
end

local function near(a, b, slack)
    return math.abs(a - b) <= (slack or 0.01)
end

local function newObject(kind, parent)
    local o = { kind = kind, parent = parent, shown = true, alpha = 1, made = {}, scripts = {} }
    local methods = {}
    function methods:Show() self.shown = true end
    function methods:Hide() self.shown = false end
    function methods:SetShown(on) self.shown = on and true or false end
    function methods:SetAlpha(alpha) self.alpha = alpha end
    function methods:SetTexture(name) self.texture = name end
    function methods:SetTexCoord(...) self.coords = { ... } end
    function methods:SetRotation(turn) self.turn = turn end
    function methods:SetSize(w, h) self.width, self.height = w, h end
    function methods:SetPoint(_, _, _, x, y) self.x, self.y = x, y end
    function methods:SetDrawLayer(_, sub) self.sub = sub end
    function methods:AddMaskTexture(mask) self.mask = mask end
    function methods:SetScript(name, fn) self.scripts[name] = fn end
    function methods:CreateTexture()
        local texture = newObject("Texture", self)
        self.made[#self.made + 1] = texture
        return texture
    end
    return setmetatable(o, { __index = function(_, key)
        return methods[key] or string.find(key, "^%u") and function() end or nil
    end })
end

local ticker
CreateFrame = function(kind, _, parent)
    ticker = newObject(kind, parent)
    return ticker
end
local indoors, falling = false, false
IsIndoors = function() return indoors end
IsFalling = function() return falling end

local at, settings, saved, handlers = { 0, 0, 0 }, { mapRooms = true }, {}, {}
local ns = { PaperMap = { loose = function() end, standing = function()
    if at[1] == nil then
        return nil
    end
    return at[1], at[2], at[3]
end } }
ns.setting = function(key) return settings[key] end
ns.charDB = function() return saved end
ns.on = function(event, fn) handlers[event] = fn end
assert(loadfile(dir .. "/MapFloors.lua"))("XIVForever", ns)
local floors = ns.MapFloors

local function digits(...)
    local out = {}
    for index, value in ipairs({ ... }) do
        local code = value + 35
        out[index] = string.char(code >= 92 and code + 1 or code)
    end
    return table.concat(out)
end

local function grid(rows, cols, level)
    local lines, heads, offset = {}, {}, 3 * (rows + 1)
    for row = 0, rows - 1 do
        local line, last, count = {}, nil, 0
        for col = 0, cols do
            local code = col < cols and level(row, col) or nil
            if code ~= last or count == 90 or col == cols then
                if last then
                    line[#line + 1] = digits(count, last)
                end
                last, count = code, 0
            end
            count = count + 1
        end
        lines[row + 1] = table.concat(line)
    end
    for row = 0, rows do
        heads[row + 1] = digits(math.floor(offset / 8281), math.floor(offset / 91) % 91, offset % 91)
        offset = offset + #(lines[row + 1] or "")
    end
    return table.concat(heads) .. table.concat(lines)
end

local function flat(code)
    return function() return code end
end

local function ramp(_, col)
    return col < 10 and 1 or math.min(17, 1 + 2 * (col - 9))
end

XIVForeverMapFloors = {
    { cave = false, cell = 0.25, floors = { { 3, 1024, 2048, 100, 200, 160, 80, 10, 20 }, { 4, 1024, 1024, 0, 0, 160, 80, 10, 20 } },
        north = 10, west = 20, rows = 20, cols = 40, step = 1, rise = 0.5, low = 0, doors = { 0, 19, 0 }, stairs = { 2 },
        levels = { grid(20, 40, function(row, col) return col < 30 and (row >= 5 or col < 10) and 1 or 0 end), grid(20, 40, function(row, col) return row >= 5 and col >= 18 and 17 or 0 end),
            grid(20, 40, function(row, col) return row < 5 and col >= 10 and ramp(row, col) or 0 end) } },
    { cave = true, cell = 0.5, floors = { { 5, 1024, 1024, 0, 0, 400, 300, 75, 100 } },
        north = 60, west = 80, rows = 60, cols = 80, step = 2, rise = 0.5, low = -10, doors = { 0, 70, -10 }, stairs = {}, levels = { grid(60, 80, flat(5)) } },
    { cave = false, cell = 0.25, floors = { { 6, 1024, 1024, 0, 0, 40, 40, 5, 5 } },
        north = 5, west = 5, rows = 5, cols = 5, step = 2, rise = 0.5, low = 0, doors = { 0, 4, 0 }, stairs = {}, levels = { grid(5, 5, flat(1)) } },
    { cave = false, cell = 0.25, floors = { { 7, 1024, 1024, 0, 0, 40, 40, 5, 5 }, { 7, 1024, 1024, 40, 0, 40, 40, 5, 5 } },
        north = 5, west = 5, rows = 5, cols = 5, step = 2, rise = 0.5, low = 0, doors = {}, stairs = {}, levels = { grid(5, 5, flat(1)), grid(5, 5, flat(9)) } },
}
local turn = math.pi / 2
XIVForeverMapPlaces = { [0] = { 1000, 2000, turn, 1, 30, 1, 1, 5000, 5000, 0, 1, 130, 2, 2, 1040, 2000, 0, 2, 20, 3, 3, 9000, 9000, 0, 1, 10, 3, 3, 7000, 3000, 0, 1, 10, 4, 4 } }

local function stand(north, west)
    at = { 0, 1000 - west, 2000 + north }
    floors.watch()
end

stand(0, 15)
check("outdoors, you're on no floor", floors.here == nil)
indoors = true
stand(0, 15)
check("inside, you start on the floor of the nearest door", floors.here ~= nil and floors.here.floor == 1 and floors.height == 0)
local turned = floors.turn
stand(0, 5)
check("walking on under the floor above keeps you below it", floors.here.floor == 1 and floors.turn == turned)
for step = 0, 24 do stand(8, 11 - step * 0.5) end
check("a staircase takes you up with it", floors.here.floor == 2 and near(floors.height, 8) and floors.turn == turned + 1)
stand(0, 0)
check("and you stay up there, over the rooms below", floors.here.floor == 2)
stand(0, 15)
check("a drop in one step isn't believed at once", floors.here.floor == 2)
for _ = 1, floors.LEAP.waits do stand(0, 15) end
check("but is when it lasts", floors.here.floor == 1)
for step = 0, 24 do stand(8, 11 - step * 0.5) end
falling = true
stand(0, 15)
check("and at once when you fall", floors.here.floor == 1)
falling = false
stand(-15, 0)
check("a spot the plan doesn't know keeps the last floor", floors.here ~= nil)
at = { 0, 7000, 7000 }
floors.watch()
check("but not far away from it", floors.here == nil)
at = {}
floors.watch()
check("nor where the game gives no position", floors.here == nil)

local function view(u, x, y)
    local v = floors.newView(newObject("Frame"), 7, "mask")
    floors.place(v, 0, x or 1000, y or 2000, u, 200, 200)
    for _ = 1, 200 do floors.fade(v, 0.016) end
    return v
end

local function drawn(v)
    local list = {}
    for _, sheet in pairs(v.sheets) do
        list[#list + 1] = sheet
    end
    table.sort(list, function(a, b) return a.entry.key < b.entry.key end)
    return list
end

indoors = false
floors.watch()
check("from afar, buildings keep their roofs", #drawn(view(1)) == 0)
local v = view(0.3)
local list = drawn(v)
check("close in, they open up on their ground floor", #list == 2 and list[1].floor == 1 and list[1].alpha == 1 and list[2].entry.plan == XIVForeverMapFloors[3])
local sheet = list[1].texture
check("each from its own part of its page", sheet.texture == floors.FILES .. "3" and near(sheet.coords[1], 100 / 1024) and near(sheet.coords[2], 260 / 1024)
    and near(sheet.coords[3], 200 / 2048) and near(sheet.coords[4], 280 / 2048) and sheet.mask == "mask")
check("turned and sized as the building stands", sheet.turn == turn and near(sheet.width, 160 * 0.25 / 0.3) and near(sheet.height, 80 * 0.25 / 0.3))
check("where it stands", near(sheet.x, 0) and near(sheet.y, 0))
check("a bigger one bigger", near(list[2].texture.width, 40 * 0.25 * 2 / 0.3) and near(list[2].texture.x, 0) and near(list[2].texture.y, 40 / 0.3))
v = view((floors.ROOMS_AT.full + floors.ROOMS_AT.none) / 2)
check("they fade in as you come closer", near(drawn(v)[1].alpha, 0.5))
check("one out of sight isn't drawn", #drawn(view(0.3, 1000, 2100)) == 0)
settings.mapRooms = false
check("and none if you'd rather see roofs", #drawn(view(0.3)) == 0)
settings.mapRooms = true

indoors = true
stand(0, 15)
v = view(1)
check("the one you're in shows from afar too", #drawn(v) == 1 and drawn(v)[1].alpha == 1 and not v.veil.shown)
for step = 0, 24 do stand(8, 11 - step * 0.5) end
floors.fade(v, 0.016)
list = drawn(v)
check("changing floors lays the new one over the old", #list == 2)
for _, held in ipairs(list) do
    if held.floor == 1 then
        check("which stays until it's covered", held.alpha == 1 and held.texture.sub == 0)
    else
        check("as it fades in", held.alpha > 0 and held.alpha < 1 and held.texture.sub == 1)
    end
end
for _ = 1, 200 do floors.fade(v, 0.016) end
check("and then goes", #drawn(v) == 1 and drawn(v)[1].floor == 2)

stand(0, 0)
handlers.PLAYER_LOGOUT()
floors.here, floors.height = nil, 0
stand(0, 0)
check("logging back in upstairs, you're still upstairs", floors.here.floor == 2 and saved.floor == nil)
handlers.PLAYER_LOGOUT()
floors.here = nil
stand(0, 15)
check("unless you're somewhere else by then", floors.here.floor == 1)

floors.here = nil
at = { 0, 5000, 5000 }
floors.watch()
v = view(1, 5000, 5000)
check("a cave shows while you're in it, the ground above veiled", #drawn(v) == 1 and v.veil.shown and v.veil.alpha == floors.VEIL)
settings.mapRooms = false
check("even without rooms", #drawn(view(1, 5000, 5000)) == 1)
settings.mapRooms = true
indoors = false
floors.watch()
for _ = 1, 200 do floors.fade(v, 0.016) end
check("and goes when you leave", #drawn(v) == 0 and not v.veil.shown and #v.free == 1)
check("caves don't show from outside, however close", #drawn(view(0.3, 5000, 5000)) == 0)
check("nor do halls without a door of their own", #drawn(view(0.3, 7000, 3000)) == 0)
indoors = true
at = { 0, 7000, 3000 }
floors.watch()
check("but once you're down there you see the lowest floor", floors.here.entry.plan == XIVForeverMapFloors[4] and floors.here.floor == 1 and #drawn(view(1, 7000, 3000)) == 1)
indoors = false
floors.watch()
v = view(0.3)
floors.drop(v)
check("letting go of a map hides its rooms", next(v.sheets) == nil and #v.free == 2 and not v.free[1].shown)

XIVForeverMapPlaces, XIVForeverMapFloors = nil, nil
indoors = true
at = { 0, 1000, 2000 }
floors.watch()
check("without XIV Forever Maps there is nothing to show", floors.here == nil and #drawn(view(0.3)) == 0)

print(failed and "FAILED" or "ALL PASSED")
os.exit(failed and 1 or 0)
