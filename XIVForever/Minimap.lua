local _, xiv = ...

local tr = xiv.text

local minimap = {}
xiv.Minimap = minimap

local paper = xiv.PaperMap

minimap.SCALE = 0.8
minimap.EDGE = { x = 42, y = 61 }
minimap.REACH = { x = 134.2, y = 139.6 }
minimap.SIZE = 258
minimap.UNIT = 0.75
minimap.DISC = 224
minimap.LETTERS = { "N", "W", "S", "E" }
minimap.PLACES = {
    ring = { -1.55, 2.4 },
    N = { -3.05, -118.2 },
    W = { -127.8, 0.5 },
    S = { -1.05, 121.2 },
    E = { 120.3, 2 },
    zoomIn = { 118.6, -30 },
    zoomOut = { 118.6, 24.1 },
    cog = { 114.7, 60 },
}
minimap.MENU_LEVEL = 40
minimap.CALENDAR = "/calendar"
minimap.CLOCK = "/click TimeManagerClockButton"
minimap.SUN_ORBIT = 131.5
minimap.ZOOM_MIN = 0.5
minimap.ZOOM_MAX = 3
minimap.ZOOM_STEP = 1.25
minimap.TEXT = { size = 17.6, axis = "%s:%d", to = "CENTER", x = 0, base = 151.6, align = 0.5, shadeRise = 5.5 }
minimap.MARK = { size = 32, offer = 24, reach = 80, arrow = 98, every = 0.25 }
minimap.TEXT_COLOR = { 238 / 255, 225 / 255, 197 / 255 }
minimap.BOTTOM = 160
minimap.QUEST_EVENTS = { "QUEST_LOG_UPDATE", "QUEST_POI_UPDATE", "QUEST_WATCH_LIST_CHANGED",
    "USER_WAYPOINT_UPDATED" }
minimap.ICON_COORDS = { 0.08, 0.92, 0.08, 0.92 }
minimap.COVER = 110
minimap.YARDS = { wild = 1.15, town = 0.6, cave = 0.6, room = 0.3 }
minimap.EASE = 5
minimap.LEVELS = { ground = 2, city = 10, areas = 12, route = 14, decor = 16 }
minimap.LAYERS = { marks = -4, party = -2 }
minimap.GAME = { radii = { 150, 120, 90, 60, 40, 25 }, radius = 70, grain = 0.42, rock = { 160 / 255, 138 / 255, 80 / 255 },
    tone = xiv.MEDIA .. "Textures\\MapFloor", plain = -1, cols = 8, rows = 8, plug = { size = 13, y = 0, color = { 229 / 255, 224 / 255, 186 / 255 } } }
minimap.AREA_EDGE = 0.75
minimap.MASK = "Interface\\CharacterFrame\\TempPortraitAlphaMask"

minimap.ui = nil
minimap.yards = nil
minimap.cityAlpha = 0
minimap.eased = 0
minimap.held = nil
minimap.bare = nil
minimap.spot = nil
minimap.full = nil
minimap.sunMinute = nil
minimap.marks = {}
minimap.markCount = 0
minimap.stale = true
minimap.focused = 0
minimap.readAt = 0

local root = CreateFrame("Frame", "XIVForeverMinimap", UIParent)
root:SetFrameStrata("MEDIUM")
root:SetFrameLevel(20)
root:EnableMouse(true)
root:Hide()
minimap.root = root

local disc = CreateFrame("Frame", nil, root)
disc:SetPoint("CENTER")
disc:EnableMouseWheel(true)

local mask = disc:CreateMaskTexture()
mask:SetTexture(minimap.MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
mask:SetAllPoints(disc)

minimap.ground = xiv.MapGround.newView(disc, root:GetFrameLevel() + minimap.LEVELS.ground, mask)
minimap.city = xiv.MapGround.newCity(disc, root:GetFrameLevel() + minimap.LEVELS.city, mask)

local sheen = CreateFrame("Frame", nil, disc)
sheen:SetAllPoints()
sheen:SetFrameLevel(root:GetFrameLevel() + minimap.LEVELS.ground)
sheen:Hide()
minimap.sheen = sheen

local areaLayer = CreateFrame("Frame", nil, disc)
areaLayer:SetAllPoints()
areaLayer:SetFrameLevel(root:GetFrameLevel() + minimap.LEVELS.areas)

local decor = CreateFrame("Frame", nil, root)
decor:SetAllPoints()
decor:SetFrameLevel(root:GetFrameLevel() + minimap.LEVELS.decor)

local cone = decor:CreateTexture(nil, "BORDER")
paper.art(cone, "cone")
cone:AddMaskTexture(mask)
paper.loose(cone)

local ring = decor:CreateTexture(nil, "ARTWORK")
paper.art(ring, "ring")

local sun = decor:CreateTexture(nil, "BACKGROUND")
minimap.sun = sun
paper.art(sun, "sun")
paper.loose(sun)

local marker = decor:CreateTexture(nil, "OVERLAY")
minimap.marker = marker
marker:SetPoint("CENTER")
paper.art(marker, "marker")
paper.loose(marker)

local plug = decor:CreateTexture(nil, "OVERLAY", nil, -1)
minimap.plug = plug
plug:SetTexture(minimap.MASK)
plug:SetPoint("CENTER", 0, minimap.GAME.plug.y)
plug:SetSize(minimap.GAME.plug.size, minimap.GAME.plug.size)
plug:SetVertexColor(unpack(minimap.GAME.plug.color))
plug:Hide()

local letters = {}
minimap.letters = letters
for _, part in ipairs(minimap.LETTERS) do
    local glyph = decor:CreateTexture(nil, "OVERLAY", nil, 1)
    paper.art(glyph, part)
    letters[part] = glyph
end

local coords = paper.readout(decor, root, minimap.TEXT_COLOR)
paper.shadeReadout(coords)
minimap.coords = coords

local area = CreateFrame("Frame", nil, root)
area:SetPoint("TOP")
area:SetPoint("BOTTOM", root, "CENTER", 0, -minimap.BOTTOM)
minimap.area = area

local function zoomButton(part, step)
    local button = CreateFrame("Button", nil, decor)
    button.shade = button:CreateTexture(nil, "BACKGROUND")
    button.shade:SetPoint("CENTER")
    paper.art(button.shade, "zoomShade")
    local face = button:CreateTexture(nil, "ARTWORK")
    face:SetAllPoints()
    paper.art(face, part)
    button:SetHighlightTexture(paper.ART, "ADD")
    local rect = paper.PARTS[part]
    button:GetHighlightTexture():SetTexCoord(rect[1] / paper.ART_W, rect[2] / paper.ART_W, rect[3] / paper.ART_H, rect[4] / paper.ART_H)
    button:GetHighlightTexture():SetAlpha(0.35)
    button:SetScript("OnClick", function()
        minimap.zoomBy(step)
    end)
    return button
end

local zoomIn = zoomButton("zoomIn", minimap.ZOOM_STEP)
local zoomOut = zoomButton("zoomOut", 1 / minimap.ZOOM_STEP)

local cog = CreateFrame("Button", nil, decor)
local cogRing = cog:CreateTexture(nil, "ARTWORK")
cogRing:SetAllPoints()
paper.art(cogRing, "cogRing")
local cogFace = cog:CreateTexture(nil, "ARTWORK", nil, 1)
cogFace:SetPoint("CENTER")
paper.art(cogFace, "cog")
local cogGlow = cog:CreateTexture(nil, "HIGHLIGHT")
cogGlow:SetPoint("CENTER")
paper.art(cogGlow, "cog")
cogGlow:SetBlendMode("ADD")
cogGlow:SetAlpha(0.35)
minimap.cog = cog

local function image(texture, coords)
    if texture == nil or not xiv.setting("minimapIcons") then
        return nil
    end
    return { texture = texture, coords = coords or minimap.ICON_COORDS }
end

local function command(part)
    return xiv.setting("minimapIcons") and paper.image(part) or nil
end

local function trackingItems()
    local items = {}
    for index = 1, C_Minimap.GetNumTrackingTypes() do
        local info = C_Minimap.GetTrackingInfo(index)
        local item = { label = info.name, check = info.active == true, keep = true, image = image(info.texture) }
        item.run = function()
            item.check = not item.check
            C_Minimap.SetTracking(index, item.check)
        end
        items[index] = item
    end
    return items
end

local function plain(text)
    return (string.gsub(string.gsub(text, "|c%x%x%x%x%x%x%x%x", ""), "|r", ""))
end

local function addonItems()
    local items, seen = {}, {}
    for _, addon in ipairs(AddonCompartmentFrame.registeredAddons) do
        local label = plain(addon.text)
        seen[string.lower(label)] = true
        items[#items + 1] = { label = label, image = image(addon.icon), run = function()
            addon.func(addon, { buttonName = "LeftButton" }, cog)
        end }
    end
    local icons = LibStub and LibStub("LibDBIcon-1.0", true)
    if icons then
        for _, name in ipairs(icons:GetButtonList()) do
            local button = icons:GetMinimapButton(name)
            if not seen[string.lower(name)] and button.dataObject.OnClick then
                local source = button.dataObject
                items[#items + 1] = { label = plain(name), image = image(source.icon, source.iconCoords), run = function()
                    button.dataObject.OnClick(button, "LeftButton")
                end }
            end
        end
    end
    table.sort(items, function(a, b)
        return string.lower(a.label) < string.lower(b.label)
    end)
    return items
end

local function menuItems()
    local fight = InCombatLockdown()
    local items = { { label = tr("Map"), image = command("commandMap"), run = xiv.MapWindow.toggle } }
    if not xiv.MapCommand.ours() then
        items[1].run, items[1].macro, items[1].disabled = nil, xiv.MapCommand.LOG, fight
    end
    if C_Minimap.GetNumTrackingTypes() > 0 then
        items[#items + 1] = { label = tr("Tracking"), image = command("commandSigns"), submenu = trackingItems }
    end
    items[#items + 1] = { label = tr("Calendar"), image = command("commandTimers"), macro = minimap.CALENDAR, disabled = fight }
    items[#items + 1] = { label = tr("Clock"), image = command("commandCountdown"), macro = minimap.CLOCK, disabled = fight }
    if #addonItems() > 0 then
        items[#items + 1] = { label = tr("Addons"), image = command("commandSystem"), submenu = addonItems }
    end
    return items
end

local function menuClosed()
    cog:SetFrameStrata("MEDIUM")
    cog:SetFrameLevel(decor:GetFrameLevel() + 1)
end

function minimap.openMenu(pad)
    if xiv.HudMenu.isOpen() then
        xiv.HudMenu.close()
        return
    end
    xiv.HudMenu.open(cog, menuItems(), menuClosed, { drop = true, pad = pad })
    cog:SetFrameStrata("DIALOG")
    cog:SetFrameLevel(xiv.HudMenu.frame:GetFrameLevel() + minimap.MENU_LEVEL)
end

function minimap.canOpenMenu()
    return root:IsShown()
end

cog:SetScript("OnClick", function()
    minimap.openMenu(false)
end)

local function fit(object, part)
    local w, h = paper.size(part)
    object:SetSize(w * minimap.UNIT, h * minimap.UNIT)
end

local function put(object, part)
    local at = minimap.PLACES[part]
    fit(object, part)
    object:ClearAllPoints()
    object:SetPoint("CENTER", root, "CENTER", at[1], -at[2])
end

function minimap.scale()
    return minimap.SCALE * xiv.setting("minimapScale") / 100
end

function minimap.middle()
    return -(minimap.EDGE.x + minimap.REACH.x * minimap.scale())
end

function minimap.layout()
    local scale, edge, reach = minimap.scale(), minimap.EDGE, minimap.REACH
    root:SetScale(scale)
    root:ClearAllPoints()
    root:SetPoint("CENTER", UIParent, "TOPRIGHT", -(edge.x / scale + reach.x), -(edge.y / scale + reach.y))
    root:SetSize(minimap.SIZE, minimap.SIZE)
    disc:SetSize(minimap.DISC, minimap.DISC)
    area:SetWidth(minimap.SIZE)

    put(ring, "ring")
    for part, glyph in pairs(letters) do
        put(glyph, part)
    end
    put(zoomIn, "zoomIn")
    put(zoomOut, "zoomOut")
    fit(zoomIn.shade, "zoomShade")
    fit(zoomOut.shade, "zoomShade")
    put(cog, "cog")
    fit(cog, "cogRing")
    fit(cogFace, "cog")
    fit(cogGlow, "cog")
    fit(marker, "marker")
    fit(sun, "sun")
    minimap.sunMinute = nil

    paper.layoutReadout(coords, minimap.TEXT)
end

function minimap.obstacle()
    if root:IsShown() then
        return area
    end
    return MinimapCluster
end

local function showRoot(on)
    if root:IsShown() ~= on then
        root:SetShown(on)
        xiv.DutyList.layout()
        xiv.ServerInfo.place()
    end
end

function minimap.zoom()
    return xiv.setting("minimapZoom") / 100
end

function minimap.zoomBy(step)
    local zoom = math.max(minimap.ZOOM_MIN, math.min(minimap.ZOOM_MAX, minimap.zoom() * step))
    xiv.store("minimapZoom", math.floor(zoom * 100 + 0.5))
end

disc:SetScript("OnMouseWheel", function(_, delta)
    minimap.zoomBy(delta > 0 and minimap.ZOOM_STEP or 1 / minimap.ZOOM_STEP)
end)

local function yardsFor(ui)
    local here = xiv.MapFloors.here
    if here and here.entry.plan.cave then
        return minimap.YARDS.cave
    elseif here and xiv.setting("mapRooms") then
        return minimap.YARDS.room
    end
    if xiv.WorldMap.CITIES[ui] then
        return minimap.YARDS.town
    end
    return minimap.YARDS.wild
end

local function ease(ui)
    local now = GetTime()
    local k = math.min(1, (now - minimap.eased) * minimap.EASE)
    local yards, under = yardsFor(ui), xiv.WorldMap.UNDER[ui] and 1 or 0
    minimap.eased = now
    minimap.yards = minimap.yards + (yards - minimap.yards) * k
    if math.abs(minimap.yards - yards) < 0.002 then
        minimap.yards = yards
    end
    minimap.cityAlpha = minimap.cityAlpha + (under - minimap.cityAlpha) * k
    if math.abs(minimap.cityAlpha - under) < 0.01 then
        minimap.cityAlpha = under
    end
end

local function placeCity(px, py, scale)
    local city, under = minimap.city, xiv.WorldMap.UNDER[minimap.ui]
    city.frame:SetShown(under and minimap.cityAlpha > 0 or false)
    if under then
        xiv.MapGround.placeCity(city, minimap.ui, px, py, scale)
        city.frame:SetAlpha(minimap.cityAlpha)
    end
end

function minimap.dress(texture, part)
    paper.art(texture, part)
    fit(texture, part)
end

function minimap.newMark(chevron, sublevel)
    local mark = { icon = decor:CreateTexture(nil, "ARTWORK", nil, sublevel), arrow = decor:CreateTexture(nil, "ARTWORK", nil, sublevel + 1) }
    paper.loose(mark.icon)
    paper.loose(mark.arrow)
    minimap.dress(mark.arrow, chevron)
    return mark
end

function minimap.hideMark(mark)
    mark.icon:Hide()
    mark.arrow:Hide()
end

local function takeMark(tracked, x, y)
    minimap.markCount = minimap.markCount + 1
    local mark = minimap.marks[minimap.markCount]
    if mark == nil then
        mark = minimap.newMark("chevron", minimap.LAYERS.marks)
        minimap.marks[minimap.markCount] = mark
    end
    mark.tracked, mark.x, mark.y = tracked, x, y
    return mark
end

local function markOffers(ui, zone)
    for _, giver in ipairs(xiv.QuestFacts.givers(ui)) do
        local mark = takeMark(false, paper.texel(zone, giver.x, giver.y))
        mark.icon:SetTexture(xiv.DutyList.MARKS, nil, nil, "TRILINEAR")
        mark.icon:SetSize(minimap.MARK.offer, minimap.MARK.offer)
        xiv.MapWindow.mark(mark.icon, giver.lead, giver.state)
    end
end

local function markQuests(ui, zone)
    local spots = {}
    for _, poi in ipairs(C_QuestLog.GetQuestsOnMap(ui) or {}) do
        spots[poi.questID] = poi
    end
    for index = 1, C_QuestLog.GetNumQuestLogEntries() do
        local info = C_QuestLog.GetInfo(index)
        if not info.isHeader and not info.isHidden then
            local id, x, y = info.questID, nil, nil
            local tracked = C_QuestLog.GetQuestWatchType(id) ~= nil
            if spots[id] then
                x, y = spots[id].x, spots[id].y
            elseif tracked then
                x, y = C_QuestLog.GetNextWaypointForMap(id, ui)
            end
            if x then
                local mark = takeMark(tracked, paper.texel(zone, x, y))
                mark.icon:SetTexture(xiv.DutyList.MARKS, nil, nil, "TRILINEAR")
                mark.icon:SetSize(minimap.MARK.size, minimap.MARK.size)
                xiv.MapWindow.mark(mark.icon, id, "next")
            end
        end
    end
end

local function markFlag(ui, zone)
    local at = C_Map.GetUserWaypointPositionForMap(ui)
    if at then
        local mark = takeMark(true, paper.texel(zone, at:GetXY()))
        minimap.dress(mark.icon, "flag")
    end
end

minimap.shades = xiv.QuestAreas.newView(areaLayer, "CENTER", minimap.AREA_EDGE, mask, false)

local function shadeQuests(ui)
    local id = xiv.MapWindow.picked
    if id == nil or C_QuestLog.GetLogIndexForQuestID(id) == nil then
        id = C_SuperTrack.GetSuperTrackedQuestID()
    end
    xiv.QuestAreas.load(minimap.shades, ui, xiv.setting("minimapAreas"), id)
end

local function readQuests(ui, zone)
    minimap.stale, minimap.readAt = false, GetTime()
    minimap.markCount = 0
    if xiv.setting("minimapOffers") then
        xiv.QuestFacts.prepare()
        markOffers(ui, zone)
    end
    if xiv.setting("minimapQuests") then
        markQuests(ui, zone)
    end
    shadeQuests(ui)
    markFlag(ui, zone)
    for index = minimap.markCount + 1, #minimap.marks do
        minimap.hideMark(minimap.marks[index])
    end
end

function minimap.placeMark(mark, px, py, scale)
    local M = minimap.MARK
    local dx, dy = (mark.x - px) * scale, (mark.y - py) * scale
    local distance = math.sqrt(dx * dx + dy * dy)
    local away = distance > M.reach
    mark.icon:SetShown(mark.tracked or not away)
    mark.arrow:SetShown(mark.tracked and away)
    if away and mark.tracked then
        dx, dy = dx / distance, dy / distance
        mark.arrow:SetRotation(math.atan2(-dx, -dy))
        mark.arrow:ClearAllPoints()
        mark.arrow:SetPoint("CENTER", root, "CENTER", dx * M.arrow, -dy * M.arrow)
        dx, dy = dx * M.reach, dy * M.reach
    end
    mark.icon:ClearAllPoints()
    mark.icon:SetPoint("CENTER", root, "CENTER", dx, -dy)
end

local function placeMarks(px, py, scale)
    for index = 1, minimap.markCount do
        minimap.placeMark(minimap.marks[index], px, py, scale)
    end
end

local function fitGame()
    local width = Minimap:GetWidth() * Minimap:GetParent():GetEffectiveScale()
    Minimap:SetScale(2 * minimap.COVER * root:GetEffectiveScale() / width)
end

local function reachable()
    return not (InCombatLockdown() and Minimap:IsProtected())
end

local function hideGame()
    if minimap.held == nil then
        minimap.held = MinimapCluster:GetAlpha()
        MinimapCluster:SetAlpha(0)
    end
    if minimap.spot == nil and reachable() then
        minimap.spot, minimap.full = { Minimap:GetPoint(1) }, Minimap:GetScale()
        fitGame()
        Minimap:ClearAllPoints()
        Minimap:SetPoint("CENTER", root, "CENTER")
    end
end

local function showGame()
    if minimap.held ~= nil then
        MinimapCluster:SetAlpha(minimap.held)
        minimap.held = nil
    end
    if minimap.spot ~= nil and reachable() then
        Minimap:SetScale(minimap.full)
        Minimap:ClearAllPoints()
        Minimap:SetPoint(unpack(minimap.spot, 1, 5))
        minimap.spot = nil
    end
end

local function dressSheen()
    local G = minimap.GAME
    sheen.tone = sheen:CreateTexture(nil, "BACKGROUND")
    sheen.tone:SetAllPoints()
    sheen.tone:SetBlendMode("MOD")

    sheen.rock = sheen:CreateTexture(nil, "BACKGROUND", nil, 1)
    sheen.rock:SetAllPoints()
    sheen.rock:SetColorTexture(G.rock[1], G.rock[2], G.rock[3])
    sheen.rock:SetBlendMode("ADD")
    sheen.rock:AddMaskTexture(mask)

    sheen.grain = xiv.MapGround.newGrain(sheen, mask)
    sheen.grain:SetTexCoord(0, G.grain, 0, G.grain)
end

local function toneGame()
    local G, inside = minimap.GAME, xiv.DungeonMap.inside
    local cell = inside and rawget(_G, "XIVForeverMaps")[inside].tone or G.plain
    if cell == sheen.cell then
        return
    end
    sheen.cell = cell
    if cell == G.plain then
        sheen.tone:SetTexture(G.tone, nil, nil, "TRILINEAR")
        sheen.tone:SetTexCoord(0, 1, 0, 1)
        return
    end
    local col, row = cell % G.cols, math.floor(cell / G.cols)
    sheen.tone:SetTexture(xiv.DungeonMap.TONES, nil, nil, "TRILINEAR")
    sheen.tone:SetTexCoord(col / G.cols, (col + 1) / G.cols, row / G.rows, (row + 1) / G.rows)
end

local function turnGame(on)
    if on then
        xiv.setTempCVar("rotateMinimap", "1")
    else
        xiv.clearTempCVar("rotateMinimap")
    end
    for _, glyph in pairs(letters) do
        glyph:SetShown(not on)
    end
    plug:SetShown(on)
end

local function hush()
    local bare = minimap.bare
    if Minimap:GetNumChildren() == bare.count then
        return
    end
    bare.count = Minimap:GetNumChildren()
    for _, child in ipairs({ Minimap:GetChildren() }) do
        if bare.children[child] == nil then
            bare.children[child] = child:GetAlpha()
            child:SetAlpha(0)
        end
    end
end

local function stepFor(zoom)
    local G = minimap.GAME
    local want, best, level = G.radius / zoom, math.huge, 0
    for index = 1, math.min(#G.radii, Minimap:GetZoomLevels()) do
        local off = math.abs(math.log(G.radii[index] / want))
        if off < best then
            best, level = off, index - 1
        end
    end
    return level
end

local function zoomGame()
    local bare, inside, zoom = minimap.bare, IsIndoors() == true, minimap.zoom()
    if bare.kept[inside] == nil then
        bare.kept[inside] = Minimap:GetZoom()
    end
    if bare.zoom ~= zoom then
        bare.zoom, bare.level = zoom, stepFor(zoom)
    end
    if Minimap:GetZoom() ~= bare.level then
        Minimap:SetZoom(bare.level)
    end
end

local function showPaper(on)
    minimap.ground.frame:SetShown(on)
    areaLayer:SetShown(on)
    xiv.MapRoute.ring:SetShown(on)
    coords.frame:SetShown(on)
    sheen:SetShown(not on)
    if not on then
        minimap.city.frame:Hide()
        for index = 1, minimap.markCount do
            minimap.hideMark(minimap.marks[index])
        end
        xiv.MapParty.leave()
        minimap.ui, minimap.yards = nil, nil
    end
end

local function bareGame()
    if minimap.bare == nil and reachable() then
        minimap.bare = { children = {}, count = 0, kept = {}, zoom = nil, level = nil }
        Minimap:SetIgnoreParentAlpha(true)
        if sheen.rock == nil then
            dressSheen()
        end
        showPaper(false)
        turnGame(true)
    end
    if minimap.bare then
        toneGame()
        hush()
        zoomGame()
    end
end

local function coverGame()
    if minimap.bare ~= nil and reachable() then
        for child, alpha in pairs(minimap.bare.children) do
            child:SetAlpha(alpha)
        end
        turnGame(false)
        local kept = minimap.bare.kept[IsIndoors() == true]
        if kept then
            Minimap:SetZoom(kept)
        end
        Minimap:SetIgnoreParentAlpha(false)
        minimap.bare = nil
        showPaper(true)
    end
end

local function placeMarker(facing)
    marker:SetShown(facing ~= nil)
    cone:SetShown(facing ~= nil)
    if facing then
        marker:SetRotation(facing)
        local dx, dy = paper.cone(cone, minimap.UNIT, facing)
        cone:ClearAllPoints()
        cone:SetPoint("CENTER", disc, "CENTER", dx, dy)
    end
end

local function placeSun()
    local hour, minute = GetGameTime()
    local now = hour * 60 + minute
    if now == minimap.sunMinute then
        return
    end
    minimap.sunMinute = now
    local turn = (12 - now / 60) * math.pi / 12
    local reach = minimap.SUN_ORBIT
    sun:SetRotation(-turn)
    sun:ClearAllPoints()
    sun:SetPoint("CENTER", root, "CENTER", math.sin(turn) * reach, math.cos(turn) * reach)
end

local function update()
    local ui, zone, x, y = paper.where()
    if not xiv.setting("minimapPaper") or (ui == nil and not (xiv.setting("minimapGame") and rawget(_G, "XIVForeverMaps"))) then
        coverGame()
        showGame()
        showRoot(false)
        return
    elseif ui == nil then
        hideGame()
        showRoot(true)
        bareGame()
        placeMarker(minimap.bare and 0 or nil)
        placeSun()
        return
    end
    coverGame()
    if ui ~= minimap.ui then
        minimap.ui, minimap.stale, minimap.readAt = ui, true, 0
    end
    if minimap.yards == nil or not root:IsShown() then
        minimap.yards, minimap.cityAlpha, minimap.eased = yardsFor(ui), xiv.WorldMap.UNDER[ui] and 1 or 0, GetTime()
    end
    local before = minimap.eased
    ease(ui)
    if minimap.stale and GetTime() - minimap.readAt >= minimap.MARK.every then
        readQuests(ui, zone)
    end
    local u, v = paper.uv(zone, x, y)
    local px, py = u * paper.ZONE_PX, v * paper.ZONE_PX
    local yards = minimap.yards / minimap.zoom()
    local scale = zone.span / paper.ZONE_PX / yards
    xiv.MapGround.place(minimap.ground, zone.map, x, y, yards, disc:GetWidth(), disc:GetHeight())
    xiv.MapGround.fade(minimap.ground, minimap.eased - before)
    placeCity(px, py, scale)
    xiv.QuestAreas.place(minimap.shades, -px * scale, py * scale, scale, disc:GetWidth(), disc:GetHeight())
    xiv.MapRoute.follow(zone, px, py, scale)
    placeMarks(px, py, scale)
    xiv.MapParty.follow(zone, px, py, scale)

    placeMarker(GetPlayerFacing() or 0)
    paper.showReadout(coords, paper.coords(zone, x, y))
    placeSun()
    hideGame()
    showRoot(true)
end

minimap.tick = update

local ticker = CreateFrame("Frame")

function minimap.refresh()
    minimap.layout()
    if minimap.spot ~= nil and reachable() then
        fitGame()
    end
    minimap.stale = true
    xiv.ServerInfo.place()
    ticker:SetScript("OnUpdate", update)
    xiv.DutyList.layout()
end

xiv.watchFonts(function(path)
    if path == paper.FONT or path == paper.FONT_BOLD then
        minimap.layout()
    end
end)

local function expire()
    minimap.stale = true
end

minimap.expire = expire

local function followFocus()
    local id = C_SuperTrack.GetSuperTrackedQuestID() or 0
    local map, before = xiv.MapWindow, minimap.focused
    if id ~= before and not C_SuperTrack.IsSuperTrackingUserWaypoint() then
        minimap.focused = id
        if not map.root:IsShown() then
            if id ~= 0 then
                map.picked = id
            elseif map.picked == before then
                map.picked = nil
            end
        end
    end
    expire()
end

for _, event in ipairs(minimap.QUEST_EVENTS) do
    xiv.on(event, expire)
end
xiv.on("SUPER_TRACKING_CHANGED", followFocus)
xiv.on("PLAYER_ENTERING_WORLD", minimap.refresh)
xiv.on("UI_SCALE_CHANGED", minimap.refresh)
xiv.on("DISPLAY_SIZE_CHANGED", minimap.refresh)
xiv.QuestMarks.watch(expire)
