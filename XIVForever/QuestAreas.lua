local _, xiv = ...

local background = xiv.Background
local breathe = background.breathe
xiv.Outline.breathe = breathe

local areas = {}
xiv.QuestAreas = areas

areas.DROPS = 12
areas.SLOTS = { monster = 1, object = 2, item = 3 }
areas.EDGE = xiv.MEDIA .. "Textures\\AreaEdge"
areas.WIDTH = { inner = 9, outer = 7 }
areas.LIGHT = { rise = 0, fill = 0.24, line = 0.75, color = { 1, 146 / 255, 78 / 255 }, rim = { 226 / 255, 98 / 255, 32 / 255 } }
areas.PICKED = { rise = 1, line = 1, texture = xiv.MEDIA .. "Textures\\AreaShine", rim = { 32 / 255, 88 / 255, 222 / 255 } }
areas.SHINE = { time = 0.5, wide = 0.38, slant = 0.6, wait = 4, dim = 0.5, rim = { 190 / 255, 222 / 255, 1 } }
areas.REDRAW = 1.1
areas.REVEAL = 1.5
areas.MARGIN = 13
areas.SETTLE = 0.3
areas.KEPT = 20000
areas.STEPS = 2 ^ 16
areas.AHEAD = 40000
areas.LINK = 2 * xiv.Outline.GATHER
areas.ROW = 65536
areas.PROBE = { width = 2048, checks = 48, nudge = 4 }

areas.cache = {}
areas.quests = {}
areas.known = {}
areas.views = {}
areas.stale = true
areas.settling = false
areas.turned = false
areas.news = 0
areas.zones = nil
areas.era = 0

local shiner = CreateFrame("Frame")
areas.shiner = shiner

local function zoneOf(ui)
    local maps = rawget(_G, "XIVForeverMaps")
    return maps and maps[ui]
end

local function addSpawns(entry, slot, index, spawns)
    for zone, list in pairs(spawns or {}) do
        local ui = xiv.QUEST_MAPS[zone]
        if ui then
            local place = entry[ui]
            if place == nil then
                place = { {}, {}, {}, extra = {} }
                entry[ui] = place
            end
            local points = place.extra
            if slot then
                points = place[slot][index] or {}
                place[slot][index] = points
            end
            for _, point in ipairs(list) do
                if point[1] >= 0 then
                    points[#points + 1], points[#points + 2] = point[1] / 100, point[2] / 100
                end
            end
        end
        breathe()
    end
end

local function addDrops(entry, index, db, item)
    local npcs = db.Item.npcDrops(item) or {}
    for at = 1, math.min(#npcs, areas.DROPS) do
        addSpawns(entry, 3, index, db.Npc.spawns(npcs[at]))
    end
    local objects = db.Item.objectDrops(item) or {}
    for at = 1, math.min(#objects, areas.DROPS) do
        addSpawns(entry, 3, index, db.Object.spawns(objects[at]))
    end
end

local function read(db, id)
    local entry = {}
    local objectives = db.Quest.objectives(id) or {}
    for index, source in ipairs(objectives[1] or {}) do
        addSpawns(entry, 1, index, db.Npc.spawns(source[1]))
    end
    for index, source in ipairs(objectives[2] or {}) do
        addSpawns(entry, 2, index, db.Object.spawns(source[1]))
    end
    for index, source in ipairs(objectives[3] or {}) do
        addDrops(entry, index, db, source[1])
    end
    for _, row in ipairs(db.Quest.extraObjectives(id) or {}) do
        addSpawns(entry, nil, nil, row[1])
    end
    return entry
end

local function entryOf(id)
    local entry, db = areas.cache[id], xiv.QuestMarks.db
    if entry == nil and db then
        entry = read(db, id)
        areas.cache[id] = entry
    end
    return entry or {}
end

local function append(points, more)
    for index = 1, #more do
        points[#points + 1] = more[index]
    end
end

function areas.points(id, ui, points)
    local place = entryOf(id)[ui]
    if place == nil then
        return points
    end
    local seen = { 0, 0, 0 }
    for _, objective in ipairs(C_QuestLog.GetQuestObjectives(id) or {}) do
        local slot = areas.SLOTS[objective.type]
        if slot then
            seen[slot] = seen[slot] + 1
            local part = place[slot][seen[slot]]
            if part and not objective.finished then
                append(points, part)
            end
        end
    end
    append(points, place.extra)
    return points
end

local function crossable(id)
    local zones, shared = {}, {}
    for ui in pairs(entryOf(id)) do
        local zone = zoneOf(ui)
        if zone and zone.dungeon == nil and not xiv.WorldMap.UNDER[ui] then
            zones[ui], shared[zone.map] = zone, (shared[zone.map] or 0) + 1
        end
    end
    for ui, zone in pairs(zones) do
        if shared[zone.map] == 1 then
            zones[ui] = nil
        end
    end
    return zones
end

local function scatter(id, zones)
    local paper, reach = xiv.PaperMap, 0
    for _, zone in pairs(zones) do
        reach = math.max(reach, zone.span / paper.ZONE_PX * areas.LINK)
    end

    local lands = {}
    for ui, zone in pairs(zones) do
        local cells, yards = lands[zone.map] or {}, zone.span / paper.ZONE_PX
        lands[zone.map] = cells
        local points = areas.points(id, ui, {})
        for at = 1, #points, 2 do
            local x, y = paper.texel(zone, points[at], points[at + 1])
            x, y = x * yards - zone.left, y * yards - zone.top
            local key = math.floor(x / reach) * areas.ROW + math.floor(y / reach)
            local cell = cells[key] or { key = key, joined = false }
            cells[key] = cell
            cell[#cell + 1], cell[#cell + 2], cell[#cell + 3] = x, y, ui
        end
        breathe()
    end
    return lands
end

local function cluster(cells, first)
    local group, places, count = { first }, {}, 0
    first.joined = true
    local at = 1
    while group[at] do
        local cell = group[at]
        for index = 3, #cell, 3 do
            if not places[cell[index]] then
                places[cell[index]], count = true, count + 1
            end
        end
        for row = -areas.ROW, areas.ROW, areas.ROW do
            for step = -1, 1 do
                local near = cells[cell.key + row + step]
                if near and not near.joined then
                    near.joined = true
                    group[#group + 1] = near
                end
            end
        end
        at = at + 1
    end
    return group, places, count
end

local function newQuest(id)
    return { id = id, key = id, joint = false, home = nil, done = 0, tracked = false, places = nil, shapes = {}, parts = {}, spots = {}, split = nil }
end

local function newPart(id, group, places)
    local part, spots = newQuest(id), {}
    part.key, part.joint, part.places = part, true, places
    for _, cell in ipairs(group) do
        for at = 1, #cell, 3 do
            spots[#spots + 1], spots[#spots + 2] = cell[at], cell[at + 1]
        end
    end
    for ui in pairs(places) do
        part.spots[ui] = spots
    end
    return part
end

local function divide(quest)
    quest.split, quest.parts, quest.spots = quest.done, {}, {}
    if xiv.setting("mapShapes") == "game" then
        return
    end
    local single = {}
    for _, cells in pairs(scatter(quest.id, crossable(quest.id))) do
        for _, cell in pairs(cells) do
            if not cell.joined then
                local group, places, count = cluster(cells, cell)
                if count > 1 then
                    quest.parts[#quest.parts + 1] = newPart(quest.id, group, places)
                else
                    single[#single + 1] = group
                end
                breathe()
            end
        end
    end

    for _, part in ipairs(quest.parts) do
        for ui in pairs(part.places) do
            quest.spots[ui] = quest.spots[ui] or {}
        end
    end
    for _, group in ipairs(single) do
        local spots = quest.spots[group[1][3]]
        for _, cell in ipairs(spots and group or {}) do
            for at = 1, #cell, 3 do
                spots[#spots + 1], spots[#spots + 2] = cell[at], cell[at + 1]
            end
        end
    end
end

local function slant(loop)
    local normals, count = {}, #loop
    local px, py, x, y = loop[count - 1], loop[count], loop[1], loop[2]
    for at = 1, count, 2 do
        local after = at + 2 <= count and at + 2 or 1
        local nx, ny = loop[after], loop[after + 1]
        local dx, dy = nx - px, ny - py
        local length = math.sqrt(dx * dx + dy * dy)
        normals[at], normals[at + 1] = dy / length, -dx / length
        px, py, x, y = x, y, nx, ny
    end
    return normals
end

local function newShape(ui, loops)
    local shape = { ui = ui, loops = loops, normals = {}, points = 0, bands = xiv.Outline.bands(loops, xiv.Outline.FILL_FIT),
        left = math.huge, top = math.huge, right = -math.huge, bottom = -math.huge,
        done = nil, traced = false, listed = false, unsure = false, samples = nil, blobs = 0, within = {} }
    for index, loop in ipairs(loops) do
        shape.normals[index] = slant(loop)
        shape.points = shape.points + #loop / 2
        for at = 1, #loop, 2 do
            shape.left, shape.right = math.min(shape.left, loop[at]), math.max(shape.right, loop[at])
            shape.top, shape.bottom = math.min(shape.top, loop[at + 1]), math.max(shape.bottom, loop[at + 1])
        end
        breathe()
    end
    shape.fills = #shape.bands / xiv.Outline.BAND
    return shape
end

local function spotsIn(quest, ui, zone)
    local spots = quest.spots[ui]
    if spots == nil then
        local points = areas.points(quest.id, ui, {})
        for at = 1, #points, 2 do
            points[at], points[at + 1] = xiv.PaperMap.texel(zone, points[at], points[at + 1])
        end
        return points
    end
    local points, yards = {}, zone.span / xiv.PaperMap.ZONE_PX
    for at = 1, #spots, 2 do
        points[at], points[at + 1] = (spots[at] + zone.left) / yards, (spots[at + 1] + zone.top) / yards
    end
    return points
end

local function aroundSpawns(quest, ui, zone)
    local points = spotsIn(quest, ui, zone)
    if #points == 0 and quest.spots[ui] == nil then
        return nil
    end
    breathe()
    local shape = newShape(ui, #points > 0 and xiv.Outline.around(points) or {})
    shape.listed = true
    return shape
end

local function newProbe()
    local probe = CreateFrame("QuestPOIFrame", nil, UIParent)
    probe:SetAlpha(0)
    probe:EnableMouse(false)
    probe:EnableMerging(false)
    probe:SetPoint("TOPLEFT")
    return probe
end

local function aim(id, ui, zone)
    local paper, width = xiv.PaperMap, areas.PROBE.width
    local left, top = paper.texel(zone, 0, 0)
    local right, bottom = paper.texel(zone, 1, 1)
    local probe = areas.probe or newProbe()
    areas.probe = probe
    probe:SetSize(width, width * (bottom - top) / (right - left))
    probe:SetMapID(ui)
    probe:Show()
    probe:GetRect()
    probe:DrawNone()
    probe:DrawBlob(id, true)

    return function(x, y)
        return probe:UpdateMouseOverTooltip((x - left) / (right - left), (y - top) / (bottom - top)) == id
    end, left, top, right, bottom
end

local function holds(near, loops)
    local left, top = xiv.PaperMap.texel(near.zone, 0, 0)
    local right, bottom = xiv.PaperMap.texel(near.zone, 1, 1)
    left, right = near.x + left * near.scale, near.x + right * near.scale
    top, bottom = near.y + top * near.scale, near.y + bottom * near.scale
    for _, loop in ipairs(loops) do
        local x, y = 0, 0
        for at = 1, #loop, 2 do
            x, y = x + loop[at], y + loop[at + 1]
        end
        x, y = 2 * x / #loop, 2 * y / #loop
        if x < left or x > right or y < top or y > bottom then
            return false
        end
    end
    return true
end

local function rest()
    areas.probe:DrawNone()
    areas.probe:Hide()
end

local function sample(shape, inside)
    local nudge, samples = areas.PROBE.nudge, {}
    local step = 2 * math.max(1, math.floor(shape.points / areas.PROBE.checks))
    for index, loop in ipairs(shape.loops) do
        local normals = shape.normals[index]
        for at = 1, #loop, step do
            for side = -nudge, nudge, 2 * nudge do
                local x, y = loop[at] + side * normals[at], loop[at + 1] + side * normals[at + 1]
                samples[#samples + 1], samples[#samples + 2], samples[#samples + 3] = x, y, inside(x, y)
            end
        end
    end
    return samples
end

local function fromGame(id, ui, zone)
    local blobs = GetQuestPOIBlobCount(id)
    if blobs == 0 then
        return nil
    end
    local inside, left, top, right, bottom = aim(id, ui, zone)
    local loops = xiv.Outline.within(inside, left, top, right, bottom)
    if #loops == 0 then
        rest()
        return nil
    end
    local shape = newShape(ui, loops)
    shape.traced, shape.blobs, shape.samples = true, blobs, sample(shape, inside)
    rest()
    for _, near in ipairs(xiv.WorldMap.around(ui)) do
        shape.within[near.ui] = holds(near, loops)
    end
    return shape
end

local function changed(id, shape)
    local blobs = GetQuestPOIBlobCount(id)
    if not shape.traced then
        return blobs > 0
    elseif blobs ~= shape.blobs then
        return true
    end
    local inside, samples = aim(id, shape.ui, zoneOf(shape.ui)), shape.samples
    local differs = false
    for at = 1, #samples, 3 do
        differs = differs or inside(samples[at], samples[at + 1]) ~= samples[at + 2]
    end
    rest()
    return differs
end

local function progress(id)
    local objectives = C_QuestLog.GetQuestObjectives(id) or {}
    local done = #objectives * areas.STEPS
    for index, objective in ipairs(objectives) do
        if objective.finished then
            done = done + 2 ^ index
        end
    end
    return done
end

local function before(quest, ui, other)
    return ui == quest.home or (other ~= quest.home and ui < other)
end

local function covers(beside, view, quest)
    local ui, other = beside.ui, quest.shapes[beside.ui]
    return quest.shapes[view.ui].within[ui] and other ~= nil and (other.listed or (other.points > 0 and before(quest, ui, view.ui)))
end

local function carries(beside, view, part)
    return part.places[beside.ui] and before(part, beside.ui, view.ui) and (beside.held[part] ~= nil or view.held[part] == nil)
end

local function drawnBeside(view, quest)
    local shape, takes = quest.shapes[view.ui], quest.joint and carries or covers
    if not quest.joint and (shape == nil or not shape.traced) then
        return false
    end
    for _, beside in ipairs(areas.views) do
        if beside ~= view and beside.layer == view.layer and beside.how ~= "off" and takes(beside, view, quest) then
            return true
        end
    end
    return false
end

local function stranger(view, quest)
    return quest.joint and not quest.places[view.ui]
end

local function lookFor(view, quest)
    if view.how == "off" or stranger(view, quest) or drawnBeside(view, quest) then
        return nil
    elseif quest.id == view.id then
        return areas.PICKED
    elseif view.how == "all" or (view.how == "tracked" and quest.tracked) then
        return areas.LIGHT
    end
    return nil
end

local function colorFill(piece, look)
    if look.texture then
        piece:SetTexture(look.texture, "CLAMP", "CLAMP")
        piece:SetTexCoord(0, 0, 0, 1)
        piece:SetAlpha(1)
        return
    end
    piece:SetColorTexture(look.color[1], look.color[2], look.color[3])
    piece:SetAlpha(look.fill)
end

local function colorEdge(piece, look)
    piece:SetVertexColor(look.rim[1], look.rim[2], look.rim[3], look.line)
end

local function dress(view, patch, look)
    patch.look = look
    patch.frame:SetFrameLevel(view.layer:GetFrameLevel() + 1 + look.rise)
    for _, piece in ipairs(patch.fill) do
        colorFill(piece, look)
    end
    for _, piece in ipairs(patch.edge) do
        colorEdge(piece, look)
    end
end

local function inSight(view, shape)
    local margin, scale = areas.MARGIN, view.scale
    local x, y = view.x + view.middle * view.wide, view.middle * view.tall - view.y
    return x + shape.right * scale > -margin and x + shape.left * scale < view.wide + margin
        and y + shape.bottom * scale > -margin and y + shape.top * scale < view.tall + margin
end

local function fits(view, patch, slack)
    local drawn = patch.drawn
    return view.scale <= drawn * slack and view.scale * slack >= drawn
end

local function move(view, patch)
    local shape, scale = patch.shape, view.scale
    local x, y = view.x / scale + shape.left, view.y / scale - shape.top
    if x ~= patch.x or y ~= patch.y or scale ~= patch.scale then
        patch.x, patch.y, patch.scale = x, y, scale
        patch.frame:SetScale(scale)
        patch.frame:SetPoint("TOPLEFT", view.layer, view.point, x, y)
    end
end

local function reveal(view)
    for _, patch in pairs(view.held) do
        local shown = patch.wanted ~= nil and patch.wanted == patch.look and inSight(view, patch.shape)
            and (patch.shown or fits(view, patch, areas.REVEAL))
        if shown then
            move(view, patch)
        end
        if shown ~= patch.shown then
            patch.shown = shown
            patch.frame:SetShown(shown)
        end
    end
end

local function arrange(view)
    for _, quest in ipairs(areas.quests) do
        local look, patch = lookFor(view, quest), view.held[quest.key]
        if patch then
            patch.wanted = look
            if look and look ~= patch.look and (patch.shown or look == areas.PICKED) then
                dress(view, patch, look)
            end
        end
    end
    reveal(view)
end

local function arrangeAll()
    for _, view in ipairs(areas.views) do
        arrange(view)
    end
end

local function glint(u)
    if u <= 0 or u >= 1 then
        return 0
    end
    return (4 * u * (1 - u)) ^ 2
end

local function sweep(patch, t, was)
    local S, shape = areas.SHINE, patch.shape
    local span = shape.right - shape.left + S.slant * (shape.bottom - shape.top)
    local across, turn = 1 / (S.wide * span), 1 / S.wide + 1
    local down = S.slant * across
    local start = 1 - across * shape.left - down * shape.top
    local now, before = start - t * turn, start - was * turn

    local bands, size = shape.bands, xiv.Outline.BAND
    for index = 1, patch.fills do
        local at = (index - 1) * size
        local top, bottom = bands[at + 1] * down + now, bands[at + 2] * down + now
        patch.fill[index]:SetTexCoord(bands[at + 3] * across + top, 0, bands[at + 4] * across + bottom, 1,
            bands[at + 5] * across + top, 0, bands[at + 6] * across + bottom, 1)
    end

    local rim, light, line = areas.PICKED.rim, S.rim, areas.PICKED.line
    local count = 0
    for _, loop in ipairs(shape.loops) do
        for at = 1, #loop, 2 do
            count = count + 1
            local u = loop[at] * across + loop[at + 1] * down
            local level = glint(u + now)
            if level > 0 or glint(u + before) > 0 then
                patch.edge[count]:SetVertexColor(rim[1] + (light[1] - rim[1]) * level, rim[2] + (light[2] - rim[2]) * level,
                    rim[3] + (light[3] - rim[3]) * level, line)
            end
        end
    end
end

local function stopShine()
    if shiner.patch then
        sweep(shiner.patch, 1, shiner.t)
    end
    shiner.view, shiner.patch = nil, nil
    shiner:SetScript("OnUpdate", nil)
end

local function free(view, key)
    local patch = view.held[key]
    if shiner.patch == patch then
        stopShine()
    end
    view.held[key] = nil
    patch.wanted, patch.shown, patch.free = nil, false, true
    patch.frame:Hide()
end

local function readLog()
    areas.stale = false
    local entries = C_QuestLog.GetNumQuestLogEntries()
    if xiv.isSecret(entries) then
        return
    end
    local ids = {}
    for index = 1, entries do
        local info = C_QuestLog.GetInfo(index)
        if info and not info.isHeader and not info.isHidden and not xiv.isSecret(info.questID) then
            ids[#ids + 1] = info.questID
        end
    end

    local quests, known = {}, {}
    for _, id in ipairs(ids) do
        breathe()
        if C_QuestLog.GetLogIndexForQuestID(id) and not C_QuestLog.IsComplete(id) then
            local quest = areas.known[id] or newQuest(id)
            quest.home = GetQuestUiMapID(id, true)
            quest.done, quest.tracked = progress(id), C_QuestLog.GetQuestWatchType(id) ~= nil
            if quest.split ~= quest.done then
                divide(quest)
            end
            quests[#quests + 1], known[id] = quest, quest
            for _, part in ipairs(quest.parts) do
                part.home, part.done, part.tracked = quest.home, quest.done, quest.tracked
                quests[#quests + 1], known[part] = part, part
            end
        end
    end
    areas.quests, areas.known, areas.zones = quests, known, nil
    for id in pairs(areas.cache) do
        if known[id] == nil then
            areas.cache[id] = nil
        end
    end

    for _, view in ipairs(areas.views) do
        for key in pairs(view.held) do
            if known[key] == nil then
                free(view, key)
            end
        end
    end
    arrangeAll()
end

local function build(quest, ui)
    local id, zone = quest.id, zoneOf(ui)
    local era, news, done = areas.era, areas.news, quest.done
    local shape
    if xiv.setting("mapShapes") == "game" then
        shape = fromGame(id, ui, zone) or aroundSpawns(quest, ui, zone)
    else
        shape = aroundSpawns(quest, ui, zone) or fromGame(id, ui, zone)
    end
    shape = shape or newShape(ui, {})
    if era == areas.era and news == areas.news then
        shape.done = done
    end
    quest.shapes[ui] = shape
    for _, view in ipairs(areas.views) do
        if shape.points == 0 and view.ui == ui and view.held[quest.key] then
            free(view, quest.key)
        end
    end
    arrangeAll()
end

local function confirm(quest, ui)
    local shape, news = quest.shapes[ui], areas.news
    if changed(quest.id, shape) then
        shape.done = nil
    end
    shape.unsure = news ~= areas.news
end

local function shortage(patch, shape)
    return math.max(0, shape.fills - #patch.fill) + math.max(0, shape.points - #patch.edge)
end

local function fitting(view, shape)
    local best, least = nil, math.huge
    for _, patch in ipairs(view.patches) do
        if patch.free then
            local short = shortage(patch, shape)
            local cost = short > 0 and areas.KEPT + short or #patch.fill + #patch.edge
            if cost < least then
                best, least = patch, cost
            end
        end
    end
    return best
end

local function room(view, shape)
    local patch = fitting(view, shape)
    local short = patch and shortage(patch, shape) or shape.fills + shape.points
    return view.made + short <= areas.KEPT
end

local function newPatch(view)
    local patch = { frame = CreateFrame("Frame", nil, view.layer), fill = {}, edge = {}, fills = 0, edges = 0, shape = nil, look = nil,
        drawn = 1, x = nil, y = nil, scale = nil, wanted = nil, shown = false, free = true }
    patch.frame:Hide()
    view.patches[#view.patches + 1] = patch
    return patch
end

local function claim(view, shape)
    if not room(view, shape) then
        for key, patch in pairs(view.held) do
            if not patch.wanted then
                free(view, key)
                if room(view, shape) then
                    break
                end
            end
        end
    end
    local patch = fitting(view, shape) or newPatch(view)
    patch.free = false
    return patch
end

local function newPiece(view, patch, layer)
    local piece = patch.frame:CreateTexture(nil, layer)
    xiv.PaperMap.loose(piece)
    piece:SetAllPoints()
    if view.mask then
        piece:AddMaskTexture(view.mask)
    end
    view.made = view.made + 1
    return piece
end

local function reserve(view, patch, shape)
    while #patch.fill < shape.fills do
        local piece = newPiece(view, patch, "ARTWORK")
        colorFill(piece, patch.look)
        piece:Hide()
        patch.fill[#patch.fill + 1] = piece
        breathe()
    end
    while #patch.edge < shape.points do
        local piece = newPiece(view, patch, "OVERLAY")
        piece:SetTexture(areas.EDGE, "CLAMP", "CLAMP")
        colorEdge(piece, patch.look)
        piece:Hide()
        patch.edge[#patch.edge + 1] = piece
        breathe()
    end
end

local function paint(view, patch, look)
    if patch.look == look then
        return
    end
    patch.look = nil
    for _, piece in ipairs(patch.fill) do
        colorFill(piece, look)
        breathe()
        if patch.look then
            return
        end
    end
    for _, piece in ipairs(patch.edge) do
        colorEdge(piece, look)
        breathe()
        if patch.look then
            return
        end
    end
    patch.look = look
    patch.frame:SetFrameLevel(view.layer:GetFrameLevel() + 1 + look.rise)
end

local function showFirst(pieces, shown, count)
    for index = shown + 1, count do
        pieces[index]:Show()
    end
    for index = count + 1, shown do
        pieces[index]:Hide()
    end
end

local function layFill(patch, shape)
    local left, top, right, bottom = shape.left, shape.top, shape.right, shape.bottom
    local bands, size = shape.bands, xiv.Outline.BAND
    for index = 1, shape.fills do
        local at, piece = (index - 1) * size, patch.fill[index]
        local high, low = top - bands[at + 1], bottom - bands[at + 2]
        piece:SetVertexOffset(UPPER_LEFT_VERTEX, bands[at + 3] - left, high)
        piece:SetVertexOffset(LOWER_LEFT_VERTEX, bands[at + 4] - left, low)
        piece:SetVertexOffset(UPPER_RIGHT_VERTEX, bands[at + 5] - right, high)
        piece:SetVertexOffset(LOWER_RIGHT_VERTEX, bands[at + 6] - right, low)
        breathe()
    end
    showFirst(patch.fill, patch.fills, shape.fills)
    patch.fills = shape.fills
end

local function layEdge(view, patch, shape)
    local scale = view.scale
    local left, top, right, bottom = shape.left, shape.top, shape.right, shape.bottom
    local inner, outer = areas.WIDTH.inner * view.width / scale, areas.WIDTH.outer * view.width / scale
    local count = 0
    for index, loop in ipairs(shape.loops) do
        local normals = shape.normals[index]
        local x, y, nx, ny = loop[#loop - 1], loop[#loop], normals[#loop - 1], normals[#loop]
        for at = 1, #loop, 2 do
            count = count + 1
            local piece = patch.edge[count]
            local tx, ty, tnx, tny = loop[at], loop[at + 1], normals[at], normals[at + 1]
            piece:SetVertexOffset(UPPER_LEFT_VERTEX, x - nx * inner - left, top - y + ny * inner)
            piece:SetVertexOffset(LOWER_LEFT_VERTEX, x + nx * outer - left, bottom - y - ny * outer)
            piece:SetVertexOffset(UPPER_RIGHT_VERTEX, tx - tnx * inner - right, top - ty + tny * inner)
            piece:SetVertexOffset(LOWER_RIGHT_VERTEX, tx + tnx * outer - right, bottom - ty - tny * outer)
            x, y, nx, ny = tx, ty, tnx, tny
            breathe()
        end
    end
    showFirst(patch.edge, patch.edges, count)
    patch.edges, patch.drawn = count, scale
end

local function lay(view, quest)
    local ui, key = view.ui, quest.key
    local shape = quest.shapes[ui]
    local patch = claim(view, shape)
    paint(view, patch, lookFor(view, quest) or patch.look or areas.PICKED)
    reserve(view, patch, shape)
    patch.shape = shape
    patch.frame:SetSize(shape.right - shape.left, shape.bottom - shape.top)
    layFill(patch, shape)
    layEdge(view, patch, shape)
    if view.ui ~= ui or areas.known[key] ~= quest then
        patch.free = true
        return
    end

    if view.held[key] then
        free(view, key)
    end
    view.held[key], patch.x = patch, nil
    if quest.joint then
        arrangeAll()
    else
        arrange(view)
    end
end

local function widen(view, quest)
    local patch = view.held[quest.key]
    layEdge(view, patch, patch.shape)
    reveal(view)
end

local function tint(view, quest)
    paint(view, view.held[quest.key], lookFor(view, quest))
    reveal(view)
end

local function find(quest)
    local entry = entryOf(quest.id)
    quest.places = {}
    for ui in pairs(entry) do
        if zoneOf(ui) then
            quest.places[ui] = true
        end
    end
end

local function lacks(view, quest)
    if stranger(view, quest) then
        return nil
    end
    local shape = quest.shapes[view.ui]
    if shape == nil or shape.done ~= quest.done then
        return build
    elseif shape.unsure then
        return confirm
    elseif shape.points == 0 then
        return nil
    end
    local patch = view.held[quest.key]
    if patch == nil or patch.shape ~= shape then
        return lay
    elseif not fits(view, patch, areas.REDRAW) then
        return widen
    elseif (lookFor(view, quest) or patch.look) ~= patch.look then
        return tint
    end
    return nil
end

local function awaited(view, quest)
    local shape = quest.shapes[view.ui]
    if lookFor(view, quest) and (shape == nil or shape.points == 0 or inSight(view, shape)) then
        return lacks(view, quest)
    end
    return nil
end

local function pressing()
    for _, view in ipairs(areas.views) do
        if view.how ~= "off" and view.layer:IsVisible() then
            local picked = areas.known[view.id or 0]
            local job = picked and awaited(view, picked)
            if job then
                return job, view, picked
            end
            for _, quest in ipairs(areas.quests) do
                job = awaited(view, quest)
                if job then
                    return job, view, quest
                end
            end
        end
    end
    return nil
end

local function timely(view, quest, job)
    if job == widen then
        return not areas.settling
    elseif job == lay then
        return lookFor(view, quest) ~= nil or room(view, quest.shapes[view.ui])
    end
    return job ~= nil
end

local function coming()
    for _, view in ipairs(areas.views) do
        if view.how ~= "off" then
            for _, quest in ipairs(areas.quests) do
                if view.ahead or lookFor(view, quest) then
                    local job = lacks(view, quest)
                    if timely(view, quest, job) then
                        return job, view, quest
                    end
                end
            end
        end
    end
    return nil
end

local function viewed(ui)
    for _, view in ipairs(areas.views) do
        if view.ui == ui then
            return true
        end
    end
    return false
end

local function busiest()
    local counts, zones = {}, {}
    for _, quest in ipairs(areas.quests) do
        for ui in pairs(quest.places) do
            if counts[ui] == nil then
                counts[ui], zones[#zones + 1] = 0, ui
            end
            counts[ui] = counts[ui] + 1
        end
    end
    table.sort(zones, function(a, b)
        return counts[a] > counts[b] or (counts[a] == counts[b] and a < b)
    end)
    return zones
end

local function elsewhere()
    for _, quest in ipairs(areas.quests) do
        if quest.places == nil then
            return find, quest
        end
    end
    areas.zones = areas.zones or busiest()

    local pieces = 0
    for _, ui in ipairs(areas.zones) do
        for _, quest in ipairs(areas.quests) do
            local shape = quest.shapes[ui]
            if pieces >= areas.AHEAD and shape and not viewed(ui) then
                quest.shapes[ui] = nil
            elseif pieces < areas.AHEAD and quest.places[ui] then
                if shape == nil or (shape.done ~= nil and shape.done ~= quest.done) then
                    return build, quest, ui
                end
                pieces = pieces + shape.fills + shape.points
            end
        end
    end
    return nil
end

local function shading()
    for _, view in ipairs(areas.views) do
        if view.how ~= "off" then
            return true
        end
    end
    return false
end

local function work()
    while true do
        if areas.stale then
            readLog()
        end
        if areas.turned then
            areas.turned = false
            arrangeAll()
        end
        local job, view, quest = pressing()
        if job == nil then
            background.relax()
            job, view, quest = coming()
        end
        if job == build or job == confirm then
            job(quest, view.ui)
        elseif job then
            job(view, quest)
        else
            local task, whose, ui = elsewhere()
            if task == nil or not shading() then
                return
            end
            task(whose, ui)
        end
        breathe()
    end
end

areas.worker = background.add(work, function()
    return pressing() ~= nil
end)

function areas.newView(layer, point, width, mask, ahead)
    local view = { layer = layer, point = point, middle = point == "CENTER" and 0.5 or 0, width = width, mask = mask, ahead = ahead,
        patches = {}, held = {}, made = 0, ui = nil, how = "off", id = nil,
        x = 0, y = 0, scale = 1, wide = 0, tall = 0, rescaled = 0 }
    areas.views[#areas.views + 1] = view
    return view
end

function areas.load(view, ui, how, id)
    if shiner.view == view and id ~= view.id then
        stopShine()
    end
    local turned = (how == "off") ~= (view.how == "off")
    if how ~= "off" and ui ~= view.ui then
        for key in pairs(view.held) do
            free(view, key)
        end
        view.ui, turned = ui, true
    end
    view.how, view.id = how, id
    areas.turned = areas.turned or turned
    arrange(view)
    background.wake(areas.worker)
end

local function settle()
    local left = 0
    for _, view in ipairs(areas.views) do
        left = math.max(left, view.rescaled + areas.SETTLE - GetTime())
    end
    if left > 0 then
        C_Timer.After(left, settle)
    else
        areas.settling = false
        background.wake(areas.worker)
    end
end

function areas.place(view, x, y, scale, wide, tall)
    local rescaled = scale ~= view.scale
    view.x, view.y, view.scale, view.wide, view.tall = x, y, scale, wide, tall
    reveal(view)
    if rescaled then
        view.rescaled = GetTime()
        background.wake(areas.worker)
        if not areas.settling then
            areas.settling = true
            C_Timer.After(areas.SETTLE, settle)
        end
    end
end

local function centred(view, shape)
    local x = view.x + view.middle * view.wide + (shape.left + shape.right) / 2 * view.scale
    local y = view.middle * view.tall - view.y + (shape.top + shape.bottom) / 2 * view.scale
    return x > 0 and x < view.wide and y > 0 and y < view.tall
end

local function pickedPatch(view)
    local quest = areas.known[shiner.id]
    for _, part in ipairs(quest and quest.parts or {}) do
        local patch = part.places[shiner.ui] and view.held[part]
        if patch and patch.shown then
            return patch
        end
    end
    local patch = view.ui == shiner.ui and view.held[shiner.id]
    return patch and patch.shown and patch or nil
end

local function lightUp()
    for _, view in ipairs(shiner.views) do
        local patch = view.id == shiner.id and pickedPatch(view)
        if patch then
            local still = view.x == shiner.x and view.y == shiner.y
            shiner.x, shiner.y = view.x, view.y
            if view.layer:IsVisible() and view.layer:GetAlpha() >= areas.SHINE.dim and (still or centred(view, patch.shape)) then
                shiner.view, shiner.patch, shiner.at, shiner.t = view, patch, GetTime(), 0
            end
            return
        end
    end
end

local function shining()
    if shiner.patch == nil then
        lightUp()
        if shiner.patch == nil and GetTime() - shiner.at >= areas.SHINE.wait then
            stopShine()
        end
        return
    end
    local t = (GetTime() - shiner.at) / areas.SHINE.time
    if t >= 1 then
        stopShine()
        return
    end
    sweep(shiner.patch, t, shiner.t)
    shiner.t = t
end

function areas.shine(views, ui, id)
    stopShine()
    shiner.views, shiner.ui, shiner.id = views, ui, id
    shiner.at, shiner.x, shiner.y = GetTime(), nil, nil
    shiner:SetScript("OnUpdate", shining)
end

function areas.forget()
    areas.era = areas.era + 1
    areas.stale = true
    for _, quest in ipairs(areas.quests) do
        quest.split = nil
        for ui, shape in pairs(quest.shapes) do
            if viewed(ui) then
                shape.done = nil
            else
                quest.shapes[ui] = nil
            end
        end
    end
    background.wake(areas.worker)
end

local function doubt()
    local asking = xiv.setting("mapShapes") == "game"
    areas.news = areas.news + 1
    for _, quest in ipairs(areas.quests) do
        for _, shape in pairs(quest.shapes) do
            shape.unsure = asking or not shape.listed
        end
    end
    background.wake(areas.worker)
end

local function reread()
    areas.stale = true
    background.wake(areas.worker)
end

xiv.on("PLAYER_ENTERING_WORLD", reread)
xiv.on("QUEST_LOG_UPDATE", reread)
xiv.on("QUEST_ACCEPTED", reread)
xiv.on("QUEST_REMOVED", reread)
xiv.on("QUEST_WATCH_LIST_CHANGED", reread)
xiv.on("QUEST_POI_UPDATE", doubt)
