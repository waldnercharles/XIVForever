local _, xiv = ...

local tr = xiv.text

local edit = {}
xiv.CrossbarEdit = edit

edit.DIM = 0.2
edit.WINDOW_W = 10.5
edit.WINDOW_H = 3.3
edit.WINDOW_RISE = 0.6
edit.TITLE_FONT = 0.42
edit.PROMPT_FONT = 0.31
edit.NAME_FONT = 0.36
edit.FOOT_FONT = 0.3
edit.GLYPH = 0.42
edit.ICON = 0.66
edit.DIALOG_W = 7.4
edit.DIALOG_H = 2.5
edit.BUTTON_W = 2.6
edit.BUTTON_H = 0.72
edit.EDIT_W = 1.49
edit.EDIT_H = 0.87
edit.EDIT_Y = 0.15
edit.EDIT_GLYPH = 0.38
edit.EDIT_FONT = 0.33
edit.EDIT_BOX = { 0, 0, 0, 0.72 }
edit.BOX_EDGE = 0.28
edit.BOX_MARGIN = 0.047
edit.SHADE = { 0.02, 0.03, 0.05, 0.78 }
edit.FOOT_EDGE = 0.5
edit.BAND = { 0.1, 0.3, 0.74, 0.86 }
edit.BAND_MASK = xiv.MenuView.TEXTURES .. "BandMask"
edit.FADE = 1.6
edit.TEXT = { 1, 1, 1 }
edit.SOFT = { 0.85, 0.92, 1 }
edit.STAGE_ONE = tr("Select a slot to edit\nby pressing its button combination.")
edit.STAGE_TWO = tr("Select a new slot for this command.\nSelect the same slot to delete the command.")
edit.STAGE_PLACE = tr("Select a slot for this command\nby pressing its button combination.")
edit.RESTING = { "PAD1", "PAD3", "PAD4", "PADDUP", "PADDDOWN", "PADDLEFT", "PADDRIGHT", "PADLSHOULDER" }
edit.active = false
edit.source = nil
edit.outside = nil
edit.dialog = nil
edit.ranks = nil
edit.strata = nil

local crossbar = xiv.Crossbar
local view = xiv.CrossbarView
local menuView = xiv.MenuView

function edit.actionFor(mode, index)
    local header = crossbar.header
    local form = header:GetAttribute("xiv-formset") or 0
    local set = form > 0 and form or (header:GetAttribute("xiv-set") or 1)
    if mode == "L" or mode == "R" then
        return header:GetAttribute("xiv-slot-" .. set .. mode .. "-" .. index)
    end
    local step = header:GetAttribute("xiv-ex-" .. mode .. "-cycle")
    if step then
        local cycled = (set - 1 + step) % crossbar.SETS + 1
        local side = header:GetAttribute("xiv-ex-" .. mode .. "-side") or "L"
        return header:GetAttribute("xiv-slot-" .. cycled .. side .. "-" .. index)
    end
    return header:GetAttribute("xiv-ex-" .. mode .. "-" .. index)
end

local function held()
    local mode = crossbar.state().mode
    return mode ~= "none" and mode ~= "PICK"
end

local function claimKeys()
    local keys, own = {}, edit.outside ~= nil and edit.outside.own ~= nil
    if own then
        for _, key in ipairs(edit.RESTING) do
            keys[key] = "XIVForeverEditRest"
        end
        keys[xiv.Pad.SET_KEY] = "XIVForeverSetKey"
    end
    if edit.dialog then
        keys.PAD1 = "XIVForeverEditConfirm"
        keys.PAD2 = "XIVForeverEditCancel"
        keys.PADDLEFT = "XIVForeverEditLeft"
        keys.PADDRIGHT = "XIVForeverEditRight"
    else
        keys.PAD2 = "XIVForeverEditCancel"
    end
    keys[xiv.Pad.EDIT_KEY] = "XIVForeverEditKey"
    keys.ESCAPE = "XIVForeverEditKey"
    xiv.Binds.claim("xhb-edit", keys, false, false, false, own)

    if edit.ranks and not edit.dialog then
        xiv.Binds.claim("xhb-edit-ranks", { PADDUP = "XIVForeverEditRankUp", PADDDOWN = "XIVForeverEditRankDown" }, false, false, false, true)
    else
        xiv.Binds.release("xhb-edit-ranks")
    end

    local back = edit.outside and edit.outside.back
    local triggers = {}
    for _, key in ipairs(xiv.Pad.allVariants(xiv.Pad.LEFT_TRIGGER)) do
        triggers[key] = back or "XIVForeverTriggerL"
    end
    for _, key in ipairs(xiv.Pad.allVariants(xiv.Pad.RIGHT_TRIGGER)) do
        triggers[key] = back or "XIVForeverTriggerR"
    end
    xiv.Binds.claim("xhb-edit-triggers", triggers, false, false, false, true)
end

local function showGameEditor()
    local outside = edit.outside
    if outside and outside.back then
        outside.back = nil
        outside.editor:SetAlpha(1)
        outside.editor:EnableGamePadButton(true)
    end
end

local function readRanks(id)
    edit.ranks = nil
    if not id then
        return
    end
    local list = xiv.Placement.ranks(C_Spell.GetSpellName(id))
    for index, entry in ipairs(list) do
        if entry.id == id and #list > 1 then
            edit.ranks = { list = list, index = index, start = index }
        end
    end
end

local function chosenRank()
    local ranks = edit.ranks
    if not ranks or ranks.index == ranks.start then
        return nil
    end
    return ranks.list[ranks.index].id
end

local function outsideSpell(outside)
    if outside.own then
        return nil
    end
    local first, bank = unpack(outside.params)
    if outside.pickup == C_Spell.PickupSpell then
        return first
    end
    if outside.pickup ~= C_SpellBook.PickupSpellBookItem or bank ~= Enum.SpellBookSpellBank.Player then
        return nil
    end
    local info = C_SpellBook.GetSpellBookItemInfo(first, bank)
    if info.itemType ~= Enum.SpellBookItemType.Spell then
        return nil
    end
    return info.spellID
end

local function apply()
    SecureHandlerExecute(crossbar.header, [[self:RunAttribute("xiv-apply")]])
end

function edit.start(always)
    if edit.active or InCombatLockdown() or not crossbar.enabled or not (always or xiv.setting("xhbEdit")) then
        return false
    end
    if xiv.setting("xhbLock") then
        xiv.say(tr("the cross hotbar is locked. Unlock it to edit."))
        return false
    end
    edit.active = true
    edit.source = nil
    edit.outside = nil
    edit.dialog = nil
    edit.ranks = nil
    xiv.Log.add("edit", "start")
    crossbar.header:SetAttribute("xiv-editing", 1)
    apply()
    claimKeys()
    edit.refresh()
    xiv.Sounds.ui("openWindow")
    return true
end

function edit.stop(quiet)
    if not edit.active then
        return
    end
    showGameEditor()
    edit.active = false
    edit.source = nil
    edit.outside = nil
    edit.dialog = nil
    edit.ranks = nil
    xiv.Log.add("edit", "stop")
    if crossbar.header and not InCombatLockdown() then
        crossbar.header:SetAttribute("xiv-editing", nil)
        apply()
    end
    xiv.Binds.release("xhb-edit")
    xiv.Binds.release("xhb-edit-triggers")
    xiv.Binds.release("xhb-edit-ranks")
    edit.refresh()
    if not quiet then
        xiv.Sounds.ui("closeWindow")
    end
end

function edit.toggle()
    if edit.active then
        edit.stop()
    else
        edit.start()
    end
end

local function move(from, to)
    if xiv.OwnActions.at(from) or xiv.OwnActions.at(to) then
        xiv.OwnActions.move(from, to)
        return
    end
    local rank = chosenRank()
    crossbar.pickup(from)
    if rank then
        ClearCursor()
        C_Spell.PickupSpell(rank)
    end
    crossbar.place(to)
    if GetCursorInfo() then
        crossbar.place(from)
    end
    ClearCursor()
end

local function placeOutside(action)
    local outside = edit.outside
    if outside.own then
        xiv.OwnActions.put(action, outside.own)
        return
    end
    local rank = chosenRank()
    ClearCursor()
    if rank then
        C_Spell.PickupSpell(rank)
    else
        outside.pickup(unpack(outside.params))
    end
    if GetCursorInfo() then
        crossbar.place(action)
    end
    ClearCursor()
end

function edit.press(index)
    if not edit.active or edit.dialog or InCombatLockdown() then
        return
    end
    local action = edit.actionFor(crossbar.state().mode, index)
    if not action then
        return
    end
    if edit.outside then
        placeOutside(action)
        xiv.Sounds.accept()
        edit.stop(true)
        view.refreshSlots()
        return
    end
    if not edit.source then
        if not crossbar.hasAction(action) then
            xiv.Sounds.blocked()
            return
        end
        edit.source = action
        readRanks(xiv.Placement.slotSpell(action))
        xiv.Sounds.accept()
        claimKeys()
        edit.refresh()
        return
    end
    if action == edit.source and not chosenRank() then
        edit.dialog = { choice = 1 }
        xiv.Sounds.ui("openWindow")
        claimKeys()
        edit.refresh()
        return
    end
    move(edit.source, action)
    xiv.Sounds.accept()
    edit.source = nil
    edit.ranks = nil
    claimKeys()
    edit.refresh()
    view.refreshSlots()
end

function edit.confirm()
    if not edit.dialog or InCombatLockdown() then
        return
    end
    if edit.dialog.choice == 1 then
        if xiv.OwnActions.at(edit.source) then
            xiv.OwnActions.set(edit.source, nil)
        else
            crossbar.pickup(edit.source)
            ClearCursor()
        end
        edit.source = nil
        edit.ranks = nil
        xiv.Sounds.ui("removeItem")
        view.refreshSlots()
    else
        xiv.Sounds.back()
    end
    edit.dialog = nil
    claimKeys()
    edit.refresh()
end

function edit.cancel()
    if edit.outside then
        xiv.Sounds.back()
        edit.stop(true)
        return
    end
    if edit.dialog then
        edit.dialog.choice = 2
        edit.confirm()
        return
    end
    if edit.source and not held() then
        edit.source = nil
        edit.ranks = nil
        xiv.Sounds.back()
        claimKeys()
        edit.refresh()
    end
end

function edit.stepRank(step)
    local ranks = edit.ranks
    if not ranks or edit.dialog or held() then
        return
    end
    local index = math.max(1, math.min(#ranks.list, ranks.index + step))
    if index == ranks.index then
        xiv.Sounds.blocked()
        return
    end
    ranks.index = index
    xiv.Sounds.cursor()
    edit.refresh()
end

local function placeThis(outside)
    if edit.active and (edit.source or edit.dialog) then
        return false
    end
    if not edit.active and not edit.start(outside.own ~= nil) then
        return false
    end
    edit.outside = outside
    readRanks(outsideSpell(outside))
    claimKeys()
    xiv.Log.add("edit", "place " .. tostring(outside.name))
    edit.refresh()
    return true
end

function edit.placeFrom(pickup, params, texture, name)
    return placeThis({ pickup = pickup, params = params, texture = texture, name = name })
end

function edit.placeOwn(entry)
    return placeThis({ own = entry.key, texture = xiv.OwnActions.icon(entry), name = entry.label })
end

function edit.deafen(frame)
    if edit.outside and edit.outside.editor == frame then
        frame:EnableGamePadButton(false)
    end
end

function edit.takeGameBind(frame)
    if frame.activeMode ~= "BIND_ACTION" or type(frame.pickupFunc) ~= "function" or not xiv.setting("xhbPlaceEdit") then
        return
    end
    local back = string.match(GetBindingAction(GAMEPAD_FACE_RIGHT, true), "^CLICK ([^:]+)")
    if not back then
        return
    end
    local info = frame.BindingInfoFrame
    if not edit.placeFrom(frame.pickupFunc, frame.pickupParams, info.ActionIcon:GetTexture(), info.ActionName:GetText()) then
        return
    end
    edit.outside.back = back
    edit.outside.editor = frame
    edit.deafen(frame)
    frame:SetAlpha(0)
    claimKeys()
end

local RAISE = {
    L = [[self:RunAttribute("xiv-trigger", "L", true)]],
    R = [[self:RunAttribute("xiv-trigger", "R", true)]],
}

local function heldTrigger()
    local pad = C_GamePad.GetDeviceMappedState()
    local held = pad and pad.buttons
    if not held then
        return nil
    end
    if held[xiv.Pad.index(xiv.Pad.LEFT_TRIGGER) or 0] then
        return "L"
    end
    if held[xiv.Pad.index(xiv.Pad.RIGHT_TRIGGER) or 0] then
        return "R"
    end
    return nil
end

function edit.gameBindEnded()
    local outside = edit.outside
    if not outside or not outside.back then
        return
    end
    showGameEditor()
    local side = heldTrigger()
    if not side then
        edit.stop()
        return
    end
    claimKeys()
    SecureHandlerExecute(crossbar.header, RAISE[side])
end

function edit.choose(step)
    if not edit.dialog then
        return
    end
    local choice = math.max(1, math.min(2, edit.dialog.choice + step))
    if choice == edit.dialog.choice then
        xiv.Sounds.blocked()
        return
    end
    edit.dialog.choice = choice
    xiv.Sounds.cursor()
    edit.refresh()
end

local function button(name, onClick)
    local frame = CreateFrame("Button", name, UIParent)
    frame:RegisterForClicks("AnyDown")
    frame:SetScript("OnClick", onClick)
    return frame
end

for index = 1, 8 do
    button("XIVForeverEdit" .. index, function()
        edit.press(index)
    end)
end
button("XIVForeverEditKey", edit.toggle)
button("XIVForeverEditCancel", edit.cancel)
button("XIVForeverEditRest", function() end)
button("XIVForeverEditConfirm", edit.confirm)
button("XIVForeverEditLeft", function()
    edit.choose(-1)
end)
button("XIVForeverEditRight", function()
    edit.choose(1)
end)
button("XIVForeverEditRankUp", function()
    edit.stepRank(1)
end)
button("XIVForeverEditRankDown", function()
    edit.stepRank(-1)
end)

local function label(parent, size, color)
    local text = parent:CreateFontString(nil, "OVERLAY")
    text:SetFont(view.FONT_HELP, size, "")
    text:SetTextColor(color[1], color[2], color[3])
    text:SetShadowColor(0, 0.05, 0.2, 1)
    text:SetShadowOffset(1, -1)
    return text
end

local function placeBox(box, parent, x, y, width, height)
    box:ClearAllPoints()
    box:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
    box:SetSize(width, height)
end

local function band(parent)
    local pieces = {}
    local color = edit.BAND
    local clear = CreateColor(color[1], color[2], color[3], 0)
    local full = CreateColor(color[1], color[2], color[3], color[4])
    pieces.left = parent:CreateTexture(nil, "BACKGROUND")
    pieces.left:SetColorTexture(1, 1, 1, 1)
    pieces.left:SetGradient("HORIZONTAL", clear, full)
    pieces.middle = parent:CreateTexture(nil, "BACKGROUND")
    pieces.middle:SetColorTexture(color[1], color[2], color[3], color[4])
    pieces.right = parent:CreateTexture(nil, "BACKGROUND")
    pieces.right:SetColorTexture(1, 1, 1, 1)
    pieces.right:SetGradient("HORIZONTAL", full, clear)
    local mask = parent:CreateMaskTexture()
    mask:SetTexture(edit.BAND_MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetAllPoints(parent)
    pieces.left:AddMaskTexture(mask)
    pieces.middle:AddMaskTexture(mask)
    pieces.right:AddMaskTexture(mask)
    return pieces
end

local function layoutBand(pieces, parent, width, height, fade)
    placeBox(pieces.left, parent, 0, 0, fade, height)
    placeBox(pieces.middle, parent, fade, 0, width - fade * 2, height)
    placeBox(pieces.right, parent, width - fade, 0, fade, height)
end

local function footItem(parent)
    local item = {}
    item.glyph = menuView.draw.makeGlyph(parent)
    item.text = label(parent, 12, edit.TEXT)
    return item
end

local function build()
    if edit.window then
        return
    end
    local root = view.root
    edit.overlay = CreateFrame("Frame", nil, root)
    edit.overlay:SetAllPoints(UIParent)
    edit.overlay:SetFrameLevel(20)
    local shade = edit.overlay:CreateTexture(nil, "BACKGROUND")
    shade:SetAllPoints()
    shade:SetColorTexture(0, 0, 0, edit.DIM)
    edit.overlay:Hide()

    local window = CreateFrame("Frame", nil, root)
    window:SetFrameLevel(90)
    window.band = band(window)
    window.title = label(window, 18, edit.TEXT)
    window.title:SetText(tr("Edit Hotbar"))
    window.prompt = label(window, 14, edit.SOFT)
    window.prompt:SetJustifyH("CENTER")
    window.prompt:SetSpacing(2)
    window.icon = window:CreateTexture(nil, "ARTWORK")
    window.icon:SetTexCoord(0.06, 0.94, 0.06, 0.94)
    window.gloss = view.draw.art(window, "ARTWORK", view.FRAME, view.FRAME.frame, 1)
    local mask = window:CreateMaskTexture()
    mask:SetTexture(view.MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetAllPoints(window.gloss)
    window.icon:AddMaskTexture(mask)
    window.name = label(window, 15, edit.TEXT)
    window.foot = menuView.draw.nineSlice(window, "ARTWORK", menuView.PARTS.box, 0)
    menuView.draw.tintNine(window.foot, unpack(edit.SHADE))
    window.items = { footItem(window), footItem(window), footItem(window) }
    window:Hide()
    edit.window = window

    local dialog = CreateFrame("Frame", nil, window)
    dialog:SetFrameLevel(100)
    local parts = menuView.PARTS
    dialog.frame = menuView.draw.nineSlice(dialog, "BACKGROUND", parts.frame, 16)
    dialog.text = label(dialog, 15, edit.TEXT)
    dialog.text:SetText(tr("Delete from hotbar?"))
    dialog.buttons = {}
    for index, word in ipairs({ tr("Yes"), tr("No") }) do
        local choice = {}
        choice.art = menuView.draw.threeSlice(dialog, "ARTWORK", parts.button, parts.button.rect, parts.button.cap)
        choice.text = label(dialog, 14, edit.TEXT)
        choice.text:SetText(word)
        dialog.buttons[index] = choice
    end
    dialog.cursor = menuView.draw.image(dialog, "OVERLAY", parts.cursor, parts.cursor.rect)
    dialog:Hide()
    edit.dialogFrame = dialog

    local prompt = CreateFrame("Frame", nil, view.main)
    prompt:SetFrameLevel(60)
    prompt.box = menuView.draw.nineSlice(prompt, "BACKGROUND", menuView.PARTS.box, 0)
    menuView.draw.tintNine(prompt.box, unpack(edit.EDIT_BOX))
    prompt.glyph = menuView.draw.makeGlyph(prompt)
    prompt.text = label(prompt, 11, edit.TEXT)
    prompt.text:SetText(tr("Edit"))
    prompt:Hide()
    edit.prompt = prompt
end

local function layoutFoot(window, s, width, height)
    local list = {}
    if edit.ranks and not held() then
        list[#list + 1] = { key = "DIRPADVERTICAL", word = tr("Change rank") }
    end
    if (edit.source or edit.outside) and not held() then
        list[#list + 1] = { key = "PAD2", word = tr("Cancel") }
    end
    list[#list + 1] = { key = xiv.Pad.EDIT_KEY, word = tr("Exit") }
    local glyph = s * edit.GLYPH
    local total = 0
    for index, item in ipairs(window.items) do
        local entry = list[index]
        if entry then
            item.text:SetFont(view.FONT_HELP, s * edit.FOOT_FONT, "")
            item.text:SetText(entry.word)
            item.text:Show()
            item.width = menuView.draw.setGlyph(item.glyph, entry.key, glyph) + s * 0.1 + item.text:GetStringWidth()
            total = total + item.width + (index > 1 and s * 0.4 or 0)
        else
            menuView.draw.hideGlyph(item.glyph)
            item.text:Hide()
        end
    end
    local pad = s * 0.3
    local footH = s * 0.5
    local cy = height - footH * 0.5 - s * 0.2
    window.foot.edge = footH * edit.FOOT_EDGE
    menuView.draw.layoutNine(window.foot, window, (width - total) / 2 - pad, cy - footH / 2, total + pad * 2, footH)
    local x = (width - total) / 2
    for index, item in ipairs(window.items) do
        if list[index] then
            menuView.draw.placeGlyph(item.glyph, window, x, cy)
            item.text:ClearAllPoints()
            item.text:SetPoint("LEFT", window, "TOPLEFT", x + item.glyph.width + s * 0.1, -cy)
            x = x + item.width + s * 0.4
        end
    end
end

local function layoutDialog(window, s, width)
    local dialog = edit.dialogFrame
    dialog:SetShown(edit.dialog ~= nil)
    if not edit.dialog then
        return
    end
    local w, h = s * edit.DIALOG_W, s * edit.DIALOG_H
    dialog:SetSize(w, h)
    dialog:ClearAllPoints()
    dialog:SetPoint("TOP", window, "TOPLEFT", width / 2, -s * 0.9)
    menuView.draw.layoutNine(dialog.frame, dialog, 0, 0, w, h)
    dialog.text:SetFont(view.FONT_HELP, s * edit.NAME_FONT, "")
    dialog.text:ClearAllPoints()
    dialog.text:SetPoint("LEFT", dialog, "TOPLEFT", s * 0.5, -s * 0.6)
    local bw, bh = s * edit.BUTTON_W, s * edit.BUTTON_H
    for index, choice in ipairs(dialog.buttons) do
        local cx = w / 2 + (index == 1 and -1 or 1) * (bw / 2 + s * 0.25)
        local cy = s * 1.55
        menuView.draw.layoutThree(choice.art, dialog, cx - bw / 2, cy - bh / 2, bw, bh)
        choice.text:SetFont(view.FONT_HELP, s * edit.FOOT_FONT * 1.1, "")
        choice.text:ClearAllPoints()
        choice.text:SetPoint("CENTER", dialog, "TOPLEFT", cx, -cy)
        local on = index == edit.dialog.choice
        local tone = on and 1 or 0.6
        choice.text:SetTextColor(tone, tone, tone)
        if on then
            dialog.cursor:SetSize(s * 0.62, s * 0.52)
            dialog.cursor:ClearAllPoints()
            dialog.cursor:SetPoint("RIGHT", dialog, "TOPLEFT", cx - bw / 2 + s * 0.1, -cy)
        end
    end
end

local function textWidths(window)
    local total = window.name:GetStringWidth()
    for _, item in ipairs(window.items) do
        total = total + item.text:GetStringWidth()
    end
    return total
end

local function rankedName(name)
    return name .. "  " .. C_Spell.GetSpellSubtext(edit.ranks.list[edit.ranks.index].id)
end

local function layoutWindow()
    local g = view.geo
    local s = g.size
    local window = edit.window
    local width, height = s * edit.WINDOW_W, s * edit.WINDOW_H
    window:SetSize(width, height)
    window:ClearAllPoints()
    window:SetPoint("BOTTOM", view.root, "TOPLEFT", g.middle, s * edit.WINDOW_RISE)
    layoutBand(window.band, window, width, height, s * edit.FADE)
    window.title:SetFont(view.FONT_HELP, s * edit.TITLE_FONT, "")
    window.title:ClearAllPoints()
    window.title:SetPoint("CENTER", window, "TOPLEFT", width / 2, -s * 0.45)
    window.prompt:SetFont(view.FONT_HELP, s * edit.PROMPT_FONT, "")
    window.prompt:SetText(edit.outside and edit.STAGE_PLACE or edit.source and edit.STAGE_TWO or edit.STAGE_ONE)
    window.prompt:ClearAllPoints()
    window.prompt:SetPoint("CENTER", window, "TOPLEFT", width / 2, -s * 1.15)
    local picked = edit.source or edit.outside
    local texture, name = nil, nil
    if edit.outside then
        texture, name = edit.outside.texture, edit.outside.name
    elseif edit.source then
        texture, name = view.draw.texture(edit.source), view.draw.actionName(edit.source)
    end
    window.icon:SetTexture(texture)
    window.icon:SetShown(picked ~= nil)
    window.gloss:SetShown(picked ~= nil)
    window.name:SetShown(picked ~= nil)
    if picked then
        local size = s * edit.ICON
        window.name:SetFont(view.FONT_HELP, s * edit.NAME_FONT, "")
        window.name:SetText(edit.ranks and rankedName(name) or name or "")
        local total = size + s * 0.15 + window.name:GetStringWidth()
        local left = (width - total) / 2
        window.icon:SetSize(size, size)
        window.icon:ClearAllPoints()
        window.icon:SetPoint("LEFT", window, "TOPLEFT", left, -s * 2.05)
        local fit = view.FRAME.fit
        window.gloss:SetSize(size * fit.scale, size * fit.scale)
        window.gloss:ClearAllPoints()
        window.gloss:SetPoint("TOPLEFT", window.icon, "TOPLEFT", size * fit.x, size * fit.y)
        window.name:ClearAllPoints()
        window.name:SetPoint("LEFT", window, "TOPLEFT", left + size + s * 0.15, -s * 2.05)
    end
    layoutFoot(window, s, width, height)
    layoutDialog(window, s, width)
    window.widths = textWidths(window)
end

local function settle(window)
    if textWidths(window) ~= window.widths then
        layoutWindow()
    end
end

local function layoutPrompt(shown)
    local prompt = edit.prompt
    prompt:SetShown(shown)
    if not shown then
        return
    end
    local g = view.geo
    local s = g.size
    local w, h = s * edit.EDIT_W, s * edit.EDIT_H
    prompt:SetSize(w, h)
    prompt:ClearAllPoints()
    prompt:SetPoint("CENTER", view.main, "TOPLEFT", g.middle, -(g.mainTop + s * edit.EDIT_Y))
    local margin = s * edit.BOX_MARGIN
    prompt.box.edge = s * edit.BOX_EDGE
    menuView.draw.layoutNine(prompt.box, prompt, -margin, -margin, w + 2 * margin, h + 2 * margin)
    local glyph = menuView.draw.setGlyph(prompt.glyph, xiv.Pad.EDIT_KEY, s * edit.EDIT_GLYPH)
    menuView.draw.placeGlyph(prompt.glyph, prompt, (w - glyph) / 2, h * 0.3)
    prompt.text:SetFont(menuView.FONT_BODY, s * edit.EDIT_FONT, "")
    prompt.text:ClearAllPoints()
    prompt.text:SetPoint("CENTER", prompt, "TOPLEFT", w / 2, -h * 0.68)
end

local function setStrata(strata)
    if edit.strata == strata then
        return
    end
    edit.strata = strata
    view.root:SetFrameStrata(strata)
    view.tops.L:SetFrameStrata(strata)
    view.tops.R:SetFrameStrata(strata)
end

function edit.refresh()
    if not view.root then
        return
    end
    if edit.active and (not crossbar.enabled or not view.root:IsShown()) then
        edit.stop()
        return
    end
    build()
    menuView.setStyle(xiv.Pad.style())
    setStrata(edit.active and "DIALOG" or "MEDIUM")
    edit.overlay:SetShown(edit.active)
    edit.window:SetShown(edit.active)
    edit.window:SetScript("OnUpdate", edit.active and settle or nil)
    if edit.active then
        layoutWindow()
    end
    layoutPrompt(crossbar.enabled and xiv.setting("xhbEdit") and held() and true or false)
end

crossbar.onChange(edit.refresh)

xiv.on("PLAYER_REGEN_DISABLED", function()
    edit.stop(true)
end)

xiv.onLoad(function()
    local frame = rawget(_G, "GamepadActionBarEditFrame")
    if type(frame) == "table" and type(frame.EnterBindingMode) == "function" then
        hooksecurefunc(frame, "EnterBindingMode", edit.takeGameBind)
        hooksecurefunc(frame, "StartListeningForButtons", edit.deafen)
        hooksecurefunc(frame, "ExitBindingMode", edit.gameBindEnded)
    end
end)
