local _, xiv = ...

local hudMenu = {}
xiv.HudMenu = hudMenu

hudMenu.ROW_H = 22
hudMenu.PAD = 5.5
hudMenu.ART = { file = "ContextMenu", w = 128, h = 128 }
hudMenu.FRAME = {
    edge = 16, left = 6, top = 5, right = 6, bottom = 9,
    pieces = {
        { 0.5, 31.5, 0.5, 31.5 }, { 64.5, 95.5, 0.5, 31.5 }, { 32.5, 63.5, 0.5, 31.5 },
        { 0.5, 31.5, 64.5, 79.5 }, { 64.5, 95.5, 64.5, 79.5 }, { 32.5, 63.5, 64.5, 79.5 },
        { 0.5, 31.5, 32.5, 63.5 }, { 64.5, 95.5, 32.5, 63.5 }, { 32.5, 63.5, 32.5, 63.5 },
    },
}
hudMenu.ARROW = { rect = { 96.5, 127.5, 0.5, 31.5 }, size = 16 }
hudMenu.LISTEN = { 0, 40, 84, 124 }
hudMenu.ICON = 20
hudMenu.TEXT_X = 17
hudMenu.TEXT_SIZE = 14
hudMenu.RIGHT = 39
hudMenu.SLOT = 24
hudMenu.MARK = 9
hudMenu.HAND = 24
hudMenu.HAND_X = 12
hudMenu.BAND = { left = { 0.5, 32, 44.5, 87.5 }, rest = { 32, 127.5, 44.5, 87.5 }, cap = 16, inset = 2, alpha = 214 / 255 }
hudMenu.VISIBLE = 8
hudMenu.GAP = 14
hudMenu.TEXT = { 240 / 255, 238 / 255, 231 / 255 }
hudMenu.OFF = { 165 / 255, 164 / 255, 157 / 255 }

hudMenu.stack = {}
hudMenu.frame = nil
hudMenu.watchers = {}
hudMenu.unbindPending = false
hudMenu.BACK = "XIVForeverHudMenuBack"

local function view()
    return xiv.MenuView
end

local function top()
    return hudMenu.stack[#hudMenu.stack]
end

local function newRow(frame, index)
    local draw, P = view().draw, view().PARTS
    local row = CreateFrame("Button", nil, frame)
    draw.place(row, frame, 0, hudMenu.PAD + (index - 1) * hudMenu.ROW_H)
    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    row.index = index
    row.label = draw.text(row, view().FONT_BODY, hudMenu.TEXT_SIZE, hudMenu.TEXT)
    draw.placeLeft(row.label, row, hudMenu.TEXT_X, hudMenu.ROW_H / 2 - view().TEXT_LIFT)
    row.dot = draw.image(row, "OVERLAY", P.radio, P.radio.on)
    row.dot:SetSize(hudMenu.MARK, hudMenu.MARK)
    row.arrow = draw.image(row, "OVERLAY", hudMenu.ART, hudMenu.ARROW.rect)
    row.arrow:SetSize(hudMenu.ARROW.size, hudMenu.ARROW.size)
    row.icon = draw.image(row, "OVERLAY", hudMenu.ART, hudMenu.LISTEN)
    row.icon:SetSize(hudMenu.ICON, hudMenu.ICON)
    row:SetScript("OnEnter", function(self)
        local menu = top()
        if menu then
            hudMenu.select(menu.first + self.index - 1)
        end
    end)
    row:SetScript("OnClick", function(self, mouse)
        if mouse == "RightButton" then
            hudMenu.back()
            return
        end
        local menu = top()
        if menu then
            hudMenu.select(menu.first + self.index - 1)
            hudMenu.confirm()
        end
    end)
    return row
end

local function handSize()
    local P = view().PARTS.cursor
    return hudMenu.HAND * (P.rect[2] - P.rect[1]) / (P.rect[4] - P.rect[3]), hudMenu.HAND
end

local function newFrame(frame)
    local draw, F = view().draw, hudMenu.FRAME
    local nine = { edge = F.edge, pieces = {} }
    for i, rect in ipairs(F.pieces) do
        nine.pieces[i] = draw.image(frame, "BACKGROUND", hudMenu.ART, rect)
    end
    return nine
end

local function newBand(frame)
    local draw, P, B = view().draw, view().PARTS, hudMenu.BAND
    local band = { left = draw.image(frame, "BORDER", P.list, B.left), rest = draw.image(frame, "BORDER", P.list, B.rest) }
    band.left:SetAlpha(B.alpha)
    band.rest:SetAlpha(B.alpha)
    band.left:SetWidth(B.cap)
    return band
end

local function placeBand(frame, width, y)
    local draw, B, band = view().draw, hudMenu.BAND, frame.band
    draw.place(band.left, frame, B.inset, y)
    band.left:SetHeight(hudMenu.ROW_H)
    draw.place(band.rest, frame, B.inset + B.cap, y)
    band.rest:SetSize(width - 2 * B.inset - B.cap, hudMenu.ROW_H)
end

local function textWidths(frame)
    local total = 0
    for _, row in ipairs(frame.rows) do
        if row:IsShown() then
            total = total + row.label:GetStringWidth()
        end
    end
    return total
end

local function settle(frame)
    if textWidths(frame) ~= frame.widths then
        hudMenu.render()
    end
end

function hudMenu.poke()
    local frame = hudMenu.frame
    if frame.cursorY then
        local width = frame.cursor:GetWidth()
        local x = hudMenu.HAND_X - view().POKE.reach * width * (1 - view().poke(GetTime()))
        frame.cursor:ClearAllPoints()
        frame.cursor:SetPoint("RIGHT", frame, "TOPLEFT", x, -(frame.cursorY + hudMenu.ROW_H / 2))
    end
end

local function build()
    local draw, P = view().draw, view().PARTS
    local frame = CreateFrame("Frame", "XIVForeverHudMenu", UIParent)
    frame:SetFrameStrata("DIALOG")
    frame:EnableMouse(true)
    frame.panel = newFrame(frame)
    frame.band = newBand(frame)
    frame.cursor = draw.image(frame, "OVERLAY", P.cursor, P.cursor.rect)
    frame.cursor:SetSize(handSize())
    frame.rows = {}
    for index = 1, hudMenu.VISIBLE do
        frame.rows[index] = newRow(frame, index)
    end
    frame:SetScript("OnUpdate", function(self)
        hudMenu.poke()
        settle(self)
    end)
    frame:EnableMouseWheel(true)
    frame:SetScript("OnMouseWheel", function(_, delta)
        hudMenu.scroll(-delta)
    end)
    frame.back = CreateFrame("Button", hudMenu.BACK, frame)
    frame.back:RegisterForClicks("AnyDown")
    frame.back:SetScript("OnClick", function()
        hudMenu.back()
    end)
    frame:Hide()
    hudMenu.frame = frame
    return frame
end

local function place(frame, anchor)
    local unit = xiv.Layout.unit()
    frame:SetScale(unit * xiv.setting("dutyScale") / 100)
    local k = anchor:GetEffectiveScale() / frame:GetEffectiveScale()
    local left, bottom, width, height = anchor:GetRect()
    local middle = (left + width / 2) * anchor:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local y = (bottom + height) * k
    frame:ClearAllPoints()
    if middle > UIParent:GetWidth() / 2 then
        frame:SetPoint("TOPRIGHT", UIParent, "BOTTOMLEFT", left * k - hudMenu.GAP, y)
    else
        frame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", (left + width) * k + hudMenu.GAP, y)
    end
end

function hudMenu.watch(fn)
    hudMenu.watchers[#hudMenu.watchers + 1] = fn
end

local function notify()
    local menu = top()
    local item = menu and menu.items[menu.index]
    for _, fn in ipairs(hudMenu.watchers) do
        fn(item)
    end
end

local function fill(frame, menu, count)
    local widest = 0
    for index, row in ipairs(frame.rows) do
        local item = menu.items[menu.first + index - 1]
        if index <= count then
            row.label:SetText(item.label)
            local color = item.disabled and hudMenu.OFF or hudMenu.TEXT
            row.label:SetTextColor(color[1], color[2], color[3])
            row.dot:SetShown(item.current == true)
            row.arrow:SetShown(item.submenu ~= nil)
            row.icon:SetShown(item.icon ~= nil)
            if item.icon then
                local A, r = hudMenu.ART, item.icon
                row.icon:SetTexCoord(r[1] / A.w, r[2] / A.w, r[3] / A.h, r[4] / A.h)
            end
            widest = math.max(widest, row.label:GetStringWidth())
        end
        row:SetShown(index <= count)
    end
    return widest
end

function hudMenu.render()
    local frame = hudMenu.frame
    local menu = top()
    local draw = view().draw
    local count = math.min(hudMenu.VISIBLE, #menu.items)
    local widest = fill(frame, menu, count)

    local width = hudMenu.TEXT_X + widest + hudMenu.RIGHT
    local height = count * hudMenu.ROW_H + 2 * hudMenu.PAD
    local F = hudMenu.FRAME
    frame:SetSize(width, height)
    draw.layoutNine(frame.panel, frame, -F.left, -F.top, width + F.left + F.right, height + F.top + F.bottom)
    for index = 1, count do
        local row = frame.rows[index]
        local item = menu.items[menu.first + index - 1]
        row:SetSize(width, hudMenu.ROW_H)
        draw.placeCenter(row.arrow, row, width - hudMenu.SLOT, hudMenu.ROW_H / 2)
        draw.placeCenter(row.icon, row, width - hudMenu.SLOT, hudMenu.ROW_H / 2)
        draw.placeCenter(row.dot, row, width - hudMenu.SLOT - (item.submenu and hudMenu.ARROW.size or 0), hudMenu.ROW_H / 2)
    end
    frame.widths = textWidths(frame)

    frame.cursorY = hudMenu.PAD + (menu.index - menu.first) * hudMenu.ROW_H
    placeBand(frame, width, frame.cursorY)
    hudMenu.poke()
    frame:Show()
    notify()
end

function hudMenu.isOpen()
    return #hudMenu.stack > 0
end

function hudMenu.push(items)
    local menu = { items = items, index = 1, first = 1 }
    for i, item in ipairs(items) do
        if item.current then
            menu.index = i
            break
        end
    end
    menu.first = math.max(1, math.min(menu.index, #items - hudMenu.VISIBLE + 1))
    hudMenu.stack[#hudMenu.stack + 1] = menu
    hudMenu.render()
end

local function bindEscape(frame)
    if InCombatLockdown() then
        return
    end
    hudMenu.unbindPending = false
    SetOverrideBindingClick(frame, true, "ESCAPE", hudMenu.BACK, "LeftButton")
end

local function unbindEscape(frame)
    if InCombatLockdown() then
        hudMenu.unbindPending = true
        return
    end
    hudMenu.unbindPending = false
    ClearOverrideBindings(frame)
end

function hudMenu.open(anchor, items, onClose)
    local frame = hudMenu.frame or build()
    for i = #hudMenu.stack, 1, -1 do
        hudMenu.stack[i] = nil
    end
    hudMenu.onClose = onClose
    place(frame, anchor)
    hudMenu.push(items)
    bindEscape(frame)
    xiv.Sounds.menu()
end

function hudMenu.close()
    if not hudMenu.isOpen() then
        return
    end
    for i = #hudMenu.stack, 1, -1 do
        hudMenu.stack[i] = nil
    end
    hudMenu.frame:Hide()
    unbindEscape(hudMenu.frame)
    notify()
    local onClose = hudMenu.onClose
    hudMenu.onClose = nil
    if onClose then
        onClose()
    end
end

function hudMenu.select(index)
    local menu = top()
    menu.index = math.max(1, math.min(#menu.items, index))
    if menu.index < menu.first then
        menu.first = menu.index
    elseif menu.index > menu.first + hudMenu.VISIBLE - 1 then
        menu.first = menu.index - hudMenu.VISIBLE + 1
    end
    hudMenu.render()
end

function hudMenu.step(dir)
    local menu = top()
    if not menu then
        return
    end
    local index = menu.index + dir
    if index < 1 then
        index = #menu.items
    elseif index > #menu.items then
        index = 1
    end
    hudMenu.select(index)
    xiv.Sounds.cursor()
end

function hudMenu.scroll(dir)
    local menu = top()
    local index = math.max(1, math.min(#menu.items, menu.index + dir))
    if index == menu.index then
        return
    end
    hudMenu.select(index)
    xiv.Sounds.cursor()
end

function hudMenu.confirm()
    local menu = top()
    if not menu then
        return "closed"
    end
    local item = menu.items[menu.index]
    if item.disabled then
        xiv.Sounds.blocked()
        return "stay"
    end
    xiv.Sounds.accept()
    if item.submenu then
        hudMenu.push(item.submenu())
        return "submenu"
    end
    hudMenu.close()
    item.run()
    return "closed"
end

function hudMenu.back()
    if #hudMenu.stack > 1 then
        hudMenu.stack[#hudMenu.stack] = nil
        hudMenu.render()
        xiv.Sounds.back()
        return "stay"
    end
    xiv.Sounds.back()
    hudMenu.close()
    return "closed"
end

xiv.on("PLAYER_REGEN_DISABLED", function()
    hudMenu.close()
end)

xiv.on("PLAYER_REGEN_ENABLED", function()
    if hudMenu.unbindPending and not hudMenu.isOpen() then
        unbindEscape(hudMenu.frame)
    end
end)

xiv.on("GLOBAL_MOUSE_DOWN", function()
    if hudMenu.isOpen() and not hudMenu.frame:IsMouseOver() then
        hudMenu.close()
    end
end)
