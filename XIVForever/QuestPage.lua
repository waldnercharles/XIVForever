local _, xiv = ...

local tr = xiv.text

local page = {}
xiv.QuestPage = page

local mapWindow = xiv.MapWindow
local mapLog = xiv.MapLog
local journal = xiv.Journal
local facts = xiv.QuestFacts
local route = xiv.Route

page.LEVEL = mapWindow.LEVELS.corners + 1
page.OBJECTIVES = tr("Objectives")
page.CHAIN = tr("Quest Chain")
page.PART = tr("Part %d of %d.")
page.NEXT = tr(" Next: %s")
page.RETURN = tr("Return to %s.")
page.RETURN_IN = tr("Return to %s, %s.")
page.THEN = tr("Then return to %s.")
page.THEN_IN = tr("Then return to %s, %s.")
page.STANDING = tr("Reputation: %s")
page.BACK = tr("Back")
page.ABANDON = tr("Abandon")
page.X = journal.SUB.x
page.WIDTH = 370
page.NOTE_X = 12
page.NOTE = { size = 12, pitch = 16 }
page.SKINS = {
    dark = { size = 13, pitch = 18, text = mapLog.CREAM, note = { 150 / 255, 146 / 255, 134 / 255 }, sub = mapLog.GREY,
        way = { 128 / 255, 214 / 255, 246 / 255 }, shadow = 0.85, thumb = 1 },
    sheet = { size = 14, pitch = 20, text = journal.BODY.color, note = { 0.44, 0.41, 0.36 }, sub = journal.TITLE.color,
        way = { 28 / 255, 92 / 255, 138 / 255 }, shadow = 0, thumb = 0.62 },
}
page.PLACES = {
    below = { skin = "dark", order = { "objectives", "reward", "chain", "description" } },
    page = { skin = "sheet", order = { "reward", "description", "objectives", "chain" } },
    beside = { skin = "sheet", order = { "reward", "description", "objectives", "chain" } },
}
page.BELOW = { list = 0.45, x = -10, rule = { x = 4, right = 8 }, top = 5, foot = 35, thumb = { x = 437, width = 6 }, mid = 19, w = 140 }
page.SHEET = { crest = 38, side = 1.5, low = 3, thumb = { x = 424, width = 6 }, foot = journal.FOOT.button + journal.FOOT.bottom,
    top = journal.RULE.y + 1, least = 300, w = 112, gap = 14 }
page.CLOSE = { x = -17, y = -15, size = 25, cross = 27 }
page.BESIDE = { left = 44, right = 12, y = 52, low = 14 }
page.FIRST = -8
page.AFTER = 6
page.LINE = 3
page.END = 12
page.WHEEL = 48
page.TURN = 900
page.HAND = 30

page.open = false
page.offset = 0
page.most = 0
page.room = 0
page.row = 1
page.col = 1
page.rows = {}
page.spec = { items = {}, choices = {}, notes = {} }
page.lines = 0
page.probe = nil
page.probeHeight = 0

local ui = {}
page.ui = ui

function page.place()
    local place = xiv.setting("mapDetails")
    if place == "off" then
        return nil
    elseif not xiv.setting("mapLog") then
        return "beside"
    end
    return place
end

function page.available()
    return page.place() ~= nil and mapWindow.picked ~= nil
end

function page.shown()
    local place = page.place()
    return place ~= nil and mapWindow.picked ~= nil and C_QuestLog.GetLogIndexForQuestID(mapWindow.picked) ~= nil
        and (place == "below" or page.open)
end

local function itemTip(kind, index, id)
    return function()
        GameTooltip:SetQuestLogItem(kind, index, id)
    end
end

local function readItems(list, kind, count, read, id)
    wipe(list)
    for index = 1, count do
        local _, icon, amount, _, usable = read(index, id)
        list[index] = { icon = icon, count = amount > 1 and tostring(amount) or nil, cannot = usable == false,
            link = GetQuestLogItemLink(kind, index, id), tip = itemTip(kind, index, id) }
    end
    if xiv.setting("rewardUpgrades") then
        xiv.GearScore.markBest(list)
    end
end

local function readQuest(id)
    local spec, index = page.spec, C_QuestLog.GetLogIndexForQuestID(id)
    local info = C_QuestLog.GetInfo(index)
    spec.id, spec.title, spec.level = id, info.title, info.level
    spec.complete = C_QuestLog.IsComplete(id) == true
    spec.mark = { xiv.QuestMarks.kind(id), spec.complete and "report" or "offer" }
    spec.description, spec.summary = GetQuestLogQuestText(index)
    spec.exp, spec.money = GetQuestLogRewardXP(id) or 0, GetQuestLogRewardMoney(id) or 0
    readItems(spec.items, "reward", GetNumQuestLogRewards(id), GetQuestLogRewardInfo, id)
    readItems(spec.choices, "choice", GetNumQuestLogChoices(id), GetQuestLogChoiceInfo, id)
    spec.objectives = C_QuestLog.GetQuestObjectives(id) or {}
    spec.notes = facts.sources(id, spec.objectives)
    spec.standing = facts.standing(id)
    spec.giver, spec.finisher = facts.giver(id), facts.finisher(id)
    spec.part, spec.parts, spec.following = facts.chain(id)
end

local function textAt(index)
    local line = ui.texts[index]
    if line == nil then
        line = ui.content:CreateFontString(nil, "OVERLAY")
        line:SetWordWrap(true)
        line:SetJustifyV("TOP")
        ui.texts[index] = line
    end
    return line
end

local function write(text, x, y, size, pitch, color, justify)
    page.lines = page.lines + 1
    local line = textAt(page.lines)
    xiv.Window.font(line, size)
    line:SetSpacing(pitch - size)
    line:SetJustifyH(justify or "LEFT")
    line:SetWidth(page.WIDTH - (x - page.X))
    line:SetTextColor(color[1], color[2], color[3])
    line:SetShadowColor(0, 0, 0, page.skin.shadow)
    line:SetShadowOffset(1, -1)
    line:SetText(text)
    line:ClearAllPoints()
    line:SetPoint("TOPLEFT", ui.content, "TOPLEFT", x, -y)
    line:Show()
    page.probe, page.probeHeight = line, line:GetStringHeight()
    return y + page.probeHeight + pitch - size
end

local function paragraph(text, y, color)
    return write(text, page.X, y, page.skin.size, page.skin.pitch, color or page.skin.text)
end

local function note(text, y)
    return write(text, page.X + page.NOTE_X, y, page.NOTE.size, page.NOTE.pitch, page.skin.note)
end

local function headed(name, label, y)
    return journal.placeSection(ui.body, name, label, y) + page.AFTER
end

local function placeOf(person)
    local info = person.ui and C_Map.GetMapInfo(person.ui)
    return info and info.name
end

local function returnLine(spec)
    local finisher = spec.finisher
    if finisher == nil or finisher.name == nil then
        return nil
    end
    local zone = placeOf(finisher)
    if zone then
        return string.format(spec.complete and page.RETURN_IN or page.THEN_IN, finisher.name, zone)
    end
    return string.format(spec.complete and page.RETURN or page.THEN, finisher.name)
end

local sections = {}

function sections.objectives(spec, y)
    local skin = page.skin
    y = headed("objectives", page.OBJECTIVES, y)
    if #spec.objectives == 0 and spec.summary and spec.summary ~= "" then
        y = paragraph(spec.summary, y, spec.complete and skin.note)
    end
    for index, objective in ipairs(spec.objectives) do
        y = paragraph(objective.text, y, objective.finished and skin.note)
        if spec.notes[index] and not objective.finished then
            y = note(spec.notes[index], y - page.LINE)
        end
    end
    local back = returnLine(spec)
    if back then
        y = paragraph(back, y, not spec.complete and skin.note)
    end
    local status = route.status(spec.id)
    if status then
        y = paragraph(status, y, skin.way)
    end
    return y
end

function sections.reward(spec, y)
    if spec.exp == 0 and spec.money == 0 and #spec.items == 0 and #spec.choices == 0 then
        return y
    end
    y = journal.placeRewards(ui.body, spec, y) + page.AFTER
    if #spec.standing > 0 then
        y = write(string.format(page.STANDING, table.concat(spec.standing, ", ")), page.X, y, page.NOTE.size,
            page.NOTE.pitch, page.skin.note)
    end
    return y
end

function sections.description(spec, y)
    if spec.description == nil or spec.description == "" then
        return y
    end
    y = paragraph(spec.description, headed("description", journal.DESCRIPTION, y))
    if page.skin == page.SKINS.sheet and spec.giver and spec.giver.name then
        y = write(spec.giver.name, page.X, y + page.LINE, page.NOTE.size, page.NOTE.pitch, page.skin.text, "RIGHT")
    end
    return y
end

function sections.chain(spec, y)
    if spec.part == nil then
        return y
    end
    local text = string.format(page.PART, spec.part, spec.parts)
    if spec.following then
        text = text .. string.format(page.NEXT, spec.following)
    end
    return paragraph(text, headed("chain", page.CHAIN, y))
end

local function press(control)
    if control.disabled then
        xiv.Sounds.blocked()
        return
    end
    xiv.Sounds.accept()
    control.run()
end

local function untip()
    if GameTooltip:IsOwned(ui.frame) then
        GameTooltip:Hide()
    end
end

local function tip(control)
    untip()
    if control.tip then
        GameTooltip:SetOwner(ui.frame, mapWindow.logSide() < 0 and "ANCHOR_RIGHT" or "ANCHOR_LEFT")
        control.tip()
        GameTooltip:Show()
    end
end

local function hitAt(index)
    local hit = ui.hits[index]
    if hit == nil then
        hit = CreateFrame("Button", nil, ui.frame)
        hit:SetScript("OnEnter", function()
            tip(hit.control)
        end)
        hit:SetScript("OnLeave", untip)
        hit:SetScript("OnClick", function()
            if hit.control.run then
                press(hit.control)
            end
        end)
        ui.hits[index] = hit
    end
    return hit
end

local function collect(rows, parent)
    for _, row in ipairs(rows) do
        page.rows[#page.rows + 1] = row
        for _, control in ipairs(row) do
            page.hitCount = page.hitCount + 1
            local hit = hitAt(page.hitCount)
            hit.control, control.parent = control, parent
            hit:SetParent(parent)
            hit:ClearAllPoints()
            hit:SetPoint("TOPLEFT", parent, "TOPLEFT", control.x, -control.y)
            hit:SetSize(control.w, control.h)
            hit:Show()
        end
    end
end

local function placeHand()
    local control = mapWindow.reading and page.rows[page.row][page.col]
    ui.hand:SetShown(control ~= false)
    if control then
        ui.hand:ClearAllPoints()
        ui.hand:SetPoint("RIGHT", control.parent, "TOPLEFT", control.x + control.hand, -(control.y + control.h / 2))
        tip(control)
    end
end

local function scroll()
    page.offset = math.max(0, math.min(page.most, page.offset))
    ui.content:ClearAllPoints()
    ui.content:SetPoint("TOPLEFT", ui.clip, "TOPLEFT", page.shift, page.offset)
    local T = page.bar
    xiv.Window.layoutThumb(ui.thumb, ui.clip, T.x, 0, T.width, page.room, page.room / (page.room + page.most),
        page.most > 0 and page.offset / page.most or 0)
    placeHand()
end

function page.turn(amount)
    if page.most > 0 and amount ~= 0 then
        page.offset = page.offset + amount * page.TURN
        scroll()
    end
end

local function build()
    local W = xiv.Window
    local frame = CreateFrame("Frame", nil, mapWindow.root)
    frame:SetFrameLevel(mapWindow.root:GetFrameLevel() + page.LEVEL)
    frame:EnableMouse(true)
    frame:EnableMouseWheel(true)
    frame:SetScript("OnMouseWheel", function(_, delta)
        page.offset = page.offset - delta * page.WHEEL
        scroll()
    end)
    frame:SetScript("OnUpdate", function()
        if page.probe and page.probe:GetStringHeight() ~= page.probeHeight then
            page.draw()
        end
    end)
    ui.frame = frame

    ui.gold = CreateFrame("Frame", nil, frame)
    ui.sheet = journal.newSheet(ui.gold)
    ui.close = CreateFrame("Button", nil, ui.gold)
    ui.close:SetSize(page.CLOSE.size, page.CLOSE.size)
    ui.close:SetPoint("CENTER", ui.gold, "TOPRIGHT", page.CLOSE.x, page.CLOSE.y)
    ui.close:SetFrameLevel(frame:GetFrameLevel() + 7)
    journal.newDisc(ui.close):SetAllPoints()
    local cross = W.close(ui.close, "OVERLAY")
    cross:SetPoint("CENTER")
    cross:SetSize(page.CLOSE.cross, page.CLOSE.cross)
    ui.close:SetScript("OnClick", page.close)

    ui.plain = CreateFrame("Frame", nil, frame)
    ui.foot = journal.newPage(ui.plain)
    ui.rule = W.line(ui.plain, "BORDER")

    ui.clip = CreateFrame("Frame", nil, frame)
    ui.clip:SetClipsChildren(true)
    ui.content = CreateFrame("Frame", nil, ui.clip)
    ui.content:SetSize(journal.W, 1)
    ui.body = journal.newBody(ui.content)
    ui.texts, ui.hits = {}, {}

    ui.above = CreateFrame("Frame", nil, frame)
    ui.above:SetAllPoints()
    ui.above:SetFrameLevel(frame:GetFrameLevel() + 6)
    ui.thumb = W.thumb(ui.above)
    ui.hand = W.hand(ui.above, page.HAND, 2)
end

local function buttonsFor(place, id)
    local fight = InCombatLockdown()
    local buttons = {}
    if place == "page" then
        buttons[1] = { label = page.BACK, run = page.close }
    end
    buttons[#buttons + 1] = { label = route.label(id, route.BUTTONS), disabled = not route.can(id), run = function()
        route.toggle(id)
    end }
    buttons[#buttons + 1] = { label = page.ABANDON, disabled = fight or not C_QuestLog.CanAbandonQuest(id), run = function()
        xiv.DutyList.abandon(id)
    end }
    return buttons
end

local function fill(spec, order)
    local body = ui.body
    journal.clear(body)
    for _, sub in ipairs(body.gold.subs) do
        sub:SetTextColor(page.skin.sub[1], page.skin.sub[2], page.skin.sub[3])
    end
    page.lines = 0
    local y = page.FIRST
    for _, name in ipairs(order) do
        y = sections[name](spec, y)
    end
    for index = page.lines + 1, #ui.texts do
        ui.texts[index]:Hide()
    end
    ui.content:SetHeight(y + page.END)
    return y + page.END
end

local function window(parent, x, y, width, height)
    ui.clip:SetParent(parent)
    ui.clip:SetFrameLevel(ui.frame:GetFrameLevel() + 2)
    ui.clip:ClearAllPoints()
    ui.clip:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
    ui.clip:SetSize(width, height)
    page.room = height
end

local function drawBelow(spec)
    local B, W, dock = page.BELOW, xiv.Window, mapLog.dock
    local width, height = dock:GetWidth(), page.height
    ui.gold:Hide()
    ui.plain:Show()
    ui.frame:ClearAllPoints()
    ui.frame:SetPoint("TOPLEFT", dock, "TOPLEFT", 0, -(mapLog.LIST.top + mapLog.room))
    ui.frame:SetSize(width, height)
    ui.plain:SetAllPoints()
    W.layoutLine(ui.rule, ui.plain, B.rule.x, 0, width - B.rule.x - B.rule.right, 1)

    journal.clear(ui.foot)
    journal.placeButtons(ui.foot, buttonsFor("below", spec.id), width, B.w, journal.BUTTON.gap, height - B.mid, 1)
    page.shift, page.bar = B.x, B.thumb
    window(ui.plain, 0, B.top, width, height - B.top - B.foot)
    return ui.foot
end

local function snapGold()
    local pixels = xiv.Layout.pixels(ui.gold)
    local left, top = ui.gold:GetLeft() * pixels, ui.gold:GetTop() * pixels
    ui.gold:AdjustPointsOffset((math.floor(left + 0.5) - left) / pixels, (math.floor(top + 0.5) - top) / pixels)
end

local function drawGold(place, spec, content)
    local S, W = page.SHEET, journal.W
    ui.plain:Hide()
    ui.gold:Show()
    ui.frame:ClearAllPoints()
    ui.gold:ClearAllPoints()
    local h, scale = nil, 1
    if place == "page" then
        local dock = mapLog.dock
        local width, height = dock:GetWidth(), dock:GetHeight()
        ui.frame:SetPoint("TOPLEFT", dock, "TOPLEFT")
        ui.frame:SetSize(width, height)
        scale = width / (W + 2 * S.side)
        h = (height - S.crest - S.low) / scale
        ui.gold:SetPoint("TOPLEFT", ui.frame, "TOPLEFT", S.side, -S.crest / scale)
    else
        local B, body = page.BESIDE, mapWindow.body
        h = math.max(S.least, math.min(body:GetHeight() - B.y - B.low, S.top + content + S.foot))
        if mapWindow.logSide() < 0 then
            ui.frame:SetPoint("TOPLEFT", body, "TOPLEFT", B.left, -B.y)
        else
            ui.frame:SetPoint("TOPRIGHT", body, "TOPRIGHT", -B.right, -B.y)
        end
        ui.frame:SetSize(W, h)
        ui.gold:SetPoint("TOPLEFT")
    end
    ui.gold:SetScale(scale)
    ui.gold:SetSize(W, h)
    snapGold()
    ui.close:SetShown(place == "beside")

    spec.buttons = buttonsFor(place, spec.id)
    spec.buttonW, spec.gap = place == "page" and S.w or nil, place == "page" and S.gap or nil
    journal.drawSheet(ui.sheet, spec, h)
    page.shift, page.bar = 0, S.thumb
    window(ui.gold, 0, S.top, W, h - S.top - S.foot)
    return ui.sheet
end

function page.takePad()
    if xiv.setting("mapDetails") == "page" and page.shown() and mapWindow.active and mapWindow.tool == nil
        and not mapWindow.reading then
        mapWindow.read(true)
    end
end

function page.draw()
    if not mapWindow.root:IsShown() then
        return
    end
    mapLog.cover(page.place() == "page" and page.shown())
    if not page.shown() then
        page.open = false
        if mapWindow.reading then
            mapWindow.read(false)
        end
        if ui.frame then
            untip()
            ui.frame:Hide()
        end
        return
    end
    if ui.frame == nil then
        build()
    end
    xiv.loadFont(journal.FONT)
    xiv.loadFont(journal.NUMBERS)
    local place = page.place()
    local spec, plan = page.spec, page.PLACES[place]
    readQuest(mapWindow.picked)
    page.skin = page.SKINS[plan.skin]
    local shade = page.skin.thumb
    ui.thumb.top:SetVertexColor(shade, shade, shade)
    ui.thumb.middle:SetVertexColor(shade, shade, shade)
    ui.thumb.bottom:SetVertexColor(shade, shade, shade)
    ui.frame:Show()
    mapWindow.hidePickedTip()
    local height = fill(spec, plan.order)
    local chrome = place == "below" and drawBelow(spec) or drawGold(place, spec, height)

    page.most = math.max(0, height - page.room)
    page.rows, page.hitCount = {}, 0
    collect(ui.body.rows, ui.content)
    collect(chrome.rows, chrome.frame)
    for index = page.hitCount + 1, #ui.hits do
        ui.hits[index]:Hide()
    end
    page.row = math.min(page.row, #page.rows)
    page.col = math.min(page.col, #page.rows[page.row])
    scroll()
    page.takePad()
end

function page.reserve(total, list)
    if page.place() ~= "below" or not page.shown() then
        page.height = 0
        return 0
    end
    page.height = total - math.min(list, math.floor(total * page.BELOW.list))
    return page.height
end

function page.picked()
    page.offset = 0
    page.row, page.col = 1, 1
    if page.place() == "beside" and xiv.setting("mapDetails") ~= "page" then
        page.open = true
    end
end

function page.first()
    local focused = C_SuperTrack.GetSuperTrackedQuestID()
    if focused and focused ~= 0 and C_QuestLog.GetLogIndexForQuestID(focused) then
        return focused
    elseif page.place() ~= "below" then
        return nil
    end
    local home, zone, first = GetRealZoneText(), "", nil
    for index = 1, C_QuestLog.GetNumQuestLogEntries() do
        local info = C_QuestLog.GetInfo(index)
        if info.isHeader then
            zone = info.title
        elseif not info.isHidden then
            if zone == home then
                return info.questID
            end
            first = first or info.questID
        end
    end
    return first
end

function page.show()
    if not page.shown() then
        page.open = page.place() ~= "below"
        page.draw()
    end
end

function page.close()
    if not page.open or not page.shown() then
        return false
    end
    page.open = false
    if mapWindow.reading then
        mapWindow.read(false)
    end
    page.draw()
    return true
end

function page.leave()
    if xiv.setting("mapDetails") == "page" then
        page.close()
    else
        mapWindow.read(false)
    end
end

function page.focus(on)
    if on then
        page.row = #page.rows
        page.col = 1
    else
        untip()
    end
    placeHand()
end

local function reveal(control)
    if control.parent ~= ui.content then
        return
    end
    if control.y < page.offset then
        page.offset = control.y - page.WHEEL
    elseif control.y + control.h > page.offset + page.room then
        page.offset = control.y + control.h - page.room + page.WHEEL
    end
end

local function nearest(row, x)
    local best, distance = 1, math.huge
    for col, control in ipairs(row) do
        local d = math.abs(control.x + control.w / 2 - x)
        if d < distance then
            best, distance = col, d
        end
    end
    return best
end

function page.move(dx, dy)
    local control = page.rows[page.row][page.col]
    local row, col = page.row + dy, page.col + dx
    if row < 1 or row > #page.rows then
        return true
    end
    if dy ~= 0 then
        col = nearest(page.rows[row], control.x + control.w / 2)
    elseif col < 1 then
        return false
    elseif col > #page.rows[row] then
        return true
    end
    page.row, page.col = row, col
    xiv.Sounds.cursor()
    reveal(page.rows[row][col])
    scroll()
    return true
end

function page.confirm()
    local control = page.rows[page.row][page.col]
    if control.run then
        press(control)
    end
end

route.watch(function()
    if ui.frame and ui.frame:IsShown() then
        page.draw()
    end
end)
