local dir = arg[1]
local failed = false

local function check(name, ok, detail)
    if not ok then
        failed = true
        print("FAIL " .. name .. (detail and (": " .. tostring(detail)) or ""))
    end
end

local now, combat, enabled = 100, false, true
local timers, asked = {}, {}
local spent = { [-1] = { 0, 44, 7 }, [5] = { 17, 34, 0 } }
local valid = true
local level = { A = 60, B = 60, C = 9, D = 60 }
local near = { A = true, B = true, C = true, D = true }

GetTime = function() return now end
InCombatLockdown = function() return combat end
C_Timer = { After = function(delay, fn) timers[#timers + 1] = { at = now + delay, fn = fn } end }
Constants = { TraitConsts = { INSPECT_TRAIT_CONFIG_ID = -1 } }
Enum = { TooltipDataType = { Unit = 2 } }
HIGHLIGHT_FONT_COLOR = { r = 1, g = 1, b = 1 }
local GROUPS = {
    { groupID = 11, displayName = "Arcane", icon = 1 }, { groupID = 12, displayName = "Fire", icon = 2 }, { groupID = 13, displayName = "Frost", icon = 3 },
}
C_Traits = {
    HasValidInspectData = function() return valid end,
    GetConfigInfo = function() return { treeIDs = { 900 } } end,
    GetGroupDisplayInfoByTreeID = function() return GROUPS end,
    GetGroupCurrencyInfo = function(config)
        local list = {}
        for index, group in ipairs(GROUPS) do
            if spent[config][index] > 0 then
                table.insert(list, 1, { traitNodeGroupID = group.groupID, currencyInfos = { { spent = spent[config][index] } } })
            end
        end
        return list
    end,
}
C_PlayerInfo = { GUIDIsPlayer = function(guid) return guid ~= "Creature" end }
UnitGUID = function(unit) return unit == "player" and "Me" or unit end
UnitTokenFromGUID = function(guid) return guid end
UnitLevel = function(unit) return level[unit] end
CanInspect = function(unit) return near[unit] end
hooksecurefunc = function(name, hook)
    local real = _G[name]
    _G[name] = function(...) real(...) hook(...) end
end
NotifyInspect = function(unit) asked[#asked + 1] = unit end

GameTooltip = { lines = {} }
function GameTooltip:IsShown() return self.guid ~= nil end
function GameTooltip:IsTooltipType(kind) return kind == 2 end
function GameTooltip:GetPrimaryTooltipData() return { guid = self.guid } end
function GameTooltip:AddLine(text) self.lines[#self.lines + 1] = text end
function GameTooltip:Show() self.shows = (self.shows or 0) + 1 end
local post = nil
TooltipDataProcessor = { AddTooltipPostCall = function(_, fn) post = fn end }

local handlers = {}
local ns = {
    isSecret = function(value) return value == "secret" end,
    setting = function() return enabled end,
    talentTrees = function() return GROUPS, 5 end,
    on = function(event, fn) handlers[event] = fn end,
}
assert(loadfile(dir .. "/PlayerTalents.lua"))("XIVForever", ns)
handlers.PLAYER_LOGIN()

local function point(guid)
    GameTooltip.guid, GameTooltip.lines = guid, {}
    if guid then
        post(GameTooltip, { guid = guid })
    end
end

local function run(seconds)
    now = now + seconds
    local due, keep = {}, {}
    for _, timer in ipairs(timers) do
        table.insert(timer.at <= now and due or keep, timer)
    end
    timers = keep
    for _, timer in ipairs(due) do timer.fn() end
end

point("Me")
check("your own talents need no asking", GameTooltip.lines[1] == "|T2:14|t Fire 17/34/0" and #timers == 0, GameTooltip.lines[1])

point("A")
check("an unknown player has no line yet", #GameTooltip.lines == 0)
post(GameTooltip, { guid = "A" })
check("a tooltip that refreshes asks once", #timers == 1, #timers)
run(0.4)
check("they are asked about after a short stay", #asked == 1 and asked[1] == "A")
handlers.INSPECT_READY(nil, "A")
check("the answer lands in the open tooltip", GameTooltip.lines[1] == "|T2:14|t Fire 0/44/7" and GameTooltip.shows == 1, GameTooltip.lines[1])
point("A")
check("and is remembered", #GameTooltip.lines == 1 and #timers == 0)

point("B")
run(0.4)
check("a second request waits for the gap", #asked == 1)
run(1.6)
check("and then goes out", #asked == 2 and asked[2] == "B")
point("B")
run(3)
check("no answer isn't asked for again at once", #asked == 2)
run(30)
point("B")
run(0.4)
check("but later it is", #asked == 3)

now = now + 700
point("A")
check("an old answer shows while a new one is on its way", #GameTooltip.lines == 1 and #timers == 1)
run(0.4)
handlers.INSPECT_READY(nil, "A")
check("the new one doesn't add a second line", #GameTooltip.lines == 1 and #asked == 4)

now = now + 100
point("D")
point(nil)
run(0.4)
check("passing over a player asks nothing", #asked == 4)
point("C")
run(0.4)
check("a player without talents isn't asked about", #asked == 4)
near.D = false
point("D")
run(0.4)
check("nor one too far away", #asked == 4)
near.D, combat = true, true
point("D")
run(0.4)
check("nor anyone in a fight", #asked == 4)
combat = false
InspectFrame = { IsShown = function() return true end }
point("D")
run(0.4)
check("nor while you inspect someone", #asked == 4)
InspectFrame = nil

NotifyInspect("D")
now = now + 10
point("D")
run(0.4)
check("a player the game is asking about is left to the game", #asked == 5)
handlers.INSPECT_READY(nil, "D")
check("its answer is used", GameTooltip.lines[1] == "|T2:14|t Fire 0/44/7")

point("Creature")
check("creatures have no line", #GameTooltip.lines == 0 and #timers == 0)
point("secret")
check("a hidden identity is left alone", #GameTooltip.lines == 0 and #timers == 0)
handlers.INSPECT_READY(nil, "secret")
enabled = false
point("A")
check("the option turns it off", #GameTooltip.lines == 0 and #timers == 0)
enabled = true
spent[-1] = { 0, 0, 0 }
handlers.INSPECT_READY(nil, "A")
point("A")
check("no points, no line", #GameTooltip.lines == 0)

if failed then
    os.exit(1)
end
print("ok")
