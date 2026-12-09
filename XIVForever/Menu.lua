local _, xiv = ...

local menu = {}
xiv.Menu = menu

menu.REPEAT_DELAY = 0.35
menu.REPEAT_RATE = 0.09
menu.FAST_RATE = 0.035
menu.FAST_AFTER = 1.2
menu.HOLD = 0.35
menu.CAPTURE_TIME = 6
menu.PICKER_MIN = 5
menu.SETS = 8
menu.GROUPS = {
    { label = "Hotbar Settings", tabs = { crossbar = true, custom = true, display = true } },
    { label = "Control Settings", tabs = { controls = true, camera = true, targeting = true } },
    { label = "UI Settings", tabs = { appearance = true, params = true, target = true, party = true, status = true, combat = true,
        banners = true, extras = true, duty = true }, other = true },
    { label = "Nameplate Settings", tabs = { nameplates = true, players = true, npcs = true, markers = true } },
    { label = "HUD Layout", tabs = { layout = true } },
    { label = "Sound Settings", tabs = { sounds = true } },
    { label = "Addon Settings", tabs = { addons = true } },
}
menu.GAME_MENU_LABEL = "XIV Forever"
menu.NAV = {
    { action = "up", pad = { "PADDUP" }, keys = { "UP" }, repeats = true, strip = true },
    { action = "down", pad = { "PADDDOWN" }, keys = { "DOWN" }, repeats = true, strip = true },
    { action = "left", pad = { "PADDLEFT" }, keys = { "LEFT" }, repeats = true, strip = true },
    { action = "right", pad = { "PADDRIGHT" }, keys = { "RIGHT" }, repeats = true, strip = true },
    { action = "activate", pad = { "PAD1" }, keys = { "ENTER", "SPACE" }, strip = true },
    { action = "back", pad = { "PAD2" }, keys = { "ESCAPE", "BACKSPACE" }, strip = true },
    { action = "reset", pad = { "PAD3" }, keys = { "DELETE" }, strip = true },
    { action = "undo", pad = { "PAD4" }, keys = {}, strip = true },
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
    tab = 1,
    selected = nil,
    first = 1,
    before = {},
    picker = nil,
    capture = nil,
    hold = nil,
    tryDown = nil,
    focus = false,
    slot = 1,
}
menu.buttons = {}

BINDING_HEADER_XIVFOREVER = "XIV Forever"
BINDING_NAME_XIVFOREVER_MENU = "Open main menu"

local schema = xiv.Schema
local main = xiv.MainMenu
local view = xiv.MenuView

local function say(text)
    xiv.say("Menu: " .. text)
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

local function selectedEntry(rows)
    local item = rows[menu.state.selected or 0]
    return item and item.entry or nil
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

local function keepVisible(rows)
    local state = menu.state
    local selected = state.selected or 1
    local visible = view.VISIBLE
    local top = selected
    if rows[selected - 1] and rows[selected - 1].section then
        top = selected - 1
    end
    if top < state.first then
        state.first = top
    end
    if selected > state.first + visible - 1 then
        state.first = selected - visible + 1
    end
    state.first = math.max(1, math.min(state.first, math.max(1, #rows - visible + 1)))
end

local function remember()
    local state = menu.state
    local rows = menu.rows()
    local entry = selectedEntry(rows)
    local store = saved()
    store.tab = tabKey()
    store.rows[tabKey()] = entry and (entry.key or entry.id or entry.label) or nil
    store.first = store.first or {}
    store.first[tabKey()] = state.first
end

local function restoreRow()
    local state = menu.state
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
    state.first = (type(store.first) == "table" and store.first[tabKey()]) or 1
    keepVisible(rows)
end

local function valueText(entry, value)
    if value == nil then
        return ""
    end
    return schema.label(entry, value)
end

local function swatchOf(entry, value)
    if not entry.swatches then
        return nil
    end
    for _, item in ipairs(schema.values(entry)) do
        if item.value == value then
            return item.swatch
        end
    end
    return nil
end

local function isList(entry)
    if not entry or entry.kind ~= "choice" then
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

local function itemFor(index, item, selected)
    if item.section then
        return { section = item.section }
    end
    local entry = item.entry
    local value = schema.get(entry)
    local before = entry.key and menu.state.before[entry.key]
    local out = {
        entry = entry,
        value = value,
        valueLabel = valueText(entry, value),
        selected = selected,
        list = isList(entry),
        swatch = swatchOf(entry, value),
        changed = entry.key ~= nil and value ~= entry.default,
        off = entry.needs and entry.needs() or nil,
    }
    if entry.key and before ~= nil and before ~= value then
        out.was = valueText(entry, before)
    end
    if entry.kind == "sets" then
        out.slot = selected and menu.state.slot or nil
    end
    if entry.kind == "button" then
        out.slot = selected and 1 or nil
        local capture = menu.state.capture
        if capture and capture.entry == entry then
            out.capture = "Press a button"
        end
    end
    if entry.kind == "binding" then
        out.slot = selected and menu.state.slot or nil
        local capture = menu.state.capture
        if capture and capture.entry == entry then
            out.capture = "Press a button"
            out.slot = capture.slot
        end
    end
    return out
end

local function detailFor(entry)
    if not entry then
        return nil
    end
    local value = schema.get(entry)
    local detail = { title = entry.label, text = schema.text(entry), values = {}, sample = entry.sample }
    if entry.kind == "choice" then
        for _, item in ipairs(schema.values(entry)) do
            if item.text then
                detail.values[#detail.values + 1] = { label = item.label, text = item.text, current = item.value == value }
            end
        end
    end
    if entry.kind == "binding" then
        local slots = xiv.Pad.slots(value)
        for index, label in ipairs({ "Primary", "Secondary" }) do
            detail.values[#detail.values + 1] = {
                label = label,
                text = xiv.Pad.describe(slots[index]),
                current = index == menu.state.slot,
            }
        end
    end
    if entry.key then
        local note = "Default: " .. valueText(entry, entry.default) .. "."
        local before = menu.state.before[entry.key]
        if before ~= nil and before ~= value then
            note = note .. " Changed this visit from " .. valueText(entry, before) .. "."
        end
        if entry.combat and InCombatLockdown() then
            note = note .. " Applies after combat."
        end
        local off = entry.needs and entry.needs()
        if off then
            note = off .. " " .. note
        end
        detail.note = note
    end
    return detail
end

local function verb(entry)
    if not entry then
        return nil
    end
    if entry.kind == "toggle" then
        return schema.get(entry) and "Turn off" or "Turn on"
    end
    if entry.kind == "action" then
        return schema.button(entry)
    end
    if entry.kind == "binding" or entry.kind == "button" then
        return "Set button"
    end
    if entry.kind == "sets" then
        return hasSet(schema.get(entry), menu.state.slot) and "Untick" or "Tick"
    end
    if entry.kind == "choice" then
        return isList(entry) and "Open list" or "Next"
    end
    return nil
end

local function changeable(entry)
    return entry and (entry.kind == "toggle" or entry.kind == "choice" or entry.kind == "range")
end

local function slotLabel(entry)
    if entry and entry.kind == "binding" then
        return "Slot"
    end
    if entry and entry.kind == "sets" then
        return "Hotbar"
    end
    return "Change"
end

local function hasSlots(entry)
    return entry and (entry.kind == "binding" or entry.kind == "sets")
end

local function canReset(entry)
    if entry and entry.kind == "binding" then
        return xiv.Pad.slots(schema.get(entry))[menu.state.slot] ~= ""
    end
    return entry and entry.key and schema.get(entry) ~= entry.default and true or false
end

local function canUndo(entry)
    local before = entry and entry.key and menu.state.before[entry.key]
    return before ~= nil and before ~= schema.get(entry)
end

local function playHint(hints, entry)
    if entry and entry.preview then
        hints[#hints + 1] = { keys = { "PADRSTICK" }, label = "Play" }
    end
    return hints
end

local function pickerHints()
    return playHint({
        { keys = { "DIRPADVERTICAL" }, label = "Move" },
        { keys = { "PAD1" }, label = "Choose" },
        { keys = { "PAD2" }, label = "Cancel" },
    }, menu.state.picker.entry)
end

local function captureHint()
    if menu.state.capture.entry.start then
        return { label = "Cancels in " .. captureLeft() }
    end
    return { keys = { "PADFORWARD" }, label = "Cancel (" .. captureLeft() .. ")" }
end

local function listHints(entry)
    local state = menu.state
    if state.capture then
        return { { label = "Press the button or key to use" } }, { captureHint() }
    end
    if state.picker then
        return pickerHints(), {}
    end
    local left = {}
    local binding = entry and entry.kind == "binding"
    if changeable(entry) or hasSlots(entry) then
        left[#left + 1] = { keys = { "DIRPADHORIZONTAL" }, label = slotLabel(entry) }
    end
    local action = verb(entry)
    if action then
        left[#left + 1] = { keys = { "PAD1" }, label = action }
    end
    left[#left + 1] = { keys = { "PAD2" }, label = "Back" }
    left[#left + 1] = { keys = { "PAD3" }, label = binding and "Clear" or "Reset", dim = not canReset(entry) }
    left[#left + 1] = { keys = { "PAD4" }, label = "Undo", dim = not canUndo(entry) }
    playHint(left, entry)
    local right = {
        { keys = { "PADBACK" }, label = "Try in game" },
        { keys = { "PADLSHOULDER", "PADRSHOULDER" }, label = "Tab" },
        { keys = { "PADLTRIGGER", "PADRTRIGGER" }, label = "Section" },
    }
    return left, right
end

local function stripHints(entry)
    local state = menu.state
    if state.capture then
        return { { label = "Press the button or key to use" }, captureHint() }
    end
    if state.picker then
        return pickerHints()
    end
    if not state.focus then
        return {
            { keys = { "PADBACK" }, label = "Menu" },
            { prefix = "Hold", keys = { "PADBACK" }, label = "Adjust here" },
        }
    end
    local hints = {}
    if changeable(entry) or hasSlots(entry) then
        hints[#hints + 1] = { keys = { "DIRPADHORIZONTAL" }, label = slotLabel(entry) }
    end
    hints[#hints + 1] = { keys = { "DIRPADVERTICAL" }, label = "Setting" }
    local action = verb(entry)
    if action then
        hints[#hints + 1] = { keys = { "PAD1" }, label = action }
    end
    hints[#hints + 1] = { keys = { "PAD2" }, label = "Done" }
    playHint(hints, entry)
    hints[#hints + 1] = { keys = { "PADBACK" }, label = "Menu" }
    return hints
end

local function renderStrip()
    local state = menu.state
    local rows = menu.rows()
    local row = rows[state.selected or 0]
    local entry = row and row.entry
    if not entry then
        return
    end
    local item = itemFor(state.selected, row, state.focus)
    item.picking = state.picker ~= nil
    local before = entry.key and state.before[entry.key]
    local was = ""
    if before ~= nil and before ~= item.value then
        was = "was " .. valueText(entry, before)
    end
    xiv.CrossbarView.setPreview(entry.previewBar)
    view.renderStrip({
        section = schema.TABS[state.tab].label .. "  /  " .. (entry.section or ""),
        short = entry.section,
        label = entry.label,
        item = item,
        was = was,
        focused = state.focus,
        hints = stripHints(entry),
    })
    if state.picker then
        view.renderPicker("strip", state.picker, view.STRIP_CONTROL_X, view.STRIP_HEIGHT + 12)
    else
        view.renderPicker("strip", nil)
    end
end

function menu.groupIndex(key)
    local fallback = nil
    for index, group in ipairs(menu.GROUPS) do
        if group.tabs[key] then
            return index
        end
        if group.other then
            fallback = index
        end
    end
    return fallback
end

function menu.groupOf(key)
    return menu.GROUPS[menu.groupIndex(key)]
end

function menu.groupTabs(group)
    local tabs = {}
    for index, tab in ipairs(schema.TABS) do
        if menu.groupIndex(tab.key) == group then
            tabs[#tabs + 1] = index
        end
    end
    return tabs
end

local function pageTabs()
    local group = menu.groupIndex(tabKey())
    local tabs = {}
    for _, index in ipairs(menu.groupTabs(group)) do
        tabs[#tabs + 1] = { label = schema.TABS[index].label, index = index }
    end
    return tabs, menu.GROUPS[group].label
end

local function homeHints(item)
    return {
        { keys = { "DIRPAD" }, label = "Select" },
        { keys = { "PAD1" }, label = item and item.settings and "Open" or "Use", dim = item and not main.enabled(item) },
        { keys = { "PAD2" }, label = "Close" },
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

local function itemLabel(item)
    if item.settings then
        return menu.GROUPS[item.settings].label
    end
    return item.label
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
    for index, item in ipairs(items) do
        if item.key == wanted then
            state.item = index
        end
    end
    if state.item then
        return
    end
    state.item = 1
    for index, item in ipairs(items) do
        if item.home then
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

local function homeOnSettings(group)
    for category, entry in ipairs(main.CATEGORIES) do
        for _, item in ipairs(entry.items) do
            if item.settings == group then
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

local function bindSecure(item)
    local doer = menu.doer
    local target = nil
    if item and main.secure(item) and main.enabled(item) then
        target = item
    end
    if InCombatLockdown() then
        return
    end
    doer:SetAttribute("type", nil)
    doer:SetAttribute("clickbutton", nil)
    doer:SetAttribute("macrotext", nil)
    doer:SetAttribute("item", nil)
    if target and target.macro then
        doer:SetAttribute("type", "macro")
        doer:SetAttribute("macrotext", main.macroText(target))
    elseif target and target.item then
        doer:SetAttribute("type", "item")
        doer:SetAttribute("item", "item:" .. target.item)
    elseif target and not target.binding then
        doer:SetAttribute("type", "click")
        doer:SetAttribute("clickbutton", main.clickTarget(target))
    end
    if menu.secureItem ~= target then
        menu.secureItem = target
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
        items[index] = { label = itemLabel(item), disabled = not main.enabled(item) }
    end
    local item = homeItem()
    view.renderHome({ groups = groups, group = state.category, items = items, item = state.item, help = item and item.help or "" }, jump)
    view.renderFooter(homeHints(item), {})
    bindSecure(item)
end

function menu.render(jump)
    local state = menu.state
    if state.mode == "try" then
        renderStrip()
        return
    end
    if state.mode == "home" then
        renderHome(jump)
        return
    end
    if state.mode ~= "list" then
        return
    end
    local rows = menu.rows()
    keepVisible(rows)
    local tabs, groupLabel = pageTabs()
    view.renderTabs(tabs, state.tab, groupLabel)
    local items = {}
    for index = state.first, math.min(#rows, state.first + view.VISIBLE - 1) do
        local item = itemFor(index, rows[index], index == state.selected and not state.picker)
        if index == state.selected then
            item.selected = true
            item.picking = state.picker ~= nil
        end
        items[#items + 1] = item
    end
    view.renderRows(items, jump)
    view.showCursor(not state.picker)
    view.renderScroll(state.first, view.VISIBLE, #rows)
    local entry = selectedEntry(rows)
    view.renderDetail(detailFor(entry))
    view.renderFooter(listHints(entry))
    if state.picker then
        local slot = state.selected - state.first
        local y = view.LIST_TOP + slot * view.ROW_H + view.ROW_H / 2 + 24 + 6
        view.renderPicker("list", state.picker, view.LIST_LEFT + view.CONTROL_LEFT, y, view.LIST_TOP + view.VISIBLE * view.ROW_H)
    else
        view.renderPicker("list", nil)
    end
end

local function bindKeys(full)
    local header = menu.header
    if not header or InCombatLockdown() then
        return
    end
    ClearOverrideBindings(header)
    local secure = menu.state.mode == "home" and menu.secureItem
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
    if state.mode == "list" or state.mode == "home" or state.mode == "place" then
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

local function setTab(index)
    local state = menu.state
    remember()
    state.tab = index
    state.slot = 1
    restoreRow()
    state.picker = nil
end

local function stepTab(step)
    local tabs = menu.groupTabs(menu.groupIndex(tabKey()))
    local at = 1
    for position, index in ipairs(tabs) do
        if index == menu.state.tab then
            at = position
        end
    end
    local index = tabs[(at - 1 + step) % #tabs + 1]
    if index == menu.state.tab then
        blocked()
        return false
    end
    setTab(index)
    xiv.Sounds.accept()
    return true
end

local function openPage()
    local state = menu.state
    state.mode = "list"
    state.slot = 1
    state.picker = nil
    restoreRow()
    view.setScreen("page")
    view.fadeScreen()
    menu.rebind()
    xiv.Sounds.accept()
    menu.render(true)
end

local function openSettings(group)
    local state = menu.state
    local tabs = menu.groupTabs(group)
    local wanted = saved().groups[menu.GROUPS[group].label]
    state.tab = tabs[1]
    for _, index in ipairs(tabs) do
        if schema.TABS[index].key == wanted then
            state.tab = index
        end
    end
    saved().tab = tabKey()
    openPage()
end

local function goHome()
    local state = menu.state
    remember()
    local group = menu.groupIndex(tabKey())
    saved().groups[menu.GROUPS[group].label] = tabKey()
    state.mode = "home"
    state.picker = nil
    state.hold = nil
    homeOnSettings(group)
    view.setScreen("home")
    view.fadeScreen()
    menu.rebind()
    xiv.Sounds.back()
    menu.render(true)
end

local function useItem(item)
    if not item then
        return
    end
    if item.settings then
        openSettings(item.settings)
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
    if menu.homeItems(state.category)[state.item + step] then
        state.item = state.item + step
        xiv.Sounds.cursor()
        return
    end
    blocked()
end

local function homeCategory(step)
    local state = menu.state
    if main.CATEGORIES[state.category + step] then
        selectCategory(state.category + step)
        xiv.Sounds.cursor()
        return
    end
    blocked()
end

local function move(step)
    local state = menu.state
    local rows = menu.rows()
    local index = nextEntry(rows, state.selected or 0, step)
    if index then
        state.selected = index
        state.slot = 1
        keepVisible(rows)
        xiv.Sounds.cursor()
        return true
    end
    if step < 0 then
        state.first = 1
    end
    blocked()
    return false
end

local function section(step)
    local state = menu.state
    local rows = menu.rows()
    local index = state.selected or 1
    local headers = {}
    for i, item in ipairs(rows) do
        if item.section then
            headers[#headers + 1] = i
        end
    end
    local current = 1
    for i, at in ipairs(headers) do
        if at < index then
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

local function openPicker(entry)
    local state = menu.state
    local list = schema.values(entry)
    local value = schema.get(entry)
    local items = {}
    local index = 1
    for i, item in ipairs(list) do
        items[i] = { label = item.label, value = item.value, current = item.value == value, swatch = item.swatch }
        if item.value == value then
            index = i
        end
    end
    local first = math.max(1, math.min(index - math.floor(view.PICK_VISIBLE / 2), #items - view.PICK_VISIBLE + 1))
    state.picker = { entry = entry, items = items, index = index, first = first }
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

local function pickerChoose()
    local state = menu.state
    local picker = state.picker
    local item = picker.items[picker.index]
    state.picker = nil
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

local function stepValue(entry, step)
    if entry.kind == "toggle" then
        return schema.set(entry, step > 0)
    end
    return schema.step(entry, step)
end

local function change(entry, step)
    if entry and entry.kind == "binding" then
        return moveSlot(step < 0 and 1 or xiv.Pad.BIND_SLOTS)
    end
    if entry and entry.kind == "sets" then
        return moveSlot(math.max(1, math.min(menu.SETS, menu.state.slot + step)))
    end
    if not changeable(entry) then
        blocked()
        return false
    end
    if not stepValue(entry, step) then
        blocked()
        return false
    end
    if not entry.preview then
        xiv.Sounds.cursor()
    end
    return true
end

local function reset(entry)
    if entry and entry.kind == "binding" then
        if schema.set(entry, xiv.Pad.withSlot(schema.get(entry), menu.state.slot, "")) then
            xiv.Sounds.back()
            return
        end
        blocked()
        return
    end
    if entry and entry.key and schema.set(entry, entry.default) then
        xiv.Sounds.accept()
        return
    end
    blocked()
end

local function undo(entry)
    local before = entry and entry.key and menu.state.before[entry.key]
    if before ~= nil and schema.set(entry, before) then
        xiv.Sounds.back()
        return
    end
    blocked()
end

local function startCapture(entry)
    local state = menu.state
    if not menu.catcher or InCombatLockdown() then
        blocked()
        return
    end
    state.capture = { entry = entry, slot = state.slot, started = GetTime(), shown = menu.CAPTURE_TIME }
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
    if menu.catcher then
        menu.catcher:Hide()
    end
    menu.rebind()
end

local function captured(key)
    local state = menu.state
    local capture = state.capture
    if not capture or type(key) ~= "string" then
        return
    end
    if key == "ESCAPE" or (key == "PADFORWARD" and not capture.entry.start) then
        stopCapture()
        xiv.Sounds.back()
        menu.render()
        return
    end
    if capture.entry.kind == "button" then
        if not xiv.Pad.isPadKey(key) or (xiv.Pad.isSlotKey(key) and not capture.entry.slots) then
            return
        end
        stopCapture()
        schema.set(capture.entry, key)
        xiv.Sounds.accept()
        menu.render()
        return
    end
    if xiv.Pad.isModifier(key) then
        return
    end
    local binding = xiv.Pad.chord(key)
    stopCapture()
    schema.set(capture.entry, xiv.Pad.withSlot(schema.get(capture.entry), capture.slot, binding))
    xiv.Sounds.accept()
    menu.render()
end

local function play(entry, value)
    if not entry or not entry.preview then
        blocked()
        return
    end
    pcall(entry.preview, value)
end

local function activate(entry)
    if not entry then
        return
    end
    if entry.kind == "toggle" then
        schema.set(entry, not schema.get(entry))
        xiv.Sounds.accept()
    elseif entry.kind == "action" then
        pcall(entry.run)
        xiv.Sounds.accept()
    elseif entry.kind == "binding" or entry.kind == "button" then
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

local function pickerPress(action)
    local state = menu.state
    if action == "up" then
        pickerMove(-1)
    elseif action == "down" then
        pickerMove(1)
    elseif action == "activate" then
        pickerChoose()
        xiv.Sounds.accept()
    elseif action == "back" then
        state.picker = nil
        xiv.Sounds.back()
    elseif action == "play" then
        play(state.picker.entry, state.picker.items[state.picker.index].value)
    elseif action == "close" then
        menu.close()
        return
    end
    menu.render()
end

local function listPress(action)
    local state = menu.state
    local rows = menu.rows()
    local entry = selectedEntry(rows)
    local jump = false
    if action == "up" then
        move(-1)
    elseif action == "down" then
        move(1)
    elseif action == "left" then
        change(entry, -1)
    elseif action == "right" then
        change(entry, 1)
    elseif action == "activate" then
        activate(entry)
    elseif action == "back" then
        goHome()
        return
    elseif action == "close" then
        menu.close()
        return
    elseif action == "reset" then
        reset(entry)
    elseif action == "undo" then
        undo(entry)
    elseif action == "play" then
        play(entry, entry and schema.get(entry))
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
    local rows = menu.rows()
    local entry = selectedEntry(rows)
    if action == "up" then
        move(-1)
    elseif action == "down" then
        move(1)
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
    elseif action == "undo" then
        undo(entry)
    elseif action == "play" then
        play(entry, entry and schema.get(entry))
    elseif action == "close" then
        menu.close()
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
    view.renderStrip({
        section = schema.TABS[state.tab].label .. "  /  " .. (x.section or ""),
        short = x.section,
        label = "Move " .. state.place.name,
        was = valueText(at, schema.get(at)) .. ", " .. valueText(x, schema.get(x)) .. ", "
            .. valueText(y, schema.get(y)),
        hints = {
            { keys = { "DIRPADHORIZONTAL", "DIRPADVERTICAL" }, label = "Move" },
            { keys = { "PAD1" }, label = "Keep" },
            { keys = { "PAD2" }, label = "Put back" },
            { keys = { "PAD3" }, label = "Default" },
        },
    })
end

local function keepShowing()
    local x = placeEntry("X")
    schema.apply(x, schema.get(x))
end

function menu.place(prefix, name, preview)
    local state = menu.state
    if state.mode ~= "list" or InCombatLockdown() then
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
    view.showStrip(true)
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
    state.mode = "list"
    state.hold = nil
    view.showStrip(false)
    view.showCanvas(true)
    bindKeys(true)
    menu.render(true)
end

local function placeAt(at, x, y)
    schema.set(placeEntry("At"), at)
    schema.set(placeEntry("X"), x)
    schema.set(placeEntry("Y"), y)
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
        placeAt(xiv.DEFAULTS[prefix .. "At"], xiv.DEFAULTS[prefix .. "X"], xiv.DEFAULTS[prefix .. "Y"])
        xiv.Sounds.accept()
    elseif action == "close" then
        menu.close()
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
    local unit = xiv.Layout.unit()
    schema.set(placeEntry("X"), drag.x + (cx / scale - drag.cx) / unit)
    schema.set(placeEntry("Y"), drag.y + (cy / scale - drag.cy) / unit)
    renderPlace()
end

local function homePress(action)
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

function menu.press(action)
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
    listPress(action)
end

function menu.tryIt()
    local state = menu.state
    if state.mode ~= "list" or InCombatLockdown() then
        return
    end
    if not selectedEntry(menu.rows()) then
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
    view.showStrip(true)
    renderStrip()
    bindTry()
end

local function backFromTry()
    local state = menu.state
    if state.capture then
        state.capture = nil
        menu.catcher:Hide()
    end
    state.mode = "list"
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
    if state.mode == "list" then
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
    menu.press(hold.action)
end

local function onKey(nav, down)
    local state = menu.state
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

local function onView(action, value)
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
            menu.press(value > 0 and "up" or "down")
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
    if state.mode ~= "list" then
        return
    end
    local rows = menu.rows()
    if action == "hover" or action == "click" then
        local index = state.first + value - 1
        if rows[index] and rows[index].entry then
            local same = index == state.selected
            if not same then
                state.slot = 1
                xiv.Sounds.cursor()
            end
            state.selected = index
            if action == "click" and same then
                activate(rows[index].entry)
            end
            menu.render()
        end
    elseif action == "tab" then
        setTab(value)
        xiv.Sounds.accept()
        menu.render(true)
    elseif action == "wheel" then
        menu.press(value > 0 and "up" or "down")
    elseif action == "back" then
        menu.press("back")
    end
end

local function onHidden()
    local state = menu.state
    xiv.CrossbarView.setPreview(false)
    menu.driver:Hide()
    view.anims = {}
    if menu.catcher then
        menu.catcher:Hide()
    end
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
    remember()
    state.mode = "closed"
    state.picker = nil
    state.capture = nil
    state.hold = nil
    state.tryDown = nil
    state.focus = false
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
    doer:SetScript("PostClick", function(_, _, down)
        if down then
            menu.close()
        end
    end)
    menu.doer = doer
    for _, category in ipairs(main.CATEGORIES) do
        for _, item in ipairs(category.items) do
            if item.closes then
                hooksecurefunc(item.closes, function()
                    if menu.isOpen() and menu.secureItem == item then
                        menu.close()
                    end
                end)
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
        captured(key)
    end)
    catcher:SetScript("OnGamePadButtonDown", function(_, key)
        captured(key)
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
        say("opens after combat.")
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
    local store = saved()
    state.tab = 1
    for index, tab in ipairs(schema.TABS) do
        if tab.key == store.tab then
            state.tab = index
        end
    end
    snapshot()
    restoreRow()
    restoreHome()
    menu.secureItem = nil
    state.mode = "home"
    state.picker = nil
    state.capture = nil
    state.hold = nil
    state.tryDown = nil
    state.focus = false
    view.setStyle(xiv.Pad.style())
    view.fit()
    view.setScreen("home")
    view.showStrip(false)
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
    state.hold = nil
    state.tryDown = nil
    state.focus = false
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

function menu.toggle()
    if menu.isOpen() then
        menu.close()
    else
        menu.open()
    end
end

function menu.openKeys()
    local keys = {}
    for _, binding in ipairs(xiv.Pad.slots(xiv.setting("menuKey"))) do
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
        menu.close()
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
