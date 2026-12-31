local _, xiv = ...

local tr = xiv.text

local crossbar = {}
xiv.Crossbar = crossbar

crossbar.SETS = 8
crossbar.SLOTS = 8
crossbar.SIDES = { "L", "R" }
crossbar.PICK = { 5, 8, 6, 7, 1, 4, 2, 3 }
crossbar.HOLD_TICKS = 3
crossbar.WATCH_EVERY = 0.25
crossbar.UNSTICK = [[
    self:SetAttribute("xiv-strict", 1)
    self:RunAttribute("xiv-sync")
    self:SetAttribute("xiv-strict", nil)
]]
crossbar.STUCK_AFTER = 0.5
crossbar.watchClock = 0
crossbar.stuckSince = nil
crossbar.stuckLogged = false
crossbar.lostText = ""
crossbar.ATTACK = 6603
crossbar.SHOOT = 5019
crossbar.AUTO_SHOT = 75
crossbar.START_ATTACK = "/startattack [@target,harm,nodead]"
crossbar.CAST_CLICK = "\n/click XIVForeverCast LeftButton 1\n/click XIVForeverCast LeftButton 0"
crossbar.CALM = {
    652, 2070, 6770, 6771, 11297, 11298,
    1776, 1777, 1780, 1781, 8629, 8630, 11285, 11286, 11287, 11288, 12540, 13579, 24698, 28456,
    2094, 6505, 21060,
    118, 1168, 1192, 1219, 12824, 12825, 12826, 12827, 12828, 12829, 13323, 14621, 15534, 27760, 28271, 28272,
    29124, 29848, 477, 28285, 28286, 28270,
    2637, 5299, 18657, 18658, 18659, 18660,
    1425, 9484, 9485, 9486, 10955, 10956, 11444,
    19386, 20940, 20941, 24131, 24132, 24133, 24134, 24135, 24335, 24336, 26180, 26233, 26748,
    1988, 19503, 23601,
    654, 663, 1045, 1397, 5782, 5783, 6213, 6214, 6215, 6216, 12096, 12542, 22678, 26070, 26580, 27641, 27990,
    29168, 30002,
    453, 8126, 8192, 8193, 10953, 10954,
    2908, 2910, 8955, 8956, 9901, 9902,
    710, 7664, 8994, 18647, 18648, 24466, 27565,
    6358, 6359, 20407,
    605, 627, 1293, 10911, 10912, 10913, 10914, 11446, 15690,
    20066,
}
crossbar.TAP_DEFAULT = "/targetenemy"
crossbar.TAP_MACROS = {
    TARGETNEARESTENEMY = "/targetenemy",
    TARGETPREVIOUSENEMY = "/targetenemy 1",
    TARGETNEARESTENEMYPLAYER = "/targetenemyplayer",
    TARGETPREVIOUSENEMYPLAYER = "/targetenemyplayer 1",
    TARGETNEARESTFRIEND = "/targetfriend",
    TARGETPREVIOUSFRIEND = "/targetfriend 1",
    TARGETNEARESTFRIENDPLAYER = "/targetfriendplayer",
    TARGETPREVIOUSFRIENDPLAYER = "/targetfriendplayer 1",
    TARGETSELF = "/target player",
    TARGETLASTTARGET = "/targetlasttarget",
    TARGETLASTHOSTILE = "/targetlastenemy",
    ASSISTTARGET = "/assist",
}
crossbar.FORM_DRIVER = "[bonusbar:1] 5; [bonusbar:2] 6; [bonusbar:3] 7; [bonusbar:4] 8; 0"
crossbar.ROUTES = { wxl = "xhbWXL", wxr = "xhbWXR", lr = "xhbLRBar", rl = "xhbRLBar" }
crossbar.ROUTE_DEFAULTS = { wxl = "8L", wxr = "8R", lr = "8L", rl = "8R" }
crossbar.EXTRA = 2
crossbar.ROUTED = { "WXL", "WXR", "LR", "RL" }
crossbar.NATIVE_SETS = 3
crossbar.NATIVE_PAGE = 28
crossbar.NATIVE_SPAN = 124
crossbar.NATIVE_OFFSET = { L = 3, R = 11, B = 19 }
crossbar.NATIVE_ORDER = { 2, 1, 3, 4, 6, 5, 7, 8 }
crossbar.BAR_WATCH = 8
crossbar.GAME_BARS = {
    { bar = "friendlyTargetingBar", owner = "XIVForeverBarFriendly" },
    { bar = "hostileTargetingBar", owner = "XIVForeverBarHostile" },
    { bar = "shortcutsBar", owner = "XIVForeverBarShortcuts", layer = true },
}
crossbar.STEPS = { { name = "XIVForeverSetNext", step = 1 }, { name = "XIVForeverSetPrev", step = -1 } }
crossbar.KEYBOARD = { { 13, 72 }, { 145, 180 }, { 73, 120 } }
crossbar.WATCHED = {
    ["xiv-mode"] = true,
    ["xiv-set"] = true,
    ["xiv-formset"] = true,
    ["xiv-latch"] = true,
    ["xiv-window"] = true,
    ["xiv-press"] = true,
    ["xiv-layer-on"] = true,
}
crossbar.built = false
crossbar.guard = nil
crossbar.barOwners = {}
crossbar.editorWatched = false
crossbar.enabled = false
crossbar.wanted = nil
crossbar.listeners = {}
crossbar.debug = false
crossbar.map = nil

local APPLY = [[
    local mode = self:GetAttribute("xiv-mode") or "none"
    self:ClearBindings()
    if mode == "none" then
        return
    end
    if mode == "PICK" then
        local pad = GetGamePadState()
        local held = pad and pad.buttons
        if self:GetAttribute("xiv-l1-ours") or not (held and held[self:GetAttribute("xiv-l1-index") or 0]) then
            for v = 1, self:GetAttribute("xiv-nmod") or 0 do
                self:SetBindingClick(true, self:GetAttribute("xiv-mod-key-" .. v), "XIVForeverLayerKey")
            end
        end
    end
    if mode == "PICK" and self:GetAttribute("xiv-layer-on") == 1 then
        for n = 1, self:GetAttribute("xiv-nlayer") or 0 do
            local key = self:GetAttribute("xiv-layer-key-" .. n)
            local command = self:GetAttribute("xiv-layer-cmd-" .. n)
            if command then
                self:SetBinding(true, key, command)
            else
                self:SetBindingClick(true, key, self:GetAttribute("xiv-layer-click-" .. n))
            end
        end
        return
    end
    if self:GetAttribute("xiv-window") == 1 and self:GetAttribute("xiv-editing") ~= 1 and not PlayerInCombat() then
        return
    end
    local nkeys = self:GetAttribute("xiv-nkeys") or 0
    local nvar = self:GetAttribute("xiv-nvar") or 0
    local target = "XIVForeverPress"
    local slots
    if mode == "PICK" then
        target = "XIVForeverPick"
    elseif mode == "L" or mode == "R" then
        local form = self:GetAttribute("xiv-formset") or 0
        local set = form > 0 and form or (self:GetAttribute("xiv-set") or 1)
        slots = "xiv-slot-" .. set .. mode .. "-"
    else
        local step = self:GetAttribute("xiv-ex-" .. mode .. "-cycle")
        if step then
            local form = self:GetAttribute("xiv-formset") or 0
            local set = form > 0 and form or (self:GetAttribute("xiv-set") or 1)
            set = (set - 1 + step) % 8 + 1
            slots = "xiv-slot-" .. set .. (self:GetAttribute("xiv-ex-" .. mode .. "-side") or "L") .. "-"
        else
            slots = "xiv-ex-" .. mode .. "-"
        end
    end
    local first = 1
    if (mode == "WXL" or mode == "WXR") and self:GetAttribute("xiv-wx8") ~= 1 then
        first = 5
    end
    if mode ~= "PICK" and self:GetAttribute("xiv-editing") == 1 and not PlayerInCombat() then
        target = "XIVForeverEdit"
    end
    if mode ~= "PICK" and self:GetAttribute("xiv-edit") == 1 then
        for v = 1, self:GetAttribute("xiv-nedit") or 0 do
            local key = self:GetAttribute("xiv-edit-key-" .. v)
            if key then
                self:SetBindingClick(true, key, "XIVForeverEditKey")
            end
        end
    end
    if mode ~= "PICK" and target ~= "XIVForeverEdit" then
        for v = 1, self:GetAttribute("xiv-ntc") or 0 do
            local key = self:GetAttribute("xiv-tc-key-" .. v)
            local command = self:GetAttribute("xiv-tc-cmd-" .. v)
            if command then
                self:SetBinding(true, key, command)
            else
                self:SetBindingClick(true, key, self:GetAttribute("xiv-tc-click-" .. v))
            end
        end
    end
    if mode ~= "PICK" and self:GetAttribute("xiv-duty") == 1 then
        for v = 1, self:GetAttribute("xiv-nduty") or 0 do
            local key = self:GetAttribute("xiv-duty-key-" .. v)
            if key then
                self:SetBindingClick(true, key, "ExtraActionButton1")
            end
        end
    end
    for i = first, nkeys do
        if slots then
            local press = self:GetFrameRef("xiv-press-" .. i)
            local action = self:GetAttribute(slots .. i)
            local own = action and self:GetAttribute("xiv-own-" .. action)
            if press and own then
                press:SetAttribute("type", "macro")
                press:SetAttribute("macrotext", own)
                press:SetAttribute("action", nil)
            elseif press then
                press:SetAttribute("type", action and "action" or nil)
                press:SetAttribute("action", action)
            end
        end
        for v = 1, nvar do
            local key = self:GetAttribute("xiv-key-" .. i .. "-" .. v)
            if key then
                self:SetBindingClick(true, key, target .. i)
            end
        end
    end
]]

local SYNC = [[
    local cur = self:GetAttribute("xiv-mode") or "none"
    if cur == "PICK" then
        return
    end
    local ltIndex = self:GetAttribute("xiv-lt-index") or 0
    local rtIndex = self:GetAttribute("xiv-rt-index") or 0
    local pad = GetGamePadState()
    local held = pad and pad.buttons
    local mods = self:GetAttribute("xiv-mods") or "none"
    local lt = (held and held[ltIndex]) or mods == "L" or mods == "LR"
    local rt = (held and held[rtIndex]) or mods == "R" or mods == "LR"
    local latch = self:GetAttribute("xiv-latch")
    local nextMode = cur
    if lt and rt and self:GetAttribute("xiv-lrbar") == 1 then
        if cur ~= "LR" and cur ~= "RL" then
            nextMode = self:GetAttribute("xiv-first") == "R" and "RL" or "LR"
        end
        self:SetAttribute("xiv-used-L", 1)
        self:SetAttribute("xiv-used-R", 1)
        self:SetAttribute("xiv-armed-L", nil)
        self:SetAttribute("xiv-armed-R", nil)
    elseif cur == "LR" or cur == "RL" then
        nextMode = latch or "none"
        if self:GetAttribute("xiv-activation") ~= "toggle" then
            nextMode = (lt and "L") or (rt and "R") or nextMode
        end
    elseif self:GetAttribute("xiv-strict") == 1 and ltIndex > 0 and rtIndex > 0 and not lt and not rt
        and cur ~= "none" and cur ~= latch then
        nextMode = latch or "none"
    end
    if nextMode ~= cur then
        self:SetAttribute("xiv-mode", nextMode)
        self:RunAttribute("xiv-apply")
    end
]]

local TICK = [[
    if newstate ~= "idle" then
        return
    end
    local pad = GetGamePadState()
    local held = pad and pad.buttons
    local again = false
    for _, side in ipairs(newtable("L", "R")) do
        local armed = self:GetAttribute("xiv-armed-" .. side) or 0
        if armed > 0 then
            armed = armed - 1
            if armed > 0 then
                self:SetAttribute("xiv-armed-" .. side, armed)
                again = true
            else
                self:SetAttribute("xiv-armed-" .. side, nil)
            end
        end
        local index = self:GetAttribute(side == "L" and "xiv-lt-index" or "xiv-rt-index") or 0
        if held and held[index] then
            self:SetAttribute("xiv-held-" .. side, (self:GetAttribute("xiv-held-" .. side) or 0) + 1)
            again = true
        end
    end
    local r1 = self:GetAttribute("xiv-r1-index") or 0
    if self:GetAttribute("xiv-mode") == "PICK" and r1 > 0 then
        if held and held[r1] then
            self:SetAttribute("xiv-r1-ticks", (self:GetAttribute("xiv-r1-ticks") or 0) + 1)
            local layer = self:GetAttribute("xiv-layer") == 1 and held[self:GetAttribute("xiv-l1-index") or 0] and 1 or nil
            if layer ~= self:GetAttribute("xiv-layer-on") then
                self:SetAttribute("xiv-layer-on", layer)
                if layer then
                    self:SetAttribute("xiv-picked", 1)
                end
                self:RunAttribute("xiv-apply")
            end
            again = true
        elseif self:GetAttribute("xiv-picked") or self:GetAttribute("xiv-r1-lost") then
            self:RunAttribute("xiv-unpick", held and held[self:GetAttribute("xiv-lt-index") or 0],
                held and held[self:GetAttribute("xiv-rt-index") or 0])
        else
            self:SetAttribute("xiv-r1-lost", 1)
            again = true
        end
    end
    self:SetAttribute("xiv-strict", 1)
    self:RunAttribute("xiv-sync")
    self:SetAttribute("xiv-strict", nil)
    if again then
        self:SetAttribute("state-xivtick", "tick")
    end
]]

local MODS = [[
    self:SetAttribute("xiv-mods", newstate)
    self:RunAttribute("xiv-sync")
]]

local FORM = [[
    self:SetAttribute("xiv-formset", tonumber(newstate) or 0)
    local mode = self:GetAttribute("xiv-mode")
    if mode == "L" or mode == "R" then
        self:RunAttribute("xiv-apply")
    end
]]

local FIGHT = [[
    if self:GetAttribute("xiv-autoswitch") ~= 1 then
        return
    end
    local list = newstate == 1 and "drawn" or "sheathed"
    if self:GetAttribute("xiv-" .. list .. "-custom") ~= 1 then
        return
    end
    local set = self:GetAttribute("xiv-cycle-" .. list .. "-1")
    if not set then
        return
    end
    self:SetAttribute("xiv-set", set)
    local mode = self:GetAttribute("xiv-mode")
    if mode == "L" or mode == "R" then
        self:RunAttribute("xiv-apply")
    end
]]

local GUARD = [[
    if newstate == "next" then
        return
    end
    local count = self:GetAttribute("xiv-keys") or 0
    if newstate == "idle" then
        for n = 1, count do
            self:ClearBinding(self:GetAttribute("xiv-key-" .. n))
        end
        return
    end
    local editing, window = self:GetAttribute("xiv-editor"), self:GetAttribute("xiv-ui")
    for n = 1, count do
        local trigger = self:GetAttribute("xiv-trigger-" .. n)
        if not (trigger and editing) and (trigger or not window) then
            self:SetBindingClick(true, self:GetAttribute("xiv-key-" .. n), self:GetAttribute("xiv-click-" .. n))
        end
    end
    self:SetAttribute("state-xivguard", "next")
]]

local LEND = [[
    self:SetAttribute("xiv-ui", 1)
    for n = 1, self:GetAttribute("xiv-keys") or 0 do
        if not self:GetAttribute("xiv-trigger-" .. n) then
            self:ClearBinding(self:GetAttribute("xiv-key-" .. n))
        end
    end
]]

local EDITOR_SHOW = [[
    owner:SetAttribute("xiv-editor", true)
    if owner:GetAttribute("state-xivguard") == "idle" then
        return
    end
    for n = 1, owner:GetAttribute("xiv-keys") or 0 do
        if owner:GetAttribute("xiv-trigger-" .. n) then
            owner:ClearBinding(owner:GetAttribute("xiv-key-" .. n))
        end
    end
]]

local EDITOR_HIDE = [[
    owner:SetAttribute("xiv-editor", false)
    if owner:GetAttribute("state-xivguard") == "idle" then
        return
    end
    for n = 1, owner:GetAttribute("xiv-keys") or 0 do
        if owner:GetAttribute("xiv-trigger-" .. n) then
            owner:SetBindingClick(true, owner:GetAttribute("xiv-key-" .. n), owner:GetAttribute("xiv-click-" .. n))
        end
    end
]]

local BAR_SHOW = [[
    for n = 1, owner:GetAttribute("xiv-keys") do
        local key = owner:GetAttribute("xiv-key-" .. n)
        local command = owner:GetAttribute("xiv-cmd-" .. n)
        if command then
            owner:SetBinding(true, key, command)
        else
            owner:SetBindingClick(true, key, owner:GetAttribute("xiv-click-" .. n))
        end
    end
]]

local BAR_HIDE = [[
    owner:ClearBindings()
]]

local TRIGGER_CORE = [[
    local side, down = ...
    local other = side == "L" and "R" or "L"
    local h = self
    h:SetAttribute("xiv-press", side .. (down and " down" or " up"))
    local pad = GetGamePadState()
    local held = pad and pad.buttons
    local lt = held and held[h:GetAttribute("xiv-lt-index") or 0] and true or false
    local rt = held and held[h:GetAttribute("xiv-rt-index") or 0] and true or false
    if side == "L" then
        lt = down and true or false
    else
        rt = down and true or false
    end
    local otherHeld = (side == "L" and rt) or (side == "R" and lt)
    local activation = h:GetAttribute("xiv-activation") or "hold"
    local wx = h:GetAttribute("xiv-wxhb") == 1
    local lr = h:GetAttribute("xiv-lrbar") == 1
    local cur = h:GetAttribute("xiv-mode") or "none"
    local latch = h:GetAttribute("xiv-latch")
    local nextMode = cur
    if down then
        h:SetAttribute("xiv-used-" .. side, nil)
        h:SetAttribute("xiv-held-" .. side, 0)
        h:SetAttribute("xiv-waslatched-" .. side, latch == side and 1 or nil)
        if not otherHeld then
            h:SetAttribute("xiv-first", side)
        end
        if otherHeld then
            if lr then
                nextMode = other .. side
                h:SetAttribute("xiv-used-L", 1)
                h:SetAttribute("xiv-used-R", 1)
                h:SetAttribute("xiv-armed-L", nil)
                h:SetAttribute("xiv-armed-R", nil)
            end
        elseif wx and (h:GetAttribute("xiv-armed-" .. side) or 0) > 0 then
            nextMode = "WX" .. side
            latch = nil
            h:SetAttribute("xiv-armed-" .. side, nil)
            h:SetAttribute("xiv-wxpress-" .. side, 1)
        elseif activation == "toggle" then
            if latch == side then
                latch = nil
                nextMode = "none"
            else
                latch = side
                nextMode = side
            end
        else
            if latch and latch ~= side then
                latch = nil
            end
            nextMode = side
        end
        h:SetAttribute("state-xivtick", "tick")
    else
        local used = h:GetAttribute("xiv-used-" .. side) == 1
            or (h:GetAttribute("xiv-held-" .. side) or 0) >= (h:GetAttribute("xiv-holdticks") or 3)
        if h:GetAttribute("xiv-first") == side then
            h:SetAttribute("xiv-first", otherHeld and other or nil)
        end
        local wxPress = h:GetAttribute("xiv-wxpress-" .. side) == 1
        h:SetAttribute("xiv-wxpress-" .. side, nil)
        local fallback = otherHeld and other or "none"
        if cur == "LR" or cur == "RL" then
            nextMode = activation == "toggle" and "none" or fallback
        elseif cur == "WX" .. side then
            nextMode = fallback
            latch = nil
        elseif activation == "toggle" then
            nextMode = cur
        elseif activation == "mixed" then
            if h:GetAttribute("xiv-waslatched-" .. side) == 1 then
                latch = nil
                nextMode = fallback
            elseif not used and not otherHeld then
                latch = side
                nextMode = side
            else
                nextMode = fallback
            end
        else
            nextMode = fallback
        end
        if wx and not used and not otherHeld and not wxPress then
            h:SetAttribute("xiv-armed-" .. side, h:GetAttribute("xiv-dtticks") or 2)
            h:SetAttribute("state-xivtick", "tick")
        end
        if nextMode == "none" and latch then
            nextMode = latch
        end
    end
    h:SetAttribute("xiv-latch", latch)
    if nextMode ~= cur then
        h:SetAttribute("xiv-mode", nextMode)
        h:RunAttribute("xiv-apply")
    end
]]

local TRIGGER = [[
    owner:RunAttribute("xiv-trigger", self:GetAttribute("xiv-side"), down)
]]

local PICK_ON = [[
    local l1 = ...
    local layer = self:GetAttribute("xiv-layer") == 1 and l1 and 1 or nil
    self:SetAttribute("xiv-picked", layer)
    self:SetAttribute("xiv-layer-on", layer)
    self:SetAttribute("xiv-r1-ticks", 0)
    self:SetAttribute("xiv-r1-lost", nil)
    self:SetAttribute("xiv-l1-ours", nil)
    self:SetAttribute("xiv-mode", "PICK")
    self:RunAttribute("xiv-apply")
    self:SetAttribute("state-xivtick", "tick")
]]

local OPEN_LAYER = [[
    if self:GetAttribute("xiv-mode") ~= "PICK" then
        self:RunAttribute("xiv-pick-on", true)
    end
]]

local SETKEY = [[
    local h = owner
    if h:GetAttribute("xiv-setchange") ~= 1 then
        return
    end
    local cur = h:GetAttribute("xiv-mode") or "none"
    local pad = GetGamePadState()
    local held = pad and pad.buttons
    local lt = held and held[h:GetAttribute("xiv-lt-index") or 0]
    local rt = held and held[h:GetAttribute("xiv-rt-index") or 0]
    local editing = h:GetAttribute("xiv-editing") == 1 and not PlayerInCombat()
    if cur ~= "PICK" and (lt or rt) and not editing and h:GetAttribute("xiv-target-cycle") == 1 then
        self:SetAttribute("useOnKeyDown", true)
        self:SetAttribute("macrotext", h:GetAttribute("xiv-target-next"))
        self:SetAttribute("type", down and "macro" or nil)
        return
    end
    self:SetAttribute("useOnKeyDown", false)
    self:SetAttribute("type", nil)
    if down then
        if cur ~= "PICK" then
            local l1 = held and held[h:GetAttribute("xiv-l1-index") or 0]
            h:RunAttribute("xiv-pick-on", l1)
            if l1 and h:GetAttribute("xiv-consume") then
                self:SetAttribute("useOnKeyDown", true)
                self:SetAttribute("macrotext", h:GetAttribute("xiv-consume"))
                self:SetAttribute("type", "macro")
            end
        end
        return
    end
    if cur ~= "PICK" then
        return
    end
    local tap = not h:GetAttribute("xiv-picked")
        and (h:GetAttribute("xiv-r1-ticks") or 0) < (h:GetAttribute("xiv-holdticks") or 3)
    if tap and not (lt or rt) and not editing and h:GetAttribute("xiv-r1-step") ~= 1 then
        self:SetAttribute("macrotext", h:GetAttribute("xiv-r1-tap"))
        self:SetAttribute("type", "macro")
    elseif tap then
        h:RunAttribute("xiv-step", 1)
    end
    h:RunAttribute("xiv-unpick", lt, rt)
]]

local STEP = [[
    local step = ...
    local list = "all"
    if PlayerInCombat() then
        if self:GetAttribute("xiv-drawn-custom") == 1 then
            list = "drawn"
        end
    elseif self:GetAttribute("xiv-sheathed-custom") == 1 then
        list = "sheathed"
    end
    local prefix = "xiv-cycle-" .. list .. "-"
    local count = self:GetAttribute(prefix .. "n") or 0
    if count == 0 then
        return
    end

    local form = self:GetAttribute("xiv-formset") or 0
    local current = form > 0 and form or (self:GetAttribute("xiv-set") or 1)
    local nextSet = self:GetAttribute(prefix .. (step > 0 and 1 or count))
    for i = 1, count do
        if self:GetAttribute(prefix .. i) == current then
            nextSet = self:GetAttribute(prefix .. ((i - 1 + step) % count + 1))
        end
    end
    self:SetAttribute("xiv-formset", 0)
    self:SetAttribute("xiv-set", nextSet)
]]

local STEP_KEY = [[
    if not down then
        return
    end
    owner:RunAttribute("xiv-step", self:GetAttribute("xiv-step"))
    local mode = owner:GetAttribute("xiv-mode")
    if mode == "L" or mode == "R" then
        owner:RunAttribute("xiv-apply")
    end
]]

local UNPICK = [[
    local lt, rt = ...
    local both = self:GetAttribute("xiv-first") == "R" and "RL" or "LR"
    local nextMode = (lt and rt and self:GetAttribute("xiv-lrbar") == 1 and both) or (lt and "L") or (rt and "R")
        or self:GetAttribute("xiv-latch") or "none"
    self:SetAttribute("xiv-layer-on", nil)
    self:SetAttribute("xiv-l1-ours", nil)
    self:SetAttribute("xiv-mode", nextMode)
    self:RunAttribute("xiv-apply")
]]

local LAYER_KEY = [[
    local h = owner
    h:SetAttribute("xiv-l1-ours", down and 1 or 0)
    if h:GetAttribute("xiv-mode") ~= "PICK" then
        return false
    end
    local layer = down and h:GetAttribute("xiv-layer") == 1 and 1 or nil
    if layer ~= h:GetAttribute("xiv-layer-on") then
        h:SetAttribute("xiv-layer-on", layer)
        if layer then
            h:SetAttribute("xiv-picked", 1)
        end
        h:RunAttribute("xiv-apply")
    end
    return false
]]

local PICK = [[
    if not down then
        return
    end
    owner:SetAttribute("xiv-picked", 1)
    owner:SetAttribute("xiv-formset", 0)
    owner:SetAttribute("xiv-set", self:GetAttribute("xiv-pick"))
]]

local PRESS = [[
    if down then
        owner:SetAttribute("xiv-used-L", 1)
        owner:SetAttribute("xiv-used-R", 1)
        owner:RunAttribute("xiv-sync")
        local remap = nil
        local unit = nil
        local action = self:GetAttribute("action")
        if action then
            local kind, id = GetActionInfo(action)
            local dispels = owner:GetFrameRef("xiv-dispels")
            local group = kind == "spell" and not self:GetAttribute("unit") and dispels:GetAttribute("xiv-spell-" .. id)
            if group then
                unit = dispels:RunAttribute("xiv-pick", group)
            end
            if kind == "spell" and owner:GetAttribute("xiv-attackhold") == 1 and owner:GetAttribute("xiv-hold-" .. id) then
                remap = owner:GetAttribute("xiv-hold-" .. id)
            elseif kind == "spell" and (unit == nil or unit == "target") and owner:GetAttribute("xiv-autoattack") == 1
                and not owner:GetAttribute("xiv-calm-" .. id) and IsSpellHarmful(id)
                and SecureCmdOptionParse("[@target,harm,nodead,nostealth] 1; 0") == "1" then
                remap = "xivharm"
                owner:GetFrameRef("xiv-cast"):SetAttribute("action", action)
            end
        end
        local mode = owner:GetAttribute("xiv-mode")
        local message = nil
        if owner:GetAttribute("xiv-wxonce") == 1 and (mode == "WXL" or mode == "WXR") then
            message = mode
        end
        if unit then
            self:SetAttribute("unit", unit)
            self:SetAttribute("xiv-aimed", 1)
            return remap, message or "aimed"
        end
        return remap, message
    end
]]

local PRESS_AFTER = [[
    if self:GetAttribute("xiv-aimed") then
        self:SetAttribute("xiv-aimed", nil)
        self:SetAttribute("unit", nil)
    end
    local h = owner
    if h:GetAttribute("xiv-mode") ~= message then
        return
    end
    local side = message == "WXL" and "L" or "R"
    local pad = GetGamePadState()
    local held = pad and pad.buttons
    local index = h:GetAttribute(side == "L" and "xiv-lt-index" or "xiv-rt-index") or 0
    local nextMode = h:GetAttribute("xiv-latch") or "none"
    if held and held[index] then
        nextMode = side
    end
    h:SetAttribute("xiv-wxpress-" .. side, nil)
    h:SetAttribute("xiv-mode", nextMode)
    h:RunAttribute("xiv-apply")
]]

local function say(text)
    xiv.say(tr("Cross hotbar: %1", text))
end

function crossbar.store()
    local db = xiv.charDB()
    if type(db.crossbar) ~= "table" then
        db.crossbar = {}
    end
    return db.crossbar
end

local function call(fn, ...)
    if type(fn) ~= "function" then
        return nil
    end
    local ok, a, b, c, d = pcall(fn, ...)
    if not ok then
        return nil
    end
    return a, b, c, d
end

local function nativeFirst()
    local api = rawget(_G, "C_GamepadUI")
    local first = api and call(api.GetFirstGamepadActionStorageSlotIndex)
    if type(first) == "number" and not xiv.isSecret(first) and first > 0 then
        return first
    end
    return nil
end

local function spareSlots(first)
    local list = {}
    for _, range in ipairs(crossbar.KEYBOARD) do
        for action = range[1], range[2] do
            if not first or action < first or action >= first + crossbar.NATIVE_SPAN then
                list[#list + 1] = action
            end
        end
    end
    return list
end

function crossbar.layout()
    local first = nativeFirst()
    local spare = spareSlots(first)
    local taken = 0
    local map = { native = first, sets = {}, extra = {} }
    for set = 1, crossbar.SETS do
        map.sets[set] = {}
        for _, side in ipairs(crossbar.SIDES) do
            map.sets[set][side] = {}
            for index = 1, crossbar.SLOTS do
                if first and set <= crossbar.NATIVE_SETS then
                    map.sets[set][side][index] = first + crossbar.NATIVE_PAGE * (set - 1) + crossbar.NATIVE_OFFSET[side]
                        + crossbar.NATIVE_ORDER[index]
                else
                    taken = taken + 1
                    map.sets[set][side][index] = spare[taken]
                end
            end
        end
    end
    for bar = 1, crossbar.EXTRA do
        map.extra[bar] = {}
        for index = 1, crossbar.SLOTS do
            if first then
                map.extra[bar][index] = first + crossbar.NATIVE_PAGE * (bar - 1) + crossbar.NATIVE_OFFSET.B
                    + crossbar.NATIVE_ORDER[index]
            else
                taken = taken + 1
                map.extra[bar][index] = spare[taken]
            end
        end
    end
    return map
end

function crossbar.slotMap()
    if not crossbar.map then
        crossbar.map = crossbar.layout()
    end
    return crossbar.map
end

function crossbar.slotFor(set, side, index)
    local sets = crossbar.slotMap().sets
    return sets[set] and sets[set][side] and sets[set][side][index]
end

function crossbar.extraSlot(bar, index)
    local extra = crossbar.slotMap().extra[bar]
    return extra and extra[index]
end

function crossbar.parseRoute(value, fallback)
    local step, cycleSide = crossbar.cycleRoute(value)
    if step then
        return (crossbar.baseSet() - 1 + step) % crossbar.SETS + 1, cycleSide
    end
    local text = tostring(value or "")
    local bar = tonumber(string.match(text, "^X(%d)$"))
    if bar and bar >= 1 and bar <= crossbar.EXTRA then
        return "X", bar
    end
    local set, side = string.match(text, "^(%d)([LR])$")
    set = tonumber(set)
    if set and set >= 1 and set <= crossbar.SETS then
        return set, side
    end
    if fallback then
        return crossbar.parseRoute(fallback)
    end
    return 1, "L"
end

function crossbar.routeTag(mode)
    if mode == "WXL" then
        return "wxl"
    end
    if mode == "WXR" then
        return "wxr"
    end
    if mode == "LR" then
        return "lr"
    end
    if mode == "RL" then
        return "rl"
    end
    return nil
end

function crossbar.cycleRoute(value)
    local direction, side = string.match(tostring(value or ""), "^([UD])([LR])$")
    if not direction then
        return nil, nil
    end
    return direction == "U" and 1 or -1, side
end

function crossbar.route(tag)
    return crossbar.parseRoute(xiv.setting(crossbar.ROUTES[tag]), crossbar.ROUTE_DEFAULTS[tag])
end

function crossbar.routeSlot(tag, index)
    local set, side = crossbar.route(tag)
    if set == "X" then
        return crossbar.extraSlot(side, index)
    end
    return crossbar.slotFor(set, side, index)
end

function crossbar.holdsAction(action)
    if not action then
        return false
    end
    local api = rawget(_G, "C_ActionBar")
    local has = api and call(api.HasAction, action)
    if has == nil then
        has = call(rawget(_G, "HasAction"), action)
    end
    return has and not xiv.isSecret(has) and true or false
end

function crossbar.hasAction(action)
    return crossbar.holdsAction(action) or action ~= nil and xiv.OwnActions.at(action) ~= nil
end

function crossbar.pickupEntry(entry)
    if type(entry) ~= "table" then
        return
    end
    if entry.kind == "spell" then
        if C_Spell and C_Spell.PickupSpell then
            call(C_Spell.PickupSpell, entry.id)
        else
            call(rawget(_G, "PickupSpell"), entry.id)
        end
    elseif entry.kind == "item" then
        if C_Item and C_Item.PickupItem then
            call(C_Item.PickupItem, entry.id)
        else
            call(rawget(_G, "PickupItem"), entry.id)
        end
    elseif entry.kind == "macro" then
        call(rawget(_G, "PickupMacro"), entry.id)
    end
end

function crossbar.place(action)
    local place = rawget(_G, "PlaceAction")
    local api = rawget(_G, "C_ActionBar")
    if type(place) == "function" then
        call(place, action)
    elseif api then
        call(api.PutActionInSlot, action)
    end
    xiv.OwnActions.displace(action)
end

function crossbar.pickup(action)
    call(rawget(_G, "PickupAction"), action)
end

function crossbar.migrate()
    local store = crossbar.store()
    if store.moved or type(store.sets) ~= "table" or InCombatLockdown() or GetCursorInfo() then
        return false
    end
    local placed, kept = 0, 0
    for set, sides in pairs(store.sets) do
        if type(sides) == "table" then
            for side, slots in pairs(sides) do
                if type(slots) == "table" then
                    for index, entry in pairs(slots) do
                        local action = crossbar.slotFor(set, side, index)
                        if action and type(entry) == "table" then
                            if crossbar.hasAction(action) then
                                kept = kept + 1
                            else
                                crossbar.pickupEntry(entry)
                                if GetCursorInfo() then
                                    crossbar.place(action)
                                    ClearCursor()
                                    placed = placed + 1
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    store.moved = true
    if placed > 0 or kept > 0 then
        say(tr("Abilities moved from the old test bar onto your hotbars: %1. Slots left alone because they already held"
            .. " something: %2.", placed, kept))
    end
    crossbar.notify()
    return true
end

function crossbar.state()
    local header = crossbar.header
    if not header then
        return { mode = "none", set = crossbar.store().set or 1, form = 0 }
    end
    return {
        first = header:GetAttribute("xiv-first"),
        mode = header:GetAttribute("xiv-mode") or "none",
        set = header:GetAttribute("xiv-set") or 1,
        form = header:GetAttribute("xiv-formset") or 0,
        latch = header:GetAttribute("xiv-latch"),
        window = header:GetAttribute("xiv-window") == 1,
    }
end

function crossbar.baseSet()
    local state = crossbar.state()
    if state.form > 0 then
        return state.form
    end
    return state.set
end

function crossbar.onChange(fn)
    crossbar.listeners[#crossbar.listeners + 1] = fn
end

function crossbar.notify()
    for _, fn in ipairs(crossbar.listeners) do
        pcall(fn)
    end
end

local function sideHeld(state, side)
    local index = xiv.Pad.index(side == "L" and xiv.Pad.LEFT_TRIGGER or xiv.Pad.RIGHT_TRIGGER)
    return index and state.buttons[index] and true or false
end

local function stuckSides(mode)
    local state = C_GamePad.GetDeviceMappedState()
    if not state then
        return nil
    end
    local lt, rt = sideHeld(state, "L"), sideHeld(state, "R")
    if mode == "L" or mode == "WXL" then
        return not lt
    end
    if mode == "R" or mode == "WXR" then
        return not rt
    end
    return not lt and not rt
end

local function lostKeys(header, mode)
    local fight = InCombatLockdown()
    if header:GetAttribute("xiv-editing") == 1 and not fight then
        return ""
    end
    if header:GetAttribute("xiv-window") == 1 and not fight then
        return ""
    end
    local first = 1
    if (mode == "WXL" or mode == "WXR") and header:GetAttribute("xiv-wx8") ~= 1 then
        first = 5
    end
    local lost = {}
    for i = first, header:GetAttribute("xiv-nkeys") or 0 do
        local key = header:GetAttribute("xiv-key-" .. i .. "-1")
        local action = GetBindingAction(key, true)
        if action ~= "CLICK XIVForeverPress" .. i .. ":LeftButton" then
            lost[#lost + 1] = key .. ">" .. action
        end
    end
    return table.concat(lost, " ")
end

local function watchStuck(self, elapsed)
    crossbar.watchClock = crossbar.watchClock + elapsed
    if crossbar.watchClock < crossbar.WATCH_EVERY then
        return
    end
    crossbar.watchClock = 0
    local header = crossbar.header
    local mode = header:GetAttribute("xiv-mode") or "none"
    if mode == "none" or mode == "PICK" or mode == header:GetAttribute("xiv-latch") then
        self:Hide()
        return
    end
    local lost = lostKeys(header, mode)
    if lost ~= crossbar.lostText then
        crossbar.lostText = lost
        xiv.Log.add("lost", mode .. " " .. lost)
    end
    if not stuckSides(mode) then
        crossbar.stuckSince = nil
        return
    end
    local now = GetTime()
    crossbar.stuckSince = crossbar.stuckSince or now
    if crossbar.stuckLogged or now - crossbar.stuckSince < crossbar.STUCK_AFTER then
        return
    end
    crossbar.stuckLogged = true
    xiv.Log.add("stuck", mode .. " " .. xiv.Log.held() .. " " .. xiv.Log.mods()
        .. " LT>" .. GetBindingAction(xiv.Pad.LEFT_TRIGGER, true) .. " RT>" .. GetBindingAction(xiv.Pad.RIGHT_TRIGGER, true)
        .. " lt#" .. tostring(header:GetAttribute("xiv-lt-index")) .. " rt#" .. tostring(header:GetAttribute("xiv-rt-index"))
        .. " window=" .. tostring(header:GetAttribute("xiv-window")) .. " fight=" .. tostring(InCombatLockdown()))
    if not InCombatLockdown() then
        SecureHandlerExecute(header, crossbar.UNSTICK)
    end
end

crossbar.watcher = CreateFrame("Frame")
crossbar.watcher:Hide()
crossbar.watcher:SetScript("OnUpdate", watchStuck)

local function nativeBar()
    local frame = rawget(_G, "GamepadMainActionBarFrame")
    local unit = frame and frame.PageUnit
    if type(unit) ~= "table" or type(unit.actionBars) ~= "table" then
        return "-"
    end
    for name, bar in pairs(unit.actionBars) do
        if bar == unit.activeBar then
            return name
        end
    end
    return "other"
end

local function logAttribute(name, value)
    if name == "xiv-press" or name == "xiv-mode" then
        xiv.Log.add(name, tostring(value) .. " " .. xiv.Log.held() .. " " .. xiv.Log.mods() .. " game bar " .. nativeBar())
        return
    end
    xiv.Log.add(name, value)
end

local function onAttribute(_, name, value)
    if not crossbar.WATCHED[name] then
        return
    end
    logAttribute(name, value)
    if name == "xiv-mode" and value ~= "none" and value ~= "PICK" then
        crossbar.stuckSince, crossbar.stuckLogged, crossbar.watchClock = nil, false, 0
        crossbar.lostText = ""
        crossbar.watcher:Show()
    end
    if name == "xiv-set" and type(value) == "number" and value ~= crossbar.store().set then
        crossbar.store().set = value
        xiv.Sounds.fire(xiv.Sounds.byKey.hotbarSet)
    end
    if crossbar.debug then
        say(name .. " = " .. tostring(value))
    end
    if name ~= "xiv-press" then
        crossbar.notify()
    end
end

local function makeButton(name, parent, snippet, after)
    local button = CreateFrame("Button", name, parent, "SecureActionButtonTemplate")
    button:RegisterForClicks("AnyDown", "AnyUp")
    SecureHandlerWrapScript(button, "OnClick", parent, snippet, after)
    return button
end

local function logUse(self, button, down)
    if down then
        xiv.Log.add("use", self:GetName() .. " " .. tostring(button) .. " action " .. tostring(self:GetAttribute("action")) .. " " .. xiv.Log.held())
    end
end

function crossbar.stopGameAim(_, _, down)
    if down and GamepadMode.IsTargetingModifierDown() then
        C_GamepadTargeting.Disable()
    end
end

function crossbar.build()
    if crossbar.built then
        return true
    end
    if InCombatLockdown() then
        return false
    end
    local header = CreateFrame("Frame", "XIVForeverCrossbar", UIParent, "SecureHandlerStateTemplate")
    header:SetSize(1, 1)
    header:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -10, 10)
    header:SetAttribute("xiv-apply", APPLY)
    header:SetAttribute("xiv-trigger", TRIGGER_CORE)
    header:SetAttribute("xiv-sync", SYNC)
    header:SetAttribute("xiv-unpick", UNPICK)
    header:SetAttribute("xiv-pick-on", PICK_ON)
    header:SetAttribute("xiv-step", STEP)
    header:SetAttribute("_onstate-xivtick", TICK)
    header:SetAttribute("_onstate-xivform", FORM)
    header:SetAttribute("_onstate-xivmods", MODS)
    header:SetAttribute("_onstate-xivfight", FIGHT)
    header:SetAttribute("xiv-mode", "none")
    header:SetAttribute("xiv-mods", "none")
    header:SetAttribute("xiv-set", crossbar.store().set or 1)
    header:SetAttribute("xiv-formset", 0)
    header:SetAttribute("xiv-hold-" .. crossbar.ATTACK, "xivattack")
    header:SetAttribute("xiv-hold-" .. crossbar.SHOOT, "xivshoot")
    header:SetAttribute("xiv-calm-" .. crossbar.ATTACK, 1)
    header:SetAttribute("xiv-calm-" .. crossbar.SHOOT, 1)
    header:SetAttribute("xiv-calm-" .. crossbar.AUTO_SHOT, 1)
    for _, id in ipairs(crossbar.CALM) do
        header:SetAttribute("xiv-calm-" .. id, 1)
    end
    crossbar.header = header
    local cast = CreateFrame("Button", "XIVForeverCast", header, "SecureActionButtonTemplate")
    cast:RegisterForClicks("AnyDown", "AnyUp")
    cast:SetAttribute("type", "action")
    cast:SetAttribute("useOnKeyDown", true)
    cast:SetAttribute("checkselfcast", true)
    cast:SetAttribute("checkfocuscast", true)
    cast:SetAttribute("checkmouseovercast", true)
    cast:HookScript("OnClick", logUse)
    header:SetFrameRef("xiv-cast", cast)
    for index = 1, crossbar.SLOTS do
        local press = makeButton("XIVForeverPress" .. index, header, PRESS, PRESS_AFTER)
        press:SetAttribute("*type-xivharm", "macro")
        press:SetAttribute("*macrotext-xivharm", crossbar.START_ATTACK .. crossbar.CAST_CLICK)
        press:SetAttribute("*type-xivattack", "macro")
        press:SetAttribute("*macrotext-xivattack", crossbar.START_ATTACK)
        press:SetAttribute("*type-xivshoot", "macro")
        press:SetAttribute("*macrotext-xivshoot", "/cast !" .. (C_Spell.GetSpellName(crossbar.SHOOT) or "Shoot"))
        press:SetAttribute("type", "action")
        press:SetAttribute("useOnKeyDown", true)
        press:SetAttribute("checkselfcast", true)
        press:SetAttribute("checkfocuscast", true)
        press:SetAttribute("checkmouseovercast", true)
        header:SetFrameRef("xiv-press-" .. index, press)
        press:HookScript("OnClick", logUse)
        local pick = makeButton("XIVForeverPick" .. index, header, PICK)
        pick:SetAttribute("xiv-pick", crossbar.PICK[index])
    end
    for _, side in ipairs(crossbar.SIDES) do
        local trigger = makeButton("XIVForeverTrigger" .. side, header, TRIGGER)
        trigger:SetAttribute("xiv-side", side)
    end
    local setKey = makeButton("XIVForeverSetKey", header, SETKEY)
    setKey:SetAttribute("useOnKeyDown", false)
    setKey:HookScript("OnClick", crossbar.stopGameAim)
    makeButton("XIVForeverLayerKey", header, LAYER_KEY)
    for _, step in ipairs(crossbar.STEPS) do
        local button = makeButton(step.name, header, STEP_KEY)
        button:SetAttribute("xiv-step", step.step)
    end
    RegisterStateDriver(header, "xivtick", "idle")
    RegisterStateDriver(header, "xivfight", "[combat] 1; 0")
    local guard = CreateFrame("Frame", "XIVForeverGuard", header, "SecureHandlerStateTemplate")
    guard:SetAttribute("_onstate-xivguard", GUARD)
    guard:SetAttribute("xiv-lend", LEND)
    RegisterStateDriver(guard, "xivguard", "[combat] watch; idle")
    crossbar.guard = guard
    for index, game in ipairs(crossbar.GAME_BARS) do
        local owner = CreateFrame("Frame", game.owner, UIParent, "SecureHandlerBaseTemplate")
        owner:SetAttribute("xiv-keys", 0)
        crossbar.barOwners[index] = owner
    end
    header:HookScript("OnAttributeChanged", onAttribute)
    SecureHandlerSetFrameRef(xiv.Keybinds.select, "xiv-crossbar", header)
    xiv.Dispels.build(header)
    xiv.Combos.build()
    crossbar.built = true
    return true
end

function crossbar.opensLayer()
    local header = crossbar.header
    return crossbar.enabled and header:GetAttribute("xiv-setchange") == 1 and header:GetAttribute("xiv-layer") == 1
end

function crossbar.openLayer()
    crossbar.header:Execute(OPEN_LAYER)
end

function crossbar.setHasAction(set)
    for _, side in ipairs(crossbar.SIDES) do
        for index = 1, crossbar.SLOTS do
            if crossbar.hasAction(crossbar.slotFor(set, side, index)) then
                return true
            end
        end
    end
    return false
end

function crossbar.ticked(key)
    local ticked = {}
    for digit in tostring(xiv.setting(key) or ""):gmatch("%d") do
        ticked[tonumber(digit)] = true
    end
    return ticked
end

local function writeCycle(header, list, sets)
    for index, set in ipairs(sets) do
        header:SetAttribute("xiv-cycle-" .. list .. "-" .. index, set)
    end
    for index = #sets + 1, crossbar.SETS do
        header:SetAttribute("xiv-cycle-" .. list .. "-" .. index, nil)
    end
    header:SetAttribute("xiv-cycle-" .. list .. "-n", #sets)
end

function crossbar.configureCycle()
    local header = crossbar.header
    if not header or InCombatLockdown() then
        return false
    end
    local drawn = crossbar.ticked("xhbDrawnSets")
    local sheathed = crossbar.ticked("xhbSheathedSets")
    local lists = { all = {}, drawn = {}, sheathed = {} }
    for set = 1, crossbar.SETS do
        if crossbar.setHasAction(set) then
            lists.all[#lists.all + 1] = set
            if drawn[set] then
                lists.drawn[#lists.drawn + 1] = set
            end
            if sheathed[set] then
                lists.sheathed[#lists.sheathed + 1] = set
            end
        end
    end
    for list, sets in pairs(lists) do
        writeCycle(header, list, sets)
    end
    return true
end

function crossbar.tapMacro()
    local action = GetBindingAction(xiv.Pad.SET_KEY)
    local mapped = crossbar.TAP_MACROS[action]
    if mapped then
        return xiv.Keybinds.cycle(mapped)
    end
    local target, button = string.match(action, "^CLICK (.+):(.+)$")
    if target then
        return "/click " .. target .. " " .. button
    end
    return xiv.Keybinds.cycle(crossbar.TAP_DEFAULT)
end

function crossbar.tapFor(action)
    if not action or action.key == "setNext" then
        return crossbar.tapMacro()
    end
    xiv.Keybinds.prepare(action)
    return xiv.Controls.tapText(action) or crossbar.tapMacro()
end

crossbar.CYCLES = { nextEnemy = true, prevEnemy = true }

function crossbar.cyclesOnSetKey()
    if not xiv.setting("xhbTargetCycle") then
        return false
    end
    for _, entry in ipairs(xiv.Controls.generic(xiv.Controls.TRIGGER)) do
        if entry.action.key == "nextEnemy" and entry.key == xiv.Pad.SET_KEY then
            return true
        end
    end
    return false
end

function crossbar.triggerChords()
    local list = {}
    local cycle = xiv.setting("xhbTargetCycle")
    for _, entry in ipairs(xiv.Controls.generic(xiv.Controls.TRIGGER)) do
        local cycles = crossbar.CYCLES[entry.action.key]
        local onSetKey = entry.action.key == "nextEnemy" and entry.key == xiv.Pad.SET_KEY
        if not onSetKey and (cycle or not cycles) then
            list[#list + 1] = entry
        end
    end
    return list
end

function crossbar.consumeMacro()
    local bar = GamepadMainActionBarFrame.PageUnit.actionBars.shortcutsBar
    return "/click " .. bar.dpadLeftButton:GetName()
end

function crossbar.configure()
    local header = crossbar.header
    if not header or InCombatLockdown() then
        return false
    end
    local activation = xiv.setting("xhbActivation")
    if activation ~= "hold" and activation ~= "toggle" and activation ~= "mixed" then
        activation = "hold"
    end
    header:SetAttribute("xiv-activation", activation)
    header:SetAttribute("xiv-wxhb", (xiv.setting("xhbWX") and activation == "hold") and 1 or 0)
    header:SetAttribute("xiv-wx8", xiv.setting("xhbWX8") and 1 or 0)
    header:SetAttribute("xiv-wxonce", xiv.setting("xhbWXOnce") and 1 or 0)
    header:SetAttribute("xiv-lrbar", (xiv.setting("xhbLR") and activation ~= "toggle") and 1 or 0)
    header:SetAttribute("xiv-setchange", xiv.setting("xhbSetChange") and 1 or 0)
    local tap = xiv.Controls.tapOf(xiv.Pad.SET_KEY)
    header:SetAttribute("xiv-r1-step", (tap and tap.key == "setNext") and 1 or 0)
    header:SetAttribute("xiv-r1-tap", crossbar.tapFor(tap))
    header:SetAttribute("xiv-target-cycle", crossbar.cyclesOnSetKey() and 1 or 0)
    header:SetAttribute("xiv-target-next", xiv.Keybinds.cycle(crossbar.TAP_DEFAULT))
    header:SetAttribute("xiv-autoattack", xiv.setting("xhbAutoAttack") and 1 or 0)
    header:SetAttribute("xiv-attackhold", xiv.setting("xhbAttackHold") and 1 or 0)
    local ticks = tonumber(xiv.setting("xhbTapTicks")) or 2
    header:SetAttribute("xiv-dtticks", math.max(2, math.min(5, math.floor(ticks))))
    header:SetAttribute("xiv-holdticks", crossbar.HOLD_TICKS)
    crossbar.map = crossbar.layout()
    for set = 1, crossbar.SETS do
        for _, side in ipairs(crossbar.SIDES) do
            for index = 1, crossbar.SLOTS do
                header:SetAttribute("xiv-slot-" .. set .. side .. "-" .. index, crossbar.slotFor(set, side, index))
            end
        end
    end
    for _, mode in ipairs(crossbar.ROUTED) do
        local tag = crossbar.routeTag(mode)
        local step, side = crossbar.cycleRoute(xiv.setting(crossbar.ROUTES[tag]))
        header:SetAttribute("xiv-ex-" .. mode .. "-cycle", step)
        header:SetAttribute("xiv-ex-" .. mode .. "-side", side)
        for index = 1, crossbar.SLOTS do
            header:SetAttribute("xiv-ex-" .. mode .. "-" .. index, crossbar.routeSlot(tag, index))
        end
    end
    header:SetAttribute("xiv-autoswitch", xiv.setting("xhbAutoSwitch") and 1 or 0)
    header:SetAttribute("xiv-drawn-custom", xiv.setting("xhbDrawnCustom") and 1 or 0)
    header:SetAttribute("xiv-sheathed-custom", xiv.setting("xhbSheathedCustom") and 1 or 0)
    crossbar.configureCycle()
    xiv.Dispels.apply()
    xiv.Combos.apply()
    xiv.Pad.forget()
    header:SetAttribute("xiv-lt-index", xiv.Pad.index(xiv.Pad.LEFT_TRIGGER) or 0)
    header:SetAttribute("xiv-rt-index", xiv.Pad.index(xiv.Pad.RIGHT_TRIGGER) or 0)
    header:SetAttribute("xiv-r1-index", xiv.Pad.index(xiv.Pad.SET_KEY) or 0)
    header:SetAttribute("xiv-l1-index", xiv.Pad.index(xiv.Keybinds.LAYER_MOD) or 0)
    header:SetAttribute("xiv-layer", xiv.Keybinds.layerOn() and 1 or 0)
    local modKeys = xiv.Pad.variants(xiv.Keybinds.LAYER_MOD)
    for v, name in ipairs(modKeys) do
        header:SetAttribute("xiv-mod-key-" .. v, name)
    end
    header:SetAttribute("xiv-nmod", #modKeys)
    header:SetAttribute("xiv-consume", crossbar.consumeMacro())
    local nlayer = 0
    for _, entry in ipairs(xiv.Controls.generic(xiv.Controls.LAYER)) do
        local kind, target = xiv.Keybinds.prepare(entry.action)
        if kind then
            nlayer = nlayer + 1
            header:SetAttribute("xiv-layer-key-" .. nlayer, entry.key)
            header:SetAttribute("xiv-layer-cmd-" .. nlayer, kind == "command" and target or nil)
            header:SetAttribute("xiv-layer-click-" .. nlayer, kind == "click" and target or nil)
        end
    end
    header:SetAttribute("xiv-nlayer", nlayer)
    local ntc = 0
    for _, entry in ipairs(crossbar.triggerChords()) do
        local kind, target = xiv.Keybinds.prepare(entry.action)
        if kind then
            for _, key in ipairs(xiv.Pad.variants(entry.key)) do
                ntc = ntc + 1
                header:SetAttribute("xiv-tc-key-" .. ntc, key)
                header:SetAttribute("xiv-tc-cmd-" .. ntc, kind == "command" and target or nil)
                header:SetAttribute("xiv-tc-click-" .. ntc, kind == "click" and target or nil)
            end
        end
    end
    header:SetAttribute("xiv-ntc", ntc)
    local duty = xiv.Pad.variants(xiv.Pad.DUTY_KEY)
    for v, name in ipairs(duty) do
        header:SetAttribute("xiv-duty-key-" .. v, name)
    end
    header:SetAttribute("xiv-nduty", #duty)
    header:SetAttribute("xiv-duty", (xiv.setting("xhbDuty") and xiv.Pad.DUTY_KEY ~= "" and rawget(_G, "ExtraActionButton1")) and 1 or 0)
    local editKeys = xiv.Pad.variants(xiv.Pad.EDIT_KEY)
    for v, name in ipairs(editKeys) do
        header:SetAttribute("xiv-edit-key-" .. v, name)
    end
    header:SetAttribute("xiv-nedit", #editKeys)
    header:SetAttribute("xiv-edit", (xiv.setting("xhbEdit") and xiv.Pad.EDIT_KEY ~= "") and 1 or 0)
    local nvar = 0
    for i, key in ipairs(xiv.Pad.SLOT_KEYS) do
        local list = xiv.Pad.variants(key)
        for v, name in ipairs(list) do
            header:SetAttribute("xiv-key-" .. i .. "-" .. v, name)
        end
        nvar = #list
    end
    header:SetAttribute("xiv-nkeys", #xiv.Pad.SLOT_KEYS)
    header:SetAttribute("xiv-nvar", nvar)
    if xiv.setting("xhbForms") then
        RegisterStateDriver(header, "xivform", crossbar.FORM_DRIVER)
    else
        RegisterStateDriver(header, "xivform", "0")
    end
    crossbar.modsDriver = xiv.Pad.modsDriver()
    RegisterStateDriver(header, "xivmods", crossbar.modsDriver)
    xiv.Log.add("configure", xiv.Pad.status() .. "; forms " .. tostring(xiv.setting("xhbForms"))
        .. "; activation " .. tostring(xiv.setting("xhbActivation")))
    return true
end

local function gameTopBar()
    local frame = rawget(_G, "GamepadMainActionBarFrame")
    local unit = frame and frame.PageUnit
    return unit and unit.actionBars and unit.actionBars.topBar
end

function crossbar.interactButton()
    local bar = gameTopBar()
    return bar and bar.Right.ActionButton1:GetName()
end

function crossbar.interactKeys()
    local bar = gameTopBar()
    if not bar then
        return {}
    end

    local interact = bar.Right.ActionButton1
    for index = 1, crossbar.SLOTS do
        if bar:GetActionButtonByIndex(index) == interact then
            return { GetBindingKey("GAMEPADACTIONBUTTON" .. index) }
        end
    end
    assert(false, "game bar has no interact slot")
end

function crossbar.bareKeys()
    local keys = {}
    local bar = gameTopBar()
    if not bar then
        return keys, "no game bar"
    end
    local bound = {}
    for index = 1, crossbar.SLOTS do
        local name = bar:GetActionButtonByIndex(index):GetName()
        for _, key in ipairs({ GetBindingKey("GAMEPADACTIONBUTTON" .. index) }) do
            if name then
                keys[key] = name
                bound[#bound + 1] = key .. ">" .. index
            end
        end
    end
    return keys, table.concat(bound, " ")
end

local function guardKey(guard, n, key, target, trigger)
    guard:SetAttribute("xiv-key-" .. n, key)
    guard:SetAttribute("xiv-click-" .. n, target)
    guard:SetAttribute("xiv-trigger-" .. n, trigger)
end

function crossbar.guardKeys(triggers, setKeys)
    local guard = crossbar.guard
    local count = 0
    for key, target in pairs(triggers) do
        count = count + 1
        guardKey(guard, count, key, target, true)
    end
    if setKeys then
        for key, target in pairs(setKeys) do
            count = count + 1
            guardKey(guard, count, key, target, nil)
        end
    end
    guard:SetAttribute("xiv-keys", count)
end

function crossbar.editorShown()
    local editor = rawget(_G, "GamepadActionBarEditFrame")
    return editor ~= nil and editor:IsShown()
end

function crossbar.editorChanged()
    if not crossbar.enabled then
        return
    end
    if InCombatLockdown() then
        crossbar.wanted = true
        return
    end
    crossbar.claim()
end

function crossbar.watchEditor()
    local editor = rawget(_G, "GamepadActionBarEditFrame")
    if crossbar.editorWatched or not editor then
        return
    end
    local button = editor.PageUnit.actionBars.topBar:GetActionButtonByIndex(1)
    SecureHandlerWrapScript(button, "OnShow", crossbar.guard, EDITOR_SHOW)
    SecureHandlerWrapScript(button, "OnHide", crossbar.guard, EDITOR_HIDE)
    editor:HookScript("OnShow", crossbar.editorChanged)
    editor:HookScript("OnHide", crossbar.editorChanged)
    crossbar.editorWatched = true
end

local function barTargets(bar, layer)
    local commands, clicks = {}, {}
    for index = 1, crossbar.SLOTS do
        local name = bar:GetActionButtonByIndex(index):GetName()
        if name then
            for _, key in ipairs({ GetBindingKey("GAMEPADACTIONBUTTON" .. index) }) do
                clicks[key] = name
            end
        end
    end
    if layer then
        for _, entry in ipairs(xiv.Controls.generic(xiv.Controls.LAYER)) do
            local kind, target = xiv.Keybinds.prepare(entry.action)
            if kind == "command" then
                commands[entry.key], clicks[entry.key] = target, nil
            elseif kind == "click" then
                commands[entry.key], clicks[entry.key] = nil, target
            end
        end
    end
    return commands, clicks
end

local function writeTargets(owner, commands, clicks)
    local count = 0
    for key, command in pairs(commands) do
        count = count + 1
        owner:SetAttribute("xiv-key-" .. count, key)
        owner:SetAttribute("xiv-cmd-" .. count, command)
        owner:SetAttribute("xiv-click-" .. count, nil)
    end
    for key, click in pairs(clicks) do
        count = count + 1
        owner:SetAttribute("xiv-key-" .. count, key)
        owner:SetAttribute("xiv-cmd-" .. count, nil)
        owner:SetAttribute("xiv-click-" .. count, click)
    end
    owner:SetAttribute("xiv-keys", count)
end

function crossbar.gameBarKeys()
    local frame = rawget(_G, "GamepadMainActionBarFrame")
    local unit = frame and frame.PageUnit
    local bars = unit and unit.actionBars
    if not bars then
        return
    end

    for index, game in ipairs(crossbar.GAME_BARS) do
        local bar = bars[game.bar]
        if bar then
            local owner = crossbar.barOwners[index]
            if not owner.xivWatched then
                local button = bar:GetActionButtonByIndex(crossbar.BAR_WATCH)
                SecureHandlerWrapScript(button, "OnShow", owner, BAR_SHOW)
                SecureHandlerWrapScript(button, "OnHide", owner, BAR_HIDE)
                owner.xivWatched = true
            end
            writeTargets(owner, barTargets(bar, game.layer))
        end
    end
end

function crossbar.claim()
    local bare, summary = crossbar.bareKeys()
    xiv.Binds.claim("bare", bare, false)
    xiv.Log.add("bare", summary)
    crossbar.gameBarKeys()
    crossbar.watchEditor()
    local keys = {}
    for _, field in ipairs(xiv.Pad.TRIGGER_FIELDS) do
        if xiv.Pad[field] ~= "" then
            for _, key in ipairs(xiv.Pad.allVariants(xiv.Pad[field])) do
                keys[key] = field == "LEFT_TRIGGER" and "XIVForeverTriggerL" or "XIVForeverTriggerR"
            end
        end
    end
    if crossbar.editorShown() then
        xiv.Binds.release("xhb-triggers")
    else
        xiv.Binds.claim("xhb-triggers", keys, false, true)
    end
    if not xiv.setting("xhbSetChange") or xiv.Pad.SET_KEY == "" then
        xiv.Binds.release("xhb-setkey")
        crossbar.guardKeys(keys)
        xiv.Keybinds.claim()
        return
    end
    local setKeys = {}
    for _, key in ipairs(xiv.Pad.allVariants(xiv.Pad.SET_KEY)) do
        setKeys[key] = "XIVForeverSetKey"
    end
    xiv.Binds.claim("xhb-setkey", setKeys, true)
    crossbar.guardKeys(keys, setKeys)
    xiv.Keybinds.claim()
end

function crossbar.setWindow(game)
    local header = crossbar.header
    if not header or not crossbar.enabled or InCombatLockdown() then
        return
    end
    local owned = false
    for _, key in ipairs(xiv.Pad.SLOT_KEYS) do
        if game[key] ~= nil then
            owned = true
        end
    end
    local value = owned and 1 or nil
    if header:GetAttribute("xiv-window") == value then
        return
    end
    header:SetAttribute("xiv-window", value)
    SecureHandlerExecute(header, [[self:RunAttribute("xiv-apply")]])
end

function crossbar.holdNativePage(bar, hold)
    local unit = bar.PageUnit
    if hold and not unit.xivHeld then
        unit.xivHeld = true
        hooksecurefunc(unit, "InitializeGamepad", function(self)
            if bar.xivHidden then
                self:UnregisterEvent("ACTIONBAR_SLOT_CHANGED")
            end
        end)
    end
    if hold then
        unit:UnregisterEvent("ACTIONBAR_SLOT_CHANGED")
    elseif InputUtil.IsGamepadUIEnabled() then
        unit:RegisterEvent("ACTIONBAR_SLOT_CHANGED")
    end
end

function crossbar.hideNative(hide)
    local bar = rawget(_G, "GamepadMainActionBarFrame")
    if type(bar) ~= "table" or type(bar.SetAlpha) ~= "function" then
        return
    end
    bar.xivHidden = hide or nil
    crossbar.holdNativePage(bar, hide)
    if hide and not bar.xivWatched then
        bar.xivWatched = true
        hooksecurefunc(bar, "SetAlpha", function(self, alpha)
            if self.xivHidden and not self.xivHushing and type(alpha) == "number" and alpha > 0 then
                self.xivHushing = true
                pcall(self.SetAlpha, self, 0)
                self.xivHushing = nil
            end
        end)
    end
    pcall(bar.SetAlpha, bar, hide and 0 or 1)
end

function crossbar.enable()
    if InCombatLockdown() then
        crossbar.wanted = true
        say(tr("turns on after combat."))
        return false
    end
    crossbar.wanted = nil
    if not crossbar.build() then
        return false
    end
    crossbar.configure()
    crossbar.enabled = true
    crossbar.claim()
    crossbar.hideNative(true)
    crossbar.notify()
    C_Timer.After(2, crossbar.migrate)
    return true
end

function crossbar.disable()
    if InCombatLockdown() then
        crossbar.wanted = false
        say(tr("turns off after combat."))
        return false
    end
    crossbar.wanted = nil
    crossbar.enabled = false
    xiv.Binds.release("bare")
    xiv.Binds.release("xhb-triggers")
    xiv.Binds.release("xhb-setkey")
    if crossbar.header then
        crossbar.header:SetAttribute("xiv-latch", nil)
        crossbar.header:SetAttribute("xiv-mode", "none")
        ClearOverrideBindings(crossbar.header)
        crossbar.guard:SetAttribute("xiv-keys", 0)
        crossbar.guard:SetAttribute("xiv-l1-keys", 0)
        ClearOverrideBindings(crossbar.guard)
    end
    crossbar.hideNative(false)
    crossbar.notify()
    xiv.Keybinds.claim()
    return true
end

function crossbar.refresh()
    if not crossbar.enabled then
        return false
    end
    if InCombatLockdown() then
        crossbar.wanted = true
        return false
    end
    crossbar.configure()
    SecureHandlerExecute(crossbar.header, [[self:RunAttribute("xiv-apply")]])
    crossbar.claim()
    crossbar.notify()
    return true
end

function crossbar.otherController()
    if not (C_AddOns and C_AddOns.IsAddOnLoaded) then
        return nil
    end
    for _, name in ipairs({ "ControllerForever", "GamepadXIV", "EasyControllerForever" }) do
        local ok, loaded = pcall(C_AddOns.IsAddOnLoaded, name)
        if ok and loaded then
            return name
        end
    end
    return nil
end

local function describeSlots()
    local map = crossbar.slotMap()
    local first = crossbar.slotFor(crossbar.NATIVE_SETS + 1, "L", 1)
    if map.native then
        return "sets 1-3 and the extra bars use the game's gamepad bar slots (from " .. map.native .. "), sets 4-8 keyboard bar slots from "
            .. tostring(first)
    end
    return "no gamepad bar slots found: every set uses keyboard bar slots from " .. tostring(crossbar.slotFor(1, "L", 1))
end

function crossbar.describe()
    local state = crossbar.state()
    local header = crossbar.header
    local lines = {
        (crossbar.enabled and "on" or "off") .. ", mode " .. state.mode .. ", set " .. tostring(state.set)
            .. (state.form > 0 and (" (form set " .. state.form .. ")") or "")
            .. (state.latch and (", locked " .. state.latch) or "") .. (state.window and ", a game window has the pad" or ""),
        "activation " .. tostring(xiv.setting("xhbActivation")) .. ", double tap " .. (xiv.setting("xhbWX") and "on" or "off")
            .. " (" .. tostring(xiv.setting("xhbTapTicks")) .. " checks), both-trigger bars " .. (xiv.setting("xhbLR") and "on" or "off")
            .. " (L2 then R2: " .. tostring(xiv.setting("xhbLRBar")) .. ", R2 then L2: "
            .. tostring(xiv.setting("xhbRLBar")) .. ")",
        xiv.Pad.status() .. "; triggers held: " .. tostring(header and header:GetAttribute("xiv-mods") or "none"),
        describeSlots(),
        xiv.Binds.describe(),
    }
    return lines
end

xiv.Binds.onCommit(function(game)
    crossbar.setWindow(game)
    local header = crossbar.header
    if crossbar.enabled and header and header:GetAttribute("xiv-mode") ~= "none" then
        SecureHandlerExecute(header, [[self:RunAttribute("xiv-apply")]])
    end
end)

xiv.on("PLAYER_LOGIN", function()
    if xiv.setting("crossbar") then
        crossbar.enable()
    end
end)

xiv.on("PLAYER_REGEN_ENABLED", function()
    if crossbar.wanted == true then
        if crossbar.enabled then
            crossbar.refresh()
        else
            crossbar.enable()
        end
    elseif crossbar.wanted == false then
        crossbar.disable()
    end
    if crossbar.enabled then
        crossbar.migrate()
    end
end)

xiv.on("CVAR_UPDATE", function(_, name)
    if type(name) == "string" and string.find(string.lower(name), "^gamepademulate") and crossbar.enabled then
        crossbar.refresh()
    end
end)

xiv.on("UPDATE_BINDINGS", function()
    local header = crossbar.header
    if header and not InCombatLockdown() then
        header:SetAttribute("xiv-r1-tap", crossbar.tapFor(xiv.Controls.tapOf(xiv.Pad.SET_KEY)))
    end
end)

xiv.on("GAME_PAD_CONNECTED", function()
    crossbar.refresh()
end)

xiv.on("ACTIONBAR_SLOT_CHANGED", function()
    if crossbar.enabled and not InCombatLockdown() then
        crossbar.configureCycle()
    end
end)
