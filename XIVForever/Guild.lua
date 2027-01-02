local _, xiv = ...

local tr = xiv.text

local guild = {}
xiv.Guild = guild

guild.ADDON = "Blizzard_Communities"
guild.PREFIX = "guild"
guild.BIG = { width = 838, height = 512 }
guild.SMALL = { width = 322, height = 406 }
guild.RULE = { x = 12, y = 109, width = 814 }
guild.WALL = { x = 160, y = 118, height = 380 }
guild.CREST = { x = 50, y = 74, size = 62, emblem = 50, avatar = 50, ring = 62 }
guild.FACTION = { x = 92, y = 54, size = 14, color = { 160 / 255, 160 / 255, 160 / 255 } }
guild.NAME = { x = 92, y = 82, size = 24, plain = 18, width = 400, color = { 216 / 255, 187 / 255, 125 / 255 } }
guild.ONLINE = { x = 818, y = 54, size = 14, color = { 204 / 255, 204 / 255, 204 / 255 } }
guild.MESSAGE = { x = 818, y = 83, gap = 24, size = 12 }
guild.TABS = { left = 200, right = 790, overlap = 6, top = 120, shoulder = { 184, 806, y = 133 } }
guild.TURN = { x = 45, y = 20, size = 22 }
guild.TIP = 26
guild.NOBODY = "Interface\\Icons\\achievement_guildperk_havegroup willtravel"
guild.FINDERS = { GUILD_FINDER = COMMUNITIES_GUILD_FINDER, COMMUNITY_FINDER = COMMUNITY_FINDER_FIND_COMMUNITY }

local W, G, K, L = xiv.Window, xiv.GameWindow, xiv.WindowKeys, xiv.CardList
local frame, skin, top = nil, nil, nil
local head, tabs = {}, {}
local keys, reprompt = nil, nil
local motd = ""

local function small()
    return frame.MaximizeMinimizeFrame:IsMinimized()
end

local function newTab(button, text, finder)
    for _, region in ipairs({ button:GetRegions() }) do
        xiv.park(region, xiv.hiddenParent)
    end
    local tab = G.newTab(button)
    tab.text, tab.finder = text, finder
    button:HookScript("OnEnter", function()
        if not button.tooltip2 then
            GameTooltip:Hide()
        end
    end)
    G.keepFromCursor(button)
    tabs[#tabs + 1] = tab
end

local function dressTabs()
    newTab(frame.ChatTab, COMMUNITIES_CHAT_TAB_TOOLTIP)
    newTab(frame.RosterTab, COMMUNITIES_ROSTER_TAB_TOOLTIP)
    newTab(frame.GuildBenefitsTab, COMMUNITIES_GUILD_BENEFITS_TAB_TOOLTIP)
    newTab(frame.GuildInfoTab, COMMUNITIES_GUILD_INFO_TAB_TOOLTIP)
    newTab(frame.GuildPreferredPlaySettingsTab, tr("Preferred Play"))
    for _, finder in ipairs({ frame.GuildFinderFrame, frame.CommunityFinderFrame }) do
        newTab(finder.ClubFinderSearchTab, SEARCH, finder)
        newTab(finder.ClubFinderPendingTab, nil, finder)
    end
end

local function paintTabs()
    local shown, selected = {}, 1
    for _, tab in ipairs(tabs) do
        if tab.parent:IsVisible() then
            shown[#shown + 1] = tab
            tab.label:SetText(tab.text or tab.parent.tooltip)
            if tab.parent:GetChecked() then
                selected = #shown
            end
        end
    end
    if #shown > 0 then
        G.layoutTabs(skin.face, shown, guild.TABS)
        for index, tab in ipairs(shown) do
            G.paintTab(tab, index == selected, tab.parent:IsEnabled())
        end
    end

    local before, after = shown[selected - 1], shown[selected + 1]
    K.link(keys, before and before.parent, after and after.parent)
    for _, shoulder in ipairs(keys.shoulders) do
        shoulder.frame:SetShown(#shown > 1 and InputUtil.IsGamepadUIEnabled())
    end
    if #shown > 1 and frame:IsShown() then
        K.holdTabs(keys)
    else
        K.dropTabs(keys)
    end
end

local function paintCount()
    head.online:SetText(frame.MemberList.MemberCount:GetText())
end

local function messageOf(club)
    if club.clubType ~= Enum.ClubType.Guild then
        return club.broadcast
    elseif not InCombatLockdown() then
        motd = C_GuildInfo.GetMOTD()
    end
    return motd
end

local function modeName()
    local mode = frame:GetDisplayMode()
    if not C_ClubFinder.IsEnabled() then
        return GUILD
    end
    for name, text in pairs(guild.FINDERS) do
        if COMMUNITIES_FRAME_DISPLAY_MODES[name] == mode then
            return text
        end
    end
    return tr("Invitation")
end

local function writeName(text)
    local N = guild.NAME
    local plain = string.find(text, "[\196-\255]") ~= nil
    if plain then
        W.font(head.name, N.plain)
    else
        W.font(head.name, N.size, xiv.wordFont("Jupiter Pro Regular.otf"))
    end
    head.name:SetText(text)
end

local function paintHead()
    if small() then
        return
    end
    local clubId = frame:GetSelectedClubId()
    local club = clubId and C_Club.GetClubInfo(clubId)
    local ours = club ~= nil and club.clubType == Enum.ClubType.Guild
    xiv.GuildClubs.paintCrest(head.crest, ours)
    xiv.GuildClubs.paintAvatar(head.avatar, club and not ours and club or nil)
    if not club then
        head.avatar.icon:SetTexture(guild.NOBODY)
        head.avatar.icon:Show()
        head.avatar.ring:SetAtlas(xiv.GuildClubs.ATLASES.gold)
        head.avatar.ring:Show()
    end

    local _, faction = UnitFactionGroup("player")
    head.faction:SetText(faction)
    writeName(club and club.name or modeName())
    head.online:SetShown(club ~= nil)
    head.message:SetShown(club ~= nil and frame:GetDisplayMode() ~= COMMUNITIES_FRAME_DISPLAY_MODES.GUILD_INFO)
    if club then
        local taken = math.min(head.name:GetWidth(), head.name:GetUnboundedStringWidth())
        head.message:SetText(messageOf(club))
        head.message:SetWidth(guild.MESSAGE.x - guild.NAME.x - taken - guild.MESSAGE.gap)
    end
end

local function repaintHead()
    if skin and frame:IsShown() then
        paintHead()
    end
end

local function newHead()
    local C, A, N, O, M, X = guild.CREST, guild.FACTION, guild.NAME, guild.ONLINE, guild.MESSAGE, guild.RULE
    top = CreateFrame("Frame", nil, skin.face)
    top:SetAllPoints(skin.face)
    local function seat(part)
        part:SetPoint("CENTER", top, "TOPLEFT", C.x, -C.y)
    end
    head.crest = xiv.GuildClubs.newCrest(top, C.size, C.emblem, seat)
    head.avatar = xiv.GuildClubs.newAvatar(top, C.avatar, C.ring, seat)
    head.faction = W.text(top, "LEFT", A.size, A.color)
    head.faction:SetPoint("LEFT", top, "TOPLEFT", A.x, -A.y)
    head.name = W.text(top, "LEFT", N.plain, N.color)
    head.name:SetPoint("LEFT", top, "TOPLEFT", N.x, -N.y)
    head.name:SetWidth(N.width)
    head.online = W.text(top, "RIGHT", O.size, O.color)
    head.online:SetPoint("RIGHT", top, "TOPLEFT", O.x, -O.y)
    head.message = W.text(top, "RIGHT", M.size, L.CREAM)
    head.message:SetPoint("RIGHT", top, "TOPLEFT", M.x, -M.y)
    W.layoutLine(W.line(top, "ARTWORK"), top, X.x, X.y, X.width, 1)
    W.wall(top, "ARTWORK", guild.WALL.x, guild.WALL.y, guild.WALL.height)
end

local function dressTurns()
    local turns = frame.MaximizeMinimizeFrame
    for name, button in pairs({ minus = turns.MinimizeButton, plus = turns.MaximizeButton }) do
        G.quiet(button)
        G.lightRound(button, W.icon(button, "ARTWORK", name))
    end
end

local function placeTurns()
    local T = guild.TURN
    for _, button in ipairs({ frame.MaximizeMinimizeFrame.MinimizeButton, frame.MaximizeMinimizeFrame.MaximizeButton }) do
        button:SetSize(T.size, T.size)
        button:ClearAllPoints()
        button:SetPoint("CENTER", skin.face, "TOPRIGHT", -T.x, -T.y)
    end
end

local function show()
    paintHead()
    xiv.GuildPages.arrange(frame:GetDisplayMode())
    paintTabs()
end

local function arrange()
    local S = small() and guild.SMALL or guild.BIG
    G.layout(skin, S.width, S.height, COMMUNITIES_FRAME_TITLE)
    top:SetShown(not small())
    placeTurns()
    guild.apply()
    show()
end

local function seatTip()
    local member = frame.GuildMemberDetailFrame
    if member:IsShown() and GameTooltip:IsShown() then
        GameTooltip:ClearAllPoints()
        GameTooltip:SetPoint("TOPLEFT", member, "BOTTOMLEFT", 0, -guild.TIP)
    end
end

local function onRoster()
    return frame:GetDisplayMode() == COMMUNITIES_FRAME_DISPLAY_MODES.ROSTER
end

local function aim()
    if not frame:IsShown() or not onRoster() or not InputUtil.IsGamepadUIEnabled() or InCombatLockdown() then
        return
    end
    local card = xiv.GuildRoster.first()
    if card then
        SmartNavigation:SetTargetButtonForFrame(frame, card)
    end
end

local function enterClub(row)
    G.steerCursor(row.card, SMART_NAV_INPUT_DIRECTION.RIGHT, onRoster() and xiv.GuildRoster.first() or nil)
end

local function enterMember(row)
    local D, wide = SMART_NAV_INPUT_DIRECTION, onRoster()
    G.steerCursor(row.card, D.LEFT, wide and xiv.GuildClubs.card() or nil)
    G.steerCursor(row.card, D.RIGHT, wide or nil)
    seatTip()
end

local function nothing()
end

local function dress()
    local hidden = G.frameArt(frame)
    hidden[#hidden + 1] = frame.PortraitOverlay
    skin = G.dress(frame, hidden)
    keys = K.new("Guild", skin, guild.TABS.shoulder)
    newHead()
    dressTurns()
    dressTabs()
    xiv.GuildClubs.dress(frame, skin.face, { enter = enterClub, leave = nothing, changed = nothing })
    xiv.GuildRoster.dress(frame, skin.face, { enter = enterMember, leave = nothing, changed = nothing })
    xiv.GuildPages.dress(frame, skin.face)
    xiv.GuildSides.dress(frame)
end

local function hook()
    local turns = frame.MaximizeMinimizeFrame
    hooksecurefunc(turns, "Maximize", arrange)
    hooksecurefunc(turns, "Minimize", arrange)
    hooksecurefunc(frame, "SetDisplayMode", function()
        show()
        C_Timer.After(0, aim)
    end)
    hooksecurefunc(frame.GuildMemberDetailFrame, "DisplayMember", seatTip)
    hooksecurefunc(frame, "UpdatePortrait", paintHead)
    hooksecurefunc(frame, "UpdateCommunitiesTabs", paintTabs)
    hooksecurefunc(frame.MemberList, "UpdateMemberCount", paintCount)
    for _, finder in ipairs({ frame.GuildFinderFrame, frame.CommunityFinderFrame }) do
        hooksecurefunc(finder, "GetDisplayModeBasedOnSelectedTab", paintTabs)
        hooksecurefunc(finder, "UpdatePendingTab", paintTabs)
    end
    hooksecurefunc(frame, "FocusGamepad", function()
        if not reprompt then
            reprompt = G.dressPrompts(skin, frame.footer.inputLegend, G.same)
        end
    end)
    xiv.on("GUILD_ROSTER_UPDATE", repaintHead)
    frame:HookScript("OnShow", arrange)
    frame:HookScript("OnHide", function()
        K.close(keys)
    end)
end

function guild.apply()
    if skin then
        G.rescale(frame, guild.PREFIX)
        xiv.GuildSides.scale(xiv.Layout.scale(guild.PREFIX))
    end
end

function guild.needs()
    if xiv.setting("guild") ~= "ffxiv" then
        return tr("Change %1 from Default to use this setting.", tr("Guild"))
    end
    return nil
end

local function start()
    frame = CommunitiesFrame
    dress()
    hook()
    guild.apply()
    if frame:IsShown() then
        arrange()
    end
end

local function setup()
    if guild.needs() then
        return
    elseif not InCombatLockdown() then
        start()
        return
    end
    local started = false
    xiv.on("PLAYER_REGEN_ENABLED", function()
        if not started then
            started = true
            start()
        end
    end)
end

xiv.on("GUILD_MOTD", function(text)
    motd = text
    repaintHead()
end)

xiv.on("PLAYER_LOGIN", function()
    EventUtil.ContinueOnAddOnLoaded(guild.ADDON, setup)
end)
