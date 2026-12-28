local _, xiv = ...

local tr = xiv.text

local options = {}
xiv.Options = options

options.TITLE = "XIV Forever"
options.settings = {}
options.RESET_WINDOW = 5
options.resetUntil = 0

local function variable(key)
    return "XIVForever_" .. key
end

local function addSetting(category, entry, kind)
    local function get()
        return xiv.Schema.get(entry)
    end
    local function set(value)
        xiv.store(entry.key, value)
    end
    local setting = Settings.RegisterProxySetting(category, variable(entry.key), kind, entry.label, entry.default, get, set)
    setting:SetValueChangedCallback(function(_, value)
        xiv.Schema.apply(entry, value)
    end)
    options.settings[entry.key] = setting
    return setting
end

local function sliderOptions(entry)
    local low, high = xiv.Schema.limits(entry)
    local slider = Settings.CreateSliderOptions(low, high, entry.step or 1)
    if MinimalSliderWithSteppersMixin and MinimalSliderWithSteppersMixin.Label then
        if entry.format then
            slider:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, entry.format)
        else
            slider:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right)
        end
    end
    return slider
end

local function choiceOptions(entry)
    return function()
        local container = Settings.CreateControlTextContainer()
        for _, item in ipairs(xiv.Schema.values(entry)) do
            container:Add(item.value, item.label)
        end
        return container:GetData()
    end
end

local function tooltip(entry)
    return function()
        local lines = { xiv.Schema.text(entry) }
        for _, item in ipairs(xiv.Schema.values(entry)) do
            if item.text then
                lines[#lines + 1] = tr("%1: %2", item.label, item.text)
            end
        end
        return table.concat(lines, "\n")
    end
end

local function settingKind(entry)
    local default = entry.default
    if type(default) == "boolean" then
        return "boolean"
    end
    if type(default) == "number" then
        return "number"
    end
    return "string"
end

local function onOffChoice(entry)
    if entry.kind ~= "choice" or type(entry.default) ~= "boolean" then
        return false
    end
    return true
end

local function addHeader(layout, name, tip)
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer(name, tip))
end

local function addButton(layout, name, text, onClick, tip)
    layout:AddInitializer(CreateSettingsButtonInitializer(name, text, onClick, tip, true))
end

local function addEntry(category, layout, entry)
    if entry.kind == "action" then
        addButton(layout, entry.label, xiv.Schema.button(entry), entry.optionsRun or entry.run, xiv.Schema.text(entry))
        return
    end
    local setting = addSetting(category, entry, settingKind(entry))
    if entry.kind == "toggle" or onOffChoice(entry) then
        Settings.CreateCheckbox(category, setting, tooltip(entry)())
    elseif entry.kind == "range" then
        Settings.CreateSlider(category, setting, sliderOptions(entry), tooltip(entry)())
    else
        Settings.CreateDropdown(category, setting, choiceOptions(entry), tooltip(entry))
    end
end

local function register()
    if type(Settings) ~= "table" or type(Settings.RegisterVerticalLayoutCategory) ~= "function" then
        return
    end
    local category = Settings.RegisterVerticalLayoutCategory(options.TITLE)
    local layout = SettingsPanel:GetLayout(category)
    options.category = category
    local schema = xiv.Schema
    for _, tab in ipairs(schema.TABS) do
        local section = nil
        for _, entry in ipairs(schema.list) do
            if entry.tab == tab.key and entry.kind ~= "chord" and entry.kind ~= "sets" and not entry.menuOnly then
                if entry.section ~= section then
                    section = entry.section
                    addHeader(layout, tr("%1: %2", tab.page .. " / " .. tab.label, xiv.sense(section, "section")))
                end
                addEntry(category, layout, entry)
            end
        end
    end
    Settings.RegisterAddOnCategory(category)
end

function options.open()
    if options.category and Settings and Settings.OpenToCategory then
        Settings.OpenToCategory(options.category:GetID())
    end
end

function options.set(key, value)
    local entry = xiv.Schema and xiv.Schema.byKey[key]
    if entry then
        xiv.Schema.set(entry, value)
        return
    end
    local setting = options.settings[key]
    if setting then
        setting:SetValue(value)
        return
    end
    xiv.store(key, value)
end

function options.resetAll()
    if InCombatLockdown() then
        xiv.say(tr("can't reset settings in a fight."))
        return
    end
    if xiv.GameSettings.managed() then
        xiv.GameSettings.stop()
    end
    xiv.resetSettings()
    xiv.Pad.apply()
    ReloadUI()
end

function options.resetArmed()
    return GetTime() < options.resetUntil
end

function options.confirmReset(again)
    if InCombatLockdown() then
        xiv.say(tr("can't reset settings in a fight."))
        return
    end
    if options.resetArmed() then
        options.resetAll()
        return
    end
    options.resetUntil = GetTime() + options.RESET_WINDOW
    xiv.say(tr("%1 within %2 seconds to put every setting back to its default. Your cross hotbar slots stay.", again,
        options.RESET_WINDOW))
end

local function onOff(value)
    if value then
        return tr("on")
    end
    return tr("off")
end

local function listSounds()
    for _, event in ipairs(xiv.Sounds.EVENTS) do
        local label = xiv.Sounds.choiceLabel(event, xiv.Sounds.choice(event))
        if xiv.Sounds.deferred(event) then
            label = tr("%1 (DaylightUI's sound plays instead)", label)
        end
        xiv.say(tr("%1: %2", event.label, label))
    end
end

local function listSoundKeys()
    local keys = {}
    for _, sound in ipairs(xiv.SOUNDS) do
        keys[#keys + 1] = sound.key
    end
    xiv.say(tr("Sounds: %1", table.concat(keys, ", ")))
end

local CROSSBAR_TOGGLES = { wx = "xhbWX", both = "xhbLR", sets = "xhbSetChange", forms = "xhbForms", top = "xhbShowTop", lock = "xhbLock" }
local CROSSBAR_NAMES = {
    xhbWX = tr("WXHB double tap"),
    xhbLR = tr("expanded hold"),
    xhbSetChange = tr("R1 set change"),
    xhbForms = tr("sets per form"),
    xhbShowTop = tr("always display WXHB"),
    xhbLock = tr("slot lock"),
}

local function crossbarSay(text)
    xiv.say(tr("Cross hotbar: %1", text))
end

local function crossbarCommand(rest)
    local word, value = string.match(rest or "", "^%s*(%S*)%s*(.-)%s*$")
    word = string.lower(word or "")
    local crossbar = xiv.Crossbar
    if word == "" then
        local on = not xiv.setting("crossbar")
        if on then
            local other = crossbar.otherController()
            if other then
                crossbarSay(tr("%1 is also running. Both use the triggers, so turn it off first.", other))
            end
        end
        options.set("crossbar", on)
        crossbarSay(tr("%1.", onOff(on)))
        return
    end
    if word == "hold" or word == "toggle" or word == "mixed" then
        options.set("xhbActivation", word)
        crossbarSay(tr("L2 and R2 now use %1.", xiv.Schema.label(xiv.Schema.byKey.xhbActivation, word)))
        return
    end
    if word == "tap" then
        local ticks = tonumber(value)
        if not ticks or ticks < 2 or ticks > 5 then
            crossbarSay(tr("use /xiv crossbar tap 2 to 5. Each step adds 0.2 s."))
            return
        end
        ticks = math.floor(ticks)
        options.set("xhbTapTicks", ticks)
        crossbarSay(tr("double-tap window %1 s.", string.format("%.1f", 0.2 * ticks)))
        return
    end
    if word == "scale" then
        local percent = tonumber(value)
        if not percent or percent < 60 or percent > 200 then
            crossbarSay(tr("use /xiv crossbar scale 60 to 200 (percent, in steps of 5)."))
            return
        end
        options.set("xhbScale", xiv.Schema.clamp(xiv.Schema.byKey.xhbScale, percent))
        crossbarSay(tr("size %1%.", xiv.setting("xhbScale")))
        return
    end
    local key = CROSSBAR_TOGGLES[word]
    if key then
        options.set(key, not xiv.setting(key))
        crossbarSay(tr("%1 %2.", CROSSBAR_NAMES[key], onOff(xiv.setting(key))))
        return
    end
    if word == "status" then
        for _, line in ipairs(crossbar.describe()) do
            crossbarSay(line)
        end
        return
    end
    if word == "debug" then
        crossbar.debug = not crossbar.debug
        crossbarSay("debug " .. onOff(crossbar.debug) .. ".")
        return
    end
    crossbarSay(tr("unknown option %1. /xiv help lists them.", word))
end

local BANNER_WORDS = {
    quest = "questAccept", complete = "questComplete", level = "levelUp", zone = "zone", area = "area",
    duty = "dutyStart", cleared = "dutyComplete", failed = "dutyFailed",
}

local function bannerCommand(rest)
    local key = BANNER_WORDS[string.lower(rest or "")]
    if not key then
        xiv.say(tr("/xiv banner quest, complete, level, zone, area, duty, cleared or failed shows that banner."))
        return
    end
    xiv.Banner.preview(key)
end

SLASH_XIVFOREVER1 = "/xiv"
SLASH_XIVFOREVER2 = "/xivforever"
SlashCmdList.XIVFOREVER = function(message)
    local command, rest = string.match(message or "", "^%s*(%S*)%s*(.-)%s*$")
    command = string.lower(command or "")
    if command == "sounds" then
        listSounds()
        return
    end
    if command == "play" then
        if xiv.SOUND_BY_KEY[rest] then
            xiv.Sounds.preview(rest)
            return
        end
        listSoundKeys()
        return
    end
    if command == "arrow" then
        options.set("arrow", not xiv.setting("arrow"))
        xiv.say(tr("Target arrow %1.", onOff(xiv.setting("arrow"))))
        return
    end
    if command == "mute" then
        options.set("sounds", not xiv.setting("sounds"))
        xiv.say(tr("Sounds %1.", onOff(xiv.setting("sounds"))))
        return
    end
    if command == "countdown" then
        xiv.Countdown.preview()
        return
    end
    if command == "map" and string.lower(rest) == "journal" then
        options.set("mapLog", not xiv.setting("mapLog"))
        xiv.say(tr("Journal beside the map: %1.", onOff(xiv.setting("mapLog"))))
        return
    end
    if command == "map" then
        xiv.MapWindow.toggle()
        return
    end
    if command == "cast" or command == "castbar" then
        xiv.CastBar.preview(string.lower(rest or "") == "interrupt" and "interrupt" or nil)
        return
    end
    if command == "damage" then
        xiv.Damage.preview()
        return
    end
    if command == "obtained" then
        xiv.Obtained.preview()
        return
    end
    if command == "banner" or command == "banners" then
        bannerCommand(rest)
        return
    end
    if command == "test" then
        local what = string.lower(rest or "")
        if what == "" or what == "party" then
            xiv.PartyList.toggleTest()
            return
        end
        xiv.say(tr("/xiv test party shows the party list with you and four sample members."))
        return
    end
    if command == "crossbar" or command == "xhb" then
        crossbarCommand(rest)
        return
    end
    if command == "ranks" then
        local count = xiv.Placement.upgradeAll()
        if count == nil then
            xiv.say(tr("can't change the cross hotbar in combat or while something is on the cursor."))
            return
        end
        xiv.say(count == 1 and tr("upgraded 1 cross hotbar slot to your best rank.")
            or tr("upgraded %1 cross hotbar slots to your best rank.", count))
        return
    end
    if command == "ring" and string.lower(rest) == "trace" then
        xiv.Arrow.tracing = not xiv.Arrow.tracing
        xiv.say("ring trace " .. onOff(xiv.Arrow.tracing) .. (xiv.Arrow.tracing
            and ": walk toward and away from your soft target, then /reload to save it." or "."))
        return
    end
    if command == "ring" then
        local line = xiv.Arrow.probe()
        xiv.Log.add("probe", line)
        xiv.say(line)
        return
    end
    if command == "mark" then
        xiv.Log.add("mark", rest)
        xiv.say(rest == "" and tr("marked the event log. It's saved when you reload or log out.")
            or tr("marked the event log: %1. It's saved when you reload or log out.", rest))
        return
    end
    if command == "log" then
        if string.lower(rest) == "clear" then
            xiv.Log.clear()
            xiv.say(tr("event log cleared."))
            return
        end
        xiv.Log.show(tonumber(rest) or xiv.Log.SHOWN)
        return
    end
    if command == "help" then
        xiv.say(tr("/xiv opens the main menu. /xiv options opens these settings in the Options window. /xiv arrow toggles the target arrow, /xiv mute toggles sounds, /xiv sounds lists each moment's sound and /xiv play <sound> plays one."))
        xiv.say(tr("/xiv map opens or closes the map. /xiv map journal shows or hides the Journal beside it."))
        xiv.say(tr("Samples: /xiv banner quest, complete, level, zone, area, duty, cleared or failed. /xiv countdown, /xiv obtained, /xiv cast (or /xiv cast interrupt), /xiv damage, and /xiv test party (again to stop)."))
        xiv.say(tr("/xiv reset, twice within 5 seconds, puts every XIV Forever setting back to its default; your cross hotbar slots stay."))
        xiv.say(tr("/xiv mark <note> marks the event log the moment something goes wrong. /xiv log [count] shows the latest entries, /xiv log clear empties it."))
        xiv.say(tr("/xiv crossbar turns the cross hotbar on or off. Add hold, toggle or mixed for the trigger style; tap 2-5 for the double-tap window; wx, both, sets, forms, top or lock to toggle those options; scale 60-200 for its size; status or debug to track down problems."))
        return
    end
    if command == "options" then
        options.open()
        return
    end
    if command == "reset" then
        options.confirmReset(tr("type /xiv reset again"))
        return
    end
    xiv.Menu.toggle()
end

xiv.onLoad(register)
