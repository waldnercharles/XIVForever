local _, xiv = ...

local dutyNav = {}
xiv.DutyNav = dutyNav

dutyNav.CLAIM = "duty-nav"
dutyNav.CONFIRM = "PAD1"
dutyNav.CANCEL = "PAD2"
dutyNav.SUB = "PAD3"
dutyNav.UP = "PADDUP"
dutyNav.DOWN = "PADDDOWN"
dutyNav.LEFT = "PADDLEFT"
dutyNav.RIGHT = "PADDRIGHT"
dutyNav.STEPS = {
    { name = "XIVForeverDutyUp", dir = -1 },
    { name = "XIVForeverDutyDown", dir = 1 },
}
dutyNav.ACROSS = {
    { name = "XIVForeverDutyLeft", part = "item" },
    { name = "XIVForeverDutyRight", part = "title" },
}
dutyNav.KEY_ATTRIBUTES = { "xiv-key-up", "xiv-key-down", "xiv-key-left", "xiv-key-right", "xiv-key-confirm",
    "xiv-key-cancel", "xiv-key-sub" }
dutyNav.LOG_MACRO = "/click QuestLogMicroButton\n/click XIVForeverDutyLogQuest LeftButton 1"
    .. "\n/click XIVForeverDutyLogQuest LeftButton 0"
dutyNav.MENU_STEPS = {
    { name = "XIVForeverDutyMenuUp", dir = -1 },
    { name = "XIVForeverDutyMenuDown", dir = 1 },
}

dutyNav.built = false
dutyNav.pending = false
dutyNav.claimed = nil
dutyNav.rows = {}
dutyNav.header = nil

local BIND = [[
    self:ClearBindings()
    local mode = self:GetAttribute("xiv-mode")
    if not mode then
        return
    end
    local up, down = self:GetAttribute("xiv-key-up"), self:GetAttribute("xiv-key-down")
    local confirm = self:GetAttribute("xiv-key-confirm")
    if mode == "menu" then
        self:SetBindingClick(true, up, "XIVForeverDutyMenuUp")
        self:SetBindingClick(true, down, "XIVForeverDutyMenuDown")
        if self:GetAttribute("xiv-menu-log") == 1 then
            self:SetBindingClick(true, confirm, "XIVForeverDutyMenuLog")
        else
            self:SetBindingClick(true, confirm, "XIVForeverDutyMenuConfirm")
        end
    else
        self:SetBindingClick(true, up, "XIVForeverDutyUp")
        self:SetBindingClick(true, down, "XIVForeverDutyDown")
        self:SetBindingClick(true, self:GetAttribute("xiv-key-left"), "XIVForeverDutyLeft")
        self:SetBindingClick(true, self:GetAttribute("xiv-key-right"), "XIVForeverDutyRight")
        self:SetBindingClick(true, self:GetAttribute("xiv-key-sub"), "XIVForeverDutySub")
        local sel = self:GetAttribute("xiv-sel")
        if self:GetAttribute("xiv-part") == "item" then
            self:SetBindingClick(true, confirm, "XIVForeverDutyItem" .. self:GetAttribute("xiv-button-" .. sel))
        elseif self:GetAttribute("xiv-guide-" .. sel) == 1 then
            self:SetBindingClick(true, confirm, "XIVForeverDutyConfirm")
        else
            self:SetBindingClick(true, confirm, "XIVForeverDutyLog")
        end
    end
    self:SetBindingClick(true, self:GetAttribute("xiv-key-cancel"), "XIVForeverDutyCancel")
    local hud = self:GetAttribute("xiv-key-hud")
    if hud then
        self:SetBindingClick(true, hud, "XIVForeverDutyOpen")
    end
]]

local OPEN = [[
    local h = owner
    if h:GetAttribute("xiv-mode") then
        h:SetAttribute("xiv-mode", nil)
        h:Run(h:GetAttribute("xiv-bind"))
        h:CallMethod("Switched")
        return false
    end
    local menu = h:GetFrameRef("menu")
    if menu and menu:IsShown() then
        return false
    end
    local count = h:GetAttribute("xiv-count") or 0
    if count == 0 then
        return false
    end
    local sel = h:GetAttribute("xiv-sel") or 1
    if sel > count then
        sel = 1
    end
    h:SetAttribute("xiv-part", "title")
    h:SetAttribute("xiv-sel", sel)
    h:SetAttribute("xiv-mode", "list")
    h:Run(h:GetAttribute("xiv-bind"))
    h:CallMethod("Switched")
    return false
]]

local STEP = [[
    local h = owner
    local count = h:GetAttribute("xiv-count") or 0
    if count == 0 then
        return false
    end
    local sel = (h:GetAttribute("xiv-sel") or 1) + self:GetAttribute("xiv-dir")
    if sel < 1 then
        sel = count
    elseif sel > count then
        sel = 1
    end
    h:SetAttribute("xiv-part", "title")
    h:SetAttribute("xiv-sel", sel)
    h:Run(h:GetAttribute("xiv-bind"))
    return false
]]

local ACROSS = [[
    local h = owner
    local part = self:GetAttribute("xiv-part")
    if part == "item" and h:GetAttribute("xiv-item-" .. (h:GetAttribute("xiv-sel") or 0)) ~= 1 then
        return false
    end
    h:SetAttribute("xiv-part", part)
    h:Run(h:GetAttribute("xiv-bind"))
    return false
]]

local CONFIRM = [[
    local h = owner
    if PlayerInCombat() then
        h:CallMethod("Blocked")
        return false
    end
    h:SetAttribute("xiv-depth", 1)
    h:SetAttribute("xiv-mode", "menu")
    h:SetAttribute("xiv-menu-log", nil)
    h:Run(h:GetAttribute("xiv-bind"))
    h:CallMethod("OpenGuides", h:GetAttribute("xiv-sel"))
    return false
]]

local LOG_QUEST = [[
    self:SetAttribute("clickbutton", nil)
    owner:CallMethod("PickQuest", owner:GetAttribute("xiv-sel"))
]]

local SUB = [[
    local h = owner
    h:SetAttribute("xiv-depth", 1)
    h:SetAttribute("xiv-mode", "menu")
    h:SetAttribute("xiv-menu-log", nil)
    h:Run(h:GetAttribute("xiv-bind"))
    h:CallMethod("OpenMenu", h:GetAttribute("xiv-sel"))
    return false
]]

local CANCEL = [[
    local h = owner
    if h:GetAttribute("xiv-mode") == "menu" then
        local depth = (h:GetAttribute("xiv-depth") or 1) - 1
        h:SetAttribute("xiv-depth", depth)
        if depth <= 0 then
            h:SetAttribute("xiv-mode", "list")
            h:Run(h:GetAttribute("xiv-bind"))
        end
        h:CallMethod("MenuBack")
        return false
    end
    h:SetAttribute("xiv-mode", nil)
    h:Run(h:GetAttribute("xiv-bind"))
    h:CallMethod("Left")
    return false
]]

local MENU_STEP = [[
    owner:CallMethod("MenuStep", self:GetAttribute("xiv-dir"))
    return false
]]

local MENU_CONFIRM = [[
    local h = owner
    if h:GetAttribute("xiv-sub") == 1 then
        h:SetAttribute("xiv-depth", (h:GetAttribute("xiv-depth") or 1) + 1)
    else
        h:SetAttribute("xiv-depth", 0)
        h:SetAttribute("xiv-mode", "list")
        h:Run(h:GetAttribute("xiv-bind"))
    end
    h:CallMethod("MenuConfirm")
    return false
]]

local MENU_LOG = [[
    local h = owner
    h:SetAttribute("xiv-depth", 0)
    h:SetAttribute("xiv-mode", "list")
    h:Run(h:GetAttribute("xiv-bind"))
    h:CallMethod("MenuLog")
]]

local function makeButton(header, name, snippet)
    local button = CreateFrame("Button", name, header, "SecureActionButtonTemplate")
    button:RegisterForClicks("AnyDown")
    button:SetAttribute("useOnKeyDown", true)
    if snippet then
        SecureHandlerWrapScript(button, "OnClick", header, snippet)
    end
    return button
end

local function entry(index)
    return dutyNav.rows[index]
end

local function menuClosed()
    local header = dutyNav.header
    if InCombatLockdown() then
        return
    end
    header:SetAttribute("xiv-sub", nil)
    header:SetAttribute("xiv-menu-log", nil)
    if header:GetAttribute("xiv-mode") == "menu" then
        header:SetAttribute("xiv-depth", 0)
        header:SetAttribute("xiv-mode", "list")
        SecureHandlerExecute(header, BIND)
    end
end

local function selected(item)
    if InCombatLockdown() then
        return
    end
    local header = dutyNav.header
    header:SetAttribute("xiv-sub", item and item.submenu and 1 or nil)
    local log = item and item.log and 1 or nil
    if header:GetAttribute("xiv-menu-log") == log then
        return
    end
    header:SetAttribute("xiv-menu-log", log)
    if header:GetAttribute("xiv-mode") == "menu" then
        SecureHandlerExecute(header, BIND)
    end
end

local function anchorOf(index)
    local row = xiv.DutyList.rowOf(entry(index))
    return row and row.title.fs or xiv.DutyList.frame
end

local function openMenu(_, index)
    local row = entry(index)
    local items = row and xiv.DutyList.menuFor(row) or {}
    if #items == 0 then
        xiv.Sounds.blocked()
        menuClosed()
        return
    end
    xiv.HudMenu.open(anchorOf(index), items, menuClosed)
end

local function openGuides(_, index)
    local items = xiv.DutyList.guideMenu()
    if #items == 0 then
        xiv.Sounds.blocked()
        menuClosed()
        return
    end
    xiv.HudMenu.open(anchorOf(index), items, menuClosed)
end

local function menuStep(_, dir)
    xiv.HudMenu.step(dir)
end

local function menuConfirm()
    xiv.HudMenu.confirm()
end

local function pickQuest(_, index)
    if InCombatLockdown() then
        return
    end
    local button = QuestLogQuests_GetQuestButton(entry(index).id)
    if button then
        dutyNav.logQuest:SetAttribute("clickbutton", button)
    end
end

local function menuLog()
    xiv.Sounds.accept()
    xiv.HudMenu.close()
end

local function menuBack()
    xiv.HudMenu.back()
end

local function blocked()
    xiv.Sounds.blocked()
end

local function switched()
    xiv.Sounds.switch()
end

local function left()
    xiv.Sounds.leaveHud()
end

local function onAttribute(_, name)
    if name == "xiv-mode" or name == "xiv-sel" or name == "xiv-part" then
        dutyNav.show()
    end
end

function dutyNav.build()
    if dutyNav.built then
        return true
    end
    if InCombatLockdown() then
        return false
    end
    local header = CreateFrame("Frame", "XIVForeverDutyNav", UIParent, "SecureHandlerStateTemplate")
    header:SetAttribute("xiv-bind", BIND)
    dutyNav.header = header
    makeButton(header, "XIVForeverDutyOpen", OPEN)
    for _, step in ipairs(dutyNav.STEPS) do
        makeButton(header, step.name, STEP):SetAttribute("xiv-dir", step.dir)
    end
    for _, across in ipairs(dutyNav.ACROSS) do
        makeButton(header, across.name, ACROSS):SetAttribute("xiv-part", across.part)
    end
    makeButton(header, "XIVForeverDutyConfirm", CONFIRM)
    makeButton(header, "XIVForeverDutySub", SUB)
    makeButton(header, "XIVForeverDutyCancel", CANCEL)
    for _, step in ipairs(dutyNav.MENU_STEPS) do
        makeButton(header, step.name, MENU_STEP):SetAttribute("xiv-dir", step.dir)
    end
    makeButton(header, "XIVForeverDutyMenuConfirm", MENU_CONFIRM)
    local log = makeButton(header, "XIVForeverDutyLog")
    log:SetAttribute("type", "macro")
    log:SetAttribute("macrotext", dutyNav.LOG_MACRO)
    local menuLogButton = makeButton(header, "XIVForeverDutyMenuLog", MENU_LOG)
    menuLogButton:SetAttribute("type", "macro")
    menuLogButton:SetAttribute("macrotext", dutyNav.LOG_MACRO)
    dutyNav.logQuest = makeButton(header, "XIVForeverDutyLogQuest", LOG_QUEST)
    dutyNav.logQuest:RegisterForClicks("AnyDown", "AnyUp")
    dutyNav.logQuest:SetAttribute("type", "click")
    header.PickQuest = pickQuest
    header.MenuLog = menuLog
    header.OpenMenu = openMenu
    header.OpenGuides = openGuides
    header.MenuStep = menuStep
    header.MenuConfirm = menuConfirm
    header.MenuBack = menuBack
    header.Blocked = blocked
    header.Switched = switched
    header.Left = left
    header:HookScript("OnAttributeChanged", onAttribute)
    xiv.HudMenu.watch(selected)
    dutyNav.built = true
    return true
end

function dutyNav.active()
    return dutyNav.built and dutyNav.header:GetAttribute("xiv-mode") ~= nil
end

function dutyNav.selection()
    if not dutyNav.active() then
        return nil, nil
    end
    local header = dutyNav.header
    return entry(header:GetAttribute("xiv-sel")), header:GetAttribute("xiv-part")
end

function dutyNav.show()
    local row, part = dutyNav.selection()
    if not row and xiv.HudMenu.onClose == menuClosed then
        xiv.HudMenu.close()
    end
    xiv.DutyList.showCursor(row, part)
end

function dutyNav.watchMenu(menuHeader)
    dutyNav.build()
    dutyNav.header:SetFrameRef("menu", menuHeader)
end

function dutyNav.leave()
    if not dutyNav.active() then
        return
    end
    dutyNav.header:SetAttribute("xiv-mode", nil)
    SecureHandlerExecute(dutyNav.header, BIND)
end

local function configure(header)
    header:SetAttribute("xiv-key-up", dutyNav.UP)
    header:SetAttribute("xiv-key-down", dutyNav.DOWN)
    header:SetAttribute("xiv-key-left", dutyNav.LEFT)
    header:SetAttribute("xiv-key-right", dutyNav.RIGHT)
    header:SetAttribute("xiv-key-confirm", dutyNav.CONFIRM)
    header:SetAttribute("xiv-key-cancel", dutyNav.CANCEL)
    header:SetAttribute("xiv-key-sub", dutyNav.SUB)
    header:SetAttribute("xiv-key-hud", xiv.Pad.HUD ~= "" and xiv.Pad.HUD or nil)
end

function dutyNav.write(rows, count)
    if InCombatLockdown() then
        dutyNav.pending = true
        return false
    end
    dutyNav.pending = false
    dutyNav.build()
    local header = dutyNav.header
    local list = dutyNav.rows
    for i = 1, count do
        local stop = list[i] or {}
        list[i] = stop
        stop.kind, stop.id, stop.step, stop.button = rows[i].kind, rows[i].id, rows[i].step, rows[i].button
        header:SetAttribute("xiv-item-" .. i, stop.button and 1 or nil)
        header:SetAttribute("xiv-button-" .. i, stop.button)
        header:SetAttribute("xiv-guide-" .. i, stop.kind == "guide" and 1 or nil)
    end
    for i = count + 1, #list do
        list[i] = nil
        header:SetAttribute("xiv-item-" .. i, nil)
        header:SetAttribute("xiv-button-" .. i, nil)
        header:SetAttribute("xiv-guide-" .. i, nil)
    end
    header:SetAttribute("xiv-count", count)
    configure(header)
    local on = xiv.setting("dutyNav") and count > 0
    if not on and header:GetAttribute("xiv-mode") then
        header:SetAttribute("xiv-mode", nil)
        SecureHandlerExecute(header, BIND)
    elseif header:GetAttribute("xiv-mode") then
        local sel = header:GetAttribute("xiv-sel")
        if sel > count then
            header:SetAttribute("xiv-sel", count)
        end
        if header:GetAttribute("xiv-part") == "item" and not list[header:GetAttribute("xiv-sel")].button then
            header:SetAttribute("xiv-part", "title")
        end
        SecureHandlerExecute(header, BIND)
    end
    local key = xiv.setting("dutyNav") and xiv.DutyList.shows() and xiv.Pad.HUD ~= "" and xiv.Pad.HUD or nil
    if key ~= dutyNav.claimed then
        dutyNav.claimed = key
        if key then
            xiv.Binds.claim(dutyNav.CLAIM, { [key] = "XIVForeverDutyOpen" }, true)
        else
            xiv.Binds.release(dutyNav.CLAIM)
        end
    end
    dutyNav.show()
    return true
end

xiv.Binds.yieldFocus(dutyNav.CLAIM)

xiv.on("PLAYER_REGEN_ENABLED", function()
    if dutyNav.pending then
        xiv.DutyList.refresh()
    end
end)

local function heldByWindow(game, header)
    for _, name in ipairs(dutyNav.KEY_ATTRIBUTES) do
        local key = header:GetAttribute(name)
        if key and game[xiv.Pad.baseKey(key)] ~= nil then
            return true
        end
    end
    return false
end

xiv.Binds.onCommit(function(game)
    if not dutyNav.active() then
        return
    end
    if xiv.Binds.stepped[dutyNav.header:GetAttribute("xiv-key-hud")] ~= nil then
        dutyNav.leave()
        return
    end
    if heldByWindow(game, dutyNav.header) then
        return
    end
    SecureHandlerExecute(dutyNav.header, BIND)
end)
