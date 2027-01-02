local _, xiv = ...

local tr = xiv.text

local pages = {}
xiv.GuildPages = pages

pages.HEAD = { x = 6, y = 11, size = 12, line = 21, color = { 216 / 255, 187 / 255, 125 / 255 }, button = { size = 24, right = 2 } }
pages.FOOT = { x = 172, y = 457, width = 642 }
pages.BUTTONS = { y = 468, right = 814, left = 176, width = 124, gap = 6, pad = 32 }
pages.TALK = { text = { x = 182, y = 186, width = 438, height = 236 }, bar = 631, entry = { x = 176, y = 428, width = 460, height = 24 },
    stream = { x = 176, y = 154, width = 180 }, wall = { x = 640, y = 150, height = 302 }, voice = { x = 602, y = 166 }, calendar = { x = 624, y = 166, size = 24 },
    add = { x = 540, y = 166, size = 20, arrow = 8, gap = 4 }, jump = 130 }
pages.SMALL = { text = { x = 14, y = 74, width = 276, height = 284 }, bar = 300, entry = { x = 10, y = 368, width = 302, height = 24 },
    list = { x = 12, y = 40, width = 138 }, stream = { x = 156, y = 40, width = 124 }, voice = { x = 300, y = 52 } }
pages.ABOUT = { x = 172, width = 270, pad = 10, size = 12, motd = { y = 150, text = 180, height = 76 }, info = { y = 262, text = 292, height = 156 } }
pages.NEWS = { x = 460, y = 150, width = 354, rows = { x = 462, y = 178, width = 338, bottom = 450 }, bar = 806, plead = 20, size = 12, filter = 24 }
pages.PLAY = { x = 184, title = 166, notice = 190, size = 12, drop = { width = 220, gap = 20 }, apply = { x = 236, width = 100 }, rows = { 222, 284 } }
pages.CARDS = { x = 184, y = 158, width = 622, height = 300 }
pages.FINDER = { x = 184, y = 186, width = 622, height = 312, foot = 38 }
pages.OPTIONS = { y = 160, size = 12, label = 3, filter = { x = 176, width = 150 }, sort = { x = 338, width = 130 }, roles = { x = 508, step = 40, y = 168 },
    search = { x = 624, width = 190, height = 24 }, waiting = { x = 176, y = 148, width = 300, height = 30 } }
pages.BACKDROP = "communities-widebackground"
pages.INVITED = { x = 184, y = 128, width = 622, height = 350 }

local W, G, F, L, Fo = xiv.Window, xiv.GameWindow, xiv.Field, xiv.CardList, xiv.Forms
local frame, face = nil, nil
local talk, entry, drops = nil, nil, {}
local buttons, foot, view = {}, nil, nil
local newsRows = {}

local function newSheet(parent)
    local sheet = CreateFrame("Frame", nil, parent)
    sheet:SetAllPoints(face)
    return sheet
end

local function newHead(sheet, text, x, y, width)
    local H = pages.HEAD
    local title = W.text(sheet, "LEFT", H.size, H.color)
    title:SetPoint("LEFT", sheet, "TOPLEFT", x + H.x, -(y + H.y))
    title:SetText(text)
    W.layoutLine(W.line(sheet, "ARTWORK"), sheet, x, y + H.line, width, 1)
end

local function hideRegions(part)
    for _, region in ipairs({ part:GetRegions() }) do
        region:SetAlpha(0)
    end
end

local function seat(part, x, y, width, height)
    part:ClearAllPoints()
    part:SetPoint("TOPLEFT", face, "TOPLEFT", x, -y)
    part:SetSize(width, height)
end

local function seatBar(bar, x, top, bottom)
    bar:ClearAllPoints()
    bar:SetPoint("TOPLEFT", face, "TOPLEFT", x, -top)
    bar:SetPoint("BOTTOMLEFT", face, "TOPLEFT", x, -bottom)
end

local function dressAdd(button)
    local A, part = pages.TALK.add, xiv.MenuView.PARTS.drop
    W.font(button.Label, pages.HEAD.size)
    W.ink(button.Label, L.CREAM)
    xiv.park(button.Arrow, xiv.hiddenParent)
    G.quiet(button)
    local arrow = xiv.MenuView.draw.image(button, "OVERLAY", part, part.arrow)
    arrow:SetSize(A.arrow, A.arrow)
    arrow:SetPoint("CENTER")
end

local function dressTalk()
    local T, chat, box = pages.TALK, frame.Chat, frame.ChatEditBox
    chat.InsetFrame:SetAlpha(0)
    G.dressScroll(chat.ScrollBar)
    for _, key in ipairs({ "Left", "Mid", "Right" }) do
        box[key]:SetAlpha(0)
    end
    entry = F.new(box, Fo.ENTRY.pad, Fo.ENTRY.pad)
    drops.stream, drops.list = Fo.drop(frame.StreamDropdown), Fo.drop(frame.CommunitiesListDropdown)
    dressAdd(frame.AddToChatButton)
    G.layoutButton(G.dressButton(JumpToUnreadButton), T.jump)

    talk = newSheet(frame.InviteButton:GetParent())
    W.wall(talk, "ARTWORK", T.wall.x, T.wall.y, T.wall.height)
end

local function layoutTalk(small)
    local T = small and pages.SMALL or pages.TALK
    local text, chat, bar, voice = T.text, frame.Chat, frame.Chat.ScrollBar, frame.VoiceChatHeadset
    seat(chat, text.x, text.y, text.width, text.height)
    seatBar(bar, T.bar, text.y, text.y + text.height)
    F.put(entry, face, T.entry.x, T.entry.y, T.entry.width, T.entry.height)
    Fo.putDrop(drops.stream, face, T.stream.x, T.stream.y, T.stream.width)
    voice:ClearAllPoints()
    voice:SetPoint("RIGHT", face, "TOPLEFT", T.voice.x + voice.Button:GetWidth() / 2, -T.voice.y)
    if small then
        Fo.putDrop(drops.list, face, T.list.x, T.list.y, T.list.width)
        return
    end

    local C, A, add = T.calendar, T.add, frame.AddToChatButton
    frame.CommunitiesCalendarButton:SetSize(C.size, C.size)
    frame.CommunitiesCalendarButton:ClearAllPoints()
    frame.CommunitiesCalendarButton:SetPoint("CENTER", face, "TOPLEFT", C.x, -C.y)
    add:SetSize(A.size, A.size)
    add:ClearAllPoints()
    add:SetPoint("CENTER", face, "TOPLEFT", A.x, -A.y)
    add.Label:ClearAllPoints()
    add.Label:SetPoint("RIGHT", add, "LEFT", -A.gap, 0)
end

local function dressEdit(button, sheet, y)
    local H, A = pages.HEAD, pages.ABOUT
    xiv.park(button:GetFontString(), xiv.hiddenParent)
    G.lightRound(button, W.finder(button, "ARTWORK", "pencil"))
    button:SetSize(H.button.size, H.button.size)
    button:ClearAllPoints()
    button:SetPoint("RIGHT", sheet, "TOPLEFT", A.x + A.width - H.button.right, -(y + H.y - 1))
end

local function placeMessage()
    local A, scroll = pages.ABOUT, frame.GuildDetailsFrame.Info.MOTDScrollFrame
    seat(scroll, A.x + A.pad, A.motd.text, A.width - 2 * A.pad, A.motd.height)
end

local function dressAbout(info, sheet)
    local A = pages.ABOUT
    local width, font = A.width - 2 * A.pad, G.newFont("XIVForeverGuildTextFont", A.size, L.CREAM)
    hideRegions(info)
    for _, challenge in ipairs(info.Challenges) do
        challenge:SetAlpha(0)
        challenge:EnableMouse(false)
    end
    newHead(sheet, tr("Message of the Day"), A.x, A.motd.y, A.width)
    newHead(sheet, GUILD_INFORMATION, A.x, A.info.y, A.width)
    dressEdit(info.EditMOTDButton, sheet, A.motd.y)
    dressEdit(info.EditDetailsButton, sheet, A.info.y)

    local message, scroll, details = info.MOTDScrollFrame.MOTD, info.DetailsFrame, info.DetailsFrame:GetScrollChild().Details
    message:SetFontObject("p", font)
    message:SetSpacing("p", Fo.COMMENT.leading)
    message:SetWidth(width)
    details:SetFontObject(font)
    details:SetWidth(width)
    details:SetSpacing(Fo.COMMENT.leading)
    G.dressScroll(info.MOTDScrollFrame.ScrollBar)
    G.dressScroll(scroll.ScrollBar)
    placeMessage()
    seat(scroll, A.x + A.pad, A.info.text, width, A.info.height)
    hooksecurefunc("CommunitiesGuildInfoFrame_UpdateChallenges", placeMessage)
end

local function dressNewsRow(row)
    local art = { band = W.band(row, xiv.RowList.BAND, W.GOLD_BAND), lit = false }
    W.font(row.text, pages.NEWS.size)
    W.font(row.dash, pages.NEWS.size)
    row.header:SetAlpha(0)
    row:GetHighlightTexture():SetAlpha(0)
    W.layoutBand(art.band, row, 0, 0, pages.NEWS.rows.width, row:GetHeight())
    W.showBand(art.band, false)
    G.watchLit(row, art, function()
        W.showBand(art.band, art.lit)
    end)
    newsRows[row] = art
end

local function paintNews(box)
    for _, row in box:EnumerateFrames() do
        if not newsRows[row] then
            dressNewsRow(row)
        end
        W.ink(row.text, row.header:IsShown() and L.FAINT or L.CREAM)
    end
end

local function placeNews(news)
    local N, plead = pages.NEWS, news.GMImpeachButton
    local top = plead:IsShown() and N.rows.y + N.plead or N.rows.y
    seat(news.ScrollBox, N.rows.x, top, N.rows.width, N.rows.bottom - top)
    seatBar(news.ScrollBar, N.bar, top, N.rows.bottom)
    plead:ClearAllPoints()
    plead:SetPoint("TOPLEFT", face, "TOPLEFT", N.rows.x, -N.rows.y)
end

local function dressNews(news, sheet)
    local N, H, filter = pages.NEWS, pages.HEAD, news.SetFiltersButton
    for _, region in ipairs({ news:GetRegions() }) do
        if region ~= news.NoNews then
            region:SetAlpha(0)
        end
    end
    newHead(sheet, GUILD_NEWS, N.x, N.y, N.width)
    xiv.park(filter:GetFontString(), xiv.hiddenParent)
    G.lightRound(filter, W.social(filter, "ARTWORK", "filter"))
    filter:SetSize(N.filter, N.filter)
    filter:ClearAllPoints()
    filter:SetPoint("RIGHT", sheet, "TOPLEFT", N.x + N.width - H.button.right, -(N.y + H.y - 1))

    W.font(news.NoNews, N.size)
    W.ink(news.NoNews, L.FAINT)
    W.font(news.GMImpeachButton.Text, N.size)
    news.GMImpeachButton.LockTexture:SetAlpha(0)
    news.ScrollBar.Background:SetAlpha(0)
    G.dressScroll(news.ScrollBar)
    hooksecurefunc(news.ScrollBox, "SetScrollTargetOffset", paintNews)
    hooksecurefunc("CommunitiesGuildNews_Update", placeNews)
    placeNews(news)
end

local function dressDetails(details)
    hideRegions(details)
    local sheet = newSheet(details)
    dressAbout(details.Info, sheet)
    dressNews(details.News, sheet)
end

local function dressPlay(play)
    local P = pages.PLAY
    for label, place in pairs({ [play.Title] = { P.title, pages.HEAD.color }, [play.NotGuildMasterNotice] = { P.notice, L.FAINT } }) do
        W.font(label, P.size)
        W.ink(label, place[2])
        label:ClearAllPoints()
        label:SetPoint("TOPLEFT", face, "TOPLEFT", P.x, -place[1])
    end
    for index, row in ipairs({ { play.LocaleLabel, play.LocaleDropdown, play.LocaleApplyButton }, { play.DatacenterLabel, play.DatacenterDropdown, play.DatacenterApplyButton } }) do
        local y, art = P.rows[index], G.dressButton(row[3])
        W.font(row[1], P.size)
        W.ink(row[1], L.CREAM)
        row[1]:ClearAllPoints()
        row[1]:SetPoint("TOPLEFT", face, "TOPLEFT", P.x, -y)
        Fo.putDrop(Fo.drop(row[2]), face, P.x, y + P.drop.gap, P.drop.width)
        G.layoutButton(art, P.apply.width)
        row[3]:ClearAllPoints()
        row[3]:SetPoint("LEFT", row[2], "RIGHT", P.apply.x - P.drop.width, 0)
    end
end

local function hideBackdrop(page)
    for _, region in ipairs({ page:GetRegions() }) do
        if region:IsObjectType("Texture") and region:GetAtlas() == pages.BACKDROP then
            region:SetAlpha(0)
        end
    end
end

local function dressLater(page, place, kept)
    local done = false
    hideBackdrop(page)
    page:HookScript("OnShow", function()
        seat(page, place.x, place.y, place.width, place.height)
        if not done then
            done = true
            Fo.dressAll(page, kept)
        end
    end)
end

local function dressFinder(page)
    local X, O, options, drops = pages.FINDER, pages.OPTIONS, page.OptionsList, {}
    for name, place in pairs({ ClubFilterDropdown = O.filter, ClubSizeDropdown = O.sort, SortByDropdown = O.sort }) do
        local button = options[name]
        drops[Fo.drop(button)] = place
        W.font(button.Label, O.size)
        W.ink(button.Label, L.FAINT)
        button.Label:ClearAllPoints()
        button.Label:SetPoint("BOTTOMLEFT", button, "TOPLEFT", O.label, O.label)
    end
    local roles = { options.TankRoleFrame, options.HealerRoleFrame, options.DpsRoleFrame }
    for _, role in ipairs(roles) do
        Fo.check(role.Checkbox)
    end
    local field, search, waiting = F.search(options.SearchBox), G.dressButton(options.Search), options.PendingTextFrame
    W.font(waiting.Text, pages.HEAD.size)
    W.ink(waiting.Text, pages.HEAD.color)

    hooksecurefunc(options, "SetOptionsState", function()
        for drop, place in pairs(drops) do
            Fo.putDrop(drop, face, place.x, O.y, place.width)
        end
        for index, role in ipairs(roles) do
            role:ClearAllPoints()
            role:SetPoint("CENTER", face, "TOPLEFT", O.roles.x + (index - 1) * O.roles.step, -O.roles.y)
        end
        F.put(field, face, O.search.x, O.y, O.search.width, O.search.height)
        G.layoutButton(search, pages.BUTTONS.width)
        G.centerLabel(search)
        search.button:ClearAllPoints()
        search.button:SetPoint("TOPLEFT", face, "TOPLEFT", pages.BUTTONS.left, -pages.BUTTONS.y)
        seat(waiting, O.waiting.x, O.waiting.y, O.waiting.width, O.waiting.height)
    end)
    for _, cards in ipairs({ page.CommunityCards, page.PendingCommunityCards }) do
        cards:ClearAllPoints()
        cards:SetPoint("TOPLEFT")
        cards:SetPoint("BOTTOMRIGHT", 0, X.foot)
    end
    dressLater(page, X, { [options] = true, [page.ClubFinderSearchTab] = true, [page.ClubFinderPendingTab] = true, [page.RequestToJoinFrame] = true })
end

local function dressButtons()
    local control = frame.CommunitiesControlFrame
    for _, button in ipairs({ control.GuildControlButton, control.CommunitiesSettingsButton, control.GuildRecruitmentButton, frame.InviteButton }) do
        buttons[#buttons + 1] = G.dressButton(button)
    end
    view = G.dressButton(frame.GuildLogButton)
end

local function placeButton(art, corner, x)
    local B, button = pages.BUTTONS, art.button
    local width = math.max(B.width, math.ceil(button:GetFontString():GetUnboundedStringWidth()) + B.pad)
    G.layoutButton(art, width)
    G.centerLabel(art)
    button:ClearAllPoints()
    button:SetPoint(corner, face, "TOPLEFT", x, -B.y)
    return width
end

function pages.placeButtons()
    local B = pages.BUTTONS
    local x = B.right
    for _, art in ipairs(buttons) do
        if art.button:IsShown() and art.button:GetParent():IsShown() then
            x = x - placeButton(art, "TOPRIGHT", x) - B.gap
        end
    end
    placeButton(view, "TOPLEFT", B.left)
end

function pages.arrange(mode)
    local M = COMMUNITIES_FRAME_DISPLAY_MODES
    if mode == M.ROSTER then
        frame.InviteButton:Show()
    end
    talk:SetShown(mode == M.CHAT)
    foot:SetShown(mode == M.CHAT or mode == M.ROSTER or mode == M.GUILD_INFO or frame:IsShowingApplicantList())
    layoutTalk(mode == M.MINIMIZED)
    pages.placeButtons()
end

function pages.dress(guild, surface)
    local X = pages.FOOT
    frame, face = guild, surface
    dressTalk()
    dressDetails(frame.GuildDetailsFrame)
    dressPlay(frame.GuildPreferredPlaySettingsFrame)
    dressLater(frame.GuildBenefitsFrame, pages.CARDS)
    dressLater(frame.ApplicantList, pages.CARDS)
    dressFinder(frame.GuildFinderFrame)
    dressFinder(frame.CommunityFinderFrame)
    dressLater(frame.InvitationFrame, pages.INVITED)
    dressLater(frame.TicketFrame, pages.INVITED)
    dressLater(frame.ClubFinderInvitationFrame, pages.INVITED, { [frame.ClubFinderInvitationFrame.RequestToJoinFrame] = true })
    dressButtons()
    foot = CreateFrame("Frame", nil, face)
    foot:SetAllPoints(face)
    W.layoutLine(W.line(foot, "ARTWORK"), foot, X.x, X.y, X.width, 1)
    hooksecurefunc(frame.CommunitiesControlFrame, "Update", pages.placeButtons)
end
