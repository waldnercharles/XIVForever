local _, xiv = ...

local binds = {}
xiv.Binds = binds

binds.claims = {}
binds.focusYields = {}
binds.stepped = {}
binds.holders = {}
binds.listeners = {}
binds.pending = false
binds.inFight = false
binds.watching = false
binds.steppedText = ""
binds.queued = false
binds.settling = 0
binds.focused = false
binds.lent = false
binds.LENDS = { bare = true }
binds.owner = CreateFrame("Frame", "XIVForeverBindOwner", UIParent, "SecureHandlerBaseTemplate")
binds.FOCUS_KEY = "PADBACK"
binds.FOCUS = "TOGGLEUIFOCUS"
binds.GAME = "game"
binds.BAGS_SETTINGS = "bags-settings"
binds.ITEM_MENU = "item-menu"
binds.POPUP = "GamepadPopupHandlerBindings"
binds.FOCUS_HOOKS = { "FrameShown", "FrameHidden" }

binds.owner:SetAttribute("xiv-return", [[
    for n = 1, self:GetAttribute("xiv-keys") or 0 do
        local key, target = self:GetAttribute("xiv-key-" .. n), self:GetAttribute("xiv-target-" .. n)
        if self:GetAttribute("xiv-command-" .. n) then
            self:SetBinding(true, key, target)
        else
            self:SetBindingClick(true, key, target)
        end
    end
]])

local function manager()
    local shared = rawget(_G, "GamepadSharedUtility")
    if type(shared) ~= "table" then
        return nil
    end
    return shared.InputBindingManager
end

local function visible(frame)
    if type(frame) ~= "table" or type(frame.IsVisible) ~= "function" then
        return false
    end
    local ok, shown = pcall(frame.IsVisible, frame)
    return ok and shown and true or false
end

local function frameControls()
    local mode = rawget(_G, "GamepadMode")
    if type(mode) ~= "table" or type(mode.FrameControlsManager) ~= "table" then
        return nil
    end
    return mode.FrameControlsManager
end

function binds.windowsUp()
    local controls = frameControls()
    if not controls or type(controls.shownFrames) ~= "table" then
        return false
    end
    for _, frame in ipairs(controls.shownFrames) do
        if visible(frame) then
            return true
        end
    end
    return false
end

function binds.uiFocused()
    local controls = frameControls()
    return controls ~= nil and controls.isUIFocused == true and binds.windowsUp()
end

local function windowHolds()
    local bar = rawget(_G, "GamepadMainActionBarFrame")
    return bar ~= nil and binds.uiFocused() and not bar.PageUnit.LeftIcon:IsShown()
end

function binds.stale(set)
    if type(set) ~= "table" or type(set.name) ~= "string" then
        return false
    end
    if string.find(set.name, "^FrameControlsManager") then
        local controls = frameControls()
        if not controls then
            return false
        end
        return not visible(controls.focusedFrame)
    end
    if not string.find(set.name, "^SmartNavigationBindings") then
        return false
    end
    local nav = rawget(_G, "SmartNavigation")
    if type(nav) ~= "table" then
        return false
    end
    local info = nav.activeInfo
    local frame = type(info) == "table" and info.frame or nil
    return not visible(frame)
end

function binds.gameKeys()
    local keys = {}
    local stack = manager()
    if type(stack) ~= "table" or type(stack.bindingSetStack) ~= "table" then
        return keys
    end
    for _, set in ipairs(stack.bindingSetStack) do
        if type(set) == "table" and not set.treatBindsAsCore and type(set.bindings) == "table" and not binds.stale(set) then
            local name = set.name or true
            if string.find(tostring(name), binds.POPUP, 1, true) then
                name = binds.POPUP
            end
            for key, binding in pairs(set.bindings) do
                if binding ~= nil and type(key) == "string" then
                    keys[xiv.Pad.baseKey(key)] = name
                end
            end
        end
    end
    return keys
end

function binds.claim(name, keys, fight, calm, command, force)
    binds.claims[name] = { keys = keys, fight = fight and true or false, calm = calm and true or false, command = command and true or false,
        force = force and true or false }
    return binds.commit()
end

function binds.yieldFocus(name)
    binds.focusYields[name] = true
end

function binds.release(name)
    if not binds.claims[name] then
        return true
    end
    binds.claims[name] = nil
    return binds.commit()
end

function binds.onCommit(fn, first)
    table.insert(binds.listeners, first and 1 or #binds.listeners + 1, fn)
end

local function sortedNames()
    local names = {}
    for name in pairs(binds.claims) do
        names[#names + 1] = name
    end
    table.sort(names, function(a, b)
        local forceA = binds.claims[a].force
        local forceB = binds.claims[b].force
        if forceA ~= forceB then
            return forceB
        end
        return a < b
    end)
    return names
end

local function noteReturns(returns)
    local owner, count = binds.owner, 0
    for key, entry in pairs(returns) do
        count = count + 1
        owner:SetAttribute("xiv-key-" .. count, key)
        owner:SetAttribute("xiv-target-" .. count, entry.target)
        owner:SetAttribute("xiv-command-" .. count, entry.command)
    end
    owner:SetAttribute("xiv-keys", count)
end

function binds.commit()
    if InCombatLockdown() then
        binds.pending = true
        return false
    end
    binds.pending = false
    ClearOverrideBindings(binds.owner)
    local game = binds.gameKeys()
    local focus = binds.uiFocused()
    local returns = {}
    binds.lent = binds.inFight and windowHolds()
    binds.stepped = {}
    binds.holders = {}
    for _, name in ipairs(sortedNames()) do
        local claim = binds.claims[name]
        local keys = claim.keys
        if claim.calm and binds.inFight then
            keys = {}
        end
        local yields = focus and binds.focusYields[name]
        local returned = binds.inFight and (claim.fight or binds.LENDS[name])
        local lends = binds.lent and returned
        for key, target in pairs(keys) do
            local owner = game[xiv.Pad.baseKey(key)]
            if owner == nil and yields and key == binds.FOCUS_KEY then
                owner = binds.FOCUS
            end
            local force = claim.force and owner ~= binds.POPUP
            if returned then
                returns[key] = { target = target, command = claim.command }
            end
            if target == binds.GAME then
                binds.stepped[key], binds.holders[key] = binds.FOCUS, nil
                SetOverrideBinding(binds.owner, true, key, nil)
            elseif owner ~= nil and not force and lends then
                binds.stepped[key] = nil
                binds.holders[key] = name
            elseif owner ~= nil and not force and not (binds.inFight and claim.fight) then
                binds.stepped[key] = owner
            elseif claim.command then
                binds.stepped[key] = nil
                binds.holders[key] = name
                SetOverrideBinding(binds.owner, true, key, target)
            else
                binds.stepped[key] = nil
                binds.holders[key] = name
                SetOverrideBindingClick(binds.owner, true, key, target, "LeftButton")
            end
        end
    end
    noteReturns(returns)
    local stepped = {}
    for key, owner in pairs(binds.stepped) do
        stepped[#stepped + 1] = key .. ">" .. tostring(owner)
    end
    table.sort(stepped)
    local text = table.concat(stepped, " ")
    if text ~= binds.steppedText then
        binds.steppedText = text
        xiv.Log.add("stepped", text)
    end
    for _, fn in ipairs(binds.listeners) do
        pcall(fn, game)
    end
    return true
end

binds.SETTLE = 0.25

local function queueCommit()
    if binds.queued then
        return
    end
    binds.queued = true
    C_Timer.After(0, function()
        binds.queued = false
        binds.commit()
    end)
    binds.settling = binds.settling + 1
    local settling = binds.settling
    C_Timer.After(binds.SETTLE, function()
        if binds.settling == settling then
            xiv.Log.add("settle", tostring(InCombatLockdown()))
            binds.commit()
        end
    end)
end

local function watchFocus(controls)
    binds.owner:SetScript("OnUpdate", function()
        local focused = controls.isUIFocused == true
        if focused ~= binds.focused then
            binds.focused = focused
            queueCommit()
        end
    end)
end

function binds.noteSet(change, set)
    local keys = {}
    if type(set) == "table" and type(set.bindings) == "table" then
        for key in pairs(set.bindings) do
            keys[#keys + 1] = tostring(key)
        end
    end
    table.sort(keys)
    local name = type(set) == "table" and tostring(set.name) or ""
    xiv.Log.add("game-keys", change .. name .. (InCombatLockdown() and " in a fight" or "") .. " " .. table.concat(keys, " "))
end

function binds.watch()
    if binds.watching then
        return true
    end
    local stack = manager()
    if type(stack) ~= "table" then
        return false
    end
    local changes = { AddBindingSet = "+", RemoveSet = "-", ClearBindings = "clear" }
    for name, change in pairs(changes) do
        if type(stack[name]) == "function" then
            hooksecurefunc(stack, name, function(_, set)
                binds.noteSet(change, set)
                queueCommit()
            end)
        end
    end
    local nav = rawget(_G, "SmartNavigation")
    if type(nav) == "table" and type(nav.SetActiveFrame) == "function" then
        hooksecurefunc(nav, "SetActiveFrame", queueCommit)
    end
    local controls = frameControls()
    if controls then
        for _, name in ipairs(binds.FOCUS_HOOKS) do
            if type(controls[name]) == "function" then
                hooksecurefunc(controls, name, queueCommit)
            end
        end
        watchFocus(controls)
    end

    binds.watching = true
    return true
end

function binds.describe()
    local stepped = {}
    for key, owner in pairs(binds.stepped or {}) do
        stepped[#stepped + 1] = key .. " (" .. tostring(owner) .. ")"
    end
    table.sort(stepped)
    if #stepped == 0 then
        return "no keys left to game windows"
    end
    return "left to game windows: " .. table.concat(stepped, ", ")
end

xiv.on("PLAYER_LOGIN", function()
    binds.watch()
    binds.commit()
end)

xiv.on("PLAYER_REGEN_DISABLED", function()
    binds.inFight = true
    binds.commit()
end)

xiv.on("PLAYER_REGEN_ENABLED", function()
    binds.inFight = false
    binds.commit()
end)
