local _, xiv = ...

local expBar = {}
xiv.ExpBar = expBar

expBar.TRACK = { x = 320, y = 0, w = 28, h = 22, cap = 10, shadow = 8 }
expBar.FILL = { x = 324, y = 24, w = 24, h = 6 }
expBar.REST = { x = 324, y = 40, w = 24, h = 6 }
expBar.TEXEL = 0.5
expBar.WIDTH = 472
expBar.BAR_H = 3
expBar.FILL_MIN = 0.001
expBar.CAP = 0.36

expBar.NAME_FONT = xiv.MEDIA .. "Fonts\\AxisRegular.ttf"
expBar.LEVEL_FONT = xiv.MEDIA .. "Fonts\\MavenPro-Bold.ttf"
expBar.TEXT = { size = 12.5, x = -6.7, y = 10.55, jobGap = 3.15, levelGap = 10.65 }
expBar.LEVEL_SIZE = 13.6
expBar.FORMAT = "EXP %s/%s"
expBar.CAPPED = "EXP -/-"
expBar.LEVEL = "Lv"
expBar.JOBS = {
    WARRIOR = "WAR", PALADIN = "PLD", HUNTER = "HUN", ROGUE = "ROG", PRIEST = "PRI", SHAMAN = "SHA", MAGE = "MAG",
    WARLOCK = "WLK", DRUID = "DRU", DEATHKNIGHT = "DRK", MONK = "MNK", DEMONHUNTER = "DHN", EVOKER = "EVK",
}
expBar.HIDE = "hide"
expBar.SAMPLE = { level = 24, xp = 12345, max = 30000, rested = 8000 }
expBar.PANEL = { pad = 16, zoom = 2, left = 8, top = 12, h = 26 }

expBar.EVENTS = { "PLAYER_XP_UPDATE", "PLAYER_LEVEL_UP", "UPDATE_EXHAUSTION", "PLAYER_UPDATE_RESTING", "ENABLE_XP_GAIN",
    "DISABLE_XP_GAIN" }
expBar.GAME_FRAME = "StatusTrackingBarManager"
expBar.STAND_IN = "xpbar"

expBar.on = false
expBar.parked = false
expBar.parkWanted = false
expBar.parkPending = false
expBar.panel = nil

local A = xiv.Appearance
local P = xiv.ParameterBar
local G = xiv.GlowText
local TEXT_BASE = -(expBar.TEXT.y + expBar.CAP * expBar.TEXT.size)
local K = expBar.TRACK
local TRACK_INSET = (K.cap - K.shadow) * expBar.TEXEL

local function crop(texture, piece)
    P.crop(texture, piece.x, piece.y, piece.w, piece.h)
end

local function newBar(parent, name)
    local holder = CreateFrame("Frame", name, parent)
    holder:SetSize(expBar.WIDTH, expBar.BAR_H)
    holder:EnableMouse(false)
    local bar = { holder = holder }

    local T = expBar.TEXEL
    local middle = K.w - 2 * K.cap
    local left = holder:CreateTexture(nil, "BACKGROUND")
    P.crop(left, K.x, K.y, K.cap, K.h)
    left:SetSize(K.cap * T, K.h * T)
    left:SetPoint("LEFT", holder, "LEFT", -K.shadow * T, 0)
    local track = holder:CreateTexture(nil, "BACKGROUND")
    P.crop(track, K.x + K.cap, K.y, middle, K.h)
    track:SetPoint("LEFT", left, "RIGHT", 0, 0)
    local right = holder:CreateTexture(nil, "BACKGROUND")
    P.crop(right, K.x + K.cap + middle, K.y, K.cap, K.h)
    right:SetSize(K.cap * T, K.h * T)
    right:SetPoint("LEFT", track, "RIGHT", 0, 0)
    bar.track = track

    local rest = holder:CreateTexture(nil, "BORDER")
    crop(rest, expBar.REST)
    bar.rest = rest

    local fill = holder:CreateTexture(nil, "ARTWORK")
    crop(fill, expBar.FILL)
    fill:SetPoint("LEFT", holder, "LEFT", TRACK_INSET, 0)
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

local function widthFor()
    return expBar.WIDTH * xiv.setting("expLength") / 100
end

local function shape(bar)
    local width = widthFor()
    bar.holder:SetWidth(width)
    bar.track:SetSize(width - 2 * TRACK_INSET, K.h * expBar.TEXEL)
    local text = xiv.setting("expText")
    G.show(bar.job, text)
    G.show(bar.level, text)
    G.show(bar.exp, text)
end

local function setFill(bar, cur, max, rested)
    local width = widthFor() - 2 * TRACK_INSET
    local done = cur / max
    bar.fill:SetSize(math.max(done * width, expBar.FILL_MIN), expBar.BAR_H)
    bar.fill:SetShown(cur > 0)

    local extra = math.min(rested, max - cur) / max * width
    bar.rest:ClearAllPoints()
    bar.rest:SetPoint("LEFT", bar.holder, "LEFT", TRACK_INSET + done * width, 0)
    bar.rest:SetSize(math.max(extra, expBar.FILL_MIN), expBar.BAR_H)
    bar.rest:SetShown(extra > 0)
end

local function draw(bar, class, level, cur, max, rested)
    G.set(bar.job, expBar.JOBS[class] or "")
    G.set(bar.level, expBar.LEVEL .. level)
    if not cur then
        G.set(bar.exp, expBar.CAPPED)
        setFill(bar, 0, 1, 0)
        return
    end
    G.set(bar.exp, string.format(expBar.FORMAT, BreakUpLargeNumbers(cur), BreakUpLargeNumbers(max)))
    setFill(bar, cur, max, rested)
end

local live = newBar(UIParent, "XIVForeverExpBar")
live.holder:SetFrameStrata("LOW")
live.holder:Hide()
expBar.live = live
local holder = live.holder

local function capped()
    return GameRulesUtil.IsPlayerAtEffectiveMaxLevel() or IsXPUserDisabled()
end

local function readXP(newLevel)
    local _, class = UnitClass("player")
    local level = newLevel or UnitLevel("player")
    local max = UnitXPMax("player")
    local atMax = capped() or max <= 0
    holder:SetShown(expBar.on and not (atMax and xiv.setting("expAtMax") == expBar.HIDE))
    if atMax then
        draw(live, class, level, nil)
        return
    end

    local rested = 0
    if xiv.setting("expRested") then
        rested = GetXPExhaustion() or 0
    end
    draw(live, class, level, UnitXP("player"), max, rested)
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
    holder:SetAlpha(1 - xiv.setting("expAlpha") / 100)
end

xiv.Layout.add("exp", holder)

function expBar.shows()
    return xiv.setting("expBar") == "ffxiv"
end

function expBar.refresh()
    local on = expBar.shows()
    expBar.on = on
    xiv.standIn(expBar.STAND_IN, on)
    park(on)
    expBar.layout()
    shape(live)
    readXP()
end

function expBar.changed()
    expBar.refresh()
end

local function newPanel(stage)
    local root = CreateFrame("Frame", nil, stage)
    root:SetSize(1, 1)
    local bar = newBar(root)
    bar.holder:SetPoint("LEFT", root, "TOPLEFT", expBar.PANEL.left, -expBar.PANEL.top)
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
    local width = Q.left + widthFor()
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
    xiv.TargetBar.align(root, "LEFT")

    local S = expBar.SAMPLE
    local _, class = UnitClass("player")
    local rested = 0
    if xiv.setting("expRested") then
        rested = S.rested
    end
    shape(panel.bar)
    draw(panel.bar, class, S.level, S.xp, S.max, rested)
    return root, zoom
end

xiv.onLoad(expBar.refresh)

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

xiv.on("PLAYER_ENTERING_WORLD", function(event)
    expBar.layout()
    onXP(event)
end)

xiv.on("PLAYER_REGEN_ENABLED", function()
    if expBar.parkPending then
        park(expBar.parkWanted)
    end
end)

xiv.on("UI_SCALE_CHANGED", expBar.layout)
xiv.on("DISPLAY_SIZE_CHANGED", expBar.layout)
