local _, xiv = ...

local run = {}
xiv.AutoRun = run

run.KEY = "PADLSHOULDER"
run.ACTION = "autoRun"
run.START = "STARTAUTORUN"
run.STOP = "STOPAUTORUN"
run.CVAR = "GamePadStickAxisButtons"
run.HOLD = "XIVForeverL1Hold"
run.REST = 0.15
run.PUSH = 0.5
run.on = false
run.hold = false
run.pending = false
run.header = nil
run.push = nil
run.seen = nil
run.stopper = CreateFrame("Frame", "XIVForeverAutoRunStop")
run.undo = CreateFrame("Frame", "XIVForeverAutoRunUndo")
run.armed = false
run.kept = CreateFrame("Frame", "XIVForeverAutoRunKept")
run.rested = false
run.stick = 1

local MOVING = [[
    if not self:GetAttribute("xiv-on") then
        return false
    end
    local pad = GetGamePadState()
    local stick = pad and pad.sticks[self:GetAttribute("xiv-move-stick")]
    if not stick or stick.len < self:GetAttribute("xiv-rest") then
        return false
    end
    self:SetAttribute("state-xivmove", "tick")

    local push = self:GetAttribute("xiv-push")
    local prefix = PlayerInCombat() and "xiv-fight-" or "xiv-calm-"
    for n = 1, self:GetAttribute("xiv-ndir") do
        local along = stick.x * self:GetAttribute("xiv-dir-x-" .. n) + stick.y * self:GetAttribute("xiv-dir-y-" .. n)
        if along >= push and self:GetAttribute(prefix .. n) then
            return true
        end
    end
    return false
]]

local BIND_L1 = [[
    local key = self:GetAttribute("xiv-key")
    if self:RunAttribute("xiv-moving") then
        self:SetBinding(false, key, "STARTAUTORUN")
        return
    end
    local hold = self:GetAttribute("xiv-hold")
    if hold then
        self:SetBindingClick(false, key, hold)
        return
    end
    self:ClearBinding(key)
]]

local LAYER = [[
    local on = ...
    self:SetAttribute("xiv-l1-on", on and 1 or nil)
    for n = 1, self:GetAttribute("xiv-nl1") do
        local key = self:GetAttribute("xiv-l1-key-" .. n)
        local command = self:GetAttribute("xiv-l1-cmd-" .. n)
        if not on then
            self:ClearBinding(key)
        elseif command then
            self:SetBinding(true, key, command)
        else
            self:SetBindingClick(true, key, self:GetAttribute("xiv-l1-click-" .. n))
        end
    end
]]

local PUSH_RUN = [[
    local on = ...
    local push = self:GetFrameRef("push")
    push:ClearBindings()
    if not on or not self:GetAttribute("xiv-on") then
        return
    end

    local prefix = PlayerInCombat() and "xiv-fight-" or "xiv-calm-"
    for n = 1, self:GetAttribute("xiv-ndir") do
        if self:GetAttribute(prefix .. n) then
            push:SetBinding(true, self:GetAttribute("xiv-dir-key-" .. n), "STARTAUTORUN")
        end
    end
]]

local STICK = [[
    if not owner:GetAttribute("xiv-l1-down") and not owner:GetAttribute("xiv-l1-late") then
        owner:RunAttribute("xiv-bind-l1")
    end
    return false
]]

local HOLD = [[
    if down then
        owner:SetAttribute("xiv-l1-down", 1)
        owner:RunAttribute("xiv-layer", true)
        owner:RunAttribute("xiv-push-run", true)
        return
    end

    owner:SetAttribute("xiv-l1-down", nil)
    owner:RunAttribute("xiv-layer", false)
    owner:RunAttribute("xiv-push-run", false)
    owner:RunAttribute("xiv-bind-l1")
]]

local TICK = [[
    if newstate ~= "idle" or self:GetAttribute("xiv-l1-down") then
        return
    end

    local pad = GetGamePadState()
    if pad and pad.buttons[self:GetAttribute("xiv-l1-index")] and self:GetAttribute("xiv-hold") then
        if not self:GetAttribute("xiv-l1-late") then
            self:SetAttribute("xiv-l1-late", 1)
            self:RunAttribute("xiv-layer", true)
        end
        self:SetAttribute("state-xivmove", "tick")
        return
    end

    if self:GetAttribute("xiv-l1-late") then
        self:SetAttribute("xiv-l1-late", nil)
        self:RunAttribute("xiv-layer", false)
    end
    self:RunAttribute("xiv-bind-l1")
]]

function run.takes(entry)
    return entry.action.key == run.ACTION and entry.chord == run.KEY
end

local function noteLayer(_, name, value)
    if name == "xiv-l1-on" then
        xiv.Keybinds.l1Changed(value == 1)
    end
end

local function noteStick(_, key, down)
    local action = GetBindingAction(run.KEY, true)
    if action == run.seen then
        return
    end
    run.seen = action
    xiv.Log.add("autorun", key .. (down and " down" or " up") .. ", L1 " .. action)
end

local function build()
    local header = CreateFrame("Frame", "XIVForeverAutoRun", UIParent, "SecureHandlerStateTemplate")
    header:SetAttribute("xiv-key", run.KEY)
    header:SetAttribute("xiv-rest", run.REST)
    header:SetAttribute("xiv-push", run.PUSH)
    header:SetAttribute("xiv-moving", MOVING)
    header:SetAttribute("xiv-bind-l1", BIND_L1)
    header:SetAttribute("xiv-layer", LAYER)
    header:SetAttribute("xiv-push-run", PUSH_RUN)
    header:SetAttribute("_onstate-xivmove", TICK)
    header:SetAttribute("xiv-ndir", #xiv.Pad.MOVE_STICK)
    for n, direction in ipairs(xiv.Pad.MOVE_STICK) do
        header:SetAttribute("xiv-dir-key-" .. n, direction.key)
        header:SetAttribute("xiv-dir-x-" .. n, direction.x)
        header:SetAttribute("xiv-dir-y-" .. n, direction.y)
    end
    header:HookScript("OnAttributeChanged", noteLayer)

    local push = CreateFrame("Frame", "XIVForeverAutoRunPush", header, "SecureHandlerBaseTemplate")
    SecureHandlerSetFrameRef(header, "push", push)

    local stick = CreateFrame("Button", "XIVForeverAutoRunStick", header, "SecureActionButtonTemplate")
    stick:RegisterForClicks("AnyDown", "AnyUp")
    SecureHandlerWrapScript(stick, "OnClick", header, STICK)
    stick:HookScript("OnClick", noteStick)

    local hold = CreateFrame("Button", run.HOLD, header, "SecureActionButtonTemplate")
    hold:RegisterForClicks("AnyDown", "AnyUp")
    SecureHandlerWrapScript(hold, "OnClick", header, HOLD)

    RegisterStateDriver(header, "xivmove", "idle")
    run.header = header
    run.push = push
end

function run.wanted()
    for _, chord in ipairs(xiv.Controls.cells(run.ACTION)) do
        if chord == run.KEY then
            return true
        end
    end
    return false
end

function run.claims(key)
    return key == run.KEY and (run.wanted() or #xiv.Controls.generic(xiv.Controls.L1) > 0
        or xiv.Controls.stickHeld("zoom") == xiv.Controls.L1)
end

local function holdLayer(header)
    local count = 0
    for _, entry in ipairs(xiv.Controls.generic(xiv.Controls.L1)) do
        local kind, target = xiv.Keybinds.prepare(entry.action)
        if kind then
            count = count + 1
            header:SetAttribute("xiv-l1-key-" .. count, entry.key)
            header:SetAttribute("xiv-l1-cmd-" .. count, kind == "command" and target or nil)
            header:SetAttribute("xiv-l1-click-" .. count, kind == "click" and target or nil)
        end
    end
    header:SetAttribute("xiv-nl1", count)
    return count > 0 or xiv.Controls.stickHeld("zoom") == xiv.Controls.L1
end

local function strafeAngles()
    if xiv.GameSettings.managed() then
        return xiv.setting("gameMoveAngle"), xiv.setting("gameMoveAngleCombat")
    end
    return tonumber(xiv.readCVar("GamePadFaceMovementMaxAngle")), tonumber(xiv.readCVar("GamePadFaceMovementMaxAngleCombat"))
end

local function turns(angle, strafe)
    return (angle == 0 or angle > strafe) and 1 or nil
end

function run.angles()
    if not run.header then
        return
    end
    if InCombatLockdown() then
        run.pending = true
        return
    end
    local calm, fight = strafeAngles()
    for n, direction in ipairs(xiv.Pad.MOVE_STICK) do
        run.header:SetAttribute("xiv-calm-" .. n, turns(direction.angle, calm))
        run.header:SetAttribute("xiv-fight-" .. n, turns(direction.angle, fight))
    end
end

local function moveStick()
    local state = C_GamePad.GetDeviceMappedState()
    for index = 1, state and state.stickCount or 0 do
        if C_GamePad.StickIndexToConfigName(index - 1) == "Movement" then
            return index
        end
    end
    return 1
end

local function useStickKeys(on)
    if on then
        xiv.setTempCVar(run.CVAR, "1")
    else
        xiv.clearTempCVar(run.CVAR)
    end
    C_GamePad.ApplyConfigs()
    xiv.Log.add("autorun", (on and "on, " or "off, ") .. run.CVAR .. " " .. tostring(xiv.readCVar(run.CVAR)))
end

function run.steer()
    if InCombatLockdown() then
        return
    end
    if run.on and xiv.GameSettings.autoRunning then
        SetOverrideBinding(run.stopper, false, run.KEY, run.STOP)
        return
    end
    ClearOverrideBindings(run.stopper)
end

function run.apply()
    if InCombatLockdown() then
        run.pending = true
        return
    end
    run.pending = false
    if not run.header then
        build()
    end

    local header = run.header
    local on = run.wanted()
    local hold = holdLayer(header)
    run.hold = hold
    ClearOverrideBindings(header)
    ClearOverrideBindings(run.push)
    header:SetAttribute("xiv-l1-down", nil)
    header:SetAttribute("xiv-l1-late", nil)
    header:SetAttribute("xiv-l1-on", nil)
    header:SetAttribute("xiv-hold", hold and run.HOLD or nil)
    header:SetAttribute("xiv-on", on and 1 or nil)
    run.stick = moveStick()
    header:SetAttribute("xiv-move-stick", run.stick)
    header:SetAttribute("xiv-l1-index", xiv.Pad.index(run.KEY) or 0)
    if on then
        for _, direction in ipairs(xiv.Pad.MOVE_STICK) do
            SetOverrideBindingClick(header, false, direction.key, "XIVForeverAutoRunStick", direction.key)
        end
    end
    run.angles()
    header:Execute([[ self:RunAttribute("xiv-bind-l1") ]])
    run.seen = nil

    if on ~= run.on then
        run.on = on
        useStickKeys(on)
    end
    run.steer()
end

local function disarm()
    run.armed = false
    run.undo:Hide()
    ClearOverrideBindings(run.undo)
end

local function arm(command)
    for _, key in ipairs(xiv.Pad.allVariants(xiv.Pad.SET_KEY)) do
        SetOverrideBinding(run.undo, true, key, command)
    end
    run.armed = true
    run.undo:Show()
end

local function watch()
    local state = C_GamePad.GetDeviceMappedState()
    if state and state.buttons[xiv.Pad.index(run.KEY)] then
        return
    end
    disarm()
end

local function follow()
    local state = C_GamePad.GetDeviceMappedState()
    local stick = state and state.sticks[run.stick]
    if not stick then
        return
    end
    if stick.len < run.REST then
        run.rested = true
    elseif run.rested and stick.len >= run.PUSH then
        run.kept:Hide()
    end
end

local function undone()
    disarm()
    local state = C_GamePad.GetDeviceMappedState()
    if state and state.buttons[xiv.Pad.index(xiv.Pad.SET_KEY)] then
        xiv.Crossbar.openLayer()
        xiv.Log.add("autorun", "R1 undid L1")
    end
end

local function offerUndo(command)
    local state = C_GamePad.GetDeviceMappedState()
    if not run.on or not state or InCombatLockdown() or not xiv.Crossbar.opensLayer() then
        return
    end

    local buttons = state.buttons
    if buttons[xiv.Pad.index(run.KEY)] and not buttons[xiv.Pad.index(xiv.Pad.SET_KEY)]
        and not buttons[xiv.Pad.index(xiv.Pad.LEFT_TRIGGER)] and not buttons[xiv.Pad.index(xiv.Pad.RIGHT_TRIGGER)] then
        arm(command)
    end
end

function run.started()
    xiv.Log.add("autorun", "started")
    local kept = run.kept:IsShown()
    run.rested = false
    run.kept:Show()
    if run.armed then
        undone()
    elseif not kept then
        offerUndo(run.STOP)
    end
end

function run.stopped()
    xiv.Log.add("autorun", "stopped")
    run.kept:Hide()
    if run.armed then
        undone()
    else
        offerUndo(run.START)
    end
end

run.undo:Hide()
run.undo:SetScript("OnUpdate", watch)
run.kept:Hide()
run.kept:SetScript("OnUpdate", follow)
hooksecurefunc("StartAutoRun", run.started)
hooksecurefunc("StopAutoRun", run.stopped)

xiv.on("PLAYER_STOPPED_MOVING", function()
    run.kept:Hide()
end)

xiv.on("PLAYER_REGEN_DISABLED", function()
    ClearOverrideBindings(run.stopper)
    disarm()
end)

xiv.on("PLAYER_REGEN_ENABLED", function()
    if run.pending then
        run.apply()
        return
    end
    run.steer()
end)
