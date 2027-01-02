local _, xiv = ...

local tr = xiv.text

local listing = {}
xiv.GroupListing = listing

listing.VIEW = { x = 18, y = 138, width = 356, rows = 13, row = 24 }
listing.HEADS = { y = 124, line = 132 }
listing.WALL = { x = 398, y = 122, height = 362 }
listing.SIDE = { x = 412, width = 232, line = { x = 408, width = 240 } }
listing.PARTS = { role = 124, style = 232, comment = 302, voice = 422 }
listing.GAP = { line = 8, body = 18 }
listing.ROLE = { size = 40, pitch = 60, name = 44, text = 12, off = 0.3, dim = 0.55 }
listing.GROUP = { width = 120, drop = 32 }
listing.COMMENT = { height = 92 }
listing.LEVELS = { x = 24, y = 462 }
listing.EMPTY = { y = 230, size = 14, width = 320 }
listing.LOCKED = { x = 24, y = 142, size = 13, leading = 4, width = 350 }
listing.FOOT = { y = 503, gold = 499, post = { x = 14, width = 170 }, back = { x = 190, width = 130 } }
listing.CHECK = { x = 26, inset = 20, alone = 6 }
listing.NAME = { gap = 8, size = 13, right = 268 }
listing.LEVEL = { x = 348, size = 12, warning = 14 }
listing.FOLD = { x = 4, size = 16 }
listing.BAND = { x = 0, y = 0, width = 2, height = 1 }
listing.PARTIAL = 0.45
listing.HIDDEN = { "RolesSection", "DividerFrame", "Inset" }

local W, G, L, T, F = xiv.Window, xiv.GameWindow, xiv.CardList, xiv.GroupTiles, xiv.Forms
local content, sheet = nil, nil
local view = nil
local scale = 1
local rows = {}
local tiles, name = {}, nil
local roles = {}
local empty, styleHint, roleHint, comment, post, back = nil, nil, nil, nil, nil, nil
local drops = {}

local function active()
    return C_LFGList.HasActiveEntryInfo()
end

local function locked()
    return content.LockedView:IsShown()
end

local function paintTiles()
    local count, chosen = 0, content:GetCategorySelection()
    for index, button in ipairs(content.CategoryView.CategoryButtons) do
        if button:IsShown() then
            button:SetEnabled(not active() and not locked())
            T.paint(tiles[button], button.categoryID, button.categoryID == chosen)
            count = index
        end
    end
    T.write(name, count, 640, chosen or 0, chosen and T.categoryName(chosen) or "", chosen and active() and tr("Listed") or "")
end

local function emptyText()
    if locked() then
        return ""
    elseif not content:GetCategorySelection() then
        return tr("Choose a category.")
    end
    return content.ActivityView.ScrollBox:IsShown() and "" or tr("Describe your group in the comment.")
end

local function refresh()
    paintTiles()
    empty:SetText(emptyText())
end

local function dressTiles()
    for index, button in ipairs(content.CategoryView.CategoryButtons) do
        if not tiles[button] then
            for _, region in ipairs({ button:GetRegions() }) do
                xiv.park(region, xiv.hiddenParent)
            end
            button:SetParent(sheet)
            tiles[button] = T.dress(button, name)
            local function seat()
                T.seat(tiles[button], sheet, index)
            end
            hooksecurefunc(button, "Layout", seat)
            seat()
        end
    end
end

local function lightRow(row)
    W.showBand(row.band, row.lit)
end

local function seatCheck(row, x)
    local check, V = row.card.CheckButton, listing.VIEW
    check:SetScale(1 / scale)
    check:ClearAllPoints()
    check:SetPoint("LEFT", row.face, "TOPLEFT", x, -V.row / 2)
    row.name:SetPoint("LEFT", row.face, "TOPLEFT", x + F.CHECK.size + listing.NAME.gap, -V.row / 2)

    local button = row.card.NameButton
    button:ClearAllPoints()
    button:SetPoint("TOPLEFT", row.face, "TOPLEFT", (x + F.CHECK.size) / scale, 0)
    button:SetPoint("BOTTOMRIGHT", row.face, "BOTTOMRIGHT", 0, 0)
end

local function newRow(card)
    local N, V, B, E = listing.NAME, listing.VIEW, listing.BAND, listing.LEVEL
    local face = CreateFrame("Frame", nil, card)
    face:SetAllPoints(card)
    face:SetScale(1 / scale)
    local row = { card = card, face = face, lit = false, band = W.band(face, xiv.RowList.BAND, W.GOLD_BAND), fold = nil,
        name = W.text(face, "LEFT", N.size, L.CREAM), level = W.text(face, "RIGHT", E.size, L.FAINT) }
    W.layoutBand(row.band, face, B.x, B.y, V.width - B.width, V.row - B.height)
    row.name:SetPoint("RIGHT", face, "TOPLEFT", N.right, -V.row / 2)
    row.level:SetPoint("RIGHT", face, "TOPLEFT", E.x, -V.row / 2)
    card.NameButton.Name:SetAlpha(0)
    card.Level:SetAlpha(0)
    F.check(card.CheckButton)

    local fold, warning = card.ExpandOrCollapseButton, card.InstanceLockWarningIcon
    fold:SetScale(1 / scale)
    fold:SetSize(listing.FOLD.size, listing.FOLD.size)
    fold:ClearAllPoints()
    fold:SetPoint("LEFT", face, "TOPLEFT", listing.FOLD.x, -V.row / 2)
    row.fold = W.social(fold, "ARTWORK", "fold")
    row.fold:SetAllPoints(fold)
    warning:SetScale(1 / scale)
    warning:SetSize(E.warning, E.warning)
    warning:ClearAllPoints()
    warning:SetPoint("RIGHT", row.level, "LEFT", -6, 0)

    for _, button in ipairs({ card.CheckButton, card.NameButton }) do
        button:HookScript("OnEnter", function()
            row.lit = true
            lightRow(row)
        end)
        button:HookScript("OnLeave", function()
            row.lit = false
            lightRow(row)
        end)
    end
    G.keepFromCursor(card.NameButton)
    lightRow(row)
    return row
end

local function rowOf(card)
    rows[card] = rows[card] or newRow(card)
    return rows[card]
end

local function paintMark(card, alpha)
    for _, mark in pairs({ on = card.CheckButton:GetCheckedTexture(), off = card.CheckButton:GetDisabledCheckedTexture() }) do
        F.mark(mark, alpha)
    end
end

local function paintActivity(card, data)
    local row, level, C = rowOf(card), UnitLevel("player"), listing.CHECK
    local color = L.CREAM
    if data.minLevel > level then
        color = xiv.ActivityFilter.HARD
    elseif data.maxLevel > 0 and data.maxLevel < level then
        color = L.OFF
    end
    row.name:SetText(data.name)
    W.ink(row.name, color)
    row.level:SetText(xiv.GroupRow.levels(data.minLevel, data.maxLevel))
    paintMark(card, 1)
    seatCheck(row, card:GetElementData().parent.data and C.x + C.inset or C.alone)
end

local function paintGroup(card, data, shut)
    local row, C = rowOf(card), listing.CHECK
    row.name:SetText(data.name)
    W.ink(row.name, L.CREAM)
    row.level:SetText("")
    paintMark(card, content:AreAllActivitiesForActivityGroupSelected(data.activityGroupID) and 1 or listing.PARTIAL)
    card.ExpandOrCollapseButton:GetNormalTexture():SetAlpha(0)
    card.ExpandOrCollapseButton:GetHighlightTexture():SetAlpha(0)
    row.fold:SetRotation(shut and L.FOLD.shut or 0)
    seatCheck(row, C.x)
end

local function seatBox()
    local V, box = listing.VIEW, view.ScrollBox
    box:ClearAllPoints()
    box:SetPoint("TOPLEFT", sheet, "TOPLEFT", V.x / scale, -V.y / scale)
    box:SetPoint("BOTTOMRIGHT", sheet, "TOPLEFT", (V.x + V.width) / scale, -(V.y + V.rows * V.row) / scale)
end

local function dressBox()
    local box, seating = view.ScrollBox, false
    scale = listing.VIEW.row / view.ListingSpacingY
    box:SetScale(scale)
    seatBox()
    L.dressBar(view.ScrollBar, sheet, listing.VIEW)
    hooksecurefunc(box, "SetPoint", function()
        if not seating then
            seating = true
            seatBox()
            seating = false
        end
    end)
    hooksecurefunc("LFGListingActivityView_InitActivityButton", paintActivity)
    hooksecurefunc("LFGListingActivityView_InitActivityGroupButton", paintGroup)
end

local function newSection(parent, y, text)
    local S, H = listing.SIDE, L.HEADS
    local title = W.text(parent, "LEFT", H.size, L.FAINT)
    title:SetPoint("LEFT", parent, "TOPLEFT", S.x, -y)
    title:SetText(text)
    W.layoutLine(W.line(parent, "ARTWORK"), parent, S.line.x, y + listing.GAP.line, S.line.width, 1)
end

local function paintRole(role)
    local R, on, usable = listing.ROLE, role.check:GetChecked(), role.check:IsEnabled()
    role.art:SetAlpha(on and 1 or R.off)
    role.art:SetDesaturated(not on)
    W.ink(role.label, on and L.CREAM or L.FAINT)
    role.button:SetAlpha(usable and 1 or R.dim)
end

function listing.newRole(button, check, art, text)
    local R = listing.ROLE
    local role = { button = button, check = check, art = nil, label = nil }
    G.quiet(button)
    for _, region in ipairs({ button:GetRegions() }) do
        region:SetAlpha(0)
    end
    role.art = W.finder(button, "ARTWORK", art)
    role.art:SetAllPoints(button)
    role.label = W.text(button, "CENTER", R.text, L.FAINT)
    role.label:SetPoint("TOP", button, "TOP", 0, -R.name)
    role.label:SetWidth(R.pitch)
    role.label:SetWordWrap(true)
    role.label:SetText(text)
    button:SetSize(R.size, R.size)
    button:SetHitRectInsets(0, 0, 0, -R.text)

    role.check:SetAlpha(0)
    role.check:EnableMouse(false)
    G.keepFromCursor(role.check)
    hooksecurefunc(role.check, "SetChecked", function()
        paintRole(role)
    end)
    role.check:HookScript("OnClick", function()
        paintRole(role)
    end)
    G.watchEnabled(role.check, function()
        paintRole(role)
    end)
    button:HookScript("OnEnter", function()
        role.art:SetVertexColor(1.2, 1.2, 1.2)
    end)
    button:HookScript("OnLeave", function()
        role.art:SetVertexColor(1, 1, 1)
    end)
    paintRole(role)
    return role
end

local function dressRole(button, index, art, text)
    local R, S = listing.ROLE, listing.SIDE
    roles[index] = listing.newRole(button, button.CheckButton, art, text)
    W.put(button, sheet, S.x + (index - 1) * R.pitch, listing.PARTS.role + listing.GAP.body, R.size, R.size)
end

local function newHint(button, text)
    local hint = W.text(button, "LEFT", F.DROP.size, L.CREAM)
    hint:SetPoint("LEFT", button, "LEFT", F.DROP.text, 0)
    hint:SetText(text)
    return hint
end

local function dressRoles()
    local solo, group, P = content.SoloRoleButtons, content.GroupRoleButtons, listing.GROUP
    dressRole(solo.Tank, 1, "tank", TANK)
    dressRole(solo.Healer, 2, "healer", HEALER)
    dressRole(solo.DPS, 3, "damage", DAMAGER)
    dressRole(content.NewPlayerFriendlyButton, 4, "sprout", tr("New Players"))

    xiv.park(group.RoleIcon, xiv.hiddenParent)
    local poll, y = G.dressButton(group.RolePollButton), listing.PARTS.role + listing.GAP.body
    drops.role = F.drop(group.RoleDropdown)
    roleHint = newHint(group.RoleDropdown, NONE)
    W.put(group.RolePollButton, sheet, listing.SIDE.x, y + P.drop, P.width, G.BUTTON.h)
    G.layoutButton(poll, P.width)
end

local function seatControls()
    local S, P, body = listing.SIDE, listing.PARTS, listing.GAP.body
    F.putDrop(drops.role, sheet, S.x, P.role + body, listing.GROUP.width)
    F.putDrop(drops.style, sheet, S.x, P.style + body, S.width)
    F.putDrop(drops.voice, sheet, S.x, P.voice + body, S.width)
    roleHint:SetShown(UnitGroupRolesAssigned("player") == "NONE")
    F.putComment(comment, S.x, P.comment + body, S.width, listing.COMMENT.height)
end

local function paintStyle()
    local unset = view.generalPlaystyle == nil
    view.PlayStyleDropdown.Text:SetShown(not unset)
    styleHint:SetShown(unset)
end

local function dressControls()
    local K, levels = listing.LEVELS, view.LevelRangesCheckbox
    drops.style, drops.voice = F.drop(view.PlayStyleDropdown), F.drop(view.VoiceChatDropdown)
    styleHint = newHint(view.PlayStyleDropdown, GROUP_FINDER_PLAYSTYLE_REQUIRED)
    hooksecurefunc(content, "UpdatePostButtonEnableState", paintStyle)
    paintStyle()
    comment = F.comment(view.Comment, view)
    F.check(levels.Checkbox)
    levels.Text:SetAlpha(0)
    levels.Checkbox:ClearAllPoints()
    levels.Checkbox:SetPoint("LEFT", sheet, "TOPLEFT", K.x, -K.y)
    F.checkLabel(levels.Checkbox, LFG_LIST_IGNORE_SUGGESTED_LEVEL, L.CREAM)
    for _, key in ipairs({ "BarTop", "BarMiddle", "VoiceChatLabel" }) do
        xiv.park(view[key], xiv.hiddenParent)
    end
end

local function dressFoot()
    local P = listing.FOOT
    post, back = G.dressButton(content.PostButton, true), G.dressButton(content.BackButton)
    G.layoutButton(post, P.post.width)
    G.layoutButton(back, P.back.width)
    for art, place in pairs({ [post] = { P.post.x, P.gold }, [back] = { P.back.x, P.y } }) do
        art.button:ClearAllPoints()
        art.button:SetPoint("TOPLEFT", sheet, "TOPLEFT", place[1], -place[2])
    end
end

local function paintLocked()
    local K, page = listing.LOCKED, content.LockedView
    for frame in page.framePool:EnumerateActive() do
        W.font(frame.Text, K.size)
        W.ink(frame.Text, L.CREAM)
        frame:SetSize(frame.Text:GetStringWidth(), frame.Text:GetStringHeight() + K.leading)
    end
end

local function dressLocked()
    local K, page = listing.LOCKED, content.LockedView
    page:ClearAllPoints()
    page:SetPoint("TOPLEFT", sheet, "TOPLEFT", K.x, -K.y)
    page:SetSize(K.width, 320)
    page.ErrorText:ClearAllPoints()
    page.ErrorText:SetPoint("TOPLEFT")
    for label, color in pairs({ [page.ErrorText] = L.CREAM, [page.ActivityText] = L.FAINT }) do
        W.font(label, K.size)
        W.ink(label, color)
        label:SetWidth(K.width)
    end
    hooksecurefunc("LFGListingLockedView_RefreshContent", paintLocked)
    paintLocked()
end

function listing.button()
    local chosen = content:GetCategorySelection()
    for _, button in ipairs(content.CategoryView.CategoryButtons) do
        if button:IsShown() and button:IsEnabled() and (not chosen or button.categoryID == chosen) then
            return button
        end
    end
    return post.button
end

function listing.dress(page, own)
    content, sheet, view = page, own, page.ActivityView
    for _, key in ipairs(listing.HIDDEN) do
        xiv.park(content[key], xiv.hiddenParent)
    end
    for _, frame in ipairs({ content.CategoryView, view }) do
        frame:ClearAllPoints()
        frame:SetAllPoints(sheet)
    end
    content.CategoryView:EnableMouse(false)

    local V, H, P, E = listing.VIEW, listing.HEADS, listing.PARTS, listing.EMPTY
    name = T.newName(sheet)
    local title = W.text(sheet, "LEFT", L.HEADS.size, L.FAINT)
    title:SetPoint("LEFT", sheet, "TOPLEFT", V.x + 6, -H.y)
    title:SetText(tr("Activity"))
    W.layoutLine(W.line(sheet, "ARTWORK"), sheet, V.x - 5, H.line, V.width + 20, 1)
    W.wall(sheet, "ARTWORK", listing.WALL.x, listing.WALL.y, listing.WALL.height)
    newSection(sheet, P.role, ROLE)
    newSection(view, P.style, tr("Play Style"))
    newSection(view, P.comment, COMMENT)
    newSection(view, P.voice, VOICE_CHAT)
    empty = W.text(sheet, "CENTER", E.size, L.FAINT)
    empty:SetWidth(E.width)
    empty:SetWordWrap(true)
    empty:SetPoint("CENTER", sheet, "TOPLEFT", V.x + V.width / 2, -E.y)

    dressTiles()
    dressBox()
    dressRoles()
    dressControls()
    dressFoot()
    dressLocked()
    seatControls()
    hooksecurefunc("LFGListingCategorySelection_UpdateCategoryButtons", function()
        dressTiles()
        refresh()
    end)
    hooksecurefunc(content, "UpdateFrameView", refresh)
    hooksecurefunc("LFGListingRoleDropdown_SetupDropdown", seatControls)
    view:HookScript("OnShow", function()
        seatControls()
        refresh()
    end)
    content:HookScript("OnShow", refresh)
    refresh()
end
