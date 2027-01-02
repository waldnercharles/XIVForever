local _, xiv = ...

local tr = xiv.text

local list = {}
xiv.CardList = list

list.VIEW = { x = 18, y = 126, width = 618, rows = 15, row = 24 }
list.BAR = { x = 7, width = 8 }
list.HEADS = { above = 13, size = 12, line = { above = 5, out = 5, width = 18 } }
list.BAND = { x = 2, y = 1, width = 6, height = 2 }
list.STATUS = { x = 3, y = 2, size = 20 }
list.CLASS = { y = 2, size = 20, level = { x = 21, size = 14 }, off = 0.5 }
list.FOLD = { x = 2, y = 4, size = 16, shut = math.rad(90) }
list.GROUP = { x = 24, size = 12, line = 20, width = 4 }
list.EMPTY = { size = 14 }
list.PASSES = 4
list.CREAM = xiv.StablePage.CREAM
list.FAINT = { 157 / 255, 149 / 255, 131 / 255 }
list.OFF = { 128 / 255, 128 / 255, 128 / 255 }

local W, G, J = xiv.Window, xiv.GameWindow, xiv.JobIcons
local faces, bars = {}, {}

function list.itself(element)
    return element
end

function list.never()
    return false
end

function list.paintClass(row, class, level, online)
    local icon = J.of(class)
    if icon then
        J.paint(row.class, J.glyph(icon))
        local alpha = online and 1 or list.CLASS.off
        row.class:SetAlpha(alpha)
        row.class.art:SetAlpha(alpha)
    end
    J.show(row.class, icon ~= nil)
    row.texts.level:SetText(icon and level or "")
end

local function chosen(row)
    local page = row.page
    if page.kind.picked then
        return page.kind.picked(row)
    end
    return row.key ~= nil and row.key == page.chosen
end

local function light(row)
    W.showBand(row.band, row.lit or chosen(row))
end

function list.choose(page, row)
    page.chosen, page.subject = row.key, row.data
    for _, other in pairs(page.rows) do
        if other.band then
            light(other)
        end
    end
    page.changed()
end

function list.seatMenu(button, x)
    local menu = Menu.GetManager():GetOpenMenu()
    if menu then
        menu:ClearAllPoints()
        menu:SetPoint("TOPLEFT", button, "TOPLEFT", x, 0)
    end
end

local function strip(page, card, kept)
    if page.rows[card] or page.heads[card] then
        return
    end
    for _, region in ipairs({ card:GetRegions() }) do
        xiv.park(region, xiv.hiddenParent)
    end
    for _, child in ipairs({ card:GetChildren() }) do
        if not kept[child] and not faces[child] then
            xiv.park(child, xiv.hiddenParent)
        end
    end
end

local function newFace(page, card)
    local face = CreateFrame("Frame", nil, card)
    face:SetAllPoints(card)
    face:SetScale(1 / page.scale)
    faces[face] = true
    return face
end

local function newGroup(page, card)
    local L, F, V, kind = list.GROUP, list.FOLD, page.view, page.kind
    local over = kind.over and kind.over(card) or card
    strip(page, card, kind.over and kind.kept(card) or {})
    local face = newFace(page, card)
    local group = { page = page, card = card, face = face, fold = W.social(face, "ARTWORK", "fold"), title = W.text(face, "LEFT", L.size, list.FAINT),
        line = W.line(face, "BORDER") }
    W.put(group.fold, face, F.x, F.y, F.size, F.size)
    group.title:SetPoint("LEFT", face, "TOPLEFT", L.x, -V.row / 2)
    W.layoutLine(group.line, face, 0, L.line, V.width - L.width, 1)
    over:HookScript("OnEnter", function()
        W.ink(group.title, list.CREAM)
    end)
    over:HookScript("OnLeave", function()
        W.ink(group.title, list.FAINT)
    end)
    return group
end

local function newClass(row, kind, middle)
    local C, face = list.CLASS, row.face
    row.class = J.new(face, "ARTWORK", C.size)
    row.class:SetPoint("TOPLEFT", face, "TOPLEFT", kind.class, -C.y)
    row.texts.level = W.text(face, "LEFT", C.level.size, list.CREAM)
    row.texts.level:SetPoint("LEFT", face, "TOPLEFT", kind.class + C.level.x, -middle)
end

local function current(row)
    return row.page.live and row.element == row.card:GetElementData()
end

local function newRow(page, card)
    local B, S, V, kind = list.BAND, list.STATUS, page.view, page.kind
    strip(page, card, kind.kept and kind.kept(card) or {})
    local face = newFace(page, card)
    local row = { page = page, card = card, face = face, band = W.band(face, xiv.RowList.BAND, W.GOLD_BAND), lit = false, key = nil, data = nil, texts = {} }
    W.layoutBand(row.band, face, B.x, B.y, V.width - B.width, V.row - B.height)
    for _, column in ipairs(kind.columns) do
        local label = W.text(face, "LEFT", column.size, list.CREAM)
        label:SetWidth(column.width)
        label:SetPoint("LEFT", face, "TOPLEFT", column.x, -V.row / 2)
        row.texts[column.key] = label
    end
    if kind.status then
        row.status = W.social(face, "ARTWORK", "offline")
        W.put(row.status, face, S.x, S.y, S.size, S.size)
    end
    if kind.class then
        newClass(row, kind, V.row / 2)
    end
    if kind.new then
        kind.new(row)
    end

    card:HookScript("OnEnter", function()
        if not current(row) then
            return
        end
        row.lit = true
        xiv.SlotCursor.dockBeside(page.sheet, card, GameTooltip)
        if InputUtil.IsGamepadUIEnabled() and not kind.picked then
            list.choose(page, row)
        else
            light(row)
        end
        page.enter(row)
    end)
    card:HookScript("OnLeave", function()
        row.lit = false
        light(row)
        if page.live then
            page.leave(row)
        end
    end)
    card:HookScript("PostClick", function(_, button)
        if not current(row) then
            return
        end
        if kind.menu and button == "RightButton" and InputUtil.IsGamepadUIEnabled() then
            list.seatMenu(face, kind.menu)
        end
        if not kind.picked then
            list.choose(page, row)
        end
    end)
    for _, direction in ipairs({ SMART_NAV_INPUT_DIRECTION.UP, SMART_NAV_INPUT_DIRECTION.DOWN }) do
        G.aimCursor(card, direction, G.REACH)
    end
    return row
end

local function paintGroup(group, text, folds, shut)
    group.title:SetText(text)
    group.fold:SetShown(folds)
    group.fold:SetRotation(shut and list.FOLD.shut or 0)
end

local function paintRow(row, element, data)
    if row.element == element then
        return
    end
    row.element, row.data = element, data
    local color = row.page.kind.paint(row, data) and list.CREAM or list.OFF
    for _, label in pairs(row.texts) do
        W.ink(label, color)
    end
    if row.key == row.page.chosen then
        row.page.subject = data
    end
    light(row)
end

local function fit(page)
    local V, box = page.view, page.box
    page.scale = page.kind.scale(V)
    box:SetScale(page.scale)
    box:ClearAllPoints()
    box:SetPoint("TOPLEFT", page.sheet, "TOPLEFT", V.x / page.scale, -V.y / page.scale)
    box:SetSize(V.width / page.scale, V.rows * V.row / page.scale + (V.pad or 0))
    for _, row in pairs(page.rows) do
        row.face:SetScale(1 / page.scale)
        if row.seat then
            row.seat()
        end
    end
end

local function byOrder(a, b)
    return a:GetOrderIndex() < b:GetOrderIndex()
end

local function gather(page)
    local found, count, kind = page.found, 0, page.kind
    for _, card in page.box:EnumerateFrames() do
        if not kind.skips(kind.read(card:GetElementData())) then
            count = count + 1
            found[count] = card
        end
    end
    for index = count + 1, #found do
        found[index] = nil
    end
    table.sort(found, byOrder)
    for index, card in ipairs(found) do
        page.elements[index] = card:GetElementData()
    end
    return count
end

local function arrange(page)
    local V, kind, box, count = page.view, page.kind, page.box, gather(page)
    local spare = math.max(0, count - V.rows)
    local first = math.floor(spare * box:GetScrollPercentage() + 0.5)
    local cards = 0
    for index, card in ipairs(page.found) do
        local element = page.elements[index]
        local data, face = kind.read(element), nil
        local text, folds, shut = kind.head(data, element)
        if text then
            face = page.heads[card] or newGroup(page, card)
            page.heads[card] = face
            card:SetHeight(V.row / page.scale)
            paintGroup(face, text, folds, shut)
        else
            cards = cards + 1
            face = page.rows[card] or newRow(page, card)
            page.rows[card] = face
            paintRow(face, element, data)
        end
        local other = (text and page.rows or page.heads)[card]
        if other then
            other.face:Hide()
            face.face:Show()
        end
        card:ClearAllPoints()
        card:SetPoint("TOPLEFT", box, "TOPLEFT", 0, -(index - 1 - first) * V.row / page.scale)
        card:SetWidth(V.width / page.scale)
    end
    page.empty:SetShown(cards == 0 and not kind.waits(page.content))
end

local function place(page)
    local now = GetTime()
    if not page.live then
        return
    elseif page.placing == now then
        page.again = true
        return
    end
    page.placing = now
    for _ = 1, list.PASSES do
        page.again = false
        arrange(page)
        if not page.again then
            break
        end
    end
    page.placing = nil
    page.changed()
end

function list.repaint(row)
    local element = row.card:GetElementData()
    row.element = nil
    paintRow(row, element, row.page.kind.read(element))
end

function list.replace(page)
    for _, row in pairs(page.rows) do
        row.element = nil
    end
    place(page)
end

function list.placeBar(bar, sheet, V)
    local x = V.x + V.width + (V.bar or list.BAR.x)
    bar:ClearAllPoints()
    bar:SetPoint("TOPLEFT", sheet, "TOPLEFT", x, -V.y)
    bar:SetPoint("BOTTOMLEFT", sheet, "TOPLEFT", x, -V.y - V.rows * V.row)
end

function list.turn(page, on)
    page.live = on
    page.sheet:SetShown(on)
    for _, faced in ipairs({ page.rows, page.heads }) do
        for _, one in pairs(faced) do
            one.lit = false
            one.face:SetShown(on)
        end
    end
    if on then
        fit(page)
        list.placeBar(page.content.ScrollBar, page.sheet, page.view)
        list.replace(page)
    end
end

local function newHeads(page)
    local H, V, kind = list.HEADS, page.view, page.kind
    local middle = V.y - H.above
    for _, column in ipairs(kind.columns) do
        local title = W.text(page.sheet, "LEFT", H.size, list.FAINT)
        title:SetWidth(column.width)
        title:SetPoint("LEFT", page.sheet, "TOPLEFT", V.x + column.x, -middle)
        title:SetText(column.title)
        page.titles[column.key] = title
    end
    if kind.class then
        local title = W.text(page.sheet, "CENTER", H.size, list.FAINT)
        title:SetPoint("CENTER", page.sheet, "TOPLEFT", V.x + kind.class + list.CLASS.level.x, -middle)
        title:SetText(tr("Class/Level"))
        page.titles.class = title
    end
    W.layoutLine(W.line(page.sheet, "ARTWORK"), page.sheet, V.x - H.line.out, V.y - H.line.above, V.width + H.line.width, 1)
end

function list.dressBar(bar, sheet, V)
    if not bars[bar] then
        bars[bar] = true
        G.dressScroll(bar)
    end
    list.placeBar(bar, sheet, V)
end

function list.dress(content, sheet, kind, calls)
    local V = kind.view or list.VIEW
    local page = { content = content, sheet = sheet, box = content.ScrollBox, kind = kind, view = V, live = true, rows = {}, heads = {}, titles = {}, found = {}, elements = {}, scale = 1,
        placing = nil, again = false,
        chosen = nil, subject = nil, enter = calls.enter, leave = calls.leave, changed = calls.changed }
    if not kind.headless then
        newHeads(page)
    end
    page.empty = W.text(sheet, "CENTER", list.EMPTY.size, list.FAINT)
    page.empty:SetPoint("CENTER", sheet, "TOPLEFT", V.x + V.width / 2, -V.y - V.rows * V.row / 3)
    page.empty:SetText(kind.empty)
    page.empty:Hide()

    fit(page)
    EventRegistry:RegisterCallback("TextSizeManager.OnTextScaleUpdated", function()
        if page.live then
            fit(page)
        end
    end, page)
    list.dressBar(content.ScrollBar, sheet, V)
    hooksecurefunc(page.box, "SetScrollTargetOffset", function()
        place(page)
    end)
    return page
end
