local dir = arg[1]
local failed = false
local played, stops = {}, 0
local map, instance, instanceID, instanceName = 1438, "none", 0, "Somewhere"
local hour, mounted, resting = 12, false, false
local now = 0
local saved, temp = "0.8", nil
local parents = { [1438] = 1414, [9001] = 1457, [1414] = 947, [5000] = 1414, [5001] = 5000 }
local types = { [1414] = 2, [947] = 1, [5001] = 5, [9001] = 5 }
local names = { [5000] = "New Zone" }
local frames = {}

PlayMusic = function(path) played[#played + 1] = path end
StopMusic = function() stops = stops + 1 end
GetInstanceInfo = function() return instanceName, instance, 0, "", 5, 0, false, instanceID end
GetGameTime = function() return hour, 0 end
GetTime = function() return now end
IsMounted = function() return mounted end
IsResting = function() return resting end
C_Map = {
    GetBestMapForUnit = function() return map end,
    GetMapInfo = function(id)
        return { mapID = id, parentMapID = parents[id], mapType = types[id] or 3, name = names[id] or ("Map " .. id) }
    end,
}
C_CVar = {
    GetCVar = function(name)
        if name == "Sound_MusicVolume" then
            return temp or saved
        end
        return nil
    end,
    SetTempCVar = function(_, value) temp = value end,
    RemoveTempCVar = function() temp = nil end,
}
C_Timer = { NewTicker = function() end, After = function() end }
securecallfunction = function(fn, ...) return fn(...) end
CreateFrame = function()
    local f = { shown = true }
    function f:RegisterEvent() end
    function f:SetScript(k, fn) self[k] = fn end
    function f:Show() self.shown = true end
    function f:Hide() self.shown = false end
    frames[#frames + 1] = f
    return f
end
UIParent = CreateFrame()

local ns = {}
local function load(name)
    local chunk = assert(loadfile(dir .. "/" .. name))
    chunk("XIVForever", ns)
end
GetLocale = function() return "enUS" end
load("Core.lua")
load("Words.lua")
local renders = 0
ns.Sounds = { ducked = false }
ns.Menu = { open = false, state = {}, render = function() renders = renders + 1 end }
function ns.Menu.isOpen() return ns.Menu.open end
load("Music.lua")
local music = ns.Music

local function check(label, ok)
    if not ok then
        failed = true
        print("FAIL " .. label)
    end
end

local function fire(event, ...)
    for _, fn in ipairs(ns.handlers[event] or {}) do
        fn(event, ...)
    end
end

local function run(seconds)
    local step = 0.05
    for _ = 1, math.floor(seconds / step + 0.5) do
        now = now + step
        for _, f in ipairs(frames) do
            if f.shown and f.OnUpdate then
                f.OnUpdate(f, step)
            end
        end
    end
end

local function last()
    return played[#played] and played[#played]:match("([%w_]+)%.ogg$")
end

music.row = {}
fire("PLAYER_ENTERING_WORLD")
run(2)
check("no pack plays nothing", #played == 0 and stops == 0 and temp == nil)
check("but the This zone row still has its zone", music.row.key == "musicZone1438" and music.row.label == "Teldrassil")

local function place(key) return music.placeByKey[key] end
local function default(id) return place(music.zoneById[id].music) end

XIVForeverMusicTracks = {}
for track in pairs(music.tracks) do
    XIVForeverMusicTracks[track] = true
end
music.row = {}
ns.db().musicZone1438 = "central_shroud"
ns.db().musicZone1440 = "north_shroud"

fire("PLAYER_ENTERING_WORLD")
run(0.05)
check("arriving starts the zone's place at once", last() == "BGM_Field_Gri_03" and temp == "0.000")
check("and the This zone row follows", music.row.key == "musicZone1438" and music.row.label == "Teldrassil"
    and music.row.default == music.zoneById[1438].music)
run(0.5)
check("then fades in", tonumber(temp) > 0.3 and tonumber(temp) < 0.5)
run(0.6)
check("and gives the volume back", temp == nil and ns.db().musicFading == nil)

local count = #played
fire("ZONE_CHANGED")
run(3)
check("same track doesn't restart", #played == count)

map = 1440
fire("ZONE_CHANGED_NEW_AREA")
run(1)
check("a new zone fades the old track out first", last() == "BGM_Field_Gri_03" and math.abs(tonumber(temp) - 0.4) < 0.01
    and ns.db().musicFading == true)
run(1.05)
check("then switches", last() == "BGM_Field_Gri_02" and temp == "0.000")
run(1.1)
check("and fades in", temp == nil)

count = #played
map = 1438
fire("ZONE_CHANGED")
run(1)
map = 1440
fire("ZONE_CHANGED")
run(1.1)
check("crossing back mid-fade fades the same track back up", #played == count and temp == nil)

fire("PLAYER_REGEN_DISABLED")
run(0.3)
check("battle fades the field out quickly", last() == "BGM_Field_Gri_02")
run(0.3)
check("and cuts straight in with the place's battle music", last() == "BGM_Battle_Gri_01" and temp == nil)
fire("PLAYER_REGEN_ENABLED")
run(1)
check("after the fight the battle music fades out", last() == "BGM_Battle_Gri_01" and tonumber(temp) < 0.8)
run(1.1)
check("before the field comes back", last() == "BGM_Field_Gri_02")
run(1.1)

ns.db().musicFade = 0
ns.db().musicZone1440 = "central_shroud"
music.changed()
run(0.05)
check("a zone's own setting picks its place", last() == "BGM_Field_Gri_03")
ns.db().musicZone1440 = "game"
local stopsBefore = stops
music.changed()
run(1.1)
check("Usual music gives the zone back to the game", stops == stopsBefore + 1 and music.playing == nil and temp == nil)
ns.db().musicZone1440 = "none"
music.changed()
run(1.1)
check("Silent plays silence", last() == "Silence")
ns.db().musicZone1440 = "limsa_lominsa"
music.changed()
run(1.1)
check("a town plays its day music by day", last() == "BGM_Town_Lim_Day")
ns.db().musicNightFrom = 10
music.changed()
run(1.1)
check("and its night music from the chosen hour", last() == "BGM_Town_Lim_Night")
ns.db().musicZone1440 = "the_raktika_greatwood"
music.changed()
run(1.1)
check("a field with night music plays it too", last() == "BGM_EX3_Field_Rak_Night")
fire("PLAYER_REGEN_DISABLED")
run(0.6)
check("and fights play that place's own battle music", last() == "BGM_EX3_Field_Rak_Battle")
fire("PLAYER_REGEN_ENABLED")
run(1.1)
ns.db().musicNightFrom = nil
ns.db().musicZone1440 = "BGM_Field_Gri_01"
music.changed()
run(1.1)
check("a pick from an older version falls back to the default", last() == default(1440).day)
ns.db().musicZone1440 = nil
music.changed()
run(1.1)
check("as does no pick", last() == default(1440).day)
ns.db().musicZone1440 = "north_shroud"
music.changed()
run(1.1)

map = 5000
fire("ZONE_CHANGED_NEW_AREA")
run(1.1)
check("an unlisted zone keeps the usual music", music.playing == nil)
check("and becomes This zone", music.row.key == "musicZone5000" and music.row.label == "New Zone" and music.row.default == "game")
ns.db().musicZone5000 = "central_shroud"
music.changed()
run(1.1)
check("choosing a place there plays it", last() == "BGM_Field_Gri_03")
map = 5001
fire("ZONE_CHANGED")
run(1.1)
check("and in the areas inside it", last() == "BGM_Field_Gri_03" and music.row.key == "musicZone5000")
fire("PLAYER_REGEN_DISABLED")
run(0.6)
check("with its battle music", last() == "BGM_Battle_Gri_01")
fire("PLAYER_REGEN_ENABLED")
run(1.1)
ns.db().musicZone5000 = nil

map = 1438
fire("ZONE_CHANGED_NEW_AREA")
run(1.1)
mounted = true
fire("PLAYER_MOUNT_DISPLAY_CHANGED")
run(1.1)
check("mount track", last() == "BGM_Ride_Chocobo")
ns.db().musicMount = false
music.changed()
run(1.1)
check("mount music off", last() == "BGM_Field_Gri_03")
ns.db().musicMount = nil
mounted = false

resting = true
fire("PLAYER_UPDATE_RESTING")
run(1.1)
check("inn outside a town", last() == "BGM_Town_Rest_01")

ns.db().musicZone1457 = "gridania"
map = 9001
fire("ZONE_CHANGED")
run(1.1)
check("a town by parent map plays its own music while resting", last() == "BGM_Town_Gri_Day"
    and music.row.label == "Darnassus")
hour = 22
music.refresh()
run(1.1)
check("town at night", last() == "BGM_Town_Gri_Night")
resting = false
hour = 12

ns.db().musicDuty36 = "sastasha"
instance, instanceID = "party", 36
fire("ZONE_CHANGED_NEW_AREA")
run(1.1)
check("dungeon track", last() == "BGM_Dungeon_Lim_01" and music.row.key == "musicDuty36" and music.row.label == "Deadmines")
mounted, resting = true, true
music.refresh()
run(1.1)
check("no mount or inn music inside", last() == "BGM_Dungeon_Lim_01")
mounted, resting = false, false
fire("PLAYER_REGEN_DISABLED")
run(0.6)
check("dungeon battle", last() == "BGM_Battle_Dungeon_01")
fire("ENCOUNTER_START")
run(0.6)
check("boss", last() == "BGM_Boss_01")
fire("ENCOUNTER_END")
run(1.1)
check("boss over, still fighting", last() == "BGM_Battle_Dungeon_01")
fire("PLAYER_REGEN_ENABLED")
run(1.1)
check("dungeon after the fight", last() == "BGM_Dungeon_Lim_01")

instanceID = 3065
fire("ZONE_CHANGED_NEW_AREA")
run(1.1)
local thanes = place(music.instanceById[3065].music)
check("the Hall of Thanes has music", last() == thanes.day and music.row.label == "The Hall of Thanes")
fire("ENCOUNTER_START")
run(0.6)
check("and boss music", last() == (thanes.boss or thanes.day))
fire("ENCOUNTER_END")
run(1.1)

ns.db().musicDuty409 = "the_bowl_of_embers"
instance, instanceID = "raid", 409
fire("ZONE_CHANGED_NEW_AREA")
run(1.1)
count = #played
check("a trial plays its fight music throughout", last() == "BGM_Ban_Ifrit")
fire("PLAYER_REGEN_DISABLED")
fire("ENCOUNTER_START")
run(1.1)
check("without restarting it for the boss", #played == count)
fire("ENCOUNTER_END")
fire("PLAYER_REGEN_ENABLED")
run(1.1)

instance, instanceID, instanceName = "party", 4242, "Brand New Dungeon"
fire("ZONE_CHANGED_NEW_AREA")
run(1.1)
check("an unlisted dungeon plays the dungeon default", last() == place(music.KINDS.party).day
    and music.row.key == "musicDuty4242" and music.row.label == "Brand New Dungeon")

instance, instanceID = "none", 0
map = 1438
fire("ZONE_CHANGED_NEW_AREA")
run(1.1)
check("a closed menu isn't redrawn", renders == 0)

ns.Menu.open = true
ns.Menu.state.picker = {}
music.preview("limsa_lominsa")
run(0.2)
check("a preview waits for the picker to settle", last() == "BGM_Field_Gri_03")
music.preview("gridania")
run(0.4)
check("then plays the place at once", last() == "BGM_Town_Gri_Day" and temp == nil)
map = 1440
fire("ZONE_CHANGED_NEW_AREA")
run(1.1)
check("zones don't interrupt a preview, and an open menu redraws This zone", last() == "BGM_Town_Gri_Day" and renders == 1)
ns.Menu.state.picker = nil
run(1.1)
check("closing the picker brings the zone back", last() == "BGM_Field_Gri_02")
music.preview("game")
run(0.4)
check("Usual music previews the game's music", music.playing == nil)
ns.Menu.open = false
run(1.1)
check("closing the menu ends a preview", last() == "BGM_Field_Gri_02")

ns.db().musicFade = nil
ns.Sounds.ducked = true
map = 1438
fire("ZONE_CHANGED_NEW_AREA")
run(1)
check("fades leave the volume alone while the logout scene lowers it", temp == nil)
run(3)
ns.Sounds.ducked = false

temp = "0.100"
ns.db().musicFading = true
fire("PLAYER_ENTERING_WORLD")
check("a fade cut off by a reload gives the volume back", temp ~= "0.100" and ns.db().musicFading ~= true)
run(2)

map = 1438
ns.db().musicBattle = false
fire("ZONE_CHANGED_NEW_AREA")
fire("PLAYER_REGEN_DISABLED")
run(3)
check("battle music off", last() == "BGM_Field_Gri_03")
instance, instanceID = "party", 36
fire("ZONE_CHANGED_NEW_AREA")
fire("ENCOUNTER_START")
run(3)
check("covers boss music too", last() == "BGM_Dungeon_Lim_01")
fire("ENCOUNTER_END")
instance, instanceID = "none", 0
fire("ZONE_CHANGED_NEW_AREA")
fire("PLAYER_REGEN_ENABLED")
ns.db().musicBattle = nil

local spoken = { original = {}, applied = {} }
local function spokenRead() return tonumber(temp or saved) end
function spoken:FadeTo(target)
    if self.applied.Music and math.abs(spokenRead() - self.applied.Music) > 0.005 then
        self.original.Music, self.applied.Music = nil, nil
    end
    if self.original.Music and target then
        saved = tostring(target)
        self.applied.Music = spokenRead()
    end
end
function spoken:Lower()
    self.original.Music = spokenRead()
    self:FadeTo(self.original.Music * 0.6)
end
function spoken:Restore()
    self:FadeTo(self.original.Music)
    self.original, self.applied = {}, {}
end
SpokenEnv = { OtherSounds = spoken }
fire("PLAYER_LOGIN")

map = 1438
fire("ZONE_CHANGED_NEW_AREA")
run(5)
fire("PLAYER_REGEN_DISABLED")
run(1)
fire("PLAYER_REGEN_ENABLED")
run(1)
spoken:Lower()
check("a Spoken line during a fade reads the real volume", spoken.original.Music == 0.8 and temp == nil
    and last() == "BGM_Field_Gri_03")
run(4)
spoken:Restore()
check("so Spoken gives it back whole", saved == "0.8" and temp == nil)

spoken:Lower()
spoken.fadeTimer = true
fire("PLAYER_REGEN_DISABLED")
run(0.1)
check("no fade while Spoken moves the volumes", last() == "BGM_Battle_Gri_01" and temp == nil)
spoken.fadeTimer = nil
fire("PLAYER_REGEN_ENABLED")
run(1)
spoken:Restore()
run(4)
check("Spoken's lowering survives our fades", saved == "0.8" and temp == nil and last() == "BGM_Field_Gri_03")

stopsBefore = stops
ns.db().music = false
music.changed()
run(3.2)
check("music off stops", stops == stopsBefore + 1 and music.playing == nil and temp == nil)

local values = music.values()
local labels, keys, groups = {}, {}, 0
for i, item in ipairs(values) do
    labels[item.label] = (labels[item.label] or 0) + 1
    keys[item.value] = true
    if i > 1 and item.group ~= values[i - 1].group then
        groups = groups + 1
    end
end
local repeated = false
for _, n in pairs(labels) do
    repeated = repeated or n > 1
end
check("the picker starts with Usual music and Silent", values[1].value == "game" and values[2].value == "none")
check("then lists every place once, in groups", not repeated and groups > 10)
local everyDefault = true
for _, list in ipairs({ music.ZONES, music.DUNGEONS, music.RAIDS }) do
    for _, record in ipairs(list) do
        everyDefault = everyDefault and keys[record.music]
    end
end
check("every default is a place in the list", everyDefault and keys[music.KINDS.party] and keys[music.KINDS.raid])
XIVForeverMusicTracks.BGM_Field_Gri_03 = nil
XIVForeverMusicTracks.Silence = nil
check("missing tracks are counted", music.missing() == 2)

if failed then
    os.exit(1)
end
print("music ok")
