local _, xiv = ...

local details = {}
xiv.CharacterDetails = details

details.CREAM = { 238 / 255, 225 / 255, 197 / 255 }
details.BODY = { 204 / 255, 204 / 255, 204 / 255 }
details.SOFT = { 160 / 255, 160 / 255, 160 / 255 }
details.PANEL = { width = 332, height = 530, cap = 7 }
details.HEAD = { icon = { x = 12, y = 7, size = 32 }, name = { x = 14, y = 26, after = 52, size = 14 }, gauge = { x = 12, y = 41, width = 308 },
    foot = { left = 16, right = 318, y = 62, size = 12 }, line = { x = 12, width = 308, plain = 44, gauge = 76 }, below = 12 }
details.TEXT = { x = 16, width = 300, size = 12, spacing = 4, gap = 12, pitch = 20, rule = 14, above = 8, icon = 32, after = 42 }
details.EMPTY = { y = 240, width = 260 }
details.BOX = { x = 10, line = 434, y = 444, pitch = 27, size = 24, label = 28, text = 12, lit = 0.35 }
details.BUTTON = { x = 12, y = 392, width = 180 }
details.GREEN = 1.4

details.views = {}

local W, G, S = xiv.Window, xiv.GameWindow, xiv.ItemSlot

details.attic = CreateFrame("Frame")
details.attic:Hide()

local pill = { height = 12, cap = 5 }
local fill = { x = 2, y = 2, height = 8, cap = 6 }
local level = { height = 8, cap = 6 }

function details.bare(text)
    text = string.gsub(text, "|c%x%x%x%x%x%x%x%x", "")
    text = string.gsub(text, "|cn[^:]*:", "")
    text = string.gsub(text, " / ", "/")
    return (string.gsub(text, "|r", ""))
end

local function unwrapped(text)
    if issecretvalue(text) then
        return text
    end
    local inner = string.match(text, "^|c%x%x%x%x%x%x%x%x(.*)|r$")
    return inner and not string.find(inner, "|r", 1, true) and inner or text
end

function details.newPill(parent)
    return { back = W.figureSlices(parent, "BORDER", "groove", pill.cap), green = W.figureSlices(parent, "ARTWORK", "pill", fill.cap),
        pale = W.figureSlices(parent, "ARTWORK", "pale", fill.cap) }
end

function details.newLevel(parent)
    return { back = W.figureSlices(parent, "BORDER", "slot", level.cap), front = W.figureSlices(parent, "ARTWORK", "level", level.cap) }
end

function details.showPill(gauge, shown)
    W.showSlices(gauge.back, shown)
    W.showSlices(gauge.green, shown)
    W.showSlices(gauge.pale, shown)
end

function details.showLevel(gauge, shown)
    W.showSlices(gauge.back, shown)
    W.showSlices(gauge.front, shown)
end

function details.paintPill(gauge, parent, x, y, width, percent, r, g, b)
    local good = g > r * details.GREEN and g > b * details.GREEN
    local front = good and gauge.green or gauge.pale
    W.layoutSlices(gauge.back, parent, x, y, width, pill.height, 1)
    W.layoutSlices(front, parent, x + fill.x, y + fill.y, percent * (width - 2 * fill.x), fill.height, 1)
    W.showSlices(gauge.back, true)
    W.showSlices(gauge.green, good and percent > 0)
    W.showSlices(gauge.pale, not good and percent > 0)
    if not good then
        W.tintSlices(gauge.pale, xiv.Appearance.soften({ r, g, b }))
    end
end

function details.paintLevel(gauge, parent, x, y, width, percent)
    W.layoutSlices(gauge.back, parent, x, y, width, level.height, 1)
    W.layoutSlices(gauge.front, parent, x, y, percent * width, level.height, 1)
    W.showSlices(gauge.back, true)
    W.showSlices(gauge.front, percent > 0)
end

local function newLine(view, kind)
    local T, frame = details.TEXT, view.frame
    local line = { kind = kind, label = W.text(frame, "LEFT", T.size, details.BODY) }
    if kind == "text" then
        line.foot = frame:CreateTexture(nil, "BACKGROUND")
        line.foot:SetSize(1, 1)
        line.foot:SetPoint("TOPLEFT", line.label, "BOTTOMLEFT", -T.x, 0)
    elseif kind == "pair" then
        line.value = W.text(frame, "RIGHT", T.size, details.CREAM)
    elseif kind == "section" then
        W.ink(line.label, details.SOFT)
        line.rule = W.line(frame, "BORDER")
    elseif kind == "icon" then
        line.picture = frame:CreateTexture(nil, "BORDER")
        line.icon = S.newRowIcon(frame, line.picture)
    end
    return line
end

local function showLine(line, shown)
    line.label:SetShown(shown)
    if line.value then
        line.value:SetShown(shown)
    end
    if line.rule then
        W.showSlices(line.rule, shown)
    end
    if line.icon then
        for _, layer in ipairs(line.icon.layers) do
            layer:SetShown(shown)
        end
        line.icon.frame:SetShown(shown)
    end
end

local function wrap(label, width)
    label:SetWordWrap(true)
    label:SetJustifyV("TOP")
    label:SetSpacing(details.TEXT.spacing)
    label:SetWidth(width)
end

local function takeLine(view, kind)
    local shelf = view.lines[kind]
    shelf.used = shelf.used + 1
    if not shelf[shelf.used] then
        shelf[shelf.used] = newLine(view, kind)
    end
    local line = shelf[shelf.used]
    showLine(line, true)
    line.label:ClearAllPoints()
    return line
end

local function placeText(view, y, text)
    local T = details.TEXT
    local line = takeLine(view, "text")
    wrap(line.label, T.width)
    line.label:SetPoint("TOPLEFT", view.base, "TOPLEFT", T.x, -y)
    line.label:SetText(text)
    local height = line.label:GetStringHeight()
    if issecretvalue(height) then
        view.base = line.foot
        return T.gap
    end
    return y + height + T.gap
end

local function placeSection(view, y, text)
    local T, L = details.TEXT, details.HEAD.line
    local line = takeLine(view, "section")
    y = y + T.above
    line.label:SetPoint("LEFT", view.base, "TOPLEFT", T.x, -(y + T.rule / 2))
    line.label:SetText(text)
    W.layoutLine(line.rule, view.base, L.x, y + T.rule, L.width, 1)
    return y + T.rule + T.gap
end

local function placePair(view, y, text, value)
    local T = details.TEXT
    local line = takeLine(view, "pair")
    line.label:SetPoint("LEFT", view.base, "TOPLEFT", T.x, -(y + T.pitch / 2))
    line.label:SetText(text)
    line.value:ClearAllPoints()
    line.value:SetPoint("RIGHT", view.base, "TOPLEFT", T.x + T.width, -(y + T.pitch / 2))
    line.value:SetText(value)
    return y + T.pitch
end

local function placeIcon(view, y, text, texture)
    local T = details.TEXT
    local line = takeLine(view, "icon")
    S.placeRowIcon(line.icon, view.base, y, T.icon, T.x)
    S.paintRowIcon(line.icon, texture)
    wrap(line.label, T.width - T.after)
    line.label:SetJustifyV("MIDDLE")
    line.label:SetPoint("LEFT", view.base, "TOPLEFT", T.x + T.after, -(y + T.icon / 2))
    line.label:SetText(text)
    return y + math.max(T.icon, line.label:GetStringHeight()) + T.gap
end

local function gameRows(pane)
    local rows = {}
    for row in pane.rowPools:EnumerateActive() do
        rows[#rows + 1] = row
    end
    table.sort(rows, function(a, b)
        return a.layoutIndex < b.layoutIndex
    end)
    return rows
end

local function placeRow(view, y, row)
    local text = unwrapped(row.Label:GetText() or "")
    if row.Value then
        return placePair(view, y, text, row.Value:GetText())
    elseif row.IconSlot then
        return placeIcon(view, y, text, row.Icon:GetTexture())
    elseif row.Background then
        return placeSection(view, y, text)
    elseif not issecretvalue(text) and text == "" then
        return y
    end
    return placeText(view, y, text)
end

local function clearLines(view)
    for _, shelf in pairs(view.lines) do
        shelf.used = 0
        for _, line in ipairs(shelf) do
            showLine(line, false)
        end
    end
end

local function paintHead(view, extra)
    local H, head, bar = details.HEAD, view.head, view.bar
    local gauged = bar ~= nil and view.title ~= nil
    for _, layer in ipairs(head.icon.layers) do
        layer:SetShown(extra.icon ~= nil)
    end
    head.icon.frame:SetShown(extra.icon ~= nil)
    if extra.icon then
        S.placeRowIcon(head.icon, view.frame, H.icon.y, H.icon.size, H.icon.x)
        S.paintRowIcon(head.icon, extra.icon)
    end

    head.name:SetText(view.title or "")
    head.name:ClearAllPoints()
    head.name:SetPoint("LEFT", view.frame, "TOPLEFT", extra.icon and H.name.after or H.name.x, -H.name.y)
    head.count:SetText(extra.count or "")
    head.left:SetText(gauged and extra.left or "")
    head.right:SetText(gauged and extra.right or "")
    view.show(head.gauge, gauged)
    if gauged then
        view.paint(head.gauge, view.frame, H.gauge.x, H.gauge.y, H.gauge.width, bar.fillPercent, bar.Fill:GetVertexColor())
    end

    local line = gauged and H.line.gauge or H.line.plain
    W.layoutLine(head.line, view.frame, H.line.x, line, H.line.width, 1)
    W.showSlices(head.line, view.title ~= nil)
    return line + H.below
end

function details.paint(view)
    if not view.frame:IsVisible() then
        return
    end
    clearLines(view)
    local empty = view.pane.EmptyText:IsShown()
    view.empty:SetText(empty and view.pane.EmptyText:GetText() or "")
    local y = paintHead(view, view.read(view))
    view.base = view.frame
    if empty then
        return
    end

    if view.text and view.text ~= "" then
        y = placeText(view, y, view.text)
    end
    for _, row in ipairs(gameRows(view.pane)) do
        y = placeRow(view, y, row)
    end
end

local function hidden(pane)
    for _, name in ipairs({ "Title", "Subtitle", "EmptyText", "Divider", "Description", "DescriptionScrollBar", "Content", "StandingBar", "RankBar" }) do
        if pane[name] then
            pane[name]:SetParent(details.attic)
        end
    end
end

local function paintBox(box)
    local on = box.button:IsEnabled()
    W.ink(box.label, on and details.BODY or details.SOFT)
    box.button:SetAlpha(on and 1 or 0.5)
end

local function dressBox(view, button, index)
    local B, part, draw = details.BOX, xiv.MenuView.PARTS.check, xiv.MenuView.draw
    G.quiet(button)
    button:ClearAllPoints()
    button:SetPoint("TOPLEFT", view.frame, "TOPLEFT", B.x, -(B.y + (index - 1) * B.pitch))
    button:SetSize(B.size, B.size)
    draw.image(button, "BACKGROUND", part, part.box):SetAllPoints(button)
    local lit = draw.image(button, "HIGHLIGHT", part, part.box)
    lit:SetAllPoints(button)
    lit:SetBlendMode("ADD")
    lit:SetAlpha(B.lit)
    for _, mark in ipairs({ button:GetCheckedTexture(), button:GetDisabledCheckedTexture() }) do
        mark:SetTexture(xiv.MenuView.TEXTURES .. part.file)
        mark:SetTexCoord(part.on[1] / part.w, part.on[2] / part.w, part.on[3] / part.h, part.on[4] / part.h)
        mark:ClearAllPoints()
        mark:SetAllPoints(button)
    end

    local box = { button = button, label = W.text(button, "LEFT", B.text, details.BODY) }
    box.label:SetPoint("LEFT", button, "LEFT", B.label, 0)
    box.label:SetText(button.Label:GetText())
    button.Label:Hide()
    button:SetHitRectInsets(0, -(details.PANEL.width - 2 * B.x - B.size), 0, 0)
    G.watchEnabled(button, function()
        paintBox(box)
        view.follow()
    end)
    return box
end

local function newHead(view)
    local H, frame = details.HEAD, view.frame
    local picture = frame:CreateTexture(nil, "BORDER")
    local head = { picture = picture, icon = S.newRowIcon(frame, picture), name = W.text(frame, "LEFT", H.name.size, details.CREAM),
        count = W.text(frame, "RIGHT", H.name.size, details.CREAM), left = W.text(frame, "LEFT", H.foot.size, details.CREAM), right = W.text(frame, "RIGHT", H.foot.size, details.CREAM),
        gauge = view.new(frame), line = W.line(frame, "BORDER") }
    head.count:SetPoint("RIGHT", frame, "TOPLEFT", H.foot.right, -H.name.y)
    head.left:SetPoint("LEFT", frame, "TOPLEFT", H.foot.left, -H.foot.y)
    head.right:SetPoint("RIGHT", frame, "TOPLEFT", H.foot.right, -H.foot.y)
    return head
end

function details.targets(view)
    local found = {}
    for _, box in ipairs(view.boxes) do
        if box.button:IsShown() and box.button:IsEnabled() then
            found[#found + 1] = box.button
        end
    end
    return found
end

local function capture(view)
    hooksecurefunc(view.pane, "SetPaneTitle", function(_, title)
        view.title = title
    end)
    hooksecurefunc(view.pane, "SetDescription", function(_, text)
        view.text = text
    end)
    local function refresh()
        details.paint(view)
        view.follow()
    end
    hooksecurefunc(view.pane.Content, "Layout", refresh)
    hooksecurefunc(view.pane, "SetEmpty", refresh)
end

function details.dress(pane, host, plan, follow)
    local P, E = details.PANEL, details.EMPTY
    local frame = CreateFrame("Frame", nil, pane)
    frame:SetAllPoints(host)
    local gauge = plan.gauge == "level" and { details.newLevel, details.paintLevel, details.showLevel } or { details.newPill, details.paintPill, details.showPill }
    local view = { pane = pane, frame = frame, bar = pane.StandingBar or pane.RankBar, read = plan.read, follow = follow, new = gauge[1], paint = gauge[2], show = gauge[3],
        title = nil, text = nil, base = frame, head = nil, empty = nil, lines = { text = { used = 0 }, pair = { used = 0 }, section = { used = 0 }, icon = { used = 0 } }, boxes = {} }
    details.views[#details.views + 1] = view
    pane:ClearAllPoints()
    pane:SetAllPoints(host)
    hidden(pane)

    W.layoutInset(W.figureNine(frame, "BACKGROUND", "panel", P.cap), frame, 0, 0, P.width, P.height, 1)
    view.head = newHead(view)
    view.empty = W.text(frame, "CENTER", details.TEXT.size, details.SOFT)
    wrap(view.empty, E.width)
    view.empty:SetPoint("TOP", frame, "TOP", 0, -E.y)

    for index, name in ipairs(plan.boxes) do
        view.boxes[index] = dressBox(view, pane[name], index)
    end
    if #plan.boxes > 0 then
        W.layoutLine(W.line(frame, "BORDER"), frame, details.HEAD.line.x, details.BOX.line, details.HEAD.line.width, 1)
    end
    if plan.button then
        local B, skin = details.BUTTON, G.dressButton(pane[plan.button])
        skin.button:ClearAllPoints()
        skin.button:SetPoint("TOPLEFT", frame, "TOPLEFT", B.x, -B.y)
        G.layoutButton(skin, B.width)
    end
    capture(view)
    frame:SetScript("OnShow", function()
        details.paint(view)
    end)
    return view
end

xiv.watchFonts(function()
    for _, view in ipairs(details.views) do
        details.paint(view)
    end
end)
