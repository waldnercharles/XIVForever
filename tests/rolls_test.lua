local dir = arg[1]
local failed = false

local function eq(name, got, want)
    if got ~= want then
        failed = true
        print("FAIL " .. name .. ": expected " .. tostring(want) .. ", got " .. tostring(got))
    end
end

local items = {
    [1] = { "icon1", "Demonic Rune", 8, 2, true, true, true, false, nil, nil, nil, nil, false },
    [2] = { "icon2", "Infernal Headcage", 1, 4, true, false, true, false, 1, nil, nil, nil, false },
    [3] = { "icon3", "Blazefury Medallion", 1, 4, true, true, false, false, nil, 2, nil, nil, true },
}
LOOT_ROLL_INELIGIBLE_REASON1, LOOT_ROLL_INELIGIBLE_REASON2 = "Your class can't use it.", "You can't greed it."
function GetLootRollItemInfo(id) return unpack(items[id] or {}, 1, 13) end
local left = 60000
function GetLootRollTimeLeft() return left end
function GetLootRollItemLink(id) return "|cffffffff|Hitem:" .. id .. "::::|h[Item]|h|r" end
Enum = { EncounterLootDropRollState = { NeedMainSpec = 0, NeedOffSpec = 1, Transmog = 2, Greed = 3, NoRoll = 4, Pass = 5 }, ItemQuality = { Uncommon = 2, Rare = 3, Epic = 4, Legendary = 5 } }
LOOT_HISTORY_WAITING_ON, LOOT_HISTORY_CURRENT_WINNER, LOOT_HISTORY_ALL_PASSED = "Waiting on: ", "%s (%d)", "All Passed"
function Ambiguate(name) return (string.gsub(name, "%-.*", "")) end
function strtrim(text) return (string.gsub(text, "^%s*(.-)%s*$", "%1")) end

local function say(text, ...)
    local words = { ... }
    return (string.gsub(text, "%%(%d)", function(index) return words[tonumber(index)] end))
end

local ns = { text = say, on = function() end }
assert(loadfile(dir .. "/Rolls.lua"))("XIVForever", ns)
local rolls = ns.Rolls

local function drop(item, infos, winner, allPassed)
    return { itemHyperlink = "|cffa335ee|Hitem:" .. item .. ":0:0|h[Item]|h|r", rollInfos = infos, winner = winner, allPassed = allPassed == true }
end

local function info(name, state, roll)
    return { playerName = name, playerClass = "PRIEST", isSelf = name == "Me", state = state, roll = roll }
end

local STATE = Enum.EncounterLootDropRollState

local function three()
    rolls.clear()
    for id = 1, 3 do
        rolls.add(id, 60000, "key" .. id, 100)
    end
end

rolls.preview()
eq("with no panel there's nothing to preview", #rolls.all(), 0)
three()
eq("every roll is listed", #rolls.all(), 3)
eq("and open", rolls.open(), 3)
eq("the first one is chosen", rolls.chosen().name, "Demonic Rune")
eq("its count is kept", rolls.chosen().count, 8)
rolls.add(2, 60000, "key2", 100)
eq("a roll isn't listed twice", #rolls.all(), 3)
rolls.add(9, 60000, "key9", 100)
eq("a roll the game knows nothing about is left out", #rolls.all(), 3)
eq("an item you can't need says why", rolls.all()[2].whyNeed, "Your class can't use it.")
eq("and can still be greeded", rolls.all()[2].greed, true)
eq("an item for its look takes greed's button", rolls.all()[3].greed, true)
eq("as a transmog roll", rolls.all()[3].transmog, true)
eq("an ordinary item doesn't", rolls.all()[1].transmog, false)

rolls.finish(1)
eq("a decided roll stays in the row", #rolls.all(), 3)
eq("but no longer counts as open", rolls.open(), 2)
eq("and the next item is chosen", rolls.chosen().id, 2)
rolls.finish(3)
eq("another item being decided leaves your choice", rolls.chosen().id, 2)
rolls.finish(2)
rolls.settle(12)
eq("passing on the last one clears the panel", #rolls.all(), 0)
eq("with nothing chosen", rolls.chosen(), nil)
rolls.finish(2)
eq("a roll that's gone changes nothing", #rolls.all(), 0)

three()
rolls.finish(3)
eq("choice wraps to an earlier open item", rolls.chosen().id, 1)
rolls.choose(rolls.all()[2])
rolls.finish(2)
eq("deciding the last open one from the end goes back", rolls.chosen().id, 1)

three()
rolls.voted(1, 1)
rolls.finish(1)
eq("an item you rolled on has no result yet", rolls.all()[1].decided, false)
eq("a drop that's still being rolled for is yours to follow", rolls.learn("key1", drop(1, { info("Me", STATE.NeedMainSpec), info("Clarice-Realm", STATE.NoRoll) }), 31), true)
eq("it says who it waits on", rolls.status(rolls.all()[1]), "Waiting on: Clarice")
eq("still without a result", rolls.all()[1].decided, false)
local lost = info("Clarice-Realm", STATE.NeedMainSpec, 98)
rolls.learn("key1", drop(1, { lost, info("Me", STATE.NeedMainSpec, 57) }, lost), 32)
eq("your number shows once it's known", rolls.all()[1].number, 57)
eq("the item is decided", rolls.all()[1].decided, true)
eq("without a check when someone else won", rolls.all()[1].won, false)
eq("and names the winner", rolls.status(rolls.all()[1]), "Won by Clarice (98)")
eq("your choice stays while items are open", rolls.chosen().id, 2)
eq("a drop that isn't in the panel is ignored", rolls.learn("key7", drop(77, {}), 32), false)
eq("a drop that's gone is ignored", rolls.learn("key2", nil, 32), false)

three()
local won = info("Me", STATE.Greed, 71)
rolls.voted(1, 2)
rolls.finish(1)
rolls.learn("key1", drop(1, { won }, won), 32)
eq("a check when you won", rolls.all()[1].won, true)
eq("and the words for it", rolls.status(rolls.all()[1]), "You won!")
eq("an open item has no words", rolls.status(rolls.all()[2]), "")
rolls.learn("key2", drop(2, { info("Me", STATE.NoRoll, 12) }), 33)
eq("nobody's vote is yours", rolls.all()[2].decided, false)

three()
rolls.finish(1)
rolls.learn("key1", drop(1, { info("Me", STATE.Pass) }, nil, true), 32)
eq("everyone passing is a result", rolls.status(rolls.all()[1]), "All Passed")
eq("that nobody won", rolls.all()[1].won, false)

three()
for id = 1, 3 do
    rolls.finish(id)
    rolls.voted(id, 1)
end
rolls.settle(30)
eq("after your last vote the panel waits for the results", #rolls.all(), 3)
eq("with nothing left to vote on", rolls.open(), 0)
rolls.settle(159)
eq("for as long as the rolls run", #rolls.all(), 3)
rolls.learn("key2", drop(2, { won }, won), 40)
eq("the item just decided is the one shown", rolls.chosen().id, 2)
rolls.learn("key1", drop(1, { lost }, lost), 41)
eq("a loss doesn't push a win away", rolls.chosen().id, 2)
rolls.learn("key3", drop(3, { lost }, lost), 42)
rolls.settle(46)
eq("the results stay up long enough to read", #rolls.all(), 3)
rolls.settle(47.1)
eq("and then go", #rolls.all(), 0)

three()
rolls.voted(1, 1)
rolls.finish(1)
rolls.finish(2)
rolls.voted(3, 1)
rolls.voted(3, 0)
rolls.finish(3)
rolls.settle(30)
eq("one roll is enough to wait for", #rolls.all(), 3)
rolls.settle(166)
eq("a result that never comes isn't waited for", #rolls.all(), 0)

three()
rolls.voted(3, 1)
rolls.voted(3, 0)
rolls.finish(1)
rolls.finish(2)
rolls.finish(3)
rolls.settle(30)
eq("changing a need to a pass leaves nothing to wait for", #rolls.all(), 0)

three()
rolls.voted(1, 1)
rolls.finish(1)
rolls.finish(2)
rolls.tidy(31)
eq("new rolls push out the items you passed on", #rolls.all(), 2)
eq("but not those without a result", rolls.all()[1].id, 1)
eq("nor those still open", rolls.all()[2].id, 3)
eq("the choice stays on an open item", rolls.chosen().id, 3)

rolls.clear()
rolls.add(2, 60000, nil, 100)
rolls.add(3, 60000, "key1", 100)
rolls.voted(2, 1)
eq("without a key the item itself is matched", rolls.learn("key5", drop(2, { won }, won), 32), true)
eq("to the right roll", rolls.all()[1].won, true)
eq("a key that belongs to another item isn't believed", rolls.learn("key1", drop(9, { won }, won), 32), false)

rolls.clear()
rolls.add(1, 60000, "key1", 100)
rolls.result(1, 88, 40)
eq("a need roll shows its number", rolls.chosen().number, 88)
eq("and is decided", rolls.open(), 0)
rolls.settle(42)
eq("it stays up long enough to read", #rolls.all(), 1)
rolls.settle(45.1)
eq("and then goes", #rolls.all(), 0)

rolls.clear()
for id = 10, 40 do
    items[id] = items[1]
    rolls.add(id, 60000, "k" .. id, 100)
end
eq("the panel holds two rows", #rolls.all(), rolls.MOST)

rolls.clear()
rolls.add(1, 60000, "key1", 100)
eq("a roll ends when the game says", rolls.chosen().ends, 160)
left = 21000
rolls.add(2, 60000, "key2", 100)
eq("after a reload it has only what's left", rolls.all()[2].ends, 121)
left = 700000
rolls.add(3, 60000, "key3", 100)
eq("a count longer than the roll isn't believed", rolls.all()[3].ends, 160)
eq("a common item's name is white", rolls.nameColor(1), rolls.WHITE)
eq("an uncommon one has XIV's pale green", rolls.nameColor(2)[1], 192 / 255)

print(failed and "rolls: FAILED" or "rolls: ok")
os.exit(failed and 1 or 0)
