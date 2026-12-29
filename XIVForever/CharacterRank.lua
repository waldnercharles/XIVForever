local _, xiv = ...

local rank = {}
xiv.CharacterRank = rank

rank.FACTION = 2800
rank.CREAM = { 238 / 255, 225 / 255, 197 / 255 }
rank.SOFT = { 160 / 255, 160 / 255, 160 / 255 }
rank.WIDTH = 368
rank.ICON = 20
rank.TIMER = { x = 364, y = 13, size = 12 }
rank.PANEL = { y = 28, height = 502, cap = 7 }
rank.BADGE = { y = 210, scale = 2 }
rank.NAME = { y = 346, size = 18 }
rank.GAUGE = { x = 34, y = 372, width = 300, color = { 0, 1, 0 } }
rank.POINTS = { y = 398, size = 14 }

local W = xiv.Window
local details = xiv.CharacterDetails
local page = nil

local function paintTimer()
    local field = page.frame.SeasonTimerField
    page.timer:SetText(field:IsShown() and field:GetText() or "")
end

local function paint()
    local info = C_MajorFactions.GetMajorFactionProgressionInfo(rank.FACTION)
    local N, U, main = rank.GAUGE, rank.BADGE, page.frame.MainInfoFrame
    if not info then
        return
    end

    local season = main.CurrentSeasonField
    page.heading.name:SetText(season:IsShown() and season:GetText() or CHARACTER_FRAME_TAB_PVP)
    paintTimer()

    local emblem = main.RankProgressBarDisplay.FactionBadge
    page.badge:SetAtlas(emblem:GetAtlas(), true)
    page.badge:SetSize(page.badge:GetWidth() * U.scale, page.badge:GetHeight() * U.scale)
    page.name:SetText(main.CurrentRankField:GetText())
    page.points:SetText(details.bare(main.CurrentRankProgressField:GetText()))

    local most = info.renownLevelThreshold
    local percent = most > 0 and math.min(1, info.renownReputationEarned / most) or 1
    details.paintPill(page.gauge, page.face, N.x, N.y, N.width, percent, unpack(N.color))
end

local function middle(size, y, color)
    local label = W.text(page.face, "CENTER", size, color)
    label:SetPoint("CENTER", page.face, "TOPLEFT", rank.WIDTH / 2, -y)
    return label
end

local function newPage(frame, host)
    local T, P, stats = rank.TIMER, rank.PANEL, xiv.CharacterStats
    local face = CreateFrame("Frame", nil, frame)
    face:SetAllPoints(host)
    page = { frame = frame, face = face, heading = stats.newHeading(face), timer = W.text(face, "RIGHT", T.size, rank.SOFT), badge = face:CreateTexture(nil, "ARTWORK"),
        gauge = details.newPill(face), name = nil, points = nil }
    stats.placeHeading(page.heading, face, "sword", "", 0, 0, rank.WIDTH)
    page.heading.icon:SetSize(rank.ICON, rank.ICON)
    page.timer:SetPoint("RIGHT", face, "TOPLEFT", T.x, -T.y)
    W.layoutInset(W.figureNine(face, "BACKGROUND", "panel", P.cap), face, 0, P.y, rank.WIDTH, P.height, 1)
    page.badge:SetPoint("CENTER", face, "TOPLEFT", rank.WIDTH / 2, -rank.BADGE.y)
    page.name = middle(rank.NAME.size, rank.NAME.y, rank.CREAM)
    page.points = middle(rank.POINTS.size, rank.POINTS.y, rank.CREAM)
end

function rank.dress(left, right)
    local frame = PVPRankFrame
    newPage(frame, left)
    frame.MainInfoFrame:SetParent(details.attic)
    frame.SeasonTimerField:SetParent(details.attic)
    details.dress(frame.DetailFrame, right, { gauge = "pill", boxes = {}, read = function()
        return {}
    end }, nop)
    hooksecurefunc(frame, "Update", paint)
    hooksecurefunc(frame, "UpdateSeasonCountdownTimer", paintTimer)
end
