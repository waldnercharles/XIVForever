local _, xiv = ...

local tr = xiv.text

local duty = {}
xiv.DutyList = duty

local function rgb(r, g, b)
    return { r / 255, g / 255, b / 255 }
end

duty.FONT = xiv.wordFont("AxisRegular.ttf")
duty.ATLAS = xiv.MEDIA .. "Textures\\DutyList"
duty.ATLAS_SIZE = { 256, 64 }
duty.CHIPS = { next = { 0, 0, 24, 24 }, done = { 32, 0, 24, 24 } }
duty.RUN = {
    header = tr("Duty Information"),
    defeat = tr("Defeat %s: %d/1"),
    progress = tr("Duty Progress: %d/%d"),
    hidden = "???",
    kinds = { party = true, raid = true },
    most = 8,
    listed = 6,
    icon = { 152, 0, 24, 24 },
    track = { 184, 0, 42, 10 },
    fill = { 184, 16, 36, 4 },
    filled = 0.33,
    glow = 3,
    named = 27,
    gap = 7,
    rule = { under = 11.7, over = 18.3, thick = 2, reach = 17, alpha = 0.17 },
    timer = {
        size = 18,
        palette = { core = rgb(150, 193, 221), glow = rgb(22, 86, 114) },
        below = 28.5,
        after = 21.3,
        clock = { 0, 32, 24, 24 },
        clockSize = 23,
        dungeon = { 32, 32, 32, 32 },
        dungeonSize = 16,
        gap = 17,
        apart = 8,
        every = 1,
        resume = 3600,
    },
    leave = { time = 0.35, rise = 0.5, fade = 0.6 },
}
duty.PILLS = { glow = { 64, 0, 80, 40 } }
duty.PILL_CAP = 20
duty.PILL_PAD = { x = 8, y = 3 }
duty.HOVER = 0.45
duty.BACKDROP = { alpha = 0.5, pad = 10, cap = 12 }
duty.MARKS = xiv.MEDIA .. "Textures\\QuestMarks"
duty.TITLE = { size = 13.9, palette = { core = rgb(248, 234, 202), glow = rgb(105, 82, 18) } }
duty.STEP = { size = 12, palette = { core = rgb(205, 230, 240), glow = rgb(22, 86, 114) } }
duty.ZONE = { core = rgb(214, 198, 160), glow = rgb(90, 70, 20) }
duty.DONE_STEP = { core = rgb(150, 226, 140), glow = rgb(22, 80, 30) }
duty.COUNT_COLORS = { rgb(236, 110, 96), rgb(240, 214, 110), rgb(150, 226, 140) }
duty.TINT_GLOW = 0.35
duty.RINGS = { { key = "glow", r = 0.5, a = 0.1 }, { key = "glow", r = 1.2, a = 0.5 } }
duty.DONE = 0.6
duty.COLUMN = 13.9
duty.ICON = 29.8
duty.CHIP = 23.6
duty.ITEM = 16
duty.ITEM_GAP = 3.3
duty.PITCH = { first = 22.1, step = 20.1, quest = 31.1, line = 1.31 }
duty.ASCENT = 0.88
duty.CAP = 0.768
duty.X_HEIGHT = 0.577
duty.MOST = 10
duty.PARTY_SIZE = 4
duty.DELAY = 0.15
duty.PREVIEW = 3
duty.SIDE = { pad = 16, zoom = 2 }
duty.COUNT = "^(%d+/%d+) (.+)$"
duty.PERCENT = "^(%d+%%) (.+)$"
duty.FRACTION = "(%d+)/(%d+)"
duty.EVENTS = { "QUEST_LOG_UPDATE", "QUEST_WATCH_LIST_CHANGED", "QUEST_WATCH_UPDATE", "QUEST_ACCEPTED",
    "QUEST_REMOVED", "QUEST_TURNED_IN", "ZONE_CHANGED_NEW_AREA", "PLAYER_ENTERING_WORLD", "SUPER_TRACKING_CHANGED",
    "PLAYER_REGEN_DISABLED", "GROUP_ROSTER_UPDATE", "ENCOUNTER_END", "BOSS_KILL",
    "UPDATE_INSTANCE_INFO" }
duty.RUN_EVENT = "DUNGEON_RUN_CHANGED"
duty.PROGRESS_EVENTS = { "QUEST_WATCH_UPDATE", "QUEST_ACCEPTED" }
duty.DAYLIGHT = "tracker"
duty.DAYLIGHT_ADDON = "DaylightUI_Quests"
duty.QUESTIE = "Questie"
duty.QUESTIE_DELAY = 1
duty.TRACKER_SETUP = { "AddContainer", "AssignModulesOrder", "SetModuleContainer" }
duty.POLESTAR = "XIVForever"
duty.TRAVEL_EVERY = 10
duty.SUGGESTED = 5
duty.CATEGORIES = { "Leveling", "Class", "Professions", "Reputation", "Exploration", "Legacy", "Collectibles",
    "Miscellaneous" }
duty.DUNGEON_CALLS = { "IsEnabled", "Load", "List", "EnemyCapital", "PickupPlan", "HandinPlan", "PickUp", "HandIn",
    "GuideTo", "Open" }
duty.SIDES = { Alliance = "A", Horde = "H" }
duty.NO_PLAN = {}
duty.GUIDE_FAILS = {
    tabs = tr("Polestar has six guides open, its limit. Close one to open another."),
    nothing = tr("Polestar found nothing left to do for that dungeon."),
}
duty.ABANDON = tr("Abandon \"%s\"?")
duty.ABANDON_ITEMS = tr("Abandon \"%s\"? You'll lose %s.")
duty.waypoint = nil
duty.HAND = 24
duty.HAND_GAP = 3
duty.SLIDE = 0.07
duty.SAMPLE_ITEM = "Interface\\Icons\\INV_Misc_Bag_10"
duty.SAMPLES = {
    { title = tr("Kobold Camp Cleanup"), kind = "side", level = 7, zone = tr("Elwynn Forest"), party = 1,
        steps = { { text = tr("Kobold Vermin slain 4/10") } } },
    { title = tr("Wanted: Hogger"), kind = "side", level = 11, zone = tr("Elwynn Forest"), complete = true, tag = tr("Elite"),
        steps = { { text = tr("Return to Marshal Dughan in Goldshire.") } } },
    { title = tr("The Defias Brotherhood"), kind = "main", level = 22, zone = tr("Westfall"), tag = tr("Dungeon"),
        steps = { { text = tr("Defias Hideout found"), done = true }, { text = tr("Edwin VanCleef slain 0/1") } } },
    { title = tr("The Lost Tools"), kind = "side", level = 9, zone = tr("Westfall"), item = true,
        steps = { { text = tr("Miner's Pick used on the cave wall 1/3") } } },
    { title = tr("A Warrior's Training"), kind = "feature", level = 10, zone = tr("Stormwind City"),
        steps = { { text = tr("Speak with Harry Burlguard in Stormwind.") } } },
}
duty.SAMPLE_GUIDE = { title = tr("Marshal Dughan"), seconds = 150 }
duty.SAMPLE_RUN = { name = tr("The Deadmines"),
    defeated = { tr("Rhahk'Zor"), tr("Sneed's Shredder") }, next = tr("Gilnid"), hidden = 3,
    quest = 3, elapsed = 754 }
duty.SAMPLE_RAID = { name = tr("Molten Core"),
    defeated = { tr("Lucifron"), tr("Magmadar"), tr("Gehennas") }, next = tr("Garr"), hidden = 6,
    elapsed = 2843 }

duty.records = {}
duty.picked = {}
duty.ids = {}
duty.info = {}
duty.logOrder = {}
duty.serial = 0
duty.shown = 0
duty.real = false
duty.due = false
duty.previewUntil = 0
duty.ready = {}
duty.readyNext = {}
duty.primed = false
duty.guided = nil
duty.target = nil
duty.travel = { seconds = nil, key = nil, at = -math.huge }
duty.guide = { kind = "main", state = "next", title = "", steps = { {} }, count = 0, level = 0, guide = true }
duty.starved = false
duty.muted = false
duty.hooked = false
duty.silenced = setmetatable({}, { __mode = "k" })
duty.buttons = {}
duty.placing = false
duty.panel = nil
duty.sort = { here = false, last = false, mode = "game", frozen = nil }
duty.navRows = {}
duty.cursor = { row = nil, step = nil, part = nil, hand = nil, entry = nil, x = 0, y = 0, fromX = 0, fromY = 0, slideAt = 0 }
duty.run = { shown = false, name = "", count = 0, rows = {}, questCount = 0, quests = {}, held = {}, entered = nil }
duty.bosses = { own = nil, last = nil, shownLast = nil, shownText = nil, primed = false,
    shown = {} }
duty.place = { kind = nil, name = nil, title = nil, map = nil, difficulty = 0 }
duty.leaving = { at = nil, order = 0, text = "", done = true, counted = true, share = 1, fresh = {} }
duty.blockShown = false
duty.ticker = nil
duty.sampleQuest = {}
duty.sampleRun = { shown = true, name = duty.SAMPLE_RUN.name, count = 0, rows = {} }

local A = xiv.Appearance
local G = xiv.GlowText
local marks = xiv.QuestMarks

local function noop() end

local function queue()
    if duty.due then
        return
    end
    duty.due = true
    C_Timer.After(duty.DELAY, function()
        duty.refresh()
    end)
end

local function scales()
    return xiv.setting("dutyNameSize") / 100, xiv.setting("dutyStepSize") / 100
end

local function newPill(parent, layer, sub)
    local pill = {}
    for i = 1, 3 do
        local texture = parent:CreateTexture(nil, layer, nil, sub)
        texture:SetTexture(duty.ATLAS)
        texture:Hide()
        pill[i] = texture
    end
    return pill
end

local function cutPill(pill, kind)
    local cell, S = duty.PILLS[kind], duty.ATLAS_SIZE
    local x, y, w, h = cell[1], cell[2], cell[3], cell[4]
    local edges = { x, x + duty.PILL_CAP, x + w - duty.PILL_CAP, x + w }
    for i = 1, 3 do
        pill[i]:SetTexCoord(edges[i] / S[1], edges[i + 1] / S[1], y / S[2], (y + h) / S[2])
    end
end

local function showPill(pill, on)
    for i = 1, 3 do
        pill[i]:SetShown(on)
    end
end

local function tintPill(pill, shade, alpha)
    for i = 1, 3 do
        pill[i]:SetVertexColor(shade, shade, shade)
        pill[i]:SetAlpha(alpha)
    end
end

local function placePill(pill, root, right, top, width, height, cap)
    cap = math.min(cap, width / 2)
    pill[3]:ClearAllPoints()
    pill[3]:SetSize(cap, height)
    pill[3]:SetPoint("TOPRIGHT", root, "TOPRIGHT", right, top)
    pill[1]:ClearAllPoints()
    pill[1]:SetSize(cap, height)
    pill[1]:SetPoint("TOPRIGHT", root, "TOPRIGHT", right - width + cap, top)
    pill[2]:ClearAllPoints()
    pill[2]:SetPoint("TOPLEFT", pill[1], "TOPRIGHT")
    pill[2]:SetPoint("BOTTOMRIGHT", pill[3], "BOTTOMLEFT")
end

local function newPalette()
    return { core = { 1, 1, 1 }, glow = { 1, 1, 1 } }
end

local function tint(palette, color)
    local core, glow = palette.core, palette.glow
    core[1], core[2], core[3] = color[1], color[2], color[3]
    local k = duty.TINT_GLOW
    glow[1], glow[2], glow[3] = color[1] * k, color[2] * k, color[3] * k
    return palette
end

local function wrapText(text, size, width)
    G.wrap(text, width, (duty.PITCH.line - 1) * size, "RIGHT")
end

local function newStep(parent)
    local step = { text = G.new(parent, duty.FONT, duty.STEP.size, duty.RINGS, A.TEXT), palette = newPalette(), size = 0 }
    step.chip = parent:CreateTexture(nil, "OVERLAY")
    step.chip:SetTexture(duty.ATLAS)
    return step
end

local function onEnter(hit)
    local row = hit.row
    if xiv.setting("dutyTips") and row.id > 0 then
        GameTooltip:SetOwner(hit, "ANCHOR_LEFT")
        local link = GetQuestLink(row.id)
        if link then
            GameTooltip:SetHyperlink(link)
        end
        GameTooltip:Show()
    end
    showPill(row.glow, true)
end

local function onLeave(hit)
    if GameTooltip:IsOwned(hit) then
        GameTooltip:Hide()
    end
    showPill(hit.row.glow, false)
end

local function openMenu(anchor, items)
    if #items > 0 then
        xiv.HudMenu.open(anchor, items)
    end
end

local function onClick(hit, button)
    local row = hit.row
    if not xiv.setting("dutyClicks") or not row.rec then
        return
    end
    if row.rec.guide then
        if button == "RightButton" then
            openMenu(row.title.fs, duty.menuFor({ kind = "guide" }))
        else
            openMenu(row.title.fs, duty.guideMenu())
        end
        return
    end
    local id = row.id
    if id <= 0 then
        return
    end
    if button == "RightButton" then
        openMenu(row.title.fs, duty.menuFor({ kind = "quest", id = id }))
    elseif IsShiftKeyDown() then
        if not ChatFrameUtil.TryInsertQuestLinkForQuestID(id) then
            C_QuestLog.RemoveQuestWatch(id)
        end
    elseif IsControlKeyDown() then
        duty.openLog(id)
    else
        duty.focus(id)
    end
    queue()
end

local function newRow(view)
    local parent = view.root
    local row = { steps = {}, used = 0, itemShown = false, palette = newPalette(), size = 0, id = 0 }
    row.glow = newPill(parent, "BACKGROUND", 1)
    cutPill(row.glow, "glow")
    tintPill(row.glow, 1, duty.HOVER)
    row.title = G.new(parent, duty.FONT, duty.TITLE.size, duty.RINGS, A.TEXT)
    row.mark = parent:CreateTexture(nil, "OVERLAY")
    row.mark:SetTexture(duty.MARKS, nil, nil, "TRILINEAR")
    row.item = parent:CreateTexture(nil, "OVERLAY")
    row.item:SetTexCoord(xiv.ICON_CROP, 1 - xiv.ICON_CROP, xiv.ICON_CROP, 1 - xiv.ICON_CROP)
    if view.live then
        row.hit = CreateFrame("Button", nil, parent)
        row.hit.row = row
        row.hit:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        row.hit:SetScript("OnEnter", onEnter)
        row.hit:SetScript("OnLeave", onLeave)
        row.hit:SetScript("OnClick", onClick)
        row.hit:Hide()
    end
    return row
end

local function newHeader(parent)
    local header = { text = G.new(parent, duty.FONT, duty.STEP.size, duty.RINGS, A.TEXT), size = 0 }
    G.paint(header.text, duty.ZONE)
    return header
end

local function newView(root, live)
    local view = { root = root, live = live, rows = {}, headers = {}, entries = {}, rowsUsed = 0, headersUsed = 0 }
    view.backdrop = newPill(root, "BACKGROUND", 0)
    cutPill(view.backdrop, "glow")
    tintPill(view.backdrop, 0, duty.BACKDROP.alpha)
    return view
end

local frame = CreateFrame("Frame", "XIVForeverDutyList", UIParent)
frame:SetFrameStrata("LOW")
frame:EnableMouse(false)
frame:SetSize(1, 1)
frame:Hide()
duty.frame = frame
duty.live = newView(frame, true)

local function rowAt(view, i)
    local row = view.rows[i]
    if not row then
        row = newRow(view)
        view.rows[i] = row
    end
    return row
end

local function headerAt(view, i)
    local header = view.headers[i]
    if not header then
        header = newHeader(view.root)
        view.headers[i] = header
    end
    return header
end

local function stepAt(row, j, parent)
    local step = row.steps[j]
    if not step then
        step = newStep(parent)
        row.steps[j] = step
    end
    return step
end

local function sizeText(holder, text, size, width)
    if holder.size ~= size or holder.width ~= width then
        holder.size, holder.width = size, width
        G.resize(text, duty.FONT, size, A.TEXT)
        wrapText(text, A.scaled(size), width)
    end
end

local function setCell(texture, cell)
    local S = duty.ATLAS_SIZE
    texture:SetTexCoord(cell[1] / S[1], (cell[1] + cell[3]) / S[1], cell[2] / S[2], (cell[2] + cell[4]) / S[2])
end

local function setChip(chip, kind)
    setCell(chip, duty.CHIPS[kind])
end

local function atlasPart(root, layer, cell)
    local texture = root:CreateTexture(nil, layer)
    texture:SetTexture(duty.ATLAS)
    setCell(texture, cell)
    return texture
end

local function newObjective(root)
    local row = newStep(root)
    row.track = atlasPart(root, "ARTWORK", duty.RUN.track)
    row.fill = atlasPart(root, "OVERLAY", duty.RUN.fill)
    row.fill:SetAlpha(duty.RUN.filled)
    row.order, row.paint, row.base = 0, duty.STEP.palette, 1
    return row
end

local function newBlock(root)
    local R = duty.RUN
    local block = { rows = {}, used = 0, timed = false }
    block.header = { text = G.new(root, duty.FONT, duty.TITLE.size, duty.RINGS, A.TEXT), size = 0 }
    block.name = { text = G.new(root, duty.FONT, duty.TITLE.size, duty.RINGS, A.TEXT), size = 0 }
    block.timer = { text = G.new(root, duty.FONT, R.timer.size, duty.RINGS, A.TEXT), size = 0 }
    G.set(block.header.text, R.header)
    G.paint(block.header.text, duty.TITLE.palette)
    G.paint(block.name.text, duty.TITLE.palette)
    G.paint(block.timer.text, R.timer.palette)
    block.icon = atlasPart(root, "OVERLAY", R.icon)
    block.clock = atlasPart(root, "OVERLAY", R.timer.clock)
    block.dungeon = atlasPart(root, "OVERLAY", R.timer.dungeon)
    block.ghost = newObjective(root)
    local core = duty.TITLE.palette.core
    block.rule = root:CreateTexture(nil, "ARTWORK")
    block.rule:SetColorTexture(core[1], core[2], core[3], R.rule.alpha)
    return block
end

local function objectiveAt(block, j, root)
    local row = block.rows[j]
    if not row then
        row = newObjective(root)
        block.rows[j] = row
    end
    return row
end

local function hideObjective(row)
    G.show(row.text, false)
    row.chip:Hide()
    row.track:Hide()
    row.fill:Hide()
end

local function showTimer(block, on)
    G.show(block.timer.text, on)
    block.clock:SetShown(on)
    block.dungeon:SetShown(on)
end

local function hideBlock(block)
    G.show(block.header.text, false)
    G.show(block.name.text, false)
    showTimer(block, false)
    block.icon:Hide()
    block.rule:Hide()
    hideObjective(block.ghost)
    for _, row in ipairs(block.rows) do
        hideObjective(row)
    end
end

local function setMark(mark, kind, state)
    local art = xiv.NPC_ART.quest
    local cell = art.cells[kind][state]
    mark:SetTexCoord(cell[1] / art.width, (cell[1] + art.cell) / art.width, cell[2] / art.height,
        (cell[2] + art.cell) / art.height)
end

local function hideRow(row)
    G.show(row.title, false)
    row.mark:Hide()
    row.item:Hide()
    showPill(row.glow, false)
    if row.hit then
        row.hit:Hide()
    end
    for _, step in ipairs(row.steps) do
        G.show(step.text, false)
        step.chip:Hide()
    end
end

local function titleOf(rec)
    local title = rec.title
    if rec.guide then
        return title
    end
    if xiv.setting("dutyLevels") and rec.level > 0 then
        title = "[" .. rec.level .. "] " .. title
    end
    if xiv.setting("dutyTags") and rec.tag then
        title = title .. " (" .. rec.tag .. ")"
    end
    if xiv.setting("dutyParty") and rec.party > 0 then
        title = title .. " (+" .. rec.party .. ")"
    end
    return title
end

local function namePalette(row, rec)
    if rec.guide or xiv.setting("dutyNameColor") ~= "difficulty" then
        return duty.TITLE.palette
    end
    local color = GetQuestDifficultyColor(rec.level)
    return tint(row.palette, { color.r, color.g, color.b })
end

local function countColor(text)
    local have, need = string.match(text, duty.FRACTION)
    if not have then
        return nil
    end
    local f = math.min(1, tonumber(have) / math.max(1, tonumber(need)))
    local C = duty.COUNT_COLORS
    local from, to, t = C[1], C[2], f * 2
    if f > 0.5 then
        from, to, t = C[2], C[3], f * 2 - 1
    end
    return { from[1] + (to[1] - from[1]) * t, from[2] + (to[2] - from[2]) * t, from[3] + (to[3] - from[3]) * t }
end

local function stepPalette(step, data)
    local mode = xiv.setting("dutyStepColor")
    if data.done and mode ~= "xiv" then
        return duty.DONE_STEP, 1
    end
    if mode == "count" then
        local color = countColor(data.text)
        if color then
            return tint(step.palette, color), 1
        end
    end
    return duty.STEP.palette, data.done and duty.DONE or 1
end

local function fillRow(view, row, rec, width)
    local nameScale, stepScale = scales()
    row.id = rec.id or 0
    row.rec = rec
    sizeText(row, row.title, duty.TITLE.size * nameScale, width)
    G.set(row.title, titleOf(rec))
    G.paint(row.title, namePalette(row, rec))
    G.show(row.title, true)
    setMark(row.mark, rec.kind, rec.state)
    row.mark:SetSize(duty.ICON * nameScale, duty.ICON * nameScale)
    row.mark:Show()
    row.itemShown = rec.item ~= nil and xiv.setting("dutyItems")
    if row.itemShown then
        row.item:SetTexture(rec.item)
        row.item:SetSize(duty.ITEM * nameScale, duty.ITEM * nameScale)
    end
    row.item:SetShown(row.itemShown)
    row.used = rec.count
    for j = 1, rec.count do
        local data = rec.steps[j]
        local step = stepAt(row, j, view.root)
        sizeText(step, step.text, duty.STEP.size * stepScale, width)
        local palette, alpha = stepPalette(step, data)
        G.set(step.text, data.text)
        G.paint(step.text, palette, alpha)
        G.show(step.text, true)
        setChip(step.chip, data.done and "done" or "next")
        step.chip:SetSize(duty.CHIP * stepScale, duty.CHIP * stepScale)
        step.chip:SetAlpha(alpha)
        step.chip:Show()
    end
    for j = rec.count + 1, #row.steps do
        G.show(row.steps[j].text, false)
        row.steps[j].chip:Hide()
    end
end

local function elapsedOf(run)
    if run.elapsed then
        return run.elapsed
    end
    return math.max(0, GetServerTime() - run.entered)
end

local function clockText(seconds)
    return string.format("%d:%02d", math.floor(seconds / 60), seconds % 60)
end

local function fadeObjective(row, alpha)
    G.paint(row.text, row.paint, row.base * alpha)
    row.chip:SetAlpha(row.base * alpha)
    row.track:SetAlpha(row.base * alpha)
    row.fill:SetAlpha(duty.RUN.filled * alpha)
end

local function fillObjective(row, data, width, stepScale)
    sizeText(row, row.text, duty.STEP.size * stepScale, width)
    row.paint, row.base = stepPalette(row, data)
    G.set(row.text, data.text)
    G.show(row.text, true)
    setChip(row.chip, data.done and "done" or "next")
    row.chip:SetSize(duty.CHIP * stepScale, duty.CHIP * stepScale)
    row.chip:Show()
    row.share = data.share
    row.track:SetShown(data.counted)
    row.fill:SetShown(data.counted and data.share > 0)
    fadeObjective(row, 1)
end

local function fillTimer(block, run, nameScale)
    local T = duty.RUN.timer
    block.timed = run.entered ~= nil or run.elapsed ~= nil
    showTimer(block, block.timed)
    if not block.timed then
        return
    end
    local size = T.size * nameScale
    if block.timer.size ~= size then
        block.timer.size = size
        G.resize(block.timer.text, duty.FONT, size, A.TEXT)
    end
    G.set(block.timer.text, clockText(elapsedOf(run)))
    block.clock:SetSize(T.clockSize * nameScale, T.clockSize * nameScale)
    block.dungeon:SetSize(T.dungeonSize * nameScale, T.dungeonSize * nameScale)
end

local function fillBlock(view, run, width)
    local block = view.block
    if not block then
        block = newBlock(view.root)
        view.block = block
    end
    local nameScale, stepScale = scales()
    local titleSize = duty.TITLE.size * nameScale
    local iconSize = duty.RUN.icon[3] * nameScale
    sizeText(block.header, block.header.text, titleSize, width)
    sizeText(block.name, block.name.text, titleSize, width)
    G.set(block.name.text, run.name)
    G.show(block.header.text, true)
    G.show(block.name.text, true)
    block.icon:SetSize(iconSize, iconSize)
    block.icon:Show()
    fillTimer(block, run, nameScale)

    block.used = run.count
    for j = 1, run.count do
        local data = run.rows[j]
        local row = objectiveAt(block, j, view.root)
        row.order = data.order
        fillObjective(row, data, width, stepScale)
    end
    for j = run.count + 1, #block.rows do
        hideObjective(block.rows[j])
    end

    local leaving = duty.leaving
    if view.live and leaving.at then
        fillObjective(block.ghost, leaving, width, stepScale)
    else
        hideObjective(block.ghost)
    end
end

local function lines(text)
    return math.max(1, text.fs:GetNumLines())
end

local function placeRow(view, row, y, layout)
    local root = view.root
    local nameScale, stepScale = layout.nameScale, layout.stepScale
    local titleSize, stepSize = layout.titleSize, layout.stepSize
    local textRight, column = layout.textRight, layout.column
    local top = y + duty.ASCENT * titleSize
    local right = textRight
    local capMiddle = y + duty.CAP * titleSize / 2
    if row.itemShown then
        local item = duty.ITEM * nameScale
        row.item:ClearAllPoints()
        row.item:SetPoint("CENTER", root, "TOPRIGHT", textRight - item / 2, capMiddle)
        right = textRight - item - duty.ITEM_GAP * nameScale
    end
    row.title.fs:ClearAllPoints()
    row.title.fs:SetPoint("TOPRIGHT", root, "TOPRIGHT", right, top)
    row.textRight, row.capMiddle, row.width = right, capMiddle, layout.width
    row.mark:ClearAllPoints()
    row.mark:SetPoint("CENTER", root, "TOPRIGHT", column, capMiddle)
    local widest = math.min(layout.width, row.title.fs:GetStringWidth()) - right
    y = y - (lines(row.title) - 1) * duty.PITCH.line * titleSize

    for j = 1, row.used do
        y = y - (j == 1 and layout.first or layout.between)
        local step = row.steps[j]
        step.text.fs:ClearAllPoints()
        step.text.fs:SetPoint("TOPRIGHT", root, "TOPRIGHT", textRight, y + duty.ASCENT * stepSize)
        step.capMiddle = y + duty.CAP * stepSize / 2
        step.chip:ClearAllPoints()
        step.chip:SetPoint("CENTER", root, "TOPRIGHT", column, y + duty.X_HEIGHT * stepSize / 2)
        widest = math.max(widest, math.min(layout.width, step.text.fs:GetStringWidth()) - textRight)
        y = y - (lines(step.text) - 1) * duty.PITCH.line * stepSize
    end

    local bottom = y - (1 - duty.ASCENT) * (row.used > 0 and stepSize or titleSize)
    local pad = duty.PILL_PAD
    local width = widest + pad.x * 2
    local height = top - bottom + pad.y * 2
    placePill(row.glow, root, pad.x, top + pad.y, width, height, height / 2)
    if row.hit then
        row.hit:ClearAllPoints()
        row.hit:SetPoint("TOPRIGHT", root, "TOPRIGHT", 0, top)
        row.hit:SetSize(widest, top - bottom)
        row.hit:SetShown(view.mouse)
    end
    return y, widest
end

local function placeObjective(root, row, y, right, layout)
    local R, stepScale, stepSize = duty.RUN, layout.stepScale, layout.stepSize
    local middle = y + duty.X_HEIGHT * stepSize / 2
    if row.track:IsShown() then
        local glow = R.glow * stepScale
        local barWidth = (R.track[3] - 2 * R.glow) * stepScale
        row.track:ClearAllPoints()
        row.track:SetSize(R.track[3] * stepScale, R.track[4] * stepScale)
        row.track:SetPoint("RIGHT", root, "TOPRIGHT", right + glow, middle)
        row.fill:ClearAllPoints()
        row.fill:SetSize(barWidth * row.share, (R.track[4] - 2 * R.glow) * stepScale)
        row.fill:SetPoint("LEFT", root, "TOPRIGHT", right - barWidth, middle)
        right = right - barWidth - R.gap * stepScale
    end
    row.text.fs:ClearAllPoints()
    row.text.fs:SetPoint("TOPRIGHT", root, "TOPRIGHT", right, y + duty.ASCENT * stepSize)
    row.chip:ClearAllPoints()
    row.chip:SetPoint("CENTER", root, "TOPRIGHT", layout.column, middle)
    return math.min(layout.width, row.text.fs:GetStringWidth()) - right
end

local function placeTimer(root, block, y, layout)
    local T = duty.RUN.timer
    local size, nameScale = layout.timerSize, layout.nameScale
    local fs = block.timer.text.fs
    fs:ClearAllPoints()
    fs:SetPoint("TOPRIGHT", root, "TOPRIGHT", layout.textRight, y + duty.ASCENT * size)
    local lift = duty.CAP * size / 2 - duty.ASCENT * size + fs:GetHeight() / 2
    block.clock:ClearAllPoints()
    block.clock:SetPoint("RIGHT", fs, "LEFT", -T.gap * nameScale, lift)
    block.dungeon:ClearAllPoints()
    block.dungeon:SetPoint("RIGHT", block.clock, "LEFT", -T.apart * nameScale, 0)
    local icons = (T.gap + T.clockSize + T.apart + T.dungeonSize) * nameScale
    return fs:GetStringWidth() + icons - layout.textRight
end

local function leaveProgress()
    local t = (GetTime() - duty.leaving.at) / duty.RUN.leave.time
    if t >= 1 then
        return 1
    end
    return 1 - (1 - t) * (1 - t)
end

local function placeBlock(view, layout, ruled)
    local root, block, R = view.root, view.block, duty.RUN
    local titleSize, stepSize, textRight = layout.titleSize, layout.stepSize, layout.textRight
    local y = -duty.ASCENT * titleSize

    local header = block.header.text.fs
    header:ClearAllPoints()
    header:SetPoint("TOPRIGHT", root, "TOPRIGHT", textRight, y + duty.ASCENT * titleSize)
    block.icon:ClearAllPoints()
    block.icon:SetPoint("CENTER", root, "TOPRIGHT", layout.column, y + duty.CAP * titleSize / 2)
    local widest = math.min(layout.width, header:GetStringWidth()) - textRight

    y = y - layout.named
    local name = block.name.text.fs
    name:ClearAllPoints()
    name:SetPoint("TOPRIGHT", root, "TOPRIGHT", textRight, y + duty.ASCENT * titleSize)
    widest = math.max(widest, math.min(layout.width, name:GetStringWidth()) - textRight)
    y = y - (lines(block.name.text) - 1) * duty.PITCH.line * titleSize

    local first = layout.first
    if block.timed then
        y = y - layout.timed
        widest = math.max(widest, placeTimer(root, block, y, layout))
        first = layout.after
    end

    local leaving = duty.leaving
    local moving = view.live and leaving.at ~= nil
    local e = moving and leaveProgress() or 1
    local shift = layout.between * (1 - e)
    local slot, lastFresh = nil, false
    for j = 1, block.used do
        y = y - (j == 1 and first or layout.between)
        local row = block.rows[j]
        local drawn = y
        lastFresh = false
        if moving then
            if slot == nil and row.order > leaving.order then
                slot = y
            end
            if leaving.fresh[row.order] then
                lastFresh = true
                fadeObjective(row, e)
            elseif row.order > leaving.order then
                drawn = y - shift
            end
        end
        widest = math.max(widest, placeObjective(root, row, drawn, textRight, layout))
        y = y - (lines(row.text) - 1) * duty.PITCH.line * stepSize
    end

    if moving then
        slot = slot or y - (block.used == 0 and first or layout.between)
        local ghost = block.ghost
        fadeObjective(ghost, math.max(0, 1 - e / R.leave.fade))
        placeObjective(root, ghost, slot + layout.between * R.leave.rise * e, textRight, layout)
        if not lastFresh then
            y = y - shift
        end
    end

    block.rule:SetShown(ruled)
    if not ruled then
        return y, widest
    end
    local reach = widest + R.rule.reach * layout.stepScale
    y = y - layout.under
    block.rule:ClearAllPoints()
    block.rule:SetSize(reach, R.rule.thick * layout.stepScale)
    block.rule:SetPoint("RIGHT", root, "TOPRIGHT", 0, y)
    return y, reach
end

local function layoutOf(view)
    local nameScale, stepScale = scales()
    local titleSize = A.scaled(duty.TITLE.size * nameScale)
    local stepSize = A.scaled(duty.STEP.size * stepScale)
    local mix = (nameScale + stepScale) / 2
    local layout = view.layout or {}
    view.layout = layout
    layout.nameScale, layout.stepScale = nameScale, stepScale
    layout.titleSize, layout.stepSize = titleSize, stepSize
    layout.first = A.scaled(duty.PITCH.first * mix)
    layout.between = A.scaled(duty.PITCH.step * stepScale)
    layout.apart = A.scaled(duty.PITCH.quest * mix)
    layout.named = A.scaled(duty.RUN.named * nameScale)
    layout.timerSize = A.scaled(duty.RUN.timer.size * nameScale)
    layout.timed = A.scaled(duty.RUN.timer.below * nameScale)
    layout.after = A.scaled(duty.RUN.timer.after * mix)
    layout.under = A.scaled(duty.RUN.rule.under * stepScale)
    layout.over = A.scaled(duty.RUN.rule.over * nameScale)
    layout.textRight = -(duty.COLUMN * nameScale + duty.ICON * nameScale / 2)
    layout.column = -duty.ICON * nameScale / 2
    layout.width = xiv.setting("dutyWidth")
    return layout
end

local function arrange(view, count)
    local layout = layoutOf(view)
    local root = view.root
    local widest = duty.ICON * layout.nameScale
    local y, last = 0, nil
    for i = 1, count do
        local entry = view.entries[i]
        if entry.kind == "run" then
            local blockWidest
            y, blockWidest = placeBlock(view, layout, i < count)
            widest = math.max(widest, blockWidest)
        elseif entry.kind == "header" then
            local size = layout.stepSize
            if last == nil then
                y = -duty.ASCENT * size
            elseif last == "run" then
                y = y - layout.over - duty.CAP * size
            else
                y = y - layout.apart
            end
            local text = entry.header.text
            text.fs:ClearAllPoints()
            text.fs:SetPoint("TOPRIGHT", root, "TOPRIGHT", layout.textRight, y + duty.ASCENT * size)
            widest = math.max(widest, text.fs:GetStringWidth() - layout.textRight)
        else
            if last == nil then
                y = -duty.ASCENT * layout.titleSize
            elseif last == "run" then
                y = y - layout.over - duty.CAP * layout.titleSize
            elseif last == "header" then
                y = y - layout.first
            else
                y = y - layout.apart
            end
            local rowWidest
            y, rowWidest = placeRow(view, entry.row, y, layout)
            widest = math.max(widest, rowWidest)
        end
        last = entry.kind
    end

    local height = -y + (1 - duty.ASCENT) * layout.stepSize
    local B = duty.BACKDROP
    placePill(view.backdrop, root, B.pad, B.pad, widest + 2 * B.pad, height + 2 * B.pad, B.cap)
    showPill(view.backdrop, xiv.setting("dutyPanel") and count > 0)
    return widest, height
end

local function draw(view, count)
    local width = xiv.setting("dutyWidth")
    local _, stepScale = scales()
    view.mouse = view.live and (xiv.setting("dutyTips") or xiv.setting("dutyClicks"))
    local rows, headers, ran = 0, 0, false
    for i = 1, count do
        local entry = view.entries[i]
        if entry.kind == "run" then
            ran = true
            fillBlock(view, entry.rec, width)
        elseif entry.kind == "header" then
            headers = headers + 1
            local header = headerAt(view, headers)
            sizeText(header, header.text, duty.STEP.size * stepScale, width)
            G.set(header.text, entry.text)
            G.show(header.text, true)
            entry.header = header
        else
            rows = rows + 1
            local row = rowAt(view, rows)
            fillRow(view, row, entry.rec, width)
            entry.row = row
        end
    end
    for i = rows + 1, #view.rows do
        hideRow(view.rows[i])
    end
    for i = headers + 1, #view.headers do
        G.show(view.headers[i].text, false)
    end
    if not ran and view.block then
        hideBlock(view.block)
    end
    view.rowsUsed, view.headersUsed = rows, headers
    return arrange(view, count)
end

local function counted(text)
    local count, rest = string.match(text, duty.COUNT)
    if not count then
        count, rest = string.match(text, duty.PERCENT)
    end
    if count then
        return rest .. " " .. count
    end
    return text
end

local function stepFor(rec, j)
    local step = rec.steps[j]
    if not step then
        step = {}
        rec.steps[j] = step
    end
    return step
end

local function addStep(rec, text, done)
    rec.count = rec.count + 1
    local step = stepFor(rec, rec.count)
    step.text = text
    step.done = done
end

local function readSteps(rec, id, index)
    rec.count = 0
    if rec.complete then
        if xiv.setting("dutyReady") ~= "name" then
            addStep(rec, GetQuestLogCompletionText(index) or QUEST_WATCH_QUEST_READY, false)
        end
        return
    end
    if C_QuestLog.IsFailed(id) then
        addStep(rec, FAILED, false)
        return
    end
    local total = GetNumQuestLeaderBoards(index)
    if total == 0 then
        local summary = select(2, GetQuestLogQuestText(index))
        if summary and summary ~= "" then
            addStep(rec, summary, false)
        end
        return
    end
    local hide = xiv.setting("dutyDone") == "hide"
    for j = 1, total do
        local text, _, finished = GetQuestLogLeaderBoard(j, index, true)
        if text and text ~= "" and not (finished and hide) then
            addStep(rec, counted(text), finished and true or false)
        end
    end
end

local function partyOn(id)
    local count = 0
    for i = 1, duty.PARTY_SIZE do
        local unit = "party" .. i
        if UnitExists(unit) and xiv.ask(C_QuestLog.IsUnitOnQuest, unit, id) then
            count = count + 1
        end
    end
    return count
end

local function tagOf(id)
    local tag = C_QuestLog.GetQuestTagInfo(id)
    if not tag then
        return nil
    end
    if tag.tagName and tag.tagName ~= "" then
        return tag.tagName
    end
    if tag.isElite then
        return ELITE
    end
    return nil
end

local function readQuest(rec, id, rank, here)
    local index = C_QuestLog.GetLogIndexForQuestID(id)
    if not index then
        return false
    end
    local info = duty.info[id]
    rec.id = id
    rec.rank = rank
    rec.complete = C_QuestLog.IsComplete(id) and true or false
    rec.title = C_QuestLog.GetTitleForQuestID(id) or ""
    rec.kind = marks.kind(id)
    rec.state = rec.complete and "report" or "offer"
    rec.level = info and info.level or 0
    rec.zone = info and info.zone or ""
    rec.here = rec.zone == here or duty.run.held[id] == true
    rec.recent = xiv.charDB().dutyRecent and xiv.charDB().dutyRecent[id] or 0
    rec.distance = math.huge
    if duty.sort.mode == "near" then
        rec.distance = xiv.ask(C_QuestLog.GetDistanceSqToQuest, id) or math.huge
    end
    rec.tag = xiv.setting("dutyTags") and tagOf(id) or nil
    rec.party = xiv.setting("dutyParty") and partyOn(id) or 0

    local link, item, _, whenDone = GetQuestLogSpecialItemInfo(index)
    rec.item, rec.link, rec.index = nil, nil, index
    if item and (not rec.complete or whenDone) then
        rec.item, rec.link = item, link
    end

    readSteps(rec, id, index)
    return true
end

local function readLog()
    duty.serial = duty.serial + 1
    local serial, info, order = duty.serial, duty.info, duty.logOrder
    local total = C_QuestLog.GetNumQuestLogEntries()
    local count = 0
    if not xiv.isSecret(total) then
        local zone = ""
        for i = 1, total do
            local entry = C_QuestLog.GetInfo(i)
            if entry and entry.isHeader then
                zone = entry.title
            elseif entry and not entry.isHidden and not xiv.isSecret(entry.questID) then
                local rec = info[entry.questID]
                if not rec then
                    rec = {}
                    info[entry.questID] = rec
                end
                rec.zone, rec.level, rec.serial = zone, entry.level, serial
                count = count + 1
                order[count] = entry.questID
            end
        end
    end
    for i = count + 1, #order do
        order[i] = nil
    end
    for id, rec in pairs(info) do
        if rec.serial ~= serial then
            info[id] = nil
        end
    end
    local recent = xiv.charDB().dutyRecent
    if recent then
        for id in pairs(recent) do
            if not info[id] then
                recent[id] = nil
            end
        end
    end
end

local function gatherIds(here)
    local ids, filter = duty.ids, xiv.setting("dutyFilter")
    local run = duty.run
    local count = 0
    for i = 1, run.questCount do
        count = count + 1
        ids[count] = run.quests[i]
    end
    if filter == "log" then
        for _, id in ipairs(duty.logOrder) do
            if not run.held[id] then
                count = count + 1
                ids[count] = id
            end
        end
    else
        local watched = C_QuestLog.GetNumQuestWatches()
        if not xiv.isSecret(watched) then
            for i = 1, watched do
                local id = C_QuestLog.GetQuestIDForQuestWatchIndex(i)
                local info = id and duty.info[id]
                if info and not run.held[id] and (filter == "tracked" or info.zone == here) then
                    count = count + 1
                    ids[count] = id
                end
            end
        end
    end
    for i = count + 1, #ids do
        ids[i] = nil
    end
    return count
end

local function before(a, b)
    local S = duty.sort
    if S.frozen then
        local fa, fb = S.frozen[a.id] or math.huge, S.frozen[b.id] or math.huge
        if fa ~= fb then
            return fa < fb
        end
    end
    if S.here and a.here ~= b.here then
        return a.here
    end
    if S.last and a.complete ~= b.complete then
        return b.complete
    end
    if S.mode == "recent" and a.recent ~= b.recent then
        return a.recent > b.recent
    end
    if S.mode == "near" and a.distance ~= b.distance then
        return a.distance < b.distance
    end
    if S.mode == "level" and a.level ~= b.level then
        return a.level < b.level
    end
    if S.mode == "ready" and a.complete ~= b.complete then
        return a.complete
    end
    return a.rank < b.rank
end

local function readSort()
    local S = duty.sort
    S.mode = xiv.setting("dutySort")
    S.here = xiv.setting("dutyHereFirst")
    S.last = xiv.setting("dutyReady") == "last"
end

local function nav()
    local polestar = rawget(_G, "Polestar")
    if type(polestar) ~= "table" or type(polestar.Nav) ~= "table" then
        return nil
    end
    local api = polestar.Nav.API
    if type(api) ~= "table" or api.version ~= 1 or (api.minor or 0) < 1 then
        return nil
    end
    return api
end

local function polestarCore()
    local polestar = rawget(_G, "Polestar")
    if type(polestar) ~= "table" or type(polestar.Guides) ~= "table" or type(polestar.Engine) ~= "table" then
        return nil
    end
    local G, E = polestar.Guides, polestar.Engine
    if type(G.List) ~= "function" or type(G.Suggestions) ~= "function" or type(G.Get) ~= "function"
        or type(G.GuideMatches) ~= "function" or type(E.SetGuide) ~= "function" or type(E.GetGuide) ~= "function" then
        return nil
    end
    return polestar
end

local function polestarRun()
    local polestar = rawget(_G, "Polestar")
    if type(polestar) ~= "table" or type(polestar.Dungeons) ~= "table" then
        return nil
    end
    local run = polestar.Dungeons.Run
    if type(run) ~= "table" or type(run.Model) ~= "function" then
        return nil
    end
    return polestar
end

local function addObjective(run, text, done, counted, order, share)
    run.count = run.count + 1
    local row = run.rows[run.count]
    if not row then
        row = {}
        run.rows[run.count] = row
    end
    row.text, row.done, row.counted, row.order, row.share = text, done, counted, order, share
end

local function lastKill(own, bosses)
    local last = nil
    for order, id in ipairs(bosses) do
        if id == own.last then
            return order
        end
        if own.dead[id] then
            last = order
        end
    end
    return last
end

local function nextBoss(dead, bosses, last)
    for step = 0, #bosses - 1 do
        local order = ((last or 0) + step) % #bosses + 1
        if not dead[bosses[order]] then
            return order
        end
    end
    return nil
end

local function bossStyle(total, raid)
    local style = xiv.setting(raid and "dutyRaidBosses" or "dutyDungeonBosses")
    if style == "count" then
        return total <= duty.RUN.listed and "all" or "progress"
    end
    return style
end

local function startLeaving(B, run)
    local leaving = duty.leaving
    leaving.at, leaving.order, leaving.text = GetTime(), B.shownLast, B.shownText
    wipe(leaving.fresh)
    for j = 1, run.count do
        local order = run.rows[j].order
        if not B.shown[order] then
            leaving.fresh[order] = true
        end
    end
end

local function listLast(run, bosses, dead, upcoming)
    local R, B = duty.RUN, duty.bosses
    local hidden = R.most - (upcoming and 1 or 0) - (B.last and 1 or 0)
    local lastText = nil
    for order, id in ipairs(bosses) do
        if order == B.last then
            lastText = string.format(R.defeat, xiv.BOSS_NAMES[id], 1)
            addObjective(run, lastText, true, true, order, 1)
        elseif order == upcoming then
            addObjective(run, string.format(R.defeat, xiv.BOSS_NAMES[id], 0), false, true, order, 0)
        elseif not dead[id] and hidden > 0 then
            hidden = hidden - 1
            addObjective(run, R.hidden, false, false, order, 0)
        end
    end

    if B.primed and B.shownLast ~= nil and B.shownLast ~= B.last then
        startLeaving(B, run)
    end
    wipe(B.shown)
    for j = 1, run.count do
        B.shown[run.rows[j].order] = true
    end
    B.shownLast, B.shownText, B.primed = B.last, lastText, true
end

local function stopLeaving(B)
    if duty.leaving.at then
        duty.leaving.at = nil
        duty.animator:Hide()
    end
    wipe(B.shown)
    B.shownLast, B.shownText, B.primed = B.last, nil, true
end

local function listProgress(run, bosses, upcoming, killed)
    local R = duty.RUN
    addObjective(run, string.format(R.progress, killed, #bosses), upcoming == nil, true, 0, killed / #bosses)
    if upcoming then
        addObjective(run, string.format(R.defeat, xiv.BOSS_NAMES[bosses[upcoming]], 0), false, true, upcoming, 0)
    end
end

local function listAll(run, bosses, dead, upcoming, killed)
    local R = duty.RUN
    local room = R.most - (upcoming and 1 or 0)
    local skip = math.max(0, killed - room)
    local hidden = room - (killed - skip)
    for order, id in ipairs(bosses) do
        if dead[id] then
            if skip > 0 then
                skip = skip - 1
            else
                addObjective(run, string.format(R.defeat, xiv.BOSS_NAMES[id], 1), true, true, order, 1)
            end
        elseif order == upcoming then
            addObjective(run, string.format(R.defeat, xiv.BOSS_NAMES[id], 0), false, true, order, 0)
        elseif hidden > 0 then
            hidden = hidden - 1
            addObjective(run, R.hidden, false, false, order, 0)
        end
    end
end

local function readRaidLock(own, bosses)
    for _, id in ipairs(bosses) do
        if xiv.ask(C_RaidLocks.IsEncounterComplete, own.map, id, duty.place.difficulty) then
            own.dead[id] = true
        end
    end
end

local function readBosses(run, own, bosses)
    local B = duty.bosses
    local raid = duty.place.kind == "raid"
    if raid then
        readRaidLock(own, bosses)
    end
    local dead = own.dead
    if B.own ~= own then
        B.own, B.shownLast, B.primed = own, nil, false
        wipe(B.shown)
    end
    B.last = lastKill(own, bosses)

    local upcoming, killed = nextBoss(dead, bosses, B.last), 0
    for _, id in ipairs(bosses) do
        if dead[id] then
            killed = killed + 1
        end
    end

    local style = bossStyle(#bosses, raid)
    if style == "last" then
        listLast(run, bosses, dead, upcoming)
        return
    end
    stopLeaving(B)
    if style == "progress" then
        listProgress(run, bosses, upcoming, killed)
    else
        listAll(run, bosses, dead, upcoming, killed)
    end
end

local function holdQuest(run, id)
    if run.held[id] then
        return
    end
    run.questCount = run.questCount + 1
    run.quests[run.questCount] = id
    run.held[id] = true
end

local function readRunQuests(run)
    local polestar = polestarRun()
    local model = polestar and polestar.Dungeons.Run.Model()
    if model then
        for _, quest in ipairs(model.quests) do
            holdQuest(run, quest.id)
        end
    end

    local place = duty.place
    for _, id in ipairs(duty.logOrder) do
        local zone = duty.info[id].zone
        if zone == place.name or zone == place.title then
            holdQuest(run, id)
        end
    end
end

local function readPlace()
    local place = duty.place
    place.kind, place.name, place.title, place.map = nil, nil, nil, nil
    local ok, inside, kind = pcall(IsInInstance)
    if not ok or xiv.isSecret(inside) or xiv.isSecret(kind) or not inside or not duty.RUN.kinds[kind] then
        return
    end
    place.kind, place.name = kind, xiv.ask(GetRealZoneText)

    local found, title, within, difficulty, _, _, _, _, map = pcall(GetInstanceInfo)
    if found and not xiv.isSecret(map) and within == kind then
        place.title, place.difficulty, place.map = title, difficulty, map
    end
end

local function startRun(map)
    local own = { map = map, entered = GetServerTime(), dead = {} }
    xiv.charDB().dutyRun = own
    return own
end

local function trackRun()
    readPlace()
    local place, own, now = duty.place, xiv.charDB().dutyRun, GetServerTime()
    if not place.kind then
        if own and not own.left then
            own.left = now
        end
        return nil
    end
    if not place.map then
        return nil
    end
    if not own or not own.dead or own.map ~= place.map or (own.left and now - own.left > duty.RUN.timer.resume) then
        own = startRun(place.map)
        if place.kind == "raid" then
            RequestRaidInfo()
        end
    end
    own.left = nil
    return own
end

local function readRun(own)
    local run = duty.run
    run.shown, run.count, run.questCount, run.entered = false, 0, 0, nil
    wipe(run.held)
    if not xiv.setting("dutyDungeon") or not duty.place.name then
        return
    end

    run.shown, run.name = true, duty.place.name
    if own then
        run.entered = xiv.setting("dutyTimer") and own.entered or nil
        local bosses = xiv.BOSSES[own.map]
        if bosses then
            readBosses(run, own, bosses)
        end
    end
    readRunQuests(run)
end

local function travelText(seconds)
    if seconds < 60 then
        return tr("Under a minute away")
    end
    return tr("%1 min away", math.floor(seconds / 60 + 0.5))
end

local function readTarget()
    local api = nav()
    duty.target = api and api.Target() or nil
    local t = duty.target
    if not t or not xiv.setting("dutyTravel") then
        duty.travel.seconds = nil
        return
    end
    local travel = duty.travel
    local key = t.map .. ":" .. t.x .. ":" .. t.y
    local now = GetTime()
    if key ~= travel.key or now - travel.at >= duty.TRAVEL_EVERY then
        local seconds = api.Estimate(nil, nil, nil, t.map, t.x, t.y)
        if seconds then
            travel.key, travel.at, travel.seconds = key, now, seconds
        end
    end
end

local function focusedQuest()
    local focused = C_SuperTrack.GetSuperTrackedQuestID()
    if focused == 0 then
        return nil
    end
    return focused
end

local function guidedQuest()
    if duty.target and (duty.target.quest or 0) > 0 then
        return duty.target.quest
    end
    return focusedQuest()
end

local function fillGuide(seconds)
    local guide = duty.guide
    guide.count = 0
    if seconds then
        guide.count = 1
        guide.steps[1].text = travelText(seconds)
        guide.steps[1].done = false
    end
    return guide
end

local function entryAt(entries, i)
    local entry = entries[i]
    if not entry then
        entry = {}
        entries[i] = entry
    end
    return entry
end

local function buildEntries(entries, list, count, guide, run)
    local zones = xiv.setting("dutyZones")
    local total, zone = 0, nil
    if run then
        total = total + 1
        local entry = entryAt(entries, total)
        entry.kind, entry.rec, entry.text = "run", run, nil
    end
    if guide then
        total = total + 1
        local entry = entryAt(entries, total)
        entry.kind, entry.rec, entry.text = "quest", guide, nil
    end
    for i = 1, count do
        local rec = list[i]
        if zones and rec.zone ~= zone then
            zone = rec.zone
            total = total + 1
            local entry = entryAt(entries, total)
            entry.kind, entry.rec, entry.text = "header", nil, zone
        end
        total = total + 1
        local entry = entryAt(entries, total)
        entry.kind, entry.rec, entry.text = "quest", rec, nil
    end
    return total
end

local function situation()
    local inInstance = IsInInstance()
    if InCombatLockdown() or UnitAffectingCombat("player") then
        return xiv.setting("dutyFight"), inInstance and xiv.setting("dutyInstance") or "all"
    end
    return "all", inInstance and xiv.setting("dutyInstance") or "all"
end

local function shownRun()
    local run = duty.run
    if not run.shown then
        return nil
    end
    local fight, instance = situation()
    if fight == "hide" or instance == "hide" then
        return nil
    end
    return run
end

local function pick(here)
    local fight, instance = situation()
    local most = xiv.setting("dutyCount")
    local picked, records = duty.picked, duty.records
    local found = gatherIds(here)
    local read = 0
    for i = 1, found do
        local rec = records[read + 1]
        if not rec then
            rec = { steps = {}, count = 0 }
            records[read + 1] = rec
        end
        if readQuest(rec, duty.ids[i], i, here) then
            read = read + 1
            picked[read] = rec
        end
    end
    for i = read + 1, #picked do
        picked[i] = nil
    end
    table.sort(picked, before)

    local kept = 0
    for i = 1, read do
        local rec = picked[i]
        local keep = instance ~= "hide" and fight ~= "hide" and (instance ~= "zone" or rec.here)
            and (fight ~= "focus" or rec.id == duty.guided)
        if keep and kept < most then
            if instance == "names" then
                rec.count = 0
            end
            kept = kept + 1
            picked[kept] = rec
        end
    end
    for i = kept + 1, #picked do
        picked[i] = nil
    end
    return kept
end

local function noticeReady(list, count)
    local was, now = duty.ready, duty.readyNext
    for id in pairs(now) do
        now[id] = nil
    end
    for i = 1, count do
        local rec = list[i]
        if rec.complete then
            now[rec.id] = true
            if duty.primed and not was[rec.id] then
                xiv.Sounds.fire(xiv.Sounds.byKey.questReady)
            end
        end
    end
    duty.ready, duty.readyNext = now, was
    duty.primed = true
end

local function sampleList()
    local list = duty.samples
    if not list then
        list = {}
        for i, sample in ipairs(duty.SAMPLES) do
            list[i] = { id = -i, title = sample.title, kind = sample.kind, level = sample.level, zone = sample.zone,
                complete = sample.complete == true, tag = sample.tag, party = sample.party or 0, all = sample.steps,
                steps = {}, count = 0, item = sample.item and duty.SAMPLE_ITEM or nil }
        end
        duty.samples = list
    end
    local hide, ready = xiv.setting("dutyDone") == "hide", xiv.setting("dutyReady")
    for _, rec in ipairs(list) do
        rec.state = rec.complete and "report" or "offer"
        rec.count = 0
        if not (rec.complete and ready == "name") then
            for _, step in ipairs(rec.all) do
                if not (step.done and hide) then
                    rec.count = rec.count + 1
                    rec.steps[rec.count] = step
                end
            end
        end
    end
    return list, math.min(xiv.setting("dutyCount"), #list)
end

local function sampleRun(S, raid)
    local R = duty.RUN
    local run = duty.sampleRun
    run.name, run.count = S.name, 0
    local killed = #S.defeated
    local total = killed + 1 + S.hidden
    local style = bossStyle(total, raid)
    if style == "progress" then
        addObjective(run, string.format(R.progress, killed, total), false, true, 0, killed / total)
        addObjective(run, string.format(R.defeat, S.next, 0), false, true, killed + 1, 0)
    else
        local room = R.most - 1
        local first = style == "last" and killed or math.max(1, killed - room + 1)
        for i = first, killed do
            addObjective(run, string.format(R.defeat, S.defeated[i], 1), true, true, i, 1)
        end
        addObjective(run, string.format(R.defeat, S.next, 0), false, true, killed + 1, 0)
        for i = 1, math.min(S.hidden, room - (killed - first + 1)) do
            addObjective(run, R.hidden, false, false, killed + 1 + i, 0)
        end
    end
    run.elapsed = xiv.setting("dutyTimer") and S.elapsed or nil
    return run
end

local function sampleEntries(entries, kind)
    if kind == "raid" and xiv.setting("dutyDungeon") then
        return buildEntries(entries, duty.sampleQuest, 0, nil, sampleRun(duty.SAMPLE_RAID, true))
    end
    local list, count = sampleList()
    if kind == "dungeon" and xiv.setting("dutyDungeon") then
        duty.sampleQuest[1] = list[duty.SAMPLE_RUN.quest]
        return buildEntries(entries, duty.sampleQuest, 1, nil, sampleRun(duty.SAMPLE_RUN, false))
    end
    local guide = nil
    if xiv.setting("dutyGuide") and nav() then
        guide = fillGuide(xiv.setting("dutyTravel") and duty.SAMPLE_GUIDE.seconds or nil)
        guide.title = duty.SAMPLE_GUIDE.title
    end
    return buildEntries(entries, list, count, guide, nil)
end

local function rival()
    if not C_AddOns.IsAddOnLoaded(duty.DAYLIGHT_ADDON) then
        return false
    end
    if not C_AddOns.IsAddOnLoaded(duty.QUESTIE) then
        return true
    end
    if xiv.daylightHeld("Quests", duty.DAYLIGHT) then
        return false
    end
    return xiv.daylightSetting("Quests", duty.DAYLIGHT) ~= false
end

function duty.shows()
    return xiv.setting("dutyList") == "ffxiv" and not rival()
end

function duty.note()
    if C_AddOns.IsAddOnLoaded(duty.DAYLIGHT_ADDON) and not C_AddOns.IsAddOnLoaded(duty.QUESTIE) then
        return tr("DaylightUI's quest tracker can only be turned off while Questie is loaded, so this one steps aside. Turn off DaylightUI Quests in the AddOns list to use it.")
    end
    if rival() then
        return tr("DaylightUI shows its own quest tracker, so this one steps aside. Change a setting here to take over again, or pick Questie's tracker in DaylightUI > Quests.")
    end
    if xiv.daylightHeld("Quests", duty.DAYLIGHT) then
        return tr("DaylightUI's quest tracker is off while this one is on. Your DaylightUI settings stay as they are.")
    end
    return nil
end

function duty.polestarNote()
    if nav() then
        return nil
    end
    return tr("Needs the Polestar addon, which isn't loaded.")
end

local function starve()
    local manager = ObjectiveTrackerManager
    for _, name in ipairs(duty.TRACKER_SETUP) do
        manager[name] = noop
    end
    duty.starved = true
end

local function silence(region)
    if region:IsMouseEnabled() then
        duty.silenced[region] = true
        region:EnableMouse(false)
    end
    for _, child in ipairs({ region:GetChildren() }) do
        silence(child)
    end
end

local function muteTracker()
    if not duty.muted then
        return
    end
    local tracker = ObjectiveTrackerFrame
    tracker:SetAlpha(0)
    tracker.NineSlice:SetAlpha(0)
    silence(tracker)
end

local function keepMuted(tracker, alpha)
    if duty.muted and alpha > 0 then
        tracker:SetAlpha(0)
    end
end

local function mute(on)
    local tracker = ObjectiveTrackerFrame
    if not duty.hooked and on then
        duty.hooked = true
        hooksecurefunc(tracker, "SetAlpha", keepMuted)
        UIParent:HookScript("OnShow", muteTracker)
    end
    if on == duty.muted then
        return
    end
    duty.muted = on
    if on then
        muteTracker()
        return
    end
    tracker:SetAlpha(1)
    tracker.NineSlice:SetAlpha(1)
    for region in pairs(duty.silenced) do
        region:EnableMouse(true)
        duty.silenced[region] = nil
    end
end

local function questieTracker(on)
    local questie = rawget(_G, "Questie")
    if type(questie) ~= "table" or type(questie.db) ~= "table" then
        return
    end
    local profile = questie.db.profile
    local db = xiv.db()
    if on and profile.trackerEnabled then
        profile.trackerEnabled = false
        db.dutyQuestie = true
    elseif not on and db.dutyQuestie then
        profile.trackerEnabled = true
        db.dutyQuestie = nil
    end
    local base = rawget(_G, "Questie_BaseFrame")
    if on and base and not InCombatLockdown() then
        base:Hide()
    end
end

local function buttonAt(i)
    local button = duty.buttons[i]
    if button then
        return button
    end
    button = CreateFrame("Button", "XIVForeverDutyItem" .. i, UIParent, "SecureActionButtonTemplate")
    button:RegisterForClicks("AnyUp", "AnyDown")
    button:SetAttribute("type", "item")
    button:SetFrameStrata("MEDIUM")
    button:Hide()
    duty.buttons[i] = button
    return button
end

local function placeButtons()
    if InCombatLockdown() then
        duty.placing = true
        return
    end
    duty.placing = false
    local shown = frame:IsShown() and duty.real
    local ui = UIParent:GetEffectiveScale()
    local rows = duty.live.rows
    for i = 1, math.max(#duty.buttons, duty.live.rowsUsed) do
        local row = rows[i]
        local rec = row and i <= duty.live.rowsUsed and row.rec
        local wanted = shown and rec and row.itemShown and rec.link
        local button = wanted and buttonAt(i) or duty.buttons[i]
        if button then
            if wanted then
                local k = row.item:GetEffectiveScale() / ui
                local left, bottom, width, height = row.item:GetRect()
                button:SetAttribute("item", rec.link)
                button:ClearAllPoints()
                button:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", left * k, bottom * k)
                button:SetSize(width * k, height * k)
                button:Show()
            else
                button:Hide()
            end
        end
    end
end

function duty.guideTitle()
    if duty.target and duty.target.title and duty.target.title ~= "" then
        return duty.target.title
    end
    local core = polestarCore()
    local current = core and core.Engine.GetGuide()
    if current and current.title then
        return current.title
    end
    return tr("Choose a guide")
end

local function addStop(stops, count, kind, id, step, button)
    count = count + 1
    local stop = stops[count] or {}
    stops[count] = stop
    stop.kind, stop.id, stop.step, stop.button = kind, id, step, button
    return count
end

function duty.writeNav()
    local stops, live = duty.navRows, duty.live
    local rows = duty.real and live.rowsUsed or 0
    if not duty.real and live.rowsUsed > 0 and live.rows[1].rec.guide then
        rows = 1
    end
    local count = 0
    for i = 1, rows do
        local row = live.rows[i]
        if row.rec.guide then
            count = addStop(stops, count, "guide", row.id, nil, nil)
        else
            local item = row.itemShown and row.rec.link ~= nil and duty.buttons[i] ~= nil
            count = addStop(stops, count, "quest", row.id, nil, item and i or nil)
            for j = 1, row.used do
                count = addStop(stops, count, "step", row.id, j, nil)
            end
        end
    end
    for i = count + 1, #stops do
        stops[i] = nil
    end
    xiv.DutyNav.write(stops, count)
end

function duty.rowOf(entry)
    if not entry then
        return nil
    end
    local live = duty.live
    for i = 1, live.rowsUsed do
        local row = live.rows[i]
        if (entry.kind == "guide" and row.rec.guide) or (entry.kind ~= "guide" and row.id == entry.id) then
            return row
        end
    end
    return nil
end

function duty.canOpenLog()
    return not InCombatLockdown() and not InputUtil.IsGamepadUIEnabled()
end

function duty.openLog(id)
    if xiv.MapCommand.ours() then
        xiv.MapWindow.openLog(id)
    elseif duty.canOpenLog() then
        QuestMapFrame_OpenToQuestDetails(id)
    end
end

function duty.focus(id)
    local focused = C_SuperTrack.GetSuperTrackedQuestID()
    C_SuperTrack.SetSuperTrackedQuestID(focused == id and 0 or id)
    queue()
end

local function watched(id)
    local total = C_QuestLog.GetNumQuestWatches()
    for i = 1, total do
        if C_QuestLog.GetQuestIDForQuestWatchIndex(i) == id then
            return true
        end
    end
    return false
end

local function levelsOf(core, g)
    local low, high = core.Guides.Levels(g)
    if low and high then
        return " (" .. low .. "-" .. high .. ")"
    end
    return ""
end

local function guideItem(core, g, currentId)
    local id = g.id
    return { label = g.title .. levelsOf(core, g), current = id == currentId,
        run = function()
            core.Engine.SetGuide(id)
            queue()
        end }
end

local function guidesIn(core, category, currentId)
    local player = core.Compat.GetPlayerInfo()
    local list = {}
    for _, g in ipairs(core.Guides.List()) do
        if core.UI.Category(g) == category and core.Guides.GuideMatches(g, player) then
            list[#list + 1] = g
        end
    end
    table.sort(list, function(a, b)
        local la, lb = core.Guides.Levels(a) or 0, core.Guides.Levels(b) or 0
        if la ~= lb then
            return la < lb
        end
        return a.title < b.title
    end)
    local items = {}
    for i, g in ipairs(list) do
        items[i] = guideItem(core, g, currentId)
    end
    return items
end

local function categoryMenu(core, currentId)
    local player = core.Compat.GetPlayerInfo()
    local found, order = {}, {}
    for _, g in ipairs(core.Guides.List()) do
        if core.Guides.GuideMatches(g, player) then
            local category = core.UI.Category(g)
            if not found[category] then
                found[category] = true
                order[#order + 1] = category
            end
        end
    end
    local rank = {}
    for i, category in ipairs(duty.CATEGORIES) do
        rank[category] = i
    end
    table.sort(order, function(a, b)
        local ra, rb = rank[a] or math.huge, rank[b] or math.huge
        if ra ~= rb then
            return ra < rb
        end
        return a < b
    end)
    local items = {}
    for i, category in ipairs(order) do
        items[i] = { label = category, submenu = function()
            return guidesIn(core, category, currentId)
        end }
    end
    return items
end

local function zoneGuide()
    local zone = rawget(_G, "PolestarZoneGuide")
    if type(zone) ~= "table" or type(zone.Open) ~= "function" then
        return nil
    end
    return zone
end

local function dungeonsOf(core)
    local D = core.Dungeons
    if type(D) ~= "table" then
        return nil
    end
    for _, name in ipairs(duty.DUNGEON_CALLS) do
        if type(D[name]) ~= "function" then
            return nil
        end
    end
    if not D.IsEnabled() or not D.Load() then
        return nil
    end
    return D
end

local function forYou(D, d, level, side)
    if d.kind == "raid" or not d.minLevel then
        return false
    end
    return level >= (d.floor or d.minLevel) and level <= (d.maxLevel or d.minLevel) and not D.EnemyCapital(d.key, side)
end

local function rangeOf(d)
    if d.minLevel and d.maxLevel then
        return " (" .. d.minLevel .. "-" .. d.maxLevel .. ")"
    end
    return ""
end

local function count(list)
    return type(list) == "table" and #list or 0
end

local function openPlanned(open, key)
    local guide, reason = open(key)
    if guide then
        queue()
        return
    end
    xiv.Sounds.blocked()
    xiv.say(duty.GUIDE_FAILS[reason] or tr("Polestar couldn't make that guide (%1).", tostring(reason)))
end

local function dungeonActions(D, d)
    local key = d.key
    local plan = D.PickupPlan(key) or duty.NO_PLAN
    local take = count(plan.take) + count(plan.fetch)
    if type(D.KeyMissing) == "function" and D.KeyMissing(key) then
        take = take + 1
    end
    local hand = D.HandinPlan(key) or duty.NO_PLAN
    local finished = count(hand.hand) + count(hand.errands)
    local logged = count(hand.hand) + count(hand.unfinished) + count(hand.inside) + count(hand.unplaced)

    local items = {}
    if logged > 0 then
        items[#items + 1] = { label = finished > 0 and tr("Hand in the quests") or tr("No quests to hand in yet"),
            disabled = finished == 0, run = function()
                openPlanned(D.HandIn, key)
            end }
    end
    items[#items + 1] = { label = take > 0 and tr("Pick up the quests") or tr("Nothing to pick up"), disabled = take == 0,
        run = function()
            openPlanned(D.PickUp, key)
        end }
    if d.entrance then
        items[#items + 1] = { label = tr("Guide me to the entrance"), run = function()
            D.GuideTo(key)
            queue()
        end }
    end
    items[#items + 1] = { label = tr("Open in Polestar"), run = function()
        D.Open(key)
    end }
    return items
end

local function dungeonItem(D, d, currentKey)
    return { label = d.name .. rangeOf(d), current = d.key == currentKey, submenu = function()
        return dungeonActions(D, d)
    end }
end

local function dungeonList(D, list, currentKey)
    local items = {}
    for i, d in ipairs(list) do
        items[i] = dungeonItem(D, d, currentKey)
    end
    return items
end

local function dungeonMenu(D, currentId)
    local level = UnitLevel("player")
    local side = duty.SIDES[UnitFactionGroup("player")]
    local currentKey = type(currentId) == "string" and string.match(currentId, "^lookup/%a+/(.+)$") or nil
    local items, all, raids = {}, {}, {}
    for _, d in ipairs(D.List()) do
        if forYou(D, d, level, side) then
            items[#items + 1] = dungeonItem(D, d, currentKey)
        end
        if d.kind == "raid" then
            raids[#raids + 1] = d
        else
            all[#all + 1] = d
        end
    end
    items[#items + 1] = { label = tr("All dungeons"), submenu = function()
        return dungeonList(D, all, currentKey)
    end }
    if #raids > 0 then
        items[#items + 1] = { label = tr("Raids"), submenu = function()
            return dungeonList(D, raids, currentKey)
        end }
    end
    return items
end

function duty.guideMenu()
    local core = polestarCore()
    if not core or InCombatLockdown() then
        return {}
    end
    local current = core.Engine.GetGuide()
    local currentId = current and current.id
    local items = {}
    local zone = zoneGuide()
    if zone then
        items[#items + 1] = { label = tr("Zone guide: %1", GetRealZoneText()), run = function()
            zone.Open()
            queue()
        end }
    end
    for i, id in ipairs(core.Guides.Suggestions()) do
        if i > duty.SUGGESTED then
            break
        end
        local g = core.Guides.Get(id)
        if g then
            items[#items + 1] = guideItem(core, g, currentId)
        end
    end
    items[#items + 1] = { label = tr("All guides"), submenu = function()
        return categoryMenu(core, currentId)
    end }
    local dungeons = dungeonsOf(core)
    if dungeons then
        items[#items + 1] = { label = tr("Dungeons"), submenu = function()
            return dungeonMenu(dungeons, currentId)
        end }
    end
    return items
end

local function guideActions(items)
    local fight = InCombatLockdown()
    local core = polestarCore()
    if core and not fight then
        items[#items + 1] = { label = tr("Choose a guide"), submenu = duty.guideMenu }
    end
    local zone = zoneGuide()
    if zone and not fight then
        items[#items + 1] = { label = tr("Plan this zone"), run = function()
            zone.Open()
            queue()
        end }
    end
    if core and type(core.Engine.Skip) == "function" then
        items[#items + 1] = { label = tr("Skip this step"), run = function()
            core.Engine.Skip()
            queue()
        end }
    end
    local focus = rawget(_G, "PolestarQuestFocus")
    if type(focus) == "table" and type(focus.state) == "table" and focus.state.quest and type(focus.Toggle) == "function" then
        items[#items + 1] = { label = focus.state.postponed and tr("Resume the focused quest")
            or tr("Postpone the focused quest"),
            run = focus.Toggle }
    end
    if core and type(core.Bindings) == "table" and type(core.Bindings.Toggle) == "function" then
        items[#items + 1] = { label = tr("Open Polestar"), run = core.Bindings.Toggle }
    end
    return items
end

local function questPoint(id)
    local map = GetQuestUiMapID(id, true)
    local pois = map and map > 0 and C_QuestLog.GetQuestsOnMap(map)
    if pois then
        for _, poi in ipairs(pois) do
            if poi.questID == id then
                return map, poi.x, poi.y
            end
        end
    end
    return C_QuestLog.GetNextWaypoint(id)
end

duty.questPoint = questPoint

local function waypointItem(items, id)
    if not xiv.Route.can(id) then
        return
    end
    items[#items + 1] = { label = xiv.Route.label(id, xiv.Route.LABELS), run = function()
        xiv.Route.toggle(id)
        queue()
    end }
end

local function linkInChat(id)
    local link = GetQuestLink(id)
    if not ChatFrameUtil.InsertLink(link) then
        ChatFrameUtil.OpenChat(link)
    end
end

local function markAbandon(id)
    local was = C_QuestLog.GetSelectedQuest()
    C_QuestLog.SetSelectedQuest(id)
    C_QuestLog.SetAbandonQuest()
    C_QuestLog.SetSelectedQuest(was)
end

function duty.abandon(id)
    markAbandon(id)
    local title = C_QuestLog.GetTitleForQuestID(id) or ""
    local names = {}
    for _, item in ipairs(C_QuestLog.GetAbandonQuestItems() or names) do
        names[#names + 1] = C_Item.GetItemNameByID(item)
    end
    local text = string.format(duty.ABANDON, title)
    if #names > 0 then
        text = string.format(duty.ABANDON_ITEMS, title, table.concat(names, ", "))
    end
    xiv.Dialogue.question(text, function()
        markAbandon(id)
        C_QuestLog.AbandonQuest()
    end)
end

function duty.menuFor(entry)
    local items = {}
    if entry.kind == "guide" then
        return guideActions(items)
    end
    local id = entry.id
    local fight = InCombatLockdown()
    local focused = C_SuperTrack.GetSuperTrackedQuestID() == id
    items[#items + 1] = { label = focused and tr("Stop focusing") or xiv.sense("Focus", "quest"), run = function()
        duty.focus(id)
    end }
    waypointItem(items, id)
    local ours = xiv.MapCommand.ours()
    if ours or not fight then
        items[#items + 1] = { label = tr("Open in the quest log"), log = not ours, run = function()
            duty.openLog(id)
        end }
    end
    if watched(id) then
        items[#items + 1] = { label = tr("Stop tracking"), run = function()
            C_QuestLog.RemoveQuestWatch(id)
            queue()
        end }
    else
        items[#items + 1] = { label = tr("Track"), run = function()
            C_QuestLog.AddQuestWatch(id)
            queue()
        end }
    end
    local voice = xiv.Narrator.questVoice(id)
    if voice == "playing" then
        items[#items + 1] = { label = tr("Stop listening"), icon = xiv.HudMenu.LISTEN, run = function()
            xiv.Narrator.stopListening(id)
        end }
    elseif voice == "ready" then
        items[#items + 1] = { label = tr("Listen again"), icon = xiv.HudMenu.LISTEN, run = function()
            xiv.Narrator.listen(id)
        end }
    end
    items[#items + 1] = { label = tr("Share with your party"),
        disabled = fight or not IsInGroup() or not C_QuestLog.IsPushableQuest(id), run = function()
            C_QuestLog.SetSelectedQuest(id)
            QuestLogPushQuest()
        end }
    items[#items + 1] = { label = tr("Link in chat"), run = function()
        linkInChat(id)
    end }
    if not fight and C_QuestLog.CanAbandonQuest(id) then
        items[#items + 1] = { label = tr("Abandon"), run = function()
            duty.abandon(id)
        end }
    end
    return items
end

local hand = CreateFrame("Frame", nil, frame)
hand:Hide()
duty.pointer = hand

local function pointHand()
    local C = duty.cursor
    local row = C.row
    local menu = xiv.MenuView
    local now = GetTime()
    local width = xiv.Window.handWidth(duty.HAND * scales())
    local gap = duty.HAND_GAP + menu.POKE.reach * width * (1 - menu.poke(now))
    local x = row.textRight - math.min(row.width, row.title.fs:GetStringWidth())
    local y = row.capMiddle
    local step = C.step and C.step <= row.used and row.steps[C.step]
    if step then
        x = row.textRight - math.min(row.width, step.text.fs:GetStringWidth())
        y = step.capMiddle
    elseif C.part == "item" and row.itemShown then
        x = row.textRight + duty.ITEM_GAP * scales()
    end
    local t = (now - C.slideAt) / duty.SLIDE
    if t < 1 then
        x = C.fromX + (x - C.fromX) * t
        y = C.fromY + (y - C.fromY) * t
    end
    C.x, C.y = x, y
    C.hand:ClearAllPoints()
    C.hand:SetPoint("RIGHT", frame, "TOPRIGHT", x - gap, y)
end

hand:SetScript("OnUpdate", pointHand)

function duty.showCursor(entry, part)
    local C = duty.cursor
    local row = duty.rowOf(entry)
    local moved = C.entry ~= nil and entry ~= nil
        and (C.entry.id ~= entry.id or C.entry.step ~= entry.step or C.part ~= part)
    C.step, C.part = entry and entry.step, part
    C.entry = entry and { kind = entry.kind, id = entry.id, step = entry.step } or nil
    if not row then
        hand:Hide()
        if C.hand then
            C.hand:Hide()
        end
        return
    end
    C.row = row
    if not C.hand then
        C.hand = xiv.Window.hand(frame, duty.HAND, 7)
    end
    local height = duty.HAND * scales()
    C.hand:SetSize(xiv.Window.handWidth(height), height)
    C.hand:Show()
    C.slideAt = 0
    if moved then
        C.fromX, C.fromY, C.slideAt = C.x, C.y, GetTime()
    end
    hand:Show()
    pointHand()
    if moved then
        xiv.Sounds.cursor()
    end
end

function duty.layout()
    xiv.Layout.place(frame, "duty")
    xiv.Layout.clearOf(frame, "duty", xiv.Minimap.obstacle())
    frame:SetAlpha(1 - xiv.setting("dutyAlpha") / 100)
end

local animator = CreateFrame("Frame", nil, frame)
animator:Hide()
duty.animator = animator

animator:SetScript("OnUpdate", function()
    if GetTime() - duty.leaving.at >= duty.RUN.leave.time then
        duty.leaving.at = nil
        animator:Hide()
        duty.refresh()
        return
    end
    frame:SetSize(arrange(duty.live, duty.shown))
end)

local function tick()
    local block = duty.live.block
    if not duty.blockShown or not block.timed or not duty.run.entered then
        duty.ticker:Cancel()
        duty.ticker = nil
        return
    end
    G.set(block.timer.text, clockText(elapsedOf(duty.run)))
end

local function syncTicker()
    local wanted = duty.blockShown and duty.live.block.timed
    if wanted and not duty.ticker then
        duty.ticker = C_Timer.NewTicker(duty.RUN.timer.every, tick)
    elseif not wanted and duty.ticker then
        duty.ticker:Cancel()
        duty.ticker = nil
    end
end

local function polestarTracker()
    local polestar = rawget(_G, "Polestar")
    local ui = type(polestar) == "table" and polestar.UI
    local tracker = type(ui) == "table" and ui.DungeonTracker
    if type(tracker) ~= "table" or type(tracker.Refresh) ~= "function" then
        return nil
    end
    return tracker
end

local function quietTracker()
    local floating = rawget(_G, "PolestarDungeonTracker")
    if duty.blockShown and floating then
        floating:Hide()
    end
end

local function showBlock(on)
    local was = duty.blockShown
    duty.blockShown = on
    syncTicker()
    if on and duty.leaving.at then
        animator:Show()
    end
    quietTracker()
    local tracker = was and not on and polestarTracker()
    if tracker then
        tracker.Refresh()
    end
end

function duty.refresh()
    duty.due = false
    local own = trackRun()
    if not duty.shows() then
        duty.shown = 0
        duty.real = false
        frame:Hide()
        showBlock(false)
        placeButtons()
        return
    end
    duty.layout()
    readLog()
    readSort()
    readTarget()
    readRun(own)
    duty.guided = guidedQuest()
    local here = GetRealZoneText()
    local count = pick(here)
    noticeReady(duty.picked, count)

    local guide = nil
    if xiv.setting("dutyGuide") and nav() then
        guide = fillGuide(duty.target and duty.travel.seconds or nil)
        guide.title = duty.guideTitle()
    end
    duty.real = count > 0
    local run = shownRun()
    local total = buildEntries(duty.live.entries, duty.picked, count, guide, run)
    local sampled = count == 0 and GetTime() < duty.previewUntil
    if sampled then
        total = sampleEntries(duty.live.entries)
    end
    duty.shown = total
    frame:SetShown(total > 0)
    if total > 0 then
        frame:SetSize(draw(duty.live, total))
        duty.layout()
    end
    showBlock(run ~= nil and not sampled and total > 0)
    if duty.muted and not duty.starved and not InCombatLockdown() then
        muteTracker()
    end
    placeButtons()
    duty.writeNav()
end

function duty.apply()
    local on = xiv.setting("dutyList") == "ffxiv"
    xiv.holdDaylight("Quests", duty.DAYLIGHT, false, on)
    mute(on)
    questieTracker(on)
    duty.refresh()
end

function duty.changed()
    xiv.forgetYield("Quests", duty.DAYLIGHT)
    duty.apply()
end

function duty.preview()
    duty.previewUntil = GetTime() + duty.PREVIEW
    duty.refresh()
    C_Timer.After(duty.PREVIEW, duty.refresh)
end

function duty.sample(stage, kind)
    if xiv.setting("dutyList") ~= "ffxiv" then
        return nil
    end
    local panel = duty.panel
    if not panel then
        panel = newView(CreateFrame("Frame", nil, stage), false)
        panel.root:SetSize(1, 1)
        panel.root:SetPoint("CENTER", stage, "CENTER")
        duty.panel = panel
    end

    local total = sampleEntries(panel.entries, kind)
    local width, height = draw(panel, total)
    local P = duty.SIDE
    local unit = frame:GetEffectiveScale() / stage:GetEffectiveScale()
    local room = math.min((stage:GetWidth() - 2 * P.pad) / (width * unit),
        (stage:GetHeight() - 2 * P.pad) / (height * unit))
    local zoom = room
    if room >= 1 then
        zoom = math.min(P.zoom, math.floor(room))
    end

    local root = panel.root
    root:SetSize(width, height)
    root:SetScale(zoom * unit)
    return root, zoom
end

local function resizeAll(view)
    for _, row in ipairs(view.rows) do
        row.size = 0
        for _, step in ipairs(row.steps) do
            step.size = 0
        end
    end
    for _, header in ipairs(view.headers) do
        header.size = 0
    end
    local block = view.block
    if block then
        block.header.size, block.name.size, block.timer.size, block.ghost.size = 0, 0, 0, 0
        for _, row in ipairs(block.rows) do
            row.size = 0
        end
    end
end

local function restyle()
    resizeAll(duty.live)
    if duty.panel then
        resizeAll(duty.panel)
    end
    duty.refresh()
end

local function noteProgress(_, id)
    if type(id) ~= "number" then
        return
    end
    local db = xiv.charDB()
    db.dutyRecent = db.dutyRecent or {}
    db.dutyRecent[id] = time()
end

A.watch(restyle)

xiv.onLoad(function()
    if xiv.setting("dutyList") == "ffxiv" then
        starve()
    end
    duty.apply()
end)

xiv.Layout.add("duty", frame)

for _, event in ipairs(duty.PROGRESS_EVENTS) do
    xiv.on(event, noteProgress)
end

for _, event in ipairs(duty.EVENTS) do
    xiv.on(event, queue)
end

xiv.on("UNIT_QUEST_LOG_CHANGED", function(_, unit)
    if unit == "player" then
        queue()
    end
end)

xiv.on("PLAYER_LOGIN", function()
    C_Timer.After(duty.QUESTIE_DELAY, function()
        questieTracker(xiv.setting("dutyList") == "ffxiv")
        muteTracker()
    end)
    local api = nav()
    if api then
        api.Follow(duty.POLESTAR, queue, {})
        C_Timer.NewTicker(duty.TRAVEL_EVERY, queue)
    end
    local polestar = polestarRun()
    if polestar and type(polestar.On) == "function" then
        polestar.On(duty.RUN_EVENT, queue)
    end
    local tracker = polestarTracker()
    if tracker then
        hooksecurefunc(tracker, "Refresh", quietTracker)
    end
end)

local function resetPattern()
    local escaped = string.gsub(INSTANCE_RESET_SUCCESS, "[%.%-%+%*%?%[%]%^%$%(%)]", "%%%0")
    return "^" .. string.gsub(escaped, "%%s", ".+") .. "$"
end

duty.RESET = resetPattern()

xiv.on("CHAT_MSG_SYSTEM", function(_, message)
    if xiv.isSecret(message) or type(message) ~= "string" then
        return
    end
    if string.match(message, duty.RESET) then
        xiv.charDB().dutyRun = nil
    end
end)

xiv.on("ENCOUNTER_START", function(_, id)
    local own = trackRun()
    if own and own.dead[id] then
        startRun(own.map)
        queue()
    end
end)

local function noteKill(id)
    local own = trackRun()
    if own then
        own.dead[id] = true
        own.last = id
    end
end

xiv.on("BOSS_KILL", function(_, id)
    noteKill(id)
end)

xiv.on("ENCOUNTER_END", function(_, id, _, _, _, success)
    if success == 1 then
        noteKill(id)
    end
end)

xiv.on("PLAYER_LOGOUT", function()
    local own = xiv.charDB().dutyRun
    if own and not own.left then
        own.left = GetServerTime()
    end
end)

xiv.on("PLAYER_REGEN_DISABLED", function()
    local frozen = {}
    for i, entry in ipairs(duty.navRows) do
        if entry.kind == "quest" then
            frozen[entry.id] = i
        end
    end
    duty.sort.frozen = frozen
end)

xiv.on("PLAYER_REGEN_ENABLED", function()
    duty.sort.frozen = nil
    if duty.placing then
        placeButtons()
    end
    queue()
end)

xiv.watchFonts(queue)

xiv.on("UI_SCALE_CHANGED", duty.refresh)
xiv.on("DISPLAY_SIZE_CHANGED", duty.refresh)
xiv.on("EDIT_MODE_LAYOUTS_UPDATED", duty.layout)
