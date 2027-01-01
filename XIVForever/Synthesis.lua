local _, xiv = ...

local tr = xiv.text

local synthesis = {}
xiv.Synthesis = synthesis

synthesis.BOX = { width = 476, height = 322, level = 60 }
synthesis.ICON = { x = 14, y = 11, size = 40 }
synthesis.NAME = { x = 61, y = 31, size = 14, width = 250 }
synthesis.STEP = { label = 396, value = 426, y = 46, drop = 2, small = 13.4, size = 22.4 }
synthesis.LINES = { 56, 186, x = 7, width = 463 }
synthesis.SIDE = { x = 6, y = 60, width = 120, height = 122, cap = 7 }
synthesis.WEAR = { x = 12, y = 77, left = 59, slash = 64, right = 70, middle = 96, size = 16.8, block = { x = 12, y = 109, size = 15, pitch = 13, most = 6 } }
synthesis.CONDITION = { x = 12, y = 146, dot = { x = 8, y = 158, size = 20 }, word = { x = 30, y = 168, size = 14 } }
synthesis.GAUGES = {
    { key = "progress", label = tr("Progress"), y = 77, bar = { x = 130, y = 85, width = 240, height = 16, kind = "progress" }, count = 92 },
    { key = "quality", label = tr("Quality"), y = 117, bar = { x = 130, y = 125, width = 240, height = 16, kind = "quality" }, count = 132 },
}
synthesis.COUNT = { x = 130, left = 414, slash = 420, right = 426, size = 23 }
synthesis.CP = { x = 130, y = 150, width = 125, height = 24, cap = 7, label = 138, value = 206, most = 210, middle = 162, size = 16.8 }
synthesis.ACTION = { x = 62, pitch = 117, y = 203, size = 40, key = { x = 34, y = 205, size = 22 }, name = 255, cost = 271, reach = 54, height = 78, off = 0.35 }
synthesis.ACTIONS = {
    { key = "synthesis", pad = "PAD1", label = tr("Basic Synthesis") },
    { key = "touch", pad = "PAD3", label = tr("Basic Touch") },
    { key = "mend", pad = "PAD4", label = tr("Master's Mend") },
    { key = "observe", pad = "PADRSHOULDER", label = tr("Observe") },
}
synthesis.BUTTONS = { quit = { x = 348, y = 285, width = 118 }, again = { x = 210, y = 281, width = 130 } }
synthesis.NOTE = { y = 232, size = 14, width = 420, leading = 4 }
synthesis.TEXT = 12
synthesis.STATES = {
    normal = { text = xiv.sense("Normal", "condition"), color = { 150 / 255, 220 / 255, 1 } },
    good = { text = xiv.sense("Good", "condition"), color = { 1, 110 / 255, 110 / 255 } },
    excellent = { text = xiv.sense("Excellent", "condition"), color = { 1, 225 / 255, 110 / 255 } },
    poor = { text = xiv.sense("Poor", "condition"), color = { 130 / 255, 110 / 255, 150 / 255 } },
}
synthesis.NOTES = {
    lost = tr("The synthesis failed. No materials were used."),
    stopped = tr("You won, but the craft did not finish."),
    done = tr("Synthesis complete!"),
}
synthesis.AGAIN = { lost = tr("Try Again"), stopped = tr("Synthesize"), done = tr("Again") }
synthesis.CLAIM = "synthesis"
synthesis.PRESS = "XIVForeverSynthesis"
synthesis.BACK = "XIVForeverSynthesisQuit"
synthesis.SPEED = 9
synthesis.PATIENCE = 1.5
synthesis.EVENTS = { "UNIT_SPELLCAST_SUCCEEDED", "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_FAILED" }

local W, G, S, L, rules = xiv.Window, xiv.GameWindow, xiv.ItemSlot, xiv.RecipeList, xiv.SynthesisRules
local cover, panel, skin, art = nil, nil, nil, nil
local now = nil

local function padStyle()
    return InputUtil.IsGamepadUIEnabled() and not InCombatLockdown()
end

local function text(justify, size, color, x, y, path)
    local label = W.text(panel, justify, size, color, path)
    label:SetPoint(justify, panel, "TOPLEFT", x, -y)
    return label
end

local function shareOf(gauge)
    local most = now.game.aim[gauge.key]
    return most == 0 and 1 or now.shown[gauge.key] / most
end

local function paintGauges()
    for index, gauge in ipairs(synthesis.GAUGES) do
        G.fillGauge(art.gauges[index].bar, shareOf(gauge))
        art.gauges[index].count:SetText(math.floor(now.shown[gauge.key] + 0.5))
    end
end

local function paintActions()
    for index, spec in ipairs(synthesis.ACTIONS) do
        local part = art.actions[index]
        part.button:SetShown(now.state == "play")
        part.button:SetAlpha(rules.can(now.game, spec.key) and 1 or synthesis.ACTION.off)
        xiv.MenuView.draw.setGlyph(part.glyph, InputUtil.IsGamepadUIEnabled() and spec.pad or tostring(index), synthesis.ACTION.key.size)
        xiv.MenuView.draw.placeGlyph(part.glyph, part.button, part.reach - synthesis.ACTION.key.x, synthesis.ACTION.key.y - synthesis.ACTION.y)
    end
end

local function paint()
    local game, state = now.game, now.state
    local look, note = synthesis.STATES[game.condition], synthesis.NOTES[state]
    art.step:SetText(game.step)
    art.wear:SetText(game.durability)
    art.wearMost:SetText(game.aim.durability)
    for index, block in ipairs(art.blocks) do
        block.back:SetShown(index * 10 <= game.aim.durability)
        block.lit:SetShown(index * 10 <= game.durability)
    end
    art.dot:SetVertexColor(look.color[1], look.color[2], look.color[3])
    art.condition:SetText(look.text)
    art.cp:SetText(game.cp)
    for index, gauge in ipairs(synthesis.GAUGES) do
        art.gauges[index].most:SetText(game.aim[gauge.key])
    end
    paintGauges()
    paintActions()

    art.note:SetText(note or "")
    art.again.button:SetShown(note ~= nil)
    if note then
        art.again.button:SetText(synthesis.AGAIN[state])
        art.again.button:SetEnabled(state == "lost" or xiv.RecipeDetails.ready(now.entry))
    end
    art.quit.button:SetText(state == "done" and CLOSE or QUIT)
    now.host.reprompt()
end

local function turn(state)
    now.state = state
    paint()
end

local function launch()
    now.state, now.still = "cast", 0
    if not xiv.RecipeDetails.launch(now.entry, 1) then
        now.state = "stopped"
    end
    paint()
end

local function begin()
    now.game = rules.begin(now.entry.difficulty)
    now.shown, now.last, now.from = { progress = 0, quality = 0 }, nil, 0
    turn("play")
end

function synthesis.act(index)
    local name = synthesis.ACTIONS[index].key
    if now.state ~= "play" or not rules.can(now.game, name) then
        xiv.Sounds.blocked()
        return
    end

    local fills = rules.ACTIONS[name].fills
    now.last, now.from = fills, fills and now.game[fills] or 0
    rules.act(now.game, name, math.random())
    xiv.Sounds.accept()
    if now.game.won then
        launch()
    else
        turn(now.game.lost and "lost" or "play")
    end
end

local function again()
    if not art.again.button:IsEnabled() then
        xiv.Sounds.blocked()
    elseif now.state == "stopped" then
        launch()
    else
        xiv.Sounds.accept()
        begin()
    end
end

local function press(index)
    if now.state == "play" then
        synthesis.act(index)
    elseif index == 1 and synthesis.NOTES[now.state] then
        again()
    end
end

function synthesis.quit()
    local host = now.host
    cover:Hide()
    if padStyle() and host.frame:IsShown() then
        L.aim()
    end
end

local function castShare()
    local _, _, _, started, ends, _, _, _, spell = UnitCastingInfo("player")
    if spell ~= now.entry.id then
        return 0
    end
    return math.min(1, (GetTime() * 1000 - started) / (ends - started))
end

local function wait(elapsed)
    if UnitCastingInfo("player") or StaticPopup_IsAnyDialogShown() then
        now.still = 0
        return
    end
    now.still = now.still + elapsed
    if now.still > synthesis.PATIENCE then
        turn("stopped")
    end
end

local function follow(_, elapsed)
    if now.state == "cast" then
        wait(elapsed)
    end

    local game, moved = now.game, false
    for _, gauge in ipairs(synthesis.GAUGES) do
        local key = gauge.key
        local target = game[key]
        if now.state == "cast" and now.last == key then
            target = now.from + (game[key] - now.from) * castShare()
        end
        local gap = target - now.shown[key]
        if gap ~= 0 then
            now.shown[key] = math.abs(gap) < 0.2 and target or now.shown[key] + gap * math.min(1, elapsed * synthesis.SPEED)
            moved = true
        end
    end
    if moved then
        paintGauges()
    end
end

local function newAction(index, spec)
    local A, cost = synthesis.ACTION, rules.ACTIONS[spec.key].cp
    local button = CreateFrame("Button", nil, panel)
    W.put(button, panel, A.x + (index - 1) * A.pitch - A.reach, A.y, 2 * A.reach, A.height)
    local part = { button = button, reach = A.reach, icon = S.newRowIcon(button, W.craft(button, "BORDER", spec.key)),
        glyph = xiv.MenuView.draw.makeGlyph(button), name = W.text(button, "CENTER", synthesis.TEXT, L.CREAM),
        cost = W.text(button, "CENTER", synthesis.TEXT, L.FAINT) }
    S.placeRowIcon(part.icon, button, 0, A.size, A.reach - A.size / 2)
    part.name:SetPoint("CENTER", button, "TOP", 0, -(A.name - A.y))
    part.name:SetText(spec.label)
    part.cost:SetPoint("CENTER", button, "TOP", 0, -(A.cost - A.y))
    part.cost:SetText(cost > 0 and tr("CP") .. " " .. cost or tr("No CP"))
    button:SetScript("OnClick", function()
        synthesis.act(index)
    end)
    G.keepFromCursor(button)
    return part
end

local function newGauge(spec)
    local C = synthesis.COUNT
    text("LEFT", synthesis.TEXT, L.CREAM, C.x, spec.y):SetText(spec.label)
    text("CENTER", C.size, L.SOFT, C.slash, spec.count, W.FONT_TITLE):SetText("/")
    return { bar = G.newGauge(panel, spec.bar), count = text("RIGHT", C.size, L.SOFT, C.left, spec.count, W.FONT_TITLE),
        most = text("LEFT", C.size, L.SOFT, C.right, spec.count, W.FONT_TITLE) }
end

local function newWear(digits)
    local V, B = synthesis.WEAR, synthesis.WEAR.block
    text("LEFT", synthesis.TEXT, L.CREAM, V.x, V.y):SetText(tr("Durability"))
    text("CENTER", synthesis.COUNT.size, L.SOFT, V.slash, V.middle, W.FONT_TITLE):SetText("/")
    art.wear = text("RIGHT", V.size, xiv.QuickSynthesis.MADE, V.left, V.middle, digits)
    art.wearMost = text("LEFT", V.size, L.SOFT, V.right, V.middle, digits)
    for index = 1, B.most do
        local block = { back = W.craft(panel, "ARTWORK", "blockOff"), lit = W.craft(panel, "ARTWORK", "block", 1) }
        for _, piece in pairs(block) do
            W.put(piece, panel, B.x + (index - 1) * B.pitch, B.y, B.size, B.size)
        end
        art.blocks[index] = block
    end
end

local function build()
    local B, I, N, P, A, Z, C, V, T = synthesis.BOX, synthesis.ICON, synthesis.NAME, synthesis.STEP, synthesis.LINES, synthesis.SIDE, synthesis.CONDITION,
        synthesis.CP, synthesis.NOTE
    local digits = xiv.RecipeDetails.DIGITS
    cover = CreateFrame("Frame")
    cover:EnableMouse(true)
    cover:EnableMouseWheel(true)
    cover:Hide()
    cover:SetScript("OnUpdate", follow)
    cover:SetScript("OnHide", function()
        local host = now.host
        now = nil
        cover:Hide()
        xiv.Binds.release(synthesis.CLAIM)
        host.reprompt()
    end)
    G.newPresser(cover, synthesis.BACK, synthesis.quit)
    for index in ipairs(synthesis.ACTIONS) do
        G.newPresser(cover, synthesis.PRESS .. index, function()
            press(index)
        end)
    end

    panel = CreateFrame("Frame", nil, cover)
    skin = G.dressPanel(panel, panel, {})
    for _, y in ipairs(A) do
        W.layoutLine(W.line(panel, "ARTWORK"), panel, A.x, y, A.width, 1)
    end
    W.layoutInset(W.figureNine(panel, "BORDER", "panel", Z.cap), panel, Z.x, Z.y, Z.width, Z.height, 1)
    W.layoutInset(W.figureNine(panel, "BORDER", "panel", V.cap), panel, V.x, V.y, V.width, V.height, 1)
    local item = CreateFrame("Frame", nil, panel)
    W.put(item, panel, I.x, I.y, I.size, I.size)
    art = { item = item, icon = S.newRowIcon(item, item:CreateTexture(nil, "BORDER")), name = text("LEFT", N.size, L.CREAM, N.x, N.y), blocks = {}, gauges = {},
        actions = {}, step = text("CENTER", P.size, L.SOFT, P.value, P.y - P.drop, digits), dot = W.craft(panel, "ARTWORK", "dot"),
        condition = text("LEFT", C.word.size, L.WHITE, C.word.x, C.word.y), cp = text("RIGHT", V.size, L.SOFT, V.value, V.middle, digits),
        note = text("CENTER", T.size, L.CREAM, B.width / 2, T.y), quit = G.newButton(panel, QUIT, synthesis.BUTTONS.quit, false, synthesis.quit),
        again = G.newButton(panel, tr("Again"), synthesis.BUTTONS.again, true, again) }
    art.name:SetWidth(N.width)
    art.note:SetWidth(T.width)
    art.note:SetWordWrap(true)
    art.note:SetSpacing(T.leading)
    W.put(art.dot, panel, C.dot.x, C.dot.y, C.dot.size, C.dot.size)
    text("RIGHT", P.small, L.FAINT, P.label, P.y, xiv.labelFont("MiedingerMedium.ttf", tr("STEP"))):SetText(tr("STEP"))
    text("LEFT", synthesis.TEXT, L.CREAM, C.x, C.y):SetText(tr("Condition"))
    text("LEFT", synthesis.TEXT, L.CREAM, V.label, V.middle):SetText(tr("CP"))
    text("LEFT", synthesis.TEXT, L.FAINT, V.most, V.middle):SetText("/ " .. rules.CP)
    newWear(digits)
    for index, spec in ipairs(synthesis.GAUGES) do
        art.gauges[index] = newGauge(spec)
    end
    for index, spec in ipairs(synthesis.ACTIONS) do
        art.actions[index] = newAction(index, spec)
    end
end

local function claim()
    local keys = { PAD2 = synthesis.BACK, ESCAPE = synthesis.BACK }
    for index, spec in ipairs(synthesis.ACTIONS) do
        keys[spec.pad], keys[tostring(index)] = synthesis.PRESS .. index, synthesis.PRESS .. index
    end
    xiv.Binds.claim(synthesis.CLAIM, keys, false, true, false, true)
end

function synthesis.shown()
    return now ~= nil
end

function synthesis.prompts()
    local shown = {}
    if now.state ~= "play" and synthesis.NOTES[now.state] then
        shown[1] = { keys = { "PAD1" }, text = synthesis.AGAIN[now.state], dim = not art.again.button:IsEnabled() }
    end
    shown[#shown + 1] = { keys = { "PAD2" }, text = now.state == "done" and CLOSE or QUIT }
    return shown
end

function synthesis.open(host, entry)
    if not cover then
        build()
    end
    local B, I = synthesis.BOX, synthesis.ICON
    now = { host = host, entry = entry, game = nil, state = "play", shown = nil, last = nil, from = 0, still = 0 }
    cover:SetParent(host.frame)
    cover:SetAllPoints(host.face)
    cover:SetFrameLevel(host.frame:GetFrameLevel() + B.level)
    panel:SetFrameLevel(cover:GetFrameLevel() + 1)
    G.layoutPanel(skin, B.width, B.height)
    panel:ClearAllPoints()
    panel:SetPoint("CENTER", host.face, "CENTER", 0, 0)
    cover:Show()

    S.placeRowIcon(art.icon, art.item, 0, I.size, 0)
    S.paintRowIcon(art.icon, entry.icon)
    art.name:SetText(entry.name)
    claim()
    if padStyle() then
        SmartNavigation:HideCursor()
    end
    begin()
end

local function settle(state)
    if now and now.state == "cast" then
        turn(state)
    end
end

local function repaint()
    if now then
        paint()
    end
end

for _, event in ipairs(synthesis.EVENTS) do
    local state = event == "UNIT_SPELLCAST_SUCCEEDED" and "done" or "stopped"
    xiv.on(event, function(_, unit, _, spell)
        if now and now.state == "cast" and unit == "player" and spell == now.entry.id then
            C_Timer.After(0, function()
                settle(state)
            end)
        end
    end)
end
xiv.on("BAG_UPDATE_DELAYED", function()
    if now then
        C_Timer.After(0, repaint)
    end
end)
