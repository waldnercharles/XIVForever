local _, xiv = ...

local tr = xiv.text

local menu = {}
xiv.Menu = menu

local schema = xiv.Schema
local main = xiv.MainMenu
local view = xiv.MenuView

menu.REPEAT_DELAY = 0.35
menu.REPEAT_RATE = 0.09
menu.FAST_RATE = 0.035
menu.FAST_AFTER = 1.2
menu.HOLD = 0.35
menu.CAPTURE_TIME = 6
menu.CAPTURE_HINT = tr("Hold the buttons, then let go of one")
menu.PICKER_MIN = 5
menu.SETS = 8
menu.STEP_SLOTS = 3
menu.RESTORE_PASSES = 4
menu.GROUPS = {}
menu.TAB_GROUPS = {}
for _, page in ipairs(schema.PAGES) do
    menu.GROUPS[#menu.GROUPS + 1] = { label = page.label, short = page.short, icon = page.icon, tabs = {}, ownEntry = false }
end
for _, category in ipairs(main.CATEGORIES) do
    for _, item in ipairs(category.items) do
        for _, group in ipairs(menu.GROUPS) do
            if group.label == item.settings then
                group.ownEntry = true
            end
        end
    end
end
for index, tab in ipairs(schema.TABS) do
    for group, page in ipairs(menu.GROUPS) do
        if page.label == tab.page then
            page.tabs[#page.tabs + 1] = { label = tab.label, index = index }
            menu.TAB_GROUPS[tab.key] = group
        end
    end
    assert(menu.TAB_GROUPS[tab.key], tab.page)
end
menu.BUTTON_HELP = {
    [view.BUTTON_DEFAULT] = tr("Put every setting on this tab back to its default. Choose Apply to keep the change."),
    [view.BUTTON_APPLY] = tr("Keep the changes you have made."),
    [view.BUTTON_CLOSE] = tr("Return to the main menu."),
}
menu.LEAVE_ASK = tr("Apply the changes you have made?")
menu.LOGOUT_ASK = tr("Log out now?")
menu.LOGIN_TAG = tr("Log out to apply")
menu.LOGOUT = { macro = function() return xiv.Sleep.logOutText() end }
menu.keyed = false
menu.GAME_MENU_LABEL = "XIV Forever"
menu.NAV = {
    { action = "up", pad = { "PADDUP" }, keys = { "UP" }, repeats = true, strip = true },
    { action = "down", pad = { "PADDDOWN" }, keys = { "DOWN" }, repeats = true, strip = true },
    { action = "left", pad = { "PADDLEFT" }, keys = { "LEFT" }, repeats = true, strip = true },
    { action = "right", pad = { "PADDRIGHT" }, keys = { "RIGHT" }, repeats = true, strip = true },
    { action = "activate", pad = { "PAD1" }, keys = { "ENTER", "SPACE" }, strip = true },
    { action = "back", pad = { "PAD2" }, keys = { "ESCAPE", "BACKSPACE" }, strip = true },
    { action = "reset", pad = { "PAD3" }, keys = { "DELETE" }, strip = true },
    { action = "apply", pad = { "PAD4" }, keys = {}, strip = true },
    { action = "prevTab", pad = { "PADLSHOULDER" }, keys = { "Q" } },
    { action = "nextTab", pad = { "PADRSHOULDER" }, keys = { "E" } },
    { action = "prevSection", pad = { "PADLTRIGGER" }, keys = { "PAGEUP" } },
    { action = "nextSection", pad = { "PADRTRIGGER" }, keys = { "PAGEDOWN" } },
    { action = "try", pad = { "PADBACK" }, keys = {}, strip = true, always = true },
    { action = "close", pad = { "PADFORWARD" }, keys = {}, strip = true },
    { action = "play", pad = { "PADRSTICK" }, keys = {}, strip = true },
    { action = "none", pad = { "PADLSTICK" }, keys = {} },
}
menu.PLACE_TICK = 2
menu.state = {
    mode = "closed",
    area = "column",
    tab = 1,
    selected = nil,
    first = 1,
    follow = true,
    before = {},
    session = false,
    opener = nil,
    button = view.BUTTON_CLOSE,
    ask = nil,
    picker = nil,
    capture = nil,
    moving = nil,
    hold = nil,
    tryDown = nil,
    focus = false,
    slot = 1,
}
menu.buttons = {}

BINDING_HEADER_XIVFOREVER = "XIV Forever"
BINDING_NAME_XIVFOREVER_MENU = tr("Open main menu")

local function say(text)
    xiv.say(tr("Menu: %1", text))
end

local function blocked()
    local hold = menu.state.hold
    if hold and hold.blocked then
        return
    end
    if hold then
        hold.blocked = true
    end
    xiv.Sounds.blocked()
end

local function saved()
    local db = xiv.db()
    if type(db.menu) ~= "table" then
        db.menu = {}
    end
    if type(db.menu.rows) ~= "table" then
        db.menu.rows = {}
    end
    if type(db.menu.first) ~= "table" then
        db.menu.first = {}
    end
    if type(db.menu.groups) ~= "table" then
        db.menu.groups = {}
    end
    if type(db.menu.home) ~= "table" then
        db.menu.home = {}
    end
    if type(db.menu.home.items) ~= "table" then
        db.menu.home.items = {}
    end
    return db.menu
end

local function tabKey()
    return schema.TABS[menu.state.tab].key
end

function menu.rows()
    return schema.forTab(tabKey())
end

function menu.groupIndex(key)
    return assert(menu.TAB_GROUPS[key], key)
end

function menu.groupOf(key)
    return menu.GROUPS[menu.groupIndex(key)]
end

local function selectedEntry(rows)
    return rows[menu.state.selected].entry
end

local function nextEntry(rows, from, step)
    local index = from + step
    while rows[index] do
        if rows[index].entry then
            return index
        end
        index = index + step
    end
    return nil
end

local function listHeight()
    return view.LIST_BOTTOM - view.listTopFor(#menu.groupOf(tabKey()).tabs)
end

local function keepVisible(rows)
    local state = menu.state
    local room = listHeight()
    local selected = state.selected
    local top = selected
    if rows[selected - 1] and rows[selected - 1].section then
        top = selected - 1
    end
    state.first = math.max(1, math.min(state.first, top))

    local used = 0
    for index = state.first, selected do
        used = used + view.rowHeight(rows[index])
    end
    while used > room do
        used = used - view.rowHeight(rows[state.first])
        state.first = state.first + 1
    end

    for index = selected + 1, #rows do
        if used > room then
            break
        end
        used = used + view.rowHeight(rows[index])
    end
    while state.first > 1 and used + view.rowHeight(rows[state.first - 1]) <= room do
        state.first = state.first - 1
        used = used + view.rowHeight(rows[state.first])
    end
end

local function lastVisible(rows)
    local room = listHeight()
    local last = menu.state.first - 1
    local used = 0
    for index = menu.state.first, #rows do
        used = used + view.rowHeight(rows[index])
        if used > room then
            return last
        end
        last = index
    end
    return last
end

local function remember()
    local key = tabKey()
    local entry = selectedEntry(menu.rows())
    local store = saved()
    store.rows[key] = entry.key or entry.id or entry.label
    store.first[key] = menu.state.first
    store.groups[menu.groupOf(key).label] = key
end

local function restoreRow()
    local state = menu.state
    xiv.ComboEditor.forget()
    xiv.OwnBuffs.forget()
    local rows = menu.rows()
    local store = saved()
    local wanted = store.rows[tabKey()]
    state.selected = nil
    for index, item in ipairs(rows) do
        local entry = item.entry
        if entry and wanted and (entry.key == wanted or entry.id == wanted or entry.label == wanted) then
            state.selected = index
        end
    end
    if not state.selected then
        state.selected = nextEntry(rows, 0, 1)
    end
    state.first = store.first[tabKey()] or 1
    state.follow = true
    keepVisible(rows)
end

function menu.select(id)
    local state = menu.state
    local rows = menu.rows()
    for index, row in ipairs(rows) do
        if row.entry and row.entry.id == id then
            state.selected = index
            state.follow = true
            keepVisible(rows)
            return
        end
    end
    error(id)
end

local function valueText(entry, value)
    if value == nil then
        return ""
    end
    return schema.label(entry, value)
end

local function markOf(entry, value)
    if not entry.swatches then
        return nil
    end
    for _, item in ipairs(schema.values(entry)) do
        if item.value == value then
            return item
        end
    end
    return nil
end

local function isList(entry)
    if entry.kind ~= "choice" then
        return false
    end
    return entry.picker or #schema.values(entry) >= menu.PICKER_MIN
end

local function hasSet(value, number)
    return string.find(tostring(value or ""), tostring(number), 1, true) ~= nil
end

local function flipSet(value, number)
    local out = {}
    for set = 1, menu.SETS do
        local on = hasSet(value, set)
        if set == number then
            on = not on
        end
        if on then
            out[#out + 1] = tostring(set)
        end
    end
    return table.concat(out)
end

local function captureLeft()
    local capture = menu.state.capture
    if not capture then
        return 0
    end
    return math.max(1, math.ceil(menu.CAPTURE_TIME - (GetTime() - capture.started)))
end

local function itemFor(item, selected)
    if item.section then
        return { section = xiv.sense(item.section, "section") }
    end
    local entry = item.entry
    local value = schema.get(entry)
    local before = entry.key and menu.state.before[entry.key]
    local mark = markOf(entry, value)
    local out = {
        entry = entry,
        value = value,
        valueLabel = valueText(entry, value),
        selected = selected,
        list = isList(entry),
        swatch = mark and mark.swatch,
        icon = mark and mark.icon,
        changed = entry.key ~= nil and value ~= schema.default(entry),
        off = entry.needs and entry.needs() or nil,
    }
    if entry.key and before ~= nil and before ~= value then
        out.was = valueText(entry, before)
    elseif entry.login then
        local note, changed = entry.login(entry)
        out.login = note and changed and menu.LOGIN_TAG or nil
    end
    if entry.kind == "sets" or entry.kind == "step" then
        out.slot = selected and menu.state.slot or nil
        out.moving = selected and menu.state.moving ~= nil
    end
    if entry.kind == "chord" then
        out.cells = xiv.Controls.cells(entry.chord)
        out.slot = selected and menu.state.slot or nil
        local capture = menu.state.capture
        if capture and capture.entry == entry then
            out.capture = tr("Press buttons")
            out.slot = capture.slot
        end
    end
    return out
end

local function detailFor(entry)
    local picker = menu.state.picker
    if picker and picker.choose then
        local item = picker.items[picker.index]
        return { title = picker.title, text = picker.text, values = item.text and { { label = item.label, text = item.text, current = true } } or {} }
    end
    if entry.detail then
        return entry.detail()
    end
    local value = schema.get(entry)
    local detail = { title = entry.label, values = {}, sample = entry.sample }
    if entry.kind == "choice" then
        for _, item in ipairs(schema.values(entry)) do
            if item.text then
                detail.values[#detail.values + 1] = { label = item.label, text = item.text, current = item.value == value }
            end
        end
    end
    if entry.kind == "chord" then
        local cells = xiv.Controls.cells(entry.chord)
        for index, label in ipairs({ tr("Primary"), tr("Secondary") }) do
            detail.values[#detail.values + 1] = {
                label = label,
                text = xiv.Controls.describe(cells[index]),
                current = index == menu.state.slot,
            }
        end
    end
    if entry.key then
        local note = tr("Default: %1.", valueText(entry, schema.default(entry)))
        local before = menu.state.before[entry.key]
        if before ~= nil and before ~= value then
            note = note .. tr(" You changed this from %1. Choose Apply to keep it.", valueText(entry, before))
        end
        if entry.combat and InCombatLockdown() then
            note = note .. tr(" Applies after combat.")
        end
        local off = entry.needs and entry.needs()
        if off then
            note = off .. " " .. note
        end
        local login = entry.login and entry.login(entry)
        if login then
            note = view.goldText(login) .. "\n\n" .. note
        end
        detail.note = note
    end
    return detail
end

local function verb(entry)
    if entry.kind == "toggle" then
        return schema.get(entry) and tr("Turn off") or tr("Turn on")
    end
    if entry.kind == "action" then
        return schema.button(entry)
    end
    if entry.kind == "chord" then
        return tr("Set button")
    end
    if entry.kind == "step" then
        return menu.state.slot > 1 and tr("Set condition") or tr("Edit step")
    end
    if entry.kind == "sets" then
        return hasSet(schema.get(entry), menu.state.slot) and tr("Untick") or tr("Tick")
    end
    if entry.kind == "choice" then
        return isList(entry) and tr("Open list") or tr("Next")
    end
    return nil
end

local function stepped(entry)
    return entry.kind == "choice" or entry.kind == "range"
end

local function slotLabel(entry)
    if entry.kind == "chord" then
        return tr("Slot")
    end
    if entry.kind == "sets" then
        return tr("Hotbar")
    end
    if entry.kind == "step" then
        return tr("Condition")
    end
    return tr("Change")
end

local function hasSlots(entry)
    return entry.kind == "chord" or entry.kind == "sets" or entry.kind == "step"
end

local function canReset(entry)
    if entry.kind == "chord" then
        return xiv.Controls.cells(entry.chord)[menu.state.slot] ~= ""
    end
    if entry.kind == "step" then
        return entry.clears(menu.state.slot)
    end
    return (entry.key ~= nil or entry.read ~= nil) and schema.get(entry) ~= schema.default(entry)
end

local function clearLabel(entry)
    if entry.kind == "chord" or entry.kind == "step" and menu.state.slot > 1 then
        return tr("Clear")
    end
    if entry.kind == "step" then
        return entry.step.hide and tr("Turn on") or tr("Turn off")
    end
    return tr("Reset")
end

local function dirty()
    local before = menu.state.before
    for _, entry in ipairs(schema.list) do
        if entry.key and schema.get(entry) ~= before[entry.key] then
            return true
        end
    end
    return false
end

local function playHint(hints, entry)
    if entry.preview then
        hints[#hints + 1] = { keys = { "PADRSTICK" }, label = tr("Play") }
    end
    return hints
end

local function pickerHints()
    local picker = menu.state.picker
    local hints = { { keys = { "DIRPADVERTICAL" }, label = xiv.sense("Move", "cursor") } }
    if picker.grouped then
        hints[#hints + 1] = { keys = { "DIRPADHORIZONTAL" }, label = tr("Jump") }
    end
    hints[#hints + 1] = { keys = { "PAD1" }, label = tr("Choose") }
    hints[#hints + 1] = { keys = { "PAD2" }, label = picker.back and tr("Back") or tr("Cancel") }
    return playHint(hints, picker.entry)
end

local function captureHint()
    return { label = tr("Cancels in %1", captureLeft()) }
end

local function tabHint(right)
    if #menu.groupOf(tabKey()).tabs > 1 then
        right[#right + 1] = { keys = { "PADLSHOULDER", "PADRSHOULDER" }, label = tr("Tab") }
    end
    return right
end

local function columnHints(changed)
    return {
        { keys = { "DIRPADVERTICAL" }, label = tr("Section") },
        { keys = { "PAD1" }, label = tr("Open") },
        { keys = { "PAD2" }, label = tr("Back") },
        { keys = { "PAD4" }, label = tr("Apply"), dim = not changed },
    }, tabHint({})
end

local function footerHints(changed)
    return {
        { keys = { "DIRPADHORIZONTAL" }, label = tr("Button") },
        { keys = { "PAD1" }, label = view.BUTTONS[menu.state.button] },
        { keys = { "PAD2" }, label = tr("Back") },
        { keys = { "PAD4" }, label = tr("Apply"), dim = not changed },
    }, tabHint({})
end

local function pageHints(entry, changed)
    local left = {}
    if stepped(entry) or hasSlots(entry) then
        left[#left + 1] = { keys = { "DIRPADHORIZONTAL" }, label = slotLabel(entry) }
    end
    local action = verb(entry)
    if action then
        left[#left + 1] = { keys = { "PAD1" }, label = action }
    end
    left[#left + 1] = { keys = { "PAD2" }, label = tr("Back") }
    left[#left + 1] = { keys = { "PAD3" }, label = clearLabel(entry), dim = not canReset(entry) }
    left[#left + 1] = { keys = { "PAD4" }, label = tr("Apply"), dim = not changed }
    playHint(left, entry)

    local right = tabHint(schema.TABS[menu.state.tab].listed and {} or { { keys = { "PADBACK" }, label = tr("Try in game") } })
    right[#right + 1] = { keys = { "PADLTRIGGER", "PADRTRIGGER" }, label = tr("Heading") }
    return left, right
end

local function windowHints(entry, changed)
    local state = menu.state
    if state.ask then
        return {
            { keys = { "DIRPADHORIZONTAL" }, label = tr("Choose") },
            { keys = { "PAD1" }, label = tr("OK") },
            { keys = { "PAD2" }, label = tr("Cancel") },
        }, {}
    end
    if state.capture then
        return { { label = menu.CAPTURE_HINT } }, { captureHint() }
    end
    if state.picker then
        return pickerHints(), {}
    end
    if state.moving then
        return {
            { keys = { "DIRPADVERTICAL" }, label = tr("Move the step") },
            { keys = { "PAD1" }, label = tr("Keep") },
            { keys = { "PAD2" }, label = tr("Cancel") },
        }, {}
    end
    if state.area == "column" then
        return columnHints(changed)
    end
    if state.area == "footer" then
        return footerHints(changed)
    end
    return pageHints(entry, changed)
end

local function stripHints(entry)
    local state = menu.state
    if state.capture then
        return { { label = menu.CAPTURE_HINT }, captureHint() }
    end
    if state.picker then
        return pickerHints()
    end
    if not state.focus then
        return {
            { keys = { "PADBACK" }, label = tr("Menu") },
            { prefix = tr("Hold"), keys = { "PADBACK" }, label = tr("Adjust here") },
        }
    end
    local hints = {}
    if stepped(entry) or hasSlots(entry) then
        hints[#hints + 1] = { keys = { "DIRPADHORIZONTAL" }, label = slotLabel(entry) }
    end
    hints[#hints + 1] = { keys = { "DIRPADVERTICAL" }, label = tr("Setting") }
    local action = verb(entry)
    if action then
        hints[#hints + 1] = { keys = { "PAD1" }, label = action }
    end
    hints[#hints + 1] = { keys = { "PAD2" }, label = tr("Done") }
    playHint(hints, entry)
    hints[#hints + 1] = { keys = { "PADBACK" }, label = tr("Menu") }
    return hints
end

local function addBox(box, region, k)
    local left, bottom, width, height = region:GetRect()
    if xiv.isSecret(left) or xiv.isSecret(bottom) or xiv.isSecret(width) or xiv.isSecret(height) then
        return
    end
    if not left or width < 2 or height < 2 then
        return
    end
    box[1] = math.min(box[1], left * k)
    box[2] = math.min(box[2], bottom * k)
    box[3] = math.max(box[3], (left + width) * k)
    box[4] = math.max(box[4], (bottom + height) * k)
end

local function addFrame(box, frame, depth)
    local k = frame:GetEffectiveScale() / UIParent:GetEffectiveScale()
    addBox(box, frame, k)
    if depth == 0 then
        return
    end
    for _, region in ipairs({ frame:GetRegions() }) do
        if region:IsShown() then
            addBox(box, region, k)
        end
    end
    for _, child in ipairs({ frame:GetChildren() }) do
        if child:IsShown() then
            addFrame(box, child, depth - 1)
        end
    end
end

local function covered(box, left, bottom, width, height)
    local w = math.min(box[3], left + width) - math.max(box[1], left)
    local h = math.min(box[4], bottom + height) - math.max(box[2], bottom)
    if w <= 0 or h <= 0 then
        return 0
    end
    return w * h
end

function menu.stripBottom(names, current)
    if not names then
        return current
    end
    local box = { math.huge, math.huge, -math.huge, -math.huge }
    for _, name in ipairs(names) do
        local frame = xiv.Layout.frames[name] or rawget(_G, name)
        addFrame(box, frame, 4)
    end
    local top = covered(box, view.stripBox(false))
    local bottom = covered(box, view.stripBox(true))
    if bottom < top then
        return true
    end
    if top < bottom then
        return false
    end
    return current
end

local function stripElements()
    local state = menu.state
    if state.place then
        return { state.place.prefix }
    end
    return schema.ELEMENTS[selectedEntry(menu.rows()).section]
end

local function dodge()
    view.stripSide(menu.stripBottom(stripElements(), view.stripBottom))
end

local function showStrip()
    view.showStrip(true, menu.stripBottom(stripElements(), false))
end

local function renderStrip()
    local state = menu.state
    local row = menu.rows()[state.selected]
    local entry = row.entry
    dodge()
    local item = itemFor(row, state.focus)
    item.picking = state.picker ~= nil
    local before = entry.key and state.before[entry.key]
    local was = ""
    if before ~= nil and before ~= item.value then
        was = tr("was %1", valueText(entry, before))
    end
    xiv.CrossbarView.setPreview(entry.previewBar)
    view.renderStrip({
        section = schema.TABS[state.tab].label .. "  /  " .. tr(entry.section or ""),
        short = tr(entry.section or ""),
        label = entry.label,
        item = item,
        was = was,
        focused = state.focus,
        hints = stripHints(entry),
    })
    if state.picker and view.stripBottom then
        view.renderPicker("strip", state.picker, view.STRIP_CONTROL_X, -12, view.STRIP_CONTROL_W, nil, true)
    elseif state.picker then
        view.renderPicker("strip", state.picker, view.STRIP_CONTROL_X, view.STRIP_HEIGHT + 12, view.STRIP_CONTROL_W)
    else
        view.renderPicker("strip", nil)
    end
end

local function homeHints(item)
    return {
        { keys = { "DIRPAD" }, label = tr("Select") },
        { keys = { "PAD1" }, label = item and item.settings and tr("Open") or tr("Use"), dim = item and not main.enabled(item) },
        { keys = { "PAD2" }, label = tr("Close") },
    }
end

function menu.homeItems(category)
    local items = {}
    for _, item in ipairs(main.CATEGORIES[category].items) do
        if main.available(item) then
            items[#items + 1] = item
        end
    end
    return items
end

local function homeItem()
    return menu.homeItems(menu.state.category)[menu.state.item]
end

local function rememberHome()
    local store = saved()
    local item = homeItem()
    local label = main.CATEGORIES[menu.state.category].label
    store.home.category = label
    store.home.items[label] = item and item.key or nil
end

local function selectCategory(category)
    local state = menu.state
    local items = menu.homeItems(category)
    local wanted = saved().home.items[main.CATEGORIES[category].label]
    state.category = category
    state.item = nil
    state.anchor = nil
    for index, item in ipairs(items) do
        if item.key == wanted then
            state.item = index
        end
    end
    if state.item then
        return
    end
    state.item = 1
    local home = main.CATEGORIES[category].home
    for index, item in ipairs(items) do
        if item.key == home then
            state.item = index
        end
    end
end

local function restoreHome()
    local wanted = saved().home.category
    local category = 1
    for index, entry in ipairs(main.CATEGORIES) do
        if entry.label == wanted then
            category = index
        end
    end
    selectCategory(category)
end

local function homeOnItem(item)
    for category, entry in ipairs(main.CATEGORIES) do
        for _, candidate in ipairs(entry.items) do
            if candidate == item then
                selectCategory(category)
                for index, shown in ipairs(menu.homeItems(category)) do
                    if shown == item then
                        menu.state.item = index
                    end
                end
                rememberHome()
                return
            end
        end
    end
end

local function secureKeyed()
    local state = menu.state
    if menu.secureItem == nil then
        return false
    end
    if state.mode == "home" then
        return true
    end
    return state.ask ~= nil and state.ask.logout and state.ask.focus == 1
end

local function cover(over)
    local doer = menu.doer
    doer:ClearAllPoints()
    if over then
        doer:SetAllPoints(over)
        doer:SetFrameStrata(over:GetFrameStrata())
        doer:SetFrameLevel(over:GetFrameLevel() + 1)
        return
    end
    doer:SetSize(1, 1)
    doer:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -20, 20)
end

local function bindSecure(item, over)
    local doer = menu.doer
    local target = nil
    if item and main.secure(item) and main.enabled(item) then
        target = item
    end
    if InCombatLockdown() then
        return
    end
    doer:SetAttribute("type1", nil)
    doer:SetAttribute("clickbutton", nil)
    doer:SetAttribute("macrotext", nil)
    doer:SetAttribute("item", nil)
    local armed = target ~= nil
    if target and target.macro then
        doer:SetAttribute("type1", "macro")
        doer:SetAttribute("macrotext", main.macroText(target))
    elseif target and target.item then
        doer:SetAttribute("type1", "item")
        doer:SetAttribute("item", "item:" .. target.item)
    elseif target and target.mouse then
        doer:SetAttribute("type1", "macro")
        doer:SetAttribute("macrotext", target.mouse)
    elseif target and not target.binding then
        doer:SetAttribute("type1", "click")
        doer:SetAttribute("clickbutton", main.clickTarget(target))
    else
        armed = false
    end
    cover(armed and over or nil)
    local changed = menu.secureItem ~= target
    menu.secureItem = target
    local keyed = secureKeyed()
    if changed or keyed ~= menu.keyed then
        menu.keyed = keyed
        menu.rebind()
    end
end

local function renderHome(jump)
    local state = menu.state
    local groups = {}
    for index, entry in ipairs(main.CATEGORIES) do
        groups[index] = { label = entry.label }
    end
    local items = {}
    for index, item in ipairs(menu.homeItems(state.category)) do
        items[index] = { label = item.menu or item.label, disabled = not main.enabled(item), mark = item.settings ~= nil }
    end
    local item = homeItem()
    view.renderHome({ groups = groups, group = state.category, items = items, item = state.item, anchor = state.anchor or state.item, help = item and item.help or "" }, jump)
    view.renderFooter(homeHints(item), {})
    bindSecure(item, view.homeItems[state.item])
end

local function windowHelp(entry)
    local state = menu.state
    if state.area == "column" then
        return schema.TABS[state.tab].help
    end
    if state.area == "footer" then
        return menu.BUTTON_HELP[state.button]
    end
    if state.picker and state.picker.choose then
        return state.picker.help
    end
    if state.moving then
        return tr("When several steps are ready, the highest one lights.")
    end
    return schema.text(entry)
end

local function renderWindow(jump)
    local state = menu.state
    local rows = menu.rows()
    local group = menu.groupIndex(tabKey())
    local page = state.area == "page"
    local changed = dirty()
    view.renderColumn(menu.GROUPS, group, state.area == "column", xiv.setting("settingsColumn"))
    view.renderTabs(menu.GROUPS[group].tabs, state.tab)
    if state.follow then
        keepVisible(rows)
    end

    local items = {}
    for index = state.first, lastVisible(rows) do
        local selected = page and index == state.selected
        local item = itemFor(rows[index], selected and not state.picker)
        if selected then
            item.selected = true
            item.picking = state.picker ~= nil
        end
        items[#items + 1] = item
    end
    view.renderRows(items, jump)
    view.renderScroll(state.first, #items, #rows)

    local entry = selectedEntry(rows)
    local detail = detailFor(entry)
    detail.text = view.renderHelp(windowHelp(entry)) or detail.text
    view.renderDetail(detail)
    view.renderFooter(windowHints(entry, changed))
    view.renderButtons(changed, state.area == "footer" and not state.ask and state.button or nil)
    view.renderAsk(state.ask)
    local logout = state.ask ~= nil and state.ask.logout
    bindSecure(logout and menu.LOGOUT or nil, logout and view.ask.buttons[1] or nil)
    if state.picker then
        local x, width = view.pickerPlace(entry, state.slot)
        view.renderPicker("list", state.picker, x, view.selectedTop + view.ROW / 2 + 30, width, view.LIST_BOTTOM)
    else
        view.renderPicker("list", nil)
    end
    if state.ask or state.picker then
        view.hideCursor()
    elseif page then
        view.pointRows()
    end
end

function menu.render(jump)
    local mode = menu.state.mode
    if mode == "try" then
        renderStrip()
    elseif mode == "home" then
        renderHome(jump)
    elseif mode == "window" then
        renderWindow(jump)
    end
end

local function bindKeys(full)
    local header = menu.header
    if not header or InCombatLockdown() then
        return
    end
    ClearOverrideBindings(header)
    local secure = secureKeyed() and menu.secureItem
    for _, nav in ipairs(menu.NAV) do
        if full or nav.strip then
            local name = menu.buttons[nav.action]:GetName()
            local command = nil
            if secure and nav.action == "activate" then
                name = menu.doer:GetName()
                command = secure.binding
            end
            for _, key in ipairs(nav.pad) do
                local variants = { key }
                if full or nav.always then
                    variants = xiv.Pad.allVariants(key)
                end
                for _, variant in ipairs(variants) do
                    if command then
                        SetOverrideBinding(header, true, variant, command)
                    else
                        SetOverrideBindingClick(header, true, variant, name, "LeftButton")
                    end
                end
            end
            for _, key in ipairs(nav.keys) do
                if command then
                    SetOverrideBinding(header, true, key, command)
                else
                    SetOverrideBindingClick(header, true, key, name, "LeftButton")
                end
            end
        end
    end
end

local function bindTry()
    local header = menu.header
    if not header or InCombatLockdown() then
        return
    end
    ClearOverrideBindings(header)
    local name = menu.buttons.try:GetName()
    for _, variant in ipairs(xiv.Pad.allVariants("PADBACK")) do
        SetOverrideBindingClick(header, true, variant, name, "LeftButton")
    end
end

function menu.rebind()
    local state = menu.state
    if not menu.header or InCombatLockdown() then
        return
    end
    if state.capture then
        ClearOverrideBindings(menu.header)
        return
    end
    if state.mode == "window" or state.mode == "home" or state.mode == "place" then
        bindKeys(true)
    elseif state.mode == "try" then
        if state.focus then
            bindKeys(false)
        else
            bindTry()
        end
    end
end

local function snapshot()
    local before = {}
    for _, entry in ipairs(schema.list) do
        if entry.key then
            before[entry.key] = schema.get(entry)
        end
    end
    menu.state.before = before
end

local function restore(entries, values)
    local any = false
    for _ = 1, menu.RESTORE_PASSES do
        local changed = false
        for _, entry in ipairs(entries) do
            if schema.put(entry, values[entry.key]) then
                changed = true
            end
        end
        if not changed then
            return any
        end
        any = true
    end
    return any
end

local function resetTab()
    local entries = {}
    local defaults = {}
    for _, row in ipairs(menu.rows()) do
        local entry = row.entry
        if entry and entry.key then
            entries[#entries + 1] = entry
            defaults[entry.key] = schema.default(entry)
        end
    end
    local reset = schema.TABS[menu.state.tab].reset
    local emptied = reset ~= nil and reset()
    if restore(entries, defaults) or emptied then
        xiv.Sounds.accept()
        return
    end
    blocked()
end

local function ask(question)
    menu.state.ask = question
    menu.state.hold = nil
    xiv.Sounds.ui("openWindow")
end

local function loginWaits(before)
    for _, entry in ipairs(schema.list) do
        if entry.login and schema.get(entry) ~= before[entry.key] then
            local note, changed = entry.login(entry)
            if note and changed then
                return note
            end
        end
    end
    return nil
end

local function askLogout(note, after)
    local question = { text = note .. " " .. menu.LOGOUT_ASK, focus = 2, logout = true, no = after }
    question.yes = function()
        menu.state.ask = question
        blocked()
        menu.render()
    end
    ask(question)
end

local function applyChanges()
    local state = menu.state
    if not dirty() then
        blocked()
        return
    end
    local before = state.before
    snapshot()
    if state.button == view.BUTTON_APPLY then
        state.button = view.BUTTON_CLOSE
    end
    local note = loginWaits(before)
    if note then
        askLogout(note, nil)
        return
    end
    xiv.Sounds.accept()
end

local function setTab(index)
    local state = menu.state
    remember()
    state.tab = index
    state.slot = 1
    state.picker = nil
    restoreRow()
end

local function stepTab(step)
    local tabs = menu.groupOf(tabKey()).tabs
    if #tabs < 2 then
        blocked()
        return false
    end
    local at = 1
    for position, tab in ipairs(tabs) do
        if tab.index == menu.state.tab then
            at = position
        end
    end
    setTab(tabs[(at - 1 + step) % #tabs + 1].index)
    xiv.Sounds.switch()
    return true
end

local function showGroup(group)
    local state = menu.state
    local page = menu.GROUPS[group]
    local wanted = saved().groups[page.label]
    state.tab = page.tabs[1].index
    for _, tab in ipairs(page.tabs) do
        if schema.TABS[tab.index].key == wanted then
            state.tab = tab.index
        end
    end
    state.slot = 1
    state.picker = nil
    restoreRow()
    if not page.ownEntry then
        saved().section = page.label
    end
end

local function moveGroup(step)
    local group = menu.groupIndex(tabKey()) + step
    if not menu.GROUPS[group] then
        blocked()
        return false
    end
    remember()
    showGroup(group)
    xiv.Sounds.cursor()
    return true
end

local function settingsGroup(item)
    local label = item.settings
    if label == true then
        label = saved().section
    end
    for index, group in ipairs(menu.GROUPS) do
        if group.label == label then
            return index
        end
    end
    return 1
end

local function openSettings(item)
    local state = menu.state
    state.opener = item
    if item.tab then
        saved().groups[item.settings] = item.tab
    end
    showGroup(settingsGroup(item))
    snapshot()
    state.session = true
    state.mode = "window"
    state.area = "column"
    state.ask = nil
    view.setScreen("page")
    view.fadeScreen()
    menu.rebind()
    xiv.Sounds.accept()
    menu.render(true)
end

local function goHome()
    local state = menu.state
    state.mode = "home"
    state.picker = nil
    state.hold = nil
    state.ask = nil
    homeOnItem(state.opener)
    view.setScreen("home")
    view.fadeScreen()
    menu.rebind()
    xiv.Sounds.back()
    menu.render(true)
end

local function leaveTo(target)
    menu.state.session = false
    if target == "home" and not menu.state.direct then
        remember()
        goHome()
        return
    end
    menu.close()
end

local function leaveWindow(target)
    if not dirty() then
        leaveTo(target)
        return
    end
    ask({
        text = menu.LEAVE_ASK,
        focus = 1,
        yes = function()
            local before = menu.state.before
            snapshot()
            local note = loginWaits(before)
            if note then
                askLogout(note, function()
                    leaveTo(target)
                end)
                menu.render()
                return
            end
            leaveTo(target)
        end,
        no = function()
            restore(schema.list, menu.state.before)
            leaveTo(target)
        end,
    })
    menu.render()
end

local function useItem(item)
    if not item then
        return
    end
    if item.settings then
        openSettings(item)
        return
    end
    if not main.enabled(item) or main.secure(item) then
        blocked()
        return
    end
    menu.close()
    item.run()
end

local function homeMove(step)
    local state = menu.state
    local count = #menu.homeItems(state.category)
    if count < 2 then
        blocked()
        return
    end
    state.item = (state.item - 1 + step) % count + 1
    xiv.Sounds.cursor()
end

local function homeCategory(step)
    local state = menu.state
    selectCategory((state.category - 1 + step) % #main.CATEGORIES + 1)
    xiv.Sounds.cursor()
end

local function move(step)
    local state = menu.state
    local rows = menu.rows()
    local index = nextEntry(rows, state.selected, step)
    if not index then
        return false
    end
    if rows[index].entry.kind ~= "step" or rows[state.selected].entry.kind ~= "step" then
        state.slot = 1
    end
    state.selected = index
    keepVisible(rows)
    xiv.Sounds.cursor()
    return true
end

local function section(step)
    local state = menu.state
    local rows = menu.rows()
    local headers = {}
    for i, item in ipairs(rows) do
        if item.section then
            headers[#headers + 1] = i
        end
    end
    local current = 1
    for i, at in ipairs(headers) do
        if at < state.selected then
            current = i
        end
    end
    local target = headers[current + step]
    if not target then
        blocked()
        return false
    end
    local entry = nextEntry(rows, target, 1)
    if entry then
        state.selected = entry
        state.slot = 1
        state.first = target
        keepVisible(rows)
        xiv.Sounds.cursor()
        return true
    end
    blocked()
    return false
end

local function firstShown(items, index)
    return math.max(1, math.min(index - math.floor(view.PICK_VISIBLE / 2), #items - view.PICK_VISIBLE + 1))
end

local function openMenu(entry, spec, back)
    local state = menu.state
    local index = 1
    local grouped = false
    for i, item in ipairs(spec.items) do
        if item.current then
            index = i
        end
        grouped = grouped or item.group ~= spec.items[1].group
    end
    state.picker = { entry = entry, items = spec.items, index = index, first = firstShown(spec.items, index), grouped = grouped,
        title = spec.title, text = spec.text, help = spec.help, choose = spec.choose, back = back }
    state.hold = nil
end

local function openPicker(entry)
    local state = menu.state
    local list = schema.values(entry)
    local value = schema.get(entry)
    local items = {}
    local index = 1
    local grouped = false
    for i, item in ipairs(list) do
        items[i] = { label = item.label, value = item.value, current = item.value == value, swatch = item.swatch,
            icon = item.icon, group = item.group }
        if item.value == value then
            index = i
        end
        grouped = grouped or item.group ~= nil
    end
    state.picker = { entry = entry, items = items, index = index, first = firstShown(items, index), grouped = grouped }
    state.hold = nil
end

local function pickerMove(step)
    local picker = menu.state.picker
    local index = picker.index + step
    if index < 1 or index > #picker.items then
        blocked()
        return false
    end
    picker.index = index
    if index < picker.first then
        picker.first = index
    elseif index > picker.first + view.PICK_VISIBLE - 1 then
        picker.first = index - view.PICK_VISIBLE + 1
    end
    if picker.entry.preview then
        pcall(picker.entry.preview, picker.items[index].value)
    else
        xiv.Sounds.cursor()
    end
    return true
end

local function groupStart(items, index)
    local group = items[index].group
    while index > 1 and items[index - 1].group == group do
        index = index - 1
    end
    return index
end

local function pickerJump(step)
    local picker = menu.state.picker
    local items = picker.items
    local index = groupStart(items, picker.index)
    if step < 0 and index == picker.index then
        if index == 1 then
            blocked()
            return false
        end
        index = groupStart(items, index - 1)
    elseif step > 0 then
        local group = items[index].group
        repeat
            index = index + 1
        until index > #items or items[index].group ~= group
        if index > #items then
            blocked()
            return false
        end
    end
    pickerMove(index - picker.index)
    picker.first = math.max(1, math.min(index, #items - view.PICK_VISIBLE + 1))
    return true
end

local function pickerChoose()
    local state = menu.state
    local picker = state.picker
    local item = picker.items[picker.index]
    state.picker = nil
    if picker.choose then
        local further = picker.choose(item.value)
        if further then
            openMenu(picker.entry, further, picker)
        end
        return
    end
    if item then
        schema.set(picker.entry, item.value)
    end
end

local function moveSlot(slot)
    if slot == menu.state.slot then
        blocked()
        return false
    end
    menu.state.slot = slot
    xiv.Sounds.cursor()
    return true
end

local function change(entry, step)
    if entry.kind == "chord" then
        return moveSlot(step < 0 and 1 or xiv.Controls.CELLS)
    end
    if entry.kind == "sets" then
        return moveSlot(math.max(1, math.min(menu.SETS, menu.state.slot + step)))
    end
    if entry.kind == "step" then
        return moveSlot(math.max(1, math.min(menu.STEP_SLOTS, menu.state.slot + step)))
    end
    if not stepped(entry) then
        blocked()
        return false
    end
    if not schema.step(entry, step) then
        blocked()
        return false
    end
    if not entry.preview then
        xiv.Sounds.cursor()
    end
    return true
end

local function reset(entry)
    if entry.kind == "chord" then
        if not canReset(entry) then
            blocked()
            return
        end
        xiv.Controls.assign(entry.chord, menu.state.slot, "")
        schema.apply(entry)
        xiv.Sounds.back()
        return
    end
    if entry.kind == "step" then
        if not canReset(entry) then
            blocked()
            return
        end
        entry.clear(menu.state.slot)
        xiv.Sounds.back()
        return
    end
    if schema.put(entry, schema.default(entry)) then
        xiv.Sounds.accept()
        return
    end
    blocked()
end

local function startCapture(entry)
    local state = menu.state
    if InCombatLockdown() then
        blocked()
        return
    end
    state.capture = { entry = entry, slot = state.slot, started = GetTime(), shown = menu.CAPTURE_TIME, down = {} }
    state.hold = nil
    ClearOverrideBindings(menu.header)
    menu.catcher:Show()
    xiv.Sounds.accept()
end

local function stopCapture()
    local state = menu.state
    if not state.capture then
        return
    end
    state.capture = nil
    menu.catcher:Hide()
    menu.rebind()
end

local function finishCapture(capture, chord)
    local action = xiv.Actions.get(capture.entry.chord)
    if not chord or not xiv.Controls.supported(action, chord) then
        blocked()
        menu.render()
        return
    end
    stopCapture()
    xiv.Controls.assign(action.key, capture.slot, chord)
    schema.apply(capture.entry)
    xiv.Sounds.accept()
    menu.render()
end

local function keyCaptured(key)
    local capture = menu.state.capture
    if not capture then
        return
    end
    if key == "ESCAPE" then
        stopCapture()
        xiv.Sounds.back()
        menu.render()
        return
    end
    if xiv.Pad.MODIFIER_KEYS[key] then
        return
    end
    finishCapture(capture, xiv.Pad.chord(key))
end

local function buttonDown(key)
    local capture = menu.state.capture
    if capture and not xiv.Pad.MOVE_KEYS[key] then
        capture.down[key] = true
    end
end

local function buttonUp(key)
    local capture = menu.state.capture
    if not capture or not capture.down[key] then
        return
    end
    local chord = xiv.Controls.capture(xiv.Actions.get(capture.entry.chord), capture.down, key)
    capture.down = {}
    finishCapture(capture, chord)
end

local function play(entry, value)
    if not entry.preview then
        blocked()
        return
    end
    pcall(entry.preview, value)
end

local function runSettled(entry)
    local was = {}
    for _, item in ipairs(schema.list) do
        if item.key then
            was[item.key] = schema.get(item)
        end
    end
    pcall(entry.run)

    local before = menu.state.before
    for _, item in ipairs(schema.list) do
        if item.key and schema.get(item) ~= was[item.key] then
            before[item.key] = schema.get(item)
        end
    end
    for _, key in ipairs(entry.settles) do
        before[key] = schema.get(schema.byKey[key])
    end
end

local function confirmAction(entry)
    ask({
        text = entry.ask,
        focus = 2,
        yes = function()
            if entry.settles then
                runSettled(entry)
            else
                menu.state.session = false
                pcall(entry.run)
            end
            menu.render()
        end,
    })
end

local function activate(entry)
    if entry.kind == "toggle" then
        schema.set(entry, not schema.get(entry))
        xiv.Sounds.accept()
    elseif entry.menu then
        openMenu(entry, entry.menu(menu.state.slot))
        xiv.Sounds.accept()
    elseif entry.kind == "action" and entry.ask and menu.state.mode == "window" then
        confirmAction(entry)
    elseif entry.kind == "action" and entry.ask then
        blocked()
    elseif entry.kind == "action" then
        pcall(entry.run)
        xiv.Sounds.accept()
    elseif entry.kind == "chord" then
        startCapture(entry)
    elseif entry.kind == "sets" then
        schema.set(entry, flipSet(schema.get(entry), menu.state.slot))
        xiv.Sounds.accept()
    elseif entry.kind == "choice" then
        if isList(entry) then
            openPicker(entry)
        else
            schema.step(entry, 1)
        end
        xiv.Sounds.accept()
    end
end

local function answer(choice)
    local state = menu.state
    local question = state.ask
    state.ask = nil
    if choice == 1 then
        question.yes()
        return
    end
    if question.no then
        question.no()
        return
    end
    xiv.Sounds.back()
    menu.render()
end

local function askPress(action)
    local state = menu.state
    local question = state.ask
    if action == "left" or action == "right" then
        local focus = action == "left" and 1 or 2
        if focus == question.focus then
            blocked()
        else
            question.focus = focus
            xiv.Sounds.cursor()
        end
    elseif action == "activate" then
        answer(question.focus)
        return
    elseif action == "back" or action == "close" then
        state.ask = nil
        xiv.Sounds.back()
    end
    menu.render()
end

local function pickerPress(action)
    local state = menu.state
    if action == "up" then
        pickerMove(-1)
    elseif action == "down" then
        pickerMove(1)
    elseif (action == "left" or action == "right") and state.picker.grouped then
        pickerJump(action == "left" and -1 or 1)
    elseif action == "activate" then
        pickerChoose()
        xiv.Sounds.accept()
    elseif action == "back" then
        state.picker = state.picker.back
        xiv.Sounds.back()
    elseif action == "play" then
        play(state.picker.entry, state.picker.items[state.picker.index].value)
    elseif action == "close" then
        state.picker = nil
        menu.leave()
        return
    end
    menu.render()
end

local function toFooter()
    local state = menu.state
    state.area = "footer"
    state.button = dirty() and view.BUTTON_APPLY or view.BUTTON_CLOSE
    xiv.Sounds.cursor()
end

local function moveDown(repeated)
    if move(1) then
        return
    end
    if repeated then
        blocked()
        return
    end
    toFooter()
end

local function moveButton(step)
    local state = menu.state
    local button = state.button + step
    if button == view.BUTTON_APPLY and not dirty() then
        button = button + step
    end
    if not view.BUTTONS[button] then
        blocked()
        return
    end
    state.button = button
    xiv.Sounds.cursor()
end

local function pressButton(button)
    if button == view.BUTTON_CLOSE then
        leaveWindow("home")
        return
    end
    if button == view.BUTTON_DEFAULT then
        resetTab()
    else
        applyChanges()
    end
    menu.render()
end

local function columnPress(action)
    local state = menu.state
    local jump = false
    if action == "up" then
        jump = moveGroup(-1)
    elseif action == "down" then
        jump = moveGroup(1)
    elseif action == "right" then
        state.area = "page"
        xiv.Sounds.cursor()
    elseif action == "activate" then
        state.area = "page"
        xiv.Sounds.accept()
    elseif action == "left" then
        blocked()
    elseif action == "back" then
        leaveWindow("home")
        return
    elseif action == "close" then
        leaveWindow("closed")
        return
    elseif action == "apply" then
        applyChanges()
    elseif action == "prevTab" then
        jump = stepTab(-1)
    elseif action == "nextTab" then
        jump = stepTab(1)
    end
    menu.render(jump)
end

function menu.startMove(part, index, was, back)
    menu.state.moving = { part = part, index = index, was = was, back = back }
    menu.state.slot = 1
end

local function stopMove(keep)
    local moving = menu.state.moving
    menu.state.moving = nil
    if keep then
        xiv.Sounds.accept()
        return
    end
    schema.put(schema.byKey.comboBook, moving.was)
    menu.select(moving.back)
    xiv.Sounds.back()
end

local function movePress(action)
    local moving = menu.state.moving
    if action == "up" or action == "down" then
        local part, index = xiv.ComboEditor.shift(moving.part, moving.index, action == "up" and -1 or 1)
        if part then
            moving.part, moving.index = part, index
            xiv.Sounds.cursor()
        else
            blocked()
        end
    elseif action == "activate" then
        stopMove(true)
    elseif action == "back" then
        stopMove(false)
    elseif action == "close" then
        stopMove(false)
        leaveWindow("closed")
        return
    else
        blocked()
    end
    menu.render()
end

local function pagePress(action, repeated)
    local state = menu.state
    local entry = selectedEntry(menu.rows())
    local jump = false
    if action == "up" then
        if not move(-1) then
            blocked()
        end
    elseif action == "down" then
        moveDown(repeated)
    elseif action == "left" and (entry.kind == "step" and state.slot == 1 or not stepped(entry) and not hasSlots(entry)) then
        state.area = "column"
        xiv.Sounds.back()
    elseif action == "left" then
        change(entry, -1)
    elseif action == "right" then
        change(entry, 1)
    elseif action == "activate" then
        activate(entry)
    elseif action == "back" then
        state.area = "column"
        xiv.Sounds.back()
    elseif action == "close" then
        leaveWindow("closed")
        return
    elseif action == "reset" then
        reset(entry)
    elseif action == "apply" then
        applyChanges()
    elseif action == "play" then
        play(entry, schema.get(entry))
    elseif action == "prevTab" then
        jump = stepTab(-1)
    elseif action == "nextTab" then
        jump = stepTab(1)
    elseif action == "prevSection" then
        section(-1)
    elseif action == "nextSection" then
        section(1)
    end
    menu.render(jump)
end

local function footerPress(action)
    local state = menu.state
    local jump = false
    if action == "left" then
        moveButton(-1)
    elseif action == "right" then
        moveButton(1)
    elseif action == "up" then
        state.area = "page"
        xiv.Sounds.cursor()
    elseif action == "down" then
        blocked()
    elseif action == "activate" then
        pressButton(state.button)
        return
    elseif action == "back" then
        state.area = "column"
        xiv.Sounds.back()
    elseif action == "close" then
        leaveWindow("closed")
        return
    elseif action == "apply" then
        applyChanges()
    elseif action == "prevTab" then
        jump = stepTab(-1)
    elseif action == "nextTab" then
        jump = stepTab(1)
    end
    menu.render(jump)
end

local function windowPress(action, repeated)
    local state = menu.state
    if state.ask then
        askPress(action)
    elseif state.moving then
        movePress(action)
    elseif state.area == "column" then
        columnPress(action)
    elseif state.area == "footer" then
        footerPress(action)
    else
        pagePress(action, repeated)
    end
end

local function unfocusStrip()
    local state = menu.state
    state.focus = false
    state.picker = nil
    state.hold = nil
    bindTry()
    xiv.Sounds.back()
    renderStrip()
end

local function focusStrip()
    local state = menu.state
    state.tryDown = nil
    state.tryFromList = false
    state.focus = true
    bindKeys(false)
    xiv.Sounds.accept()
    renderStrip()
end

local function stripPress(action)
    local entry = selectedEntry(menu.rows())
    if action == "up" then
        if not move(-1) then
            blocked()
        end
    elseif action == "down" then
        if not move(1) then
            blocked()
        end
    elseif action == "left" then
        change(entry, -1)
    elseif action == "right" then
        change(entry, 1)
    elseif action == "activate" then
        activate(entry)
    elseif action == "back" then
        unfocusStrip()
        return
    elseif action == "reset" then
        reset(entry)
    elseif action == "apply" then
        applyChanges()
    elseif action == "play" then
        play(entry, schema.get(entry))
    elseif action == "close" then
        menu.leave()
        return
    end
    renderStrip()
end

local function placeEntry(axis)
    return schema.byKey[menu.state.place.prefix .. axis]
end

local function renderPlace()
    local state = menu.state
    local at, x, y = placeEntry("At"), placeEntry("X"), placeEntry("Y")
    dodge()
    view.renderStrip({
        section = schema.TABS[state.tab].label .. "  /  " .. xiv.sense(x.section, "section"),
        short = xiv.sense(x.section, "section"),
        label = tr("Move %1", state.place.name),
        was = valueText(at, schema.get(at)) .. ", " .. valueText(x, schema.get(x)) .. ", "
            .. valueText(y, schema.get(y)),
        hints = {
            { keys = { "DIRPADHORIZONTAL", "DIRPADVERTICAL" }, label = xiv.sense("Move", "cursor") },
            { keys = { "PAD1" }, label = tr("Keep") },
            { keys = { "PAD2" }, label = tr("Put back") },
            { keys = { "PAD3" }, label = xiv.sense("Default", "button") },
        },
    })
end

local function keepShowing()
    local x = placeEntry("X")
    schema.apply(x, schema.get(x))
end

function menu.place(prefix, name, preview)
    local state = menu.state
    if state.mode ~= "window" or InCombatLockdown() then
        blocked()
        return
    end
    remember()
    state.mode = "place"
    state.hold = nil
    state.place = { prefix = prefix, name = name, at = xiv.setting(prefix .. "At"), x = xiv.setting(prefix .. "X"),
        y = xiv.setting(prefix .. "Y") }
    xiv.CrossbarView.setPreview(preview)
    keepShowing()
    state.place.ticker = C_Timer.NewTicker(menu.PLACE_TICK, keepShowing)
    view.showCanvas(false)
    showStrip()
    view.showMover(xiv.Layout.frames[prefix])
    renderPlace()
    bindKeys(true)
end

local function stopPlacing()
    local state = menu.state
    state.place.ticker:Cancel()
    state.place = nil
    view.showMover(nil)
    xiv.CrossbarView.setPreview(false)
end

local function endPlace()
    local state = menu.state
    stopPlacing()
    state.mode = "window"
    state.hold = nil
    view.showStrip(false)
    view.showCanvas(true)
    bindKeys(true)
    menu.render(true)
end

local function placeAt(at, x, y)
    schema.put(placeEntry("At"), at)
    schema.put(placeEntry("X"), x)
    schema.put(placeEntry("Y"), y)
end

local function placePress(action)
    local place = menu.state.place
    if action == "left" or action == "right" then
        schema.step(placeEntry("X"), action == "right" and 1 or -1)
        xiv.Sounds.cursor()
    elseif action == "up" or action == "down" then
        schema.step(placeEntry("Y"), action == "up" and 1 or -1)
        xiv.Sounds.cursor()
    elseif action == "activate" then
        xiv.Sounds.accept()
        endPlace()
        return
    elseif action == "back" then
        placeAt(place.at, place.x, place.y)
        xiv.Sounds.back()
        endPlace()
        return
    elseif action == "reset" then
        local prefix = place.prefix
        placeAt(xiv.DEFAULTS[prefix .. "At"], schema.default(placeEntry("X")), schema.default(placeEntry("Y")))
        xiv.Sounds.accept()
    elseif action == "close" then
        menu.leave()
        return
    end
    renderPlace()
end

function menu.placeDrag(down)
    local state = menu.state
    if state.mode ~= "place" then
        return
    end
    local place = state.place
    if down then
        local scale = UIParent:GetEffectiveScale()
        local cx, cy = GetCursorPosition()
        place.drag = { cx = cx / scale, cy = cy / scale, x = schema.get(placeEntry("X")),
            y = schema.get(placeEntry("Y")) }
        return
    end
    place.drag = nil
    schema.set(placeEntry("At"), xiv.Layout.nearest(xiv.Layout.frames[place.prefix]))
    renderPlace()
end

function menu.placeDragged()
    local place = menu.state.place
    if not place or not place.drag then
        return
    end
    local drag = place.drag
    local scale = UIParent:GetEffectiveScale()
    local cx, cy = GetCursorPosition()
    schema.set(placeEntry("X"), drag.x + cx / scale - drag.cx)
    schema.set(placeEntry("Y"), drag.y + cy / scale - drag.cy)
    renderPlace()
end

local function homePress(action)
    menu.state.anchor = nil
    if action == "up" then
        homeMove(-1)
    elseif action == "down" then
        homeMove(1)
    elseif action == "left" or action == "prevTab" then
        homeCategory(-1)
    elseif action == "right" or action == "nextTab" then
        homeCategory(1)
    elseif action == "activate" then
        useItem(homeItem())
        return
    elseif action == "back" or action == "close" then
        menu.close()
        return
    end
    rememberHome()
    menu.render()
end

function menu.press(action, repeated)
    local state = menu.state
    if state.mode == "closed" or state.capture then
        return
    end
    if state.mode == "home" then
        homePress(action)
        return
    end
    if state.mode == "place" then
        placePress(action)
        return
    end
    if state.picker then
        pickerPress(action)
        return
    end
    if state.mode == "try" then
        if state.focus then
            stripPress(action)
        end
        return
    end
    windowPress(action, repeated)
end

function menu.tryIt()
    local state = menu.state
    if state.mode ~= "window" or state.area ~= "page" or state.ask or InCombatLockdown() then
        return
    end
    if schema.TABS[state.tab].listed then
        blocked()
        return
    end
    remember()
    state.mode = "try"
    state.focus = false
    state.tryDown = GetTime()
    state.tryFromList = true
    state.picker = nil
    state.hold = nil
    view.showCanvas(false)
    showStrip()
    renderStrip()
    bindTry()
end

local function backFromTry()
    local state = menu.state
    if state.capture then
        state.capture = nil
        menu.catcher:Hide()
    end
    state.mode = "window"
    state.focus = false
    state.tryDown = nil
    state.picker = nil
    state.hold = nil
    xiv.CrossbarView.setPreview(false)
    view.showStrip(false)
    view.showCanvas(true)
    bindKeys(true)
    menu.render(true)
end

function menu.tryPress(down)
    local state = menu.state
    if state.capture then
        return
    end
    if state.mode == "window" then
        if down and not state.picker then
            menu.tryIt()
        end
        return
    end
    if state.mode ~= "try" then
        return
    end
    if state.focus then
        if down then
            backFromTry()
        end
        return
    end
    if down then
        state.tryDown = GetTime()
        state.tryFromList = false
        return
    end
    if not state.tryDown then
        return
    end
    state.tryDown = nil
    if state.tryFromList then
        state.tryFromList = false
        return
    end
    backFromTry()
end

local function onUpdate()
    local state = menu.state
    local now = GetTime()
    view.update()
    if state.capture then
        local left = captureLeft()
        if menu.CAPTURE_TIME - (now - state.capture.started) <= 0 then
            stopCapture()
            xiv.Sounds.back()
            menu.render()
        elseif left ~= state.capture.shown then
            state.capture.shown = left
            menu.render()
        end
        return
    end
    if state.mode == "try" and not state.focus then
        if state.tryDown and now - state.tryDown >= menu.HOLD then
            focusStrip()
        end
        return
    end
    local hold = state.hold
    if not hold or now < hold.next then
        return
    end
    local rate = menu.REPEAT_RATE
    if now - hold.started >= menu.FAST_AFTER and (hold.action == "left" or hold.action == "right") then
        rate = menu.FAST_RATE
    end
    hold.next = now + rate
    menu.press(hold.action, true)
end

local function onKey(nav, down)
    local state = menu.state
    if down then
        state.follow = true
    end
    if nav.action == "try" then
        menu.tryPress(down)
        return
    end
    if not down then
        if state.hold and state.hold.action == nav.action then
            state.hold = nil
        end
        return
    end
    if nav.action == "none" then
        return
    end
    if nav.repeats then
        local now = GetTime()
        state.hold = { action = nav.action, started = now, next = now + menu.REPEAT_DELAY }
    end
    menu.press(nav.action)
end

local function slide(index, fraction)
    local state = menu.state
    local entry = menu.rows()[index].entry
    local low, high = schema.limits(entry)

    local moved = index ~= state.selected or state.area ~= "page"
    state.selected = index
    state.area = "page"
    state.follow = false

    if schema.set(entry, low + fraction * (high - low)) or moved then
        xiv.Sounds.cursor()
        menu.render()
    end
end

local function scroll(step)
    local state = menu.state
    local rows = menu.rows()
    if step < 0 and state.first == 1 or step > 0 and lastVisible(rows) == #rows then
        return
    end

    state.first = state.first + step
    state.follow = false
    menu.render(true)
end

local function onView(action, value, amount)
    local state = menu.state
    if state.capture then
        return
    end
    if state.picker then
        local picker = state.picker
        if action == "pickHover" then
            local index = picker.first + value - 1
            if index ~= picker.index and picker.items[index] then
                pickerMove(index - picker.index)
                menu.render()
            end
        elseif action == "pickClick" then
            local index = picker.first + value - 1
            if picker.items[index] then
                picker.index = index
                pickerChoose()
                xiv.Sounds.accept()
                menu.render()
            end
        elseif action == "back" then
            menu.press("back")
        elseif action == "wheel" then
            menu.press(value > 0 and "up" or "down", true)
        end
        return
    end
    if state.mode == "home" then
        if action == "group" then
            if value ~= state.category then
                selectCategory(value)
                xiv.Sounds.cursor()
                rememberHome()
                menu.render()
            end
        elseif action == "homeHover" or action == "homeClick" then
            if value == state.item and action == "homeClick" then
                useItem(homeItem())
            elseif value ~= state.item then
                state.anchor = state.anchor or state.item
                state.item = value
                xiv.Sounds.cursor()
                rememberHome()
                menu.render()
            end
        elseif action == "wheel" then
            menu.press(value > 0 and "up" or "down")
        elseif action == "back" then
            menu.press("back")
        end
        return
    end
    if state.mode ~= "window" then
        return
    end
    if state.ask then
        if action == "askHover" and value ~= state.ask.focus then
            state.ask.focus = value
            xiv.Sounds.cursor()
            menu.render()
        elseif action == "ask" then
            answer(value)
        elseif action == "back" then
            menu.press("back")
        end
        return
    end
    if state.moving then
        if action == "click" or action == "back" then
            stopMove(action == "click")
            menu.render()
        elseif action == "wheel" then
            menu.press(value > 0 and "up" or "down", true)
        end
        return
    end
    if action == "hover" or action == "click" then
        local index = state.first + value - 1
        local entry = menu.rows()[index].entry
        if not entry then
            return
        end

        local on = index == state.selected and state.area == "page"
        local slot = entry.kind == "step" and (amount or 1) or on and state.slot or 1
        local same = on and slot == state.slot
        if action == "hover" and (same or state.area ~= "page") then
            return
        end

        if not same then
            state.slot = slot
            xiv.Sounds.cursor()
        end
        state.selected = index
        state.area = "page"
        state.follow = false
        if action == "click" and same then
            activate(entry)
        end
        menu.render()
    elseif action == "step" then
        change(menu.rows()[state.first + value - 1].entry, amount)
        menu.render()
    elseif action == "slide" then
        slide(state.first + value - 1, amount)
    elseif action == "tab" then
        setTab(value)
        xiv.Sounds.switch()
        menu.render(true)
    elseif action == "tile" then
        if value ~= menu.groupIndex(tabKey()) then
            remember()
            showGroup(value)
            xiv.Sounds.cursor()
        end
        state.area = "column"
        menu.render(true)
    elseif action == "buttonHover" then
        if state.area == "footer" and value ~= state.button and (value ~= view.BUTTON_APPLY or dirty()) then
            state.button = value
            xiv.Sounds.cursor()
            menu.render()
        end
    elseif action == "button" then
        if value == view.BUTTON_APPLY and not dirty() then
            blocked()
            return
        end
        state.area = "footer"
        state.button = value
        pressButton(value)
    elseif action == "closeWindow" then
        leaveWindow("home")
    elseif action == "wheel" and amount then
        if state.area == "column" then
            menu.press(value > 0 and "up" or "down", true)
        end
    elseif action == "wheel" then
        scroll(value > 0 and -1 or 1)
    elseif action == "back" then
        menu.press("back")
    end
end

local function onHidden()
    local state = menu.state
    xiv.CrossbarView.setPreview(false)
    menu.driver:Hide()
    view.anims = {}
    menu.catcher:Hide()
    if not InCombatLockdown() then
        ClearOverrideBindings(menu.header)
        menu.header:Hide()
    end
    if state.mode == "closed" then
        return
    end
    if state.mode == "place" then
        stopPlacing()
    end
    if state.mode ~= "home" then
        remember()
    end
    state.mode = "closed"
    state.picker = nil
    state.capture = nil
    state.moving = nil
    state.hold = nil
    state.tryDown = nil
    state.focus = false
    state.ask = nil
end

local function closeWith(item)
    hooksecurefunc(item.closes, function()
        if menu.isOpen() and menu.secureItem == item then
            menu.close()
        end
    end)
end

function menu.build()
    if menu.header then
        return true
    end
    if InCombatLockdown() then
        return false
    end
    local header = CreateFrame("Frame", "XIVForeverMenu", UIParent, "SecureHandlerStateTemplate")
    header:SetAllPoints(UIParent)
    header:SetFrameStrata("FULLSCREEN_DIALOG")
    header:SetAttribute("_onstate-combat", [[
        if newstate == 1 and self:IsShown() then
            self:ClearBindings()
            self:Hide()
        end
    ]])
    RegisterStateDriver(header, "combat", "[combat] 1; 0")
    header:Hide()
    header:HookScript("OnHide", onHidden)
    menu.header = header
    xiv.DutyNav.watchMenu(header)
    for _, nav in ipairs(menu.NAV) do
        local button = CreateFrame("Button", "XIVForeverMenuKey_" .. nav.action, header)
        button:SetSize(1, 1)
        button:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -20, 20)
        button:RegisterForClicks("AnyDown", "AnyUp")
        button:SetScript("OnClick", function(_, _, down)
            onKey(nav, down and true or false)
        end)
        menu.buttons[nav.action] = button
    end
    local doer = CreateFrame("Button", "XIVForeverMenuDo", header, "SecureActionButtonTemplate")
    doer:SetSize(1, 1)
    doer:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -20, 20)
    doer:RegisterForClicks("AnyDown", "AnyUp")
    doer:SetAttribute("useOnKeyDown", true)
    doer:SetScript("PreClick", function(self, _, down)
        local item = menu.secureItem
        if down and item and type(item.macro) == "function" and not InCombatLockdown() then
            self:SetAttribute("macrotext", main.macroText(item))
        end
    end)
    doer:SetScript("PostClick", function(_, mouse, down)
        if mouse == "RightButton" then
            if not down then
                onView("back")
            end
            return
        end
        if down then
            menu.close()
        end
    end)
    doer:SetScript("OnEnter", function()
        if view.pointerMoved() then
            onView("askHover", 1)
        end
    end)
    menu.doer = doer
    for _, category in ipairs(main.CATEGORIES) do
        for _, item in ipairs(category.items) do
            if item.closes and item.addon then
                EventUtil.ContinueOnAddOnLoaded(item.addon, function()
                    closeWith(item)
                end)
            elseif item.closes then
                closeWith(item)
            end
        end
    end
    local catcher = CreateFrame("Frame", "XIVForeverMenuCatcher", header)
    catcher:SetSize(1, 1)
    catcher:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -20, 20)
    catcher:EnableKeyboard(true)
    catcher:SetPropagateKeyboardInput(false)
    catcher:EnableGamePadButton(true)
    catcher:SetScript("OnKeyDown", function(_, key)
        keyCaptured(key)
    end)
    catcher:SetScript("OnGamePadButtonDown", function(_, key)
        buttonDown(key)
    end)
    catcher:SetScript("OnGamePadButtonUp", function(_, key)
        buttonUp(key)
    end)
    catcher:Hide()
    menu.catcher = catcher
    menu.driver = CreateFrame("Frame", nil, header)
    menu.driver:SetScript("OnUpdate", onUpdate)
    menu.driver:Hide()
    view.build(header)
    view.onAction(onView)
    return true
end

function menu.isOpen()
    return menu.state.mode ~= "closed"
end

function menu.open()
    if InCombatLockdown() then
        xiv.Log.add("menu", "blocked in a fight")
        say(tr("opens after combat."))
        return false
    end
    if menu.isOpen() then
        if menu.header:IsShown() then
            return true
        end
        xiv.Log.add("menu", "stuck " .. menu.state.mode)
        onHidden()
    end
    if not UIParent:IsVisible() then
        xiv.Log.add("menu", "the interface is hidden")
        return false
    end
    if not menu.build() then
        xiv.Log.add("menu", "not built")
        return false
    end
    xiv.Log.add("menu", "open")
    xiv.DutyNav.leave()
    local state = menu.state
    menu.secureItem = nil
    menu.keyed = false
    state.direct = false
    state.picker = nil
    state.capture = nil
    state.hold = nil
    state.tryDown = nil
    state.focus = false
    state.ask = nil
    state.follow = true
    view.resetPointer()
    view.setStyle(xiv.Pad.style())
    view.fit()
    view.showStrip(false)
    if state.session and dirty() then
        state.mode = "window"
        view.setScreen("page")
    else
        state.session = false
        state.mode = "home"
        restoreHome()
        view.setScreen("home")
    end
    menu.header:Show()
    menu.driver:Show()
    view.showCanvas(true)
    bindKeys(true)
    menu.render(true)
    xiv.Sounds.ui("openWindow")
    return true
end

function menu.close()
    local state = menu.state
    if state.mode == "closed" then
        return
    end
    if menu.header and not InCombatLockdown() then
        ClearOverrideBindings(menu.header)
    end
    if state.capture then
        state.capture = nil
        menu.catcher:Hide()
    end
    if state.mode == "place" then
        stopPlacing()
    end
    if state.mode ~= "home" then
        remember()
    end
    state.mode = "closed"
    state.picker = nil
    state.moving = nil
    state.hold = nil
    state.tryDown = nil
    state.focus = false
    state.ask = nil
    xiv.CrossbarView.setPreview(false)
    xiv.Sounds.ui("closeWindow")
    if not menu.header or InCombatLockdown() then
        return
    end
    view.fadeOut(function()
        if menu.state.mode == "closed" and not InCombatLockdown() then
            menu.header:Hide()
        end
    end)
end

function menu.leave()
    local state = menu.state
    if state.mode == "try" then
        backFromTry()
    elseif state.mode == "place" then
        endPlace()
    end
    if state.mode == "window" then
        leaveWindow("closed")
        return
    end
    menu.close()
end

function menu.toggle()
    if menu.isOpen() then
        menu.leave()
    else
        menu.open()
    end
end

function menu.openTo(item)
    if menu.isOpen() and menu.state.mode == "window" then
        return
    end
    if menu.isOpen() or menu.open() then
        openSettings(item)
    end
end

function menu.openTab(key)
    menu.openTo({ key = "settings", settings = menu.groupOf(key).label, tab = key })
    menu.state.direct = true
end

function menu.openKeys()
    local keys = {}
    for _, binding in ipairs(xiv.Controls.cells("mainMenu")) do
        if binding ~= "" then
            local mods, base = xiv.Pad.split(binding)
            if #mods == 0 and xiv.Pad.isPadKey(base) then
                for _, key in ipairs(xiv.Pad.allVariants(base)) do
                    keys[key] = "XIVForeverMenuOpen"
                end
            else
                keys[binding] = "XIVForeverMenuOpen"
            end
        end
    end
    return keys
end

function menu.claimOpen()
    if not xiv.Binds then
        return
    end
    local keys = menu.openKeys()
    if xiv.setting("mainMenu") ~= "ffxiv" or next(keys) == nil then
        xiv.Binds.release("menu-open")
        return
    end
    xiv.Binds.claim("menu-open", keys, false, true)
end

local function addGameMenuButton(frame)
    if type(frame) ~= "table" then
        return
    end
    local button = menu.gameButton
    if not button then
        button = CreateFrame("Button", "XIVForeverGameMenuButton", frame, (frame.buttonTemplate or "MainMenuFrameButtonTemplate") .. ",SecureActionButtonTemplate")
        button:SetText(menu.GAME_MENU_LABEL)
        button:RegisterForClicks("AnyUp")
        button:SetAttribute("type", "click")
        button:SetScript("PostClick", function()
            menu.open()
        end)
        menu.gameButton = button
    end
    if not InCombatLockdown() then
        button:SetAttribute("clickbutton", frame.closeButton)
    end
    local after = nil
    for _, other in ipairs(frame.buttons or {}) do
        if other.GetText and other:GetText() == GAMEMENU_OPTIONS then
            after = other
        end
    end
    button.layoutIndex = ((after and after.layoutIndex) or 0) + 0.5
    button:SetEnabled(not InCombatLockdown())
    button:Show()
end

function menu.hookGameMenu()
    local frame = rawget(_G, "GameMenuFrame")
    if menu.gameMenuHooked or type(frame) ~= "table" or type(frame.InitButtons) ~= "function" then
        return
    end
    menu.gameMenuHooked = true
    hooksecurefunc(frame, "InitButtons", addGameMenuButton)
    frame:HookScript("OnShow", function()
        menu.close()
    end)
end

local function startPressed()
    if IsInCinematicScene() and CanCancelScene() then
        CancelScene()
        return
    end
    if InCinematic() then
        StopCinematic()
        return
    end
    if menu.isOpen() and menu.header:IsShown() then
        menu.leave()
        return
    end
    menu.open()
end

local opener = CreateFrame("Button", "XIVForeverMenuOpen", UIParent)
opener:SetSize(1, 1)
opener:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -20, 20)
opener:RegisterForClicks("AnyDown")
opener:SetScript("OnClick", startPressed)


xiv.Binds.onCommit(function()
    if menu.isOpen() then
        menu.rebind()
    end
end)

xiv.on("PLAYER_LOGIN", function()
    menu.claimOpen()
    menu.hookGameMenu()
end)

xiv.on("PLAYER_LOGOUT", function()
    local state = menu.state
    if not state.session then
        return
    end
    for _, entry in ipairs(schema.list) do
        if entry.key and schema.get(entry) ~= state.before[entry.key] then
            schema.save(entry, state.before[entry.key])
        end
    end
end)


xiv.on("UI_SCALE_CHANGED", function()
    if menu.header and view.canvas then
        view.fit()
    end
end)

xiv.on("DISPLAY_SIZE_CHANGED", function()
    if menu.header and view.canvas then
        view.fit()
    end
end)
