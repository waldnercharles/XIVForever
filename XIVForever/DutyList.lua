local _, xiv = ...

local duty = {}
xiv.DutyList = duty

local function rgb(r, g, b)
    return { r / 255, g / 255, b / 255 }
end

duty.FONT = xiv.MEDIA .. "Fonts\\AxisRegular.ttf"
duty.ATLAS = xiv.MEDIA .. "Textures\\DutyList"
duty.ATLAS_SIZE = { 256, 64 }
duty.CHIPS = { next = { 0, 0, 24, 24 }, done = { 32, 0, 24, 24 } }
duty.PILLS = { glow = { 64, 0, 80, 40 }, ring = { 152, 0, 80, 40 } }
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
    "PLAYER_REGEN_DISABLED", "GROUP_ROSTER_UPDATE" }
duty.PROGRESS_EVENTS = { "QUEST_WATCH_UPDATE", "QUEST_ACCEPTED" }
duty.DAYLIGHT = "tracker"
duty.DAYLIGHT_ADDON = "DaylightUI_Quests"
duty.QUESTIE = "Questie"
duty.QUESTIE_DELAY = 1
duty.TRACKER_SETUP = { "AddContainer", "AssignModulesOrder", "SetModuleContainer" }
duty.POLESTAR = "XIVForever"
duty.TRAVEL_EVERY = 10
duty.SAMPLE_ITEM = "Interface\\Icons\\INV_Misc_Bag_10"
duty.SAMPLES = {
    { title = "Kobold Camp Cleanup", kind = "side", level = 7, zone = "Elwynn Forest", party = 1,
        steps = { { text = "Kobold Vermin slain 4/10" } } },
    { title = "Wanted: Hogger", kind = "side", level = 11, zone = "Elwynn Forest", complete = true, tag = "Elite",
        steps = { { text = "Return to Marshal Dughan in Goldshire." } } },
    { title = "The Defias Brotherhood", kind = "main", level = 22, zone = "Westfall", tag = "Dungeon",
        steps = { { text = "Defias Hideout found", done = true }, { text = "Edwin VanCleef slain 0/1" } } },
    { title = "The Lost Tools", kind = "side", level = 9, zone = "Westfall", item = true,
        steps = { { text = "Miner's Pick used on the cave wall 1/3" } } },
    { title = "A Warrior's Training", kind = "feature", level = 10, zone = "Stormwind City",
        steps = { { text = "Speak with Harry Burlguard in Stormwind." } } },
}
duty.SAMPLE_GUIDE = { title = "Marshal Dughan", seconds = 150 }

duty.records = {}
duty.picked = {}
duty.entries = {}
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
duty.marked = nil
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
duty.sort = { here = false, last = false, mode = "game" }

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

local function onClick(hit, button)
    local id = hit.row.id
    if id <= 0 or not xiv.setting("dutyClicks") then
        return
    end
    if IsShiftKeyDown() then
        C_QuestLog.RemoveQuestWatch(id)
    elseif IsControlKeyDown() or button == "RightButton" then
        if not InCombatLockdown() then
            QuestMapFrame_OpenToQuestDetails(id)
        end
    else
        local focused = C_SuperTrack.GetSuperTrackedQuestID()
        C_SuperTrack.SetSuperTrackedQuestID(focused == id and 0 or id)
    end
    queue()
end

local function newRow(view)
    local parent = view.root
    local row = { steps = {}, used = 0, itemShown = false, palette = newPalette(), size = 0, id = 0 }
    row.ring = newPill(parent, "BACKGROUND", 2)
    cutPill(row.ring, "ring")
    row.glow = newPill(parent, "BACKGROUND", 1)
    cutPill(row.glow, "glow")
    tintPill(row.glow, 1, duty.HOVER)
    row.title = G.new(parent, duty.FONT, duty.TITLE.size, duty.RINGS, A.TEXT)
    row.mark = parent:CreateTexture(nil, "OVERLAY")
    row.mark:SetTexture(duty.MARKS)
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
    local view = { root = root, live = live, rows = {}, headers = {}, rowsUsed = 0, headersUsed = 0 }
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

local function setChip(chip, kind)
    local cell, S = duty.CHIPS[kind], duty.ATLAS_SIZE
    chip:SetTexCoord(cell[1] / S[1], (cell[1] + cell[3]) / S[1], cell[2] / S[2], (cell[2] + cell[4]) / S[2])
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
    showPill(row.ring, false)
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
    row.mark:ClearAllPoints()
    row.mark:SetPoint("CENTER", root, "TOPRIGHT", column, capMiddle)
    local widest = math.min(layout.width, row.title.fs:GetStringWidth()) - right
    y = y - (lines(row.title) - 1) * duty.PITCH.line * titleSize

    for j = 1, row.used do
        y = y - (j == 1 and layout.first or layout.between)
        local step = row.steps[j]
        step.text.fs:ClearAllPoints()
        step.text.fs:SetPoint("TOPRIGHT", root, "TOPRIGHT", textRight, y + duty.ASCENT * stepSize)
        step.chip:ClearAllPoints()
        step.chip:SetPoint("CENTER", root, "TOPRIGHT", column, y + duty.X_HEIGHT * stepSize / 2)
        widest = math.max(widest, math.min(layout.width, step.text.fs:GetStringWidth()) - textRight)
        y = y - (lines(step.text) - 1) * duty.PITCH.line * stepSize
    end

    local bottom = y - (1 - duty.ASCENT) * (row.used > 0 and stepSize or titleSize)
    local pad = duty.PILL_PAD
    local width = widest + pad.x * 2
    local height = top - bottom + pad.y * 2
    placePill(row.ring, root, pad.x, top + pad.y, width, height, height / 2)
    placePill(row.glow, root, pad.x, top + pad.y, width, height, height / 2)
    showPill(row.ring, view.marked ~= nil and row.id == view.marked)
    if row.hit then
        row.hit:ClearAllPoints()
        row.hit:SetPoint("TOPRIGHT", root, "TOPRIGHT", 0, top)
        row.hit:SetSize(widest, top - bottom)
        row.hit:SetShown(view.mouse)
    end
    return y, widest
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
    layout.textRight = -(duty.COLUMN * nameScale + duty.ICON * nameScale / 2)
    layout.column = -duty.ICON * nameScale / 2
    layout.width = xiv.setting("dutyWidth")
    return layout
end

local function arrange(view, entries, count)
    local layout = layoutOf(view)
    local root = view.root
    local widest = duty.ICON * layout.nameScale
    local y, last = 0, nil
    for i = 1, count do
        local entry = entries[i]
        if entry.kind == "header" then
            local size = layout.stepSize
            y = (last == nil and -duty.ASCENT * size) or y - layout.apart
            local text = entry.header.text
            text.fs:ClearAllPoints()
            text.fs:SetPoint("TOPRIGHT", root, "TOPRIGHT", layout.textRight, y + duty.ASCENT * size)
            widest = math.max(widest, text.fs:GetStringWidth() - layout.textRight)
        else
            if last == nil then
                y = -duty.ASCENT * layout.titleSize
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

local function draw(view, entries, count, marked)
    local width = xiv.setting("dutyWidth")
    local _, stepScale = scales()
    view.mouse = view.live and (xiv.setting("dutyTips") or xiv.setting("dutyClicks"))
    view.marked = marked
    local rows, headers = 0, 0
    for i = 1, count do
        local entry = entries[i]
        if entry.kind == "header" then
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
    view.rowsUsed, view.headersUsed = rows, headers
    return arrange(view, entries, count)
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
    rec.here = rec.zone == here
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
    local count = 0
    if filter == "log" then
        for _, id in ipairs(duty.logOrder) do
            count = count + 1
            ids[count] = id
        end
    else
        local watched = C_QuestLog.GetNumQuestWatches()
        if not xiv.isSecret(watched) then
            for i = 1, watched do
                local id = C_QuestLog.GetQuestIDForQuestWatchIndex(i)
                local info = id and duty.info[id]
                if info and (filter == "tracked" or info.zone == here) then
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

local function travelText(seconds)
    if seconds < 60 then
        return "Under a minute away"
    end
    return string.format("%d min away", math.floor(seconds / 60 + 0.5))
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

local function ringedQuest()
    local mode = xiv.setting("dutyHighlight")
    if mode == "off" then
        return nil
    end
    if mode == "polestar" then
        return guidedQuest()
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

local function entryAt(i)
    local entry = duty.entries[i]
    if not entry then
        entry = {}
        duty.entries[i] = entry
    end
    return entry
end

local function buildEntries(list, count, guide)
    local zones = xiv.setting("dutyZones")
    local total, zone = 0, nil
    if guide then
        total = total + 1
        local entry = entryAt(total)
        entry.kind, entry.rec, entry.text = "quest", guide, nil
    end
    for i = 1, count do
        local rec = list[i]
        if zones and rec.zone ~= zone then
            zone = rec.zone
            total = total + 1
            local entry = entryAt(total)
            entry.kind, entry.rec, entry.text = "header", nil, zone
        end
        total = total + 1
        local entry = entryAt(total)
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

local function sampleEntries()
    local list, count = sampleList()
    local guide = nil
    if xiv.setting("dutyGuide") and nav() then
        guide = fillGuide(xiv.setting("dutyTravel") and duty.SAMPLE_GUIDE.seconds or nil)
        guide.title = duty.SAMPLE_GUIDE.title
    end
    local marked = nil
    if xiv.setting("dutyHighlight") ~= "off" then
        marked = list[1].id
    end
    return buildEntries(list, count, guide), marked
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
        return "DaylightUI's quest tracker can only be turned off while Questie is loaded, so this one steps aside. Turn off DaylightUI Quests in the AddOns list to use it."
    end
    if rival() then
        return "DaylightUI shows its own quest tracker, so this one steps aside. Change a setting here to take over again, or pick Questie's tracker in DaylightUI > Quests."
    end
    if xiv.daylightHeld("Quests", duty.DAYLIGHT) then
        return "DaylightUI's quest tracker is off while this one is on. Your DaylightUI settings stay as they are."
    end
    return nil
end

function duty.polestarNote()
    if nav() then
        return nil
    end
    return "Needs the Polestar addon, which isn't loaded."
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

function duty.layout()
    xiv.Layout.place(frame, "duty")
    frame:SetAlpha(1 - xiv.setting("dutyAlpha") / 100)
end

function duty.refresh()
    duty.due = false
    if not duty.shows() then
        duty.shown = 0
        duty.real = false
        frame:Hide()
        placeButtons()
        return
    end
    duty.layout()
    readLog()
    readSort()
    readTarget()
    duty.marked = ringedQuest()
    duty.guided = guidedQuest()
    local here = GetRealZoneText()
    local count = pick(here)
    noticeReady(duty.picked, count)

    local guide = nil
    if duty.target and xiv.setting("dutyGuide") then
        guide = fillGuide(duty.travel.seconds)
        guide.title = duty.target.title or ""
    end
    duty.real = count > 0
    local total = buildEntries(duty.picked, count, guide)
    local marked = duty.marked
    if total == 0 and GetTime() < duty.previewUntil then
        total, marked = sampleEntries()
    end
    duty.shown = total
    frame:SetShown(total > 0)
    if total > 0 then
        frame:SetSize(draw(duty.live, duty.entries, total, marked))
    end
    if duty.muted and not duty.starved and not InCombatLockdown() then
        muteTracker()
    end
    placeButtons()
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

function duty.sample(stage)
    if xiv.setting("dutyList") ~= "ffxiv" then
        return nil
    end
    local panel = duty.panel
    if not panel then
        panel = newView(CreateFrame("Frame", nil, stage), false)
        panel.root:SetSize(1, 1)
        duty.panel = panel
    end

    local total, marked = sampleEntries()
    local width, height = draw(panel, duty.entries, total, marked)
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
end)

xiv.on("PLAYER_REGEN_ENABLED", function()
    if duty.placing then
        placeButtons()
    end
    queue()
end)

xiv.watchFonts(queue)

xiv.on("UI_SCALE_CHANGED", duty.refresh)
xiv.on("DISPLAY_SIZE_CHANGED", duty.refresh)
