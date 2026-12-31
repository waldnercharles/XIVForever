local _, xiv = ...

local guard = {}
xiv.StartGuard = guard

guard.KEY = "PADFORWARD"
guard.seen = 0
guard.frame = nil

guard.SNIPPET = [[
    if self:GetAttribute("xiv-guard") ~= 1 then
        return
    end
    local crossbar = self:GetFrameRef("xiv-crossbar")
    if crossbar and crossbar:GetAttribute("xiv-layer-on") == 1 then
        return
    end
    local pad = GetGamePadState()
    local held = pad and pad.buttons
    if not (held and held[self:GetAttribute("xiv-start-index") or 0]) then
        return
    end
    self:SetAttribute("xiv-caught", (self:GetAttribute("xiv-caught") or 0) + 1)
    self:GetParent():Hide(true)
]]

function guard.active()
    local binds = xiv.Binds
    local claim = binds.claims["menu-open"]
    return claim ~= nil and claim.keys[guard.KEY] ~= nil and binds.stepped[guard.KEY] == nil
        and binds.holders[guard.KEY] ~= binds.BAGS_SETTINGS and not binds.inFight
end

function guard.refresh()
    if not guard.frame or InCombatLockdown() then
        return
    end
    guard.frame:SetAttribute("xiv-guard", guard.active() and 1 or 0)
    guard.frame:SetAttribute("xiv-start-index", xiv.Pad.index(guard.KEY) or 0)
    if xiv.Crossbar.header then
        guard.frame:SetFrameRef("xiv-crossbar", xiv.Crossbar.header)
    end
end

local function build()
    local frame = CreateFrame("Frame", "XIVForeverStartGuard", UIParent, "SecureHandlerShowHideTemplate")
    frame:SetSize(1, 1)
    frame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -20, 20)
    frame:Hide()
    frame:SetAttribute("_onshow", guard.SNIPPET)
    guard.frame = frame
    hooksecurefunc(GamepadMode, "OpenRadial", guard.check)
end

function guard.check()
    local caught = guard.frame:GetAttribute("xiv-caught") or 0
    if caught == guard.seen then
        local layer = xiv.Crossbar.header and xiv.Crossbar.header:GetAttribute("xiv-layer-on") == 1
        if guard.frame:GetAttribute("xiv-guard") == 1 and GamepadRadial:IsShown() and not layer then
            xiv.Log.add("start", "the game's radial opened past the guard")
        end
        return
    end
    guard.seen = caught
    local action = GetBindingAction(guard.KEY, true)
    local name = string.match(action, "^CLICK ([^:]+):")
    xiv.Log.add("start", "caught the game's radial; Start runs " .. action)
    assert(name, "Start has no click binding")
    _G[name]:Click("LeftButton", true)
end

function guard.attach()
    if InCombatLockdown() then
        return
    end
    if not guard.frame then
        build()
    end
    guard.refresh()
    guard.frame:SetParent(GamepadRadial)
    guard.frame:Show()
end

function guard.detach()
    if not guard.frame or InCombatLockdown() then
        return
    end
    guard.frame:Hide()
    guard.frame:SetParent(UIParent)
end

xiv.Binds.onCommit(guard.refresh)

xiv.on("PLAYER_LOGIN", function()
    guard.attach()
end)

xiv.on("PLAYER_REGEN_DISABLED", function()
    guard.detach()
end)

xiv.on("PLAYER_REGEN_ENABLED", function()
    guard.attach()
end)
