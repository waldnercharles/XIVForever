local _, xiv = ...

local tr = xiv.text

local expBar = {}
xiv.ExpBar = expBar

expBar.TRACK = { x = 320, y = 0, glow = 4,
    cols = { { 0, 8 }, { 8.5, 1 }, { 12.5, 3 }, { 18.5, 1 }, { 20, 8 } },
    rows = { { 0, 8 }, { 8.5, 1 }, { 10.5, 1 }, { 12.5, 1 }, { 14, 8 } } }
expBar.FILL = { x = 324, y = 24, w = 24, h = 6 }
expBar.REST = { x = 324, y = 40, w = 24, h = 6 }
expBar.QUESTS = { x = 356, y = 0, w = 24, h = 6 }
expBar.GREY = { x = 356, y = 16, w = 24, h = 6 }
expBar.GAIN = { x = 324, y = 26, w = 24, h = 2 }
expBar.GAIN_TINT = { 1, 0.94, 0.8 }
expBar.WIDTH = 472
expBar.BAR_H = 3
expBar.FILL_MIN = 0.001
expBar.CAP = 0.36

expBar.NAME_FONT = xiv.wordFont("AxisRegular.ttf")
expBar.TEXT = { size = 12.5, x = -6.7, y = 10.55, jobGap = 3.15, levelGap = 10.65 }
expBar.LEVEL_SIZE = 13.6
expBar.FORMAT = tr("EXP %s/%s")
expBar.CAPPED = "EXP -/-"
expBar.REP_FORMAT = "%s %s/%s"
expBar.REP_HOLD = 4
expBar.STANDING = "FACTION_STANDING_LABEL"
expBar.LEVEL = tr("Lv")
expBar.LEVEL_FONT = xiv.labelFont("MavenPro-Bold.ttf", expBar.LEVEL)
expBar.JOBS = {
    WARRIOR = "WAR", PALADIN = "PLD", HUNTER = "HUN", ROGUE = "ROG", PRIEST = "PRI", SHAMAN = "SHA", MAGE = "MAG",
    WARLOCK = "WLK", DRUID = "DRU", DEATHKNIGHT = "DRK", MONK = "MNK", DEMONHUNTER = "DHN", EVOKER = "EVK",
}
expBar.HIDE = "hide"
expBar.SAMPLE = { level = 24, xp = 12345, max = 30000, rested = 8000, quests = 4200 }
expBar.PANEL = { pad = 16, zoom = 2, left = 8, top = 12, h = 26 }

expBar.EVENTS = { "PLAYER_XP_UPDATE", "PLAYER_LEVEL_UP", "UPDATE_EXHAUSTION", "PLAYER_UPDATE_RESTING", "ENABLE_XP_GAIN",
    "DISABLE_XP_GAIN" }
expBar.REP_EVENTS = { "UPDATE_FACTION", "FACTION_STANDING_CHANGED" }
expBar.GAME_FRAME = "StatusTrackingBarManager"
expBar.STAND_IN = "xpbar"

expBar.on = false
expBar.parked = false
expBar.parkWanted = false
expBar.parkPending = false
expBar.panel = nil
expBar.quests = 0
expBar.standing = {}
expBar.flashing = false
expBar.flashGen = 0
expBar.fill = nil
expBar.fillLevel = nil
expBar.growFrom = 0
expBar.growTime = 0
expBar.drawn = { cur = 0, max = 1, rested = 0, quests = 0 }

local A = xiv.Appearance
local P = xiv.ParameterBar
local G = xiv.GlowText
local TEXT_BASE = -(expBar.TEXT.y + expBar.CAP * expBar.TEXT.size)

local function crop(texture, piece)
    P.crop(texture, piece.x, piece.y, piece.w, piece.h)
end

local function newBar(parent, name)
    local holder = CreateFrame("Frame", name, parent)
    holder:SetSize(expBar.WIDTH, expBar.BAR_H)
    holder:EnableMouse(false)
    local bar = { holder = holder, track = {}, width = expBar.WIDTH, tall = expBar.BAR_H, line = 1 }

    local K = expBar.TRACK
    for _, row in ipairs(K.rows) do
        for _, col in ipairs(K.cols) do
            local piece = holder:CreateTexture(nil, "BACKGROUND")
            P.crop(piece, K.x + col[1], K.y + row[1], col[2], row[2])
            bar.track[#bar.track + 1] = piece
        end
    end

    local rest = holder:CreateTexture(nil, "BORDER")
    crop(rest, expBar.REST)
    bar.rest = rest

    local quests = holder:CreateTexture(nil, "BORDER")
    crop(quests, expBar.QUESTS)
    bar.quests = quests

    local gain = holder:CreateTexture(nil, "BORDER", nil, 1)
    crop(gain, expBar.GAIN)
    local tint = expBar.GAIN_TINT
    gain:SetVertexColor(tint[1], tint[2], tint[3])
    bar.gain = gain

    local fill = holder:CreateTexture(nil, "ARTWORK")
    crop(fill, expBar.FILL)
    bar.fill = fill

    local X = expBar.TEXT
    bar.job = P.newText(holder, expBar.NAME_FONT, X.size, A.TEXT)
    A.place(bar.job.fs, "LEFT", holder, "LEFT", X.x, TEXT_BASE, expBar.CAP)
    bar.level = P.newText(holder, expBar.LEVEL_FONT, expBar.LEVEL_SIZE, A.NUMBER)
    A.place(bar.level.fs, "LEFT", bar.job.fs, "RIGHT", X.jobGap, 0, expBar.CAP, X.size)
    bar.exp = P.newText(holder, expBar.NAME_FONT, X.size, A.TEXT)
    A.place(bar.exp.fs, "LEFT", bar.level.fs, "RIGHT", X.levelGap, 0, expBar.CAP, expBar.LEVEL_SIZE)
    return bar
end

local function length()
    return expBar.WIDTH * xiv.setting("expLength") / 100
end

local function fitBar(bar, p)
    local L, holder = xiv.Layout, bar.holder
    local glow, line = L.snap(expBar.TRACK.glow, p), L.line(1, p)
    local width, tall = L.snap(length(), p), math.max(3 * line, L.snap(expBar.BAR_H, p))
    bar.width, bar.tall, bar.line = width, tall, line
    holder:SetSize(width, tall)

    local xs = { -glow, 0, line, width - line, width, width + glow }
    local ys = { -glow, 0, line, tall - line, tall, tall + glow }
    local index = 0
    for row = 1, #ys - 1 do
        for col = 1, #xs - 1 do
            index = index + 1
            local piece = bar.track[index]
            piece:SetPoint("TOPLEFT", holder, "TOPLEFT", xs[col], -ys[row])
            piece:SetPoint("BOTTOMRIGHT", holder, "TOPLEFT", xs[col + 1], -ys[row + 1])
        end
    end
    bar.fill:SetPoint("LEFT", holder, "LEFT", line, 0)
end

local function shape(bar)
    fitBar(bar, xiv.Layout.pixels(bar.holder))
    local text = xiv.setting("expText")
    G.show(bar.job, text)
    G.show(bar.level, text)
    G.show(bar.exp, text)
end

local function stretch(texture, bar, from, amount, width)
    texture:ClearAllPoints()
    texture:SetPoint("LEFT", bar.holder, "LEFT", bar.line + from * width, 0)
    texture:SetSize(math.max(amount * width, expBar.FILL_MIN), bar.tall)
    texture:SetShown(amount > 0)
end

local function setFill(bar, fill, cur, max, rested, quests)
    local width = bar.width - 2 * bar.line
    bar.fill:SetSize(math.max(fill / max * width, expBar.FILL_MIN), bar.tall)
    bar.fill:SetShown(fill > 0)
    stretch(bar.gain, bar, fill / max, (cur - fill) / max, width)

    local banked = math.min(quests, max - cur)
    stretch(bar.quests, bar, cur / max, banked / max, width)
    local start = cur + banked
    stretch(bar.rest, bar, start / max, math.min(rested, max - start) / max, width)
end

local function paintFill(bar, piece, r, g, b)
    crop(bar.fill, piece)
    bar.fill:SetVertexColor(r, g, b)
end

local function draw(bar, class, level, cur, max, rested, quests, fill)
    paintFill(bar, expBar.FILL, 1, 1, 1)
    G.set(bar.job, expBar.JOBS[class] or "")
    G.set(bar.level, expBar.LEVEL .. level)
    if not cur then
        G.set(bar.exp, expBar.CAPPED)
        setFill(bar, 0, 0, 1, 0, 0)
        return
    end
    G.set(bar.exp, string.format(expBar.FORMAT, BreakUpLargeNumbers(cur), BreakUpLargeNumbers(max)))
    setFill(bar, fill, cur, max, rested, quests)
end

local function drawRep(bar, data)
    local low = data.currentReactionThreshold
    local cur, max = data.currentStanding - low, data.nextReactionThreshold - low
    local standing = GetText(expBar.STANDING .. data.reaction, UnitSex("player"))
    local color = FACTION_BAR_COLORS[data.reaction]
    paintFill(bar, expBar.GREY, A.soften({ color.r, color.g, color.b }))
    G.set(bar.job, data.name)
    G.set(bar.level, "")
    if max <= 0 then
        G.set(bar.exp, standing)
        setFill(bar, 1, 1, 1, 0, 0)
        return
    end
    G.set(bar.exp, string.format(expBar.REP_FORMAT, standing, BreakUpLargeNumbers(cur), BreakUpLargeNumbers(max)))
    setFill(bar, cur, cur, max, 0, 0)
end

local live = newBar(xiv.Layout.shell("exp"), "XIVForeverExpBar")
live.holder:SetFrameStrata("LOW")
live.holder:Hide()
expBar.live = live
local holder = live.holder

local function capped()
    return GameRulesUtil.IsPlayerAtEffectiveMaxLevel() or IsXPUserDisabled()
end

local grower = CreateFrame("Frame")
grower:Hide()
expBar.grower = grower

grower:SetScript("OnUpdate", function(self, elapsed)
    expBar.growTime = expBar.growTime + elapsed
    local hold = xiv.Trails.HOLD
    if expBar.growTime < hold then
        return
    end
    local D = expBar.drawn
    local t = math.min((expBar.growTime - hold) / xiv.Trails.GROW, 1)
    expBar.fill = expBar.growFrom + (D.cur - expBar.growFrom) * t
    if not expBar.flashing then
        setFill(live, expBar.fill, D.cur, D.max, D.rested, D.quests)
    end
    if t == 1 then
        self:Hide()
    end
end)

local function fillFor(cur, level)
    local fill = expBar.fill
    if not xiv.setting("expGains") or fill == nil or expBar.fillLevel ~= level or cur <= fill then
        expBar.fill, expBar.fillLevel = cur, level
        grower:Hide()
        return cur
    end
    if cur == expBar.drawn.cur then
        return fill
    end
    if not grower:IsShown() then
        expBar.growFrom, expBar.growTime = fill, 0
        grower:Show()
    elseif expBar.growTime >= xiv.Trails.HOLD then
        expBar.growFrom, expBar.growTime = fill, xiv.Trails.HOLD
    end
    return fill
end

local function readXP(newLevel)
    local _, class = UnitClass("player")
    local level = newLevel or UnitLevel("player")
    local max = UnitXPMax("player")
    local atMax = capped() or max <= 0
    holder:SetShown(expBar.on and (expBar.flashing or not (atMax and xiv.setting("expAtMax") == expBar.HIDE)))
    if expBar.flashing then
        return
    end
    if atMax then
        draw(live, class, level, nil)
        return
    end

    local rested = 0
    if xiv.setting("expRested") then
        rested = GetXPExhaustion() or 0
    end
    local quests = 0
    if xiv.setting("expQuests") then
        quests = expBar.quests
    end
    local cur = UnitXP("player")
    local fill = fillFor(cur, level)
    local D = expBar.drawn
    D.cur, D.max, D.rested, D.quests = cur, max, rested, quests
    draw(live, class, level, cur, max, rested, quests, fill)
end

local function countQuests()
    local total = 0
    local entries = C_QuestLog.GetNumQuestLogEntries()
    if xiv.isSecret(entries) then
        return total
    end
    for i = 1, entries do
        local info = C_QuestLog.GetInfo(i)
        local id = info and not info.isHeader and info.questID
        if id and not xiv.isSecret(id) and (C_QuestLog.ReadyForTurnIn(id) or C_QuestLog.IsComplete(id)) then
            local xp = GetQuestLogRewardXP(id)
            if not xiv.isSecret(xp) then
                total = total + xp
            end
        end
    end
    return total
end

local function questsChanged()
    if not expBar.on or not xiv.setting("expQuests") then
        return
    end
    local quests = countQuests()
    if quests == expBar.quests then
        return
    end
    expBar.quests = quests
    readXP()
end

local function endFlash(gen)
    if gen ~= expBar.flashGen then
        return
    end
    expBar.flashing = false
    readXP()
end

local function flash(data)
    expBar.flashGen = expBar.flashGen + 1
    local gen = expBar.flashGen
    expBar.flashing = true
    holder:SetShown(true)
    drawRep(live, data)
    C_Timer.After(expBar.REP_HOLD, function()
        endFlash(gen)
    end)
end

local function remember(data)
    if data and data.factionID ~= 0 and not xiv.isSecret(data.currentStanding) then
        expBar.standing[data.factionID] = data.currentStanding
    end
end

local function repChanged(factionID, heard)
    local data = C_Reputation.GetFactionDataByID(factionID)
    if not data or xiv.isSecret(data.currentStanding) then
        return
    end
    local was = expBar.standing[factionID]
    expBar.standing[factionID] = data.currentStanding
    if was == nil and not heard or was ~= nil and data.currentStanding <= was then
        return
    end
    flash(data)
end

local function onRep(event, factionID)
    if not expBar.on or not xiv.setting("expRepFlash") then
        return
    end
    if event == "FACTION_STANDING_CHANGED" then
        repChanged(factionID, true)
        return
    end
    local watched = C_Reputation.GetWatchedFactionData()
    if watched and watched.factionID ~= 0 then
        repChanged(watched.factionID, false)
    end
end

local function park(on)
    expBar.parkWanted = on
    if InCombatLockdown() then
        expBar.parkPending = true
        return
    end
    expBar.parkPending = false
    if on == expBar.parked then
        return
    end
    expBar.parked = on
    local frame = _G[expBar.GAME_FRAME]
    if on then
        xiv.park(frame, xiv.hiddenParent)
        return
    end
    xiv.unpark(frame)
end

expBar.park = park

function expBar.layout()
    xiv.Layout.place(holder, "exp")
    shape(live)
    xiv.Layout.align(holder, "LEFT")
    holder:SetAlpha(1 - xiv.setting("expAlpha") / 100)
end

xiv.Layout.add("exp", holder)

function expBar.shows()
    return xiv.setting("expBar") == "ffxiv"
end

xiv.Layout.obstruct(holder, expBar.shows)

function expBar.refresh()
    local on = expBar.shows()
    expBar.on = on
    xiv.standIn(expBar.STAND_IN, on)
    park(on)
    expBar.layout()
    if not xiv.setting("expRepFlash") then
        expBar.flashGen = expBar.flashGen + 1
        expBar.flashing = false
    end
    expBar.quests = on and xiv.setting("expQuests") and countQuests() or 0
    readXP()
end

function expBar.changed()
    expBar.refresh()
end

local function newPanel(stage)
    local root = CreateFrame("Frame", nil, stage)
    root:SetSize(1, 1)
    local bar = newBar(root)
    return { root = root, bar = bar }
end

function expBar.sample(stage)
    if not expBar.shows() then
        return nil
    end
    local panel = expBar.panel
    if not panel then
        panel = newPanel(stage)
        expBar.panel = panel
    end

    local Q = expBar.PANEL
    local width = Q.left + length()
    local unit = holder:GetEffectiveScale() / stage:GetEffectiveScale()
    local room = math.min((stage:GetWidth() - 2 * Q.pad) / (width * unit),
        (stage:GetHeight() - 2 * Q.pad) / (Q.h * unit))
    local zoom = room
    if room >= 1 then
        zoom = math.min(Q.zoom, math.floor(room))
    end

    local k = zoom * unit
    local root = panel.root
    root:SetScale(k)
    root:ClearAllPoints()
    root:SetPoint("TOPLEFT", stage, "TOPLEFT", Q.pad / k, -Q.pad / k)
    xiv.Layout.align(root, "LEFT")

    local S = expBar.SAMPLE
    local _, class = UnitClass("player")
    local rested, quests = 0, 0
    if xiv.setting("expRested") then
        rested = S.rested
    end
    if xiv.setting("expQuests") then
        quests = S.quests
    end
    local L, bar = xiv.Layout, panel.bar
    shape(bar)
    local p = L.pixels(bar.holder)
    bar.holder:SetPoint("TOPLEFT", root, "TOPLEFT", L.snap(Q.left, p), -L.snap(Q.top - expBar.BAR_H / 2, p))
    draw(bar, class, S.level, S.xp, S.max, rested, quests, S.xp)
    return root, zoom
end

xiv.onLoad(expBar.refresh)
xiv.onLoad(function()
    xiv.QuestMarks.watch(questsChanged)
end)

local function onXP(event, level)
    if not expBar.on then
        return
    end
    if event == "PLAYER_LEVEL_UP" then
        readXP(level)
        return
    end
    readXP()
end

for _, event in ipairs(expBar.EVENTS) do
    xiv.on(event, onXP)
end

for _, event in ipairs(expBar.REP_EVENTS) do
    xiv.on(event, onRep)
end

xiv.on("PLAYER_ENTERING_WORLD", function(event)
    expBar.layout()
    remember(C_Reputation.GetWatchedFactionData())
    onXP(event)
end)

xiv.on("PLAYER_REGEN_ENABLED", function()
    if expBar.parkPending then
        park(expBar.parkWanted)
    end
end)

local function rescaled()
    expBar.layout()
    if expBar.on then
        readXP()
    end
end

xiv.on("UI_SCALE_CHANGED", rescaled)
xiv.on("DISPLAY_SIZE_CHANGED", rescaled)
