local _, xiv = ...

local sides = {}
xiv.SocialSides = sides

sides.YES = "XIVForeverSocialYes"
sides.NO = "XIVForeverSocialNo"
sides.STILL = "XIVForeverSocialStill"
sides.CLAIM = "social-dialog"
sides.GAP = 4
sides.PAD = 24
sides.BOTTOM = 16
sides.BUTTON = { width = 132, pad = 32, gap = 12 }
sides.BAR = { right = 17, width = 8 }
sides.ENTRY = { height = 28, pad = 6 }
sides.TEXT = { size = 12, head = 14, leading = 4, color = { 1, 1, 1 }, soft = { 0.8, 0.8, 0.8 } }
sides.IGNORE = { width = 336, height = 340, list = { x = 14, y = 42, width = 296, height = 240 } }
sides.RAID = { width = 380, height = 320, heads = { y = 50, line = 62, right = 300 }, list = { x = 14, y = 66, width = 340, height = 240 }, foot = 44,
    name = 190, size = 13 }
sides.BROADCAST = { width = 340, height = 142, y = 48 }
sides.NOTICE = { width = 340, y = 48 }
sides.INVITE = { width = 380, y = 24 }
sides.ADD = { width = 480, y = 40, icon = { w = 100, h = 72 }, head = 192, gap = 12, info = { x = 46, y = 20, size = 18 } }
sides.WARNING = { x = 6, y = 66, width = 650, height = 424, icon = 84, text = { y = 180, width = 480, height = 170 }, button = 364 }

local W, G, F = xiv.Window, xiv.GameWindow, xiv.Field
local L = xiv.CardList
local yes, no = nil, nil
local answerKeys = {}
local signal = nil

local function newBox(frame, hidden)
    local skin = G.dressPanel(frame, frame, hidden)
    skin.title = W.label(skin.face)
    return skin
end

local function layoutBox(skin, width, height, title)
    G.layoutPanel(skin, width, height)
    W.write(skin.title, skin.face, W.TITLE, title, G.TITLE.x, G.TITLE.y)
    if skin.close then
        G.placeClose(skin)
    end
end

local function putButtons(skin, arts, width, y)
    local B, widest = sides.BUTTON, sides.BUTTON.width
    for _, art in ipairs(arts) do
        widest = math.max(widest, math.ceil(art.button:GetFontString():GetUnboundedStringWidth()) + B.pad)
    end

    local x = (width - #arts * widest - (#arts - 1) * B.gap) / 2
    for _, art in ipairs(arts) do
        G.layoutButton(art, widest)
        G.centerLabel(art)
        art.button:ClearAllPoints()
        art.button:SetPoint("TOPLEFT", skin.face, "TOPLEFT", x, -y)
        x = x + widest + B.gap
    end
    return y + G.BUTTON.h + sides.BOTTOM
end

local function putText(skin, label, size, color, x, y, width)
    W.font(label, size)
    W.ink(label, color)
    label:SetSpacing(sides.TEXT.leading)
    label:SetWidth(width)
    label:ClearAllPoints()
    label:SetPoint("TOPLEFT", skin.face, "TOPLEFT", x, -y)
    return y + label:GetStringHeight()
end

local function dressRows(frame, place, dress, chosen)
    local box, rows = frame.ScrollBox, {}
    local function paint(row)
        W.showBand(rows[row].band, rows[row].lit or chosen(row))
    end

    hooksecurefunc(box, "SetScrollTargetOffset", function()
        for _, row in box:EnumerateFrames() do
            if not rows[row] then
                rows[row] = { band = nil, lit = false }
                dress(row)
            end
            if row:IsObjectType("Button") then
                if not rows[row].band then
                    rows[row].band = W.band(row, xiv.RowList.BAND, W.GOLD_BAND)
                    row:GetHighlightTexture():SetAlpha(0)
                    hooksecurefunc(row, "SetHighlightLocked", paint)
                    G.watchLit(row, rows[row], paint)
                end
                W.layoutBand(rows[row].band, row, 0, 1, place.width, row:GetHeight() - 2)
                paint(row)
            end
        end
    end)
    G.dressScroll(frame.ScrollBar)
end

local function putList(skin, place, height)
    local frame, B = skin.frame, sides.BAR
    frame.ScrollBox:ClearAllPoints()
    W.put(frame.ScrollBox, skin.face, place.x, place.y, place.width, height)
    frame.ScrollBar:ClearAllPoints()
    frame.ScrollBar:SetPoint("TOPLEFT", skin.face, "TOPRIGHT", -B.right, -place.y)
    frame.ScrollBar:SetPoint("BOTTOMLEFT", skin.face, "TOPRIGHT", -B.right, -place.y - height)
end

local function dressIgnored(frame)
    local I, T = sides.IGNORE, sides.TEXT
    local skin = newBox(frame, G.frameArt(frame))
    G.dressClose(skin, frame.CloseButton)
    local buttons = { G.dressButton(frame.BlockButton), G.dressButton(frame.UnblockButton) }

    dressRows(frame, I.list, function(row)
        local label = row.Name or row.Text
        W.font(label, T.size)
        W.ink(label, row.Name and L.CREAM or L.FAINT)
    end, function(row)
        return SelectionBehaviorMixin.IsElementDataIntrusiveSelected(row.elementData)
    end)
    return function()
        layoutBox(skin, I.width, I.height, SOCIAL_UI_IGNORE_LIST_TITLE)
        putList(skin, I.list, I.list.height)
        putButtons(skin, buttons, I.width, I.height - sides.BOTTOM - G.BUTTON.h)
    end
end

local function dressRaid(frame)
    local R, T = sides.RAID, sides.TEXT
    local hidden = G.frameArt(frame)
    hidden[#hidden + 1] = frame.Border
    local skin = newBox(frame, hidden)
    G.dressClose(skin, frame.CloseButton)
    local extend = G.dressButton(frame.ExtendButton)

    local heads = { W.text(skin.face, "LEFT", T.size, L.FAINT), W.text(skin.face, "RIGHT", T.size, L.FAINT) }
    heads[1]:SetPoint("LEFT", skin.face, "TOPLEFT", R.list.x + 5, -R.heads.y)
    heads[1]:SetText(INSTANCE)
    heads[2]:SetPoint("RIGHT", skin.face, "TOPLEFT", R.list.x + R.list.width - 5, -R.heads.y)
    heads[2]:SetText(LOCK_EXPIRE)
    W.layoutLine(W.line(skin.face, "ARTWORK"), skin.face, R.list.x, R.heads.line, R.list.width, 1)

    dressRows(frame, R.list, function(row)
        W.font(row.name, R.size)
        W.ink(row.name, L.CREAM)
        row.name:SetWidth(R.name)
        for _, label in ipairs({ row.difficulty, row.reset, row.extended }) do
            W.font(label, T.size)
            W.ink(label, L.FAINT)
        end
    end, function(row)
        local data = row:GetElementData()
        return frame.selectedIndex == data.index and frame.selectedIsInstance == data.isInstance
    end)

    local function arrange()
        local foot = frame.ExtendButton:IsShown() and R.foot or 0
        layoutBox(skin, R.width, R.height, RAID_INFO)
        putList(skin, R.list, R.list.height - foot)
        putButtons(skin, { extend }, R.width, R.height - sides.BOTTOM - G.BUTTON.h)
    end
    hooksecurefunc(frame, "UpdateButtons", arrange)
    return arrange
end

local function dressBroadcast(frame)
    local B, E, box = sides.BROADCAST, sides.ENTRY, frame.EditBox
    local skin = newBox(frame, { frame.Title, frame.Border })
    for _, region in ipairs({ box:GetRegions() }) do
        if region:IsObjectType("Texture") then
            region:SetAlpha(0)
        end
    end
    local field = F.new(box, E.pad, E.pad, box.PromptText)
    local buttons = { G.dressButton(frame.UpdateButton), G.dressButton(frame.CancelButton) }

    local function arrange()
        layoutBox(skin, B.width, B.height, SOCIAL_UI_BATTLENET_BROADCAST_FRAME_HEADER)
        F.put(field, skin.face, sides.PAD, B.y, B.width - 2 * sides.PAD, E.height)
        putButtons(skin, buttons, B.width, B.height - sides.BOTTOM - G.BUTTON.h)
    end
    hooksecurefunc(frame, "Layout", arrange)
    return arrange
end

local function dressNotice(frame)
    local N, T = sides.NOTICE, sides.TEXT
    local skin = newBox(frame, { frame.Header, frame.Border })
    local function arrange()
        local bottom = putText(skin, frame.Text, T.size, T.color, sides.PAD, N.y, N.width - 2 * sides.PAD)
        layoutBox(skin, N.width, math.ceil(bottom) + sides.PAD, BATTLENET_UNAVAILABLE)
    end
    hooksecurefunc(frame, "Layout", arrange)
    return arrange
end

local function putWay(skin, way, middle, y)
    local A, T = sides.ADD, sides.TEXT
    way.IconHolder:ClearAllPoints()
    way.IconHolder:SetPoint("TOP", skin.face, "TOPLEFT", middle, -y)
    local bottom = putText(skin, way.Title, T.head, L.CREAM, middle - A.head / 2, y + A.icon.h + 4, A.head)
    return putText(skin, way.Description, T.size, T.color, middle - A.head / 2, bottom + 6, A.head)
end

local function newAnswers()
    yes, no = G.newSecure(sides.YES, "click"), G.newSecure(sides.NO, "click")
    G.newSecure(sides.STILL)
    for key, name in pairs({ [GAMEPAD_FACE_BOTTOM] = sides.YES, [GAMEPAD_FACE_RIGHT] = sides.NO, PADDUP = sides.STILL, PADDDOWN = sides.STILL,
        PADDLEFT = sides.STILL, PADDRIGHT = sides.STILL }) do
        for _, variant in ipairs(xiv.Pad.allVariants(key)) do
            answerKeys[variant] = name
        end
    end
end

local function newAnswered(skin)
    skin.prompts = G.newPrompts(skin, skin.face)
    skin.frame:HookScript("OnHide", function()
        xiv.Binds.release(sides.CLAIM)
        signal()
    end)
end

local function answer(skin, accept, cancel)
    local pad = InputUtil.IsGamepadUIEnabled() and not InCombatLockdown()
    skin.prompts.row:SetShown(pad)
    if pad then
        yes:SetAttribute("clickbutton", accept)
        no:SetAttribute("clickbutton", cancel)
        xiv.Binds.claim(sides.CLAIM, answerKeys, false, true, false, true)
        G.showPrompts(skin.prompts, { { keys = { "PAD1" }, text = accept:GetText() }, { keys = { "PAD2" }, text = CANCEL } })
        signal()
    end
end

local function dressAdd(frame)
    local A, E, T = sides.ADD, sides.ENTRY, sides.TEXT
    local info, entry = frame.InfoFrame, frame.EntryFrame
    local options, form = entry.OptionsContainer, entry.EditBoxContainer
    local box, help = form.NameEditBox, AddFriendEntryFrameInfoButton
    local skin = newBox(frame, { frame.Border, entry.TitleContainer })
    G.dressClose(skin, frame.CloseButton)
    newAnswered(skin)
    for _, name in ipairs({ "Left", "Middle", "Right" }) do
        _G[box:GetName() .. name]:SetAlpha(0)
    end
    local field = F.new(box, E.pad, E.pad, AddFriendNameEditBoxFill)
    local okay, answers = { G.dressButton(info.OkayButton) }, { G.dressButton(form.AcceptButton), G.dressButton(form.CancelButton) }

    local function putInfo()
        local ways = info.InfoContainer
        local left = putWay(skin, ways.LeftTextContainer, A.width / 4, A.y)
        local right = putWay(skin, ways.RightTextContainer, A.width * 3 / 4, A.y)
        return putButtons(skin, okay, A.width, math.ceil(math.max(left, right)) + A.gap)
    end

    local function putForm()
        local left = putWay(skin, options.LeftTextContainer, A.width / 4, A.y)
        local right = putWay(skin, options.RightTextContainer, A.width * 3 / 4, A.y)
        W.font(options.OrLabel, T.head)
        options.OrLabel:ClearAllPoints()
        options.OrLabel:SetPoint("CENTER", skin.face, "TOPLEFT", A.width / 2, -(A.y + A.icon.h / 2))
        help:ClearAllPoints()
        help:SetPoint("CENTER", skin.face, "TOPRIGHT", -A.info.x, -A.info.y)
        help:SetSize(A.info.size, A.info.size)

        local y, room = math.ceil(math.max(left, right)) + A.gap, A.width - 2 * sides.PAD
        F.put(field, skin.face, sides.PAD, y, room, E.height)
        y = y + E.height + A.gap
        if form.ErrorMessage:IsShown() then
            y = putText(skin, form.ErrorMessage, T.size, { RED_FONT_COLOR:GetRGB() }, sides.PAD, y, room) + A.gap
        end
        y = putText(skin, form.RequestInfoText, T.size, T.soft, sides.PAD, y, room)
        return putButtons(skin, answers, A.width, math.ceil(y) + A.gap)
    end

    local function arrange()
        local about = info:IsShown()
        layoutBox(skin, A.width, about and putInfo() or putForm(), ADD_NEW_FRIEND)
        answer(skin, about and info.OkayButton or form.AcceptButton, frame.CloseButton)
    end
    hooksecurefunc(frame, "Layout", arrange)
    hooksecurefunc(frame, "SetErrorMessageShown", arrange)
end

local function dressInvite(frame)
    local I, T = sides.INVITE, sides.TEXT
    local skin = newBox(frame, { frame.Border })
    local buttons = { G.dressButton(frame.SendButton), G.dressButton(frame.CancelButton) }
    newAnswered(skin)
    hooksecurefunc(frame, "ShowInviteConfirmation", function()
        local room, y = I.width - 2 * sides.PAD, I.y
        y = putText(skin, frame.InviteText, T.head, T.color, sides.PAD, y, room) + 6
        y = putText(skin, frame.InviteeName, T.head, L.CREAM, sides.PAD, y, room) + 10
        y = putText(skin, frame.InfoText, T.size, T.soft, sides.PAD, y, room)
        G.layoutPanel(skin, I.width, putButtons(skin, buttons, I.width, math.ceil(y) + 16))
        answer(skin, frame.SendButton, frame.CancelButton)
    end)
end

local function dressWarning(warning, face)
    local N, T = sides.WARNING, sides.TEXT
    local text, art = warning.ScrollableWarningText, G.dressButton(warning.ContinueButton)
    warning:ClearAllPoints()
    W.put(warning, face, N.x, N.y, N.width, N.height)
    warning.PlayerIcon:ClearAllPoints()
    warning.PlayerIcon:SetPoint("TOP", warning, "TOP", 0, -N.icon)
    text:ClearAllPoints()
    text:SetPoint("TOP", warning, "TOP", 0, -N.text.y)
    text:SetSize(N.text.width, N.text.height)
    text:GetFontString():SetSpacing(T.leading)
    text:SetFontObject(G.newFont("XIVForeverSocialWarningFont", T.size, T.color))
    G.dressScroll(warning.ScrollBar)
    warning:HookScript("OnShow", function()
        G.layoutButton(art, math.max(sides.BUTTON.width, art.button:GetFontString():GetUnboundedStringWidth() + sides.BUTTON.pad))
        G.centerLabel(art)
        art.button:ClearAllPoints()
        art.button:SetPoint("TOP", warning, "TOP", 0, -N.button)
    end)
end

function sides.scale(k)
    AddFriendFrame:SetScale(k)
    BattleNetInviteFrame:SetScale(k)
end

function sides.asking()
    return AddFriendFrame:IsShown() or BattleNetInviteFrame:IsShown()
end

function sides.dress(frame, face, onAsk)
    signal = onAsk
    local attached = {
        [frame.IgnoreListFrame] = dressIgnored,
        [frame.RaidInfoFrame] = dressRaid,
        [frame.BattleNetBroadcastFrame] = dressBroadcast,
        [frame.BattleNetUnavailableNoticeFrame] = dressNotice,
    }
    for side, dress in pairs(attached) do
        side:HookScript("OnShow", dress(side))
        side:ClearAllPoints()
        side:SetPoint("TOPLEFT", frame, "TOPRIGHT", sides.GAP, 0)
    end
    newAnswers()
    dressAdd(AddFriendFrame)
    dressInvite(BattleNetInviteFrame)
    dressWarning(frame.FriendRequestsList.RealIDWarning, face)
end
