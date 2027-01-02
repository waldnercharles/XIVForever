local _, xiv = ...

local sides = {}
xiv.GuildSides = sides

sides.GAP = 4
sides.PAD = 16
sides.BOTTOM = 14
sides.BAR = 12
sides.TEXT = { size = 12, head = 14, color = { 1, 1, 1 } }
sides.BUTTON = { width = 104, pad = 28, gap = 8 }
sides.MEMBER = { width = 250, name = 14, level = 34, line = 54, rows = 62, row = 22, gap = 8, note = 44, room = 190 }
sides.LOG = { width = 400, height = 432, y = 42 }
sides.EDIT = { width = 320, y = 42 }
sides.FILTERS = { width = 290, y = 46, row = 26 }

local W, G, F, L, Fo = xiv.Window, xiv.GameWindow, xiv.Field, xiv.CardList, xiv.Forms
local scaled = {}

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
        skin.cross:SetShown(skin.close:IsShown())
    end
end

local function putButtons(skin, arts, width, y)
    local B, widest = sides.BUTTON, sides.BUTTON.width
    for _, art in ipairs(arts) do
        widest = math.max(widest, math.ceil(art.button:GetFontString():GetUnboundedStringWidth()) + B.pad)
    end
    widest = math.min(widest, (width - 2 * sides.PAD - (#arts - 1) * B.gap) / #arts)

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

local function put(part, skin, x, y, width, height)
    part:ClearAllPoints()
    W.put(part, skin.face, x, y, width, height)
end

local function hideBorder(border)
    for _, region in ipairs({ border:GetRegions() }) do
        region:SetAlpha(0)
    end
    border.FrameGlow:SetAlpha(0)
    G.dressJumps(border)
end

local function dressNote(holder, label)
    holder.NineSlice:SetAlpha(0)
    W.font(label, sides.TEXT.size)
    label:ClearAllPoints()
    label:SetPoint("TOPLEFT", holder, "TOPLEFT", Fo.COMMENT.pad, -Fo.COMMENT.pad)
    label:SetPoint("BOTTOMRIGHT", holder, "BOTTOMRIGHT", -Fo.COMMENT.pad, Fo.COMMENT.pad)
    return W.field(holder, "BACKGROUND", "field")
end

local function dressMember(frame, parent)
    local M, T = sides.MEMBER, sides.TEXT
    hideBorder(frame.Border)
    local skin = newBox(frame, {})
    G.dressClose(skin, frame.CloseButton)
    W.font(frame.Name, T.head)
    W.ink(frame.Name, L.CREAM)
    W.font(frame.Level, T.size)
    W.ink(frame.Level, L.FAINT)
    local line = W.line(skin.face, "ARTWORK")
    local rank = Fo.drop(frame.RankDropdown)
    local buttons = { G.dressButton(frame.RemoveButton), G.dressButton(frame.GroupInviteButton) }
    local rows = { { frame.ZoneLabel, frame.ZoneText }, { frame.RankLabel, frame.RankText }, { frame.OnlineLabel, frame.OnlineText } }
    local notes = {
        { label = frame.NoteLabel, holder = frame.NoteBackground, back = dressNote(frame.NoteBackground, frame.NoteBackground.PersonalNoteText) },
        { label = frame.OfficerNoteLabel, holder = frame.OfficerNoteBackground, back = dressNote(frame.OfficerNoteBackground, frame.OfficerNoteBackground.OfficerNoteText) },
    }
    for _, row in ipairs(rows) do
        W.font(row[1], T.size)
        W.ink(row[1], L.FAINT)
        W.font(row[2], T.size)
        W.ink(row[2], L.CREAM)
    end
    for _, note in ipairs(notes) do
        W.font(note.label, T.size)
        W.ink(note.label, L.FAINT)
    end

    local function arrange()
        local room, widest = M.width - 2 * sides.PAD, 0
        put(frame.Name, skin, sides.PAD, M.name, M.room, M.row - 2)
        frame.Level:ClearAllPoints()
        frame.Level:SetPoint("TOPLEFT", skin.face, "TOPLEFT", sides.PAD, -M.level)
        W.layoutLine(line, skin.face, sides.PAD - 6, M.line, room + 12, 1)
        for _, row in ipairs(rows) do
            widest = math.max(widest, math.ceil(row[1]:GetUnboundedStringWidth()))
        end

        local y, x = M.rows, sides.PAD + widest + M.gap
        for _, row in ipairs(rows) do
            row[1]:ClearAllPoints()
            row[1]:SetPoint("LEFT", skin.face, "TOPLEFT", sides.PAD, -(y + M.row / 2))
            row[2]:ClearAllPoints()
            row[2]:SetPoint("LEFT", skin.face, "TOPLEFT", x, -(y + M.row / 2))
            row[2]:SetWidth(M.width - sides.PAD - x)
            row[2]:SetJustifyH("LEFT")
            y = y + M.row
        end
        Fo.putDrop(rank, skin.face, x, M.rows + 1.5 * M.row - Fo.DROP.height / 2, M.width - sides.PAD - x)

        for _, note in ipairs(notes) do
            if note.holder:IsShown() then
                note.label:ClearAllPoints()
                note.label:SetPoint("LEFT", skin.face, "TOPLEFT", sides.PAD, -(y + M.row / 2))
                put(note.holder, skin, sides.PAD, y + M.row, room, M.note)
                W.layoutInset(note.back, note.holder, 0, 0, room, M.note, 1)
                y = y + M.row + M.note
            end
        end
        layoutBox(skin, M.width, putButtons(skin, buttons, M.width, y + sides.BOTTOM), "")
    end
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT", parent, "TOPRIGHT", sides.GAP, 0)
    hooksecurefunc(frame, "DisplayMember", arrange)
end

local function takeButtons(skin, frame)
    local arts = {}
    for _, child in ipairs({ frame:GetChildren() }) do
        if child:IsObjectType("Button") then
            if child.Left then
                arts[#arts + 1] = G.dressButton(child)
            else
                G.dressClose(skin, child)
            end
        end
    end
    return arts
end

local function dressSheet(frame, title)
    local holder = frame.Container
    local scroll = holder.ScrollFrame
    local skin = newBox(frame, G.frameArt(frame))
    local arts = takeButtons(skin, frame)
    holder.NineSlice:SetAlpha(0)
    G.dressScroll(scroll.ScrollBar)
    scaled[#scaled + 1] = frame

    local back = W.field(holder, "BACKGROUND", "field")
    return function(width, height, y)
        local pad = Fo.COMMENT.pad
        local high = height - y - G.BUTTON.h - 2 * sides.BOTTOM
        layoutBox(skin, width, height, title:GetText())
        put(holder, skin, sides.PAD, y, width - 2 * sides.PAD, high)
        W.layoutInset(back, holder, 0, 0, width - 2 * sides.PAD, high, 1)
        scroll:ClearAllPoints()
        scroll:SetPoint("TOPLEFT", holder, "TOPLEFT", pad, -pad)
        scroll:SetPoint("BOTTOMRIGHT", holder, "BOTTOMRIGHT", -2 * sides.BAR, pad)
        scroll.ScrollBar:ClearAllPoints()
        scroll.ScrollBar:SetPoint("TOPLEFT", holder, "TOPRIGHT", -sides.BAR, -pad)
        scroll.ScrollBar:SetPoint("BOTTOMLEFT", holder, "BOTTOMRIGHT", -sides.BAR, pad)
        putButtons(skin, arts, width, height - sides.BOTTOM - G.BUTTON.h)
        return width - 2 * sides.PAD - pad - 2 * sides.BAR
    end
end

local function dressLog(frame)
    local O = sides.LOG
    local layout = dressSheet(frame, CommunitiesGuildLogFrameTitle)
    local page = frame.Container.ScrollFrame.Child.HTMLFrame
    page:SetFontObject("p", G.newFont("XIVForeverGuildLogFont", sides.TEXT.size, L.CREAM))
    page:SetSpacing("p", Fo.COMMENT.leading)
    frame:HookScript("OnShow", function()
        page:SetWidth(layout(O.width, O.height, O.y))
    end)
end

local function dressEdit(frame)
    local E, box = sides.EDIT, frame.Container.ScrollFrame.EditBox
    local layout = dressSheet(frame, frame.Title)
    W.font(box, sides.TEXT.size)
    box:SetTextColor(unpack(F.TEXT.color))
    hooksecurefunc("CommunitiesGuildTextEditFrame_SetType", function()
        box:SetWidth(layout(E.width, frame:GetHeight(), E.y))
    end)
end

local function dressFilters(frame)
    local I = sides.FILTERS
    local skin = newBox(frame, G.frameArt(frame))
    G.dressClose(skin, frame.CloseButton)
    scaled[#scaled + 1] = frame
    for _, check in ipairs(frame.GuildNewsFilterButtons) do
        xiv.park(check.Text, xiv.hiddenParent)
        Fo.check(check)
        Fo.checkLabel(check, check.Text:GetText(), L.CREAM)
    end
    frame:HookScript("OnShow", function()
        local y = I.y
        for _, check in ipairs(frame.GuildNewsFilterButtons) do
            if check:IsShown() then
                check:ClearAllPoints()
                check:SetPoint("TOPLEFT", skin.face, "TOPLEFT", sides.PAD, -y)
                y = y + I.row
            end
        end
        layoutBox(skin, I.width, y + sides.BOTTOM - (I.row - Fo.CHECK.size), GUILD_NEWS_FILTERS)
    end)
end

local function dressDialog(frame, label, hidden)
    local skin, dressed = newBox(frame, hidden), false
    label:SetAlpha(0)
    if frame:GetParent() == UIParent then
        scaled[#scaled + 1] = frame
    end
    frame:HookScript("OnShow", function()
        if not dressed then
            dressed = true
            Fo.dressAll(frame, { [skin.face] = true })
        end
        layoutBox(skin, frame:GetWidth(), frame:GetHeight(), label:GetText())
    end)
end

local function art(frame, kept)
    local found = {}
    for _, region in ipairs({ frame:GetRegions() }) do
        if region:IsObjectType("Texture") and not kept[region] then
            found[#found + 1] = region
        end
    end
    return found
end

function sides.scale(k)
    for _, frame in ipairs(scaled) do
        frame:SetScale(k)
    end
end

function sides.dress(frame)
    local tickets, settings = CommunitiesTicketManagerDialog, CommunitiesSettingsDialog
    dressMember(frame.GuildMemberDetailFrame, frame)
    dressLog(CommunitiesGuildLogFrame)
    dressEdit(CommunitiesGuildTextEditFrame)
    dressFilters(CommunitiesGuildNewsFiltersFrame)
    for _, dialog in ipairs({ frame.RecruitmentDialog, frame.GuildFinderFrame.RequestToJoinFrame, frame.CommunityFinderFrame.RequestToJoinFrame,
        frame.ClubFinderInvitationFrame.RequestToJoinFrame }) do
        dressDialog(dialog, dialog.DialogLabel, { dialog.BG })
    end
    dressDialog(frame.EditStreamDialog, frame.EditStreamDialog.TitleLabel, { frame.EditStreamDialog.BG })
    dressDialog(frame.NotificationSettingsDialog, frame.NotificationSettingsDialog.TitleLabel, { frame.NotificationSettingsDialog.BG })
    dressDialog(settings, settings.DialogLabel, { settings.BG })
    dressDialog(tickets, tickets.DialogLabel, art(tickets, { [tickets.Icon] = true, [tickets.IconRing] = true, [tickets.Separator] = true }))
end
