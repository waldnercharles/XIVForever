local _, xiv = ...

local tr = xiv.text

local sounds = {}
xiv.Sounds = sounds

sounds.MIN_GAP = 0.1
sounds.PARTY_SIZE = 5
sounds.TEACH_LINGER = 3
sounds.DAYLIGHT_FILES = {
    [567507] = true, [567440] = true, [567461] = true, [567504] = true, [567490] = true,
    [567433] = true, [567496] = true, [567512] = true, [567508] = true, [567464] = true,
    [567481] = true, [567422] = true, [567421] = true,
}
sounds.INSTANCE_KINDS = { party = true, raid = true, scenario = true }
sounds.DAYLIGHT_MEDIA = "Interface\\AddOns\\DaylightUI\\Media\\"
sounds.FOREIGN = {
    { file = "sounds\\shh-open.ogg", event = "open" },
    { file = "sounds\\shh-close.ogg", event = "close" },
    { file = "sounds\\shh-click.ogg", event = "click" },
    { file = "sounds\\shh-nope.ogg", event = "error" },
    { file = "whisper-breath.ogg", event = "whisper", whisper = "soft" },
    { file = "whisper-dewdrop.ogg", event = "whisper", whisper = "dewdrop" },
    { file = "whisper-hello.ogg", event = "whisper", whisper = "hello" },
    { file = "whisper-bell.ogg", event = "whisper", whisper = "bell" },
    { file = "whisper-pop.ogg", event = "whisper", whisper = "pop" },
}
sounds.DAYLIGHT_PING = "dewdrop"
sounds.DAYLIGHT_WINDOWS = "soundKinds.windows"

sounds.EVENTS = {
    { key = "target", label = tr("Target selected"), sound = "switchTarget", pool = "short", files = { 567453 } },
    { key = "untarget", label = tr("Target cleared"), sound = "untarget", pool = "short", files = { 567520 } },
    { key = "combat", label = tr("Combat starts"), sound = "aggro", pool = "short" },
    { key = "open", label = tr("Window opens"), sound = "openWindow", pool = "short", daylight = "windows", windows = "open" },
    { key = "close", label = tr("Window closes"), sound = "closeWindow", pool = "short", daylight = "windows", windows = "close" },
    { key = "click", label = tr("Menu buttons and tabs"), sound = "confirm", pool = "short", daylight = "clicks",
        files = { 567481, 567422 },
        kits = { 852, 853, 854, 855, 825, 841, 207760 } },
    { key = "mailbox", label = tr("Mailbox opens"), sound = "kupo", pool = "short", visit = true },
    { key = "mailboxClose", label = tr("Mailbox closes"), sound = "kupoBye", pool = "short", visit = true },
    { key = "vendor", label = tr("Vendor, trainer or stable opens"), sound = "openWindow", pool = "short", visit = true },
    { key = "vendorClose", label = tr("Vendor, trainer or stable closes"), sound = "closeWindow", pool = "short", visit = true },
    { key = "bank", label = tr("Bank opens"), sound = "doorOpen", pool = "short", visit = true },
    { key = "bankClose", label = tr("Bank closes"), sound = "doorClose", pool = "short", visit = true },
    { key = "bags", label = tr("Bags open"), sound = "bagOpen", pool = "short", daylight = "windows", files = { 567461 },
        kits = { 862, 143054 } },
    { key = "bagsClose", label = tr("Bags close"), sound = "bagClose", pool = "short", daylight = "windows", files = { 567512 },
        kits = { 863 } },
    { key = "chat", label = tr("Chat opens"), sound = "game", pool = "short", gap = 0.5 },
    { key = "whisper", label = tr("Whisper received"), sound = "notification", pool = "short", files = { 567421 }, daylight = "chat", gap = 1 },
    { key = "invite", label = tr("Group invite"), sound = "tell1", pool = "short", files = { 567451 }, channel = "Master" },
    { key = "ready", label = tr("Ready check, dungeon ready"), sound = "tell2", pool = "short", files = { 567478 }, channel = "Master" },
    { key = "error", label = tr("Error message"), sound = "error", pool = "short", daylight = "errors", gap = 0.75 },
    { key = "loot", label = tr("Loot window"), sound = "obtainItem", pool = "short", gap = 0.5 },
    { key = "buy", label = tr("Item bought"), sound = "obtainItem", pool = "short", gap = 0.3 },
    { key = "repair", label = tr("Gear repaired"), sound = "anvil", pool = "short", kits = { 7994 }, shared = true },
    { key = "gearSet", label = tr("Equipment set"), sound = "gearSet", pool = "short" },
    { key = "hotbarSet", label = tr("Cross hotbar set changes"), sound = "changeHotbar", pool = "short" },
    { key = "screenshot", label = tr("Screenshot"), sound = "screenshot", pool = "short" },
    { key = "questAccept", label = tr("Quest accepted"), sound = "questAccepted", pool = "accept", gap = 1 },
    { key = "questComplete", label = tr("Quest turned in"), sound = "questComplete", pool = "complete", files = { 567439 }, gap = 1 },
    { key = "questReady", label = tr("Quest ready to turn in"), sound = "none", pool = "short", gap = 1 },
    { key = "levelUp", label = tr("Level up"), sound = "levelUp", pool = "fanfare", files = { 569593 } },
    { key = "spell", label = tr("New spell learned"), sound = "featureUnlocked", pool = "fanfare", gap = 3,
        teach = { 568274, 1416766, 1416767, 1416768 } },
    { key = "achievement", label = tr("Achievement"), sound = "huntingLog", pool = "fanfare", gap = 2 },
    { key = "lootWon", label = tr("Loot roll won"), sound = "winLot", pool = "fanfare", files = { 642829 } },
    { key = "instance", label = tr("Entering a dungeon"), sound = "enterInstance", pool = "fanfare" },
    { key = "partyFull", label = tr("Party full"), sound = "fullParty", pool = "fanfare" },
    { key = "wipe", label = tr("Boss fight failed"), sound = "instanceFailed", pool = "fanfare" },
    { key = "camp", label = tr("Logging out"), sound = "logOut", pool = "fanfare", channel = "Master" },
}

sounds.DUCK_CVARS = { "Sound_MusicVolume", "Sound_AmbienceVolume", "Sound_SFXVolume", "Sound_DialogVolume" }
sounds.DUCK_KEEP = { 0, 0.25, 0.25, 0.25 }
sounds.DUCK_IN = 1.5
sounds.DUCK_OUT = 1
sounds.STOP_FADE = 500

sounds.WINDOWS = {
    { key = "character", label = tr("Character, spellbook and professions"), default = "game",
        open = { 839, 207757, 73917 }, close = { 840, 207758, 73918 }, openFile = 567507, closeFile = 567433 },
    { key = "map", label = tr("Map, quest log and quest givers"), default = "game",
        open = { 844, 875 }, close = { 845, 876, 877, 879 }, openFile = 567504, closeFile = 567508 },
    { key = "books", label = tr("Journals, books and mail"), default = "game",
        open = { 829, 834 }, close = { 830, 835 }, openFile = 567440, closeFile = 567496 },
    { key = "menu", label = tr("Game menu and other windows"), default = "ffxiv",
        open = { 850 }, close = { 851 }, openFile = 567490, closeFile = 567464 },
    { key = "achievements", label = tr("Achievements"), default = "ffxiv",
        open = { 13832 }, close = { 13833 }, openFile = 567511, closeFile = 567509 },
}

sounds.VISITS = {
    { kind = Enum.PlayerInteractionType.MailInfo, frame = "MailFrame", open = "mailbox", close = "mailboxClose" },
    { kind = Enum.PlayerInteractionType.Merchant, frame = "MerchantFrame", open = "vendor", close = "vendorClose" },
    { kind = Enum.PlayerInteractionType.Trainer, frame = "ClassTrainerFrame", open = "vendor", close = "vendorClose" },
    { kind = Enum.PlayerInteractionType.StableMaster, frame = "PetStableFrame", open = "vendor", close = "vendorClose" },
    { kind = Enum.PlayerInteractionType.Banker, frame = "BankFrame", open = "bank", close = "bankClose" },
}
sounds.BUY_WAIT = 2
sounds.SOCIAL_KIT = 841
sounds.MENU_KIT = 850

sounds.byKey = {}
sounds.byKit = {}
sounds.windowKit = {}
sounds.byForeign = {}
sounds.last = {}
sounds.ours = {}
sounds.inInstance = nil
sounds.groupSize = nil
sounds.teaching = false
sounds.teachToken = 0
sounds.ducked = false
sounds.duckLevel = 0
sounds.duckFrom = 0
sounds.duckTo = 0
sounds.duckStart = 0
sounds.duckLength = 1
sounds.duckBase = {}
sounds.duckWritten = {}
sounds.logOutHandle = nil
sounds.social = false
sounds.visit = nil
sounds.visitAt = 0
sounds.visitEvent = nil
sounds.boughtAt = -sounds.BUY_WAIT

local function normalizePath(path)
    local slashed = string.gsub(path, "/", "\\")
    return string.lower(slashed)
end

for _, event in ipairs(sounds.EVENTS) do
    sounds.byKey[event.key] = event
    for _, kit in ipairs(event.kits or {}) do
        sounds.byKit[kit] = event
    end
end

for _, group in ipairs(sounds.WINDOWS) do
    for _, kit in ipairs(group.open) do
        sounds.windowKit[kit] = { group = group, event = sounds.byKey.open }
    end
    for _, kit in ipairs(group.close) do
        sounds.windowKit[kit] = { group = group, event = sounds.byKey.close }
    end
end

for _, entry in ipairs(sounds.FOREIGN) do
    entry.path = sounds.DAYLIGHT_MEDIA .. entry.file
    entry.target = sounds.byKey[entry.event]
    sounds.byForeign[normalizePath(entry.path)] = entry
end

local function daylightSetting(scope, path)
    local api = xiv.daylight()
    if not api or type(api.GetSetting) ~= "function" then
        return nil
    end
    local ok, value = pcall(api.GetSetting, scope, path)
    if ok then
        return value
    end
    return nil
end

function sounds.variable(event)
    return "sound_" .. event.key
end

function sounds.choice(event)
    return xiv.setting(sounds.variable(event))
end

function sounds.hasGameSound(event)
    return event.files ~= nil or event.kits ~= nil or event.teach ~= nil or event.windows ~= nil or event.visit == true
end

function sounds.windowVariable(group)
    return "soundWindow_" .. group.key
end

for _, event in ipairs(sounds.EVENTS) do
    xiv.DEFAULTS[sounds.variable(event)] = event.sound
end

for _, group in ipairs(sounds.WINDOWS) do
    xiv.DEFAULTS[sounds.windowVariable(group)] = group.default
end

function sounds.windowMode(group)
    return xiv.setting(sounds.windowVariable(group))
end

function sounds.choiceLabel(event, value)
    if value == "game" then
        if sounds.hasGameSound(event) then
            return tr("Default")
        end
        return tr("Off")
    end
    if value == "none" then
        return tr("Silent")
    end
    local sound = xiv.SOUND_BY_KEY[value]
    if sound then
        return sound.label
    end
    return tostring(value)
end

function sounds.daylightMode(event)
    if event.daylight == "windows" or event.daylight == "clicks" then
        local master = daylightSetting("general", "sounds")
        if master == nil then
            return nil
        end
        if master == false then
            return "game"
        end
        local mode = daylightSetting("general", "soundKinds." .. event.daylight)
        if mode == "game" or mode == "none" then
            return mode
        end
        return "soft"
    end
    if event.daylight == "chat" then
        local value = daylightSetting("Chat", "whisperSound")
        if value == nil then
            return nil
        end
        if value == "game" or value == "none" then
            return value
        end
        return "soft"
    end
    if event.daylight == "errors" then
        if daylightSetting("QoL", "quietErrors") == true and daylightSetting("QoL", "errorSound") == true then
            return "soft"
        end
    end
    return nil
end

local function wantMuted(event)
    return xiv.setting("sounds") and sounds.choice(event) ~= "game"
end

local function windowMuted(group, event)
    local mode = sounds.windowMode(group)
    return xiv.setting("sounds") and (mode == "none" or mode == "ffxiv" and sounds.choice(event) ~= "game")
end

local function foreignWanted(entry)
    if not wantMuted(entry.target) then
        return false
    end
    if not entry.whisper then
        return true
    end
    if daylightSetting("Chat", "whisperSound") ~= entry.whisper then
        return false
    end
    if daylightSetting("Chat", "guildSound") == entry.whisper then
        return false
    end
    if entry.whisper == sounds.DAYLIGHT_PING and daylightSetting("Chat", "alertSound") == true then
        return false
    end
    return true
end

function sounds.overrides(event)
    for _, entry in ipairs(sounds.FOREIGN) do
        if entry.target == event and foreignWanted(entry) then
            return true
        end
    end
    return false
end

function sounds.deferred(event)
    if sounds.daylightMode(event) ~= "soft" then
        return false
    end
    return not sounds.overrides(event)
end

function sounds.deferNote(event)
    local note = nil
    if event.daylight == "windows" then
        note = tr("DaylightUI is playing its own window sounds. To hear these, change DaylightUI > General > Sounds > Windows.")
    elseif event.daylight == "clicks" then
        note = tr("DaylightUI is playing its own click sounds. To hear these, change DaylightUI > General > Sounds > Clicks.")
    elseif event.daylight == "chat" then
        note = tr("DaylightUI is playing its own whisper sound. To hear this one, change DaylightUI > Chat > Whisper sound.")
    elseif event.daylight == "errors" then
        note = tr("DaylightUI is playing its own error sound. To hear this one, turn off DaylightUI > QoL > Error sound.")
    end
    if not note then
        return nil
    end
    if event.daylight == "chat" then
        return note .. tr(" XIV Forever cannot replace this sound while DaylightUI uses it for guild chat or alerts.")
    end
    return note
end

local function daylightKeeps(event, file)
    if not sounds.DAYLIGHT_FILES[file] then
        return false
    end
    local mode = sounds.daylightMode(event)
    return mode == "soft" or mode == "none"
end

function sounds.syncSpeech()
    local db = xiv.db()
    if db.errorSpeech ~= nil then
        xiv.writeCVar("Sound_EnableErrorSpeech", db.errorSpeech)
        db.errorSpeech = nil
    end
    local event = sounds.byKey.error
    if wantMuted(event) and not sounds.deferred(event) then
        xiv.setTempCVar("Sound_EnableErrorSpeech", "0")
        return
    end
    xiv.clearTempCVar("Sound_EnableErrorSpeech")
end

local function canMute()
    return type(MuteSoundFile) == "function" and type(UnmuteSoundFile) == "function"
end

local function savedMutes()
    local saved = xiv.db().muted
    if type(saved) ~= "table" then
        return {}
    end
    return saved
end

local function storeMutes(saved)
    if next(saved) then
        xiv.db().muted = saved
        return
    end
    xiv.db().muted = nil
end

local function setMuted(saved, file, want, keep)
    if want then
        sounds.ours[file] = true
        saved[file] = true
        pcall(MuteSoundFile, file)
        return
    end
    if not sounds.ours[file] and not saved[file] then
        return
    end
    sounds.ours[file] = nil
    saved[file] = nil
    if not keep then
        pcall(UnmuteSoundFile, file)
    end
end

local function holdWindows()
    local want = false
    for _, event in ipairs(sounds.EVENTS) do
        want = want or event.daylight == "windows" and wantMuted(event)
    end
    xiv.holdDaylight("general", sounds.DAYLIGHT_WINDOWS, "game", want)
end

local function syncTeach(saved)
    for _, event in ipairs(sounds.EVENTS) do
        local want = sounds.teaching and wantMuted(event)
        for _, file in ipairs(event.teach or {}) do
            setMuted(saved, file, want, false)
        end
    end
end

function sounds.applyMutes()
    holdWindows()
    if not canMute() then
        return
    end
    local saved = savedMutes()
    for _, event in ipairs(sounds.EVENTS) do
        local want = wantMuted(event)
        for _, file in ipairs(event.files or {}) do
            setMuted(saved, file, want, daylightKeeps(event, file))
        end
    end
    local open, close = sounds.byKey.open, sounds.byKey.close
    for _, group in ipairs(sounds.WINDOWS) do
        setMuted(saved, group.openFile, windowMuted(group, open), daylightKeeps(open, group.openFile))
        setMuted(saved, group.closeFile, windowMuted(group, close), daylightKeeps(close, group.closeFile))
    end
    syncTeach(saved)
    for _, entry in ipairs(sounds.FOREIGN) do
        setMuted(saved, entry.path, foreignWanted(entry), false)
    end
    storeMutes(saved)
    sounds.syncSpeech()
end

local function applyTeach()
    if not canMute() then
        return
    end
    local saved = savedMutes()
    syncTeach(saved)
    storeMutes(saved)
end

function sounds.setTeaching(open)
    sounds.teachToken = sounds.teachToken + 1
    if open then
        sounds.teaching = true
        applyTeach()
        return
    end
    local token = sounds.teachToken
    C_Timer.After(sounds.TEACH_LINGER, function()
        if token ~= sounds.teachToken then
            return
        end
        sounds.teaching = false
        applyTeach()
    end)
end

function sounds.preview(key)
    local sound = xiv.SOUND_BY_KEY[key]
    if sound then
        PlaySoundFile(xiv.soundPath(sound), "SFX")
    end
end

function sounds.playWindow(group)
    PlaySound(group.open[1])
end

function sounds.ui(key)
    if xiv.setting("sounds") and xiv.setting("soundsMenus") then
        PlaySoundFile(xiv.soundPath(xiv.SOUND_BY_KEY[key]), "SFX")
    end
end

function sounds.pick(variable)
    local key = xiv.setting(variable)
    if key ~= "none" then
        sounds.ui(key)
    end
end

function sounds.cursor()
    sounds.pick("soundCursor")
end

function sounds.accept()
    sounds.pick("soundAccept")
end

function sounds.back()
    sounds.pick("soundBack")
end

function sounds.blocked()
    sounds.pick("soundBlocked")
end

function sounds.menu()
    sounds.pick("soundAccept")
end

function sounds.switch()
    sounds.pick("soundSwitch")
end

function sounds.leaveHud()
    sounds.pick("soundLeave")
end

function sounds.tick()
    local key = xiv.setting("countdownTick")
    if key ~= "none" and xiv.setting("sounds") then
        PlaySoundFile(xiv.soundPath(xiv.SOUND_BY_KEY[key]), "SFX")
    end
end

function sounds.fire(event, loud)
    if not event or not xiv.setting("sounds") then
        return
    end
    if not loud and xiv.quiet() then
        return
    end
    local sound = xiv.SOUND_BY_KEY[sounds.choice(event)]
    if not sound or sounds.deferred(event) then
        return
    end
    local now = GetTime()
    local last = sounds.last[event.key]
    if last and now - last < (event.gap or sounds.MIN_GAP) then
        return
    end
    sounds.last[event.key] = now
    local _, handle = PlaySoundFile(xiv.soundPath(sound), event.channel or "SFX")
    return handle
end

local function fireKey(key, loud)
    sounds.fire(sounds.byKey[key], loud)
end

local ducker = CreateFrame("Frame")
ducker:Hide()

local function releaseDuck()
    ducker:Hide()
    sounds.ducked = false
    sounds.duckLevel = 0
    for _, cvar in ipairs(sounds.DUCK_CVARS) do
        C_CVar.RemoveTempCVar(cvar)
    end
end

local function writeDuck(level)
    for index, cvar in ipairs(sounds.DUCK_CVARS) do
        local volume = sounds.duckBase[index] * (1 - level * (1 - sounds.DUCK_KEEP[index]))
        local text = string.format("%.2f", volume)
        if text ~= sounds.duckWritten[index] then
            sounds.duckWritten[index] = text
            C_CVar.SetTempCVar(cvar, text)
        end
    end
end

ducker:SetScript("OnUpdate", function()
    local t = (GetTime() - sounds.duckStart) / sounds.duckLength
    if t >= 1 then
        if sounds.duckTo == 0 then
            releaseDuck()
            return
        end
        ducker:Hide()
        t = 1
    end
    sounds.duckLevel = sounds.duckFrom + (sounds.duckTo - sounds.duckFrom) * t
    writeDuck(sounds.duckLevel)
end)

function sounds.duck(level, seconds)
    if not sounds.ducked then
        sounds.ducked = true
        for index, cvar in ipairs(sounds.DUCK_CVARS) do
            sounds.duckBase[index] = tonumber(C_CVar.GetCVar(cvar))
            sounds.duckWritten[index] = nil
        end
    end
    sounds.duckFrom = sounds.duckLevel
    sounds.duckTo = level
    sounds.duckStart = GetTime()
    sounds.duckLength = seconds
    ducker:Show()
end

function sounds.logOut()
    local handle = sounds.fire(sounds.byKey.camp, true)
    if not handle then
        return
    end
    sounds.logOutHandle = handle
    sounds.duck(1, sounds.DUCK_IN)
end

function sounds.stayIn()
    if not sounds.logOutHandle then
        return
    end
    StopSound(sounds.logOutHandle, sounds.STOP_FADE)
    sounds.logOutHandle = nil
    sounds.duck(0, sounds.DUCK_OUT)
end

function sounds.leave()
    sounds.logOutHandle = nil
    releaseDuck()
end

local function isMe(name)
    if type(name) ~= "string" or xiv.isSecret(name) then
        return false
    end
    return xiv.ask(UnitIsUnit, name, "player") == true
end

local function inDungeon()
    local inside, kind = IsInInstance()
    if xiv.isSecret(inside) or xiv.isSecret(kind) then
        return false
    end
    return inside and sounds.INSTANCE_KINDS[kind] or false
end

local function hush()
    local _, handle = PlaySoundFile(xiv.soundPath(xiv.SOUND_BY_KEY.openWindow), "SFX")
    if handle then
        StopSound(handle)
        StopSound(handle - 1)
    end
end

local function takeOver(event)
    local handle = sounds.fire(event)
    if handle then
        StopSound(handle - 1)
    elseif sounds.choice(event) == "none" and xiv.setting("sounds") then
        hush()
    end
end

local function shown(visit)
    local frame = _G[visit.frame]
    return frame and frame:IsShown()
end

local function arriving()
    for _, visit in ipairs(sounds.VISITS) do
        if visit ~= sounds.visit and shown(visit) then
            return visit
        end
    end
    return nil
end

local function leaving()
    local visit = sounds.visit
    return visit and _G[visit.frame] and not shown(visit) and visit
end

local function mark(visit, key)
    sounds.visit = visit
    sounds.visitAt = GetTime()
    sounds.visitEvent = sounds.byKey[key]
end

local function heard(window)
    local group, file = window.group, window.group.openFile
    if window.event == sounds.byKey.close then
        file = group.closeFile
    end
    return not windowMuted(group, window.event) and not daylightKeeps(window.event, file)
end

local function onWindow(window)
    local opens = window.event == sounds.byKey.open
    local visit = opens and arriving() or not opens and leaving()
    local late = not visit and sounds.visitAt == GetTime()
    if visit then
        mark(opens and visit or nil, opens and visit.open or visit.close)
    end

    if (visit or late) and wantMuted(sounds.visitEvent) then
        if not heard(window) then
            sounds.fire(sounds.visitEvent)
        elseif late then
            hush()
        else
            takeOver(sounds.visitEvent)
        end
    elseif sounds.windowMode(window.group) == "ffxiv" then
        sounds.fire(window.event)
    end
end

local function onBags(event)
    local at = GetTime()
    C_Timer.After(0, function()
        if sounds.visitAt < at then
            sounds.fire(event)
        end
    end)
end

local function opensSocial(kit)
    return kit == sounds.SOCIAL_KIT and SocialUIFrame:IsShown() and not sounds.social
end

local function onPlaySound(kit)
    if type(kit) ~= "number" then
        return
    end
    local window = sounds.windowKit[kit]
    if window then
        onWindow(window)
        return
    end
    if opensSocial(kit) and sounds.windowMode(sounds.windowKit[sounds.MENU_KIT].group) == "ffxiv" then
        sounds.fire(sounds.byKey.open)
        return
    end
    local event = sounds.byKit[kit]
    if not event then
        return
    end
    if event == sounds.byKey.bags or event == sounds.byKey.bagsClose then
        onBags(event)
    elseif event.shared then
        takeOver(event)
    else
        sounds.fire(event)
    end
end

local function visitOf(kind)
    for _, visit in ipairs(sounds.VISITS) do
        if visit.kind == kind then
            return visit
        end
    end
    return nil
end

local function onBuy()
    sounds.boughtAt = GetTime()
end

local function keepMuted(file)
    if sounds.ours[file] and type(MuteSoundFile) == "function" then
        pcall(MuteSoundFile, file)
    end
end

local function onPlaySoundFile(file)
    if type(file) ~= "string" or xiv.isSecret(file) then
        return
    end
    local entry = sounds.byForeign[normalizePath(file)]
    if entry and sounds.ours[entry.path] then
        sounds.fire(entry.target)
    end
end

local function hookChat()
    if type(ChatFrameUtil) == "table" and type(ChatFrameUtil.ActivateChat) == "function" then
        hooksecurefunc(ChatFrameUtil, "ActivateChat", function()
            fireKey("chat")
        end)
        return
    end
    if type(ChatEdit_ActivateChat) == "function" then
        hooksecurefunc("ChatEdit_ActivateChat", function()
            fireKey("chat")
        end)
    end
end

local function watchDaylight()
    local api = xiv.daylight()
    if not api or type(api.On) ~= "function" then
        return
    end
    pcall(api.On, "SettingChanged", function(scope)
        if scope == "general" or scope == "Chat" or scope == "QoL" then
            sounds.applyMutes()
        end
    end, "XIVForever")
end

if type(PlaySound) == "function" then
    hooksecurefunc("PlaySound", onPlaySound)
end
if type(UnmuteSoundFile) == "function" then
    hooksecurefunc("UnmuteSoundFile", keepMuted)
end
if type(PlaySoundFile) == "function" then
    hooksecurefunc("PlaySoundFile", onPlaySoundFile)
end
hooksecurefunc("BuyMerchantItem", onBuy)
hooksecurefunc("BuybackItem", onBuy)
hookChat()

local function watchSocial()
    SocialUIFrame:HookScript("OnShow", function()
        sounds.social = true
    end)
    SocialUIFrame:HookScript("OnHide", function()
        sounds.social = false
    end)
end

xiv.on("PLAYER_LOGIN", function()
    watchDaylight()
    watchSocial()
    sounds.applyMutes()
    releaseDuck()
end)

xiv.on("PLAYER_ENTERING_WORLD", function(_, isLogin, isReload)
    local inside = inDungeon()
    local was = sounds.inInstance
    sounds.inInstance = inside
    sounds.visit = nil
    sounds.groupSize = GetNumGroupMembers()
    if isLogin or isReload or was == nil then
        return
    end
    if inside and not was then
        fireKey("instance", true)
    end
end)

xiv.on("GROUP_ROSTER_UPDATE", function()
    local size = GetNumGroupMembers()
    local was = sounds.groupSize
    sounds.groupSize = size
    if was == nil or IsInRaid() then
        return
    end
    if size == sounds.PARTY_SIZE and was < sounds.PARTY_SIZE then
        fireKey("partyFull", true)
    end
end)

xiv.on("PLAYER_TARGET_CHANGED", function()
    if UnitExists("target") then
        fireKey("target")
        return
    end
    fireKey("untarget")
end)

xiv.on("PLAYER_REGEN_DISABLED", function()
    fireKey("combat")
end)

xiv.on("CHAT_MSG_WHISPER", function()
    fireKey("whisper")
end)

xiv.on("CHAT_MSG_BN_WHISPER", function()
    fireKey("whisper")
end)

xiv.on("PARTY_INVITE_REQUEST", function()
    fireKey("invite")
end)

xiv.on("READY_CHECK", function(_, initiator)
    if not isMe(initiator) then
        fireKey("ready")
    end
end)

xiv.on("LFG_PROPOSAL_SHOW", function()
    fireKey("ready")
end)

xiv.on("UI_ERROR_MESSAGE", function()
    fireKey("error")
end)

xiv.on("PLAYER_INTERACTION_MANAGER_FRAME_SHOW", function(_, kind)
    local visit = visitOf(kind)
    if visit and visit ~= sounds.visit then
        mark(visit, visit.open)
        sounds.fire(sounds.visitEvent)
    end
end)

xiv.on("PLAYER_INTERACTION_MANAGER_FRAME_HIDE", function(_, kind)
    local visit = visitOf(kind)
    if visit and visit == sounds.visit then
        mark(nil, visit.close)
        sounds.fire(sounds.visitEvent)
    end
end)

xiv.on("ITEM_PUSH", function()
    if GetTime() - sounds.boughtAt < sounds.BUY_WAIT then
        fireKey("buy")
    end
end)

xiv.on("LOOT_OPENED", function()
    fireKey("loot")
end)

xiv.on("EQUIPMENT_SWAP_FINISHED", function(_, result)
    if xiv.isSecret(result) then
        return
    end
    if result then
        fireKey("gearSet")
    end
end)

xiv.on("SCREENSHOT_SUCCEEDED", function()
    fireKey("screenshot")
end)

xiv.on("QUEST_ACCEPTED", function()
    fireKey("questAccept")
end)

xiv.on("QUEST_TURNED_IN", function()
    fireKey("questComplete")
end)

xiv.on("PLAYER_LEVEL_UP", function()
    fireKey("levelUp")
end)

xiv.on("LEARNED_SPELL_IN_SKILL_LINE", function()
    fireKey("spell")
end)

xiv.on("LEARNED_SPELL_IN_TAB", function()
    fireKey("spell")
end)

xiv.on("TRAINER_SHOW", function()
    sounds.setTeaching(true)
end)

xiv.on("TRAINER_CLOSED", function()
    sounds.setTeaching(false)
end)

xiv.on("QUEST_COMPLETE", function()
    sounds.setTeaching(true)
end)

xiv.on("QUEST_FINISHED", function()
    sounds.setTeaching(false)
end)

xiv.on("ACHIEVEMENT_EARNED", function()
    fireKey("achievement")
end)

xiv.on("LOOT_ITEM_ROLL_WON", function()
    fireKey("lootWon")
end)

xiv.on("ENCOUNTER_END", function(_, _, _, _, _, success)
    if xiv.isSecret(success) then
        return
    end
    if success == 0 then
        fireKey("wipe")
    end
end)

xiv.on("PLAYER_CAMPING", sounds.logOut)
xiv.on("LOGOUT_CANCEL", sounds.stayIn)
xiv.on("PLAYER_LEAVING_WORLD", sounds.leave)
