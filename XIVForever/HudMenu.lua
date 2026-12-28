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
hudMenu.CHECK = 16
hudMenu.IMAGE = 18
hudMenu.IMAGE_ROOM = 23
hudMenu.THUMB = { right = 11, width = 5, least = 24 }
hudMenu.HAND = 24
hudMenu.HAND_X = 12
hudMenu.BAND = { inset = 2, alpha = 214 / 255 }
hudMenu.VISIBLE = xiv.Window.MENU_ROWS
hudMenu.GAP = 14
hudMenu.WHOLE = { 0, 1, 0, 1 }
hudMenu.TEXT = { 240 / 255, 238 / 255, 231 / 255 }
hudMenu.OFF = { 165 / 255, 164 / 255, 157 / 255 }

hudMenu.stack = {}
hudMenu.frame = nil
hudMenu.watchers = {}
hudMenu.unbindPending = false
hudMenu.BACK = "XIVForeverHudMenuBack"
hudMenu.CONFIRM = "XIVForeverHudMenuConfirm"
hudMenu.SECURE = "XIVForeverHudMenuSecure"
hudMenu.CLAIM = "top-menu"
hudMenu.pad = false
hudMenu.drop = false
hudMenu.claimed = nil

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
    row.image = row:CreateTexture(nil, "ARTWORK")
    row.image:SetSize(hudMenu.IMAGE, hudMenu.IMAGE)
    draw.placeCenter(row.image, row, hudMenu.TEXT_X + hudMenu.IMAGE / 2, hudMenu.ROW_H / 2)
    row.box = draw.image(row, "ARTWORK", P.check, P.check.box)
    row.box:SetSize(hudMenu.CHECK, hudMenu.CHECK)
    row.checked = draw.image(row, "ARTWORK", P.check, P.check.on, 1)
    row.checked:SetAllPoints(row.box)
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

local function newFrame(frame)
    local draw, F = view().draw, hudMenu.FRAME
    local nine = { edge = F.edge, pieces = {} }
    for i, rect in ipairs(F.pieces) do
        nine.pieces[i] = draw.image(frame, "BACKGROUND", hudMenu.ART, rect)
    end
    return nine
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

local function padButton(name, run)
    local button = CreateFrame("Button", name, UIParent)
    button:RegisterForClicks("AnyDown")
    button:SetScript("OnClick", run)
end

local function buildPad()
    padButton(hudMenu.CONFIRM, function()
        hudMenu.confirm()
    end)
    padButton("XIVForeverHudMenuUp", function()
        hudMenu.step(-1)
    end)
    padButton("XIVForeverHudMenuDown", function()
        hudMenu.step(1)
    end)
end

local function buildSecure()
    local button = CreateFrame("Button", hudMenu.SECURE, UIParent, "SecureActionButtonTemplate")
    button:SetFrameStrata("DIALOG")
    button:SetFrameLevel(hudMenu.frame:GetFrameLevel() + 20)
    button:RegisterForClicks("LeftButtonDown")
    button:SetAttribute("useOnKeyDown", true)
    button:SetAttribute("type", "macro")
    button:SetScript("PostClick", function()
        xiv.Sounds.accept()
        hudMenu.close()
    end)
    button:Hide()
    hudMenu.secure = button
end

local function build()
    local frame = CreateFrame("Frame", "XIVForeverHudMenu", UIParent)
    frame:SetFrameStrata("DIALOG")
    frame:EnableMouse(true)
    frame.panel = newFrame(frame)
    frame.band = xiv.Window.band(frame, hudMenu.BAND.alpha)
    frame.thumb = xiv.Window.thumb(frame)
    frame.cursor = xiv.Window.hand(frame, hudMenu.HAND)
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
    buildPad()
    return frame
end

local function place(frame, anchor)
    frame:SetScale(xiv.setting("dutyScale") / 100)
    local k = anchor:GetEffectiveScale() / frame:GetEffectiveScale()
    local left, bottom, width, height = anchor:GetRect()
    local middle = (left + width / 2) * anchor:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local y = (bottom + height) * k
    frame:ClearAllPoints()
    if hudMenu.drop then
        local point = middle > UIParent:GetWidth() / 2 and "TOPRIGHT" or "TOPLEFT"
        frame:SetPoint(point, UIParent, "BOTTOMLEFT", (left + width / 2) * k, (bottom + height / 2) * k)
    elseif middle > UIParent:GetWidth() / 2 then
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

local function setImage(texture, image)
    texture:SetShown(image ~= nil)
    if image then
        local coords = image.coords or hudMenu.WHOLE
        texture:SetTexture(image.texture)
        texture:SetTexCoord(coords[1], coords[2], coords[3], coords[4])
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
            row.box:SetShown(item.check ~= nil)
            row.checked:SetShown(item.check == true)
            setImage(row.image, item.image)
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

local function claimPad(confirm)
    if not hudMenu.pad or hudMenu.claimed == confirm then
        return
    end
    hudMenu.claimed = confirm
    local keys = {}
    for key, target in pairs({ PAD1 = confirm, PAD2 = hudMenu.BACK, PADDUP = "XIVForeverHudMenuUp", PADDDOWN = "XIVForeverHudMenuDown" }) do
        for _, variant in ipairs(xiv.Pad.allVariants(key)) do
            keys[variant] = target
        end
    end
    xiv.Binds.claim(hudMenu.CLAIM, keys, false, false, false, true)
end

local function releasePad()
    if hudMenu.claimed then
        hudMenu.claimed = nil
        xiv.Binds.release(hudMenu.CLAIM)
    end
end

local function placeSecure(frame, menu, width)
    local item = menu.items[menu.index]
    if InCombatLockdown() then
        return
    end
    if item.macro == nil then
        if hudMenu.secure then
            hudMenu.secure:Hide()
        end
        claimPad(hudMenu.CONFIRM)
        return
    end

    if hudMenu.secure == nil then
        buildSecure()
    end
    local secure = hudMenu.secure
    local k = frame:GetEffectiveScale() / UIParent:GetEffectiveScale()
    secure:SetAttribute("macrotext", item.macro)
    secure:ClearAllPoints()
    secure:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", frame:GetLeft() * k, (frame:GetTop() - frame.cursorY) * k)
    secure:SetSize(width * k, hudMenu.ROW_H * k)
    secure:Show()
    claimPad(hudMenu.SECURE)
end

local function hasImages(menu)
    for _, item in ipairs(menu.items) do
        if item.image then
            return true
        end
    end
    return false
end

function hudMenu.render()
    local frame = hudMenu.frame
    local menu = top()
    local draw = view().draw
    local count = math.min(hudMenu.VISIBLE, #menu.items)
    local widest = fill(frame, menu, count)

    local textX = hudMenu.TEXT_X + (hasImages(menu) and hudMenu.IMAGE_ROOM or 0)
    local width = textX + widest + hudMenu.RIGHT
    local height = count * hudMenu.ROW_H + 2 * hudMenu.PAD
    local F = hudMenu.FRAME
    frame:SetSize(width, height)
    draw.layoutNine(frame.panel, frame, -F.left, -F.top, width + F.left + F.right, height + F.top + F.bottom)
    for index = 1, count do
        local row = frame.rows[index]
        local item = menu.items[menu.first + index - 1]
        row:SetSize(width, hudMenu.ROW_H)
        draw.placeLeft(row.label, row, textX, hudMenu.ROW_H / 2 - view().TEXT_LIFT)
        draw.placeCenter(row.box, row, width - hudMenu.SLOT, hudMenu.ROW_H / 2)
        draw.placeCenter(row.arrow, row, width - hudMenu.SLOT, hudMenu.ROW_H / 2)
        draw.placeCenter(row.icon, row, width - hudMenu.SLOT, hudMenu.ROW_H / 2)
        draw.placeCenter(row.dot, row, width - hudMenu.SLOT - (item.submenu and hudMenu.ARROW.size or 0), hudMenu.ROW_H / 2)
    end
    frame.widths = textWidths(frame)

    frame.cursorY = hudMenu.PAD + (menu.index - menu.first) * hudMenu.ROW_H
    local inset = hudMenu.BAND.inset
    xiv.Window.layoutBand(frame.band, frame, inset, frame.cursorY, width - 2 * inset, hudMenu.ROW_H)
    local T, more = hudMenu.THUMB, #menu.items - count
    xiv.Window.layoutThumb(frame.thumb, frame, width - T.right, hudMenu.PAD, T.width, count * hudMenu.ROW_H,
        count / #menu.items, more > 0 and (menu.first - 1) / more or 0, T.least)
    hudMenu.poke()
    frame:Show()
    placeSecure(frame, menu, width)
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

function hudMenu.open(anchor, items, onClose, options)
    local frame = hudMenu.frame or build()
    releasePad()
    hudMenu.drop = options ~= nil and options.drop
    hudMenu.pad = options ~= nil and options.pad and not InCombatLockdown()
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
    if hudMenu.secure and not InCombatLockdown() then
        hudMenu.secure:Hide()
    end
    releasePad()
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
    if item.keep then
        item.run()
        hudMenu.render()
        return "stay"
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
