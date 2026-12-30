local _, xiv = ...

local tr = xiv.text

local window = {}
xiv.BestGear = window

window.BUTTONS = { close = "XIVForeverBestGearClose", back = "XIVForeverBestGearBack", next = "XIVForeverBestGearNext" }
window.KEYS = { PAD2 = "close", ESCAPE = "close", PADLSHOULDER = "back", PADRSHOULDER = "next" }
window.LEVEL = 600
window.BOX = { width = 672, height = 148 }
window.TABS = { left = 16, right = 656, overlap = 5, room = 34 }
window.SIDES = { { x = 16 }, { x = 352 } }
window.HEAD = { y = 46, size = 12, right = 296, digits = "%04d", star = 24, starX = 5, starY = 1, number = 14.5 }
window.TEAL = { 69 / 255, 178 / 255, 174 / 255 }
window.CREAM = { 238 / 255, 225 / 255, 197 / 255 }
window.WHITE = { 238 / 255, 238 / 255, 238 / 255 }
window.GREY = { 157 / 255, 157 / 255, 157 / 255 }
window.YELLOW = { 250 / 255, 248 / 255, 124 / 255 }
window.LIST = { y = 61, height = 24 }
window.ROW = { width = 312, kind = { x = 4, y = 2, size = 20 }, icon = { x = 28, y = 2, size = 20 }, name = { x = 56, y = 13, width = 256, size = 14 },
    arrow = { x = -36, width = 36, height = 24 }, band = { x = 48, width = 264, alpha = 214 / 255 } }
window.LINE = { x = 9, gap = 5, width = 654 }
window.NOTE = { x = 14, gap = 25, width = 644, size = 12 }
window.FOOT = { gap = 41, widths = { 160, 200, 160 }, between = 20 }
window.SLOTS = {
    { INVSLOT_MAINHAND, "mainKind" }, { INVSLOT_OFFHAND, "offKind" }, { INVSLOT_RANGED, "rangedKind" }, { INVSLOT_HEAD, "headKind" },
    { INVSLOT_NECK, "neckKind" }, { INVSLOT_SHOULDER, "shoulderKind" }, { INVSLOT_BACK, "backKind" }, { INVSLOT_CHEST, "chestKind" },
    { INVSLOT_WRIST, "wristKind" }, { INVSLOT_HAND, "handsKind" }, { INVSLOT_WAIST, "waistKind" }, { INVSLOT_LEGS, "legsKind" },
    { INVSLOT_FEET, "feetKind" }, { INVSLOT_FINGER1, "ringKind" }, { INVSLOT_FINGER2, "ringKind" }, { INVSLOT_TRINKET1, "trinketKind" },
    { INVSLOT_TRINKET2, "trinketKind" },
}

local W, G, S, L = xiv.Window, xiv.GameWindow, xiv.ItemSlot, xiv.Layout
local best, choice = xiv.GearBest, xiv.GearChoice
local panel, skin = nil, nil
local tabs, rows = {}, {}
local foot = nil
local plans, plan, found = {}, nil, nil
local opener = nil

local function padStyle()
    return InputUtil.IsGamepadUIEnabled() and not InCombatLockdown()
end

local function aim(button)
    if padStyle() then
        SmartNavigation:SetTargetButtonForFrame(CharacterFrame, button)
    end
end

local function showTip(row)
    if row.piece then
        GameTooltip:SetOwner(row.button, "ANCHOR_RIGHT")
        GameTooltip:SetHyperlink(row.piece.link)
        xiv.SlotCursor.dockBeside(skin.face, row.button, GameTooltip)
    end
end

local function newRow(side, kind)
    local R, button = window.ROW, CreateFrame("Button", nil, panel)
    button:SetSize(R.width, window.LIST.height)
    local row = { button = button, piece = nil, band = W.band(button, R.band.alpha, W.GOLD_BAND), kind = W.figure(button, "ARTWORK", kind),
        icon = S.newRowIcon(button, button:CreateTexture(nil, "BORDER")), name = W.text(button, "LEFT", R.name.size, window.WHITE), arrow = nil }
    W.put(row.kind, button, R.kind.x, R.kind.y, R.kind.size, R.kind.size)
    row.name:SetWidth(R.name.width)
    row.name:SetPoint("LEFT", button, "TOPLEFT", R.name.x, -R.name.y)
    if side == 2 then
        row.arrow = W.figure(button, "ARTWORK", "arrow")
        W.put(row.arrow, button, R.arrow.x, 0, R.arrow.width, R.arrow.height)
    end
    W.layoutBand(row.band, button, R.band.x, 0, R.band.width, window.LIST.height)
    W.showBand(row.band, false)

    button:SetScript("OnEnter", function()
        W.showBand(row.band, true)
        showTip(row)
    end)
    button:SetScript("OnLeave", function()
        W.showBand(row.band, false)
        GameTooltip:Hide()
    end)
    return row
end

local function paintRow(row, piece, changed)
    row.piece = piece
    S.showRowIcon(row.icon, piece ~= nil)
    if piece then
        S.paintRowIcon(row.icon, C_Item.GetItemIconByID(piece.link))
        row.name:SetText(C_Item.GetItemInfo(piece.link) or "")
        W.ink(row.name, S.qualityColor(C_Item.GetItemQualityByID(piece.link)) or window.WHITE)
    else
        row.name:SetText(NONE)
        W.ink(row.name, window.GREY)
    end
    if row.arrow then
        row.arrow:SetShown(changed)
    end
    if GameTooltip:IsOwned(row.button) then
        showTip(row)
    end
end

local function note()
    if not found.points then
        return tr("Forming recommendation...")
    end
    if found.changed == 0 then
        return tr("You're already wearing the best gear you carry.")
    end
    return tr("※Gear requiring multiple slots will only display in its main slot.")
end

local function writeScore(number, points)
    number.text:SetText(points and string.format(window.HEAD.digits, math.floor(points)) or "----")
end

local function paint()
    found = best.find(plan.builds[1])
    for index, slot in ipairs(window.SLOTS) do
        local id = slot[1]
        paintRow(rows[1][index], found.worn[id], false)
        paintRow(rows[2][index], found.outfit[id], found.outfit[id] ~= found.worn[id])
    end
    writeScore(skin.scores[1], found.now)
    writeScore(skin.scores[2], found.points)
    skin.note:SetText(note())

    local busy = best.busy()
    foot[1].button:SetEnabled(found.changed > 0 and not busy)
    foot[2].button:SetEnabled(not busy)
    for index, tab in ipairs(tabs) do
        G.paintTab(tab, plans[index] == plan, true)
    end
end

local function update()
    if window.shown() then
        paint()
    end
end

local function choose(index)
    plan = plans[index]
    PlaySound(SOUNDKIT.IG_CHARACTER_INFO_TAB)
    paint()
end

local function turn(delta)
    if #plans < 2 or xiv.Ask.shown() then
        return
    end
    for index, held in ipairs(plans) do
        if held == plan then
            choose((index - 1 + delta) % #plans + 1)
            return
        end
    end
end

local function setIcon()
    local held = found.outfit[INVSLOT_MAINHAND] or found.outfit[INVSLOT_CHEST]
    return held and C_Item.GetItemIconByID(held.link) or QUESTION_MARK_ICON
end

local function wear(done)
    best.wear(found.outfit, function(all)
        if all then
            done()
            window.close()
        else
            update()
        end
    end)
    if best.busy() then
        update()
        aim(foot[3].button)
    end
end

local function wearAndSave()
    local name, icon = plan.set, setIcon()
    wear(function()
        best.save(name, icon)
    end)
end

local function askSave()
    local name = plan.set
    local known = C_EquipmentSet.GetEquipmentSetID(name) ~= nil
    if not known and C_EquipmentSet.GetNumEquipmentSets() >= MAX_EQUIPMENT_SETS_PER_PLAYER then
        UIErrorsFrame:AddExternalErrorMessage(tr("You can't have more than %1 gear sets.", MAX_EQUIPMENT_SETS_PER_PLAYER))
        return
    end
    xiv.Ask.open({ owner = CharacterFrame, face = skin.face, back = foot[2].button, yes = wearAndSave,
        text = known and tr("Equip this gear and update the gear set %1?", name) or tr("Equip this gear and save it as the gear set %1?", name) })
end

local function newButton(text, run)
    local button = CreateFrame("Button", nil, panel)
    button:SetNormalFontObject("GameFontNormal")
    button:SetText(text)
    button:SetScript("OnClick", run)
    return G.dressButton(button)
end

local function newKey(name, run)
    local button = CreateFrame("Button", window.BUTTONS[name], panel)
    button:RegisterForClicks("AnyDown")
    button:SetScript("OnClick", run)
    return button
end

local function newScore(x)
    local H = window.HEAD
    local number = { text = W.text(skin.face, "RIGHT", H.number, window.TEAL, xiv.MEDIA .. "Fonts\\MiedingerMedium.ttf"), star = W.figure(skin.face, "ARTWORK", "star"), x = x + H.right }
    number.star:SetSize(H.star, H.star)
    number.star:SetPoint("RIGHT", number.text, "LEFT", H.starX, H.starY)
    return number
end

local function newHeads()
    skin.heads, skin.scores = {}, {}
    for side, text in ipairs({ xiv.sense("Current", "gear"), tr("Recommended") }) do
        local title = xiv.capitals(text)
        skin.heads[side] = W.text(skin.face, "LEFT", window.HEAD.size, window.CREAM, xiv.labelFont("MiedingerMedium.ttf", title))
        skin.heads[side]:SetText(title)
        skin.scores[side] = newScore(window.SIDES[side].x)
    end
end

local function newTab(index)
    local button = CreateFrame("Button", nil, panel)
    button:SetScript("OnClick", function()
        choose(index)
    end)
    return G.newTab(button)
end

local function build()
    panel = CreateFrame("Frame", nil, CharacterFrame)
    panel:SetFrameStrata("HIGH")
    panel:SetFrameLevel(window.LEVEL)
    panel:EnableMouse(true)
    panel:EnableMouseWheel(true)
    skin = G.dressPanel(panel, panel, {})
    G.addTitleLine(skin)
    skin.title = W.label(skin.face)
    G.dressClose(skin, newKey("close", function()
        if xiv.Ask.shown() then
            xiv.Ask.cancel()
        else
            window.close()
        end
    end))
    newKey("back", function()
        turn(-1)
    end)
    newKey("next", function()
        turn(1)
    end)
    skin.shoulders = { LEFT = G.newShoulder(skin.face, "PADLSHOULDER"), RIGHT = G.newShoulder(skin.face, "PADRSHOULDER") }

    newHeads()
    for side in ipairs(window.SIDES) do
        rows[side] = {}
        for index, slot in ipairs(window.SLOTS) do
            rows[side][index] = newRow(side, slot[2])
        end
    end
    skin.line = W.line(skin.face, "ARTWORK")
    skin.note = W.text(skin.face, "LEFT", window.NOTE.size, window.YELLOW)
    skin.note:SetWidth(window.NOTE.width)
    foot = {
        newButton(tr("Equip"), function()
            wear(function() end)
        end),
        newButton(tr("Equip and Save Gear Set"), askSave),
        newButton(CANCEL, function()
            window.close()
        end),
    }
end

local function linkCursor()
    local D, left, right = SMART_NAV_INPUT_DIRECTION, rows[1], rows[2]
    local top = #plans > 1 and tabs[1].parent or true
    for index in ipairs(window.SLOTS) do
        local one, two = left[index].button, right[index].button
        G.steerCursor(one, D.UP, index > 1 and left[index - 1].button or top)
        G.steerCursor(two, D.UP, index > 1 and right[index - 1].button or top)
        G.steerCursor(one, D.DOWN, left[index + 1] and left[index + 1].button or foot[1].button)
        G.steerCursor(two, D.DOWN, right[index + 1] and right[index + 1].button or foot[3].button)
        G.steerCursor(one, D.LEFT, true)
        G.steerCursor(one, D.RIGHT, two)
        G.steerCursor(two, D.LEFT, one)
        G.steerCursor(two, D.RIGHT, true)
    end
    for index, button in ipairs(foot) do
        G.steerCursor(button.button, D.UP, rows[index == 1 and 1 or 2][#window.SLOTS].button)
        G.steerCursor(button.button, D.DOWN, true)
        G.steerCursor(button.button, D.LEFT, foot[index - 1] and foot[index - 1].button or true)
        G.steerCursor(button.button, D.RIGHT, foot[index + 1] and foot[index + 1].button or true)
    end
    for index in ipairs(plans) do
        G.steerCursor(tabs[index].parent, D.UP, true)
        G.steerCursor(tabs[index].parent, D.DOWN, left[1].button)
        G.steerCursor(tabs[index].parent, D.LEFT, index > 1 and tabs[index - 1].parent or true)
        G.steerCursor(tabs[index].parent, D.RIGHT, plans[index + 1] and tabs[index + 1].parent or true)
    end
end

local function placeTabs()
    local shown = {}
    for index, held in ipairs(plans) do
        tabs[index] = tabs[index] or newTab(index)
        tabs[index].label:SetText(held.name)
        shown[index] = tabs[index]
    end
    for index, tab in ipairs(tabs) do
        tab.parent:SetShown(#plans > 1 and index <= #plans)
    end
    if #plans > 1 then
        G.layoutTabs(skin.face, shown, window.TABS)
    end
    G.showShoulders(skin, #plans > 1 and InputUtil.IsGamepadUIEnabled())
end

local function placeBody(top)
    local H, T, F, R = window.HEAD, window.LIST, window.FOOT, window.ROW
    for side, place in ipairs(window.SIDES) do
        skin.heads[side]:SetPoint("LEFT", skin.face, "TOPLEFT", place.x, -(top + H.y))
        skin.scores[side].text:SetPoint("RIGHT", skin.face, "TOPLEFT", skin.scores[side].x, -(top + H.y))
        for index, row in ipairs(rows[side]) do
            row.button:SetPoint("TOPLEFT", skin.face, "TOPLEFT", place.x, -(top + T.y + (index - 1) * T.height))
            S.placeRowIcon(row.icon, row.button, R.icon.y, R.icon.size, R.icon.x)
        end
    end

    local bottom, total = top + T.y + #window.SLOTS * T.height, -F.between
    W.layoutLine(skin.line, skin.face, window.LINE.x, bottom + window.LINE.gap, window.LINE.width, 1)
    skin.note:SetPoint("LEFT", skin.face, "TOPLEFT", window.NOTE.x, -(bottom + window.NOTE.gap))
    for _, width in ipairs(F.widths) do
        total = total + width + F.between
    end
    local x = (window.BOX.width - total) / 2
    for index, button in ipairs(foot) do
        G.layoutButton(button, F.widths[index])
        button.button:SetPoint("TOPLEFT", skin.face, "TOPLEFT", x, -(bottom + F.gap))
        x = x + F.widths[index] + F.between
    end
end

local function arrange()
    local B, top = window.BOX, #plans > 1 and window.TABS.room or 0
    local height = B.height + top + #window.SLOTS * window.LIST.height
    panel:SetScale(math.min(1, (UIParent:GetHeight() - G.SCREEN_GAP) / (height * CharacterFrame:GetScale())))
    panel:ClearAllPoints()
    panel:SetPoint("CENTER", CharacterFrame, "CENTER")
    G.layout(skin, B.width, height, tr("Recommended Gear"))
    L.align(panel, "LEFT")
    placeTabs()
    placeBody(top)
end

local function holdKeys()
    if window.shown() and not InCombatLockdown() then
        for key, name in pairs(window.KEYS) do
            SetOverrideBindingClick(panel, true, key, window.BUTTONS[name], "LeftButton")
        end
    end
end

local function onBinding(owner, _, key)
    if owner ~= panel and window.KEYS[key] and not best.asking() then
        holdKeys()
    end
end

local function planFor(key)
    for _, held in ipairs(plans) do
        if held.key == key then
            return held
        end
    end
    return nil
end

local function usualPlan()
    return planFor("special") or planFor(xiv.GearScore.now().build.role) or plans[1]
end

function window.shown()
    return panel ~= nil and panel:IsShown()
end

function window.plans()
    return choice.plans()
end

function window.open(owner, key)
    if InCombatLockdown() then
        UIErrorsFrame:AddExternalErrorMessage(ERR_NOT_IN_COMBAT)
        return
    end
    if not panel then
        build()
        CharacterFrame:HookScript("OnHide", window.close)
        hooksecurefunc("SetOverrideBindingClick", onBinding)
        hooksecurefunc("SetOverrideBinding", onBinding)
    end
    opener, plans = owner, choice.plans()
    plan = planFor(key) or usualPlan()
    panel:Show()
    xiv.Character.apply()
    arrange()
    paint()
    linkCursor()
    holdKeys()
    if padStyle() then
        SmartNavigation:RefreshButtonGroups(CharacterFrame)
        aim(found.changed > 0 and foot[1].button or foot[2].button)
    end
end

function window.close()
    if not window.shown() then
        return
    end
    panel:Hide()
    GameTooltip:Hide()
    if not InCombatLockdown() then
        ClearOverrideBindings(panel)
    end
    if CharacterFrame:IsShown() then
        xiv.Character.apply()
        aim(opener)
    end
end

function window.apply()
    update()
end

for _, event in ipairs({ "PLAYER_EQUIPMENT_CHANGED", "BAG_UPDATE_DELAYED" }) do
    xiv.on(event, update)
end
xiv.on("PLAYER_REGEN_DISABLED", window.close)
