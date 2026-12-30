local _, xiv = ...

local tr = xiv.text

local page = {}
xiv.TalentPage = page

page.PREFIX = "talents"
page.FOOTER = "classTalentsFrameFooter"
page.SEARCH_FOOTER = "TalentsFrameSearchBoxFooterinputLegend"
page.SIZE = { width = 900, height = 591, bare = 524 }
page.ART = { x = 9, top = 60, bare = 37, width = 882, height = 470, strip = 50, below = { full = 36, bare = 8 } }
page.FADE = xiv.MEDIA .. "Textures\\Window\\TalentFade"
page.TABS = { left = 18, right = 882, overlap = 5, top = 41 }
page.CHECK = { width = 17, height = 14 }
page.HEAD = { y = 25, icon = 28, art = 24, name = 36, size = 25, count = 15, right = 214, gap = 8, color = { 0.93, 0.93, 0.93 } }
page.FOOT = { y = 560, spark = 24, x = 18, text = 45, size = 14, gap = 10, drop = 1.5, left = { 0.62, 1, 0.45 },
    builds = { x = 822, width = 120 } }
page.APPLY = { width = 170, pad = 16, gap = 14, lit = 0.6 }
page.HIDDEN = { "Background", "BackgroundBorder", "DividerHorizontalLeft", "DividerHorizontalRight", "DividerVerticalLeft", "DividerVerticalRight",
    "OverlayBackgroundRight" }

local W, G, S, T, B = xiv.Window, xiv.GameWindow, xiv.ItemSlot, xiv.TalentTile, xiv.ClassBadge
local frame, talents = nil, nil
local skin = nil
local body, art = nil, nil
local badge, unspent = nil, nil
local heads, tabs, shoulders = {}, {}, {}
local apply, activate, saved = nil, nil, nil
local aimed = nil
local linking = false
local undo = { key = nil }

local function checkMark()
    local rect, size, C = W.FIGURES.check, W.FIGURES_SIZE, page.CHECK
    return string.format(" |T%sCharacter:%d:%d:0:0:%d:%d:%d:%d:%d:%d|t", W.TEXTURES, C.height, C.width, size, size, rect[1], rect[2], rect[3], rect[4])
end

local function hideRegions(part)
    for _, region in ipairs({ part:GetRegions() }) do
        region:SetAlpha(0)
    end
end

local function usable(index)
    return index == 1 or GetNumSpecGroups() > 1
end

local function layoutTabs()
    local shown = {}
    for index, id in ipairs({ talents.primarySpecTabID, talents.secondarySpecTabID }) do
        local tab = tabs[index]
        tab.label:SetText(tab.name .. (talents:GetActiveTab() == id and checkMark() or ""))
        shown[index] = tab
        G.paintTab(tab, talents:GetTab() == id, usable(index))
    end
    G.layoutTabs(skin.face, shown, page.TABS)
end

local function placeShoulders()
    local shown = InputUtil.IsGamepadUIEnabled() and not talents:IsInspecting()
    for side, shoulder in pairs(shoulders) do
        shoulder.frame:SetShown(shown)
        if shown then
            shoulder.frame:SetFrameLevel(talents.TabSystem:GetFrameLevel() + G.SHOULDER.level)
            G.layoutShoulder(shoulder, side)
        end
    end
    shoulders.RIGHT.frame:SetAlpha(usable(2) and 1 or G.TAB.off)
end

local function newHead(index)
    local H = page.HEAD
    local x = T.TREE.x + (index - 1) * T.TREE.pitch
    local head = { x = x, picture = CreateFrame("Frame", nil, body), icon = nil,
        name = W.text(body, "LEFT", H.size, H.color, W.FONT_TITLE), count = W.text(body, "RIGHT", H.count, B.CREAM, xiv.MEDIA .. "Fonts\\MiedingerMedium.ttf") }
    head.picture:SetSize(H.icon, H.icon)
    head.picture:SetPoint("TOPLEFT", body, "TOPLEFT", x, -(H.y - H.icon / 2))
    head.icon = S.newRowIcon(head.picture, head.picture:CreateTexture(nil, "BORDER"))
    head.icon.frame:SetAlpha(0)
    W.talentArt(head.picture, "OVERLAY", "frame"):SetAllPoints(head.picture)
    head.name:SetPoint("LEFT", body, "TOPLEFT", x + H.name, -H.y)
    head.count:SetPoint("RIGHT", body, "TOPLEFT", x + H.right, -H.y)
    return head
end

local function writeHeads()
    local H = page.HEAD
    for index, header in ipairs(talents.treeHeaders or {}) do
        header:SetAlpha(0)
        header:EnableMouse(false)
        heads[index] = heads[index] or newHead(index)
        local head = heads[index]
        S.placeRowIcon(head.icon, head.picture, (H.icon - H.art) / 2, H.art, (H.icon - H.art) / 2)
        S.paintRowIcon(head.icon, header.displayInfo.icon)
        head.count:SetText(header.Text:GetText())
        head.name:SetText(header.displayInfo.displayName)
        head.name:SetTextScale(1)
        head.name:SetTextScale(math.min(1, (H.right - H.name - H.gap - head.count:GetStringWidth()) / head.name:GetUnboundedStringWidth()))
    end
end

local function writeUnspent()
    local currency = talents.treeCurrencyInfo and talents.treeCurrencyInfo[1]
    local left = currency and currency.quantity or 0
    unspent.count:SetText(left)
    W.ink(unspent.count, left > 0 and page.FOOT.left or B.CREAM)
end

local function markStaged()
    T.markStaged(not talents:IsInspecting() and talents:GetConfigID())
    xiv.BuildList.refresh()
end

local function applyIcon()
    for _, child in ipairs({ talents.ApplyButton:GetChildren() }) do
        if child.HoldAnim then
            return child
        end
    end
    return nil
end

local function dressApplyKey()
    local icon = applyIcon()
    if apply.key or not icon then
        return
    end
    local light = nil
    apply.key, light = G.holdKey(icon, apply.button)
    local art = W.button(light, "OVERLAY")
    W.blendSlices(art, "ADD")
    W.tintSlices(art, 1, 1, 1, page.APPLY.lit)
    apply.lit = art
end

local function dressUndoKey()
    if undo.key or not InputUtil.IsGamepadUIEnabled() then
        return
    end
    local light = nil
    undo.key, light = G.holdKey(talents.GamepadUndoButton, talents.UndoButton)
    local art = W.figure(light, "OVERLAY", "reset")
    art:SetBlendMode("ADD")
    art:SetAllPoints(light)
end

local function placeRound(button, x)
    button:SetSize(G.ROUND.size, G.ROUND.size)
    button:ClearAllPoints()
    button:SetPoint("CENTER", skin.face, "TOPLEFT", x, -page.FOOT.y)
end

local function placeButtons()
    local A, K = page.APPLY, G.KEY
    dressApplyKey()
    dressUndoKey()
    if apply.key then
        apply.wide = G.fitKey(apply.key, K.size)
    end
    local width = math.max(A.width, math.ceil(apply.button:GetFontString():GetStringWidth() + 2 * (A.pad + (apply.key and apply.wide + K.gap or 0))))
    G.layoutButton(apply.skin, width)
    if apply.lit then
        W.layoutSlices(apply.lit, apply.button, 0, 0, width, G.BUTTON.h, 1)
    end
    G.alignLabel(apply)
    local middle, y, own = page.SIZE.width / 2, page.FOOT.y, talents:IsActiveTabSelected()
    apply.button:ClearAllPoints()
    apply.button:SetPoint("CENTER", skin.face, "TOPLEFT", middle, -y)
    apply.button:SetAlpha(own and 1 or 0)
    apply.button:EnableMouse(own)

    local x = middle + width / 2 + A.gap
    if undo.key then
        undo.key.frame:SetAlpha(talents:IsInspecting() and 0 or 1)
    end
    if undo.key and InputUtil.IsGamepadUIEnabled() then
        local wide = G.fitKey(undo.key, K.size)
        undo.key.frame:ClearAllPoints()
        undo.key.frame:SetPoint("LEFT", skin.face, "TOPLEFT", x, -y)
        x = x + wide + K.gap
    end
    placeRound(talents.UndoButton, x + G.ROUND.size / 2)
    placeRound(talents.ResetButton, x + G.ROUND.size / 2)

    local spec = talents.ActiveSpec
    spec:ClearAllPoints()
    spec:SetPoint("CENTER", skin.face, "TOPLEFT", middle, -y)
    spec.ActivateButton:SetShown(not own)
    G.layoutButton(activate, A.width)
    G.layoutButton(saved, page.FOOT.builds.width)
end

local function who()
    if not talents:IsInspecting() then
        return B.player()
    end
    local class, unit = C_CreatureInfo.GetClassInfo(frame:GetClassID()), frame:GetInspectUnit()
    local level = unit and UnitLevel(unit)
    return { name = class.className, class = class.classFile, level = level and level > 0 and level or nil }
end

local function arrangeTop()
    B.arrange(badge, skin, talents.SearchBox, who())
    G.placeRound(talents.SearchOptionsDropdown, skin.face, 1)
end

local function placeBody()
    local inspecting = talents:IsInspecting()
    unspent.frame:SetShown(not inspecting)
    body:ClearAllPoints()
    body:SetPoint("TOPLEFT", skin.face, "TOPLEFT", page.ART.x, -(inspecting and page.ART.bare or page.ART.top))
    art:SetSize(page.ART.width, page.ART.height + page.ART.below[inspecting and "bare" or "full"])
end

local function linkCursor()
    linking = false
    if InCombatLockdown() or not talents:IsVisible() then
        return
    end
    local D, spec = SMART_NAV_INPUT_DIRECTION, talents.ActiveSpec
    local lowest = T.steerBelow(saved.button)
    G.steerCursor(saved.button, D.UP, lowest or true)
    G.steerCursor(saved.button, D.DOWN, true)
    G.steerCursor(saved.button, D.RIGHT, true)
    G.steerCursor(saved.button, D.LEFT, spec:IsShown() and spec.ActivateButton:IsShown() and spec.ActivateButton or true)
end

local function linkSoon()
    if not linking then
        linking = true
        C_Timer.After(0, linkCursor)
    end
end

function page.arrange()
    G.layout(skin, page.SIZE.width, talents:IsInspecting() and page.SIZE.bare or page.SIZE.height, frame:GetTitleText():GetText())
    placeBody()
    layoutTabs()
    placeShoulders()
    placeButtons()
    arrangeTop()
    for button in talents:EnumerateAllTalentButtons() do
        T.place(button, skin.face)
    end
    T.dressLinks()
    writeHeads()
    writeUnspent()
    linkSoon()
end

local function dockTip(button, tooltip)
    if InputUtil.IsGamepadUIEnabled() and talents:IsTalentButton(button) and button:IsVisible() and S.skins[button] then
        xiv.SlotCursor.dockBeside(skin.face, button, tooltip)
    end
end

local function newFade(holder)
    local mask = holder:CreateMaskTexture()
    mask:SetTexture(page.FADE, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetAllPoints(art)
    return mask
end

local function fadePainting()
    local mask = newFade(talents)
    for _, region in ipairs({ talents:GetRegions() }) do
        if region:GetObjectType() == "Texture" and region:GetDrawLayer() == "BACKGROUND" then
            region:AddMaskTexture(mask)
        end
    end
    local shade = talents.DisabledOverlay.GrayOverlay
    shade:ClearAllPoints()
    shade:SetAllPoints(art)
    shade:AddMaskTexture(newFade(talents.DisabledOverlay))
end

local function dressArt()
    local A = page.ART
    S.parkKeys(talents, page.HIDDEN)
    body, art = CreateFrame("Frame", nil, talents), CreateFrame("Frame", nil, talents)
    body:SetSize(A.width, A.height)
    art:SetPoint("TOPLEFT", body, "TOPLEFT")
    for _, part in ipairs({ talents.ClassBackground, talents.BackgroundFlash }) do
        part:ClearAllPoints()
        part:SetAllPoints(art)
    end
    talents.DisabledOverlay:ClearAllPoints()
    talents.DisabledOverlay:SetAllPoints(body)
    fadePainting()
    W.layoutLine(W.line(body, "ARTWORK"), body, 0, A.strip - W.LINE_H / 2, A.width, 1)

    local mask = newFade(body)
    for index = 2, #T.GRID.left do
        for _, piece in ipairs(W.wall(body, "BORDER", (index - 1) * T.TREE.pitch - W.LINE_H / 2, A.strip, A.height - A.strip)) do
            piece:AddMaskTexture(mask)
        end
    end
end

local function dressFoot()
    local F, holder = page.FOOT, CreateFrame("Frame", nil, talents)
    holder:SetAllPoints(skin.face)
    local spark, label = W.talentArt(holder, "ARTWORK", "spark"), W.text(holder, "LEFT", F.size, B.CREAM)
    spark:SetSize(F.spark, F.spark)
    spark:SetPoint("LEFT", holder, "TOPLEFT", F.x, -F.y)
    label:SetPoint("LEFT", holder, "TOPLEFT", F.text, -F.y)
    label:SetText(UNSPENT_POINTS)
    unspent = { frame = holder, count = W.text(holder, "LEFT", F.size, B.CREAM, xiv.MEDIA .. "Fonts\\MiedingerMedium.ttf") }
    unspent.count:SetPoint("LEFT", label, "RIGHT", F.gap, -F.drop)

    local button = CreateFrame("Button", nil, holder)
    button:SetNormalFontObject("GameFontNormal")
    button:SetText(tr("Builds"))
    button:SetScript("OnClick", xiv.BuildList.toggle)
    button:SetPoint("CENTER", holder, "TOPLEFT", F.builds.x, -F.y)
    saved = G.dressButton(button)
end

local function dressTabs()
    for index, id in ipairs({ talents.primarySpecTabID, talents.secondarySpecTabID }) do
        local name = index == 1 and DUAL_SPEC_PRIMARY or DUAL_SPEC_SECONDARY
        tabs[index] = G.dressTab(talents.TabSystem:GetTabButton(id), name, layoutTabs)
        tabs[index].name = name
    end
    hideRegions(talents.GamepadPrimaryTabIcon)
    hideRegions(talents.GamepadSecondaryTabIcon)
    shoulders.LEFT = G.newShoulder(skin.face, "PADLSHOULDER")
    shoulders.RIGHT = G.newShoulder(skin.face, "PADRSHOULDER")
end

local function dressRoundButton(button)
    hideRegions(button)
    G.quiet(button)
    G.lightRound(button, W.figure(button, "ARTWORK", "reset"))
end

local function dressButtons()
    talents.ApplyButton.YellowGlow:SetAlpha(0)
    talents.ActiveSpec.ActivateButton.YellowGlow:SetAlpha(0)
    talents.ActiveSpec.ActiveLabel:SetAlpha(0)
    apply = { button = talents.ApplyButton, skin = G.dressButton(talents.ApplyButton), key = nil, wide = 0, lit = nil }
    activate = G.dressButton(talents.ActiveSpec.ActivateButton)
    dressRoundButton(talents.UndoButton)
    dressRoundButton(talents.ResetButton)
    G.watchEnabled(talents.ApplyButton, function()
        G.alignLabel(apply)
    end)
end

local function dressTools()
    hideRegions(talents.SearchBoxIcon)
    hideRegions(talents.SettingsTopFaceIcon)
    hideRegions(talents.SearchOptionsDropdown)
    G.dressRound(talents.SearchOptionsDropdown, skin.face, "gear")
    talents.ClassCurrencyDisplay:SetAlpha(0)
    talents.FxModelScene:SetAlpha(0)
    xiv.park(talents.CommitSpinner, xiv.hiddenParent)
    talents.ButtonsParent:SetClipsChildren(false)
end

local function showSet()
    layoutTabs()
    placeButtons()
    linkSoon()
end

local function followSet()
    local held = InputUtil.IsGamepadUIEnabled() and SmartNavigation:GetCurrentButton() == talents.ActiveSpec.ActivateButton
    showSet()
    T.paintAll()
    if held and talents:IsActiveTabSelected() and talents:IsVisible() and not InCombatLockdown() then
        SmartNavigation:SetTargetButtonForFrame(frame, talents:GamepadGetStartingButtonForTree())
    end
end

local function cursorNode()
    local button = InputUtil.IsGamepadUIEnabled() and SmartNavigation:GetCurrentButton()
    return button and talents:IsTalentButton(button) and button:GetNodeID() or nil
end

local function keepCursor()
    local button = aimed and talents:GetTalentButtonByNodeID(aimed)
    if button and button:IsVisible() and not InCombatLockdown() then
        SmartNavigation:SetTargetButtonForFrame(frame, button)
    end
    aimed = nil
end

local function watch()
    hooksecurefunc(talents, "UpdateTalentButtonPosition", function(_, button)
        T.place(button, skin.face)
        linkSoon()
    end)
    hooksecurefunc(talents, "AcquireEdge", T.dressLinks)
    hooksecurefunc(talents, "DisplayFullSearchResults", T.paintAll)
    hooksecurefunc(talents, "RefreshTreeHeaders", writeHeads)
    hooksecurefunc(talents, "RefreshClassCurrencyDisplay", writeUnspent)
    hooksecurefunc(talents, "UpdateConfigButtonsState", markStaged)
    hooksecurefunc(talents, "SetTab", showSet)
    hooksecurefunc(talents, "UpdateTabs", followSet)
    hooksecurefunc(talents.TabSystem, "Layout", layoutTabs)
    hooksecurefunc(talents, "SetCommitVisualsActive", function(_, active)
        if active then
            aimed = aimed or cursorNode()
            T.startLearning()
        end
    end)
    hooksecurefunc(talents, "SetCommitCompleteVisualsActive", function(_, active)
        if active then
            T.finishLearning()
            keepCursor()
        end
    end)
    EventRegistry:RegisterCallback("TalentButton.OnClick", function(_, button, key)
        if key == "LeftButton" and button:GetTalentFrame() == talents and not IsModifierKeyDown() then
            T.refuse(button)
        end
    end, page)
    EventRegistry:RegisterCallback("TalentDisplay.TooltipCreated", function(_, button, tooltip)
        dockTip(button, tooltip)
    end, page)
end

function page.view()
    return PlayerSpellsFrame.TalentsFrame
end

function page.revise(entries)
    if xiv.BuildList.shown() then
        return { { keys = { "PAD1" }, text = tr("Select"), dim = false }, { keys = { "PAD2" }, text = tr("Close"), dim = false } }
    elseif not talents:IsInspecting() then
        return xiv.PlayerSpells.withHints(entries)
    end
    local list = {}
    for _, entry in ipairs(entries) do
        if entry.text ~= GAMEPAD_TALENT_ADD_POINT and entry.text ~= GAMEPAD_TALENT_REMOVE_POINT then
            list[#list + 1] = entry
        end
    end
    return xiv.PlayerSpells.withHints(list)
end

function page.dress(window)
    frame, talents = window, window.TalentsFrame
    skin = G.newSkin(frame, talents)
    G.addTitle(skin)
    G.addTitleLine(skin)
    G.loosen(skin)
    dressArt()
    dressFoot()
    T.setup(talents, body)
    badge = B.new(skin.face)
    dressTabs()
    dressButtons()
    dressTools()
    xiv.SpellSearch.dress(talents.SearchPreviewContainer, talents.SearchBox)
    xiv.TalentBuilds.setup(talents)
    xiv.BuildList.setup(talents, skin.face, saved.button, function()
        xiv.PlayerSpells.refreshPrompts(page)
    end)
    watch()
    return skin
end

function page.needs()
    if xiv.setting(page.PREFIX) ~= "ffxiv" then
        return tr("Off while %1 is set to Default.", tr("Talents"))
    end
    return nil
end
