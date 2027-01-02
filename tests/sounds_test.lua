local dir = arg[1]
local muted, played, channels, stopped, timers, frames = {}, {}, {}, {}, {}, {}
local now = 100
local handles = 0
MuteSoundFile = function(f) muted[f] = true end
UnmuteSoundFile = function(f) muted[f] = nil end
PlaySoundFile = function(p, ch)
    played[#played + 1] = p
    channels[#played] = ch
    handles = handles + 1
    return true, handles
end
StopSound = function(handle, fade) stopped[#stopped + 1] = { handle = handle, fade = fade } end
local cvars = { Sound_MusicVolume = "0.4", Sound_AmbienceVolume = "0.6", Sound_SFXVolume = "1", Sound_DialogVolume = "0.8",
    Sound_EnableErrorSpeech = "1" }
local temps = {}
C_CVar = {
    GetCVar = function(name) if temps[name] ~= nil then return temps[name] end return cvars[name] end,
    SetCVar = function(name, value) cvars[name] = value end,
    SetTempCVar = function(name, value) temps[name] = value end,
    RemoveTempCVar = function(name) temps[name] = nil end,
}
PlaySound = function() handles = handles + 1 return true, handles end
BuyMerchantItem = function() end
BuybackItem = function() end
GetTime = function() return now end
C_Timer = { After = function(d, fn) timers[#timers + 1] = { at = now + d, fn = fn } end }
local hooks = {}
hooksecurefunc = function(a, b, c)
    if type(a) == "string" then
        local orig = _G[a]
        _G[a] = function(...) local r = { orig(...) } b(...) return unpack(r) end
    end
end
securecallfunction = function(fn, ...) return fn(...) end
local frame
CreateFrame = function()
    local f = { scripts = {}, events = {}, shown = true }
    function f:RegisterEvent(e) self.events[e] = true end
    function f:SetScript(k, fn) self.scripts[k] = fn end
    function f:Show() self.shown = true end
    function f:Hide() self.shown = false end
    frame = frame or f
    frames[#frames + 1] = f
    return f
end
UnitExists = function() return false end
IsInInstance = function() return false end
GetNumGroupMembers = function() return 0 end
social = { open = false, hooks = {}, IsShown = function(self) return self.open end, HookScript = function(self, name, run) self.hooks[name] = run end }
SocialUIFrame = social
IsInRaid = function() return false end
local ns = {}
local function load(name)
    local chunk = assert(loadfile(dir .. "/" .. name))
    chunk("XIVForever", ns)
end
Enum = { PlayerInteractionType = { MailInfo = 17, Merchant = 5, Trainer = 7, Banker = 8 } }
GetLocale = function() return "enUS" end
load("Core.lua")
load("Words.lua")
ns.loadFont = function() return true end
ns.watchFonts = function() end
load("Appearance.lua")
ns.SOUND_BY_KEY = { logOut = { key = "logOut" }, featureUnlocked = { key = "featureUnlocked" }, winLot = { key = "winLot" }, openWindow = { key = "openWindow" }, closeWindow = { key = "closeWindow" },
    decide = { key = "decide" }, cancel = { key = "cancel" }, error = { key = "error" }, cursor101 = { key = "cursor101" },
    confirm = { key = "confirm" }, kupo = { key = "kupo" }, kupoBye = { key = "kupoBye" }, leave = { key = "leave" },
    doorOpen = { key = "doorOpen" }, doorClose = { key = "doorClose" }, bagOpen = { key = "bagOpen" }, bagClose = { key = "bagClose" },
    anvil = { key = "anvil" }, obtainItem = { key = "obtainItem" } }
ns.soundPath = function(s) return s.key end
load("Sounds.lua")
local function fire(e, ...) frame.scripts.OnEvent(frame, e, ...) end
local function tick(t)
    now = now + t
    local keep = {}
    for _, tm in ipairs(timers) do
        if tm.at <= now then tm.fn() else keep[#keep + 1] = tm end
    end
    timers = keep
end
local function noVolumes()
    for name in pairs(temps) do
        if name ~= "Sound_EnableErrorSpeech" then
            return false
        end
    end
    return true
end
local function check(label, cond) print((cond and "ok   " or "FAIL ") .. label) if not cond then failed = true end end
fire("ADDON_LOADED", "XIVForever")
fire("PLAYER_LOGIN")
check("our error sound mutes the game's error voice for this session only", temps.Sound_EnableErrorSpeech == "0"
    and cvars.Sound_EnableErrorSpeech == "1")
XIVForeverDB.sound_error = "game"
ns.Sounds.applyMutes()
check("Default gives the voice back", temps.Sound_EnableErrorSpeech == nil)
XIVForeverDB.sound_error = nil
ns.Sounds.applyMutes()
check("loot toast file muted at login", muted[642829])
check("teach files not muted at login", not muted[568274] and not muted[1416766])
fire("TRAINER_SHOW")
check("teach files muted while trainer open", muted[568274] and muted[1416766] and muted[1416767] and muted[1416768])
check("saved records teach files", XIVForeverDB.muted[568274])
UnmuteSoundFile(568274)
check("re-muted after another addon unmutes", muted[568274])
fire("TRAINER_CLOSED")
check("still muted right after close", muted[568274])
tick(1)
fire("TRAINER_SHOW")
tick(5)
check("reopen cancels pending unmute", muted[568274])
fire("TRAINER_CLOSED")
tick(5)
check("unmuted after linger", not muted[568274] and not muted[1416766])
check("saved cleared of teach files", not (XIVForeverDB.muted or {})[568274])
fire("QUEST_COMPLETE")
check("muted at quest reward", muted[568274])
XIVForeverDB.sound_spell = "game"
ns.Sounds.applyMutes()
check("game's own lifts teach mutes", not muted[568274])
XIVForeverDB.sound_spell = nil
ns.Sounds.applyMutes()
check("ours again re-mutes while window open", muted[568274])
fire("QUEST_FINISHED")
tick(5)
check("unmuted after quest closes", not muted[568274])
fire("TRAINER_SHOW")
XIVForeverDB.sound_lootWon = "game"
ns.Sounds.applyMutes()
check("game's own lifts loot toast mute", not muted[642829])
check("trainer mute kept through applyMutes", muted[568274])
check("by default the map, books and spellbook keep the game's sounds", not muted[567504] and not muted[567440]
    and not muted[567507])
check("the bags play ours", muted[567461] and muted[567512])
check("the game menu and achievements use FFXIV's", muted[567490] and muted[567464] and muted[567511])
fire("PLAYER_ENTERING_WORLD", false, false)
now = now + 10
local before = #played
PlaySound(844)
check("opening the map plays nothing of ours while it keeps the game's sound", #played == before)
PlaySound(850)
check("opening the game menu plays FFXIV's", played[#played] == "openWindow")
XIVForeverDB.soundWindow_map = "ffxiv"
ns.Sounds.applyMutes()
now = now + 1
PlaySound(844)
check("switching the map to FFXIV mutes its sound and plays ours", muted[567504] and muted[567508] and played[#played] == "openWindow")
XIVForeverDB.soundWindow_map = "none"
ns.Sounds.applyMutes()
before = #played
now = now + 1
PlaySound(844)
check("Silent mutes it and plays nothing", muted[567504] and #played == before)
XIVForeverDB.soundWindow_map = nil
XIVForeverDB.sound_open = "game"
ns.Sounds.applyMutes()
check("Window opens on Game's own leaves every open sound alone", not muted[567490] and muted[567464])
XIVForeverDB.sound_open = nil
ns.Sounds.applyMutes()
fire("LEARNED_SPELL_IN_SKILL_LINE")
check("our spell sound plays", played[#played] == "featureUnlocked")

ns.Sounds.accept()
ns.Sounds.back()
ns.Sounds.blocked()
ns.Sounds.cursor()
check("the menu sounds default to Confirm, Cancel, Error and Cursor 3", played[#played - 3] == "confirm" and played[#played - 2] == "cancel" and played[#played - 1] == "error" and played[#played] == "cursor101")
ns.Sounds.menu()
ns.Sounds.switch()
ns.Sounds.leaveHud()
check("a menu opens with Confirm, as FFXIV's context menus do; tabs and HUD Select play Switch, and B off the list Leave",
    played[#played - 2] == "confirm" and played[#played - 1] == "decide" and played[#played] == "leave")
local count = #played
XIVForeverDB.soundBlocked = "none"
ns.Sounds.blocked()
check("Silent plays nothing", #played == count)
XIVForeverDB.soundsMenus = false
ns.Sounds.accept()
check("and Menu sounds off silences them all", #played == count)

local function update(seconds)
    local stop = now + seconds
    while now < stop do
        now = now + 1 / 30
        for _, f in ipairs(frames) do
            if f.shown and f.scripts.OnUpdate then f.scripts.OnUpdate(f, 1 / 30) end
        end
    end
end
local function volumes()
    return C_CVar.GetCVar("Sound_MusicVolume"), C_CVar.GetCVar("Sound_AmbienceVolume"), C_CVar.GetCVar("Sound_SFXVolume"), C_CVar.GetCVar("Sound_DialogVolume")
end

count = #played
fire("PLAYER_CAMPING")
check("camping plays the logout music on the Master channel", played[#played] == "logOut" and channels[#played] == "Master")
update(0.5)
local music = tonumber(C_CVar.GetCVar("Sound_MusicVolume"))
check("the game's music starts fading under it", music < 0.4 and music > 0)
update(1.5)
local m, a, s, d = volumes()
check("then music is off and ambience, effects and dialog sit at a quarter", m == "0.00" and a == "0.15" and s == "0.25" and d == "0.20")
check("as temporary values the game never saves", cvars.Sound_MusicVolume == "0.4" and cvars.Sound_SFXVolume == "1")
local campHandle = handles
fire("LOGOUT_CANCEL")
check("cancelling stops the music with a fade", stopped[#stopped].handle == campHandle and stopped[#stopped].fade == 500)
update(0.5)
music = tonumber(C_CVar.GetCVar("Sound_MusicVolume"))
check("and fades the game's sound back up", music > 0 and music < 0.4)
update(1)
check("until the temporary values are gone", noVolumes() and C_CVar.GetCVar("Sound_MusicVolume") == "0.4")

fire("PLAYER_CAMPING")
update(0.5)
fire("PLAYER_LEAVING_WORLD")
check("leaving the world puts every volume back at once", noVolumes())
update(2)
check("and nothing fades after", noVolumes())

fire("PLAYER_CAMPING")
update(0.7)
fire("LOGOUT_CANCEL")
update(0.3)
fire("PLAYER_CAMPING")
update(2)
m, a, s, d = volumes()
check("a second camp mid-fade ducks from the real volumes, not the faded ones", m == "0.00" and a == "0.15" and s == "0.25" and d == "0.20")
fire("PLAYER_LEAVING_WORLD")

temps.Sound_MusicVolume = "0.00"
fire("PLAYER_LOGIN")
check("login clears volumes a lost session left quieted", noVolumes())

XIVForeverDB.sound_camp = "none"
count = #played
fire("PLAYER_CAMPING")
update(2)
check("with the logout sound Silent nothing plays and nothing ducks", #played == count and noVolumes())
XIVForeverDB.sound_camp = nil

local daylight = { general = { sounds = true } }
local heard = {}
local function changed(scope, path, value)
    daylight[scope][path] = value
    for _, fn in ipairs(heard) do fn(scope, path, value) end
end
DaylightUI = { API = {
    GetSetting = function(scope, path) return daylight[scope][path] end,
    On = function(_, fn) heard[#heard + 1] = fn end,
    For = function()
        return { Override = function(scope, path, value)
            local hold = { scope = scope, path = path, was = daylight[scope][path] }
            changed(scope, path, value)
            return hold
        end }
    end,
    Off = function(hold) changed(hold.scope, hold.path, hold.was) end,
} }
fire("PLAYER_LOGIN")
check("XIV Forever's sounds play over DaylightUI's, handing its window sounds back to the game's",
    daylight.general["soundKinds.windows"] == "game" and muted["Interface\\AddOns\\DaylightUI\\Media\\sounds\\shh-open.ogg"])
check("so the map keeps the game's own sound", not muted[567504])
check("while the game menu still plays FFXIV's", muted[567490] and muted[567464])
now = now + 5
before = #played
PlaySound(862)
tick(0)
check("opening the bags plays ours", #played == before + 1 and played[#played] == "bagOpen")
PlaySound(863)
tick(0)
check("and closing them", #played == before + 2 and played[#played] == "bagClose")
PlaySound(850)
check("the game menu plays ours", played[#played] == "openWindow")
XIVForeverDB.sounds = false
ns.Sounds.applyMutes()
check("turning XIV Forever's sounds off gives DaylightUI its own window sounds back",
    daylight.general["soundKinds.windows"] == nil and not muted["Interface\\AddOns\\DaylightUI\\Media\\sounds\\shh-open.ogg"])
XIVForeverDB.sounds = nil
ns.Sounds.applyMutes()
changed("general", "soundKinds.windows", "none")
ns.Sounds.applyMutes()
check("a choice made in DaylightUI's options wins", daylight.general["soundKinds.windows"] == "none")
DaylightUI = nil
now = now + 5
before = #played
fire("PLAYER_INTERACTION_MANAGER_FRAME_SHOW", 17)
check("a moogle says kupo as the mailbox opens", #played == before + 1 and played[#played] == "kupo")
fire("PLAYER_INTERACTION_MANAGER_FRAME_HIDE", 5)
check("closing a merchant isn't the mailbox", #played == before + 1)
fire("PLAYER_INTERACTION_MANAGER_FRAME_HIDE", 17)
fire("PLAYER_INTERACTION_MANAGER_FRAME_HIDE", 17)
check("and says goodbye once as it closes", #played == before + 2 and played[#played] == "kupoBye")
now = now + 5
XIVForeverDB.sound_mailbox = "game"
fire("PLAYER_INTERACTION_MANAGER_FRAME_SHOW", 17)
check("unless the mailbox's sound is off", #played == before + 2)
fire("PLAYER_INTERACTION_MANAGER_FRAME_HIDE", 17)
XIVForeverDB.sound_mailbox = nil

local function window(name)
    local frame = { open = false, IsShown = function(self) return self.open end }
    _G[name] = frame
    return frame
end
local merchant, bank = window("MerchantFrame"), window("BankFrame")

now = now + 5
before = #played
local stops = #stopped
merchant.open = true
PlaySound(862)
PlaySound(839)
local gamesOwn = handles - 1
tick(0)
check("a vendor opens with Open Window and the bags beside it stay quiet", #played == before + 1 and played[#played] == "openWindow")
check("the window's usual sound stops at once", #stopped == stops + 1 and stopped[#stopped].handle == gamesOwn)
fire("PLAYER_INTERACTION_MANAGER_FRAME_SHOW", 5)
check("the event after it plays nothing more", #played == before + 1)

now = now + 5
before, stops = #played, #stopped
PlaySound(839)
check("the character window at a vendor keeps its own sound", #played == before and #stopped == stops)
PlaySound(840)
check("and so does closing it", #played == before and #stopped == stops)

BuyMerchantItem(1)
now = now + 0.4
fire("ITEM_PUSH", 0, 1)
check("a bought item plays Obtain Item as it reaches the bags", #played == before + 1 and played[#played] == "obtainItem")
now = now + 5
fire("ITEM_PUSH", 0, 1)
check("any other item doesn't", #played == before + 1)

before, stops = #played, #stopped
PlaySound(7994)
check("a repair strikes the anvil in place of the usual sound", played[#played] == "anvil" and #stopped == stops + 1)

now = now + 5
before, stops = #played, #stopped
PlaySound(863)
merchant.open = false
PlaySound(840)
tick(0)
check("the vendor closes with Close Window", #played == before + 1 and played[#played] == "closeWindow" and #stopped == stops + 1)
fire("PLAYER_INTERACTION_MANAGER_FRAME_HIDE", 5)
check("once", #played == before + 1)

now = now + 5
XIVForeverDB.sound_vendor = "none"
before, stops = #played, #stopped
merchant.open = true
PlaySound(839)
check("Silent stops both", #played == before + 1 and #stopped == stops + 2 and stopped[#stopped].handle == handles - 1
    and stopped[#stopped - 1].handle == handles)
merchant.open = false
PlaySound(840)
XIVForeverDB.sound_vendor = nil

now = now + 5
XIVForeverDB.sound_vendor = "game"
before, stops = #played, #stopped
merchant.open = true
PlaySound(839)
check("Default leaves the usual sound alone", #played == before and #stopped == stops)
merchant.open = false
PlaySound(840)
XIVForeverDB.sound_vendor = nil

now = now + 5
merchant.open = true
PlaySound(839)
now = now + 5
before, stops = #played, #stopped
merchant.open = false
fire("PLAYER_INTERACTION_MANAGER_FRAME_HIDE", 5)
PlaySound(840)
check("the usual sound stops as well when it comes after the event", played[before + 1] == "closeWindow"
    and #stopped == stops + 2 and stopped[#stopped].handle == handles - 1)

now = now + 5
before = #played
fire("PLAYER_INTERACTION_MANAGER_FRAME_SHOW", 8)
bank.open = true
PlaySound(862)
tick(0)
check("the bank opens with a door", #played == before + 1 and played[#played] == "doorOpen")
now = now + 5
bank.open = false
PlaySound(863)
fire("PLAYER_INTERACTION_MANAGER_FRAME_HIDE", 8)
tick(0)
check("and closes with one", #played == before + 2 and played[#played] == "doorClose")

now = now + 5
before = #played
social.open = true
PlaySound(841)
check("the social window opens with the sound of a window", #played == before + 1 and played[#played] == "openWindow")
social.hooks.OnShow()
now = now + 5
PlaySound(841)
check("its tabs keep the click", #played == before + 2 and played[#played] == "confirm")
now = now + 5
social.open = false
PlaySound(851)
social.hooks.OnHide()
check("and it closes like any other window", #played == before + 3 and played[#played] == "closeWindow")

print(failed and "SOME FAILED" or "ALL PASSED")
if failed then
    os.exit(1)
end
