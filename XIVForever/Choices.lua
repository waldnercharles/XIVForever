local _, xiv = ...

local choices = {}
xiv.Choices = choices

choices.FONT = xiv.wordFont("AxisRegular.ttf")
choices.MARKS = xiv.MEDIA .. "Textures\\QuestMarks"
choices.ASCENT = 0.88
choices.CAP = 0.77
choices.VISIBLE = 10
choices.HAND = 37
choices.WHITE = { 1, 1, 1 }
choices.STRING = {
    size = 14, promptX = 22, promptBase = 35.7, promptPitch = 21, listX = 22, listRight = 18, rowTop = 50.7, row = 22,
    textX = 10, icon = 0, bandX = 0, bandAlpha = 1, handX = 3.3,
}
choices.ICONS = {
    size = 14, promptX = 18, promptBase = 30.7, promptPitch = 21, listX = 18, listRight = 18, rowTop = 50.7, row = 24,
    textX = 34, icon = 24, bandX = 24, bandAlpha = 214 / 255, handX = 3.3,
}
choices.MIN_W = 400
choices.END = 28
choices.LIFT = 0.7
choices.BOTTOM = 39.6
choices.HAND_DROP = 3.5
choices.BAND = {
    size = 18, pitch = 28, base = 183, lowest = 55, top = 50, first = 44, indent = 21.3,
    line = 7.5, lineH = 2, lineAlpha = 0.65, lineReach = 0.4375,
    handX = -27.1, handDrop = 3.2, icon = 24, iconGap = 8,
    glow = { rect = { 17, 23, 0.5, 43.5 }, before = 20, flat = 270, after = 100, height = 24 },
    shade = { { 3, 0 }, { 25, 0.1 }, { 41, 0.3 }, { 61, 0.5 }, { 93, 0.72 } },
    shadeTop = { { -58, 0.74 }, { -34, 0.72 }, { 50, 0 } },
    visible = 4,
    pick = {
        chosen = { 1, 253 / 255, 225 / 255 }, others = { 88 / 255, 87 / 255, 90 / 255 }, edge = { 1, 0.82, 0.16, 0.45 },
        edgeR = 1, ghostDelay = 0.067, ghost = 0.167, ghostAlpha = 0.5, stretch = 1.3, hold = 1.035, fade = 0.1,
    },
}

choices.frame = nil
choices.menu = nil
choices.picking = nil
choices.style = "field"

local function view()
    return xiv.MenuView
end

local function menuArt()
    return xiv.HudMenu
end

local function top(base, size)
    return base - choices.ASCENT * size
end

local function capBase(middle, size)
    return middle + choices.CAP * size / 2
end

local function textSize()
    return choices.style == "band" and choices.BAND.size or choices.STRING.size
end

local function label(parent, size)
    local text = parent:CreateFontString(nil, "OVERLAY")
    text:SetFont(choices.FONT, size, "")
    text:SetJustifyH("LEFT")
    text:SetWordWrap(false)
    text:SetShadowColor(0, 0, 0, 0.85)
    text:SetShadowOffset(1, -1)
    return text
end

local function markCoords(texture, mark)
    local art = xiv.NPC_ART.quest
    local cell = art.cells[mark[1]][mark[2]]
    texture:SetTexture(choices.MARKS)
    texture:SetTexCoord(cell[1] / art.width, (cell[1] + art.cell) / art.width, cell[2] / art.height,
        (cell[2] + art.cell) / art.height)
end

local function setIcon(texture, item)
    if item.mark then
        markCoords(texture, item.mark)
    elseif item.icon then
        local coords = item.coords
        texture:SetTexture(item.icon)
        texture:SetTexCoord(coords[1], coords[2], coords[3], coords[4])
    end
    texture:SetShown(item.mark ~= nil or item.icon ~= nil)
end

local function newRow(frame, index)
    local row = CreateFrame("Button", nil, frame)
    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    row.index = index
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.label = label(row, textSize())
    row:SetScript("OnEnter", function(self)
        local menu = choices.menu
        if menu and menu.first + self.index - 1 ~= menu.index then
            choices.select(menu.first + self.index - 1)
        end
    end)
    row:SetScript("OnClick", function(self, mouse)
        if mouse == "RightButton" then
            choices.back()
            return
        end
        choices.select(choices.menu.first + self.index - 1)
        choices.confirm()
    end)
    return row
end

local function newBand(frame)
    local draw, B = view().draw, menuArt().BAND
    return {
        left = draw.image(frame, "BORDER", view().PARTS.list, B.left),
        rest = draw.image(frame, "BORDER", view().PARTS.list, B.rest),
    }
end

local function gradient(texture, orientation, from, to)
    texture:SetGradient(orientation, CreateColor(1, 1, 1, from), CreateColor(1, 1, 1, to))
end

local function newGlow(frame)
    local draw, G = view().draw, choices.BAND.glow
    local glow = {}
    for i = 1, 3 do
        glow[i] = draw.image(frame, "BORDER", view().PARTS.list, G.rect)
    end
    gradient(glow[1], "HORIZONTAL", 0, 1)
    gradient(glow[3], "HORIZONTAL", 1, 0)
    return glow
end

local function shadeStop(i)
    local B = choices.BAND
    local low = #B.shade
    if i <= low then
        return B.shade[i], false
    end
    return B.shadeTop[i - low], true
end

local function newShade(frame)
    local B = choices.BAND
    local shade = {}
    for i = 1, #B.shade + #B.shadeTop - 1 do
        local low, high = shadeStop(i), shadeStop(i + 1)
        shade[i] = frame:CreateTexture(nil, "BACKGROUND")
        shade[i]:SetColorTexture(1, 1, 1, 1)
        shade[i]:SetGradient("VERTICAL", CreateColor(0, 0, 0, low[2]), CreateColor(0, 0, 0, high[2]))
    end
    return shade
end

local function newLine(frame)
    local B = choices.BAND
    local line = { frame:CreateTexture(nil, "BORDER"), frame:CreateTexture(nil, "BORDER") }
    for _, half in ipairs(line) do
        half:SetColorTexture(1, 1, 1, 1)
    end
    gradient(line[1], "HORIZONTAL", 0, B.lineAlpha)
    gradient(line[2], "HORIZONTAL", B.lineAlpha, 0)
    return line
end

local function newPick(frame)
    local P = choices.BAND.pick
    local pick = { edge = {} }
    for i = 1, #xiv.GlowText.DIRS do
        local copy = frame:CreateFontString(nil, "ARTWORK")
        copy:SetFont(choices.FONT, choices.BAND.size, "")
        copy:SetTextColor(P.edge[1], P.edge[2], P.edge[3], P.edge[4])
        copy:Hide()
        pick.edge[i] = copy
    end

    pick.ghost = CreateFrame("Frame", nil, frame)
    pick.ghost:SetSize(1, 1)
    pick.ghost:Hide()
    pick.ghostText = label(pick.ghost, choices.BAND.size)
    pick.ghostText:SetPoint("LEFT", pick.ghost, "LEFT")
    pick.ghostText:SetTextColor(P.chosen[1], P.chosen[2], P.chosen[3])
    pick.pop = pick.ghost:CreateAnimationGroup()
    local stretch = pick.pop:CreateAnimation("Scale")
    stretch:SetScaleFrom(1, 1)
    stretch:SetScaleTo(P.stretch, 1)
    stretch:SetOrigin("LEFT", 0, 0)
    stretch:SetStartDelay(P.ghostDelay)
    stretch:SetDuration(P.ghost)
    local fade = pick.pop:CreateAnimation("Alpha")
    fade:SetFromAlpha(P.ghostAlpha)
    fade:SetToAlpha(0)
    fade:SetStartDelay(P.ghostDelay)
    fade:SetDuration(P.ghost)
    pick.pop:SetScript("OnFinished", function()
        pick.ghost:Hide()
    end)

    pick.leave = frame:CreateAnimationGroup()
    local out = pick.leave:CreateAnimation("Alpha")
    out:SetFromAlpha(1)
    out:SetToAlpha(0)
    out:SetStartDelay(P.hold)
    out:SetDuration(P.fade)
    pick.leave:SetScript("OnFinished", function()
        choices.picked()
    end)
    return pick
end

local function handSize()
    local rect = view().PARTS.cursor.rect
    return choices.HAND * (rect[2] - rect[1]) / (rect[4] - rect[3]), choices.HAND
end

local function build()
    local frame = CreateFrame("Frame", "XIVForeverChoices", UIParent)
    frame:SetFrameStrata("DIALOG")
    frame:SetFrameLevel(50)
    frame:EnableMouse(true)
    frame:EnableMouseWheel(true)
    frame:SetScript("OnMouseWheel", function(_, delta)
        choices.scroll(-delta)
    end)
    frame:SetScript("OnUpdate", function()
        choices.poke()
    end)

    frame.window = xiv.Window.frame(frame, "BACKGROUND")
    frame.shade = newShade(frame)
    frame.line = newLine(frame)
    frame.band = newBand(frame)
    frame.glow = newGlow(frame)
    frame.cursor = view().draw.image(frame, "OVERLAY", view().PARTS.cursor, view().PARTS.cursor.rect)
    frame.cursor:SetSize(handSize())
    frame.prompt = label(frame, textSize())
    frame.prompt:SetTextColor(choices.WHITE[1], choices.WHITE[2], choices.WHITE[3])
    frame.rows = {}
    for index = 1, choices.VISIBLE do
        frame.rows[index] = newRow(frame, index)
    end
    frame.pick = newPick(frame)
    frame:Hide()
    choices.frame = frame
    return frame
end

local function showAll(list, shown)
    for _, texture in ipairs(list) do
        texture:SetShown(shown)
    end
end

local function restyle(frame)
    local band = choices.style == "band"
    local size = textSize()
    frame.styled = choices.style
    frame.prompt:SetFont(choices.FONT, size, "")
    frame.prompt:SetWidth(0)
    frame.prompt:SetWordWrap(not band)
    frame.prompt:SetSpacing(band and 0 or choices.STRING.promptPitch - size)
    for _, row in ipairs(frame.rows) do
        row.label:SetFont(choices.FONT, size, "")
    end
    xiv.Window.showFrame(frame.window, not band)
    frame.band.left:SetShown(not band)
    frame.band.rest:SetShown(not band)
    showAll(frame.shade, band)
    showAll(frame.line, band)
    showAll(frame.glow, band)
end

local function hasIcons(menu)
    for _, item in ipairs(menu.items) do
        if item.mark or item.icon then
            return true
        end
    end
    return false
end

local function fillRows(frame, menu, count)
    local on = choices.style == "band" and choices.WHITE or menuArt().TEXT
    local widest = 0
    for index, row in ipairs(frame.rows) do
        local item = menu.items[menu.first + index - 1]
        if index <= count then
            row.label:SetText(item.label)
            local color = item.disabled and menuArt().OFF or on
            row.label:SetTextColor(color[1], color[2], color[3])
            setIcon(row.icon, item)
            row.iconScale = item.iconScale or 1
            widest = math.max(widest, row.label:GetStringWidth())
        end
        row:SetShown(index <= count)
    end
    return widest
end

local function placeText(text, frame, x, base, size)
    text:ClearAllPoints()
    text:SetPoint("TOPLEFT", frame, "TOPLEFT", x, -top(base, size))
end

local function placeBand(frame, x, y, width, height, alpha)
    local B = menuArt().BAND
    local band = frame.band
    band.left:ClearAllPoints()
    band.left:SetPoint("TOPLEFT", frame, "TOPLEFT", x, -y)
    band.left:SetSize(B.cap, height)
    band.rest:ClearAllPoints()
    band.rest:SetPoint("TOPLEFT", frame, "TOPLEFT", x + B.cap, -y)
    band.rest:SetSize(math.max(0.01, width - B.cap), height)
    band.left:SetAlpha(alpha)
    band.rest:SetAlpha(alpha)
end

local function renderField(frame, menu, count)
    local L = hasIcons(menu) and choices.ICONS or choices.STRING
    local size = L.size
    local labelWidth = fillRows(frame, menu, count)
    local textX = L.listX + L.textX
    local width = math.max(choices.MIN_W, textX + labelWidth + choices.END)
    local listW = width - L.listRight - L.listX

    frame.prompt:SetWidth(width - L.promptX - L.listRight)
    local lines = math.max(1, frame.prompt:GetNumLines())
    local rowTop = L.rowTop + (lines - 1) * L.promptPitch
    local height = rowTop + (count - 0.5) * L.row + choices.BOTTOM

    frame:ClearAllPoints()
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    frame:SetSize(width, height)
    xiv.Window.layoutFrame(frame.window, frame, 0, 0, width, height, 1)
    placeText(frame.prompt, frame, L.promptX, L.promptBase, size)

    for index = 1, count do
        local row = frame.rows[index]
        local y = rowTop + (index - 1) * L.row
        local middle = y + L.row / 2 - choices.LIFT
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", frame, "TOPLEFT", L.listX, -y)
        row:SetSize(listW, L.row)
        row.icon:SetSize(L.icon * row.iconScale, L.icon * row.iconScale)
        row.icon:ClearAllPoints()
        row.icon:SetPoint("CENTER", frame, "TOPLEFT", L.listX + L.icon / 2, -(y + L.row / 2))
        placeText(row.label, frame, textX, capBase(middle, size), size)
    end

    local y = rowTop + (menu.index - menu.first) * L.row
    placeBand(frame, L.listX + L.bandX, y, listW - L.bandX, L.row, L.bandAlpha)
    frame.handX = L.listX + L.handX
    frame.handY = y + L.row / 2 + choices.HAND_DROP
end

local function stopHeight(i, promptBase)
    local stop, upper = shadeStop(i)
    return upper and promptBase + stop[1] or stop[1]
end

local function placeShade(frame, width, height, promptBase)
    for i, piece in ipairs(frame.shade) do
        local low, high = stopHeight(i, promptBase), stopHeight(i + 1, promptBase)
        piece:ClearAllPoints()
        piece:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, -(height - high))
        piece:SetSize(width, high - low)
    end
end

local function placeLine(frame, width, y)
    local B = choices.BAND
    local reach = width * B.lineReach
    local left, right = frame.line[1], frame.line[2]
    left:ClearAllPoints()
    left:SetPoint("TOPLEFT", frame, "TOPLEFT", width / 2 - reach, -(y - B.lineH / 2))
    left:SetSize(reach, B.lineH)
    right:ClearAllPoints()
    right:SetPoint("TOPLEFT", frame, "TOPLEFT", width / 2, -(y - B.lineH / 2))
    right:SetSize(reach, B.lineH)
end

local function placeGlow(frame, x, middle)
    local G = choices.BAND.glow
    local widths = { G.before, G.flat, G.after }
    local at = x - G.before
    for i, piece in ipairs(frame.glow) do
        piece:ClearAllPoints()
        piece:SetPoint("TOPLEFT", frame, "TOPLEFT", at, -(middle - G.height / 2))
        piece:SetSize(widths[i], G.height)
        at = at + widths[i]
    end
end

local function renderBand(frame, menu, count)
    local B = choices.BAND
    local G = B.glow
    local k = xiv.Layout.scale("talk")
    local labelWidth = fillRows(frame, menu, count)
    local iconRoom = hasIcons(menu) and B.icon + B.iconGap or 0
    local width = UIParent:GetWidth() / k
    local lift = math.max(0, B.lowest + B.first + (count - 1) * B.pitch - B.base)
    local promptBase = B.base + lift
    local height = promptBase + B.top

    frame:ClearAllPoints()
    frame:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, 0)
    frame:SetSize(width, height)
    placeShade(frame, width, height, promptBase)
    placeLine(frame, width, B.top + B.line)

    local block = math.max(frame.prompt:GetStringWidth(), B.indent + iconRoom + labelWidth)
    local left = (width - block) / 2
    local optionX = left + B.indent
    placeText(frame.prompt, frame, left, B.top, B.size)
    for index = 1, count do
        local row = frame.rows[index]
        local base = B.top + B.first + (index - 1) * B.pitch
        local middle = base - choices.CAP * B.size / 2
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", frame, "TOPLEFT", optionX - G.before, -(middle - B.pitch / 2))
        row:SetSize(G.before + G.flat + G.after, B.pitch)
        row.icon:SetSize(B.icon * row.iconScale, B.icon * row.iconScale)
        row.icon:ClearAllPoints()
        row.icon:SetPoint("CENTER", frame, "TOPLEFT", optionX + B.icon / 2, -middle)
        placeText(row.label, frame, optionX + iconRoom, base, B.size)
    end

    local selected = B.top + B.first + (menu.index - menu.first) * B.pitch
    local middle = selected - choices.CAP * B.size / 2
    placeGlow(frame, optionX, middle)
    frame.handX = optionX + B.handX
    frame.handY = middle + B.handDrop
end

function choices.poke()
    local frame = choices.frame
    if not frame.handX then
        return
    end
    local width = frame.cursor:GetWidth()
    local x = frame.handX - view().POKE.reach * width * (1 - view().poke(GetTime()))
    frame.cursor:ClearAllPoints()
    frame.cursor:SetPoint("RIGHT", frame, "TOPLEFT", x, -frame.handY)
end

local function visible()
    return choices.style == "band" and choices.BAND.visible or choices.VISIBLE
end

function choices.render()
    if choices.picking then
        return
    end
    local frame = choices.frame
    local menu = choices.menu
    local count = math.min(visible(), #menu.items)
    frame:SetScale(xiv.Layout.scale("talk"))
    frame.prompt:SetText(menu.prompt or "")
    if choices.style == "band" then
        renderBand(frame, menu, count)
    else
        renderField(frame, menu, count)
    end
    choices.poke()
    frame:Show()
    xiv.Layout.yieldTo(choices.style == "band" and frame or nil)
end

function choices.open(menu, style)
    local frame = choices.frame or build()
    assert(#menu.items > 0)
    choices.menu = menu
    choices.style = style
    if frame.styled ~= style then
        restyle(frame)
    end
    menu.index = menu.index or 1
    menu.first = math.max(1, math.min(menu.index, #menu.items - visible() + 1))
    frame.cursor:Show()
    xiv.loadFont(choices.FONT)
    choices.render()
    return frame
end

function choices.isOpen()
    return choices.frame ~= nil and choices.frame:IsShown()
end

local function unpick(frame)
    choices.picking = nil
    frame.pick.pop:Stop()
    frame.pick.ghost:Hide()
    frame.pick.leave:Stop()
    for _, copy in ipairs(frame.pick.edge) do
        copy:Hide()
    end
end

function choices.close()
    if not choices.isOpen() then
        return
    end
    unpick(choices.frame)
    choices.frame:Hide()
    choices.menu = nil
    xiv.Layout.yieldTo(nil)
end

function choices.select(index)
    local menu = choices.menu
    if choices.picking then
        return
    end
    menu.index = math.max(1, math.min(#menu.items, index))
    if menu.index < menu.first then
        menu.first = menu.index
    elseif menu.index > menu.first + visible() - 1 then
        menu.first = menu.index - visible() + 1
    end
    choices.render()
end

function choices.step(dir)
    local menu = choices.menu
    if choices.picking then
        return
    end
    local index = menu.index + dir
    if index < 1 then
        index = #menu.items
    elseif index > #menu.items then
        index = 1
    end
    choices.select(index)
    xiv.Sounds.cursor()
end

function choices.scroll(dir)
    local menu = choices.menu
    if choices.picking then
        return
    end
    local index = math.max(1, math.min(#menu.items, menu.index + dir))
    if index == menu.index then
        return
    end
    choices.select(index)
    xiv.Sounds.cursor()
end

local function pickBand(frame, menu, item)
    local P = choices.BAND.pick
    local chosen = frame.rows[menu.index - menu.first + 1].label
    choices.picking = item
    frame.handX = nil
    frame.cursor:Hide()
    for _, row in ipairs(frame.rows) do
        local color = row.label == chosen and P.chosen or P.others
        row.label:SetTextColor(color[1], color[2], color[3])
    end
    for i, copy in ipairs(frame.pick.edge) do
        local dir = xiv.GlowText.DIRS[i]
        copy:SetText(item.label)
        copy:ClearAllPoints()
        copy:SetPoint("TOPLEFT", chosen, "TOPLEFT", dir[1] * P.edgeR, dir[2] * P.edgeR)
        copy:Show()
    end
    frame.pick.ghostText:SetText(item.label)
    frame.pick.ghost:ClearAllPoints()
    frame.pick.ghost:SetPoint("LEFT", chosen, "LEFT")
    frame.pick.ghost:SetAlpha(0)
    frame.pick.ghost:Show()
    frame.pick.pop:Play()
    frame.pick.leave:Play()
end

function choices.confirm()
    local menu = choices.menu
    if choices.picking then
        return
    end
    local item = menu.items[menu.index]
    if item.disabled then
        xiv.Sounds.blocked()
        return
    end
    xiv.Sounds.accept()
    if choices.style == "band" then
        pickBand(choices.frame, menu, item)
        return
    end
    choices.close()
    item.run()
end

function choices.picked()
    local item = choices.picking
    choices.close()
    item.run()
end

function choices.pick(number)
    local menu = choices.menu
    if number > #menu.items then
        return
    end
    choices.select(number)
    choices.confirm()
end

function choices.back()
    local menu = choices.menu
    if choices.picking then
        return
    end
    xiv.Sounds.back()
    menu.back()
end
