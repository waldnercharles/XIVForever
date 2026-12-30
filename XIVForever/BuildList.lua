local _, xiv = ...

local tr = xiv.text

local list = {}
xiv.BuildList = list

list.BUTTONS = { close = "XIVForeverBuildsClose" }
list.KEYS = { "PAD2", "ESCAPE" }
list.LEVEL = 4500
list.SIZE = { width = 324, foot = 98, gap = 4 }
list.TOP = 40
list.ROWS = { x = 8, height = 44, least = 3 }
list.ROW = { icon = 32, art = 28, x = 6, name = 48, size = 14, room = 214, up = 13, split = 11.5, down = 31, check = { x = 22, width = 20, height = 16 } }
list.BAND = { x = 40, alpha = 214 / 255 }
list.NOTE = { x = 18, size = 12, y = 60 }
list.FOOT = { line = 6, gap = 14, width = 230, pitch = 34 }
list.MENU = { x = 60, y = -30 }
list.WHITE = { 238 / 255, 238 / 255, 238 / 255 }
list.GREY = { 170 / 255, 170 / 255, 170 / 255 }

local W, G, S, B = xiv.Window, xiv.GameWindow, xiv.ItemSlot, xiv.ClassBadge
local builds = xiv.TalentBuilds
local talents, face, opener, changed = nil, nil, nil, nil
local panel, skin = nil, nil
local rows, foot = {}, {}

local function padStyle()
    return InputUtil.IsGamepadUIEnabled() and not InCombatLockdown()
end

local function aim(button)
    if padStyle() then
        SmartNavigation:RefreshButtonGroups(PlayerSpellsFrame)
        SmartNavigation:SetTargetButtonForFrame(PlayerSpellsFrame, button)
    end
end

local function complain(text)
    UIErrorsFrame:AddExternalErrorMessage(text)
end

local function tell(text)
    UIErrorsFrame:AddMessage(text, 1, 0.82, 0)
end

local function nearest(index)
    local count = #builds.list()
    return count == 0 and foot[1].button or rows[math.min(index, count)].button
end

local function ask(question)
    question.owner, question.face = PlayerSpellsFrame, skin.face
    xiv.Ask.open(question)
end

local function load(index)
    local added, left = builds.load(index)
    if not added then
        complain(left)
        return
    elseif added == 0 and left == 0 then
        tell(tr("You already have these talents."))
        return
    end
    if left > 0 then
        tell(tr("Talents left for later: %1", left))
    end
    list.close()
end

local function askReplace(index)
    ask({ back = rows[index].button, text = tr("Replace the build %1 with your talents now?", builds.list()[index].name), yes = function()
        builds.replace(index)
        list.refresh()
    end })
end

local function askName(index)
    ask({ back = rows[index].button, text = tr("What should this build be called?"), words = { yes = tr("Save"), no = tr("Cancel") },
        entry = { text = builds.list()[index].name, most = builds.LONGEST }, yes = function(name)
            builds.rename(index, name)
            list.refresh()
        end })
end

local function showCode(index)
    ask({ back = rows[index].button, text = tr("Press Ctrl+C to copy this build."), words = { yes = tr("Close") },
        entry = { text = builds.write(index), fixed = true, focus = true }, yes = nop })
end

local function askRemove(index)
    ask({ back = rows[index].button, text = tr("Delete the build %1?", builds.list()[index].name), yes = function()
        builds.remove(index)
        list.refresh()
        aim(nearest(index))
    end })
end

local function add(ranks)
    local index, why = builds.add(ranks)
    if why then
        complain(why)
    end
    list.refresh()
    if index then
        aim(rows[index].button)
    end
end

local function askCode()
    ask({ back = foot[2].button, text = tr("Paste a talent build from the game or a website."), words = { yes = tr("Save"), no = tr("Cancel") },
        entry = { text = "", focus = true }, yes = function(text)
            local ranks, why = builds.read(text)
            if ranks then
                add(ranks)
            else
                complain(why)
            end
        end })
end

local function openMenu(index)
    local M, button = list.MENU, rows[index].button
    local function entry(text, run)
        return { text = text, run = function()
            run(index)
        end }
    end
    xiv.RowMenu.open({ owner = PlayerSpellsFrame, host = panel, beside = button, back = button, x = M.x, y = M.y, rows = {
        entry(tr("Load"), load), entry(tr("Replace"), askReplace), entry(tr("Rename"), askName), entry(tr("Copy as Text"), showCode), entry(tr("Delete"), askRemove) } })
end

local function newRow(index)
    local R, button = list.ROW, CreateFrame("Button", nil, panel)
    local width = list.SIZE.width - 2 * list.ROWS.x
    button:SetSize(width, list.ROWS.height)
    button:SetPoint("TOPLEFT", skin.face, "TOPLEFT", list.ROWS.x, -(list.TOP + (index - 1) * list.ROWS.height))
    button:RegisterForClicks("AnyUp")
    local row = { button = button, band = W.band(button, list.BAND.alpha, W.GOLD_BAND), picture = CreateFrame("Frame", nil, button), icon = nil,
        name = W.text(button, "LEFT", R.size, list.WHITE), split = W.text(button, "LEFT", R.split, list.GREY, xiv.MEDIA .. "Fonts\\MiedingerMedium.ttf"),
        check = W.figure(button, "ARTWORK", "check") }
    row.picture:SetSize(R.icon, R.icon)
    row.picture:SetPoint("LEFT", button, "LEFT", R.x, 0)
    row.icon = S.newRowIcon(row.picture, row.picture:CreateTexture(nil, "BORDER"))
    row.name:SetWidth(R.room)
    row.name:SetPoint("LEFT", button, "TOPLEFT", R.name, -R.up)
    row.split:SetPoint("LEFT", button, "TOPLEFT", R.name, -R.down)
    row.check:SetSize(R.check.width, R.check.height)
    row.check:SetPoint("CENTER", button, "RIGHT", -R.check.x, 0)
    W.layoutBand(row.band, button, list.BAND.x, 0, width - list.BAND.x, list.ROWS.height)
    W.showBand(row.band, false)
    button:SetScript("OnEnter", function()
        W.showBand(row.band, true)
    end)
    button:SetScript("OnLeave", function()
        W.showBand(row.band, false)
    end)
    button:SetScript("OnClick", function()
        xiv.Sounds.accept()
        openMenu(index)
    end)
    return row
end

local function newButton(text, run)
    local button = CreateFrame("Button", nil, panel)
    button:SetNormalFontObject("GameFontNormal")
    button:SetText(text)
    button:SetScript("OnClick", run)
    return G.dressButton(button)
end

local function build()
    panel = CreateFrame("Frame", nil, talents)
    panel:SetFrameLevel(list.LEVEL)
    panel:EnableMouse(true)
    skin = G.dressPanel(panel, panel, {})
    G.addTitleLine(skin)
    skin.title = W.label(skin.face)
    local close = CreateFrame("Button", list.BUTTONS.close, panel)
    close:RegisterForClicks("AnyDown")
    close:SetScript("OnClick", list.back)
    G.dressClose(skin, close)
    G.keepFromCursor(close)

    skin.note = W.text(skin.face, "LEFT", list.NOTE.size, list.GREY)
    skin.note:SetWordWrap(true)
    skin.note:SetWidth(list.SIZE.width - 2 * list.NOTE.x)
    skin.note:SetPoint("TOPLEFT", skin.face, "TOPLEFT", list.NOTE.x, -list.NOTE.y)
    skin.note:SetText(tr("Save your talents as a build, then load it again whenever you like. Loading only places the points; nothing is learned until you apply them."))
    skin.line = W.line(skin.face, "ARTWORK")
    foot = {
        newButton(tr("Save Talents"), function()
            add(builds.now())
        end),
        newButton(tr("Add From Text"), askCode),
    }
end

local function paintRow(row, build, current)
    local head = talents.treeHeaders[builds.main(build.ranks)]
    S.placeRowIcon(row.icon, row.picture, (list.ROW.icon - list.ROW.art) / 2, list.ROW.art, (list.ROW.icon - list.ROW.art) / 2)
    S.paintRowIcon(row.icon, head.displayInfo.icon)
    row.name:SetText(build.name)
    row.split:SetText(table.concat(builds.split(build.ranks), " / "))
    row.check:SetShown(current)
end

local function arrange(count)
    local R, F, Z = list.ROWS, list.FOOT, list.SIZE
    local bottom = list.TOP + math.max(R.least, count) * R.height
    G.layout(skin, Z.width, bottom + Z.foot, tr("Talent Builds"))
    W.layoutLine(skin.line, skin.face, G.TITLE_LINE.x, bottom + F.line, Z.width - 2 * G.TITLE_LINE.x, 1)
    for index, button in ipairs(foot) do
        G.layoutButton(button, F.width)
        button.button:ClearAllPoints()
        button.button:SetPoint("TOP", skin.face, "TOP", 0, -(bottom + F.line + F.gap + (index - 1) * F.pitch))
    end
end

local function place()
    local scale = panel:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local room = UIParent:GetRight() - (face:GetRight() + list.SIZE.gap) * scale
    panel:ClearAllPoints()
    if room >= list.SIZE.width * scale then
        panel:SetPoint("TOPLEFT", face, "TOPRIGHT", list.SIZE.gap, 0)
    else
        panel:SetPoint("BOTTOMRIGHT", face, "BOTTOMRIGHT", -list.SIZE.gap, G.TITLE_LINE.y)
    end
end

local function linkCursor(count)
    local D, order = SMART_NAV_INPUT_DIRECTION, {}
    for index = 1, count do
        order[index] = rows[index].button
    end
    for _, button in ipairs(foot) do
        order[#order + 1] = button.button
    end
    for index, button in ipairs(order) do
        G.steerCursor(button, D.UP, order[index - 1] or order[#order])
        G.steerCursor(button, D.DOWN, order[index + 1] or order[1])
        G.steerCursor(button, D.LEFT, true)
        G.steerCursor(button, D.RIGHT, true)
    end
end

function list.refresh()
    if not list.shown() then
        return
    end
    local saved, current = builds.list(), builds.twin(builds.now())
    arrange(#saved)
    for index, build in ipairs(saved) do
        rows[index] = rows[index] or newRow(index)
        paintRow(rows[index], build, index == current)
    end
    for index, row in ipairs(rows) do
        row.button:SetShown(index <= #saved)
    end
    skin.note:SetShown(#saved == 0)
    linkCursor(#saved)
end

local function holdKeys()
    if list.shown() and not InCombatLockdown() then
        for _, key in ipairs(list.KEYS) do
            SetOverrideBindingClick(panel, true, key, list.BUTTONS.close, "LeftButton")
        end
    end
end

local function onBinding(owner, _, key)
    if owner ~= panel and tContains(list.KEYS, key) then
        holdKeys()
    end
end

function list.shown()
    return panel ~= nil and panel:IsShown()
end

function list.back()
    if xiv.RowMenu.shown() then
        xiv.RowMenu.close()
    elseif xiv.Ask.shown() then
        xiv.Ask.cancel()
    else
        list.close()
    end
end

function list.open()
    if InCombatLockdown() then
        complain(ERR_NOT_IN_COMBAT)
        return
    end
    if not panel then
        build()
        hooksecurefunc("SetOverrideBindingClick", onBinding)
        hooksecurefunc("SetOverrideBinding", onBinding)
    end
    panel:Show()
    list.refresh()
    place()
    holdKeys()
    PlaySound(SOUNDKIT.IG_CHARACTER_INFO_TAB)
    aim(nearest(builds.twin(builds.now()) or 1))
    changed()
end

function list.close()
    if not list.shown() then
        return
    end
    panel:Hide()
    if not InCombatLockdown() then
        ClearOverrideBindings(panel)
    end
    if talents:IsVisible() then
        aim(opener)
        changed()
    end
end

function list.toggle()
    if list.shown() then
        list.close()
    else
        list.open()
    end
end

function list.setup(frame, window, button, relay)
    talents, face, opener, changed = frame, window, button, relay
    frame:HookScript("OnHide", list.close)
end

xiv.on("PLAYER_REGEN_DISABLED", list.close)
