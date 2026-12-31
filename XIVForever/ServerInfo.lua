local _, xiv = ...

local tr = xiv.text

local info = {}
xiv.ServerInfo = info

local paper = xiv.PaperMap
local G = xiv.GlowText
local A = xiv.Appearance

info.SCALE = 0.8
info.TOP = 37
info.EDGE = 14
info.STEP = 2
info.TEXT_SIZE = 20
info.ICON = 0.5
info.GAP = 10.5
info.HOME_MARGIN = 4
info.BADGE_GAP = 9.5
info.BADGE_CAP = 20
info.BADGE_PAD = 11
info.BADGE_SIZE = 13.5
info.BADGE_FONT = xiv.wordFont("AxisMedium.ttf")
info.BADGE_COLOR = { 40 / 255, 32 / 255, 24 / 255 }
info.TEXT = xiv.ParameterBar.TEXT
info.RINGS = xiv.ParameterBar.RINGS
info.LATENCY = { 150, 300, 600 }
info.EVERY = 1
info.CLOCKS = {
    { key = "local", badge = tr("LT"), label = tr("Local time") },
    { key = "server", badge = tr("ST"), label = tr("Server time") },
}
info.SHOWS = { ["local"] = { true, false }, server = { false, true }, both = { true, true } }
info.MORNING = tr("%d:%02d a.m.")
info.EVENING = tr("%d:%02d p.m.")
info.MS = tr("%d ms")
info.MAIL_FROM = tr("Unread mail from")
info.RULES = tr("Ruleset")
info.HARDCORE = tr("Hardcore")
info.RULESETS = { [false] = { [false] = tr("Normal"), [true] = tr("PvP") }, [true] = { [false] = tr("Roleplay"), [true] = tr("Roleplay PvP") } }
info.LATENCY_LINES = { tr("Latency"), tr("Home: %d ms"), tr("World: %d ms") }

info.wait = 0
info.mail = false
info.signal = nil
info.width = 0
info.ruleset = ""
info.texts = {}

local root = CreateFrame("Frame", "XIVForeverServerInfo", UIParent)
root:SetFrameStrata("MEDIUM")
root:Hide()
info.root = root
xiv.Layout.obstruct(root)

local function tip(owner, lines)
    GameTooltip:SetOwner(owner, "ANCHOR_BOTTOMLEFT")
    for index, line in ipairs(lines()) do
        if index == 1 then
            GameTooltip:SetText(line)
        else
            GameTooltip:AddLine(line, 1, 1, 1)
        end
    end
    GameTooltip:Show()
end

local function newHit(lines)
    local hit = CreateFrame("Frame", nil, root)
    hit:EnableMouse(true)
    hit:SetScript("OnEnter", function(self)
        tip(self, lines)
    end)
    hit:SetScript("OnLeave", function(self)
        if GameTooltip:IsOwned(self) then
            GameTooltip:Hide()
        end
    end)
    return hit
end

local function newIcon(part)
    local icon = root:CreateTexture(nil, "ARTWORK")
    paper.art(icon, part)
    local w, h = paper.size(part)
    icon:SetSize(w * info.ICON, h * info.ICON)
    return icon
end

local function newText()
    local text = G.new(root, paper.FONT, info.TEXT_SIZE, info.RINGS, A.TEXT)
    G.paint(text, info.TEXT)
    info.texts[#info.texts + 1] = text
    return text
end

local function newBadge()
    local badge = { slices = {} }
    for index = 1, 3 do
        local slice = root:CreateTexture(nil, "ARTWORK")
        slice:SetTexture(paper.ART)
        badge.slices[index] = slice
    end
    badge.label = root:CreateFontString(nil, "OVERLAY")
    badge.label:SetTextColor(info.BADGE_COLOR[1], info.BADGE_COLOR[2], info.BADGE_COLOR[3])
    badge.time = newText()
    return badge
end

local function ruleset()
    local rules = Enum.GameRule
    if C_GameRules.IsGameRuleActive(rules.HardcoreRuleset) then
        return info.HARDCORE
    end
    return info.RULESETS[C_GameRules.IsGameRuleActive(rules.RPRuleset)][C_GameRules.IsGameRuleActive(rules.PvPRuleset)]
end

local function worldLines()
    local realm = GetRealmName()
    if realm == "" then
        realm = info.RULES
    end
    return { realm, info.ruleset }
end

local function mailLines()
    local lines = { info.MAIL_FROM }
    local a, b, c = GetLatestThreeSenders()
    lines[#lines + 1] = a
    lines[#lines + 1] = b
    lines[#lines + 1] = c
    return lines
end

local function latency()
    local _, _, home, world = GetNetStats()
    return home, world
end

local function signalLines()
    local home, world = latency()
    local L = info.LATENCY_LINES
    return { L[1], string.format(L[2], home), string.format(L[3], world) }
end

local home = newIcon("home")
local world = newText()
local letter = newIcon("letter")
local signal = newIcon("signal3")
local ping = newText()
local badges = { newBadge(), newBadge() }
info.parts = { home = home, world = world, letter = letter, signal = signal, ping = ping, badges = badges }

local function clockLines()
    local lines = {}
    for index, clock in ipairs(info.CLOCKS) do
        lines[#lines + 1] = clock.label .. "  " .. badges[index].time.fs:GetText()
    end
    return lines
end

local hits = { world = newHit(worldLines), mail = newHit(mailLines), signal = newHit(signalLines), clock = newHit(clockLines) }

local function cutBadge(badge)
    local rect = paper.PARTS.badge
    local cap = info.BADGE_CAP
    local edges = { rect[1], rect[1] + cap, rect[2] - cap, rect[2] }
    for index, slice in ipairs(badge.slices) do
        slice:SetTexCoord(edges[index] / paper.ART_W, edges[index + 1] / paper.ART_W, rect[3] / paper.ART_H, rect[4] / paper.ART_H)
    end
end

for _, badge in ipairs(badges) do
    cutBadge(badge)
end

local function clockText(hour, minute)
    if xiv.setting("serverClock24") then
        return string.format("%d:%02d", hour, minute)
    end
    local half = info.MORNING
    if hour >= 12 then
        half = info.EVENING
    end
    hour = hour % 12
    if hour == 0 then
        hour = 12
    end
    return string.format(half, hour, minute)
end

local function bars(ms)
    for index, limit in ipairs(info.LATENCY) do
        if ms < limit then
            return 4 - index
        end
    end
    return 0
end

local function placeRight(region, x, width)
    region:ClearAllPoints()
    region:SetPoint("RIGHT", root, "RIGHT", x, 0)
    return x - width
end

local function placeHit(hit, right, left)
    hit:ClearAllPoints()
    hit:SetPoint("RIGHT", root, "RIGHT", right, 0)
    hit:SetSize(right - left, info.TEXT_SIZE * 1.5)
    hit:Show()
end

local function placeBadge(badge, x)
    local timeWidth = badge.time.fs:GetUnboundedStringWidth()
    x = placeRight(badge.time.fs, x, timeWidth) - info.BADGE_GAP
    local w, h = paper.size("badge")
    local cap = info.BADGE_CAP * info.ICON
    local width = badge.label:GetUnboundedStringWidth() + 2 * info.BADGE_PAD
    local middle = width - 2 * cap
    local slices = badge.slices
    slices[3]:SetSize(cap, h * info.ICON)
    placeRight(slices[3], x, cap)
    slices[2]:SetSize(middle, h * info.ICON)
    placeRight(slices[2], x - cap, middle)
    slices[1]:SetSize(cap, h * info.ICON)
    placeRight(slices[1], x - cap - middle, cap)
    badge.label:ClearAllPoints()
    badge.label:SetPoint("CENTER", root, "RIGHT", x - width / 2, 0)
    return x - width - info.GAP
end

local function showBadge(badge, on)
    for _, slice in ipairs(badge.slices) do
        slice:SetShown(on)
    end
    badge.label:SetShown(on)
    G.show(badge.time, on)
end

function info.place()
    local scale = info.SCALE * xiv.setting("serverScale") / 100
    local half = info.width * scale / 2
    local middle = math.min(xiv.Minimap.middle(), -(info.EDGE + half))
    if not xiv.Minimap.root:IsShown() and MinimapCluster:IsVisible() then
        local ratio = MinimapCluster:GetEffectiveScale() / UIParent:GetEffectiveScale()
        local left = MinimapCluster:GetLeft() * ratio - UIParent:GetWidth()
        local right = MinimapCluster:GetRight() * ratio - UIParent:GetWidth()
        local top = MinimapCluster:GetTop() * ratio - UIParent:GetHeight()
        if left < middle + half and right > middle - half and top > -2 * info.TOP then
            middle = left - info.GAP - half
        end
    end
    root:SetScale(scale)
    root:SetSize(info.width, info.TEXT_SIZE * 1.5)
    root:ClearAllPoints()
    root:SetPoint("CENTER", UIParent, "TOPRIGHT", middle / scale, -info.TOP / scale)
    xiv.Layout.touch()
end

local function layout()
    local shows = info.SHOWS[xiv.setting("serverClock")]
    local x = 0
    local right = x
    for index = #badges, 1, -1 do
        local badge = badges[index]
        showBadge(badge, shows[index])
        if shows[index] then
            x = placeBadge(badge, x)
        end
    end
    placeHit(hits.clock, right, x + info.GAP)

    right = x
    local pinged = xiv.setting("serverPing")
    G.show(ping, pinged)
    if pinged then
        x = placeRight(ping.fs, x, ping.fs:GetUnboundedStringWidth()) - info.GAP / 2
    end
    x = placeRight(signal, x, signal:GetWidth()) - info.GAP
    placeHit(hits.signal, right, x + info.GAP)

    letter:SetShown(info.mail)
    hits.mail:SetShown(info.mail)
    if info.mail then
        right = x
        x = placeRight(letter, x, letter:GetWidth()) - info.GAP
        placeHit(hits.mail, right, x + info.GAP)
    end

    right = x
    x = placeRight(world.fs, x, world.fs:GetUnboundedStringWidth()) - info.GAP
    x = placeRight(home, x, home:GetWidth())
    placeHit(hits.world, right, x)

    local width = math.ceil((-x - info.HOME_MARGIN) / info.STEP) * info.STEP
    if width ~= info.width then
        info.width = width
        info.place()
    end
end

function info.refresh()
    local now = date("*t")
    local hour, minute = GetGameTime()
    G.set(badges[1].time, clockText(now.hour, now.min))
    G.set(badges[2].time, clockText(hour, minute))

    local homeMs, worldMs = latency()
    local ms = math.max(homeMs, worldMs)
    local level = bars(ms)
    if level ~= info.signal then
        info.signal = level
        paper.art(signal, "signal" .. level)
    end
    G.set(ping, string.format(info.MS, ms))
    info.mail = HasNewMail() and true or false

    local name = GetRealmName()
    if name == "" then
        name = info.ruleset
    end
    G.set(world, name)
    layout()
end

local function face()
    for _, text in ipairs(info.texts) do
        G.resize(text, paper.FONT, info.TEXT_SIZE, A.TEXT)
    end
    for index, badge in ipairs(badges) do
        xiv.Window.font(badge.label, info.BADGE_SIZE, info.BADGE_FONT)
        badge.label:SetText(info.CLOCKS[index].badge)
    end
end

root:SetScript("OnUpdate", function(_, elapsed)
    info.wait = info.wait - elapsed
    if info.wait <= 0 then
        info.wait = info.EVERY
        info.refresh()
    end
end)

function info.apply()
    root:SetShown(xiv.setting("serverBar"))
    info.place()
    face()
    info.wait = 0
end

xiv.watchFonts(function(path)
    if path == paper.FONT or path == info.BADGE_FONT then
        face()
        info.wait = 0
    end
end)

xiv.on("PLAYER_ENTERING_WORLD", info.apply)
xiv.on("PLAYER_ENTERING_WORLD", function()
    info.ruleset = ruleset()
end)
xiv.on("UPDATE_PENDING_MAIL", function()
    info.wait = 0
end)
