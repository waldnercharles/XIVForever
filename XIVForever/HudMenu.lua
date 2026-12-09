local _, xiv = ...

local hudMenu = {}
xiv.HudMenu = hudMenu

hudMenu.UNIT = 1080 / 1440
hudMenu.WIDTH = 440
hudMenu.ROW_H = 52
hudMenu.PAD = 12
hudMenu.TEXT_X = 22
hudMenu.DOT_X = 26
hudMenu.DOT = 14
hudMenu.VISIBLE = 8
hudMenu.GAP = 18
hudMenu.TEXT_SIZE = 24
hudMenu.OFF = { 0.56, 0.54, 0.5 }

hudMenu.stack = {}
hudMenu.frame = nil
hudMenu.watchers = {}

local function view()
    return xiv.MenuView
end

local function top()
    return hudMenu.stack[#hudMenu.stack]
end

local function newRow(frame, index)
    local draw, P = view().draw, view().PARTS
    local row = CreateFrame("Button", nil, frame)
    row:SetSize(hudMenu.WIDTH - 2 * hudMenu.PAD, hudMenu.ROW_H)
    draw.place(row, frame, hudMenu.PAD, hudMenu.PAD + (index - 1) * hudMenu.ROW_H)
    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    row.index = index
    row.label = draw.text(row, view().FONT_BODY, hudMenu.TEXT_SIZE, view().TEXT)
    row.label:SetWidth(hudMenu.WIDTH - 2 * hudMenu.PAD - 2 * hudMenu.TEXT_X - hudMenu.DOT_X)
    draw.placeLeft(row.label, row, hudMenu.TEXT_X, hudMenu.ROW_H / 2 - view().TEXT_LIFT)
    row.dot = draw.image(row, "OVERLAY", P.radio, P.radio.on)
    row.dot:SetSize(hudMenu.DOT, hudMenu.DOT)
    draw.placeCenter(row.dot, row, hudMenu.WIDTH - 2 * hudMenu.PAD - hudMenu.DOT_X, hudMenu.ROW_H / 2)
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

local function build()
    local draw, P = view().draw, view().PARTS
    local frame = CreateFrame("Frame", "XIVForeverHudMenu", UIParent)
    frame:SetFrameStrata("DIALOG")
    frame:EnableMouse(true)
    frame.panel = draw.nineSlice(frame, "BACKGROUND", P.frame, 16)
    draw.tintNine(frame.panel, 0.8, 0.8, 0.82, 0.98)
    frame.highlight = draw.image(frame, "BORDER", P.list, P.list.gold)
    frame.cursor = draw.image(frame, "OVERLAY", P.cursor, P.cursor.rect)
    frame.cursor:SetSize(view().PICK_CURSOR_W, view().PICK_CURSOR_H)
    frame.rows = {}
    for index = 1, hudMenu.VISIBLE do
        frame.rows[index] = newRow(frame, index)
    end
    frame:SetScript("OnUpdate", function()
        hudMenu.poke()
    end)
    frame:Hide()
    hudMenu.frame = frame
    return frame
end

local function cursorX(frame)
    local width = view().PICK_CURSOR_W
    return hudMenu.PAD - 2 - view().POKE.reach * width * (1 - view().poke(GetTime()))
end

function hudMenu.poke()
    local frame = hudMenu.frame
    if frame.cursorY then
        frame.cursor:ClearAllPoints()
        frame.cursor:SetPoint("RIGHT", frame, "TOPLEFT", cursorX(frame), -(frame.cursorY + hudMenu.ROW_H / 2 + 3))
    end
end

local function place(frame, anchor)
    local unit = xiv.Layout.unit()
    frame:SetScale(unit * hudMenu.UNIT * xiv.setting("dutyScale") / 100)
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

function hudMenu.render()
    local frame = hudMenu.frame
    local menu = top()
    local draw = view().draw
    local count = math.min(hudMenu.VISIBLE, #menu.items)
    local height = count * hudMenu.ROW_H + 2 * hudMenu.PAD
    frame:SetSize(hudMenu.WIDTH, height)
    draw.layoutNine(frame.panel, frame, 0, 0, hudMenu.WIDTH, height)
    frame.cursorY = nil
    frame.highlight:Hide()
    frame.cursor:Hide()
    for index, row in ipairs(frame.rows) do
        local item = menu.items[menu.first + index - 1]
        if index <= count and item then
            row.label:SetText(item.label)
            local color = item.disabled and hudMenu.OFF or view().TEXT
            row.label:SetTextColor(color[1], color[2], color[3])
            row.dot:SetShown(item.current == true)
            if menu.first + index - 1 == menu.index then
                frame.cursorY = hudMenu.PAD + (index - 1) * hudMenu.ROW_H
                draw.place(frame.highlight, frame, hudMenu.PAD, frame.cursorY)
                frame.highlight:SetSize(hudMenu.WIDTH - 2 * hudMenu.PAD, hudMenu.ROW_H)
                frame.highlight:Show()
                frame.cursor:Show()
                hudMenu.poke()
            end
            row:Show()
        else
            row:Hide()
        end
    end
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

function hudMenu.open(anchor, items, onClose)
    local frame = hudMenu.frame or build()
    for i = #hudMenu.stack, 1, -1 do
        hudMenu.stack[i] = nil
    end
    hudMenu.onClose = onClose
    place(frame, anchor)
    hudMenu.push(items)
end

function hudMenu.close()
    if not hudMenu.isOpen() then
        return
    end
    for i = #hudMenu.stack, 1, -1 do
        hudMenu.stack[i] = nil
    end
    hudMenu.frame:Hide()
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
