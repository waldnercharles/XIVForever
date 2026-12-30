local src = io.open(arg[1] .. "/Crossbar.lua"):read("*a")
local snippets = {}
for name, body in src:gmatch("local ([%u_]+) = %[%[(.-)%]%]") do snippets[name] = body end
local dispelSrc = io.open(arg[1] .. "/Dispels.lua"):read("*a")
local dispelSnippets = {}
for name, body in dispelSrc:gmatch("local ([%u_]+) = %[%[(.-)%]%]") do dispelSnippets[name] = body end
local held = {}
local LT, RT = 7, 8
local function handle(name)
    local h = { name = name, attrs = {} }
    function h:GetAttribute(k) return self.attrs[k] end
    function h:SetAttribute(k, v) self.attrs[k] = v end
    return h
end
local header = handle("XIVForeverCrossbar")
header.bindings = {}
header.refs = {}
function header:ClearBindings() self.bindings = {} end
function header:SetBindingClick(_, key, target) self.bindings[key] = target end
function header:SetBinding(_, key, command) self.bindings[key] = command end
function header:GetFrameRef(name) return self.refs[name] end
local presses = {}
for i = 1, 8 do
    presses[i] = handle("XIVForeverPress" .. i)
    header.refs["xiv-press-" .. i] = presses[i]
end
local cast = handle("XIVForeverCast")
header.refs["xiv-cast"] = cast
local dispels = handle("XIVForeverDispels")
dispels.refs = {}
function dispels:GetFrameRef(name) return self.refs[name] end
header.refs["xiv-dispels"] = dispels
local env = {}
local function run(body, selfHandle, ...)
    local fn = assert(loadstring("local self, button, down, newstate = ...\n" .. body))
    setfenv(fn, env)
    return fn(selfHandle, ...)
end
function header:RunAttribute(name, ...)
    local fn = assert(loadstring("return function(self, ...)\n" .. self.attrs[name] .. "\nend"))()
    setfenv(fn, env)
    return fn(self, ...)
end
dispels.RunAttribute = header.RunAttribute
env.owner = header
env.GetGamePadState = function() local b = {} for k, v in pairs(held) do b[k] = v end return { buttons = b } end
env.newtable = function(...) return { ... } end
env.PlayerInCombat = function() return false end
env.ipairs, env.pairs, env.tonumber = ipairs, pairs, tonumber
local spells, harmful, harmTarget = {}, {}, false
env.GetActionInfo = function(action) if spells[action] then return "spell", spells[action] end return nil end
env.IsSpellHarmful = function(id) return harmful[id] or false end
local reaction = {}
env.SecureCmdOptionParse = function(text)
    if text == "[@target,harm,nodead,nostealth] 1; 0" then
        return harmTarget and "1" or "0"
    end
    local unit, side = text:match("^%[@(%w+),(%w+),nodead%] 1; 0$")
    assert(unit)
    return reaction[unit] == side and "1" or "0"
end
local function slotNumber(set, side, i) return set * 100 + (side == "L" and 0 or 50) + i end
local function bothNumber(i) return 900 + i end
local function otherNumber(i) return 950 + i end
local defaults = {
    ["xiv-mode"] = "none", ["xiv-mods"] = "none", ["xiv-set"] = 1, ["xiv-formset"] = 0, ["xiv-activation"] = "hold",
    ["xiv-wxhb"] = 1, ["xiv-lrbar"] = 1, ["xiv-setchange"] = 1, ["xiv-dtticks"] = 2, ["xiv-holdticks"] = 3,
    ["xiv-lt-index"] = LT, ["xiv-rt-index"] = RT,
    ["xiv-nkeys"] = 8, ["xiv-nvar"] = 4,
}
local KEYS = { "PADDUP", "PADDLEFT", "PADDRIGHT", "PADDDOWN", "PAD4", "PAD3", "PAD2", "PAD1" }
local PREFIX = { "", "SHIFT-", "CTRL-", "CTRL-SHIFT-" }
local function reset(extra)
    held = {}
    header.attrs = { ["xiv-apply"] = snippets.APPLY, ["xiv-sync"] = snippets.SYNC, ["xiv-trigger"] = snippets.TRIGGER_CORE,
        ["xiv-unpick"] = snippets.UNPICK, ["xiv-step"] = snippets.STEP, ["xiv-pick-on"] = snippets.PICK_ON }
    header.bindings = {}
    for i = 1, 8 do presses[i].attrs = {} end
    for k, v in pairs(defaults) do header.attrs[k] = v end
    for i, key in ipairs(KEYS) do for v, p in ipairs(PREFIX) do header.attrs["xiv-key-" .. i .. "-" .. v] = p .. key end end
    for set = 1, 8 do
        for _, side in ipairs({ "L", "R" }) do
            for i = 1, 8 do header.attrs["xiv-slot-" .. set .. side .. "-" .. i] = slotNumber(set, side, i) end
        end
    end
    for i = 1, 8 do
        header.attrs["xiv-ex-WXL-" .. i] = slotNumber(2, "L", i)
        header.attrs["xiv-ex-WXR-" .. i] = slotNumber(2, "R", i)
        header.attrs["xiv-ex-LR-" .. i] = bothNumber(i)
        header.attrs["xiv-ex-RL-" .. i] = otherNumber(i)
    end
    for k, v in pairs(extra or {}) do header.attrs[k] = v end
end
local triggers = { L = handle("XIVForeverTriggerL"), R = handle("XIVForeverTriggerR") }
triggers.L.attrs["xiv-side"] = "L"
triggers.R.attrs["xiv-side"] = "R"
local PICK = { 5, 8, 6, 7, 1, 4, 2, 3 }
local function hold(side, down) held[side == "L" and LT or RT] = down or nil end
local function press(side) hold(side, true) run(snippets.TRIGGER, triggers[side], "LeftButton", true) end
local function release(side) hold(side, false) run(snippets.TRIGGER, triggers[side], "LeftButton", false) end
local function tick()
    if header.attrs["state-xivtick"] == "tick" then
        header.attrs["state-xivtick"] = "idle"
        run(snippets.TICK, header, nil, nil, "idle")
    end
end
local function mods(state) run(snippets.MODS, header, nil, nil, state) end
local function use(i) run(snippets.PRESS, presses[i], "LeftButton", true) end
local setKey = handle("XIVForeverSetKey")
local function r1(down) run(snippets.SETKEY, setKey, "LeftButton", down) end
local layerKey = handle("XIVForeverLayerKey")
local function l1(down) run(snippets.LAYER_KEY, layerKey, "LeftButton", down) end
local function pick(i) local h = handle("XIVForeverPick" .. i) h.attrs["xiv-pick"] = PICK[i] run(snippets.PICK, h, "LeftButton", true) end
local failed = false
local function check(label, cond) print((cond and "ok   " or "FAIL ") .. label) if not cond then failed = true end end
local function mode() return header.attrs["xiv-mode"] end
local function bound(key) return header.bindings[key] end
local function action(i) return presses[i].attrs.action end

reset()
press("L")
check("hold: L2 down sends the slot keys to the press buttons", mode() == "L" and bound("SHIFT-PAD1") == "XIVForeverPress8" and bound("PADDUP") == "XIVForeverPress1")
check("hold: the press buttons use set 1 left's action slots", action(8) == slotNumber(1, "L", 8) and action(1) == slotNumber(1, "L", 1) and presses[1].attrs.type == "action")
release("L")
check("hold: L2 up clears the slot keys", mode() == "none" and next(header.bindings) == nil)
check("hold: a quick tap arms double tap", header.attrs["xiv-armed-L"] == 2)
press("L")
check("double tap: second press shows the top row (set 2 left)", mode() == "WXL" and action(8) == slotNumber(2, "L", 8))
release("L")
check("double tap: release goes back to nothing", mode() == "none" and header.attrs["xiv-armed-L"] == nil)

reset()
press("L") release("L") tick() tick()
check("double tap window runs out after its checks", header.attrs["xiv-armed-L"] == nil)
press("L")
check("after the window a press is a plain L2", mode() == "L")
release("L")

reset()
press("L") use(3) release("L")
check("a press that used a slot does not arm double tap", header.attrs["xiv-armed-L"] == nil)

reset()
press("L") tick() tick() tick() release("L")
check("a long hold does not arm double tap", header.attrs["xiv-armed-L"] == nil)

reset()
press("L") press("R")
check("both triggers: L2 then R2 shows the L2-first bar", mode() == "LR" and bound("CTRL-SHIFT-PAD4") == "XIVForeverPress5" and action(5) == bothNumber(5))
release("R")
check("letting go of R2 goes back to L2", mode() == "L" and action(7) == slotNumber(1, "L", 7))
release("L")
check("and letting go of L2 clears it", mode() == "none")
press("R") press("L")
check("both triggers: R2 then L2 shows the R2-first bar", mode() == "RL" and action(8) == otherNumber(8))
release("R")
check("letting go of R2 first leaves L2's side", mode() == "L")
release("L")
check("no double tap armed after L2 + R2", header.attrs["xiv-armed-L"] == nil and header.attrs["xiv-armed-R"] == nil)

reset()
press("L")
hold("R", true)
mods("LR")
check("a lost R2 press: the held modifiers still bring up the L2-first bar", mode() == "LR" and action(1) == bothNumber(1))
hold("R", false)
mods("L")
check("a lost R2 release: back to L2", mode() == "L")
hold("L", false)
mods("none")
check("a lost L2 release keeps L2 until the next check", mode() == "L")
tick()
check("the next check puts it away", mode() == "none" and next(header.bindings) == nil)

reset()
press("L")
hold("R", true)
tick()
check("without emulated modifiers the check finds both triggers", mode() == "LR")
hold("R", false)
tick()
check("and finds R2 let go", mode() == "L")
release("L")

reset()
press("R")
hold("L", true)
mods("LR")
check("a lost L2 press after R2 brings up the R2-first bar", mode() == "RL" and action(3) == otherNumber(3))
hold("L", false)
mods("R")
check("and its release goes back to R2", mode() == "R")
release("R")

reset()
press("L")
hold("R", true)
use(2)
check("a slot press with both triggers held uses the L2-first bar", mode() == "LR" and action(2) == bothNumber(2))
release("R") release("L")

reset({ ["xiv-lrbar"] = 0 })
press("L") press("R")
check("L2 + R2 bar off: L2 then R2 stays on L2", mode() == "L")
mods("LR") tick()
check("and the modifiers and checks leave it alone", mode() == "L")
release("R") release("L")

reset({ ["xiv-lt-index"] = 0, ["xiv-rt-index"] = 0 })
press("L") tick()
check("unknown trigger buttons never put a held side away", mode() == "L")
release("L")

reset({ ["xiv-activation"] = "toggle", ["xiv-wxhb"] = 0 })
press("L") release("L")
check("toggle: a press keeps L2's side up", mode() == "L" and header.attrs["xiv-latch"] == "L")
tick()
check("toggle: the check leaves a locked side alone", mode() == "L")
press("L") release("L")
check("toggle: a second press puts it away", mode() == "none" and header.attrs["xiv-latch"] == nil)
press("L") release("L") press("R") release("R")
check("toggle: R2 switches to the right side", mode() == "R" and header.attrs["xiv-latch"] == "R")
press("R") release("R")
check("toggle: R2 again puts it away", mode() == "none")
press("L") press("R")
check("toggle: both held shows the L2-first bar", mode() == "LR")
release("R")
check("toggle: letting go goes back to the locked side", mode() == "L")
release("L")
check("toggle: and the lock stays", mode() == "L" and header.attrs["xiv-latch"] == "L")

reset({ ["xiv-activation"] = "mixed", ["xiv-wxhb"] = 0 })
press("L") release("L")
check("mixed: a quick tap keeps L2's side up", mode() == "L" and header.attrs["xiv-latch"] == "L")
press("L") release("L")
check("mixed: tapping again puts it away", mode() == "none" and header.attrs["xiv-latch"] == nil)
press("L") tick() tick() tick() release("L")
check("mixed: a hold works like Hold", mode() == "none" and header.attrs["xiv-latch"] == nil)
press("R") use(1) release("R")
check("mixed: a press that used a slot doesn't lock", mode() == "none")

reset()
r1(true)
check("R1 down: set picking", mode() == "PICK" and bound("PAD4") == "XIVForeverPick5" and bound("PADDUP") == "XIVForeverPick1")
pick(7)
r1(false)
check("R1 + circle picks set 2 and R1 up goes back", header.attrs["xiv-set"] == 2 and mode() == "none")
press("R")
check("R2 then shows set 2 right", action(8) == slotNumber(2, "R", 8))
release("R")
hold("L", true) hold("R", true)
r1(true) r1(false)
check("R1 up with both triggers held goes to the bar of the first trigger", mode() == "LR")
release("L") release("R")
reset()
press("R") press("L")
r1(true) r1(false)
check("R1 up after R2 then L2 goes to the R2-first bar", mode() == "RL")

reset({ ["xiv-formset"] = 6 })
press("L")
check("in a form, L2 shows that form's set", action(8) == slotNumber(6, "L", 8))
release("L")

reset({ ["xiv-window"] = 1 })
press("L")
check("a game window keeps the slot keys out of combat", mode() == "L" and next(header.bindings) == nil)
release("L")
reset({ ["xiv-window"] = 1, ["xiv-editing"] = 1 })
press("L")
check("edit mode takes the slot keys even with a game window open, so the spellbook can place", bound("PADDUP") == "XIVForeverEdit1")
release("L")

local function lists(extra)
    local attrs = {
        ["xiv-cycle-all-n"] = 3, ["xiv-cycle-all-1"] = 1, ["xiv-cycle-all-2"] = 2, ["xiv-cycle-all-3"] = 5,
        ["xiv-cycle-drawn-n"] = 2, ["xiv-cycle-drawn-1"] = 2, ["xiv-cycle-drawn-2"] = 5,
        ["xiv-cycle-sheathed-n"] = 2, ["xiv-cycle-sheathed-1"] = 1, ["xiv-cycle-sheathed-2"] = 5,
        ["xiv-r1-index"] = 5, ["xiv-r1-step"] = 1,
    }
    for k, v in pairs(extra or {}) do attrs[k] = v end
    return attrs
end

reset(lists({ ["xiv-autoswitch"] = 1, ["xiv-drawn-custom"] = 1, ["xiv-sheathed-custom"] = 1 }))
press("L")
run(snippets.FIGHT, header, nil, nil, 1)
check("drawing switches to the first drawn hotbar, even with L2 held", header.attrs["xiv-set"] == 2 and action(8) == slotNumber(2, "L", 8))
run(snippets.FIGHT, header, nil, nil, 0)
check("sheathing switches to the first sheathed hotbar", header.attrs["xiv-set"] == 1 and action(8) == slotNumber(1, "L", 8))
release("L")
reset(lists({ ["xiv-autoswitch"] = 1, ["xiv-sheathed-custom"] = 1, ["xiv-set"] = 5 }))
run(snippets.FIGHT, header, nil, nil, 1)
check("without drawn customization a fight keeps the set", header.attrs["xiv-set"] == 5)
reset(lists({ ["xiv-drawn-custom"] = 1 }))
run(snippets.FIGHT, header, nil, nil, 1)
check("auto switching off keeps the set", header.attrs["xiv-set"] == 1)

reset(lists())
r1(true) r1(false)
check("a tap of R1 moves to the next set with abilities", header.attrs["xiv-set"] == 2 and mode() == "none")
r1(true) r1(false)
check("and skips the empty ones", header.attrs["xiv-set"] == 5)
r1(true) r1(false)
check("and wraps around", header.attrs["xiv-set"] == 1)
r1(true) pick(7) r1(false)
check("picking a set while holding R1 doesn't also step", header.attrs["xiv-set"] == 2)
r1(true)
held[5] = true
tick() tick() tick()
held[5] = nil
r1(false)
check("a long R1 hold without a pick doesn't step", header.attrs["xiv-set"] == 2)
reset(lists({ ["xiv-sheathed-custom"] = 1 }))
r1(true) r1(false)
check("sheathed customization steps only through its hotbars", header.attrs["xiv-set"] == 5)
r1(true) r1(false)
check("and wraps within them", header.attrs["xiv-set"] == 1)

local function stepKey(step)
    local h = handle(step > 0 and "XIVForeverSetNext" or "XIVForeverSetPrev")
    h.attrs["xiv-step"] = step
    run(snippets.STEP_KEY, h, "LeftButton", true)
    run(snippets.STEP_KEY, h, "LeftButton", false)
end
reset(lists())
stepKey(1)
check("Next Hotbar Set steps once per press, as R1's tap does", header.attrs["xiv-set"] == 2)
stepKey(-1) stepKey(-1)
check("Previous Hotbar Set steps back and wraps to the last set", header.attrs["xiv-set"] == 5)
reset(lists({ ["xiv-set"] = 3 }))
stepKey(-1)
check("from a set outside the list, Previous goes to the last one", header.attrs["xiv-set"] == 5)
reset(lists())
press("L")
stepKey(1)
check("with a side held, its slots follow the new set", header.attrs["xiv-set"] == 2 and action(8) == slotNumber(2, "L", 8))
release("L")
env.PlayerInCombat = function() return true end
reset(lists({ ["xiv-drawn-custom"] = 1 }))
r1(true) r1(false)
check("in a fight, drawn customization starts from its first hotbar", header.attrs["xiv-set"] == 2)
r1(true) r1(false)
check("and steps through its hotbars", header.attrs["xiv-set"] == 5)
env.PlayerInCombat = function() return false end
reset({ ["xiv-r1-index"] = 5, ["xiv-r1-step"] = 1 })
r1(true) r1(false)
check("with no sets that have abilities, a tap does nothing", header.attrs["xiv-set"] == 1)

reset(lists({ ["xiv-r1-step"] = 0, ["xiv-r1-tap"] = "/targetenemy" }))
r1(true)
check("R1 down picks no action of its own", setKey.attrs.type == nil and setKey.attrs.useOnKeyDown == false)
r1(false)
check("a quick tap of R1 alone runs the game's R1 binding on release", setKey.attrs.type == "macro"
    and setKey.attrs.macrotext == "/targetenemy" and setKey.attrs.useOnKeyDown == false)
check("and leaves the set alone", header.attrs["xiv-set"] == 1 and mode() == "none")
r1(true) pick(7) r1(false)
check("holding R1 and pressing a button still picks a set, without targeting", header.attrs["xiv-set"] == 2 and setKey.attrs.type == nil)
r1(true)
held[5] = true
tick() tick() tick()
held[5] = nil
r1(false)
check("a long hold without a pick does neither", header.attrs["xiv-set"] == 2 and setKey.attrs.type == nil)

reset(lists({ ["xiv-r1-step"] = 0, ["xiv-target-cycle"] = 1, ["xiv-target-next"] = "/targetenemy", ["xiv-ntc"] = 2, ["xiv-tc-key-1"] = "PADLSHOULDER", ["xiv-tc-click-1"] = "XIVForeverDo_prevEnemy", ["xiv-tc-key-2"] = "SHIFT-PADLSHOULDER", ["xiv-tc-click-2"] = "XIVForeverDo_prevEnemy" }))
press("L")
check("with a trigger held, L1 targets the previous enemy", bound("PADLSHOULDER") == "XIVForeverDo_prevEnemy" and bound("SHIFT-PADLSHOULDER") == "XIVForeverDo_prevEnemy")
r1(true)
check("and R1 targets the next enemy on the press, as in FFXIV", setKey.attrs.type == "macro" and setKey.attrs.macrotext == "/targetenemy"
    and setKey.attrs.useOnKeyDown == true and mode() == "L")
r1(false)
check("without opening set picking or changing the set", mode() == "L" and header.attrs["xiv-set"] == 1 and setKey.attrs.type == nil)
release("L")
check("letting go gives L1 back", bound("PADLSHOULDER") == nil)
reset(lists({ ["xiv-target-cycle"] = 1, ["xiv-editing"] = 1, ["xiv-ntc"] = 1, ["xiv-tc-key-1"] = "PADLSHOULDER", ["xiv-tc-click-1"] = "XIVForeverDo_prevEnemy" }))
press("L")
check("in edit mode L1 stays free", bound("PADLSHOULDER") == nil)
r1(true)
check("and R1 still changes sets", mode() == "PICK" and setKey.attrs.type == nil)
r1(false)
check("stepping to the next set", header.attrs["xiv-set"] == 2 and mode() == "L")
release("L")
reset(lists({ ["xiv-target-cycle"] = 0 }))
press("L")
r1(true)
check("with enemy cycling off, R1 with a trigger held picks sets as before", mode() == "PICK" and setKey.attrs.type == nil)
r1(false)
release("L")

local L1, R1 = 4, 5
local LAYER = { { "PAD4", "TOGGLECHARACTER0" }, { "PAD2", "OPENALLBAGS" }, { "PADLSTICK", "TOGGLEAUTORUN" }, { "PADFORWARD", "OPENRADIAL" } }
local function layered(extra)
    local attrs = { ["xiv-layer"] = 1, ["xiv-l1-index"] = L1, ["xiv-r1-index"] = R1, ["xiv-nlayer"] = #LAYER,
        ["xiv-r1-step"] = 0, ["xiv-r1-tap"] = "/targetenemy", ["xiv-consume"] = "/click GameShortcutsLeft",
        ["xiv-nmod"] = 2, ["xiv-mod-key-1"] = "PADLSHOULDER", ["xiv-mod-key-2"] = "SHIFT-PADLSHOULDER" }
    for n, entry in ipairs(LAYER) do
        attrs["xiv-layer-key-" .. n] = entry[1]
        attrs["xiv-layer-cmd-" .. n] = entry[2]
    end
    for k, v in pairs(extra or {}) do attrs[k] = v end
    return lists(attrs)
end
reset(layered())
held[L1], held[R1] = true, true
r1(true)
check("L1 held as R1 goes down brings up the window layer", mode() == "PICK" and bound("PAD4") == "TOGGLECHARACTER0" and bound("PAD2") == "OPENALLBAGS"
    and bound("PADLSTICK") == "TOGGLEAUTORUN" and bound("PADFORWARD") == "OPENRADIAL")
check("in place of the set picks", bound("PADDUP") == nil and bound("PAD1") == nil and bound("SHIFT-PAD4") == nil)
check("the press tells the game L1 was used, so its release can't pick an ally", setKey.attrs.type == "macro"
    and setKey.attrs.macrotext == "/click GameShortcutsLeft" and setKey.attrs.useOnKeyDown == true)
check("and L1 stays with the game, so its release reaches the game", bound("PADLSHOULDER") == nil)
held[R1] = nil
r1(false)
check("letting go neither targets nor changes sets", setKey.attrs.type == nil and header.attrs["xiv-set"] == 1 and mode() == "none" and next(header.bindings) == nil)
held[L1] = nil
reset(layered())
held[L1], held[R1] = true, true
run(snippets.OPEN_LAYER, header)
check("opening the layer from outside, as Auto-run's undo does, brings up the same layer", mode() == "PICK"
    and bound("PAD4") == "TOGGLECHARACTER0" and bound("PADDUP") == nil and header.attrs["state-xivtick"] == "tick")
run(snippets.OPEN_LAYER, header)
held[R1] = nil
tick()
check("and letting R1 go closes it at the next check", mode() == "none" and next(header.bindings) == nil)
held[L1] = nil
reset(layered())
held[R1] = true
r1(true)
check("R1 alone still picks sets", bound("PAD4") == "XIVForeverPick5" and bound("PAD1") == "XIVForeverPick8")
held[L1] = true
tick()
check("L1 pressed while R1 is held brings up the layer at the next check", bound("PAD4") == "TOGGLECHARACTER0" and bound("PAD1") == nil)
held[L1] = nil
tick()
check("letting L1 go first goes back to set picking", bound("PAD4") == "XIVForeverPick5" and bound("PADLSTICK") == nil)
held[R1] = nil
r1(false)
check("and the release doesn't target, since the layer was used", setKey.attrs.type == nil and header.attrs["xiv-set"] == 1)
reset(layered())
held[R1] = true
r1(true)
check("R1 alone tells the game nothing", setKey.attrs.type == nil)
check("and takes L1 from the game while it's held", bound("PADLSHOULDER") == "XIVForeverLayerKey" and bound("SHIFT-PADLSHOULDER") == "XIVForeverLayerKey")
held[L1] = true
l1(true)
check("L1 then brings up the layer at once", bound("PAD4") == "TOGGLECHARACTER0" and bound("PADLSHOULDER") == "XIVForeverLayerKey")
held[L1] = nil
l1(false)
check("letting L1 go goes back to set picking and keeps L1", bound("PAD4") == "XIVForeverPick5" and bound("PADLSHOULDER") == "XIVForeverLayerKey")
held[R1] = nil
r1(false)
check("the release doesn't target, since the layer was used", setKey.attrs.type == nil and header.attrs["xiv-set"] == 1)
check("and L1 goes back to the game", mode() == "none" and bound("PADLSHOULDER") == nil and header.attrs["xiv-l1-ours"] == nil)
reset(layered())
held[R1] = true
r1(true)
held[L1] = true
l1(true)
held[R1] = nil
r1(false)
check("letting R1 go first gives L1 back while it's held", bound("PADLSHOULDER") == nil and header.attrs["xiv-l1-ours"] == nil)
held[R1] = true
r1(true)
check("R1 again with that L1 still held tells the game and leaves L1 alone", setKey.attrs.type == "macro" and bound("PADLSHOULDER") == nil
    and bound("PAD4") == "TOGGLECHARACTER0")
held[R1], held[L1] = nil, nil
r1(false)
reset(layered({ ["xiv-layer"] = 0 }))
held[R1] = true
r1(true)
held[L1] = true
l1(true)
check("with the layer off, R1 + L1 keeps L1 from the game and keeps picking sets", bound("PADLSHOULDER") == "XIVForeverLayerKey"
    and bound("PAD4") == "XIVForeverPick5")
held[L1] = nil
l1(false)
held[R1] = nil
r1(false)
reset(layered({ ["xiv-layer"] = 0 }))
held[L1], held[R1] = true, true
r1(true)
tick()
check("with the layer off, L1 + R1 picks sets as before", bound("PAD1") == "XIVForeverPick8" and bound("PAD4") == "XIVForeverPick5")
held[R1] = nil
r1(false)
held[L1] = nil
reset(layered({ ["xiv-window"] = 1 }))
held[L1], held[R1] = true, true
r1(true)
check("the layer works while a game window has the pad, so another window can follow", bound("PAD4") == "TOGGLECHARACTER0")
held[R1] = nil
r1(false)
held[L1] = nil
reset(layered())
held[L1], held[R1] = true, true
r1(true)
tick()
held[R1] = nil
tick()
check("a window that takes R1 swallows its release, and the next check turns the layer off", mode() == "none" and next(header.bindings) == nil
    and header.attrs["xiv-layer-on"] == nil)
held[L1] = nil
reset(layered())
held[R1] = true
r1(true)
held[R1] = nil
tick()
check("without the layer, one check waits for a late release", mode() == "PICK")
r1(false)
check("and a late release still taps", setKey.attrs.type == "macro" and mode() == "none")
reset(layered())
held[R1] = true
r1(true)
held[R1] = nil
tick()
tick()
check("a release that never comes leaves set picking after two checks, without a tap", mode() == "none" and setKey.attrs.type == nil
    and header.attrs["xiv-set"] == 1 and next(header.bindings) == nil)
reset(layered())
held[R1], held[RT] = true, true
r1(true)
held[R1] = nil
tick()
tick()
check("and goes back to the trigger still held", mode() == "R")
held[RT] = nil

reset({ ["xiv-wx8"] = 0 })
press("L") release("L") press("L")
check("the 4-button WXHB binds only the face buttons", mode() == "WXL" and bound("PAD1") == "XIVForeverPress8" and bound("PADDUP") == nil)
release("L")
reset({ ["xiv-wx8"] = 1 })
press("L") release("L") press("L")
check("the 8-button WXHB binds the d-pad too", bound("PADDUP") == "XIVForeverPress1" and action(1) == slotNumber(2, "L", 1))
release("L")

local function after(message)
    local fn = assert(loadstring("local self, message, button, down = ...\n" .. snippets.PRESS_AFTER))
    setfenv(fn, env)
    fn(presses[8], message, "LeftButton", true)
end
reset({ ["xiv-wxonce"] = 1 })
press("L") release("L") press("L")
local _, message = run(snippets.PRESS, presses[8], "LeftButton", true)
after(message)
check("Return to XHB: one WXHB action goes back to the held side", message == "WXL" and mode() == "L" and action(8) == slotNumber(1, "L", 8))
release("L")
reset()
press("L") release("L") press("L")
local _, kept = run(snippets.PRESS, presses[8], "LeftButton", true)
check("without it the WXHB stays up", kept == nil and mode() == "WXL")
release("L")

reset({ ["xiv-ex-LR-cycle"] = 1, ["xiv-ex-LR-side"] = "R", ["xiv-set"] = 8 })
press("L") press("R")
check("a cycle route uses the next set from the current one", mode() == "LR" and action(8) == slotNumber(1, "R", 8))
release("R") release("L")
reset({ ["xiv-ex-LR-cycle"] = -1, ["xiv-ex-LR-side"] = "L", ["xiv-set"] = 1 })
press("L") press("R")
check("and the previous set wraps to 8", action(8) == slotNumber(8, "L", 8))
release("R") release("L")

reset({ ["xiv-editing"] = 1, ["xiv-edit"] = 1, ["xiv-nedit"] = 2, ["xiv-edit-key-1"] = "PADBACK", ["xiv-edit-key-2"] = "SHIFT-PADBACK" })
press("L")
check("in edit mode, slot buttons go to the editor instead of firing", bound("SHIFT-PAD1") == "XIVForeverEdit8" and bound("PADDUP") == "XIVForeverEdit1")
check("trigger + Back reaches the editor", bound("SHIFT-PADBACK") == "XIVForeverEditKey" and bound("PADBACK") == "XIVForeverEditKey")
release("L")
check("letting go gives Back back to the game", bound("PADBACK") == nil)
env.PlayerInCombat = function() return true end
reset({ ["xiv-editing"] = 1 })
press("L")
check("a fight always sends slot buttons to their actions", bound("SHIFT-PAD1") == "XIVForeverPress8")
release("L")
env.PlayerInCombat = function() return false end
reset({ ["xiv-duty"] = 1, ["xiv-nduty"] = 2, ["xiv-duty-key-1"] = "PADRSTICK", ["xiv-duty-key-2"] = "SHIFT-PADRSTICK" })
press("L")
check("with a trigger held, R3 uses the extra action", bound("SHIFT-PADRSTICK") == "ExtraActionButton1" and bound("PADRSTICK") == "ExtraActionButton1")
release("L")
check("and lets R3 go with the trigger", bound("SHIFT-PADRSTICK") == nil)
r1(true)
check("not while picking a set", bound("PADRSTICK") == nil)
r1(false)


reset({ ["xiv-autoattack"] = 1, ["xiv-attackhold"] = 1, ["xiv-hold-6603"] = "xivattack", ["xiv-hold-5019"] = "xivshoot",
    ["xiv-calm-6603"] = 1, ["xiv-calm-5019"] = 1, ["xiv-calm-6770"] = 1 })
press("R")
local slot8 = action(8)
spells[slot8], harmful[133], harmTarget = 133, true, true
cast.attrs.action = nil
check("a harmful spell on an enemy starts auto-attack first, as in FFXIV", run(snippets.PRESS, presses[8], "LeftButton", true) == "xivharm")
check("and hands its action to the separate cast button, so the macro never clicks the button it runs from", cast.attrs.action == slot8)
harmTarget = false
check("not without an enemy target", run(snippets.PRESS, presses[8], "LeftButton", true) == nil)
harmTarget = true
spells[slot8], harmful[6770] = 6770, true
check("not for spells that break on damage, like Sap", run(snippets.PRESS, presses[8], "LeftButton", true) == nil)
spells[slot8] = 2061
check("not for helpful spells", run(snippets.PRESS, presses[8], "LeftButton", true) == nil)
spells[slot8], harmful[6603] = 6603, true
check("Attack only ever starts the swing", run(snippets.PRESS, presses[8], "LeftButton", true) == "xivattack")
spells[slot8] = 5019
check("and Shoot only ever starts shooting", run(snippets.PRESS, presses[8], "LeftButton", true) == "xivshoot")
header.attrs["xiv-attackhold"] = 0
spells[slot8] = 6603
check("with that off, Attack toggles as in the game, without starting the swing twice", run(snippets.PRESS, presses[8], "LeftButton", true) == nil)
header.attrs["xiv-autoattack"] = 0
spells[slot8] = 133
check("and with auto-attack off, spells cast as they are", run(snippets.PRESS, presses[8], "LeftButton", true) == nil)
release("R")
reset({ ["xiv-autoattack"] = 1, ["xiv-wxonce"] = 1 })
press("R") release("R") press("R")
spells[action(8)] = 133
local remap, message = run(snippets.PRESS, presses[8], "LeftButton", true)
check("a WXHB press still sends its one-press message alongside", remap == "xivharm" and message == "WXR")
release("R")

local found = {}
local LIGHTS = { { "target", "help" }, { "target", "harm" }, { "player", "help" }, { "party1", "help" } }
dispels.attrs = { ["xiv-pick"] = dispelSnippets.PICK, ["xiv-groups"] = 2, ["xiv-spell-527"] = 1, ["xiv-spell-528"] = 2,
    ["xiv-group-1"] = 3, ["xiv-group-1-1"] = 1, ["xiv-group-1-2"] = 2, ["xiv-group-1-3"] = 4,
    ["xiv-group-2"] = 1, ["xiv-group-2-1"] = 3 }
for index, light in ipairs(LIGHTS) do
    local cover = handle("light" .. index)
    function cover:IsUnderMouse(recursive) assert(recursive) return found[index] == true end
    dispels.refs["xiv-light-" .. index] = cover
    dispels.attrs["xiv-light-" .. index .. "-unit"] = light[1]
    dispels.attrs["xiv-light-" .. index .. "-if"] = "[@" .. light[1] .. "," .. light[2] .. ",nodead] 1; 0"
end
reaction = { target = "help", player = "help", party1 = "help" }
harmTarget = false
local function aim()
    local remap, message = run(snippets.PRESS, presses[8], "LeftButton", true)
    local unit = presses[8].attrs.unit
    if message ~= nil then
        after(message)
    end
    return remap, unit
end
reset({ ["xiv-autoattack"] = 1 })
press("R")
local dispelSlot = action(8)
spells[dispelSlot], harmful[527] = 527, true
found = { [4] = true }
local remap, unit = aim()
check("a smart dispel goes to the party member who has something to remove", remap == nil and unit == "party1")
check("and the button lets go of them once the press is done", presses[8].attrs.unit == nil)
found = { [1] = true, [4] = true }
remap, unit = aim()
check("your target comes first", remap == nil and unit == "target")
reaction.target = "harm"
harmTarget = true
remap, unit = aim()
check("a light on your target counts only while it's the kind the light is for", remap == nil and unit == "party1")
found = { [2] = true }
remap, unit = aim()
check("an enemy target with a buff to remove gets an offensive dispel, starting auto-attack as other harmful spells do",
    remap == "xivharm" and unit == "target")
found = { [4] = true }
remap, unit = aim()
check("a dispel for a party member never turns into an attack on the enemy you target", remap == nil and unit == "party1")
reaction.party1 = nil
remap, unit = aim()
check("dead or missing party members are passed over, back to normal targeting", remap == "xivharm" and unit == nil)
reaction = { target = "help", player = "help", party1 = "help" }
harmTarget = false
found = { [3] = true }
spells[dispelSlot] = 528
remap, unit = aim()
check("each dispel looks only at its own lights", remap == nil and unit == "player")
presses[8].attrs.unit = "party2"
remap, unit = aim()
check("a party member picked with the party list keeps the press", unit == "party2" and presses[8].attrs.unit == "party2")
presses[8].attrs.unit = nil
release("R")
reset({ ["xiv-wxonce"] = 1 })
press("R") release("R") press("R")
spells[action(8)] = 528
local _, message = run(snippets.PRESS, presses[8], "LeftButton", true)
check("a WXHB press keeps its one-press message while it aims", message == "WXR" and presses[8].attrs.unit == "player")
after(message)
check("and still lets go of the unit", presses[8].attrs.unit == nil and header.attrs["xiv-mode"] ~= "WXR")
release("R")
local function look()
    run(dispelSnippets.LOOK, dispels, nil, nil, "idle")
end
found = { [3] = true }
look()
check("the look reports which dispels have something to remove", dispels.attrs["xiv-found"] == ",2,")
check("and re-arms itself for the next check", dispels.attrs["state-xivlook"] == "tick")
found = { [3] = true, [4] = true }
look()
check("both, when both do", dispels.attrs["xiv-found"] == ",1,2,")
found = {}
look()
check("and none once nobody does", dispels.attrs["xiv-found"] == ",")
dispels.attrs["state-xivlook"] = nil
run(dispelSnippets.LOOK, dispels, nil, nil, "tick")
check("its own re-arm does nothing", dispels.attrs["state-xivlook"] == nil)

local guard = handle("XIVForeverGuard")
guard.bindings = {}
function guard:SetBindingClick(_, key, target) self.bindings[key] = target end
function guard:ClearBinding(key) self.bindings[key] = nil end
guard.attrs = { ["xiv-keys"] = 2, ["xiv-key-1"] = "PADLTRIGGER", ["xiv-click-1"] = "XIVForeverTriggerL",
    ["xiv-key-2"] = "PADRSHOULDER", ["xiv-click-2"] = "XIVForeverSetKey" }
run(snippets.GUARD, guard, nil, nil, "watch")
check("in a fight the guard keeps the triggers and R1",
    guard.bindings.PADLTRIGGER == "XIVForeverTriggerL" and guard.bindings.PADRSHOULDER == "XIVForeverSetKey")
check("and asks to run again at the next state check", guard.attrs["state-xivguard"] == "next")
guard.bindings.PADLTRIGGER = nil
run(snippets.GUARD, guard, nil, nil, "next")
check("its own reschedule does nothing", guard.bindings.PADLTRIGGER == nil)
run(snippets.GUARD, guard, nil, nil, "watch")
check("the next check takes them again", guard.bindings.PADLTRIGGER == "XIVForeverTriggerL")
run(snippets.GUARD, guard, nil, nil, "idle")
check("after the fight it lets go, so windows get the triggers again", next(guard.bindings) == nil)

guard.attrs["xiv-trigger-1"] = true
run(snippets.GUARD, guard, nil, nil, "watch")
env.owner = guard
run(snippets.EDITOR_SHOW, {})
check("in a fight the game's hotbar editor opening makes the guard let go of the triggers, so the editor sees L2 and R2",
    guard.attrs["xiv-editor"] == true and guard.bindings.PADLTRIGGER == nil and guard.bindings.PADRSHOULDER == "XIVForeverSetKey")
run(snippets.GUARD, guard, nil, nil, "watch")
check("and its re-checks leave them alone while the editor is open", guard.bindings.PADLTRIGGER == nil
    and guard.bindings.PADRSHOULDER == "XIVForeverSetKey")
run(snippets.EDITOR_HIDE, {})
check("closing the editor takes them back at once", guard.attrs["xiv-editor"] == false
    and guard.bindings.PADLTRIGGER == "XIVForeverTriggerL")
guard.bindings = {}
guard.attrs["state-xivguard"] = "idle"
run(snippets.EDITOR_SHOW, {})
check("out of a fight the guard holds nothing, so the editor opening only notes it", guard.attrs["xiv-editor"] == true
    and next(guard.bindings) == nil)
run(snippets.EDITOR_HIDE, {})
check("and closing it binds nothing", guard.attrs["xiv-editor"] == false and next(guard.bindings) == nil)
env.owner = header

local keybindsSource = io.open(arg[1] .. "/Keybinds.lua"):read("*a")
local selectApply = keybindsSource:match("local SELECT_APPLY = %[%[(.-)%]%]")
local selectYield = keybindsSource:match("local SELECT_YIELD = %[%[(.-)%]%]")
local clock = 0
local function stamped(h)
    h.at = {}
    function h:ClearBindings() self.bindings, self.at = {}, {} end
    function h:SetBindingClick(_, key, target) clock = clock + 1 self.bindings[key], self.at[key] = target, clock end
    h.SetBinding = h.SetBindingClick
end
local function winner(key, ...)
    local best, at = nil, 0
    for _, h in ipairs({ ... }) do
        if h.bindings[key] and h.at[key] > at then
            best, at = h.bindings[key], h.at[key]
        end
    end
    return best
end
local plainClear, plainClick, plainBind = header.ClearBindings, header.SetBindingClick, header.SetBinding
reset()
stamped(header)
local select = handle("XIVForeverSelect")
select.bindings, select.refs = {}, { ["xiv-crossbar"] = header }
stamped(select)
select.GetFrameRef, select.RunAttribute = header.GetFrameRef, header.RunAttribute
select.attrs = { ["xiv-apply"] = selectApply, ["xiv-apply-yield"] = selectYield, ["xiv-nattack"] = 1, ["xiv-hold"] = true,
    ["xiv-attack-1"] = "PAD3", ["xiv-attack-button"] = "XIVForeverInteractAttack", ["xiv-nselect"] = 1,
    ["xiv-select-1"] = "PAD1" }
press("R")
select.attrs["xiv-attack"] = 1
select:RunAttribute("xiv-apply")
check("a binding commit with R2 held: Select binding X alone leaves the cross hotbar to take it back",
    winner("PAD3", header, select) == "XIVForeverInteractAttack")
header:RunAttribute("xiv-apply")
check("and the cross hotbar's own commit listener, run after Select's, keeps X", winner("PAD3", header, select) == "XIVForeverPress6")
select.attrs["xiv-attack"] = nil
select:RunAttribute("xiv-apply-yield")
select.attrs["xiv-attack"] = 1
select:RunAttribute("xiv-apply-yield")
check("a hostile target with R2 held: X stays on the cross hotbar after Select binds it to start attacking",
    winner("PAD3", header, select) == "XIVForeverPress6")
select.attrs["xiv-attack"] = nil
select.attrs["xiv-act"] = 1
select:RunAttribute("xiv-apply-yield")
check("the target dying with R2 held: A stays on the cross hotbar after Select binds it to interact",
    winner("PAD1", header, select) == "XIVForeverPress8")
release("R")
check("letting go of R2 hands A back to Select", winner("PAD1", header, select) == "INTERACTTARGET")
select:RunAttribute("xiv-apply")
check("and Select binding again leaves the put-away cross hotbar alone", next(header.bindings) == nil)
select.attrs["xiv-act"] = nil
select.attrs["xiv-fresh"] = 1
select:RunAttribute("xiv-apply")
check("a new enemy in front with Target only off: Select leaves Interact as the game has it", next(select.bindings) == nil)
select.attrs["xiv-fresh-on"] = 1
select.attrs["xiv-fresh-button"] = "XIVForeverInteractTarget"
select:RunAttribute("xiv-apply")
check("with it on, A and X only target the new enemy", select.bindings.PAD3 == "XIVForeverInteractTarget"
    and select.bindings.PAD1 == nil)
select.attrs["xiv-nattack"], select.attrs["xiv-attack-2"] = 2, "PAD1"
select.attrs["xiv-hold"] = nil
select.attrs["xiv-fresh"] = nil
select.attrs["xiv-attack"] = 1
select.attrs["xiv-act"] = 1
select:RunAttribute("xiv-apply")
check("once it's targeted, without Attack never turns off, A interacts and X goes back to the game",
    select.bindings.PAD1 == "INTERACTTARGET" and select.bindings.PAD3 == nil)
select.attrs["xiv-hold"] = true
select:RunAttribute("xiv-apply")
check("and with it, both start the attack", select.bindings.PAD1 == "XIVForeverInteractAttack"
    and select.bindings.PAD3 == "XIVForeverInteractAttack")
select.attrs["xiv-attack"] = nil
select.attrs["xiv-loot"] = 1
select.attrs["xiv-nloot"], select.attrs["xiv-loot-1"], select.attrs["xiv-loot-2"] = 2, "PAD1", "PAD4"
select:RunAttribute("xiv-apply")
check("a corpse without the game's bar: A interacts", select.bindings.PAD1 == "INTERACTTARGET" and select.bindings.PAD4 == nil)
select.attrs["xiv-loot-button"] = "GameTopBarInteract"
select:RunAttribute("xiv-apply")
check("a corpse: A and a bound Interact press the game's own button, so holding them reverses Auto Loot",
    select.bindings.PAD1 == "GameTopBarInteract" and select.bindings.PAD4 == "GameTopBarInteract"
    and select.bindings.PAD3 == nil)
press("R")
select:RunAttribute("xiv-apply-yield")
check("a corpse with R2 held: A stays on the cross hotbar", winner("PAD1", header, select) == "XIVForeverPress8")
release("R")
select.attrs["xiv-loot"] = nil
select:RunAttribute("xiv-apply")
check("someone to talk to: A interacts at once", select.bindings.PAD1 == "INTERACTTARGET" and select.bindings.PAD4 == nil)
select.attrs["xiv-act"] = nil
select.attrs["xiv-object"] = true
select:RunAttribute("xiv-apply")
check("a chest: holding reverses it too", select.bindings.PAD1 == "GameTopBarInteract")
select.attrs["xiv-attack"] = 1
select:RunAttribute("xiv-apply")
check("an enemy target still comes first", select.bindings.PAD1 == "XIVForeverInteractAttack")
header.ClearBindings, header.SetBindingClick, header.SetBinding = plainClear, plainClick, plainBind

local windowFocus = keybindsSource:match("local WINDOW_FOCUS = %[%[(.-)%]%]")
local windowLeft = keybindsSource:match("local WINDOW_LEFT = %[%[(.-)%]%]")
local icon = { shown = true }
function icon:IsShown() return self.shown end
local windows = handle("XIVForeverWindowFocus")
windows.refs = { ["xiv-select"] = select }
windows.GetFrameRef = header.GetFrameRef
function windows:GetParent() return icon end
for name, value in pairs({ ["xiv-attack"] = 1, ["xiv-hold"] = true, ["xiv-nattack"] = 1, ["xiv-attack-1"] = "PAD1" }) do
    select.attrs[name] = value
end
select.attrs["xiv-fresh"] = nil
select:RunAttribute("xiv-apply")
icon.shown = false
run(windowFocus, windows)
check("out of a fight a window taking the controller changes nothing here", select.bindings.PAD1 == "XIVForeverInteractAttack")
select.attrs["xiv-fight"] = 1
icon.shown = true
run(windowFocus, windows)
check("in a fight, hiding the whole screen isn't a window", select.bindings.PAD1 == "XIVForeverInteractAttack")
icon.shown = false
run(windowFocus, windows)
check("in a fight a window that takes the controller gets A", next(select.bindings) == nil)
select:RunAttribute("xiv-apply-yield")
check("and keeps it when the target changes", next(select.bindings) == nil)
icon.shown = true
select.attrs["xiv-attack"], select.attrs["xiv-attack-1"] = 1, "PAD1"
guard.RunAttribute = header.RunAttribute
guard.attrs["xiv-lend"] = snippets.LEND
guard.attrs["xiv-trigger-1"] = true
windows.refs["xiv-guard"] = guard
icon.shown = false
run(snippets.GUARD, guard, nil, nil, "watch")
run(windowFocus, windows)
check("the window gets R1 too, and the triggers stay with the hotbar",
    guard.bindings.PADRSHOULDER == nil and guard.bindings.PADLTRIGGER == "XIVForeverTriggerL")
guard.bindings.PADLTRIGGER = nil
run(snippets.GUARD, guard, nil, nil, "watch")
check("the guard's re-checks leave R1 with it", guard.bindings.PADRSHOULDER == nil and guard.bindings.PADLTRIGGER == "XIVForeverTriggerL")
local owner = handle("XIVForeverBindOwner")
owner.bindings = {}
owner.SetBindingClick, owner.SetBinding, owner.RunAttribute = header.SetBindingClick, header.SetBinding, header.RunAttribute
local bindsFile = assert(io.open(arg[1] .. "/Binds.lua"))
owner.attrs = { ["xiv-return"] = bindsFile:read("*a"):match('"xiv%-return", %[%[(.-)%]%]'), ["xiv-keys"] = 2,
    ["xiv-key-1"] = "PAD2", ["xiv-target-1"] = "XIVForeverDo_clearTarget", ["xiv-key-2"] = "PADDUP", ["xiv-target-2"] = "TESTCOMMAND", ["xiv-command-2"] = true }
bindsFile:close()
windows.refs["xiv-owner"] = owner
icon.shown = true
run(windowLeft, windows)
check("leaving the window hands back every key it had", owner.bindings.PAD2 == "XIVForeverDo_clearTarget" and owner.bindings.PADDUP == "TESTCOMMAND")
run(snippets.GUARD, guard, nil, nil, "watch")
check("and R1", guard.bindings.PADRSHOULDER == "XIVForeverSetKey")
check("leaving the window gives A back to the fight at once", select.bindings.PAD1 == "XIVForeverInteractAttack")
select.bindings = {}
run(windowLeft, windows)
check("the game showing its bar again, as it does while L1 is held, takes nothing", next(select.bindings) == nil)

print(failed and "SOME FAILED" or "ALL PASSED")
if failed then
    os.exit(1)
end
