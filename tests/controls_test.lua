local dir = arg[1]
local failed = false

local function check(label, cond) print((cond and "ok   " or "FAIL ") .. label) if not cond then failed = true end end

local ns = { DEFAULTS = {}, loaders = {} }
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
local SLOTS = { PAD1 = true, PAD2 = true, PAD3 = true, PAD4 = true, PADDUP = true, PADDDOWN = true, PADDLEFT = true, PADDRIGHT = true }
ns.Pad = { LEFT_TRIGGER = "PADLTRIGGER", RIGHT_TRIGGER = "PADRTRIGGER", isSlotKey = function(key) return SLOTS[key] == true end,
    keyName = function(key) return key end }
for _, file in ipairs({ "Words.lua", "Actions.lua", "Controls.lua" }) do
    assert(loadfile(dir .. "/" .. file))("XIVForever", ns)
end
local controls = ns.Controls
local function load(db)
    XIVForeverDB = db
    for _, fn in ipairs(ns.loaders) do fn() end
end

load({})
check("every action follows the WoW preset with nothing saved", controls.value("character") == "PADLSHOULDER+PADRSHOULDER+PAD4"
    and controls.value("jump") == "" and next(XIVForeverDB) == nil)
local cells = controls.cells("nextEnemy")
check("a row has two cells", #cells == 2 and cells[1] == "PADRSHOULDER" and cells[2] == "TRIGGER+PADRSHOULDER")
check("each action's setting defaults to following the preset", ns.DEFAULTS.bind_character == false and ns.DEFAULTS.controls == "xivforever")

controls.assign("jump", 1, "PADLSHOULDER+PADRSHOULDER+PAD4")
check("taking another row's chord clears it there", XIVForeverDB.bind_jump == "PADLSHOULDER+PADRSHOULDER+PAD4"
    and XIVForeverDB.bind_character == "" and controls.owner("PADLSHOULDER+PADRSHOULDER+PAD4").key == "jump")
controls.assign("jump", 2, "PADLSHOULDER+PADRSHOULDER+PAD4")
check("and the same chord in its own other cell moves there", XIVForeverDB.bind_jump == "|PADLSHOULDER+PADRSHOULDER+PAD4")
controls.assign("character", 1, "PADLSHOULDER+PADRSHOULDER+PAD4")
controls.assign("jump", 2, "")
check("a row back on its preset value saves nothing", XIVForeverDB.bind_character == nil and XIVForeverDB.bind_jump == nil)

controls.assign("xhbLeft", 1, "PADLSHOULDER")
check("a held button swaps with the hold row that had it", XIVForeverDB.bind_xhbLeft == "PADLSHOULDER"
    and controls.value("navMod") == "PADLTRIGGER")
check("and leaves chord rows that use it alone", controls.value("prevEnemy") == "TRIGGER+PADLSHOULDER")
XIVForeverDB.bind_xhbLeft = nil
XIVForeverDB.bind_navMod = nil

local function supported(key, chord) return controls.supported(ns.Actions.get(key), chord) end
check("a generic action takes a button alone, a trigger chord off the slots, or an L1 + R1 chord",
    supported("jump", "PADLSTICK") and supported("jump", "TRIGGER+PADRSTICK") and supported("jump", "PADLSHOULDER+PADRSHOULDER+PAD1"))
check("but not a cross hotbar slot under a trigger, nor L1 or R1 on the layer",
    not supported("jump", "TRIGGER+PAD1") and not supported("jump", "TRIGGER+PADDUP") and not supported("jump", "PADLSHOULDER+PADRSHOULDER+PADLSHOULDER"))
check("a keyboard key goes only to rows that run an action", supported("jump", "CTRL-J") and not supported("xhbLeft", "CTRL-J"))
check("zoom takes only the stick on the layer", supported("zoom", "PADLSHOULDER+PADRSHOULDER+PADRSTICKVERTICAL")
    and not supported("zoom", "PADRSTICKVERTICAL") and not supported("jump", "PADLSHOULDER+PADRSHOULDER+PADRSTICKVERTICAL"))
check("the duty action and editor take only a trigger chord", supported("dutyAction", "TRIGGER+PADRSTICK") and not supported("dutyAction", "PADRSTICK"))
check("a hold row takes one button, but not a cross hotbar slot button", supported("setPick", "PADLSHOULDER")
    and not supported("setPick", "TRIGGER+PADLSHOULDER") and not supported("xhbLeft", "PAD1") and supported("navUp", "PAD1"))
XIVForeverDB = { bind_xhbLeft = "" }
check("a required row with nothing falls back to the preset", controls.padKey(ns.Actions.get("xhbLeft")) == "PADLTRIGGER")
check("the trigger rows give the module their button", controls.padKey(ns.Actions.get("dutyAction")) == "PADRSTICK")

local function capture(key, down, released)
    local set = {}
    for _, button in ipairs(down) do set[button] = true end
    return controls.capture(ns.Actions.get(key), set, released)
end
check("the button let go is the key, and the others held are the chord's holds in a fixed order",
    capture("jump", { "PADRSHOULDER", "PAD1", "PADLSHOULDER" }, "PAD1") == "PADLSHOULDER+PADRSHOULDER+PAD1")
check("either trigger held reads as a trigger", capture("jump", { "PADRTRIGGER", "PADRSTICK" }, "PADRSTICK") == "TRIGGER+PADRSTICK")
check("a held button that can't be held, or both triggers, makes no chord", capture("jump", { "PAD1", "PAD2" }, "PAD2") == nil
    and capture("jump", { "PADLTRIGGER", "PADRTRIGGER", "PADRSTICK" }, "PADRSTICK") == nil)
check("zoom reads a push either way as the stick's up and down", capture("zoom", { "PADLSHOULDER", "PADRSHOULDER", "PADRSTICKDOWN" }, "PADRSTICKDOWN")
    == "PADLSHOULDER+PADRSHOULDER+PADRSTICKVERTICAL")
check("a trigger let go alone is that trigger", capture("xhbLeft", { "PADLTRIGGER" }, "PADLTRIGGER") == "PADLTRIGGER")
check("an action can't sit on a cross hotbar trigger alone", not supported("jump", "PADLTRIGGER") and supported("setPick", "PADLTRIGGER"))
local parts = controls.parts("TRIGGER+PAD1")
check("a trigger chord shows both triggers, then the button", #parts == 3 and parts[1].key == "PADLTRIGGER"
    and parts[2].key == "PADRTRIGGER" and parts[2].join == "/" and parts[3].key == "PAD1" and parts[3].join == nil)
check("an empty cell reads Not Assigned", controls.describe("") == "Not Assigned" and controls.describeValue("jump", false) == "Not Assigned")

load({ xhbKeyLeft = "PADLSHOULDER", navKeyMod = "PADLTRIGGER", menuKey = "PADBACK|F10", dutyKeyNav = "PADFORWARD", xhbKeyDuty = "PADLSTICK",
    keySheathe = false, keyPoint = "friend", keyLayer = false })
local db = XIVForeverDB
check("old button settings move to their rows", db.bind_xhbLeft == "PADLSHOULDER" and db.bind_navMod == "PADLTRIGGER"
    and db.bind_mainMenu == "PADBACK|F10" and db.bind_hudSelect == "PADFORWARD" and db.bind_dutyAction == "TRIGGER+PADLSTICK")
check("the stick click switches move too", db.bind_stance == "" and db.bind_point == "" and db.bind_pointFriend == "PADRSTICK")
check("a layer turned off clears every layer row, zoom too", db.bind_character == "" and db.bind_zoom == "" and db.bind_autoRun == "")
check("and the old keys go", db.xhbKeyLeft == nil and db.menuKey == nil and db.keyLayer == nil and db.keyPoint == nil and db.keySheathe == nil)

load({ keyPoint = "game" })
check("R3 left to the game clears Point", XIVForeverDB.bind_point == "" and XIVForeverDB.keyPoint == nil)
load({ keyPoint = "both" })
check("R3 saved at its old default keeps Point", XIVForeverDB.bind_point == nil and XIVForeverDB.keyPoint == nil)

load({ xhbSetTap = "set" })
check("an R1 tap that stepped sets keeps doing so", XIVForeverDB.bind_setNext == "PADRSHOULDER"
    and XIVForeverDB.bind_nextEnemy == "TRIGGER+PADRSHOULDER" and XIVForeverDB.xhbSetTap == nil)

load({ xhbKeySet = "PADLSHOULDER" })
check("a set key moved to L1 takes the next-enemy tap with it", XIVForeverDB.bind_setPick == "PADLSHOULDER"
    and XIVForeverDB.bind_nextEnemy == "PADLSHOULDER|TRIGGER+PADLSHOULDER" and XIVForeverDB.bind_prevEnemy == "")

load({ xhbKeySet = "PADRSHOULDER" })
check("a set key left on R1 saves nothing", XIVForeverDB.bind_setPick == nil and XIVForeverDB.bind_nextEnemy == nil)

XIVForeverDB = { controls = "xiv" }
check("the XIV preset taps R1 for the next set and holds it to pick one",
    controls.tapOf("PADRSHOULDER") == ns.Actions.get("setNext") and controls.value("setPick") == "PADRSHOULDER")
check("L1 chords are allowed for actions, L1 + right stick for zoom",
    controls.supported(ns.Actions.get("hideUI"), "PADLSHOULDER+PADBACK")
    and controls.supported(ns.Actions.get("stance"), "PADLSHOULDER+PADRSHOULDER")
    and controls.supported(ns.Actions.get("zoom"), "PADLSHOULDER+PADRSTICKVERTICAL"))
check("but not L1 + a trigger, or for buttons with a fixed job",
    not controls.supported(ns.Actions.get("hideUI"), "PADLSHOULDER+PADLTRIGGER")
    and not controls.supported(ns.Actions.get("navUp"), "PADLSHOULDER+PADDUP"))
check("L1's shortcuts are listed for the L1 hold", #controls.generic(controls.L1) == 9)
XIVForeverDB = {}
check("today's preset taps R1 for the next enemy", controls.tapOf("PADRSHOULDER") == ns.Actions.get("nextEnemy"))

load({ controls = "xiv", bind_jump = "PAD3" })
check("an install already on XIV keeps its rows as XIV's", XIVForeverDB.controlsRows == "xiv")
ns.store("controls", "xivforever")
controls.switch()
check("leaving a preset keeps its changed rows under its name", XIVForeverDB.bind_jump == nil
    and XIVForeverDB.controlsKept.xiv.jump == "PAD3" and XIVForeverDB.controlsRows == nil)
controls.assign("map", 1, "F7")
ns.store("controls", "xiv")
controls.switch()
check("coming back brings them back and keeps the other preset's", XIVForeverDB.bind_jump == "PAD3"
    and XIVForeverDB.bind_map == nil and XIVForeverDB.controlsKept.xivforever.map == "F7" and XIVForeverDB.controlsKept.xiv == nil)
controls.switch()
check("choosing the same preset changes nothing", XIVForeverDB.bind_jump == "PAD3")
controls.reset()
check("Reset to Preset drops this preset's changes only", XIVForeverDB.bind_jump == nil and controls.value("jump") == "PAD4"
    and XIVForeverDB.controlsKept.xivforever.map == "F7")

if failed then
    print("SOME FAILED")
    os.exit(1)
end
print("ALL PASSED")
