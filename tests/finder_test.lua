local dir = arg[1]
local failed = false

local function check(name, good)
    if not good then
        failed = true
        print("FAIL " .. name)
    end
end

PLAYER_LIST_DELIMITER = ", "
Enum = { LFGEntryGeneralPlaystyle = { Learning = 1, FunRelaxed = 2, FunSerious = 3, Expert = 4 }, LFGEntryVoiceMode = { Discord = 1 } }
GetGeneralPlaystyleString = function(style) return style == 1 and "Learning" or "Relaxed" end
local every = false
GetCVarBool = function() return every end
UnitLevel = function() return 24 end

local activities = {
    [1] = { shortName = "Deadmines", fullName = "The Deadmines", categoryID = 2, minLevelSuggestion = 17, maxLevelSuggestion = 26, maxNumPlayers = 5, useDungeonRoleExpectations = true },
    [2] = { shortName = "", fullName = "Shadowfang Keep", categoryID = 2, minLevelSuggestion = 20, maxLevelSuggestion = 30, maxNumPlayers = 5, useDungeonRoleExpectations = true },
    [3] = { shortName = "Scarlet Library", fullName = "", categoryID = 2, minLevelSuggestion = 33, maxLevelSuggestion = 41, maxNumPlayers = 5, useDungeonRoleExpectations = true },
    [4] = { shortName = "Molten Core", fullName = "", categoryID = 114, minLevelSuggestion = 60, maxLevelSuggestion = 0, maxNumPlayers = 40, useDungeonRoleExpectations = false },
}
local open = { 1, 2, 3 }
C_LFGList = { GetActivityInfoTable = function(id) return activities[id] end, GetAvailableActivities = function() return open end }

local xiv = { text = function(word) return word end, Window = {}, GameWindow = {}, CardList = {}, JobIcons = {}, GroupTiles = {}, RowList = {} }
assert(loadfile(dir .. "/GroupRow.lua"))("XIVForever", xiv)
assert(loadfile(dir .. "/ActivityFilter.lua"))("XIVForever", xiv)
local group, filter = xiv.GroupRow, xiv.ActivityFilter

local function drawn(chips)
    local out = {}
    for index, seat in ipairs(chips) do
        out[index] = seat.chip .. (seat.filled and "+" or "") .. (seat.count or "")
    end
    return table.concat(out, " ")
end

local function counts(tank, healer, damage, none, openTank, openHealer, openDamage)
    return { TANK = tank, HEALER = healer, DAMAGER = damage, NOROLE = none, TANK_REMAINING = openTank, HEALER_REMAINING = openHealer, DAMAGER_REMAINING = openDamage }
end

check("a dungeon group shows taken seats with a tick and open seats by role", drawn(group.chips(counts(1, 0, 2, 0, 0, 1, 1), 3, 5, true, nil)) == "T+ H D+ D+ D")
check("a full group has no open seats", drawn(group.chips(counts(1, 1, 3, 0, 0, 0, 0), 5, 5, true, nil)) == "T+ H+ D+ D+ D+")
check("a member without a role takes a plain seat", drawn(group.chips(counts(0, 0, 1, 1, 0, 0, 0), 2, 5, false, nil)) == "D+ none+ none none none")
check("the seats never pass the size of the group", #group.chips(counts(0, 0, 1, 1, 1, 1, 2), 2, 5, true, nil) == 5)
check("a raid shows a count for each role", drawn(group.chips(counts(2, 7, 14, 0, 0, 0, 0), 23, 40, false, nil)) == "T2 H7 D14")
check("a raid leaves out the roles that nobody has", drawn(group.chips(counts(0, 3, 0, 4, 0, 0, 0), 7, 40, false, nil)) == "H3 none4")
check("a player alone shows the roles they offer on one mark", drawn(group.chips(counts(0, 0, 1, 0, 1, 1, 2), 1, 5, true, { tank = true, healer = false, dps = true })) == "TD")
check("or a plain mark without any role", drawn(group.chips(counts(0, 0, 0, 1, 1, 1, 3), 1, 5, true, {})) == "none")

check("levels show as a range", group.levels(17, 26) == "17 - 26")
check("one level stands alone", group.levels(60, 0) == "60" and group.levels(30, 30) == "30")
check("no levels show nothing", group.levels(0, 0) == "")
check("a range starts at level 1", group.levels(0, 12) == "1 - 12")

local about = group.describe({ 1, 2 })
check("two activities join their names and levels", group.title(about, 2) == "Deadmines, Shadowfang Keep" and about.low == 17 and about.high == 30 and about.category == 2)
check("a fourth activity becomes dots", group.title(group.describe({ 1, 2, 3, 4 }), 4) == "Deadmines, Shadowfang Keep, Scarlet Library, …")
check("an activity the game does not know is left out", #group.describe({ 99, 1 }).names == 1)
check("a note starts with the play style", group.note(1, "Be kind") == "|cff5be2ff[Learning]|r Be kind")
check("a note without a play style is the comment", group.note(nil, "Be kind") == "Be kind")

check("a level inside the range fits", filter.fits(17, 26, 24) and not filter.fits(33, 41, 24) and not filter.fits(13, 20, 24))
check("an open end fits", filter.fits(0, 0, 24) and filter.fits(20, 0, 24) and filter.fits(0, 30, 24))
check("only the dungeons for your level are suited", table.concat(filter.suited(2), " ") == "1 2")
open = { 3 }
check("without any for your level, all are", table.concat(filter.suited(2), " ") == "3")
open, every = { 1, 2, 3 }, true
check("with every level allowed, all are", #filter.suited(2) == 3)

if failed then
    os.exit(1)
end
print("ok")
