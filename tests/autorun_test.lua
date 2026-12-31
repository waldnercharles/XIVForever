local dir = arg[1]
local failed = false

local function check(label, cond) print((cond and "ok   " or "FAIL ") .. label) if not cond then failed = true end end

local combat = false
local inFight = false
local overrides = {}
local wraps = {}
local hooks = {}
local secureHooks = {}
local opened = 0
local handlers = {}
local cvars = { GamePadFaceMovementMaxAngle = "115", GamePadFaceMovementMaxAngleCombat = "115", GamePadStickAxisButtons = "0" }
local temp = {}
local configs = 0
local logged = {}

local runAs
local pad = { buttons = {}, sticks = { { x = 0, y = 0, len = 0 } }, stickCount = 1 }
local pushed = {}

local function newFrame(name)
    local frame = { name = name, attrs = {}, refs = {} }
    function frame:SetAttribute(key, value)
        self.attrs[key] = value
        local hook = hooks[name .. "OnAttributeChanged"]
        if hook then
            hook(self, key, value)
        end
    end
    function frame:GetAttribute(key) return self.attrs[key] end
    function frame:RegisterForClicks() end
    function frame:HookScript(script, fn) hooks[name .. script] = fn end
    function frame:SetScript(script, fn) self.refs[script] = fn end
    function frame:Show() self.shown = true end
    function frame:Hide() self.shown = false end
    function frame:IsShown() return self.shown end
    function frame:Execute(body) runAs(self, body) end
    if name then
        _G[name] = frame
    end
    return frame
end

CreateFrame = function(_, name) return newFrame(name) end
UIParent = newFrame("UIParent")
InCombatLockdown = function() return combat end
SecureHandlerWrapScript = function(frame, script, header, body) wraps[frame.name] = { header = header, body = body } end
SecureHandlerSetFrameRef = function(frame, label, ref) frame.refs[label] = ref end
hooksecurefunc = function(name, fn) secureHooks[name] = fn end
RegisterStateDriver = function(frame, state, rule) frame.drivers = frame.drivers or {} frame.drivers[state] = rule end
SetOverrideBindingClick = function(owner, priority, key, button, click)
    overrides[owner.name] = overrides[owner.name] or {}
    overrides[owner.name][key] = { priority = priority, action = "CLICK " .. button .. ":" .. click }
end
SetOverrideBinding = function(owner, priority, key, command)
    overrides[owner.name] = overrides[owner.name] or {}
    overrides[owner.name][key] = { priority = priority, action = command }
end
ClearOverrideBindings = function(owner) overrides[owner.name] = nil end
GetBindingAction = function(key)
    for _, owner in ipairs({ "XIVForeverAutoRunPush", "XIVForeverAutoRunStop", "XIVForeverAutoRun" }) do
        local bound = overrides[owner] and overrides[owner][key]
        if bound then
            return bound.action
        end
    end
    return ""
end
C_GamePad = {
    ApplyConfigs = function() configs = configs + 1 end,
    GetDeviceMappedState = function() return pad end,
    StickIndexToConfigName = function(index) return index == 0 and "Movement" or "Camera" end,
    ButtonBindingToIndex = function(key)
        return ({ PADLSHOULDER = 8, PADRSHOULDER = 9, PADLTRIGGER = 10, PADRTRIGGER = 11 })[key] or 0
    end,
}

local ns = { DEFAULTS = { gameMoveAngle = 0, gameMoveAngleCombat = 0 }, loaders = {} }
function ns.db()
    if type(XIVForeverDB) ~= "table" then
        XIVForeverDB = {}
    end
    return XIVForeverDB
end
function ns.setting(key)
    local value = ns.db()[key]
    if value == nil then
        return ns.DEFAULTS[key]
    end
    return value
end
function ns.store(key, value)
    if value == ns.DEFAULTS[key] then
        value = nil
    end
    ns.db()[key] = value
end
function ns.onLoad(fn) ns.loaders[#ns.loaders + 1] = fn end
function ns.on(event, fn) handlers[event] = handlers[event] or {} table.insert(handlers[event], fn) return true end
function ns.readCVar(name) return temp[name] or cvars[name] end
function ns.setTempCVar(name, value) temp[name] = value end
function ns.clearTempCVar(name) temp[name] = nil end
ns.Log = { add = function(kind, text) logged[#logged + 1] = kind .. ": " .. text end }
ns.GameSettings = { managed = function() return true end, autoRunning = false }
local l1Seen = {}
ns.Keybinds = {
    l1Held = false,
    l1Changed = function(down)
        if down ~= ns.Keybinds.l1Held then
            ns.Keybinds.l1Held = down
            l1Seen[#l1Seen + 1] = down
        end
    end,
    prepare = function(action) return ns.Controls.route(action) end,
}
ns.Crossbar = {
    ready = true,
    opensLayer = function() return ns.Crossbar.ready end,
    openLayer = function() opened = opened + 1 end,
}
C_CVar = { GetCVar = function(name) return ns.readCVar(name) end }

for _, file in ipairs({ "Words.lua", "Actions.lua", "Controls.lua", "Pad.lua", "AutoRun.lua" }) do
    assert(loadfile(dir .. "/" .. file))("XIVForever", ns)
end
local run = ns.AutoRun
local controls = ns.Controls

local function fire(event)
    for _, fn in ipairs(handlers[event] or {}) do fn() end
end

local header = function() return _G.XIVForeverAutoRun end
local function bound(owner, key)
    local entry = overrides[owner] and overrides[owner][key]
    return entry and entry.action
end

local handles = {}
local function handleOf(frame)
    local handle = handles[frame]
    if handle then
        return handle
    end
    handle = {}
    function handle:SetAttribute(key, value) frame:SetAttribute(key, value) end
    function handle:GetAttribute(key) return frame.attrs[key] end
    function handle:SetBinding(priority, key, command)
        overrides[frame.name] = overrides[frame.name] or {}
        overrides[frame.name][key] = { priority = priority, action = command }
    end
    function handle:ClearBinding(key)
        if overrides[frame.name] then
            overrides[frame.name][key] = nil
        end
    end
    function handle:ClearBindings() overrides[frame.name] = nil end
    function handle:SetBindingClick(priority, key, button)
        self:SetBinding(priority, key, "CLICK " .. button)
    end
    function handle:RunAttribute(name, ...) return runAs(frame, frame.attrs[name], ...) end
    function handle:GetFrameRef(label) return handleOf(frame.refs[label]) end
    handles[frame] = handle
    return handle
end

local env = setmetatable({ PlayerInCombat = function() return inFight end, GetGamePadState = function() return pad end },
    { __index = _G })
runAs = function(frame, body, ...)
    local fn = assert(loadstring("local self = ...\nreturn (function(...)\n" .. body .. "\nend)(select(2, ...))"))
    setfenv(fn, env)
    return fn(handleOf(frame), ...)
end

local VECTOR = { PADLSTICKUP = { 0, 1 }, PADLSTICKDOWN = { 0, -1 }, PADLSTICKLEFT = { -1, 0 }, PADLSTICKRIGHT = { 1, 0 } }
local function lean()
    local x, y = 0, 0
    for key in pairs(pushed) do
        x = x + VECTOR[key][1]
        y = y + VECTOR[key][2]
    end
    local len = math.sqrt(x * x + y * y)
    local scale = len > 0 and 1 / len or 0
    pad.sticks[1] = { x = x * scale, y = y * scale, len = len > 0 and 1 or 0 }
end

local function stick(key, down)
    pushed[key] = down or nil
    lean()
    local fn = assert(loadstring("local self, button, down, owner = ...\n" .. wraps.XIVForeverAutoRunStick.body))
    setfenv(fn, env)
    fn(_G.XIVForeverAutoRunStick, key, down, handleOf(header()))
    hooks.XIVForeverAutoRunStickOnClick(_G.XIVForeverAutoRunStick, key, down)
end

local function hold(down)
    pad.buttons[9] = down or nil
    local fn = assert(loadstring("local self, button, down, owner = ...\n" .. wraps.XIVForeverL1Hold.body))
    setfenv(fn, env)
    fn(_G.XIVForeverL1Hold, "LeftButton", down, handleOf(header()))
end

local function tick()
    local frame = header()
    if frame.attrs["state-xivmove"] ~= "tick" then
        return false
    end
    frame.attrs["state-xivmove"] = "idle"
    runAs(frame, "local newstate = 'idle'\n" .. frame.attrs["_onstate-xivmove"])
    return true
end

local function l1()
    return bound("XIVForeverAutoRun", "PADLSHOULDER")
end

run.apply()
check("with Auto-run off L1, the stick has no bindings and the stick setting is left alone",
    next(overrides.XIVForeverAutoRun or {}) == nil and temp.GamePadStickAxisButtons == nil and configs == 0 and not run.on)
check("and Auto-run's own chords claim as before", not run.takes({ action = ns.Actions.get("autoRun"), chord = "PADLSHOULDER+PADRSHOULDER+PADLSTICK" }))

controls.assign("autoRun", 2, "PADLSHOULDER")
run.apply()
check("Auto-run on L1 alone is taken off the plain claims", run.takes({ action = ns.Actions.get("autoRun"), chord = "PADLSHOULDER" })
    and not run.takes({ action = ns.Actions.get("jump"), chord = "PADLSHOULDER" }))
check("each left stick direction reaches the tracker, under any other binding", bound("XIVForeverAutoRun", "PADLSTICKUP") == "CLICK XIVForeverAutoRunStick:PADLSTICKUP"
    and bound("XIVForeverAutoRun", "PADLSTICKDOWN") == "CLICK XIVForeverAutoRunStick:PADLSTICKDOWN"
    and overrides.XIVForeverAutoRun.PADLSTICKLEFT.priority == false)
check("the stick's directions become keys for the session", temp.GamePadStickAxisButtons == "1" and configs == 1 and run.on)
check("L1 keeps its usual job while the stick is centred", l1() == nil)

stick("PADLSTICKRIGHT", true)
check("pushing right makes L1 Auto-run, under any other binding", l1() == "STARTAUTORUN" and overrides.XIVForeverAutoRun.PADLSHOULDER.priority == false)
stick("PADLSTICKRIGHT", false)
check("letting go gives L1 back", l1() == nil)
stick("PADLSTICKDOWN", true)
check("pulling back counts too, since you turn to face the stick", l1() == "STARTAUTORUN")
stick("PADLSTICKDOWN", false)
stick("PADLSTICKUP", true)
stick("PADLSTICKRIGHT", true)
stick("PADLSTICKUP", false)
check("a diagonal keeps it while one of its directions is held", l1() == "STARTAUTORUN")
stick("PADLSTICKRIGHT", false)
check("and drops it once both are let go", l1() == nil)
check("the log says when the stick's keys arrive and what L1 does", logged[#logged] == "autorun: PADLSTICKRIGHT up, L1 ")

XIVForeverDB.gameMoveAngle = 180
run.angles()
stick("PADLSTICKRIGHT", true)
check("with the strafe angle at 180, a sideways push strafes, so L1 stays", l1() == nil)
stick("PADLSTICKRIGHT", false)
stick("PADLSTICKDOWN", true)
check("and so does a backward push", l1() == nil)
stick("PADLSTICKDOWN", false)
stick("PADLSTICKUP", true)
check("forward still counts", l1() == "STARTAUTORUN")
stick("PADLSTICKUP", false)

XIVForeverDB.gameMoveAngle = 0
XIVForeverDB.gameMoveAngleCombat = 180
run.angles()
inFight = true
stick("PADLSTICKRIGHT", true)
check("in a fight, the fight's strafe angle decides", l1() == nil)
stick("PADLSTICKRIGHT", false)
inFight = false
stick("PADLSTICKRIGHT", true)
check("and out of it, the usual one", l1() == "STARTAUTORUN")
stick("PADLSTICKRIGHT", false)
XIVForeverDB.gameMoveAngleCombat = nil

ns.GameSettings.managed = function() return false end
run.angles()
stick("PADLSTICKRIGHT", true)
check("with game settings left to the game, its own strafe angle decides: 115 strafes sideways", l1() == nil)
stick("PADLSTICKRIGHT", false)
stick("PADLSTICKDOWN", true)
check("and turns you around backwards", l1() == "STARTAUTORUN")
stick("PADLSTICKDOWN", false)
ns.GameSettings.managed = function() return true end
run.angles()

ns.GameSettings.autoRunning = true
run.steer()
check("while auto-running out of a fight, L1 alone stops it", bound("XIVForeverAutoRunStop", "PADLSHOULDER") == "STOPAUTORUN"
    and overrides.XIVForeverAutoRunStop.PADLSHOULDER.priority == false)
fire("PLAYER_REGEN_DISABLED")
combat = true
check("a fight takes that away, since it can't be put back until the fight ends", bound("XIVForeverAutoRunStop", "PADLSHOULDER") == nil)
run.steer()
check("and nothing changes it during the fight", bound("XIVForeverAutoRunStop", "PADLSHOULDER") == nil)
combat = false
fire("PLAYER_REGEN_ENABLED")
check("after the fight it comes back if you're still running", bound("XIVForeverAutoRunStop", "PADLSHOULDER") == "STOPAUTORUN")
ns.GameSettings.autoRunning = false
run.steer()
check("stopping gives L1 back", bound("XIVForeverAutoRunStop", "PADLSHOULDER") == nil)

local function undo(key)
    return bound("XIVForeverAutoRunUndo", key)
end

ns.Pad.SET_KEY, ns.Pad.LEFT_TRIGGER, ns.Pad.RIGHT_TRIGGER = "PADRSHOULDER", "PADLTRIGGER", "PADRTRIGGER"
local function follow()
    if run.kept.shown then
        run.kept.refs.OnUpdate(run.kept)
    end
end
local function start() secureHooks.StartAutoRun() end
local function stop() secureHooks.StopAutoRun() end
local function stand() fire("PLAYER_STOPPED_MOVING") end

pad.buttons[9] = true
stick("PADLSTICKUP", true)
start()
check("when L1 starts Auto-run, R1 in the same press stops it, over the crossbar's R1",
    undo("PADRSHOULDER") == "STOPAUTORUN" and undo("SHIFT-PADRSHOULDER") == "STOPAUTORUN"
    and overrides.XIVForeverAutoRunUndo.PADRSHOULDER.priority == true and run.undo.shown)
pad.buttons[10] = true
stop()
check("which gives R1 back and opens the L1 + R1 layer instead", undo("PADRSHOULDER") == nil and not run.undo.shown
    and not run.armed and opened == 1)
pad.buttons[10] = nil

start()
pad.buttons[9] = nil
run.undo.refs.OnUpdate(run.undo)
check("letting go of L1 first gives R1 back untouched", undo("PADRSHOULDER") == nil and not run.undo.shown and opened == 1)
follow()
pad.buttons[9] = true
start()
check("once L1 has started it, L1 + R1 leaves it running: R1 goes straight to the layer", undo("PADRSHOULDER") == nil and not run.armed)
stick("PADLSTICKUP", false)
follow()
start()
check("with the stick let go as well", undo("PADRSHOULDER") == nil and run.kept.shown)
follow()
stick("PADLSTICKUP", true)
follow()
check("pushing the stick again ends Auto-run", not run.kept.shown)
start()
check("so the next L1 starts it again, and R1 can stop it", undo("PADRSHOULDER") == "STOPAUTORUN")
stop()

start()
pad.buttons[9] = nil
run.undo.refs.OnUpdate(run.undo)
stick("PADLSTICKUP", false)
follow()
pad.buttons[9] = true
stop()
check("when L1 stops Auto-run, R1 in the same press starts it again", undo("PADRSHOULDER") == "STARTAUTORUN")
pad.buttons[10] = true
start()
check("and opens the layer too, with Auto-run on", undo("PADRSHOULDER") == nil and opened == 2 and run.kept.shown)
pad.buttons[10] = nil
stand()
check("standing still ends it", not run.kept.shown)

pad.buttons[10] = true
start()
check("a start with R1 already down leaves R1 alone", undo("PADRSHOULDER") == nil)
stand()
pad.buttons[10], pad.buttons[12] = nil, true
start()
check("and so does one with a trigger held, where R1 cycles targets", undo("PADRSHOULDER") == nil)
stand()
pad.buttons[12] = nil
ns.Crossbar.ready = false
start()
check("and one where L1 + R1 opens no layer", undo("PADRSHOULDER") == nil)
stand()
ns.Crossbar.ready = true
combat = true
start()
check("and one in a fight, where bindings can't change", undo("PADRSHOULDER") == nil)
stand()
combat = false

start()
fire("PLAYER_REGEN_DISABLED")
check("a fight starting mid-press gives R1 back", undo("PADRSHOULDER") == nil and not run.armed and not run.undo.shown)
stand()
pad.buttons[9] = nil

combat = true
controls.assign("autoRun", 2, "")
run.apply()
check("a change in a fight waits", run.pending and run.on and bound("XIVForeverAutoRun", "PADLSTICKUP") ~= nil)
combat = false
fire("PLAYER_REGEN_ENABLED")
check("and lands after it: no stick bindings, the stick setting back to yours", not run.pending and not run.on
    and next(overrides.XIVForeverAutoRun or {}) == nil and temp.GamePadStickAxisButtons == nil and configs == 2)
ns.GameSettings.autoRunning = true
run.steer()
check("and auto-running no longer takes L1", bound("XIVForeverAutoRunStop", "PADLSHOULDER") == nil)

ns.GameSettings.autoRunning = false
run.steer()
XIVForeverDB.controls = "xiv"
run.apply()
check("the XIV preset's L1 holds the shortcuts while the stick is centred", l1() == "CLICK XIVForeverL1Hold"
    and overrides.XIVForeverAutoRun.PADLSHOULDER.priority == false and run.on)
hold(true)
check("holding L1 puts its chords on their buttons, over the others",
    bound("XIVForeverAutoRun", "PADBACK") == "TOGGLEUI" and bound("XIVForeverAutoRun", "PADFORWARD") == "SCREENSHOT"
    and bound("XIVForeverAutoRun", "PADRSHOULDER") == "CLICK XIVForeverDo_stanceMount" and overrides.XIVForeverAutoRun.PADBACK.priority == true)
check("and tells the camera, for L1 + right stick zoom", l1Seen[#l1Seen] == true)
stick("PADLSTICKUP", true)
check("moving while L1 is held leaves L1 alone until you let go", l1() == "CLICK XIVForeverL1Hold")
hold(false)
check("letting go takes the chords back off and makes L1 Auto-run, since you're moving",
    bound("XIVForeverAutoRun", "PADBACK") == nil and bound("XIVForeverAutoRun", "PADRSHOULDER") == nil and l1() == "STARTAUTORUN"
    and l1Seen[#l1Seen] == false)
stick("PADLSTICKUP", false)
check("stopping gives L1 back to the shortcuts", l1() == "CLICK XIVForeverL1Hold")
check("and the check while you move ends", tick() and not tick())

stick("PADLSTICKLEFT", true)
pushed.PADLSTICKLEFT = nil
lean()
check("a stick key that never comes back up leaves L1 on Auto-run for a moment", l1() == "STARTAUTORUN")
tick()
check("until the next check sees the stick centred", l1() == "CLICK XIVForeverL1Hold" and not tick())

stick("PADLSTICKUP", true)
pad.buttons[9] = true
tick()
check("L1 pressed while moving starts Auto-run and still holds the shortcuts a moment later",
    l1() == "STARTAUTORUN" and bound("XIVForeverAutoRun", "PADBACK") == "TOGGLEUI" and l1Seen[#l1Seen] == true)
stick("PADLSTICKUP", false)
tick()
check("stopping while L1 is still down keeps the shortcuts and leaves L1 alone", l1() == "STARTAUTORUN"
    and bound("XIVForeverAutoRun", "PADRSHOULDER") == "CLICK XIVForeverDo_stanceMount")
pad.buttons[9] = nil
tick()
check("letting go of L1 takes them off and gives L1 back", bound("XIVForeverAutoRun", "PADBACK") == nil
    and l1() == "CLICK XIVForeverL1Hold" and l1Seen[#l1Seen] == false and not tick())

hold(true)
check("holding L1 standing still makes a push on the stick Auto-run, as L1 + left stick does",
    bound("XIVForeverAutoRunPush", "PADLSTICKUP") == "STARTAUTORUN" and overrides.XIVForeverAutoRunPush.PADLSTICKUP.priority == true
    and bound("XIVForeverAutoRunPush", "PADLSTICKRIGHT") == "STARTAUTORUN")
hold(false)
check("and letting go gives the stick back", overrides.XIVForeverAutoRunPush == nil)

controls.assign("autoRun", 1, "PADLSTICK")
run.apply()
check("with Auto-run moved off L1, L1 only holds the shortcuts, and the stick is left alone",
    l1() == "CLICK XIVForeverL1Hold" and bound("XIVForeverAutoRun", "PADLSTICKUP") == nil and not run.on)
XIVForeverDB = {}
run.apply()
check("back on the XIV Forever preset, L1 is the game's again", next(overrides.XIVForeverAutoRun or {}) == nil)

if failed then
    os.exit(1)
end
print("ALL PASSED")
