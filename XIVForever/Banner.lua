local _, xiv = ...

local tr = xiv.text

local banner = {}
xiv.Banner = banner

banner.ATLAS = xiv.MEDIA .. "Textures\\Banners"
banner.ATLAS_WIDTH = 2048
banner.ATLAS_HEIGHT = 1024
banner.ART = {
    accept = { 0, 0, 1258, 202, 1, 0.74 },
    complete = { 0, 203, 1258, 202, 1, 0.74 },
    commenced = { 0, 406, 1258, 198, 1, 0.74 },
    dutyComplete = { 0, 605, 1258, 198, 1, 0.74 },
    dutyFailed = { 0, 804, 1258, 198, 1, 0.74 },
    levelUp = { 1262, 0, 556, 104, 1.5, 0.75 },
}
banner.LETTERS = banner.ATLAS
banner.LETTER_ROWS = {
    accept = { 0, 182, 1, 0.68 },
    complete = { 182, 182, 1, 0.68 },
    commenced = { 364, 182, 1, 0.68 },
    dutyComplete = { 546, 182, 1, 0.68 },
    dutyFailed = { 728, 182, 1, 0.68 },
    levelUp = { 910, 114, 1.5, 0.75 },
}
banner.LETTER_WIDTHS = {
    deDE = { accept = 1497, complete = 1576, commenced = 1350, dutyComplete = 1355, dutyFailed = 1741, levelUp = 1076 },
    frFR = { accept = 1156, complete = 1157, commenced = 1355, dutyComplete = 1263, dutyFailed = 1346, levelUp = 1130 },
    esES = { accept = 1156, complete = 1323, commenced = 1303, dutyComplete = 1531, dutyFailed = 1242, levelUp = 930 },
    ptBR = { accept = 1156, complete = 1168, commenced = 1248, dutyComplete = 1394, dutyFailed = 1432, levelUp = 1112 },
    ruRU = { accept = 1156, complete = 1219, commenced = 1156, dutyComplete = 1285, dutyFailed = 1331, levelUp = 962 },
    koKR = { accept = 1156, complete = 1156, commenced = 1156, dutyComplete = 1156, dutyFailed = 1156, levelUp = 434 },
    zhCN = { accept = 1156, complete = 1156, commenced = 1156, dutyComplete = 1156, dutyFailed = 1156, levelUp = 364 },
    zhTW = { accept = 1156, complete = 1156, commenced = 1156, dutyComplete = 1156, dutyFailed = 1156, levelUp = 360 },
}
banner.DIAMOND = { 1262, 110, 36, 50 }
banner.HIGH_RES = 2
banner.SCREEN = 1080
banner.FONTS = { "XIV Jupiter", "XIV Cinzel" }
banner.JUPITER_FILE = xiv.MEDIA .. "Fonts\\Jupiter Pro Regular.otf"
banner.CINZEL_FILE = xiv.MEDIA .. "Fonts\\Cinzel-Regular.ttf"
banner.TEXT_FONT = xiv.wordFont("AxisMedium.ttf")
banner.UTF8 = "[%z\1-\127\194-\244][\128-\191]*"
banner.GLYPH_FILES = { large = xiv.MEDIA .. "Textures\\TitleLarge" .. xiv.TITLE_GLYPHS.ending,
    small = xiv.MEDIA .. "Textures\\TitleSmall" .. xiv.TITLE_GLYPHS.ending }
banner.GLOW_FILES = { large = xiv.MEDIA .. "Textures\\TitleLargeGlow" .. xiv.TITLE_GLYPHS.ending,
    small = xiv.MEDIA .. "Textures\\TitleSmallGlow" .. xiv.TITLE_GLYPHS.ending }
banner.GLOW_KEYS = { large = "largeGlow", small = "smallGlow" }
banner.SCRIPT_FILES = xiv.MEDIA .. "Textures\\Titles\\"
banner.SCRIPT_SHEET = 2048
banner.SCRIPT_SPREAD = "\226\128\130"
banner.SMALL_GLYPHS = 40
banner.GLYPH_DESCENT = 0.3
banner.GLYPHS_MAX = 96

banner.ENTER = 0.16
banner.ENTER_SCALE = 1.12
banner.FLASH = 0.6
banner.FLASH_TIME = 0.12
banner.LEAVE = 0.25
banner.GATHER = 0.1
banner.QUEUE_MAX = 4
banner.REWARD_LINGER = 5
banner.ZONE_ENTER = 0.5
banner.ZONE_ZOOM = 1.04
banner.ZONE_LEAVE = 1
banner.AREA_HOLD = 2
banner.DUTY_DELAY = 1.5
banner.DUTY_RESET = 900
banner.ENCOUNTERS_MAX = 32
banner.DUTY_KINDS = { party = true, raid = true }

banner.PLACE_CAP = 0.05
banner.AREA_CAP = 0.028
banner.REGION_CAP = 0.014
banner.SUB_CAP = 0.022
banner.DETAIL_CAP = 0.022
banner.PVP_LINE = 0.02
banner.GAP = 0.008
banner.RULE = 0.0014
banner.RULE_DROP = 0.3
banner.DETAIL_RISE = 0.2

banner.BANDS = {
    { above = 0.8, color = { 0.94, 0.86, 0.6 } },
    { above = 0.5, color = { 0.8, 0.65, 0.33 } },
    { above = 0.14, color = { 0.63, 0.46, 0.2 } },
    { color = { 0.77, 0.6, 0.29 } },
}
banner.RIMS = {
    { dx = -0.009, dy = 0.009, color = { 1, 0.96, 0.84, 1 } },
    { dx = 0.007, dy = -0.007, color = { 0.18, 0.11, 0.04, 0.95 } },
}
banner.HALO_COPIES = 8
banner.HALO = {
    { radius = 0.012, color = { 0.27, 0.18, 0.08, 0.5 } },
    { radius = 0.03, color = { 0.31, 0.2, 0.08, 0.22 } },
    { radius = 0.055, color = { 0.31, 0.2, 0.08, 0.09 } },
}
banner.PVP_SHADES = { 1.25, 1, 0.78, 0.92 }
banner.RULE_SHADOW = { 0.15, 0.1, 0.03, 0.6 }
banner.DIAMOND_HEIGHT = 0.375
banner.DIAMOND_INK = 1.35
banner.DIAMOND_RISE = 0.245
banner.DIAMONDS_MAX = 8

banner.JUPITER_CAP_A = { advance = 0.762, height = 0.768 }
banner.JUPITER_SMALL_A = { advance = 0.64, height = 0.672 }
banner.FACES = {
    {
        file = banner.JUPITER_FILE, ascender = 0.768, cap = 0.768,
        map = {
            ["\98"] = "\238\130\156", ["\99"] = "\238\130\157", ["\100"] = "\238\130\158", ["\101"] = "\238\130\159",
            ["\102"] = "\238\130\160", ["\103"] = "\238\130\161", ["\104"] = "\238\130\162", ["\105"] = "\238\130\163",
            ["\106"] = "\238\130\164", ["\107"] = "\238\130\165", ["\108"] = "\238\130\166", ["\109"] = "\238\130\167",
            ["\110"] = "\238\130\168", ["\111"] = "\238\130\169", ["\112"] = "\238\130\170", ["\113"] = "\238\130\171",
            ["\114"] = "\238\130\172", ["\115"] = "\238\130\173", ["\116"] = "\238\130\174", ["\117"] = "\238\130\175",
            ["\118"] = "\238\130\176", ["\119"] = "\238\130\177", ["\120"] = "\238\130\178", ["\121"] = "\238\130\179",
            ["\122"] = "\238\130\180", ["\194\181"] = "\238\130\190", ["\195\159"] = "\238\130\191",
            ["\195\160"] = "\238\131\128", ["\195\161"] = "\238\131\129", ["\195\162"] = "\238\131\130",
            ["\195\163"] = "\238\131\131", ["\195\164"] = "\238\131\132", ["\195\165"] = "\238\131\133",
            ["\195\166"] = "\238\131\134", ["\195\167"] = "\238\131\135", ["\195\168"] = "\238\131\136",
            ["\195\169"] = "\238\131\137", ["\195\170"] = "\238\131\138", ["\195\171"] = "\238\131\139",
            ["\195\172"] = "\238\131\140", ["\195\173"] = "\238\131\141", ["\195\174"] = "\238\131\142",
            ["\195\175"] = "\238\131\143", ["\195\176"] = "\238\131\144", ["\195\177"] = "\238\131\145",
            ["\195\178"] = "\238\131\146", ["\195\179"] = "\238\131\147", ["\195\180"] = "\238\131\148",
            ["\195\181"] = "\238\131\149", ["\195\182"] = "\238\131\150", ["\195\184"] = "\238\131\151",
            ["\195\185"] = "\238\131\152", ["\195\186"] = "\238\131\153", ["\195\187"] = "\238\131\154",
            ["\195\188"] = "\238\131\155", ["\195\189"] = "\238\131\156", ["\195\190"] = "\238\131\157",
            ["\195\191"] = "\238\131\158", ["\196\129"] = "\238\131\164", ["\196\131"] = "\238\131\161",
            ["\196\133"] = "\238\131\165", ["\196\135"] = "\238\131\167", ["\196\137"] = "\238\131\169",
            ["\196\139"] = "\238\131\170", ["\196\141"] = "\238\131\168", ["\196\143"] = "\238\131\172",
            ["\196\145"] = "\238\131\173", ["\196\147"] = "\238\131\178", ["\196\151"] = "\238\131\177",
            ["\196\153"] = "\238\131\180", ["\196\155"] = "\238\131\176", ["\196\157"] = "\238\131\187",
            ["\196\159"] = "\238\131\186", ["\196\161"] = "\238\131\189", ["\196\163"] = "\238\131\188",
            ["\196\165"] = "\238\131\191", ["\196\167"] = "\238\131\190", ["\196\169"] = "\238\132\134",
            ["\196\171"] = "\238\132\128", ["\196\175"] = "\238\132\129", ["\196\177"] = "\238\130\147",
            ["\196\181"] = "\238\132\135", ["\196\183"] = "\238\132\137", ["\196\184"] = "\238\132\138",
            ["\196\186"] = "\238\132\139", ["\196\188"] = "\238\132\142", ["\196\190"] = "\238\132\141",
            ["\197\130"] = "\238\130\150", ["\197\132"] = "\238\132\143", ["\197\134"] = "\238\132\145",
            ["\197\136"] = "\238\132\144", ["\197\139"] = "\238\131\179", ["\197\141"] = "\238\132\148",
            ["\197\145"] = "\238\132\147", ["\197\147"] = "\238\130\186", ["\197\149"] = "\238\132\156",
            ["\197\151"] = "\238\132\158", ["\197\153"] = "\238\132\157", ["\197\155"] = "\238\132\160",
            ["\197\157"] = "\238\132\162", ["\197\159"] = "\238\132\161", ["\197\161"] = "\238\130\185",
            ["\197\163"] = "\238\132\168", ["\197\165"] = "\238\132\167", ["\197\167"] = "\238\132\166",
            ["\197\169"] = "\238\132\187", ["\197\171"] = "\238\132\173", ["\197\173"] = "\238\132\171",
            ["\197\175"] = "\238\132\186", ["\197\177"] = "\238\132\172", ["\197\179"] = "\238\132\181",
            ["\197\181"] = "\238\132\189", ["\197\183"] = "\238\133\129", ["\197\186"] = "\238\133\131",
            ["\197\188"] = "\238\133\132", ["\197\190"] = "\238\130\151", ["\200\153"] = "\238\132\163",
            ["\97"] = "\238\132\140", ["\65"] = "\238\128\128", ["\195\129"] = "\238\128\132",
            ["\195\130"] = "\238\128\134", ["\195\132"] = "\238\128\136", ["\195\128"] = "\238\128\138",
            ["\195\133"] = "\238\128\140", ["\195\131"] = "\238\128\142", ["\78"] = "\238\128\181",
        },
        diamonds = {
            ["\65"] = banner.JUPITER_CAP_A, ["\195\129"] = banner.JUPITER_CAP_A, ["\195\130"] = banner.JUPITER_CAP_A,
            ["\195\132"] = banner.JUPITER_CAP_A, ["\195\128"] = banner.JUPITER_CAP_A,
            ["\195\133"] = banner.JUPITER_CAP_A, ["\195\131"] = banner.JUPITER_CAP_A,
            ["\97"] = banner.JUPITER_SMALL_A,
        },
    },
    { file = banner.CINZEL_FILE, ascender = 0.976, cap = 0.7 },
}
banner.PLAIN_FACE = { ascender = 0.8, cap = 0.7 }
banner.PVP_COLORS = {
    sanctuary = { 0.55, 0.8, 0.92 },
    friendly = { 0.55, 0.85, 0.55 },
    contested = { 0.95, 0.72, 0.32 },
    hostile = { 0.93, 0.36, 0.3 },
    arena = { 0.93, 0.36, 0.3 },
    combat = { 0.93, 0.36, 0.3 },
}
banner.SAMPLE = { quest = tr("A Threat Within"), level = 2, zone = tr("Stranglethorn Vale"), area = tr("Booty Bay"),
    region = tr("Eastern Kingdoms"), pvp = "contested" }
banner.PANEL = { pad = 16, zoom = 1, slack = 1.03 }
banner.MAP_DEPTH = 8
banner.DAYLIGHT_PATHS = { "zoneTitle", "levelUp" }
banner.DAYLIGHT_NAMES = { zoneTitle = tr("zone title"), levelUp = tr("level-up banner") }

banner.MOMENTS = {
    { key = "questAccept", setting = "bannerQuestAccept", art = "accept", rank = 5,
        horizon = "presenceQuestAccept", horizonGroup = "presenceQuestEvents" },
    { key = "questComplete", setting = "bannerQuestComplete", art = "complete", rank = 3,
        horizon = "presenceQuestComplete", horizonGroup = "presenceQuestEvents" },
    { key = "levelUp", setting = "bannerLevelUp", art = "levelUp", rank = 4, game = true, daylight = "levelUp",
        horizon = "presenceLevelUp" },
    { key = "dutyStart", setting = "bannerDutyStart", art = "commenced", rank = 1 },
    { key = "dutyComplete", setting = "bannerDutyComplete", art = "dutyComplete", rank = 2 },
    { key = "dutyFailed", setting = "bannerDutyFailed", art = "dutyFailed", rank = 2 },
    { key = "zone", setting = "bannerZone", game = true, daylight = "zoneTitle", horizon = "presenceZoneChange" },
    { key = "area", setting = "bannerArea", game = true, daylight = "zoneTitle", horizon = "presenceSubzoneChange",
        horizonGroup = "presenceZoneChange" },
}

banner.byKey = {}
for _, m in ipairs(banner.MOMENTS) do
    banner.byKey[m.key] = m
end

banner.GOLD = {}
for i, band in ipairs(banner.BANDS) do
    banner.GOLD[i] = band.color
end

banner.PVP_GOLD = {}
for kind, color in pairs(banner.PVP_COLORS) do
    local shades = {}
    for i, k in ipairs(banner.PVP_SHADES) do
        shades[i] = { math.min(1, color[1] * k), math.min(1, color[2] * k), math.min(1, color[3] * k) }
    end
    banner.PVP_GOLD[kind] = shades
end

banner.queue = {}
banner.gathering = false
banner.blanked = false
banner.zoneAt = nil
banner.lastZone = nil
banner.lastSub = nil
banner.rewardTitle = nil
banner.rewardAt = -math.huge
banner.dutyMap = nil
banner.dutyLeft = nil
banner.dutyDone = false
banner.finalEncounter = nil

local function plainText(value)
    if type(value) ~= "string" or xiv.isSecret(value) or value == "" then
        return nil
    end
    return value
end

local function easeOut(p)
    local rest = 1 - p
    return 1 - rest * rest * rest
end

local function lerp(a, b, t)
    return a + (b - a) * t
end

local function setFont(fs, path, size)
    if not xiv.loadFont(path) then
        path = STANDARD_TEXT_FONT
    end
    fs:SetFont(path, size, "")
end

local function textLayer(parent, layer)
    local fs = parent:CreateFontString(nil, layer)
    fs:SetJustifyH("LEFT")
    return fs
end

local function layer(g)
    local frame = CreateFrame("Frame", nil, g)
    frame:SetAllPoints(g)
    frame:EnableMouse(false)
    return frame
end

local function newGilt(parent)
    local g = CreateFrame("Frame", nil, parent)
    g:EnableMouse(false)

    local text = layer(g)
    text.halo = {}
    for _ = 1, #banner.HALO * banner.HALO_COPIES do
        text.halo[#text.halo + 1] = textLayer(text, "BACKGROUND")
    end
    text.rims = {}
    for i = 1, #banner.RIMS do
        text.rims[i] = textLayer(text, "ARTWORK")
    end
    text.bands = {}
    for i = 1, #banner.BANDS do
        local clip = CreateFrame("Frame", nil, text)
        clip:SetClipsChildren(true)
        text.bands[i] = { clip = clip, text = textLayer(clip, "OVERLAY") }
    end
    text.probe = textLayer(text, "BACKGROUND")
    text.probe:Hide()
    text.diamonds = {}
    g.text = text

    local art = layer(g)
    art.bodies = {}
    art.glows = {}
    g.art = art

    g.ascent = 0
    g.cap = 0
    return g
end

local function faceFor(path)
    for _, face in ipairs(banner.FACES) do
        if face.file == path then
            return face
        end
    end
    return banner.PLAIN_FACE
end

local function titleFont()
    local lsm = xiv.sharedMedia()
    if not lsm then
        return banner.CINZEL_FILE
    end
    local name = xiv.setting("bannerFont")
    if name ~= "" then
        local path = lsm:Fetch("font", name, true)
        if path then
            return path
        end
    end
    if xiv.LOCALE_FONT then
        return xiv.LOCALE_FONT
    end
    for _, choice in ipairs(banner.FONTS) do
        local path = lsm:Fetch("font", choice, true)
        if path then
            return path
        end
    end
    return banner.CINZEL_FILE
end

local glyphs = {}
local marks = {}
local markInfo = {}

local function mapText(face, text)
    local map = face.map
    if not map then
        return text, 0
    end
    local n = 0
    local count = 0
    for letter in string.gmatch(text, banner.UTF8) do
        n = n + 1
        glyphs[n] = map[letter] or letter
        local info = face.diamonds[letter]
        if info and count < banner.DIAMONDS_MAX then
            count = count + 1
            marks[count] = n
            markInfo[count] = info
        end
    end
    return table.concat(glyphs, "", 1, n), count
end

local function setText(fs, g, path, size, text, color, x, y)
    setFont(fs, path, size)
    fs:SetText(text)
    fs:SetTextColor(color[1], color[2], color[3], color[4] or 1)
    fs:ClearAllPoints()
    fs:SetPoint("TOPLEFT", g, "TOPLEFT", x, y)
end

local function nudge(value)
    if value < 0 then
        return math.min(-1, value)
    end
    return math.max(1, value)
end

local function setBands(g, face, size, line)
    local text = g.text
    local baseline = face.ascender * size
    local top = size
    for i, band in ipairs(text.bands) do
        local bottom = -(line + size)
        local above = banner.BANDS[i].above
        if above then
            bottom = -(baseline - above * face.cap * size)
        end
        band.clip:ClearAllPoints()
        band.clip:SetPoint("TOPLEFT", g, "TOPLEFT", -size, top)
        band.clip:SetPoint("BOTTOMRIGHT", g, "TOPRIGHT", size, bottom)
        top = bottom
    end
end

local function diamondAt(text, index)
    local diamond = text.diamonds[index]
    if diamond then
        return diamond
    end
    local d = banner.DIAMOND
    diamond = text:CreateTexture(nil, "OVERLAY")
    diamond:SetTexture(banner.ATLAS)
    diamond:SetTexCoord(d[1] / banner.ATLAS_WIDTH, (d[1] + d[3]) / banner.ATLAS_WIDTH, d[2] / banner.ATLAS_HEIGHT,
        (d[2] + d[4]) / banner.ATLAS_HEIGHT)
    text.diamonds[index] = diamond
    return diamond
end

local function setDiamonds(g, face, path, size, count, tint)
    local text = g.text
    local d = banner.DIAMOND
    local baseline = face.ascender * size
    if count > 0 then
        setFont(text.probe, path, size)
    end
    for i = 1, count do
        local info = markInfo[i]
        text.probe:SetText(table.concat(glyphs, "", 1, marks[i]))
        local x = text.probe:GetStringWidth() - info.advance * size / 2
        local height = info.height * size * banner.DIAMOND_HEIGHT * banner.DIAMOND_INK
        local diamond = diamondAt(text, i)
        diamond:SetSize(height * d[3] / d[4], height)
        diamond:ClearAllPoints()
        diamond:SetPoint("CENTER", g, "TOPLEFT", x, banner.DIAMOND_RISE * info.height * size - baseline)
        diamond:SetDesaturated(tint ~= nil)
        if tint then
            diamond:SetVertexColor(tint[1], tint[2], tint[3])
        else
            diamond:SetVertexColor(1, 1, 1)
        end
        diamond:Show()
    end
    for i = count + 1, #text.diamonds do
        text.diamonds[i]:Hide()
    end
end

local function setLayers(g, words, path, cap, colors, tint)
    local text = g.text
    local face = faceFor(path)
    local shown, count = mapText(face, words)
    local size = cap / face.cap

    local index = 0
    for _, ring in ipairs(banner.HALO) do
        local radius = math.max(1, ring.radius * size)
        for i = 1, banner.HALO_COPIES do
            index = index + 1
            local angle = 2 * math.pi * (i - 0.5) / banner.HALO_COPIES
            setText(text.halo[index], g, path, size, shown, ring.color, radius * math.cos(angle),
                radius * math.sin(angle))
        end
    end
    for i, rim in ipairs(banner.RIMS) do
        setText(text.rims[i], g, path, size, shown, rim.color, nudge(rim.dx * size), nudge(rim.dy * size))
    end
    for i, band in ipairs(text.bands) do
        setText(band.text, g, path, size, shown, colors[i], 0, 0)
    end

    local probe = text.bands[1].text
    local line = probe:GetStringHeight()
    g:SetSize(probe:GetStringWidth(), line)
    setBands(g, face, size, line)
    setDiamonds(g, face, path, size, count, tint)
    g.ascent = face.ascender * size
    g.cap = cap
    text:Show()
    g.art:Hide()
end

local scriptCells = {}
local scriptGaps = {}
local scriptLarge = 0

local function readSheets(sheets, folder)
    sheets.across = math.floor(banner.SCRIPT_SHEET / sheets.cell)
    sheets.files = {}
    for i = 1, #sheets.heights do
        sheets.files[i] = folder .. sheets.file .. i
    end
end

local function readScript(locale)
    local script = xiv.TITLE_SCRIPTS[locale]
    if not script then
        return nil
    end

    local n = 0
    for letter in string.gmatch(script.letters, banner.UTF8) do
        n = n + 1
        scriptCells[letter] = n
    end
    scriptGaps[banner.SCRIPT_SPREAD] = { advance = script.spread }
    scriptLarge = script.large.count

    local folder = banner.SCRIPT_FILES .. locale .. "\\"
    readSheets(script.large.body, folder)
    readSheets(script.large.glow, folder)
    readSheets(script.small.body, folder)
    readSheets(script.small.glow, folder)
    return script
end

local script = readScript(GetLocale())

local glyphRun = {}
local glyphX = {}
local cellRun = {}

local function layGlyphs(words)
    local data = xiv.TITLE_GLYPHS
    local n = 0
    local x = 0
    local last = 0
    local previous = nil
    for letter in string.gmatch(words, banner.UTF8) do
        local cell = scriptCells[letter] or 0
        local glyph = data.glyphs[letter] or scriptGaps[letter]
        if (cell == 0 and not glyph) or n >= banner.GLYPHS_MAX then
            return nil, 0, 0
        end
        if previous then
            x = x + (data.kern[previous .. letter] or 0)
        end
        n = n + 1
        glyphRun[n] = glyph
        cellRun[n] = cell
        glyphX[n] = x
        if cell > 0 then
            x = x + script.advance
            last = math.max(last, cell)
        else
            x = x + glyph.advance
        end
        previous = letter
    end
    return n, x, last
end

local function piece(art, pool, index, drawLayer)
    local texture = pool[index]
    if texture then
        return texture
    end
    texture = art:CreateTexture(nil, drawLayer)
    pool[index] = texture
    return texture
end

local function placePart(art, texture, file, left, top, w, h, width, height, grow, x, y, tint)
    texture:SetTexture(file)
    texture:SetTexCoord(left / width, (left + w) / width, top / height, (top + h) / height)
    texture:SetSize(w * grow, h * grow)
    texture:ClearAllPoints()
    texture:SetPoint("TOPLEFT", art, "TOPLEFT", x, y)
    texture:SetDesaturated(tint ~= nil)
    if tint then
        texture:SetVertexColor(tint[1], tint[2], tint[3])
    else
        texture:SetVertexColor(1, 1, 1)
    end
    texture:Show()
end

local function placePiece(art, texture, rect, file, width, height, grow, k, x, ascent, tint)
    if not rect then
        texture:Hide()
        return
    end
    placePart(art, texture, file, rect[1], rect[2], rect[3], rect[4], width, height, grow, x + rect[5] * k,
        rect[6] * k - ascent, tint)
end

local function placeCell(art, texture, sheets, cell, k, x, ascent, tint)
    local side = sheets.cell
    local across = sheets.across
    local sheet = math.floor((cell - 1) / (across * across))
    local at = cell - 1 - sheet * across * across
    placePart(art, texture, sheets.files[sheet + 1], at % across * side, math.floor(at / across) * side, side, side,
        banner.SCRIPT_SHEET, sheets.heights[sheet + 1], sheets.scale * k, x + sheets.x * k, sheets.y * k - ascent, tint)
end

local function setGlyphs(g, words, cap, tint)
    local n, width, last = layGlyphs(words)
    if not n then
        return false
    end
    local data = xiv.TITLE_GLYPHS
    local name = "large"
    if cap <= banner.SMALL_GLYPHS or last > scriptLarge then
        name = "small"
    end
    local size = data.sizes[name]
    local glowKey = banner.GLOW_KEYS[name]
    local k = cap / size.cap
    local art = g.art

    for i = 1, n do
        local glyph = glyphRun[i]
        local cell = cellRun[i]
        local x = glyphX[i] * cap
        local glow = piece(art, art.glows, i, "BACKGROUND")
        local body = piece(art, art.bodies, i, "ARTWORK")
        if cell > 0 then
            local sheets = script[name]
            placeCell(art, glow, sheets.glow, cell, cap / sheets.cap, x, cap, nil)
            placeCell(art, body, sheets.body, cell, cap / sheets.cap, x, cap, tint)
        else
            placePiece(art, glow, glyph[glowKey], banner.GLOW_FILES[name], size.glowWidth, size.glowHeight,
                data.glowScale * k, k, x, cap, nil)
            placePiece(art, body, glyph[name], banner.GLYPH_FILES[name], size.width, size.height, k, k, x, cap, tint)
        end
    end
    for i = n + 1, #art.bodies do
        art.bodies[i]:Hide()
        art.glows[i]:Hide()
    end

    g:SetSize(width * cap, cap * (1 + banner.GLYPH_DESCENT))
    g.ascent = cap
    g.cap = cap
    art:Show()
    g.text:Hide()
    return true
end

local function setGilt(g, words, path, cap, colors, tint)
    if xiv.setting("bannerFont") == "" and setGlyphs(g, words, cap, tint) then
        return
    end
    setLayers(g, words, path, cap, colors, tint)
end

local function spaced(text)
    local letters = {}
    local gap = " "
    for letter in string.gmatch(text, banner.UTF8) do
        if scriptCells[letter] then
            gap = banner.SCRIPT_SPREAD
        end
        if letter == " " then
            letters[#letters + 1] = "  "
        else
            letters[#letters + 1] = letter
        end
    end
    return table.concat(letters, gap)
end

local function baselineOf(g)
    return g.ascent
end

local function placeHolder(holder, percent)
    holder:ClearAllPoints()
    holder:SetPoint("CENTER", UIParent, "TOP", 0, -UIParent:GetHeight() * percent / 100)
end

local function stop(channel)
    channel.state = "hidden"
    channel.sample = nil
    channel.holder:SetScript("OnUpdate", nil)
    channel.holder:Hide()
end

local function step(channel, elapsed)
    channel.elapsed = channel.elapsed + elapsed
    if channel.state == "enter" then
        local p = math.min(1, channel.elapsed / channel.enter)
        local e = easeOut(p)
        channel.frame:SetAlpha(e)
        channel.frame:SetScale(lerp(channel.zoom, 1, e))
        if p >= 1 then
            channel.state = "hold"
            channel.elapsed = 0
        end
        return
    end
    if channel.state == "hold" then
        if channel.flash then
            channel.flash:SetAlpha(banner.FLASH * math.max(0, 1 - channel.elapsed / banner.FLASH_TIME))
        end
        if channel.elapsed >= channel.hold then
            channel.state = "leave"
            channel.elapsed = 0
        end
        return
    end
    local p = math.min(1, channel.elapsed / channel.leave)
    channel.frame:SetAlpha(1 - p)
    if p >= 1 then
        stop(channel)
        channel.done()
    end
end

local function newChannel(name, enter, zoom, leave)
    local holder = CreateFrame("Frame", name, UIParent)
    holder:SetSize(1, 1)
    holder:SetFrameStrata("HIGH")
    holder:EnableMouse(false)
    holder:Hide()

    local frame = CreateFrame("Frame", nil, holder)
    frame:SetPoint("CENTER", holder, "CENTER")
    frame:SetSize(1, 1)

    local channel = { holder = holder, frame = frame, state = "hidden", elapsed = 0, hold = 0, enter = enter,
        zoom = zoom, leave = leave }
    channel.step = function(_, elapsed)
        step(channel, elapsed)
    end
    return channel
end

local function begin(channel, hold)
    channel.state = "enter"
    channel.elapsed = 0
    channel.hold = hold
    channel.frame:SetAlpha(0)
    channel.frame:SetScale(channel.zoom)
    if channel.flash then
        channel.flash:SetAlpha(0)
    end
    channel.holder:Show()
    channel.holder:SetScript("OnUpdate", channel.step)
end

local function settle(channel, hold)
    if channel.state == "enter" then
        channel.hold = hold
        return
    end
    channel.state = "hold"
    channel.elapsed = banner.FLASH_TIME
    channel.hold = hold + banner.FLASH_TIME
    channel.frame:SetAlpha(1)
    channel.frame:SetScale(1)
end

local function dressScreen(view)
    local frame = view.frame
    view.art = frame:CreateTexture(nil, "ARTWORK")
    view.art:SetAllPoints(frame)
    view.art:SetTexture(banner.LETTERS)
    view.detail = newGilt(frame)
end

local function dressZone(view)
    local frame = view.frame
    view.place = newGilt(frame)
    view.region = newGilt(frame)
    view.thick = 0
    view.rule = frame:CreateTexture(nil, "ARTWORK")
    view.ruleShadow = frame:CreateTexture(nil, "BORDER")
    view.ruleShadow:SetPoint("TOPLEFT", view.rule, "BOTTOMLEFT")
    view.ruleShadow:SetPoint("TOPRIGHT", view.rule, "BOTTOMRIGHT")
    view.ruleShadow:SetColorTexture(banner.RULE_SHADOW[1], banner.RULE_SHADOW[2], banner.RULE_SHADOW[3], banner.RULE_SHADOW[4])
    view.sub = newGilt(frame)
    view.pvp = frame:CreateFontString(nil, "OVERLAY")
    view.pvp:SetShadowColor(0, 0, 0, 0.8)
    view.pvp:SetShadowOffset(1, -1)
end

local function pickLetters()
    local locale = GetLocale()
    locale = locale == "esMX" and "esES" or locale
    local widths = banner.LETTER_WIDTHS[locale]
    if not widths then
        return
    end
    banner.LETTERS = xiv.MEDIA .. "Textures\\Banners_" .. locale
    for key, row in pairs(banner.LETTER_ROWS) do
        banner.ART[key] = { 0, row[1], widths[key], row[2], row[3], row[4] }
    end
end

pickLetters()

local screen = newChannel("XIVForeverBanner", banner.ENTER, banner.ENTER_SCALE, banner.LEAVE)
banner.screen = screen
dressScreen(screen)
screen.flash = screen.frame:CreateTexture(nil, "OVERLAY")
screen.flash:SetAllPoints(screen.frame)
screen.flash:SetTexture(banner.LETTERS)
screen.flash:SetBlendMode("ADD")
screen.flash:SetAlpha(0)

local zone = newChannel("XIVForeverZoneTitle", banner.ZONE_ENTER, banner.ZONE_ZOOM, banner.ZONE_LEAVE)
banner.zone = zone
dressZone(zone)
zone.done = function() end

local function horizonOn(m)
    local suite = rawget(_G, "HorizonSuite")
    if not m.horizon or type(suite) ~= "table" or type(suite.Presence) ~= "table" then
        return false
    end
    if xiv.ask(suite.IsModuleEnabled, suite, "presence") ~= true then
        return false
    end
    return xiv.ask(suite.Presence.IsTypeEnabled, m.horizon, m.horizonGroup, true) == true
end

function banner.rival(m)
    if m.daylight and not xiv.daylightHeld("QoL", m.daylight) and xiv.daylightSetting("QoL", m.daylight) == true then
        return "DaylightUI"
    end
    if horizonOn(m) then
        return "Horizon Suite"
    end
    return nil
end

function banner.mode(m)
    return xiv.setting(m.setting)
end

local function live(m)
    return xiv.setting("banners") and banner.mode(m) ~= "game" and not banner.rival(m)
end

function banner.shows(m)
    return live(m) and banner.mode(m) == "ffxiv"
end

function banner.hidesGame(m)
    return m.game == true and live(m)
end

local function wantsHold(path)
    if not xiv.setting("banners") then
        return false
    end
    for _, m in ipairs(banner.MOMENTS) do
        if m.daylight == path and banner.mode(m) ~= "game" then
            return true
        end
    end
    return false
end

function banner.syncDaylight()
    for _, path in ipairs(banner.DAYLIGHT_PATHS) do
        xiv.holdDaylight("QoL", path, false, wantsHold(path))
    end
end

local function levelToast(manager)
    local toast = manager.currentDisplayingToast
    local info = type(toast) == "table" and toast.toastInfo
    return type(info) == "table" and info.eventType == Enum.EventToastEventType.LevelUp
end

function banner.checkToast()
    local manager = EventToastManagerFrame
    local want = manager:IsShown() and banner.hidesGame(banner.byKey.levelUp) and levelToast(manager)
    if want then
        manager:SetAlpha(0)
    end
    if want == banner.blanked then
        return
    end
    banner.blanked = want
    manager:EnableMouse(not want)
    if not want then
        manager:SetAlpha(1)
    end
end

banner.toastWatch = CreateFrame("Frame")

function banner.watchToast()
    local want = EventToastManagerFrame:IsShown() and banner.hidesGame(banner.byKey.levelUp)
    if want then
        banner.toastWatch:SetScript("OnUpdate", banner.checkToast)
        return
    end
    banner.toastWatch:SetScript("OnUpdate", nil)
end

local function setPart(texture, part)
    texture:SetTexCoord(part[1] / banner.ATLAS_WIDTH, (part[1] + part[3]) / banner.ATLAS_WIDTH,
        part[2] / banner.ATLAS_HEIGHT, (part[2] + part[4]) / banner.ATLAS_HEIGHT)
end

local function drawScreen(view, m, detail)
    local part = banner.ART[m.art]
    local scale = banner.SCREEN * xiv.setting("bannerSize") / 100
    local k = scale / banner.SCREEN / (banner.HIGH_RES * part[6]) * part[5]
    local width, height = part[3] * k, part[4] * k
    view.frame:SetSize(width, height)
    setPart(view.art, part)

    view.width = width
    view.top = height / 2
    view.bottom = -height / 2

    detail = xiv.setting("bannerDetail") and detail or nil
    view.detail:SetShown(detail ~= nil)
    if not detail then
        return
    end
    setGilt(view.detail, detail, titleFont(), banner.DETAIL_CAP * scale, banner.GOLD, nil)
    view.detail:ClearAllPoints()
    view.detail:SetPoint("TOP", view.frame, "BOTTOM", 0, height * banner.DETAIL_RISE)
    view.width = math.max(width, view.detail:GetWidth())
    view.bottom = math.min(view.bottom, height * (banner.DETAIL_RISE - 0.5) - view.detail:GetHeight())
end

local function layoutScreen(item)
    drawScreen(screen, item.moment, item.detail)
    placeHolder(screen.holder, xiv.setting("bannerY"))
end

local function playScreen(item)
    setPart(screen.flash, banner.ART[item.moment.art])

    screen.item = item
    screen.sample = item.sample
    layoutScreen(item)
    begin(screen, xiv.setting("bannerHold"))
end

local function nextScreen()
    local item = table.remove(banner.queue, 1)
    if not item then
        return
    end
    playScreen(item)
end

screen.done = nextScreen

function banner.push(m, detail)
    if not banner.shows(m) then
        return
    end
    local queue = banner.queue
    if #queue >= banner.QUEUE_MAX then
        return
    end

    local at = #queue + 1
    for i, item in ipairs(queue) do
        if item.moment.rank > m.rank then
            at = i
            break
        end
    end
    table.insert(queue, at, { moment = m, detail = detail })

    if screen.state ~= "hidden" or banner.gathering then
        return
    end
    banner.gathering = true
    C_Timer.After(banner.GATHER, function()
        banner.gathering = false
        if screen.state == "hidden" then
            nextScreen()
        end
    end)
end

local function clearQueue()
    local queue = banner.queue
    for i = #queue, 1, -1 do
        queue[i] = nil
    end
end

function banner.refresh()
    banner.syncDaylight()
    banner.checkToast()
    banner.watchToast()
    if xiv.setting("banners") then
        return
    end
    clearQueue()
    stop(screen)
    stop(zone)
end

function banner.changed()
    for _, path in ipairs(banner.DAYLIGHT_PATHS) do
        xiv.forgetYield("QoL", path)
    end
    banner.refresh()
end

function banner.note(key)
    local m = banner.byKey[key]
    local rival = banner.rival(m)
    if rival == "DaylightUI" then
        return tr("DaylightUI shows its own %1, so this one steps aside. Change a setting here to take over again, or turn"
            .. " DaylightUI's off in DaylightUI > QoL.", banner.DAYLIGHT_NAMES[m.daylight])
    end
    if rival == "Horizon Suite" then
        return tr("Horizon Suite's Presence shows its own banner here, so this one steps aside. Turn that banner off in Horizon Suite > Presence to see this one.")
    end
    if m.daylight and xiv.daylightHeld("QoL", m.daylight) then
        return tr("DaylightUI's %1 is hidden while this isn't set to Default. Your DaylightUI settings stay as they are.",
            banner.DAYLIGHT_NAMES[m.daylight])
    end
    return nil
end

local function continent()
    if xiv.ask(IsInInstance) == true then
        return nil
    end
    local map = xiv.ask(C_Map.GetBestMapForUnit, "player")
    for _ = 1, banner.MAP_DEPTH do
        if not map then
            return nil
        end
        local info = xiv.ask(C_Map.GetMapInfo, map)
        if type(info) ~= "table" then
            return nil
        end
        if info.mapType == Enum.UIMapType.Continent then
            return plainText(info.name)
        end
        map = info.parentMapID
    end
    return nil
end

local function pvpName(kind, faction)
    if kind == "sanctuary" then
        return SANCTUARY_TERRITORY
    end
    if kind == "arena" then
        return FREE_FOR_ALL_TERRITORY
    end
    if kind == "contested" then
        return CONTESTED_TERRITORY
    end
    if kind == "combat" then
        return COMBAT_ZONE
    end
    if plainText(faction) then
        return string.format(FACTION_CONTROLLED_TERRITORY, faction)
    end
    return nil
end

local function pvpZone()
    local ok, kind, isSub, faction = pcall(C_PvP.GetZonePVPInfo)
    if not ok or type(kind) ~= "string" or xiv.isSecret(kind) then
        return nil, nil, false
    end
    return pvpName(kind, faction), kind, isSub == true or kind == "combat"
end

local function capTopOf(g)
    return g.ascent - g.cap
end

local function fitRule(view)
    local thick = xiv.Layout.line(view.thick, xiv.Layout.pixels(view.frame:GetParent()))
    view.rule:SetHeight(thick)
    view.ruleShadow:SetHeight(thick)
end

local function layoutRegion(view, region, path, scale, colors, tint, gap)
    view.region:SetShown(region ~= nil)
    view.rule:SetShown(region ~= nil)
    view.ruleShadow:SetShown(region ~= nil)
    if not region then
        return
    end

    local cap = banner.REGION_CAP * scale
    local rule = view.place.cap / 2 + gap
    setGilt(view.region, spaced(region), path, cap, colors, tint)
    view.top = rule + banner.RULE_DROP * cap + baselineOf(view.region)
    view.region:ClearAllPoints()
    view.region:SetPoint("TOP", view.frame, "CENTER", 0, view.top)

    local width = view.region:GetWidth() + 2 * cap
    local color = colors[2]
    view.rule:SetColorTexture(color[1], color[2], color[3], 1)
    view.rule:SetWidth(width)
    view.thick = banner.RULE * scale
    fitRule(view)
    view.rule:ClearAllPoints()
    view.rule:SetPoint("CENTER", view.frame, "CENTER", 0, rule)
    view.width = math.max(view.width, width)
end

local function layoutSub(view, sub, baseline, path, scale, colors, tint, gap)
    view.sub:SetShown(sub ~= nil)
    if not sub then
        return baseline
    end
    setGilt(view.sub, sub, path, banner.SUB_CAP * scale, colors, tint)
    local top = baseline - 2 * gap + capTopOf(view.sub)
    view.sub:ClearAllPoints()
    view.sub:SetPoint("TOP", view.frame, "CENTER", 0, top)
    view.width = math.max(view.width, view.sub:GetWidth())
    view.bottom = top - view.sub:GetHeight()
    return top - baselineOf(view.sub)
end

local function layoutPvP(view, text, kind, baseline, scale, gap)
    view.pvp:SetShown(text ~= nil)
    if not text then
        return
    end
    local color = banner.PVP_COLORS[kind] or banner.GOLD[1]
    local top = baseline - 2 * gap
    setFont(view.pvp, banner.TEXT_FONT, banner.PVP_LINE * scale)
    view.pvp:SetText(text)
    view.pvp:SetTextColor(color[1], color[2], color[3], 1)
    view.pvp:ClearAllPoints()
    view.pvp:SetPoint("TOP", view.frame, "CENTER", 0, top)
    view.width = math.max(view.width, view.pvp:GetStringWidth())
    view.bottom = top - view.pvp:GetStringHeight()
end

local function layoutZone(view, zoneText, sub, area, region, pvpText, kind, pvpSub)
    local scale = banner.SCREEN * xiv.setting("bannerZoneSize") / 100
    local path = titleFont()
    local gap = banner.GAP * scale

    local colors = banner.GOLD
    local tint = nil
    if xiv.setting("bannerZoneColor") == "pvp" and banner.PVP_GOLD[kind] then
        colors = banner.PVP_GOLD[kind]
        tint = banner.PVP_COLORS[kind]
    end

    local cap = banner.PLACE_CAP * scale
    local name = zoneText
    if area then
        cap = banner.AREA_CAP * scale
        name = sub
    end
    setGilt(view.place, name, path, cap, colors, tint)
    local top = capTopOf(view.place) + cap / 2
    view.place:ClearAllPoints()
    view.place:SetPoint("TOP", view.frame, "CENTER", 0, top)
    view.width = view.place:GetWidth()
    view.top = top
    view.bottom = top - view.place:GetHeight()

    layoutRegion(view, region, path, scale, colors, tint, gap)

    local under = nil
    if not area and xiv.setting("bannerZoneSub") and sub and sub ~= zoneText then
        under = sub
    end
    local baseline = layoutSub(view, under, top - baselineOf(view.place), path, scale, colors, tint, gap)

    if not xiv.setting("bannerPvP") or (area and not pvpSub) then
        pvpText = nil
    end
    layoutPvP(view, pvpText, kind, baseline, scale, gap)
end

local function wantsRegion(area)
    return not area and xiv.setting("bannerRegion")
end

local function zoneHold(area)
    if area then
        return banner.AREA_HOLD
    end
    return xiv.setting("bannerZoneHold")
end

function banner.playZone(zoneText, sub, area)
    local region = nil
    if wantsRegion(area) then
        region = continent()
    end
    layoutZone(zone, zoneText, sub, area, region, pvpZone())
    placeHolder(zone.holder, xiv.setting("bannerZoneY"))
    zone.area = area
    zone.sample = nil
    begin(zone, zoneHold(area))
end

local function sampleDetail(m, level)
    if m.key == "levelUp" then
        return LEVEL .. " " .. level
    end
    if m.key == "questAccept" or m.key == "questComplete" then
        return banner.SAMPLE.quest
    end
    return nil
end

local function previewScreen(m)
    if screen.state ~= "hidden" and screen.sample == m.key then
        layoutScreen(screen.item)
        settle(screen, xiv.setting("bannerHold"))
        return
    end
    local level = xiv.ask(UnitLevel, "player") or banner.SAMPLE.level
    playScreen({ moment = m, detail = sampleDetail(m, level), sample = m.key })
end

local function previewZone(key)
    local area = key == "area"
    local zoneText = plainText(GetZoneText()) or banner.SAMPLE.zone
    local sub = plainText(GetSubZoneText())
    if area and (not sub or sub == zoneText) then
        sub = banner.SAMPLE.area
    end
    local region = nil
    if wantsRegion(area) then
        region = continent() or banner.SAMPLE.region
    end
    layoutZone(zone, zoneText, sub, area, region, pvpZone())
    placeHolder(zone.holder, xiv.setting("bannerZoneY"))
    zone.area = area
    if zone.state ~= "hidden" and zone.sample == key then
        settle(zone, zoneHold(area))
        return
    end
    zone.sample = key
    begin(zone, zoneHold(area))
end

function banner.preview(key)
    local m = banner.byKey[key]
    if m.art then
        previewScreen(m)
        return
    end
    previewZone(key)
end

local function fitPanel(view, holder)
    local P, stage = banner.PANEL, view.stage
    local unit = holder:GetEffectiveScale() / stage:GetEffectiveScale()
    local room = math.min((stage:GetWidth() - 2 * P.pad) / (view.width * unit),
        (stage:GetHeight() - 2 * P.pad) / ((view.top - view.bottom) * unit))
    local zoom = room
    if room >= 1 then
        zoom = math.min(P.zoom, math.floor(room))
    end
    if view.zoom and zoom > view.zoom and zoom < view.zoom * P.slack then
        zoom = view.zoom
    end
    view.zoom = zoom

    view.root:SetScale(zoom * unit)
    view.root:ClearAllPoints()
    view.root:SetPoint("CENTER", stage, "CENTER")
    view.frame:ClearAllPoints()
    view.frame:SetPoint("CENTER", view.root, "CENTER", 0, -(view.top + view.bottom) / 2)
    return zoom
end

local function measure(g)
    if not g:IsShown() or not g.text:IsShown() then
        return 0
    end
    return g.text.bands[1].text:GetStringWidth()
end

local function drawPanelScreen(view)
    local m = banner.byKey[view.key]
    drawScreen(view, m, sampleDetail(m, banner.SAMPLE.level))
    view.measured = measure(view.detail)
    return fitPanel(view, screen.holder)
end

local function zoneMeasure(view)
    local width = measure(view.place) + measure(view.region) + measure(view.sub)
    if view.pvp:IsShown() then
        width = width + view.pvp:GetStringWidth()
    end
    return width
end

local function drawPanelZone(view)
    local S = banner.SAMPLE
    local area = view.key == "area"
    local region = nil
    if wantsRegion(area) then
        region = S.region
    end
    layoutZone(view, S.zone, S.area, area, region, pvpName(S.pvp, nil), S.pvp, false)
    view.measured = zoneMeasure(view)
    local zoom = fitPanel(view, zone.holder)
    fitRule(view)
    return zoom
end

local function settleScreen(view)
    if measure(view.detail) ~= view.measured then
        drawPanelScreen(view)
    end
end

local function settleZone(view)
    if zoneMeasure(view) ~= view.measured then
        drawPanelZone(view)
    end
end

local function redrawPanel(panel)
    if panel.screen.root:IsVisible() then
        drawPanelScreen(panel.screen)
    end
    if panel.zone.root:IsVisible() then
        drawPanelZone(panel.zone)
    end
end

local function newPanelView(stage)
    local root = CreateFrame("Frame", nil, stage)
    root:SetSize(1, 1)
    root:Hide()
    local frame = CreateFrame("Frame", nil, root)
    frame:SetSize(1, 1)
    return { stage = stage, root = root, frame = frame, width = 0, top = 0, bottom = 0, measured = 0 }
end

local function newPanel(stage)
    local panel = { screen = newPanelView(stage), zone = newPanelView(stage) }
    dressScreen(panel.screen)
    dressZone(panel.zone)

    panel.screen.root:SetScript("OnUpdate", function()
        settleScreen(panel.screen)
    end)
    panel.zone.root:SetScript("OnUpdate", function()
        settleZone(panel.zone)
    end)
    xiv.watchFonts(function()
        redrawPanel(panel)
    end)
    return panel
end

function banner.sample(stage, key)
    local m = banner.byKey[key]
    if not banner.shows(m) then
        return nil
    end
    local panel = banner.panel
    if not panel then
        panel = newPanel(stage)
        banner.panel = panel
    end

    if m.art then
        panel.screen.key = key
        return panel.screen.root, drawPanelScreen(panel.screen)
    end
    panel.zone.key = key
    return panel.zone.root, drawPanelZone(panel.zone)
end

local function inLog(questID)
    local index = xiv.ask(C_QuestLog.GetLogIndexForQuestID, questID)
    if type(index) ~= "number" then
        return false
    end
    local info = xiv.ask(C_QuestLog.GetInfo, index)
    return type(info) == "table" and not info.isHidden
end

local function questTitle(questID)
    return plainText(xiv.ask(C_QuestLog.GetTitleForQuestID, questID))
end

local function onQuestAccepted(questID)
    if xiv.ask(C_QuestLog.IsQuestTask, questID) == true or not inLog(questID) then
        return
    end
    banner.push(banner.byKey.questAccept, questTitle(questID))
end

local function onQuestTurnedIn(questID)
    local title = questTitle(questID)
    local fresh = GetTime() - banner.rewardAt <= banner.REWARD_LINGER
    local matches = fresh and (title == nil or title == banner.rewardTitle)
    if not matches and not inLog(questID) then
        return
    end
    banner.rewardAt = -math.huge
    banner.push(banner.byKey.questComplete, title or banner.rewardTitle)
end

local function onLevelUp(level)
    local detail = nil
    if type(level) == "number" and not xiv.isSecret(level) then
        detail = LEVEL .. " " .. level
    end
    banner.push(banner.byKey.levelUp, detail)
end

local function instanceKind()
    local ok, inside, kind = pcall(IsInInstance)
    if not ok or xiv.isSecret(inside) or xiv.isSecret(kind) or not inside then
        return nil
    end
    return kind
end

local function finalEncounter()
    local map = xiv.ask(C_Map.GetBestMapForUnit, "player")
    local journal = map and xiv.ask(EJ_GetInstanceForMap, map)
    if type(journal) ~= "number" or journal == 0 then
        return nil
    end
    local last = nil
    for i = 1, banner.ENCOUNTERS_MAX do
        local ok, name, _, _, _, _, _, encounter = pcall(EJ_GetEncounterInfoByIndex, i, journal)
        if not ok or not name then
            break
        end
        last = encounter
    end
    return last
end

local function onEnterWorld(isLogin)
    local kind = instanceKind()
    if not banner.DUTY_KINDS[kind] then
        if banner.dutyMap and not banner.dutyLeft then
            banner.dutyLeft = GetTime()
        end
        return
    end
    local ok, _, _, _, _, _, _, _, map = pcall(GetInstanceInfo)
    if not ok or xiv.isSecret(map) then
        return
    end
    local away = banner.dutyLeft and GetTime() - banner.dutyLeft > banner.DUTY_RESET
    banner.dutyLeft = nil
    if map == banner.dutyMap and not away then
        return
    end
    banner.dutyMap = map
    banner.dutyDone = false
    banner.finalEncounter = finalEncounter()
    if isLogin then
        return
    end
    C_Timer.After(banner.DUTY_DELAY, function()
        if instanceKind() == kind then
            banner.push(banner.byKey.dutyStart, nil)
        end
    end)
end

local function finishDuty()
    if banner.dutyDone then
        return
    end
    banner.dutyDone = true
    banner.push(banner.byKey.dutyComplete, nil)
end

local function onEncounterEnd(encounter, success)
    if xiv.isSecret(encounter) or xiv.isSecret(success) or not banner.DUTY_KINDS[instanceKind()] then
        return
    end
    if success == 0 then
        banner.push(banner.byKey.dutyFailed, nil)
        return
    end
    if encounter == banner.finalEncounter then
        finishDuty()
    end
end

local function onZone(event)
    local zoneText = plainText(GetZoneText())
    if not zoneText then
        return
    end
    local sub = plainText(GetSubZoneText())
    local newZone = event == "ZONE_CHANGED_NEW_AREA" or zoneText ~= banner.lastZone
    local newSub = sub ~= banner.lastSub
    banner.lastZone = zoneText
    banner.lastSub = sub

    if newZone then
        if banner.shows(banner.byKey.zone) then
            banner.playZone(zoneText, sub, false)
        end
        return
    end
    if not newSub or not sub or sub == zoneText then
        return
    end
    if zone.state ~= "hidden" and not zone.area then
        return
    end
    if banner.shows(banner.byKey.area) then
        banner.playZone(zoneText, sub, true)
    end
end

local function hookGame()
    EventToastManagerFrame:HookScript("OnShow", function()
        banner.watchToast()
        banner.checkToast()
    end)
    EventToastManagerFrame:HookScript("OnHide", function()
        banner.checkToast()
        banner.toastWatch:SetScript("OnUpdate", nil)
    end)
    ZoneTextFrame:HookScript("OnShow", function(self)
        banner.zoneAt = GetTime()
        if banner.hidesGame(banner.byKey.zone) then
            self:Hide()
        end
    end)
    SubZoneTextFrame:HookScript("OnShow", function(self)
        local m = banner.byKey.area
        if banner.zoneAt == GetTime() then
            m = banner.byKey.zone
        end
        if banner.hidesGame(m) then
            self:Hide()
        end
    end)
end

hookGame()

xiv.onLoad(banner.syncDaylight)

xiv.on("PLAYER_LOGIN", function()
    banner.refresh()
end)

xiv.on("PLAYER_ENTERING_WORLD", function(_, isLogin, isReload)
    if not isReload then
        onEnterWorld(isLogin)
        return
    end
    banner.lastZone = plainText(GetZoneText())
    banner.lastSub = plainText(GetSubZoneText())
end)

xiv.on("ENCOUNTER_END", function(_, encounter, _, _, _, success)
    onEncounterEnd(encounter, success)
end)

xiv.on("LFG_COMPLETION_REWARD", function()
    finishDuty()
end)

xiv.on("QUEST_ACCEPTED", function(_, questID)
    onQuestAccepted(questID)
end)

xiv.on("QUEST_COMPLETE", function()
    banner.rewardTitle = plainText(xiv.ask(GetTitleText))
    banner.rewardAt = GetTime()
end)

xiv.on("QUEST_TURNED_IN", function(_, questID)
    onQuestTurnedIn(questID)
end)

xiv.on("PLAYER_LEVEL_UP", function(_, level)
    onLevelUp(level)
end)

xiv.on("ZONE_CHANGED_NEW_AREA", onZone)
xiv.on("ZONE_CHANGED", onZone)
xiv.on("ZONE_CHANGED_INDOORS", onZone)
