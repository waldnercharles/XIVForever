local _, xiv = ...

local tr = xiv.text

local plates = {}
xiv.Nameplates = plates

local function rgb(r, g, b)
    return { r / 255, g / 255, b / 255 }
end

plates.NAME_SIZE = 16.8
plates.CAP_HEIGHT = 13
plates.TIP_OVERLAP = 2.5
plates.GLYPH_SCALE = 17 / 18
plates.ART = xiv.MEDIA .. "Textures\\NamePlate"
plates.ART_SIZE = { w = 512, h = 256 }
plates.GLYPH_ART = xiv.MEDIA .. "Textures\\NamePlateGlyphs"
plates.HR = 0.5
plates.FRAME = { x = 3, y = 1, w = 258, h = 30, inset = 9 }
plates.TRACK = { 49 / 255, 49 / 255, 49 / 255, 191 / 255 }
plates.BAR = { w = 120, h = 6, drop = 4, gap = 2, nudge = 40 }
plates.DESCENT = 0.24
plates.ICON = { size = 32, cell = 64, top = 64, perRow = 8, reach = 5, rise = 7 }
plates.RANKS = { minus = 1, trivial = 1, normal = 1, rare = 2, elite = 3, rareelite = 4, worldboss = 6 }
plates.AGGRESSIVE = 6
plates.HOSTILE = 3
plates.NEUTRAL = 4
plates.JOB = { size = 22, gap = 2.5 }
plates.TAG_GAP = 5
plates.LETTER_PULL = 2
plates.DIGITS = 3
plates.LETTERS = 26
plates.MARK = { size = 6.9, rise = 0.75, gap = 3 }
plates.HIT_PAD = 4
plates.QUEST = { size = 7.9, rise = 0.42, gap = 3, nudge = 60 }
plates.QUEST_SPOTS = {
    { value = "name", label = tr("Above the name"), text = tr("Place it over the name, as in XIV.") },
    { value = "nameLeft", label = tr("Left of the name"), text = tr("Place it beside the name, before the level and icons.") },
    { value = "nameRight", label = tr("Right of the name"), text = tr("Place it beside the name, after the letter and guild.") },
    { value = "barLeft", label = tr("Left of the HP gauge"), text = tr("Place it beside the HP gauge, on the left.") },
    { value = "barRight", label = tr("Right of the HP gauge"), text = tr("Place it beside the HP gauge, on the right.") },
    { value = "below", label = tr("Below the HP gauge"), text = tr("Place it under the HP gauge, or under the title when there is one.") },
}
plates.BAR_SPOTS = {
    { value = "under", label = tr("Under the name"), text = tr("Place it under the name, clear of the class icon.") },
    { value = "over", label = tr("Over the name"), text = tr("Place it over the name, clear of the class icon.") },
}
plates.QUEST_ART = xiv.MEDIA .. "Textures\\QuestMarks"
plates.TITLE = { gap = 0.67 }
plates.EXTRAS = { "title", "quests", "count", "casts" }
plates.CAST = { gap = 22, nameX = 0, nameY = 2.1, nameH = 10.5, nameGap = 3, labelY = 3.9, labelH = 8.2, side = 7 }
plates.COLORS = {
    self = { core = rgb(229, 255, 252), edge = rgb(10, 24, 32), frame = rgb(9, 78, 148) },
    party = { core = rgb(229, 255, 252), edge = rgb(10, 24, 32), frame = rgb(9, 78, 148) },
    alliance = { core = rgb(171, 214, 72), edge = rgb(20, 36, 4), frame = rgb(70, 116, 8) },
    other = { core = rgb(157, 207, 242), edge = rgb(8, 24, 48), frame = rgb(14, 70, 150) },
    faction = { core = rgb(157, 207, 242), edge = rgb(8, 24, 48), frame = rgb(14, 70, 150) },
    friend = { core = rgb(255, 127, 0), edge = rgb(52, 20, 0), frame = rgb(160, 66, 0) },
    hostile = { core = rgb(255, 128, 118), edge = rgb(64, 8, 8), frame = rgb(178, 26, 20) },
    npc = { core = rgb(232, 255, 224), edge = rgb(14, 28, 6), frame = rgb(36, 118, 20) },
    unengaged = { core = rgb(255, 247, 175), edge = rgb(40, 38, 4), frame = rgb(150, 120, 14) },
    engaged = { core = rgb(255, 189, 190), edge = rgb(80, 14, 20), frame = rgb(162, 22, 21) },
    claimed = { core = rgb(255, 219, 255), edge = rgb(56, 14, 56), frame = rgb(140, 30, 140) },
    defeated = { core = rgb(195, 196, 195), edge = rgb(14, 14, 12), frame = rgb(90, 90, 90) },
}
plates.PICKED = { edge = 0.25, frame = 0.7 }
plates.GROUPS = {
    { key = "self", bar = "never", job = true, guild = true, spot = "under", colors = { "self" } },
    { key = "party", bar = "hurt", job = true, guild = true, colors = { "party" } },
    { key = "alliance", bar = "never", job = true, guild = true, colors = { "alliance" } },
    { key = "friend", bar = "never", job = true, guild = true, colors = { "friend" } },
    { key = "other", bar = "hurt", job = true, guild = true, colors = { "other" } },
    { key = "faction", bar = "never", job = true, guild = true, colors = { "faction" } },
    { key = "hostile", bar = "always", job = true, guild = true, casts = true, colors = { "hostile" } },
    { key = "npc", bar = "hurt", title = true, quests = true, colors = { "npc" } },
    { key = "enemy", bar = "fight", fights = true, quests = true, count = false, casts = true,
        colors = { "unengaged", "engaged", "claimed", "defeated" } },
}
plates.LISTED = { engaged = true, claimed = true, defeated = true }
plates.DAYLIGHT_ADDON = "DaylightUI_Nameplates"
plates.KEEP = { "SoftTargetFrame", "WidgetContainer" }
plates.READ_EVENTS = { "UNIT_NAME_UPDATE", "UNIT_LEVEL", "UNIT_FACTION", "UNIT_CLASSIFICATION_CHANGED" }
plates.PAINT_EVENTS = { "UNIT_FLAGS", "UNIT_THREAT_LIST_UPDATE", "UNIT_TARGET" }
plates.HEALTH_EVENTS = { "UNIT_HEALTH", "UNIT_MAXHEALTH" }
plates.COMBO = "COMBO_POINTS"
plates.PREDICT_EVENTS = { "UNIT_HEAL_PREDICTION", "UNIT_ABSORB_AMOUNT_CHANGED", "UNIT_MAXHEALTH" }
plates.ROSTER_EVENTS = { "GROUP_ROSTER_UPDATE", "FRIENDLIST_UPDATE" }

plates.PANEL = { pad = 16, zoom = 3, most = 2, columns = 2, gap = 20, above = 26, below = 16, caption = 18,
    heal = 0.2, shield = 0.15, dot = 0.22, cast = 0.6, mark = 8 }
plates.CAPTION = { size = 13, color = { 0.78, 0.78, 0.78 } }
plates.CARDS = {
    { caption = tr("Out of combat"), fighting = false, targeted = false, hp = 1 },
    { caption = tr("In combat"), fighting = true, targeted = false, hp = 0.62, letter = 1, cast = tr("Fireball") },
    { caption = tr("In combat, targeted"), fighting = true, targeted = true, hp = 0.35, letter = 2 },
}
plates.ENEMY_CARDS = {
    { caption = tr("Before a fight"), category = "unengaged", fighting = false, targeted = false, hp = 1 },
    { caption = tr("In a fight"), category = "engaged", fighting = true, targeted = false, hp = 0.62, letter = 1,
        cast = tr("Shadow Bolt") },
    { caption = tr("Claimed, targeted"), category = "claimed", fighting = true, targeted = true, hp = 0.35, letter = 2 },
    { caption = tr("Defeated"), category = "defeated", fighting = true, targeted = false, hp = 0, letter = 3 },
}
plates.SAMPLE_UNITS = {
    self = { form = "player", category = "self", name = "Brunhild", class = "PALADIN", guild = "Forever",
        cards = plates.CARDS },
    party = { form = "player", category = "party", name = "Stormhoof", class = "SHAMAN", guild = "Forever",
        cards = plates.CARDS },
    alliance = { form = "player", category = "alliance", name = "Grimtusk", class = "WARRIOR",
        guild = "Ironforge Guard", cards = plates.CARDS },
    friend = { form = "player", category = "friend", name = "Moonwhisper", class = "DRUID", guild = "Cenarion",
        cards = plates.CARDS },
    other = { form = "player", category = "other", name = "Frostbyte", class = "MAGE", guild = "Kirin Tor",
        cards = plates.CARDS },
    faction = { form = "player", category = "faction", name = "Arrowroot", class = "HUNTER", guild = "Sunreavers",
        cards = plates.CARDS },
    hostile = { form = "enemy", category = "hostile", name = "Bloodfang", level = 60, class = "ROGUE",
        guild = "Ravenholdt", cards = plates.CARDS },
    npc = { form = "npc", category = "npc", name = tr("Innkeeper Farley"), title = tr("Innkeeper"), quest = "side",
        state = "offer", cards = plates.CARDS },
    enemy = { form = "enemy", name = tr("Defias Bandit"), level = 12, rank = plates.RANKS.normal + plates.AGGRESSIVE,
        quest = "side", state = "target", progress = "4/10", cards = plates.ENEMY_CARDS },
}
plates.SIZE_CARDS = {
    { who = "enemy", category = "engaged", fighting = true, targeted = false, hp = 0.62, letter = 1, plain = true },
    { who = "party", category = "party", fighting = true, targeted = false, hp = 0.55, plain = true },
}

plates.views = {}
plates.byUnit = {}
plates.held = {}
plates.hooked = {}
plates.letters = {}
plates.lettered = {}
plates.on = false
plates.pending = false
plates.fighting = false
plates.byTarget = false
plates.byCombat = false
plates.targetView = nil
plates.heals = false
plates.shields = false
plates.predicting = false
plates.dots = false
plates.markSize = 1
plates.panel = nil
plates.GROUP_OF = {}
plates.COLOR_KEYS = {}
plates.rules = {}
plates.palette = {}

local function capital(word)
    return string.upper(string.sub(word, 1, 1)) .. string.sub(word, 2)
end

for _, group in ipairs(plates.GROUPS) do
    local stem = "plate" .. capital(group.key)
    group.nameKey = stem .. "Name"
    group.barKey = stem .. "Bar"
    xiv.DEFAULTS[group.nameKey] = "always"
    xiv.DEFAULTS[group.barKey] = group.bar
    if group.job ~= nil then
        group.jobKey = stem .. "Job"
        group.guildKey = stem .. "Guild"
        xiv.DEFAULTS[group.jobKey] = group.job
        xiv.DEFAULTS[group.guildKey] = group.guild
    end
    group.extraKeys = {}
    for _, extra in ipairs(plates.EXTRAS) do
        if group[extra] ~= nil then
            group.extraKeys[extra] = stem .. capital(extra)
            xiv.DEFAULTS[group.extraKeys[extra]] = group[extra]
        end
    end
    if group.quests ~= nil then
        group.questSpotKey = stem .. "QuestSpot"
        group.questXKey = stem .. "QuestX"
        group.questYKey = stem .. "QuestY"
        xiv.DEFAULTS[group.questSpotKey] = "name"
        xiv.DEFAULTS[group.questXKey] = 0
        xiv.DEFAULTS[group.questYKey] = 0
    end
    if group.spot ~= nil then
        group.barSpotKey = stem .. "BarSpot"
        group.barYKey = stem .. "BarY"
        xiv.DEFAULTS[group.barSpotKey] = group.spot
        xiv.DEFAULTS[group.barYKey] = 0
    end
    if group.title ~= nil then
        group.titleSizeKey = stem .. "TitleSize"
        group.titleColorKey = stem .. "TitleColor"
        xiv.DEFAULTS[group.titleSizeKey] = 100
        xiv.DEFAULTS[group.titleColorKey] = xiv.Appearance.XIV
    end
    for _, category in ipairs(group.colors) do
        local key = "plateColor" .. capital(category)
        plates.GROUP_OF[category] = group.key
        plates.COLOR_KEYS[category] = key
        plates.palette[category] = plates.COLORS[category]
        xiv.DEFAULTS[key] = xiv.Appearance.XIV
    end
    plates.rules[group.key] = { name = "always", bar = group.bar, job = group.job == true, guild = group.guild == true,
        title = group.title == true, quests = group.quests == true, count = group.count == true,
        casts = group.casts == true, titleSize = 1,
        titleColor = nil, questSpot = "name", questX = 0, questY = 0, barSpot = "xiv", barY = 0 }
end

local targetBar = xiv.TargetBar
local marks = xiv.QuestMarks
local titles = xiv.NpcTitles

local function glyphScale()
    return plates.GLYPH_SCALE * xiv.setting("textScale") / 100
end

local function mid()
    return targetBar.CAP * xiv.Appearance.scaled(plates.NAME_SIZE)
end

local function capHeight()
    return xiv.Appearance.scaled(plates.CAP_HEIGHT)
end

local hider = CreateFrame("Frame")
hider:Hide()
plates.hider = hider

local function pickedColor(picked)
    local r, g, b = xiv.Appearance.soften(xiv.Appearance.color(picked))
    local P = plates.PICKED
    return { core = { r, g, b }, edge = { r * P.edge, g * P.edge, b * P.edge },
        frame = { r * P.frame, g * P.frame, b * P.frame } }
end

local function colorOf(category)
    local picked = xiv.setting(plates.COLOR_KEYS[category])
    if picked == xiv.Appearance.XIV then
        return plates.COLORS[category]
    end
    return pickedColor(picked)
end

local function titleColorOf(group)
    local picked = xiv.setting(group.titleColorKey)
    if picked == xiv.Appearance.XIV then
        return nil
    end
    return pickedColor(picked)
end

local function configure()
    plates.byTarget = false
    plates.byCombat = false
    for _, group in ipairs(plates.GROUPS) do
        local rule = plates.rules[group.key]
        rule.name = xiv.setting(group.nameKey)
        rule.bar = xiv.setting(group.barKey)
        rule.job = group.jobKey ~= nil and xiv.setting(group.jobKey)
        rule.guild = group.guildKey ~= nil and xiv.setting(group.guildKey)
        for _, extra in ipairs(plates.EXTRAS) do
            local key = group.extraKeys[extra]
            rule[extra] = key ~= nil and xiv.setting(key)
        end
        if group.questSpotKey then
            rule.questSpot = xiv.setting(group.questSpotKey)
            rule.questX = xiv.setting(group.questXKey)
            rule.questY = xiv.setting(group.questYKey)
        end
        if group.barSpotKey then
            rule.barSpot = xiv.setting(group.barSpotKey)
            rule.barY = xiv.setting(group.barYKey)
        end
        if group.titleSizeKey then
            rule.titleSize = xiv.setting(group.titleSizeKey) / 100
            rule.titleColor = titleColorOf(group)
        end
        plates.byTarget = plates.byTarget or rule.name == "target"
        plates.byCombat = plates.byCombat or rule.name == "combat" or rule.name == "peace"
    end
    for category in pairs(plates.COLOR_KEYS) do
        plates.palette[category] = colorOf(category)
    end
    plates.heals = xiv.setting("plateHeals")
    plates.shields = xiv.setting("plateShields")
    plates.predicting = plates.heals or plates.shields
    plates.dots = xiv.setting("plateDots")
    plates.markSize = xiv.setting("plateMarkSize") / 100
    xiv.Dots.want("plates", plates.dots and plates.shows())
end

local function newGlyph(root)
    local edge = root:CreateTexture(nil, "ARTWORK")
    edge:SetTexture(plates.GLYPH_ART)
    edge:Hide()
    local core = root:CreateTexture(nil, "OVERLAY")
    core:SetTexture(plates.GLYPH_ART)
    core:Hide()
    return { core = core, edge = edge, cells = nil, advance = 0 }
end

local function cut(texture, cell, S)
    local G = xiv.NAMEPLATE_GLYPHS
    texture:SetTexCoord(cell[1] / G.width, (cell[1] + cell[3]) / G.width, cell[2] / G.height,
        (cell[2] + cell[4]) / G.height)
    texture:SetSize(cell[3] * S, cell[4] * S)
end

local function setGlyph(glyph, name, size)
    local cells = xiv.NAMEPLATE_GLYPHS.glyphs[name]
    glyph.size = size or 1
    local S = glyphScale() * glyph.size
    cut(glyph.core, cells.core, S)
    cut(glyph.edge, cells.edge, S)
    glyph.cells = cells
    glyph.advance = cells.advance * S
end

local function placeGlyph(glyph, anchor, point, pen)
    local S, M = glyphScale() * glyph.size, mid() * glyph.size
    local core, edge = glyph.cells.core, glyph.cells.edge
    glyph.core:ClearAllPoints()
    glyph.core:SetPoint("TOPLEFT", anchor, point, pen + core[5] * S, core[6] * S - M)
    glyph.edge:ClearAllPoints()
    glyph.edge:SetPoint("TOPLEFT", anchor, point, pen + edge[5] * S, edge[6] * S - M)
end

local function gapOf(glyph)
    local core = glyph.cells.core
    return glyph.advance - (core[3] + 2 * core[5]) * glyphScale() * glyph.size
end

local function paintGlyph(glyph, color)
    glyph.core:SetVertexColor(color.core[1], color.core[2], color.core[3])
    glyph.edge:SetVertexColor(color.edge[1], color.edge[2], color.edge[3], targetBar.EDGE_ALPHA)
end

local function showGlyph(glyph, on)
    glyph.core:SetShown(on)
    glyph.edge:SetShown(on)
end

local function newOverlay(clip, after, color, alpha)
    local overlay = CreateFrame("StatusBar", nil, clip)
    overlay:SetPoint("TOPLEFT", after, "TOPRIGHT", 0, 0)
    overlay:SetStatusBarTexture(targetBar.WHITE)
    overlay:SetStatusBarColor(color[1], color[2], color[3], alpha)
    overlay:SetMinMaxValues(0, 1)
    overlay:SetValue(0)
    return overlay
end

local function fitBar(bar, p)
    if bar.p == p then
        return
    end
    bar.p = p
    local L, B = xiv.Layout, plates.BAR
    local w, h = L.snap(B.w, p), L.line(B.h, p)
    bar.frame:SetSize(w, h)
    targetBar.inset(bar.glow, bar.frame, -L.snap(plates.FRAME.inset * plates.HR, p))
    bar.shade:SetWidth(w)
    bar.shield:SetSize(w, h)
    bar.heal:SetSize(w, h)
end

local function newBar(root)
    local A, F = plates.ART_SIZE, plates.FRAME
    local frame = CreateFrame("Frame", nil, root)
    frame:SetPoint("TOP", root, "CENTER", 0, -plates.BAR.drop)

    local glow = frame:CreateTexture(nil, "BACKGROUND")
    glow:SetTexture(plates.ART)
    glow:SetTexCoord(F.x / A.w, (F.x + F.w) / A.w, F.y / A.h, (F.y + F.h) / A.h)

    local track = frame:CreateTexture(nil, "BORDER")
    track:SetTexture(targetBar.WHITE)
    track:SetAllPoints(frame)
    track:SetVertexColor(plates.TRACK[1], plates.TRACK[2], plates.TRACK[3], plates.TRACK[4])

    local fill = CreateFrame("StatusBar", nil, frame)
    fill:SetAllPoints(frame)
    fill:SetStatusBarTexture(targetBar.WHITE)
    fill:SetMinMaxValues(0, 1)
    fill:SetValue(1)

    local clip = CreateFrame("Frame", nil, frame)
    clip:SetAllPoints(frame)
    clip:SetClipsChildren(true)
    clip:SetFrameLevel(fill:GetFrameLevel() + 1)
    local shade = xiv.Dots.newShade(clip, fill, plates.BAR.w)
    local P = xiv.PartyList
    local shield = newOverlay(clip, fill:GetStatusBarTexture(), P.SHIELD, 1)
    local heal = newOverlay(clip, shield:GetStatusBarTexture(), P.HEAL, P.HEAL[4])
    local bar = { frame = frame, glow = glow, track = track, fill = fill, clip = clip, shade = shade, shield = shield,
        heal = heal, p = nil }
    fitBar(bar, 1)
    return bar
end

local function tipHeight()
    return capHeight() - plates.TIP_OVERLAP
end

plates.tipHeight = tipHeight

local function placeMark(view, base, top)
    local M, cap = plates.MARK, capHeight()
    local size, floor = M.size * cap * plates.markSize, base + M.rise * cap
    if top > 0 then
        floor = math.max(floor, top + M.gap)
    end
    view.mark:SetSize(size, size)
    view.mark:ClearAllPoints()
    view.mark:SetPoint("BOTTOM", view.root, "CENTER", 0, floor)
    view.markCeiling = floor + size
end

local function placeMarks(view)
    placeMark(view, 0, 0)
    view.tip:ClearAllPoints()
    view.tip:SetPoint("CENTER", view.root, "CENTER", 0, tipHeight())
end

local function newView(parent)
    local root = CreateFrame("Frame", nil, parent)
    root:SetSize(1, 1)
    root:EnableMouse(false)
    root:Hide()

    local view = { root = root, unit = nil, plate = nil, category = nil, group = nil, form = nil, player = false,
        townsfolk = false, tagShown = false, jobShown = false, titleShown = false, titleSize = 1, questShown = false,
        countShown = false, questCell = nil, questLeft = 0, questRight = 0, questBottom = 0, questCeiling = 0, floor = 0, ceiling = 0, rank = nil, digitCount = 0, letter = nil, labelShown = false, barMode = nil, stale = true,
        dotKey = nil, cast = nil, castTop = 0, castFloor = 0, markShown = false, markCeiling = 0, hang = 0 }
    view.bar = newBar(root)
    view.bar.frame:Hide()

    local words = CreateFrame("Frame", nil, root)
    words:SetSize(1, 1)
    words:SetPoint("CENTER", root, "CENTER", 0, 0)
    words:SetFrameLevel(view.bar.clip:GetFrameLevel() + 1)
    view.words = words

    local alpha, A = targetBar.EDGE_ALPHA, xiv.Appearance
    view.name = targetBar.newText(words, targetBar.NAME_FONT, plates.NAME_SIZE, alpha, A.TEXT)
    view.tag = targetBar.newText(words, targetBar.NAME_FONT, plates.NAME_SIZE, alpha, A.TEXT)
    view.unknown = targetBar.newText(words, targetBar.NAME_FONT, plates.NAME_SIZE, alpha, A.NUMBER)
    targetBar.setText(view.unknown, "??")
    view.title = targetBar.newText(words, targetBar.NAME_FONT, plates.NAME_SIZE, alpha, A.TEXT)

    local badge = CreateFrame("Frame", nil, root)
    badge:SetSize(1, 1)
    badge:SetPoint("CENTER", root, "CENTER", 0, 0)
    badge:SetFrameLevel(words:GetFrameLevel())
    view.count = targetBar.newText(badge, targetBar.NAME_FONT, plates.NAME_SIZE, alpha, A.NUMBER)

    view.lv = newGlyph(words)
    setGlyph(view.lv, "lv")
    view.digits = {}
    for i = 1, plates.DIGITS do
        view.digits[i] = newGlyph(words)
    end
    view.letterGlyph = newGlyph(words)
    view.open = newGlyph(words)
    setGlyph(view.open, "open")
    view.close = newGlyph(words)
    setGlyph(view.close, "close")

    view.icon = words:CreateTexture(nil, "ARTWORK")
    view.icon:SetTexture(plates.ART)
    view.icon:SetSize(plates.ICON.size, plates.ICON.size)
    view.icon:Hide()

    view.job = xiv.JobIcons.new(words, "ARTWORK", plates.JOB.size)
    view.job:Hide()

    view.quest = badge:CreateTexture(nil, "ARTWORK")
    view.quest:SetTexture(plates.QUEST_ART, nil, nil, "TRILINEAR")
    view.quest:Hide()

    view.mark = root:CreateTexture(nil, "OVERLAY")
    view.mark:SetTexture(targetBar.RAID_ICONS)
    view.mark:Hide()

    view.tip = CreateFrame("Frame", nil, root)
    view.tip:SetSize(1, 1)
    placeMarks(view)

    view.bounds = CreateFrame("Frame", nil, root)
    view.bounds:EnableMouse(false)
    return view
end

local function viewFor(plate)
    local view = plates.views[plate]
    if view then
        return view
    end
    view = newView(plate)
    view.plate = plate
    view.root:SetIgnoreParentScale(true)
    plates.views[plate] = view
    return view
end

local function townsfolkOf(unit, player)
    if player or not UnitCanAttack("player", unit) or xiv.ask(UnitReaction, unit, "player") ~= plates.NEUTRAL then
        return false, nil
    end
    local id = marks.npcId(unit)
    if titles.known(id) then
        return titles.serves(id), nil
    end
    local tip = marks.tip(unit)
    return titles.title(id, tip) ~= nil, tip
end

local function formOf(unit, townsfolk)
    if townsfolk and not xiv.Arrow.engaged(unit) then
        return "npc"
    end
    if UnitCanAttack("player", unit) then
        return "enemy"
    end
    if UnitIsPlayer(unit) then
        return "player"
    end
    return "npc"
end

local function friendOf(unit)
    local guid = xiv.ask(UnitGUID, unit)
    if not guid then
        return false
    end
    return xiv.ask(C_FriendList.IsFriend, guid) == true
end

local function foreign(unit)
    local theirs = xiv.ask(UnitFactionGroup, unit)
    return theirs ~= nil and theirs ~= xiv.ask(UnitFactionGroup, "player")
end

local function categoryOf(unit, form, player)
    if form == "npc" then
        return "npc"
    end
    if UnitCanAttack("player", unit) then
        if xiv.ask(UnitIsDeadOrGhost, unit) then
            return "defeated"
        end
        if player then
            return "hostile"
        end
        if xiv.ask(UnitIsTapDenied, unit) then
            return "claimed"
        end
        if xiv.Arrow.engaged(unit) then
            return "engaged"
        end
        return "unengaged"
    end
    if not player then
        return "npc"
    end
    if xiv.ask(UnitPlayerOrPetInParty, unit) then
        return "party"
    end
    if xiv.ask(UnitPlayerOrPetInRaid, unit) then
        return "alliance"
    end
    if friendOf(unit) then
        return "friend"
    end
    if foreign(unit) then
        return "faction"
    end
    return "other"
end

local function rankOf(unit)
    if UnitIsPlayer(unit) then
        return nil
    end
    local rank = plates.RANKS[xiv.ask(UnitClassification, unit) or "normal"] or 1
    local reaction = xiv.ask(UnitReaction, unit, "player")
    if reaction and reaction <= plates.HOSTILE then
        return rank + plates.AGGRESSIVE
    end
    return rank
end

local function setIcon(view, rank)
    view.rank = rank
    if not rank then
        return
    end
    local A, I = plates.ART_SIZE, plates.ICON
    local index = rank - 1
    local x = (index % I.perRow) * I.cell
    local y = I.top + math.floor(index / I.perRow) * I.cell
    view.icon:SetTexCoord(x / A.w, (x + I.cell) / A.w, y / A.h, (y + I.cell) / A.h)
end

local function setLevel(view, level)
    if level == nil or level <= 0 then
        view.digitCount = 0
        return
    end
    local text = tostring(level)
    view.digitCount = #text
    for i = 1, view.digitCount do
        setGlyph(view.digits[i], string.sub(text, i, i))
    end
end

local function setJob(view, class)
    view.jobClass = class
    local icon = xiv.JobIcons.of(class)
    view.jobShown = icon ~= nil
    if icon then
        xiv.JobIcons.paint(view.job, icon, view.unit, class, xiv.setting("platePortrait"))
    end
end

local function setTitle(view, title)
    view.titleShown = type(title) == "string" and title ~= ""
    if view.titleShown then
        view.titleText = title
        targetBar.setText(view.title, title)
    end
end

local function setQuest(view, kind, state)
    view.questShown = kind ~= nil
    if not kind then
        return
    end
    local art = xiv.NPC_ART.quest
    local cell = art.cells[kind][state]
    view.questCell = cell
    view.quest:SetTexCoord(cell[1] / art.width, (cell[1] + art.cell) / art.width, cell[2] / art.height,
        (cell[2] + art.cell) / art.height)
end

local function setCount(view, progress)
    view.countShown = progress ~= nil
    if progress then
        view.countText = progress
        targetBar.setText(view.count, progress)
    end
end

local function setTag(view, guild)
    view.tagShown = type(guild) == "string" and guild ~= ""
    if view.tagShown then
        view.tagText = "«" .. guild .. "»"
        targetBar.setText(view.tag, view.tagText)
    end
end

local function freeLetter()
    for i = 1, plates.LETTERS do
        if not plates.lettered[i] then
            return i
        end
    end
    return nil
end

local function listed(unit, category)
    if category == "hostile" then
        return xiv.Arrow.engaged(unit)
    end
    return plates.LISTED[category] == true
end

local function letterFor(unit, category)
    if not listed(unit, category) then
        return nil
    end
    local guid = xiv.ask(UnitGUID, unit)
    if not guid then
        return nil
    end
    local letter = plates.letters[guid]
    if letter then
        return letter
    end
    letter = freeLetter()
    if letter then
        plates.letters[guid] = letter
        plates.lettered[letter] = true
    end
    return letter
end

local function paint(view, category)
    view.category = category
    local c = plates.palette[category]
    local t = plates.rules[plates.GROUP_OF[category]].titleColor or c
    targetBar.paintText(view.name, c.core, c.edge)
    targetBar.paintText(view.tag, c.core, c.edge)
    targetBar.paintText(view.unknown, c.core, c.edge)
    targetBar.paintText(view.title, t.core, t.edge)
    targetBar.paintText(view.count, c.core, c.edge)
    paintGlyph(view.open, t)
    paintGlyph(view.close, t)
    paintGlyph(view.lv, c)
    for _, digit in ipairs(view.digits) do
        paintGlyph(digit, c)
    end
    paintGlyph(view.letterGlyph, c)
    view.bar.glow:SetVertexColor(c.frame[1], c.frame[2], c.frame[3])
    view.bar.fill:SetStatusBarColor(c.core[1], c.core[2], c.core[3])
end

local function mark(view)
    local index = GetRaidTargetIndex(view.unit)
    local shown = type(index) ~= "nil"
    if shown then
        SetRaidTargetIconTexture(view.mark, index)
    end
    if shown == view.markShown then
        return
    end
    view.markShown = shown
    view.stale = true
    view.mark:SetShown(shown)
end

local ruler = CreateFrame("Frame", nil, UIParent)
ruler:Hide()
plates.ruler = ruler:CreateFontString(nil, "OVERLAY")

local function textWidth(text, value, size, role)
    local width = text.fs:GetStringWidth()
    if not xiv.isSecret(width) then
        return width
    end
    local fs = plates.ruler
    xiv.Appearance.face(fs, targetBar.NAME_FONT, size, role)
    fs:SetText(value)
    return fs:GetStringWidth()
end

local function levelWidth(view)
    local width = view.lv.advance
    if view.digitCount == 0 then
        return width + textWidth(view.unknown, "??", plates.NAME_SIZE, xiv.Appearance.NUMBER)
    end
    for i = 1, view.digitCount do
        width = width + view.digits[i].advance
    end
    return width
end

local function leadOf(view)
    if view.form ~= "enemy" then
        return 0
    end
    return levelWidth(view) + xiv.NAMEPLATE_GLYPHS.space * glyphScale()
end

local function nameWidth(view)
    local width = view.name.fs:GetStringWidth()
    if xiv.isSecret(width) then
        return plates.BAR.w
    end
    return width
end

local function letterSpan(view)
    if not view.letter then
        return 0
    end
    return view.letterGlyph.advance - plates.LETTER_PULL
end

local function titleDrop(view)
    return (view.titleSize + plates.TITLE.gap) * capHeight()
end

local function rowTop(job)
    local top = capHeight()
    if job then
        top = math.max(top, (capHeight() + plates.JOB.size) / 2)
    end
    return top
end

local function rowDepth(job)
    local depth = plates.DESCENT * xiv.Appearance.scaled(plates.NAME_SIZE)
    if job then
        depth = math.max(depth, (plates.JOB.size - capHeight()) / 2)
    end
    return depth
end

local function sizeTitle(view, size)
    if view.titleSize == size then
        return
    end
    view.titleSize = size
    local A = xiv.Appearance
    local text = view.title
    A.face(text.fs, targetBar.NAME_FONT, plates.NAME_SIZE * size, A.TEXT)
    for _, glow in ipairs(text.glows) do
        A.face(glow, targetBar.NAME_FONT, plates.NAME_SIZE * size, A.TEXT)
    end
    setGlyph(view.open, "open", size)
    setGlyph(view.close, "close", size)
end

local function placeBar(view, drop)
    local frame = view.bar.frame
    frame:ClearAllPoints()
    frame:SetPoint("TOP", view.root, "CENTER", 0, -drop)
end

local function placeCast(view)
    if not view.cast then
        return
    end
    local C = plates.CAST
    local name = C.nameY + xiv.Appearance.scaled(C.nameH) + C.nameGap
    view.castTop = math.max(view.floor + C.gap, view.castFloor + view.hang + name)
    local cast, snap = view.cast, targetBar.snap
    cast.frame:ClearAllPoints()
    cast.frame:SetPoint("TOPLEFT", view.root, "CENTER", -snap(cast, cast.w / 2), -snap(cast, view.castTop))
end

local function fitBars(view)
    local p = xiv.Layout.pixels(view.root)
    fitBar(view.bar, p)
    if not view.cast or view.cast.p == p then
        return
    end
    targetBar.fitGauge(view.cast, targetBar.CAST.w, targetBar.CAST.h, p)
    placeCast(view)
end

function plates.hang(view, depth)
    view.hang = depth
    placeCast(view)
end

local function castOf(view)
    if view.cast then
        return view.cast
    end
    local cast = targetBar.newCast(view.root, plates.CAST.nameX, plates.CAST.nameY)
    cast.label = xiv.CastBar.newLabel(cast.words)
    cast.label:SetPoint("CENTER", cast.frame, "BOTTOM", 0, -plates.CAST.labelY)
    view.cast = cast
    targetBar.fitGauge(cast, targetBar.CAST.w, targetBar.CAST.h, xiv.Layout.pixels(view.root))
    placeCast(view)
    return cast
end

local function bound(view, first, last, below)
    local pad = plates.HIT_PAD
    local bounds = view.bounds
    bounds:ClearAllPoints()
    if view.labelShown then
        bounds:SetPoint("TOPLEFT", first, "TOPLEFT", -pad, pad)
        bounds:SetPoint("BOTTOMRIGHT", last, "BOTTOMRIGHT", pad, -(pad + below))
        return
    end
    if view.barMode ~= "never" then
        bounds:SetPoint("TOPLEFT", view.bar.frame, "TOPLEFT", -pad, pad)
        bounds:SetPoint("BOTTOMRIGHT", view.bar.frame, "BOTTOMRIGHT", pad, -pad)
        return
    end
    bounds:SetPoint("TOPLEFT", view.root, "CENTER", 0, 0)
    bounds:SetPoint("BOTTOMRIGHT", view.root, "CENTER", 0, 0)
end

local function placeQuest(view, rule, count, base, bar, rowLeft, rowRight)
    local Q, B, cell = plates.QUEST, plates.BAR, view.questCell
    local size = Q.size * capHeight()
    local left, right = (cell[4] - 0.5) * size, (cell[5] - 0.5) * size
    local bottom, ceiling = (1 - cell[6]) * size, (1 - cell[3]) * size
    local middle = (bottom + ceiling) / 2
    local spot = rule.questSpot

    local gauge = B.w / 2 + plates.FRAME.inset * plates.HR
    local outerLeft, outerRight = -gauge, gauge
    if view.labelShown then
        outerLeft, outerRight = math.min(-gauge, rowLeft), math.max(gauge, rowRight)
    end

    local x, y = 0, base + Q.rise * capHeight()
    if spot == "nameLeft" then
        x, y = rowLeft - Q.gap - right, mid() - middle
    elseif spot == "nameRight" then
        x, y = rowRight + Q.gap - left, mid() - middle
    elseif spot == "barLeft" then
        x, y = outerLeft - Q.gap - right, -bar - B.h / 2 - middle
    elseif spot == "barRight" then
        x, y = outerRight + Q.gap - left, -bar - B.h / 2 - middle
    elseif spot == "below" then
        y = -bar - B.h - Q.gap - ceiling
    end
    x, y = x + rule.questX, y + rule.questY

    view.quest:SetSize(size, size)
    view.quest:ClearAllPoints()
    view.quest:SetPoint("BOTTOM", view.root, "CENTER", x, y)
    view.questLeft, view.questRight = x + left, x + right
    view.questBottom, view.questCeiling = y + bottom, y + ceiling
    if not count then
        return
    end

    local fs = view.count.fs
    local width = textWidth(view.count, view.countText, plates.NAME_SIZE, xiv.Appearance.NUMBER)
    fs:ClearAllPoints()
    if spot == "nameLeft" or spot == "barLeft" then
        fs:SetPoint("RIGHT", view.quest, "BOTTOM", left, middle)
        view.questLeft = view.questLeft - width
        return
    end
    fs:SetPoint("LEFT", view.quest, "BOTTOM", right, middle)
    view.questRight = view.questRight + width
end

local function arrange(view)
    local rule = plates.rules[view.group]
    local enemy = view.form == "enemy"
    local job = rule.job and view.jobShown
    local tag = rule.guild and view.tagShown
    local title = rule.title and view.titleShown
    local quest = rule.quests and view.questShown and not (view.markShown and rule.questSpot == "name")
    local count = quest and rule.count and view.countShown
    showGlyph(view.lv, enemy)
    for i, digit in ipairs(view.digits) do
        showGlyph(digit, enemy and i <= view.digitCount)
    end
    targetBar.showText(view.unknown, enemy and view.digitCount == 0)
    showGlyph(view.letterGlyph, view.letter ~= nil)
    view.icon:SetShown(enemy and view.rank ~= nil)
    xiv.JobIcons.show(view.job, job)
    targetBar.showText(view.tag, tag)
    targetBar.showText(view.title, title)
    showGlyph(view.open, title)
    showGlyph(view.close, title)
    view.quest:SetShown(quest)
    targetBar.showText(view.count, count)

    local lead = leadOf(view)
    local letterWidth = letterSpan(view)
    local trail = letterWidth
    if tag then
        trail = trail + plates.TAG_GAP + textWidth(view.tag, view.tagText, plates.NAME_SIZE, xiv.Appearance.TEXT)
    end

    local name = view.name.fs
    name:ClearAllPoints()
    local M = mid()
    name:SetPoint("CENTER", view.root, "CENTER", (lead - trail) / 2, M)

    local first, last = name, name
    if enemy then
        local pen = -lead
        placeGlyph(view.lv, name, "LEFT", pen)
        pen = pen + view.lv.advance
        for i = 1, view.digitCount do
            placeGlyph(view.digits[i], name, "LEFT", pen)
            pen = pen + view.digits[i].advance
        end
        view.unknown.fs:ClearAllPoints()
        view.unknown.fs:SetPoint("LEFT", name, "LEFT", pen, 0)
        view.icon:ClearAllPoints()
        view.icon:SetPoint("RIGHT", name, "LEFT", plates.ICON.reach - lead, plates.ICON.rise - M)
        first = view.rank and view.icon or view.lv.edge
    end
    if view.letter then
        placeGlyph(view.letterGlyph, name, "RIGHT", -plates.LETTER_PULL)
        last = view.letterGlyph.edge
    end
    if tag then
        view.tag.fs:ClearAllPoints()
        view.tag.fs:SetPoint("LEFT", name, "RIGHT", letterWidth + plates.TAG_GAP, 0)
        last = view.tag.fs
    end
    if job then
        view.job:ClearAllPoints()
        view.job:SetPoint("RIGHT", name, "LEFT", -lead - plates.JOB.gap, capHeight() / 2 - M)
        first = view.job
    end

    local B = plates.BAR
    local below, base, bar = B.drop + B.h, 0, B.drop
    local floor = rowDepth(job)
    if title then
        sizeTitle(view, rule.titleSize)
        local drop = titleDrop(view)
        floor = drop + plates.DESCENT * xiv.Appearance.scaled(plates.NAME_SIZE) * view.titleSize
        local line = view.title.fs
        line:ClearAllPoints()
        line:SetPoint("CENTER", view.root, "CENTER", 0, M * view.titleSize - drop)
        placeGlyph(view.open, line, "LEFT", -view.open.advance)
        placeGlyph(view.close, line, "RIGHT", gapOf(view.close))
        bar = drop + B.drop
        below, base = drop, -drop
        if view.barMode ~= "never" then
            below = bar + B.h
        end
    end
    local top = 0
    if rule.barSpot == "under" and not title then
        bar = math.max(bar, rowDepth(job) + B.gap)
        below = bar + B.h
    elseif rule.barSpot == "over" then
        bar = -(rowTop(job) + B.gap + B.h)
        below = floor
    end
    bar = bar - rule.barY
    placeBar(view, bar)
    if view.barMode ~= "never" then
        top = math.max(top, -bar)
        floor = math.max(floor, bar + B.h)
    end
    view.floor = floor
    view.castFloor = floor
    if quest then
        local rowLeft = (lead - trail) / 2 - nameWidth(view) / 2 - lead
        if job then
            rowLeft = rowLeft - plates.JOB.gap - plates.JOB.size
        elseif enemy and view.rank then
            rowLeft = rowLeft - plates.ICON.size + plates.ICON.reach
        end
        local rowRight = (lead - trail) / 2 + nameWidth(view) / 2 + trail
        placeQuest(view, rule, count, base, bar, rowLeft, rowRight)
        if rule.questSpot == "name" then
            top = view.questCeiling
        elseif rule.questSpot == "below" then
            view.castFloor = math.max(floor, -view.questBottom)
        end
    end
    placeCast(view)
    view.ceiling = math.max(capHeight(), top)
    placeMark(view, base, top)
    bound(view, first, last, below)
end

local function comboOn(view)
    if view.plate ~= C_NamePlate.GetNamePlateForUnit("target") then
        return false
    end
    return (xiv.ask(GetComboPoints, "player", "target") or 0) > 0
end

local function fade(view)
    local mode = view.barMode
    if mode == "fight" and (view.category == "engaged" or comboOn(view)) then
        view.bar.frame:SetAlpha(1)
        return
    end
    if mode == "hurt" or mode == "fight" then
        view.bar.frame:SetAlpha(UnitHealthPercent(view.unit, false, targetBar.missing))
        return
    end
    view.bar.frame:SetAlpha(1)
end

local function fadeTarget()
    local last = plates.targetView
    local plate = C_NamePlate.GetNamePlateForUnit("target")
    local view = plate and plates.views[plate]
    plates.targetView = view
    if last and last ~= view and last.unit then
        fade(last)
    end
    if view and view.unit then
        fade(view)
    end
end

local function wanted(mode, fighting, targeted)
    if mode == "always" then
        return true
    end
    if mode == "never" then
        return false
    end
    if mode == "target" then
        return targeted
    end
    if mode == "combat" then
        return fighting
    end
    return not fighting
end

local function show(view)
    local rule = plates.rules[view.group]
    local targeted = rule.name == "target" and view.plate == C_NamePlate.GetNamePlateForUnit("target")
    local label = wanted(rule.name, plates.fighting, targeted)
    if not view.stale and label == view.labelShown and rule.bar == view.barMode then
        return
    end
    view.stale = false
    view.labelShown = label
    view.words:SetShown(label)
    if rule.bar ~= view.barMode then
        view.barMode = rule.bar
        view.bar.frame:SetShown(rule.bar ~= "never")
        fade(view)
    end
    arrange(view)
end

local function readCast(view)
    if not plates.rules[view.group].casts then
        if view.cast then
            targetBar.stopCast(view.cast)
        end
        return
    end
    if view.cast or targetBar.casting(view.unit) then
        targetBar.showCast(castOf(view), view.unit)
    end
end

local function restyle(view)
    local unit = view.unit
    local category = categoryOf(unit, view.form, view.player)
    local regrouped = false
    if category ~= view.category then
        paint(view, category)
        local group = plates.GROUP_OF[category]
        if group ~= view.group then
            view.group = group
            view.stale = true
            regrouped = true
        end
        fade(view)
    end
    local letter = nil
    if view.form == "enemy" then
        letter = letterFor(unit, category)
    end
    if letter ~= view.letter then
        view.letter = letter
        view.stale = true
        if letter then
            setGlyph(view.letterGlyph, string.char(64 + letter))
        end
    end
    show(view)
    if regrouped then
        readCast(view)
    end
end

local function shade(view)
    local key = nil
    if plates.dots and view.form == "enemy" then
        key = view.dotKey
    end
    xiv.Dots.paint(view.bar.shade, view.unit, key)
end

local function health(view, interpolation)
    local unit = view.unit
    local bar = view.bar
    bar.fill:SetMinMaxValues(0, UnitHealthMax(unit))
    bar.fill:SetValue(UnitHealth(unit), interpolation)
    fade(view)
    shade(view)
end

local function predict(view)
    local unit = view.unit
    local bar = view.bar
    local max = UnitHealthMax(unit)

    local absorb, heal = 0, 0
    if plates.shields then
        absorb = UnitGetTotalAbsorbs(unit)
        if type(absorb) == "nil" then
            absorb = 0
        end
    end
    if plates.heals then
        heal = UnitGetIncomingHeals(unit)
        if type(heal) == "nil" then
            heal = 0
        end
    end

    bar.shield:SetMinMaxValues(0, max)
    bar.shield:SetValue(absorb)
    bar.heal:SetMinMaxValues(0, max)
    bar.heal:SetValue(heal)
end

plates.health = health
plates.predict = predict

local function lookUpNpc(view, unit, tip)
    local rule = plates.rules.npc
    local id = marks.npcId(unit)
    local related = rule.quests and marks.related(unit)
    if not tip and (related or rule.title and not titles.known(id)) then
        tip = marks.tip(unit)
    end
    if rule.title then
        setTitle(view, titles.title(id, tip))
    end
    if rule.quests then
        setQuest(view, marks.npc(id, related, tip))
    end
end

local function lookUpEnemy(view, unit, tip)
    local rule = plates.rules.enemy
    if not rule.quests or not marks.busy() then
        return
    end
    local kind, progress = marks.enemy(tip or marks.tip(unit))
    setQuest(view, kind, "target")
    setCount(view, progress)
end

local function lookUp(view, tip)
    view.titleShown = false
    view.questShown = false
    view.countShown = false
    if view.player then
        return
    end
    if view.form == "npc" then
        lookUpNpc(view, view.unit, tip)
        return
    end
    lookUpEnemy(view, view.unit, tip)
end

local function read(view)
    local unit = view.unit
    view.player = UnitIsPlayer(unit) == true
    local townsfolk, tip = townsfolkOf(unit, view.player)
    view.townsfolk = townsfolk
    view.form = formOf(unit, townsfolk)
    view.dotKey = xiv.Dots.keyOf(unit)
    targetBar.setText(view.name, UnitName(unit))
    view.tagShown = false
    view.jobShown = false
    view.jobClass = nil
    view.rank = nil
    view.digitCount = 0
    if view.form == "enemy" then
        setLevel(view, xiv.ask(UnitLevel, unit))
        setIcon(view, rankOf(unit))
    end
    if view.player then
        local _, class = UnitClass(unit)
        setJob(view, class)
        setTag(view, xiv.ask(GetGuildInfo, unit))
    end
    lookUp(view, tip)
    mark(view)
    view.category = nil
    view.group = nil
    view.letter = nil
    view.stale = true
    restyle(view)
    health(view, Enum.StatusBarInterpolation.Immediate)
    predict(view)
end

local function restyleOrRead(view)
    if view.townsfolk and (view.form == "npc") == xiv.Arrow.engaged(view.unit) then
        read(view)
        return
    end
    restyle(view)
end

local function baseScale()
    return UIParent:GetEffectiveScale()
end

local function scale()
    return baseScale() * xiv.setting("plateScale") / 100
end

plates.scale = scale

local function placeRoot(view)
    view.root:SetScale(scale())
    view.root:ClearAllPoints()
    view.root:SetPoint("CENTER", view.plate, "CENTER", 0, xiv.setting("plateY") * 100 / xiv.setting("plateScale"))
    fitBars(view)
end

local function claimClicks(plate, view)
    if not plate:CanChangeHitTestPoints() then
        return
    end
    plate:SetAllHitTestPoints(view.bounds)
    plate:SetStackingBoundsFrame(view.bounds)
end

local function reclaim(frame)
    local plate = frame:GetNamePlateFrame()
    if plates.held[plate] ~= frame then
        return
    end
    claimClicks(plate, plates.views[plate])
end

local function hideGame(plate)
    local frame = plate.UnitFrame
    plates.held[plate] = frame
    frame:SetParent(hider)
    for _, key in ipairs(plates.KEEP) do
        frame[key]:SetParent(plate)
    end
    if not plates.hooked[frame] then
        plates.hooked[frame] = true
        hooksecurefunc(frame, "UpdateHitTestArea", reclaim)
    end
end

local function keepBack(plate)
    local frame = plates.held[plate]
    plates.held[plate] = nil
    for _, key in ipairs(plates.KEEP) do
        frame[key]:SetParent(frame)
    end
    return frame
end

local function owns(unit)
    local plate = C_NamePlate.GetNamePlateForUnit(unit)
    if not plate or plate == C_NamePlate.GetNamePlateForUnit("player") or UnitNameplateShowsWidgetsOnly(unit) then
        return nil
    end
    return plate
end

local function marked(plate)
    return plate == C_NamePlate.GetNamePlateForUnit("target") or plate == C_NamePlate.GetNamePlateForUnit("focus")
end

local function attach(unit)
    local plate = owns(unit)
    if not plate then
        return
    end
    local view = viewFor(plate)
    view.unit = unit
    plates.byUnit[unit] = view
    placeRoot(view)
    read(view)
    hideGame(plate)
    claimClicks(plate, view)
    view.root:Show()
    if marked(plate) then
        xiv.Arrow.update(false)
    end
end

local function detach(unit)
    local view = plates.byUnit[unit]
    if not view then
        return
    end
    plates.byUnit[unit] = nil
    view.unit = nil
    view.root:Hide()
    keepBack(view.plate)
end

local function giveBack(view)
    local plate = view.plate
    local frame = keepBack(plate)
    frame:SetParent(plate)
    frame:SetAllPoints(plate)
    frame:UpdateHitTestArea(NamePlateSetupOptions)
    plate:SetStackingBoundsFrame(plate)
    view.root:Hide()
    plates.byUnit[view.unit] = nil
    view.unit = nil
end

function plates.tipFor(plate)
    local view = plates.views[plate]
    if view and view.unit then
        return view.tip
    end
    return nil
end

function plates.daylight()
    return C_AddOns.IsAddOnLoaded(plates.DAYLIGHT_ADDON)
end

function plates.shows()
    return xiv.setting("nameplates") == "ffxiv" and not plates.daylight()
end

function plates.note()
    if xiv.setting("nameplates") == "ffxiv" and plates.daylight() then
        return tr("DaylightUI draws its own nameplates, so these step aside. Turn off DaylightUI Nameplates in the AddOns list to see these.")
    end
    return nil
end

function plates.refresh()
    for _, view in pairs(plates.byUnit) do
        placeRoot(view)
    end
    local on = plates.shows()
    xiv.Dots.want("plates", plates.dots and on)
    if on == plates.on then
        plates.pending = false
        return
    end
    if InCombatLockdown() then
        plates.pending = true
        return
    end
    plates.pending = false
    plates.on = on
    if not on then
        for _, view in pairs(plates.byUnit) do
            giveBack(view)
        end
        xiv.Arrow.update(false)
        return
    end
    for _, plate in ipairs(C_NamePlate.GetNamePlates()) do
        attach(plate:GetUnit())
    end
end

function plates.changed()
    configure()
    for _, view in pairs(plates.byUnit) do
        setJob(view, view.jobClass)
        lookUp(view)
        paint(view, view.category)
        view.stale = true
        show(view)
        predict(view)
        shade(view)
        readCast(view)
    end
end

function plates.restyleAll()
    for _, view in pairs(plates.byUnit) do
        restyleOrRead(view)
    end
end

plates.newView = newView

local function reach(view)
    local block = leadOf(view) + nameWidth(view) + letterSpan(view)
    if view.tagShown then
        block = block + plates.TAG_GAP + textWidth(view.tag, view.tagText, plates.NAME_SIZE, xiv.Appearance.TEXT)
    end
    local hang = 0
    if view.jobShown then
        hang = plates.JOB.gap + plates.JOB.size
    elseif view.rank then
        hang = plates.ICON.size - plates.ICON.reach
    end
    local gauge = plates.BAR.w / 2 + plates.FRAME.inset * plates.HR
    local line = 0
    if view.titleShown then
        line = textWidth(view.title, view.titleText, plates.NAME_SIZE * view.titleSize, xiv.Appearance.TEXT)
            + view.open.advance + view.close.advance
    end
    local cast = 0
    if view.cast and view.cast.frame:IsShown() then
        cast = targetBar.CAST.w / 2 + plates.CAST.side
    end
    local half = math.max(gauge, block / 2, line / 2, cast)
    local left, right = math.max(half, block / 2 + hang), half
    if view.questShown and plates.rules[view.group].quests then
        left = math.max(left, -view.questLeft)
        right = math.max(right, view.questRight)
    end
    return left, right
end

local function extent(view)
    local P = plates.PANEL
    local rule = plates.rules[view.group]
    local above, below = P.above, P.below
    if rule.title and view.titleShown then
        below = titleDrop(view) + P.below
        if view.barMode == "never" then
            below = below - plates.BAR.drop - plates.BAR.h
        end
    end
    if rule.quests and view.questShown then
        above = math.max(above, view.questCeiling)
        below = math.max(below, -view.questBottom)
    end
    if view.markShown then
        above = math.max(above, view.markCeiling)
    end
    above = math.max(above, view.ceiling + P.above - capHeight())
    below = math.max(below, view.floor + P.below - plates.BAR.drop - plates.BAR.h)
    if view.cast and view.cast.frame:IsShown() then
        local C = plates.CAST
        below = math.max(below, view.castTop + targetBar.CAST.h + C.labelY + C.labelH / 2 + C.nameGap)
    end
    return above, below
end

local function drawCast(view, name)
    if not name then
        if view.cast then
            targetBar.stopCast(view.cast)
        end
        return
    end
    local cast = castOf(view)
    cast.fill:SetMinMaxValues(0, 1)
    cast.fill:SetValue(plates.PANEL.cast)
    targetBar.setText(cast.text, name)
    targetBar.tintCast(cast, false, true)
    cast.frame:Show()
end

local function drawSample(view, who, card, category, marker)
    view.form = who.form
    targetBar.setText(view.name, who.name)
    setGlyph(view.lv, "lv")
    placeMarks(view)
    setLevel(view, who.level)
    setIcon(view, who.rank)
    setJob(view, who.class)
    setTag(view, who.guild)
    setTitle(view, who.title)
    setQuest(view, not card.plain and who.quest or nil, who.state)
    setCount(view, not card.plain and who.progress or nil)
    view.markShown = marker ~= nil
    if marker then
        SetRaidTargetIconTexture(view.mark, marker)
    end
    view.mark:SetShown(view.markShown)
    paint(view, category)
    view.group = plates.GROUP_OF[category]

    view.letter = nil
    if who.form == "enemy" then
        view.letter = card.letter
    end
    if view.letter then
        setGlyph(view.letterGlyph, string.char(64 + view.letter))
    end

    local rule = plates.rules[view.group]
    view.labelShown = wanted(rule.name, card.fighting, card.targeted)
    view.words:SetShown(view.labelShown)
    view.barMode = rule.bar
    view.bar.frame:SetShown(rule.bar ~= "never")
    local alpha = 1
    if card.hp >= 1 and (rule.bar == "hurt" or rule.bar == "fight" and category ~= "engaged") then
        alpha = 0
    end
    view.bar.frame:SetAlpha(alpha)
    arrange(view)

    local P, bar = plates.PANEL, view.bar
    local enemy = who.form == "enemy"
    bar.fill:SetValue(card.hp)
    bar.shade:SetValue(enemy and plates.dots and P.dot or 0)
    bar.shield:SetValue(not enemy and plates.shields and P.shield or 0)
    bar.heal:SetValue(not enemy and plates.heals and P.heal or 0)
    drawCast(view, rule.casts and card.cast or nil)
    local left, right = reach(view)
    local above, below = extent(view)
    return left, right, above, below
end

plates.drawSample = drawSample

local function newPanel(stage)
    local root = CreateFrame("Frame", nil, stage)
    root:SetSize(1, 1)
    local panel = { root = root, views = {}, captions = {}, span = { left = 0, right = 0, above = 0, below = 0 } }
    local C = plates.CAPTION
    for i = 1, math.max(#plates.CARDS, #plates.ENEMY_CARDS, #plates.SIZE_CARDS) do
        local view = newView(root)
        local caption = root:CreateFontString(nil, "OVERLAY")
        caption:SetFont(targetBar.NAME_FONT, C.size, "")
        caption:SetTextColor(C.color[1], C.color[2], C.color[3])
        panel.views[i] = view
        panel.captions[i] = caption
    end
    return panel
end

local function grow(span, left, right, above, below)
    span.left = math.max(span.left, left)
    span.right = math.max(span.right, right)
    span.above = math.max(span.above, above)
    span.below = math.max(span.below, below)
end

local function drawGroup(panel, who, span)
    for i, card in ipairs(who.cards) do
        grow(span, drawSample(panel.views[i], who, card, card.category or who.category))
        panel.captions[i]:SetText(card.caption)
    end
end

local function drawSizes(panel, span, marker)
    for i, card in ipairs(plates.SIZE_CARDS) do
        grow(span, drawSample(panel.views[i], plates.SAMPLE_UNITS[card.who], card, card.category,
            card.who == "enemy" and marker or nil))
    end
end

local function layOut(panel, count, span, columns, caption)
    local P = plates.PANEL
    local cell = span.left + span.right
    local pitch = span.above + span.below + caption + P.gap
    local width = columns * (cell + P.gap) - P.gap
    local height = math.ceil(count / columns) * pitch - P.gap
    for i, view in ipairs(panel.views) do
        local on = i <= count
        view.root:SetShown(on)
        panel.captions[i]:SetShown(on and caption > 0)
        if on then
            local column, row = (i - 1) % columns, math.floor((i - 1) / columns)
            view.root:ClearAllPoints()
            view.root:SetPoint("CENTER", panel.root, "CENTER", column * (cell + P.gap) + span.left - width / 2,
                height / 2 - row * pitch - span.above)
            panel.captions[i]:ClearAllPoints()
            panel.captions[i]:SetPoint("TOP", view.root, "CENTER", 0, -span.below)
        end
    end
    return width, height
end

local function fit(panel, stage, width, height, span)
    local P = plates.PANEL
    local room = math.min((stage:GetWidth() - 2 * P.pad) / (width * span),
        (stage:GetHeight() - 2 * P.pad) / (height * span))
    local zoom = room
    if room >= 1 then
        zoom = math.min(P.zoom, math.floor(room))
    end

    local root = panel.root
    root:SetScale(zoom * scale() / stage:GetEffectiveScale())
    root:ClearAllPoints()
    root:SetPoint("CENTER", stage, "CENTER", 0, 0)
    for _, view in ipairs(panel.views) do
        fitBars(view)
    end
    return root, zoom
end

function plates.sample(stage, groupKey, marker)
    if not plates.shows() then
        return nil
    end
    local panel = plates.panel
    if not panel then
        panel = newPanel(stage)
        plates.panel = panel
    end

    local P = plates.PANEL
    local span = panel.span
    span.left, span.right, span.above, span.below = 0, 0, 0, 0
    local count, columns, caption, zoom
    if groupKey then
        local who = plates.SAMPLE_UNITS[groupKey]
        drawGroup(panel, who, span)
        count, columns, caption = #who.cards, math.min(#who.cards, P.columns), P.caption
        zoom = scale() / stage:GetEffectiveScale()
    else
        drawSizes(panel, span, marker)
        count, columns, caption = #plates.SIZE_CARDS, 1, 0
        zoom = P.most * baseScale() / stage:GetEffectiveScale()
    end

    local width, height = layOut(panel, count, span, columns, caption)
    return fit(panel, stage, width, height, zoom)
end

local function showAll()
    for _, view in pairs(plates.byUnit) do
        show(view)
    end
end

local function rescale()
    for _, view in pairs(plates.views) do
        setGlyph(view.lv, "lv")
        setGlyph(view.open, "open", view.titleSize)
        setGlyph(view.close, "close", view.titleSize)
        placeMarks(view)
    end
    for _, view in pairs(plates.byUnit) do
        setLevel(view, xiv.ask(UnitLevel, view.unit))
        if view.letter then
            setGlyph(view.letterGlyph, string.char(64 + view.letter))
        end
    end
    plates.changed()
end

xiv.Appearance.watch(rescale)

local function fontLanded()
    for _, view in pairs(plates.byUnit) do
        view.stale = true
        show(view)
    end
end

xiv.watchFonts(fontLanded)

local function dotsChanged(key)
    for _, view in pairs(plates.byUnit) do
        if key == nil or view.dotKey == key then
            shade(view)
        end
    end
end

xiv.Dots.watch(dotsChanged)

local function questsChanged()
    for _, view in pairs(plates.byUnit) do
        if not view.player then
            lookUp(view)
            view.stale = true
            show(view)
        end
    end
end

marks.watch(questsChanged)

local function forgetLetters()
    for guid in pairs(plates.letters) do
        plates.letters[guid] = nil
    end
    for i in pairs(plates.lettered) do
        plates.lettered[i] = nil
    end
end

local function onDriver(_, event, unit)
    if not plates.on then
        return
    end
    if event == "NAME_PLATE_UNIT_ADDED" then
        attach(unit)
    elseif event == "NAME_PLATE_UNIT_REMOVED" then
        detach(unit)
    end
end

NamePlateDriverFrame:HookScript("OnEvent", onDriver)

local function onRead(_, unit)
    local view = plates.byUnit[unit]
    if view then
        read(view)
    end
end

local function onPaint(_, unit)
    local view = plates.byUnit[unit]
    if view then
        restyleOrRead(view)
    end
end

local function onHealth(_, unit)
    local view = plates.byUnit[unit]
    if view then
        health(view, Enum.StatusBarInterpolation.ExponentialEaseOut)
    end
end

local function onCast(_, unit)
    local view = plates.byUnit[unit]
    if view then
        readCast(view)
    end
end

local function onPredict(_, unit)
    if not plates.predicting then
        return
    end
    local view = plates.byUnit[unit]
    if view then
        predict(view)
    end
end

for _, event in ipairs(plates.READ_EVENTS) do
    xiv.on(event, onRead)
end

for _, event in ipairs(plates.PAINT_EVENTS) do
    xiv.on(event, onPaint)
end

for _, event in ipairs(plates.HEALTH_EVENTS) do
    xiv.on(event, onHealth)
end

for event in pairs(targetBar.CAST_EVENTS) do
    xiv.on(event, onCast)
end

for _, event in ipairs(plates.PREDICT_EVENTS) do
    xiv.on(event, onPredict)
end

for _, event in ipairs(plates.ROSTER_EVENTS) do
    xiv.on(event, plates.restyleAll)
end

xiv.on("RAID_TARGET_UPDATE", function()
    for _, view in pairs(plates.byUnit) do
        mark(view)
        show(view)
    end
end)

xiv.on("PLAYER_TARGET_CHANGED", function()
    if plates.byTarget then
        showAll()
    end
    fadeTarget()
end)

local comboWatch = CreateFrame("Frame")
comboWatch:RegisterUnitEvent("UNIT_POWER_FREQUENT", "player")
comboWatch:SetScript("OnEvent", function(_, _, _, kind)
    if kind == plates.COMBO then
        fadeTarget()
    end
end)
plates.comboWatch = comboWatch

xiv.on("PLAYER_REGEN_DISABLED", function()
    plates.fighting = true
    if plates.byCombat then
        showAll()
    end
end)

xiv.on("PLAYER_REGEN_ENABLED", function()
    plates.fighting = false
    forgetLetters()
    plates.restyleAll()
    if plates.pending then
        plates.refresh()
    end
end)

local function start()
    configure()
    plates.fighting = InCombatLockdown()
    plates.refresh()
end

xiv.on("UI_SCALE_CHANGED", plates.refresh)
xiv.on("DISPLAY_SIZE_CHANGED", plates.refresh)
xiv.onLoad(start)
