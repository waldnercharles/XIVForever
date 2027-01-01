local _, xiv = ...

local rowList = {}
xiv.RowList = rowList

rowList.SPARE = 2
rowList.BAND = 214 / 255

local W, G, L = xiv.Window, xiv.GameWindow, xiv.ListView

local function entryAt(list, y)
    local low, high = 1, #list.entries
    while low < high do
        local middle = math.floor((low + high) / 2)
        if list.tops[middle + 1] > y then
            high = middle
        else
            low = middle + 1
        end
    end
    return low
end

local function unbind(pool, first, last)
    for _, slot in ipairs(pool) do
        if slot.entry and (slot.index < first or slot.index > last) then
            slot.entry = nil
            slot.button:Hide()
        end
    end
end

local function slotOf(list, order)
    return list.rows[(order - 1) % list.most + 1]
end

local function steer(list, slot)
    local D, order, button = SMART_NAV_INPUT_DIRECTION, slot.entry.order, slot.button
    G.steerCursor(button, D.UP, order > 1 and slotOf(list, order - 1).button or list.above or true)
    G.steerCursor(button, D.DOWN, order < list.count and slotOf(list, order + 1).button or list.below or true)
    G.steerCursor(button, D.LEFT, list.left or true)
    G.steerCursor(button, D.RIGHT, list.right or true)
end

function rowList.light(list, slot)
    local chosen = slot.entry ~= nil and slot.entry == list.chosen
    if slot.plate then
        W.showSlices(slot.plate, slot.lit or chosen)
    else
        W.showBand(slot.band, slot.lit or chosen)
    end
    if list.look.light then
        list.look.light(slot, chosen)
    end
end

local function bind(list, index)
    local entry, look = list.entries[index], list.look
    local slot = entry.head and list.heads[(entry.order - 1) % list.most + 1] or slotOf(list, entry.order)
    if slot.entry == entry then
        return
    end

    slot.index, slot.entry = index, entry
    W.put(slot.button, list.view.sheet, 0, list.tops[index], list.view.box.width, entry.head and look.head or look.row)
    if entry.head then
        slot.label:SetText(entry.head)
    else
        steer(list, slot)
        look.paint(slot, entry)
        rowList.light(list, slot)
    end
    slot.button:Show()
end

local function show(list)
    local view, first, last = list.view, 1, 0
    if #list.entries > 0 then
        first = math.max(1, entryAt(list, view.offset) - rowList.SPARE)
        last = math.min(#list.entries, entryAt(list, view.offset + view.box.height) + rowList.SPARE)
    end
    unbind(list.rows, first, last)
    unbind(list.heads, first, last)
    for index = first, last do
        bind(list, index)
    end
end

function rowList.reveal(list, entry)
    local top = entry.index
    while top > 1 and list.entries[top - 1].head do
        top = top - 1
    end
    L.reveal(list.view, list.tops[top], list.tops[entry.index + 1])
end

local function newBand(slot, B)
    local button = slot.button
    if B.plate then
        slot.plate = W.craftSlices(button, "BORDER", B.plate, B.cap)
        W.layoutSlices(slot.plate, button, B.x, B.y, B.width, B.height, 1)
    else
        slot.band = W.band(button, rowList.BAND, W.GOLD_BAND)
        W.layoutBand(slot.band, button, B.x, B.y, B.width, B.height)
    end
end

local function newRow(list)
    local look, button = list.look, CreateFrame("Button", nil, list.view.sheet)
    local slot = { button = button, band = nil, plate = nil, lit = false, index = 0, entry = nil }
    newBand(slot, look.band)
    look.new(slot)

    button:SetScript("OnEnter", function()
        slot.lit = true
        if InputUtil.IsGamepadUIEnabled() and SmartNavigation.currentButton == button then
            rowList.reveal(list, slot.entry)
        end
        rowList.light(list, slot)
        look.enter(slot)
        look.tip(slot)
    end)
    button:SetScript("OnLeave", function()
        slot.lit = false
        rowList.light(list, slot)
        GameTooltip:Hide()
    end)
    button:SetScript("OnClick", function()
        look.click(slot)
    end)
    return slot
end

local function newHead(list)
    local bar, holder = list.look.bar, CreateFrame("Frame", nil, list.view.sheet)
    local art = CreateFrame("Frame", nil, holder)
    W.put(art, holder, bar.x, 0, bar.width, G.BAR.height)
    return { button = holder, label = G.newBar(art, bar.width), index = 0, entry = nil }
end

local function measure(list, entries)
    local look, tops, y, rows, heads = list.look, list.tops, 0, 0, 0
    for index, entry in ipairs(entries) do
        entry.index = index
        if entry.head then
            heads = heads + 1
            entry.order = heads
            y = index > 1 and y + look.gap or y
            tops[index] = y
            y = y + look.head
        else
            rows = rows + 1
            entry.order = rows
            list.picks[rows] = entry
            tops[index] = y
            y = y + look.row
        end
    end
    tops[#entries + 1] = y
    return y, rows, heads
end

local function hideLeft(pool)
    for _, slot in ipairs(pool) do
        if not slot.entry then
            slot.button:Hide()
            slot.lit = false
        end
    end
end

function rowList.fill(list, entries)
    local height, rows, heads = measure(list, entries)
    local made = #list.rows
    for index = made + 1, math.min(rows, list.most) do
        list.rows[index] = newRow(list)
    end
    for index = #list.heads + 1, math.min(heads, list.most) do
        list.heads[index] = newHead(list)
    end
    for _, pool in ipairs({ list.rows, list.heads }) do
        for _, slot in ipairs(pool) do
            slot.entry = nil
        end
    end

    list.entries, list.count, list.chosen = entries, rows, nil
    L.fit(list.view, height)
    hideLeft(list.rows)
    hideLeft(list.heads)
    return #list.rows > made
end

function rowList.nearest(list, order)
    return list.count > 0 and list.picks[math.max(1, math.min(order, list.count))] or nil
end

function rowList.holds(list, entry)
    return entry.order ~= nil and entry.order <= list.count and list.picks[entry.order] == entry
end

function rowList.choose(list, entry)
    list.chosen = entry
    for _, slot in ipairs(list.rows) do
        rowList.light(list, slot)
    end
end

function rowList.button(list, entry)
    return slotOf(list, entry.order).button
end

function rowList.tip(list)
    for _, slot in ipairs(list.rows) do
        if GameTooltip:IsOwned(slot.button) then
            GameTooltip:Hide()
        end
        if slot.lit then
            list.look.tip(slot)
        end
    end
end

function rowList.aim(list, frame)
    if InCombatLockdown() or not InputUtil.IsGamepadUIEnabled() then
        return
    end

    local nav = SmartNavigation
    local active = nav:GetActiveFrame() == frame
    if list.chosen then
        rowList.reveal(list, list.chosen)
        nav:SetTargetButtonForFrame(frame, slotOf(list, list.chosen.order).button)
        if active and nav:IsCursorHidden() then
            nav:ShowCursor()
        end
    elseif active then
        nav:HideCursor()
    end
end

function rowList.new(parent, box, look)
    local list = { look = look, view = nil, rows = {}, heads = {}, entries = {}, picks = {}, tops = { 0 }, count = 0, chosen = nil,
        most = math.ceil(box.height / look.row) + 1 + 2 * rowList.SPARE, above = nil, below = nil, left = nil, right = nil }
    list.view = L.new(parent, box, function()
        show(list)
    end)
    return list
end
