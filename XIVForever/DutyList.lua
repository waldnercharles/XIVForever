local _, xiv = ...

local duty = {}
xiv.DutyList = duty

local function rgb(r, g, b)
    return { r / 255, g / 255, b / 255 }
end

duty.FONT = xiv.MEDIA .. "Fonts\\AxisRegular.ttf"
duty.ATLAS = xiv.MEDIA .. "Textures\\DutyList"
duty.ATLAS_SIZE = { 64, 32 }
duty.CHIPS = { next = { 0, 0, 24, 24 }, done = { 32, 0, 24, 24 } }
duty.MARKS = xiv.MEDIA .. "Textures\\QuestMarks"
duty.TITLE = { size = 13.9, palette = { core = rgb(248, 234, 202), glow = rgb(105, 82, 18) } }
duty.STEP = { size = 12, palette = { core = rgb(205, 230, 240), glow = rgb(22, 86, 114) } }
duty.RINGS = { { key = "glow", r = 0.5, a = 0.1 }, { key = "glow", r = 1.2, a = 0.5 } }
duty.DONE = 0.6
duty.WRAP = 331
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
duty.DELAY = 0.15
duty.PREVIEW = 3
duty.PANEL = { pad = 16, zoom = 2 }
duty.COUNT = "^(%d+/%d+) (.+)$"
duty.PERCENT = "^(%d+%%) (.+)$"
duty.EVENTS = { "QUEST_LOG_UPDATE", "QUEST_WATCH_LIST_CHANGED", "QUEST_WATCH_UPDATE", "QUEST_ACCEPTED",
    "QUEST_REMOVED", "QUEST_TURNED_IN", "ZONE_CHANGED_NEW_AREA", "PLAYER_ENTERING_WORLD" }
duty.DAYLIGHT = "tracker"
duty.DAYLIGHT_ADDON = "DaylightUI_Quests"
duty.QUESTIE = "Questie"
duty.QUESTIE_DELAY = 1
duty.TRACKER_SETUP = { "AddContainer", "AssignModulesOrder", "SetModuleContainer" }
duty.SAMPLE_ITEM = "Interface\\Icons\\INV_Misc_Bag_10"
duty.SAMPLES = {
    { title = "Kobold Camp Cleanup", kind = "side", state = "offer", steps = { { text = "Kobold Vermin slain 4/10" } } },
    { title = "The Defias Brotherhood", kind = "main", state = "offer",
        steps = { { text = "Defias Hideout found", done = true }, { text = "Edwin VanCleef slain 0/1" } } },
    { title = "Wanted: Hogger", kind = "side", state = "report",
        steps = { { text = "Return to Marshal Dughan in Goldshire." } } },
    { title = "The Lost Tools", kind = "side", state = "offer", item = true,
        steps = { { text = "Use the Miner's Pick on the cave wall." } } },
    { title = "A Warrior's Training", kind = "feature", state = "offer",
        steps = { { text = "Speak with Harry Burlguard in Stormwind." } } },
}

duty.quests = {}
duty.count = 0
duty.real = false
duty.due = false
duty.previewUntil = 0
duty.starved = false
duty.muted = false
duty.hooked = false
duty.silenced = setmetatable({}, { __mode = "k" })
duty.buttons = {}
duty.placing = false
duty.panel = nil

local A = xiv.Appearance
local G = xiv.GlowText
local marks = xiv.QuestMarks

local function noop() end

local function newStep(parent)
    local step = { text = G.new(parent, duty.FONT, duty.STEP.size, duty.RINGS, A.TEXT) }
    step.chip = parent:CreateTexture(nil, "OVERLAY")
    step.chip:SetTexture(duty.ATLAS)
    step.chip:SetSize(duty.CHIP, duty.CHIP)
    return step
end

local function newRow(parent)
    local row = { steps = {}, used = 0, itemShown = false }
    row.title = G.new(parent, duty.FONT, duty.TITLE.size, duty.RINGS, A.TEXT)
    row.mark = parent:CreateTexture(nil, "OVERLAY")
    row.mark:SetTexture(duty.MARKS)
    row.mark:SetSize(duty.ICON, duty.ICON)
    row.item = parent:CreateTexture(nil, "OVERLAY")
    row.item:SetSize(duty.ITEM, duty.ITEM)
    row.item:SetTexCoord(xiv.ICON_CROP, 1 - xiv.ICON_CROP, xiv.ICON_CROP, 1 - xiv.ICON_CROP)
    return row
end

local function newView(root)
    return { root = root, rows = {}, shown = 0 }
end

local frame = CreateFrame("Frame", "XIVForeverDutyList", UIParent)
frame:SetFrameStrata("LOW")
frame:EnableMouse(false)
frame:SetSize(1, 1)
frame:Hide()
duty.frame = frame
duty.live = newView(frame)

local function wrapText(text, size)
    G.wrap(text, duty.WRAP, (duty.PITCH.line - 1) * A.scaled(size), "RIGHT")
end

local function wrapAll(view)
    for _, row in ipairs(view.rows) do
        wrapText(row.title, duty.TITLE.size)
        for _, step in ipairs(row.steps) do
            wrapText(step.text, duty.STEP.size)
        end
    end
end

local function rowAt(view, i)
    local row = view.rows[i]
    if row then
        return row
    end
    row = newRow(view.root)
    view.rows[i] = row
    wrapText(row.title, duty.TITLE.size)
    G.paint(row.title, duty.TITLE.palette)
    return row
end

local function stepAt(row, j, parent)
    local step = row.steps[j]
    if step then
        return step
    end
    step = newStep(parent)
    row.steps[j] = step
    wrapText(step.text, duty.STEP.size)
    return step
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
    for _, step in ipairs(row.steps) do
        G.show(step.text, false)
        step.chip:Hide()
    end
end

local function fillRow(view, row, quest)
    G.set(row.title, quest.title)
    G.show(row.title, true)
    setMark(row.mark, quest.kind, quest.state)
    row.mark:Show()
    row.itemShown = quest.item ~= nil and xiv.setting("dutyItems")
    if row.itemShown then
        row.item:SetTexture(quest.item)
    end
    row.item:SetShown(row.itemShown)
    row.used = quest.count
    for j = 1, quest.count do
        local data = quest.steps[j]
        local step = stepAt(row, j, view.root)
        G.set(step.text, data.text)
        G.paint(step.text, duty.STEP.palette, data.done and duty.DONE or 1)
        G.show(step.text, true)
        setChip(step.chip, data.done and "done" or "next")
        step.chip:SetAlpha(data.done and duty.DONE or 1)
        step.chip:Show()
    end
    for j = quest.count + 1, #row.steps do
        G.show(row.steps[j].text, false)
        row.steps[j].chip:Hide()
    end
end

local function lines(text)
    return math.max(1, text.fs:GetNumLines())
end

local function arrange(view)
    local root = view.root
    local titleSize, stepSize = A.scaled(duty.TITLE.size), A.scaled(duty.STEP.size)
    local titleLine, stepLine = duty.PITCH.line * titleSize, duty.PITCH.line * stepSize
    local first, between, apart = A.scaled(duty.PITCH.first), A.scaled(duty.PITCH.step), A.scaled(duty.PITCH.quest)
    local textRight = -(duty.COLUMN + duty.ICON / 2)
    local column = -duty.ICON / 2

    local widest = 0
    local y = -duty.ASCENT * titleSize
    for i = 1, view.shown do
        local row = view.rows[i]
        local right = textRight
        local capMiddle = y + duty.CAP * titleSize / 2
        if row.itemShown then
            row.item:ClearAllPoints()
            row.item:SetPoint("CENTER", root, "TOPRIGHT", textRight - duty.ITEM / 2, capMiddle)
            right = textRight - duty.ITEM - duty.ITEM_GAP
        end
        row.title.fs:ClearAllPoints()
        row.title.fs:SetPoint("TOPRIGHT", root, "TOPRIGHT", right, y + duty.ASCENT * titleSize)
        row.mark:ClearAllPoints()
        row.mark:SetPoint("CENTER", root, "TOPRIGHT", column, capMiddle)
        widest = math.max(widest, math.min(duty.WRAP, row.title.fs:GetStringWidth()) - right)
        y = y - (lines(row.title) - 1) * titleLine

        for j = 1, row.used do
            y = y - (j == 1 and first or between)
            local step = row.steps[j]
            step.text.fs:ClearAllPoints()
            step.text.fs:SetPoint("TOPRIGHT", root, "TOPRIGHT", textRight, y + duty.ASCENT * stepSize)
            step.chip:ClearAllPoints()
            step.chip:SetPoint("CENTER", root, "TOPRIGHT", column, y + duty.X_HEIGHT * stepSize / 2)
            widest = math.max(widest, math.min(duty.WRAP, step.text.fs:GetStringWidth()) - textRight)
            y = y - (lines(step.text) - 1) * stepLine
        end
        if i < view.shown then
            y = y - apart
        end
    end

    local width = math.max(widest, duty.ICON)
    local height = -y + (1 - duty.ASCENT) * stepSize
    return width, height
end

local function draw(view, quests, count)
    for i = 1, count do
        fillRow(view, rowAt(view, i), quests[i])
    end
    for i = count + 1, #view.rows do
        hideRow(view.rows[i])
    end
    view.shown = count
    return arrange(view)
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

local function stepFor(quest, j)
    local step = quest.steps[j]
    if not step then
        step = {}
        quest.steps[j] = step
    end
    return step
end

local function readSteps(quest, id, index, complete)
    if complete then
        local step = stepFor(quest, 1)
        step.text = GetQuestLogCompletionText(index) or QUEST_WATCH_QUEST_READY
        step.done = false
        quest.count = 1
        return
    end
    if C_QuestLog.IsFailed(id) then
        local step = stepFor(quest, 1)
        step.text = FAILED
        step.done = false
        quest.count = 1
        return
    end
    local total = GetNumQuestLeaderBoards(index)
    if total == 0 then
        local step = stepFor(quest, 1)
        step.text = select(2, GetQuestLogQuestText(index))
        step.done = false
        quest.count = step.text and step.text ~= "" and 1 or 0
        return
    end
    quest.count = 0
    for j = 1, total do
        local text, _, finished = GetQuestLogLeaderBoard(j, index, true)
        if text and text ~= "" then
            quest.count = quest.count + 1
            local step = stepFor(quest, quest.count)
            step.text = counted(text)
            step.done = finished and true or false
        end
    end
end

local function readQuest(quest, id)
    local index = C_QuestLog.GetLogIndexForQuestID(id)
    if not index then
        return false
    end
    local complete = C_QuestLog.IsComplete(id)
    quest.id = id
    quest.title = C_QuestLog.GetTitleForQuestID(id) or ""
    quest.kind = marks.kind(id)
    quest.state = complete and "report" or "offer"

    local link, item, _, whenDone = GetQuestLogSpecialItemInfo(index)
    quest.item, quest.link, quest.index = nil, nil, index
    if item and (not complete or whenDone) then
        quest.item, quest.link = item, link
    end

    readSteps(quest, id, index, complete)
    return true
end

local function readList()
    local most = xiv.setting("dutyCount")
    local watched = C_QuestLog.GetNumQuestWatches()
    local count = 0
    if not xiv.isSecret(watched) then
        for i = 1, watched do
            if count == most then
                break
            end
            local id = C_QuestLog.GetQuestIDForQuestWatchIndex(i)
            if id then
                local quest = duty.quests[count + 1]
                if not quest then
                    quest = { steps = {}, count = 0 }
                    duty.quests[count + 1] = quest
                end
                if readQuest(quest, id) then
                    count = count + 1
                end
            end
        end
    end
    duty.count = count
end

local function sampleList(most)
    local list = duty.samples
    if not list then
        list = {}
        for i, sample in ipairs(duty.SAMPLES) do
            list[i] = { title = sample.title, kind = sample.kind, state = sample.state, steps = sample.steps,
                count = #sample.steps, item = sample.item and duty.SAMPLE_ITEM or nil }
        end
        duty.samples = list
    end
    return list, math.min(most, #list)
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
    local shown = frame:IsShown()
    local ui = UIParent:GetEffectiveScale()
    for i = 1, math.max(#duty.buttons, duty.live.shown) do
        local row = duty.live.rows[i]
        local quest = duty.quests[i]
        local wanted = shown and duty.real and i <= duty.live.shown and row.itemShown and quest.link
        local button = wanted and buttonAt(i) or duty.buttons[i]
        if button then
            if wanted then
                local k = row.item:GetEffectiveScale() / ui
                local left, bottom, width, height = row.item:GetRect()
                button:SetAttribute("item", quest.link)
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
    local on = duty.shows()
    if not on then
        duty.count = 0
        duty.real = false
        frame:Hide()
        placeButtons()
        return
    end
    duty.layout()
    readList()
    local quests, count = duty.quests, duty.count
    duty.real = count > 0
    if not duty.real and GetTime() < duty.previewUntil then
        quests, count = sampleList(xiv.setting("dutyCount"))
    end
    if duty.muted and not duty.starved and not InCombatLockdown() then
        muteTracker()
    end
    frame:SetShown(count > 0)
    if count > 0 then
        frame:SetSize(draw(duty.live, quests, count))
    end
    placeButtons()
end

local function queue()
    if duty.due then
        return
    end
    duty.due = true
    C_Timer.After(duty.DELAY, duty.refresh)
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

local function newPanel(stage)
    local root = CreateFrame("Frame", nil, stage)
    root:SetSize(1, 1)
    return newView(root)
end

function duty.sample(stage)
    if xiv.setting("dutyList") ~= "ffxiv" then
        return nil
    end
    local panel = duty.panel
    if not panel then
        panel = newPanel(stage)
        duty.panel = panel
    end

    local quests, count = sampleList(xiv.setting("dutyCount"))
    local width, height = draw(panel, quests, count)
    local P = duty.PANEL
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

local function restyle()
    wrapAll(duty.live)
    if duty.panel then
        wrapAll(duty.panel)
    end
    duty.refresh()
end

A.watch(restyle)

xiv.onLoad(function()
    if xiv.setting("dutyList") == "ffxiv" then
        starve()
    end
    duty.apply()
end)

xiv.Layout.add("duty", frame)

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
end)

xiv.on("PLAYER_REGEN_ENABLED", function()
    if duty.placing then
        placeButtons()
    end
end)

xiv.watchFonts(queue)

xiv.on("UI_SCALE_CHANGED", duty.refresh)
xiv.on("DISPLAY_SIZE_CHANGED", duty.refresh)
