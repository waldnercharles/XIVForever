local _, xiv = ...

local tileList = {}
xiv.TileList = tileList

tileList.LIST = { x = 198, y = 92, height = 399, thumb = 948, thumbWidth = 8, step = 64 }
tileList.INSET = 8
tileList.ROOM = 742
tileList.TILE = { x = 4, pitch = 254, row = 64 }
tileList.NOTE = { x = 14, y = 15, height = 30, size = 14, color = { 0.8, 0.8, 0.8 } }
tileList.PART = { x = 14, y = 15, height = 34, size = 16, line = { x = 10, y = 20, alpha = 0.5 } }
tileList.GAP = 8
tileList.SLACK = 12
tileList.GLOW = 14

local W, L = xiv.Window, xiv.ListView

function tileList.width(count)
    return tileList.ROOM - (3 - count) * tileList.TILE.pitch
end

function tileList.new(parent, words)
    local B, N = tileList.LIST, tileList.NOTE
    local view = L.new(parent, { x = B.x, y = B.y, width = tileList.INSET + tileList.ROOM, height = B.height, thumb = B.thumb,
        thumbWidth = B.thumbWidth, step = B.step })
    local note = W.text(view.sheet, "LEFT", N.size, N.color)
    note:SetPoint("LEFT", view.sheet, "TOPLEFT", tileList.INSET + N.x, -N.y)
    note:SetText(words)
    return { view = view, note = note, parts = {}, spots = {}, columns = 3, showing = nil }
end

function tileList.resize(list, count)
    local view, less = list.view, (3 - count) * tileList.TILE.pitch
    local B = view.box
    list.columns = count
    B.width, B.thumb = tileList.INSET + tileList.width(count), tileList.LIST.thumb - less
    if xiv.GameWindow.free(view.sheet) then
        view.clip:SetSize(B.width, B.height)
        view.sheet:SetSize(B.width, B.height)
    end
end

local function newPart(sheet)
    local P = tileList.PART
    local part = { text = W.text(sheet, "LEFT", P.size, xiv.ClassBadge.GOLD), line = W.line(sheet, "BORDER") }
    W.tintSlices(part.line, 1, 1, 1, P.line.alpha)
    return part
end

local function showPart(part, shown)
    part.text:SetShown(shown)
    W.showSlices(part.line, shown)
end

local function placePart(list, index, title, y)
    local P, sheet = tileList.PART, list.view.sheet
    local part = list.parts[index] or newPart(sheet)
    list.parts[index] = part
    W.font(part.text, P.size, xiv.labelFont("Cinzel-Regular.ttf", title))
    part.text:SetText(title)
    part.text:ClearAllPoints()
    part.text:SetPoint("LEFT", sheet, "TOPLEFT", tileList.INSET + P.x, -(y + P.y))
    W.layoutLine(part.line, sheet, tileList.INSET + P.line.x, y + P.line.y, tileList.width(list.columns) - 2 * P.line.x, 1)
    showPart(part, true)
    return y + P.height
end

local function placeRows(list, rows, top, y)
    local T, S = tileList.TILE, xiv.SpellTile.SIZE
    for index, row in ipairs(rows) do
        local column, line = (index - 1) % list.columns, math.floor((index - 1) / list.columns)
        local at = y + line * T.row
        if xiv.GameWindow.free(row) then
            W.put(row, list.view.sheet, tileList.INSET + T.x + column * T.pitch, at, S.width, S.height)
        end
        list.spots[row.Button] = { top = line == 0 and top or at - tileList.GLOW, bottom = at + S.height + tileList.GLOW }
    end
    return y + math.ceil(#rows / list.columns) * T.row
end

function tileList.lay(list, groups, noted, showing)
    list.spots = {}
    list.note:SetShown(noted)
    local y, used, bottom = noted and tileList.NOTE.height or 0, 0, 0
    for _, group in ipairs(groups) do
        if #group.rows > 0 then
            local top = y
            if group.title then
                used = used + 1
                y = placePart(list, used, group.title, y)
            end
            y = placeRows(list, group.rows, used <= 1 and top <= tileList.NOTE.height and 0 or top, y) + tileList.GAP
            bottom = y - tileList.SLACK
        end
    end
    for index = used + 1, #list.parts do
        showPart(list.parts[index], false)
    end

    if showing ~= list.showing then
        list.showing = showing
        list.view.offset = 0
    end
    L.fit(list.view, bottom)
end

function tileList.follow(list)
    local spot = list.spots[SmartNavigation.currentButton]
    if spot and InputUtil.IsGamepadUIEnabled() then
        L.reveal(list.view, spot.top, spot.bottom)
    end
end
