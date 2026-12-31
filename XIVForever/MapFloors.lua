local _, xiv = ...

local floors = {}
xiv.MapFloors = floors

local paper = xiv.PaperMap

floors.FILES = "Interface\\AddOns\\XIVForever_Maps\\Floors\\"
floors.PLACE = 7
floors.ROOMS_AT = { full = 0.42, none = 0.55 }
floors.SLACK = 30
floors.EDGE = { cave = 28, room = 4 }
floors.RATE = 9
floors.DONE = 0.01
floors.VEIL = 0.6
floors.VEIL_COLOR = { 216 / 255, 201 / 255, 140 / 255 }
floors.CODES = { first = 35, skipped = 92, base = 91 }
floors.EMPTY = 0
floors.EVERY = { out = 0.2, inside = 0.1 }
floors.KEEP = 0.25
floors.CLIMB = 0.1
floors.LEAP = { height = 3, waits = 15 }
floors.RETURN = 4

floors.here = nil
floors.height = 0
floors.turn = 0
floors.waited = 0
floors.doubts = 0

local function digit(text, at)
    local C = floors.CODES
    local code = string.byte(text, at)
    return code > C.skipped and code - C.first - 1 or code - C.first
end

local function rowAt(text, row)
    local base, at = floors.CODES.base, row * 3
    return (digit(text, at + 1) * base + digit(text, at + 2)) * base + digit(text, at + 3)
end

local function levelAt(plan, index, row, col)
    if row < 0 or col < 0 or row >= plan.rows or col >= plan.cols then
        return nil
    end
    local text = plan.levels[index]
    local at, stop = rowAt(text, row), rowAt(text, row + 1)
    while at < stop do
        col = col - digit(text, at + 1)
        if col < 0 then
            local code = digit(text, at + 2)
            return code ~= floors.EMPTY and plan.low + (code - 1) * plan.rise or nil
        end
        at = at + 2
    end
    return nil
end

local function newEntry(map, at, index)
    local places, plan = rawget(_G, "XIVForeverMapPlaces")[map], rawget(_G, "XIVForeverMapFloors")[index]
    local turn, scale = places[at + 3], places[at + 4]
    local entry = { key = at * 1000 + index, map = map, plan = plan, x = places[at + 1], y = places[at + 2], turn = turn, scale = scale,
        across = math.cos(turn) * scale, over = math.sin(turn) * scale }
    local north, west = plan.north - plan.rows * plan.step / 2, plan.west - plan.cols * plan.step / 2
    entry.cx = entry.x + entry.across * north - entry.over * west
    entry.cy = entry.y + entry.over * north + entry.across * west
    entry.reach = (math.sqrt(plan.rows ^ 2 + plan.cols ^ 2) * plan.step / 2 + (plan.cave and floors.EDGE.cave or floors.EDGE.room)) * scale
    return entry
end

local function gather(map, x, y, reach, rooms)
    local all, every = rawget(_G, "XIVForeverMapPlaces"), rawget(_G, "XIVForeverMapFloors")
    local places, found = all and all[map] or {}, {}
    for at = 0, #places - 1, floors.PLACE do
        local dx, dy, out = places[at + 1] - x, places[at + 2] - y, places[at + 5] + reach
        if dx * dx + dy * dy < out * out then
            for index = places[at + 6], places[at + 7] do
                if not (rooms and (every[index].cave or #every[index].doors == 0)) then
                    found[#found + 1] = newEntry(map, at, index)
                end
            end
        end
    end
    return found
end

local function inside(entry, x, y)
    local dx, dy, square = x - entry.x, y - entry.y, entry.scale ^ 2
    return (entry.across * dx + entry.over * dy) / square, (entry.across * dy - entry.over * dx) / square
end

local function nearestDoor(plan, north, west)
    local doors, level, best = plan.doors, plan.low, math.huge
    for at = 1, #doors, 3 do
        local dx, dy = doors[at] - north, doors[at + 1] - west
        local distance = math.sqrt(dx * dx + dy * dy) + (doors[at + 2] - plan.low) * floors.CLIMB
        if distance < best then
            level, best = doors[at + 2], distance
        end
    end
    return level, best
end

local function floorAt(plan, north, west, height, current)
    local row, col = math.floor((plan.north - north) / plan.step), math.floor((plan.west - west) / plan.step)
    local best, level, gap = nil, nil, math.huge
    for index = 1, #plan.levels do
        local here = levelAt(plan, index, row, col)
        if here then
            local floor = index <= #plan.floors and index or plan.stairs[index - #plan.floors]
            local off = math.abs(here - height) - (floor == current and floors.KEEP or 0)
            if off < gap then
                best, level, gap = floor, here, off
            end
        end
    end
    return best, level
end

local function enter(map, x, y)
    local best, distance = nil, math.huge
    for _, entry in ipairs(gather(map, x, y, 0, false)) do
        local north, west = inside(entry, x, y)
        local height, door = nearestDoor(entry.plan, north, west)
        local floor, level = floorAt(entry.plan, north, west, height, nil)
        if floor and (best == nil or door < distance) then
            best, distance = { entry = entry, floor = floor }, door
            floors.height = level
        end
    end
    return best
end

local function resume(map, x, y)
    local left = xiv.charDB().floor
    xiv.charDB().floor = nil
    if left == nil or left.map ~= map or math.abs(left.x - x) > floors.RETURN or math.abs(left.y - y) > floors.RETURN then
        return
    end
    local here = floors.here
    local north, west = inside(here.entry, x, y)
    local floor, level = floorAt(here.entry.plan, north, west, left.height, nil)
    if left.key == here.entry.key and floor then
        here.floor, floors.height = floor, level
    end
end

local function follow(map, x, y)
    local here = floors.here
    if here and here.entry.map == map then
        local north, west = inside(here.entry, x, y)
        local floor, level = floorAt(here.entry.plan, north, west, floors.height, here.floor)
        if floor and math.abs(level - floors.height) > floors.LEAP.height and floors.doubts < floors.LEAP.waits and not IsFalling() then
            floors.doubts = floors.doubts + 1
            return
        elseif floor then
            floors.height, floors.doubts = level, 0
            if floor ~= here.floor then
                here.floor = floor
                floors.turn = floors.turn + 1
            end
            return
        end
    end
    local found = enter(map, x, y)
    if found then
        floors.here, floors.doubts = found, 0
        floors.turn = floors.turn + 1
        resume(map, x, y)
    elseif here and (here.entry.map ~= map or math.max(math.abs(x - here.entry.cx), math.abs(y - here.entry.cy)) > here.entry.reach) then
        floors.here = nil
        floors.turn = floors.turn + 1
    end
end

function floors.watch()
    local map, x, y = paper.standing()
    if map and IsIndoors() then
        follow(map, x, y)
    elseif floors.here then
        floors.here = nil
        floors.turn = floors.turn + 1
    end
end

function floors.newView(parent, level, mask)
    local view = { frame = CreateFrame("Frame", nil, parent), sheets = {}, free = {}, near = {}, mask = mask,
        map = nil, turn = nil, dim = 0, fromX = 0, fromY = 0, fromMap = nil }
    view.frame:SetAllPoints()
    view.frame:SetFrameLevel(level)
    view.veil = view.frame:CreateTexture(nil, "BACKGROUND")
    view.veil:SetAllPoints()
    view.veil:SetColorTexture(floors.VEIL_COLOR[1], floors.VEIL_COLOR[2], floors.VEIL_COLOR[3])
    view.veil:Hide()
    if mask then
        view.veil:AddMaskTexture(mask)
    end
    return view
end

local function take(view, entry, floor)
    local texture = table.remove(view.free)
    if texture == nil then
        texture = view.frame:CreateTexture(nil, "ARTWORK")
        paper.loose(texture)
        if view.mask then
            texture:AddMaskTexture(view.mask)
        end
    end
    local spec, cell = entry.plan.floors[floor], entry.plan.cell
    local wide, tall, left, top, width, height = spec[2], spec[3], spec[4], spec[5], spec[6], spec[7]
    texture:SetTexture(floors.FILES .. spec[1], "CLAMP", "CLAMP", "TRILINEAR")
    texture:SetTexCoord(left / wide, (left + width) / wide, top / tall, (top + height) / tall)
    texture:SetRotation(entry.turn)
    texture:SetAlpha(0)
    texture:Show()

    local north, west = spec[8] - height * cell / 2, spec[9] - width * cell / 2
    return { texture = texture, entry = entry, floor = floor, alpha = 0, goal = 0, after = nil,
        x = entry.x + entry.across * north - entry.over * west, y = entry.y + entry.over * north + entry.across * west,
        wide = width * cell * entry.scale, tall = height * cell * entry.scale }
end

local function release(view, key)
    local sheet = view.sheets[key]
    view.sheets[key] = nil
    sheet.texture:Hide()
    view.free[#view.free + 1] = sheet.texture
end

local function want(view, entry, goal)
    local here = floors.here
    local floor = here and here.entry.key == entry.key and here.floor or 1
    local key = entry.key * 10
    local wanted = view.sheets[key + floor]
    if wanted == nil then
        wanted = take(view, entry, floor)
        view.sheets[key + floor] = wanted
    end
    wanted.goal, wanted.after = goal, nil
    wanted.texture:SetDrawLayer("ARTWORK", 1)
    for other = 1, #entry.plan.floors do
        local sheet = view.sheets[key + other]
        if sheet and other ~= floor then
            sheet.after = wanted
            sheet.texture:SetDrawLayer("ARTWORK", 0)
        end
    end
end

local function inSight(view, entry)
    local reach = entry.reach / view.u
    return math.abs(entry.cy - view.y) / view.u < view.wide / 2 + reach and math.abs(entry.cx - view.x) / view.u < view.tall / 2 + reach
end

local function choose(view, share)
    local here = floors.here
    for _, sheet in pairs(view.sheets) do
        sheet.goal, sheet.after = 0, nil
    end
    if share > 0 then
        for _, entry in ipairs(view.near) do
            if inSight(view, entry) then
                want(view, entry, share)
            end
        end
    end
    if here and here.entry.map == view.map and (here.entry.plan.cave or xiv.setting("mapRooms")) then
        want(view, here.entry, 1)
    end
end

local function roomShare(u)
    local R = floors.ROOMS_AT
    if u >= R.none or not xiv.setting("mapRooms") then
        return 0
    end
    return math.min(1, (R.none - u) / (R.none - R.full))
end

function floors.place(view, map, x, y, u, wide, tall)
    if map ~= view.map then
        for key in pairs(view.sheets) do
            release(view, key)
        end
    end
    view.map, view.x, view.y, view.u, view.wide, view.tall, view.turn = map, x, y, u, wide, tall, floors.turn

    local share = roomShare(u)
    if share == 0 and floors.here == nil and next(view.sheets) == nil then
        return
    end
    if share > 0 and (view.fromMap ~= map or math.abs(x - view.fromX) > floors.SLACK or math.abs(y - view.fromY) > floors.SLACK) then
        view.fromMap, view.fromX, view.fromY = map, x, y
        view.near = gather(map, x, y, math.sqrt(wide * wide + tall * tall) / 2 * floors.ROOMS_AT.none + 2 * floors.SLACK, true)
    end
    choose(view, share)
    for _, sheet in pairs(view.sheets) do
        sheet.texture:SetSize(sheet.wide / u, sheet.tall / u)
        sheet.texture:SetPoint("CENTER", view.frame, "CENTER", (y - sheet.y) / u, (sheet.x - x) / u)
    end
end

local function ease(from, goal, elapsed)
    local to = from + (goal - from) * math.min(1, elapsed * floors.RATE)
    return math.abs(goal - to) < floors.DONE and goal or to
end

function floors.fade(view, elapsed)
    if view.turn ~= floors.turn then
        floors.place(view, view.map, view.x, view.y, view.u, view.wide, view.tall)
    end
    for key, sheet in pairs(view.sheets) do
        local waits = sheet.after and sheet.after.alpha < sheet.after.goal
        if sheet.alpha ~= sheet.goal and not waits then
            sheet.alpha = ease(sheet.alpha, sheet.goal, elapsed)
            sheet.texture:SetAlpha(sheet.alpha)
        end
        if sheet.alpha == 0 and sheet.goal == 0 then
            release(view, key)
        end
    end

    local here = floors.here
    local dim = here and here.entry.plan.cave and here.entry.map == view.map and floors.VEIL or 0
    if view.dim ~= dim then
        view.dim = ease(view.dim, dim, elapsed)
        view.veil:SetAlpha(view.dim)
        view.veil:SetShown(view.dim > 0)
    end
end

function floors.drop(view)
    for key in pairs(view.sheets) do
        release(view, key)
    end
    view.map, view.dim = nil, 0
    view.veil:Hide()
end

function floors.refresh()
    floors.turn = floors.turn + 1
end

local ticker = CreateFrame("Frame")

ticker:SetScript("OnUpdate", function(_, elapsed)
    floors.waited = floors.waited + elapsed
    if floors.waited >= (floors.here and floors.EVERY.inside or floors.EVERY.out) then
        floors.waited = 0
        floors.watch()
    end
end)

xiv.on("PLAYER_LOGOUT", function()
    local here = floors.here
    local map, x, y = paper.standing()
    if here and map then
        xiv.charDB().floor = { map = map, x = x, y = y, key = here.entry.key, height = floors.height }
    end
end)
