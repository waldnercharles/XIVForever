local _, xiv = ...

local tr = xiv.text

local mapLog = {}
xiv.MapLog = mapLog

local mapWindow = xiv.MapWindow
local paper = xiv.PaperMap
local duty = xiv.DutyList

mapLog.CREAM = { 210 / 255, 204 / 255, 190 / 255 }
mapLog.GREY = { 177 / 255, 174 / 255, 162 / 255 }
mapLog.LEVEL = xiv.MapWindow.LEVELS.top + 1
mapLog.INSET = { x = 2, top = 2, bottom = 5 }
mapLog.TITLE = tr("Journal")
mapLog.CURRENT = { text = tr("Current"), size = 14, x = 10.1, base = 61.4, color = mapLog.GREY }
mapLog.HEAD = { text = tr("Quests"), x = 10.2, y = 71.4, width = 427 }
mapLog.LIST = { top = 100.8, bottom = 38, left = 11, right = 12, x = 2 }
mapLog.PITCH = { zone = 24.2, quest = 24.2, step = 20 }
mapLog.ZONE = { x = -1.8, lift = 0.5, width = 425.3, size = 12, textX = 19.3, base = 14.1, color = { 22 / 255, 19 / 255, 15 / 255 } }
mapLog.QUEST = { icon = 20, iconMiddle = 11, size = 14, textX = 21.6, base = 17, name = 320, levelRight = 397 }
mapLog.CHECK = { x = 403.4, y = 3.1, size = 16 }
mapLog.BAND = { width = 407, alpha = 1, hover = 0.5 }
mapLog.STEP = { x = 19, size = 12, base = 14 }
mapLog.RULE = { x = 4, right = 8, up = 35 }
mapLog.FOOTER = { size = 12, x = 10.4, base = -10.4, color = { 184 / 255, 179 / 255, 166 / 255 } }
mapLog.MOST = { size = 22, x = 151, base = -7.8, point = "BOTTOMRIGHT", face = "title", color = { 122 / 255, 122 / 255, 122 / 255 } }
mapLog.THUMB = { x = 437, width = 6 }
mapLog.SHADOW = { 0, 0, 0, 0.85 }
mapLog.HAND = 24
mapLog.HAND_X = 6
mapLog.WHEEL = 48
mapLog.DONE = duty.DONE

mapLog.entries = {}
mapLog.count = 0
mapLog.rows = {}
mapLog.watched = {}
mapLog.questCount = 0
mapLog.covered = false
mapLog.offset = 0
mapLog.height = 0
mapLog.room = 0
mapLog.dock = nil
mapLog.hovered = nil
mapLog.revealed = nil

local function view()
    return xiv.MenuView
end

local function tipSide()
    if mapWindow.logSide() > 0 then
        return "ANCHOR_RIGHT"
    end
    return "ANCHOR_LEFT"
end

local function paint(text, color, alpha)
    text:SetTextColor(color[1], color[2], color[3], alpha or 1)
end

local function art(parent, layer, part)
    local texture = parent:CreateTexture(nil, layer)
    paper.art(texture, part)
    paper.loose(texture)
    return texture
end

local function artSize(texture, part, width)
    local w, h = paper.size(part)
    texture:SetSize(width or w / 2, h / 2)
end

local function bandAlpha(entry)
    if entry.kind ~= "quest" then
        return 0
    end
    if entry.id == mapWindow.picked then
        return mapLog.BAND.alpha
    end
    if entry.id == mapLog.hovered then
        return mapLog.BAND.hover
    end
    return 0
end

local function showBand(row)
    local alpha = bandAlpha(row.entry)
    row.band:SetShown(alpha > 0)
    row.band:SetAlpha(alpha)
end

local function rowEnter(row)
    mapLog.hovered = row.entry.id
    showBand(row)
    mapWindow.point(row.entry.id)
    GameTooltip:SetOwner(row, tipSide())
    GameTooltip:SetHyperlink(GetQuestLink(row.entry.id))
    GameTooltip:Show()
end

local function rowLeave(row)
    mapLog.hovered = nil
    showBand(row)
    mapWindow.point(nil)
    if GameTooltip:IsOwned(row) then
        GameTooltip:Hide()
    end
end

local function rowClick(row, button)
    local id = row.entry.id
    if button == "RightButton" then
        local items = duty.menuFor({ kind = "quest", id = id })
        if #items > 0 then
            xiv.HudMenu.open(row.text, items)
        end
        return
    end
    mapWindow.select(id, false)
end

local function checkClick(check)
    local id = check:GetParent().entry.id
    if mapLog.watched[id] then
        C_QuestLog.RemoveQuestWatch(id)
    else
        C_QuestLog.AddQuestWatch(id)
    end
    mapLog.draw()
end

local function newRow(list)
    local V = view()
    local P = V.PARTS
    local row = CreateFrame("Button", nil, list)
    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    row.band = V.draw.image(row, "BORDER", P.list, P.list.gold)
    row.zone = art(row, "BORDER", "zone")
    row.mark = row:CreateTexture(nil, "ARTWORK")
    row.mark:SetTexture(duty.MARKS, nil, nil, "TRILINEAR")
    row.text = xiv.Window.label(row)
    row.level = xiv.Window.label(row, "RIGHT")
    row.check = CreateFrame("Button", nil, row)
    row.check.box = V.draw.image(row.check, "ARTWORK", P.check, P.check.box)
    row.check.box:SetAllPoints()
    row.check.on = V.draw.image(row.check, "ARTWORK", P.check, P.check.on, 1)
    row.check.on:SetAllPoints()
    row.check:SetScript("OnClick", checkClick)
    row:SetScript("OnEnter", rowEnter)
    row:SetScript("OnLeave", rowLeave)
    row:SetScript("OnClick", rowClick)
    return row
end

local function rowAt(index)
    local row = mapLog.rows[index]
    if row == nil then
        row = newRow(mapLog.list)
        mapLog.rows[index] = row
    end
    return row
end

local function build()
    local W = xiv.Window
    local root = mapWindow.root
    local dock = CreateFrame("Frame", nil, root)
    dock:SetFrameLevel(root:GetFrameLevel() + mapLog.LEVEL)
    dock:EnableMouse(true)
    dock.panel = W.panel(root, "BACKGROUND")
    dock.title = W.label(dock)
    dock.current = W.label(dock)
    dock.head = W.head(dock)
    dock.rule = W.line(dock, "BORDER")
    dock.footer = W.label(dock)
    dock.footerCount = W.label(dock, "RIGHT")
    dock.footerMost = W.label(dock, "RIGHT")
    dock.thumb = W.thumb(dock)
    dock.hand = W.hand(dock, mapLog.HAND, 2)

    local list = CreateFrame("Frame", nil, dock)
    list:SetPoint("TOPLEFT", dock, "TOPLEFT", mapLog.LIST.left, -mapLog.LIST.top)
    list:SetPoint("TOPRIGHT", dock, "TOPRIGHT", -mapLog.LIST.right, -mapLog.LIST.top)
    list:SetClipsChildren(true)
    list:EnableMouseWheel(true)
    list:SetScript("OnMouseWheel", function(_, delta)
        mapLog.offset = mapLog.offset - delta * mapLog.WHEEL
        mapLog.place()
    end)
    mapLog.list = list
    mapLog.dock = dock
    return dock
end

local function addEntry(kind, text, id, done, level)
    mapLog.count = mapLog.count + 1
    local entry = mapLog.entries[mapLog.count]
    if entry == nil then
        entry = {}
        mapLog.entries[mapLog.count] = entry
    end
    entry.kind, entry.text, entry.id, entry.done, entry.level = kind, text, id, done, level
end

local function addSteps(id)
    for _, objective in ipairs(C_QuestLog.GetQuestObjectives(id)) do
        addEntry("step", objective.text, id, objective.finished)
    end
end

local function addGroups(home, wanted)
    local zone = ""
    for index = 1, C_QuestLog.GetNumQuestLogEntries() do
        local info = C_QuestLog.GetInfo(index)
        if info.isHeader then
            zone = info.title
            if (zone == home) == wanted then
                addEntry("zone", zone)
            end
        elseif not info.isHidden and (zone == home) == wanted then
            addEntry("quest", info.title, info.questID, false, info.level)
            if info.questID == mapWindow.picked and xiv.QuestPage.place() ~= "below" then
                addSteps(info.questID)
            end
        end
    end
end

local function gatherWatched()
    local watched = mapLog.watched
    wipe(watched)
    for index = 1, C_QuestLog.GetNumQuestWatches() do
        watched[C_QuestLog.GetQuestIDForQuestWatchIndex(index)] = true
    end
end

local function placeDock(dock)
    local W, inset, root = xiv.Window, mapLog.INSET, mapWindow.root
    local left = mapWindow.logSide() > 0 and mapWindow.body:GetWidth() or 0
    local width, height = mapWindow.LOG_WIDTH - 2 * inset.x, root:GetHeight() - inset.top - inset.bottom
    dock:ClearAllPoints()
    dock:SetPoint("TOPLEFT", root, "TOPLEFT", left + inset.x, -inset.top)
    dock:SetSize(width, height)
    W.layoutPanel(dock.panel, root, left, inset.top, mapWindow.LOG_WIDTH, root:GetHeight() - 2 * inset.top, 1)

    local H, R = mapLog.HEAD, mapLog.RULE
    local most = C_QuestLog.GetMaxNumQuestsCanAccept()
    W.write(dock.title, dock, W.TITLE, mapLog.TITLE)
    W.write(dock.current, dock, mapLog.CURRENT, mapLog.CURRENT.text)
    W.layoutHead(dock.head, dock, H.x, H.y, H.width, H.text, mapLog.questCount .. "/" .. most)
    W.layoutLine(dock.rule, dock, R.x, height - R.up, width - R.x - R.right, 1)
    W.write(dock.footer, dock, mapLog.FOOTER, H.text, 0, height)
    W.write(dock.footerMost, dock, mapLog.MOST, "/" .. most, 0, height)

    W.font(dock.footerCount, mapLog.MOST.size, W.FONT_TITLE)
    dock.footerCount:SetText(mapLog.questCount)
    paint(dock.footerCount, mapLog.CREAM)
    dock.footerCount:ClearAllPoints()
    dock.footerCount:SetPoint("BOTTOMRIGHT", dock.footerMost, "BOTTOMLEFT")
    mapLog.room = height - mapLog.LIST.top - mapLog.LIST.bottom
end

local function styleZone(row, entry)
    local Z = mapLog.ZONE
    row.zone:ClearAllPoints()
    row.zone:SetPoint("TOPLEFT", row, "TOPLEFT", Z.x, Z.lift)
    artSize(row.zone, "zone", Z.width)
    xiv.Window.base(row.text, row, Z.textX, Z.base, Z.size)
    row.text:SetWidth(mapLog.BAND.width - Z.textX)
    xiv.Window.font(row.text, Z.size)
    row.text:SetShadowColor(0, 0, 0, 0)
    paint(row.text, Z.color)
end

local function styleQuest(row, entry, pitch)
    local Q, C = mapLog.QUEST, mapLog.CHECK
    mapWindow.mark(row.mark, entry.id)
    row.mark:ClearAllPoints()
    row.mark:SetPoint("LEFT", row, "TOPLEFT", 0, -Q.iconMiddle)
    row.mark:SetSize(Q.icon, Q.icon)
    xiv.Window.base(row.text, row, Q.textX, Q.base, Q.size)
    row.text:SetWidth(Q.name)
    xiv.Window.font(row.text, Q.size)
    paint(row.text, mapLog.CREAM)

    xiv.Window.base(row.level, row, Q.levelRight, Q.base, Q.size, "BOTTOMRIGHT")
    xiv.Window.font(row.level, Q.size)
    row.level:SetText(string.format(xiv.Journal.LEVEL, entry.level))
    paint(row.level, mapLog.CREAM)

    row.check:ClearAllPoints()
    row.check:SetPoint("TOPLEFT", row, "TOPLEFT", C.x, -C.y)
    row.check:SetSize(C.size, C.size)
    row.check.on:SetShown(mapLog.watched[entry.id] == true)

    row.band:ClearAllPoints()
    row.band:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
    row.band:SetSize(mapLog.BAND.width, pitch)
end

local function styleStep(row, entry)
    local S = mapLog.STEP
    xiv.Window.base(row.text, row, S.x, S.base, S.size)
    row.text:SetWidth(mapLog.BAND.width - S.x)
    xiv.Window.font(row.text, S.size)
    paint(row.text, mapLog.GREY, entry.done and mapLog.DONE or 1)
end

local function styleRow(row, entry, pitch)
    local kind = entry.kind
    local quest = kind == "quest"
    row.zone:SetShown(kind == "zone")
    row.mark:SetShown(quest)
    row.level:SetShown(quest)
    row.check:SetShown(quest)
    row:EnableMouse(quest)
    showBand(row)
    local S = mapLog.SHADOW
    row.text:SetShadowColor(S[1], S[2], S[3], S[4])
    if kind == "zone" then
        styleZone(row, entry)
    elseif quest then
        styleQuest(row, entry, pitch)
    else
        styleStep(row, entry)
    end
    row.text:SetText(entry.text)
end

local function placeHand(pickedY)
    local hand = mapLog.dock.hand
    local shown = mapWindow.active and not mapLog.covered and pickedY ~= nil and pickedY >= 0 and pickedY < mapLog.room
    hand:SetShown(shown)
    if shown then
        hand:ClearAllPoints()
        hand:SetPoint("RIGHT", mapLog.dock, "TOPLEFT", mapLog.LIST.left + mapLog.HAND_X,
            -(mapLog.LIST.top + pickedY + mapLog.PITCH.quest / 2))
    end
end

function mapLog.place()
    local width = mapLog.dock:GetWidth() - mapLog.LIST.left - mapLog.LIST.right - mapLog.LIST.x
    local most = math.max(0, mapLog.height - mapLog.room)
    mapLog.offset = math.max(0, math.min(most, mapLog.offset))
    local y = -mapLog.offset
    local pickedY = nil
    for index = 1, mapLog.count do
        local entry = mapLog.entries[index]
        local row = rowAt(index)
        local pitch = mapLog.PITCH[entry.kind]
        row.entry = entry
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", mapLog.list, "TOPLEFT", mapLog.LIST.x, -y)
        row:SetSize(width, pitch)
        styleRow(row, entry, pitch)
        row:Show()
        if entry.kind == "quest" and entry.id == mapWindow.picked then
            pickedY = y
        end
        y = y + pitch
    end
    for index = mapLog.count + 1, #mapLog.rows do
        mapLog.rows[index]:Hide()
    end
    placeHand(pickedY)
    local T, room = mapLog.THUMB, mapLog.room
    xiv.Window.layoutThumb(mapLog.dock.thumb, mapLog.dock, T.x, mapLog.LIST.top, T.width, room, room / mapLog.height,
        most > 0 and mapLog.offset / most or 0)
end

function mapLog.cover(covered)
    if mapLog.dock == nil or mapLog.covered == covered then
        return
    end
    local dock = mapLog.dock
    mapLog.covered = covered
    mapLog.list:SetShown(not covered)
    dock.footer:SetShown(not covered)
    dock.footerCount:SetShown(not covered)
    dock.footerMost:SetShown(not covered)
    mapLog.place()
end

local function reveal()
    local picked = mapWindow.picked
    if picked == mapLog.revealed then
        return
    end
    mapLog.revealed = picked
    local y, top, bottom = 0, nil, nil
    for index = 1, mapLog.count do
        local entry = mapLog.entries[index]
        local pitch = mapLog.PITCH[entry.kind]
        if entry.id == picked and entry.kind ~= "zone" then
            top = top or y
            bottom = y + pitch
        end
        y = y + pitch
    end
    if top == nil then
        return
    end
    if top < mapLog.offset then
        mapLog.offset = top
    elseif bottom > mapLog.offset + mapLog.room then
        mapLog.offset = math.min(top, bottom - mapLog.room)
    end
end

function mapLog.draw()
    if not xiv.setting("mapLog") then
        if mapLog.dock then
            mapLog.dock:Hide()
            xiv.Window.showFrame(mapLog.dock.panel, false)
        end
        xiv.QuestPage.draw()
        return
    end
    if not mapWindow.root:IsShown() then
        return
    end
    local dock = mapLog.dock or build()
    local _, quests = C_QuestLog.GetNumQuestLogEntries()
    mapLog.questCount = quests
    gatherWatched()
    placeDock(dock)
    mapLog.count = 0
    local home = GetRealZoneText()
    addGroups(home, true)
    addGroups(home, false)
    local height = 0
    for index = 1, mapLog.count do
        height = height + mapLog.PITCH[mapLog.entries[index].kind]
    end
    mapLog.height = height
    mapLog.room = mapLog.room - xiv.QuestPage.reserve(mapLog.room, height)
    mapLog.list:SetHeight(mapLog.room)
    reveal()
    dock:Show()
    xiv.Window.showFrame(dock.panel, true)
    mapLog.place()
    xiv.QuestPage.draw()
end

function mapLog.quests()
    local ids = {}
    for index = 1, mapLog.count do
        local entry = mapLog.entries[index]
        if entry.kind == "quest" then
            ids[#ids + 1] = entry.id
        end
    end
    return ids
end

xiv.watchFonts(function(path)
    if path == paper.FONT or path == xiv.Window.FONT_TITLE then
        mapLog.draw()
    end
end)

xiv.on("QUEST_LOG_UPDATE", mapLog.draw)
xiv.on("QUEST_REMOVED", mapLog.draw)
xiv.on("QUEST_WATCH_LIST_CHANGED", mapLog.draw)
xiv.on("ZONE_CHANGED_NEW_AREA", mapLog.draw)
