local _, xiv = ...

local schema = {}
xiv.Schema = schema

schema.PAGES = {
    { label = "Control Settings", short = "Control", icon = 1 },
    { label = "UI Settings", short = "UI", icon = 2 },
    { label = "Nameplate Settings", short = "Nameplates", icon = 3 },
    { label = "Hotbar Settings", short = "Hotbars", icon = 4 },
    { label = "Sound Settings", short = "Sounds", icon = 5 },
    { label = "Gamepad Settings", short = "Gamepad", icon = 6 },
    { label = "Keybind", short = "Keybind", icon = 9 },
    { label = "Other Settings", short = "Other", icon = 7 },
    { label = "HUD Layout", short = "HUD Layout", icon = 8 },
}

schema.TABS = {
    { key = "controls", page = "Control Settings", label = "General",
        help = "Choose how you move, and how the camera turns, zooms and follows you." },
    { key = "targeting", page = "Control Settings", label = "Target",
        help = "Choose how you pick targets with the D-pad, soft targeting and auto-target, and when you auto-attack." },
    { key = "appearance", page = "UI Settings", label = "General",
        help = "Choose the fonts, text size, outline and color strength every element takes, the window cursor and sleeping to log out." },
    { key = "params", page = "UI Settings", label = "HP & EXP",
        help = "Change your HP and MP bar, your EXP bar and the rested moon." },
    { key = "target", page = "UI Settings", label = "Target",
        help = "Change the target and focus bars." },
    { key = "party", page = "UI Settings", label = "Party List",
        help = "Change the party list." },
    { key = "status", page = "UI Settings", label = "Status",
        help = "Change your status bar and every status icon." },
    { key = "combat", page = "UI Settings", label = "Combat",
        help = "Change your cast bar, your job gauge and the damage numbers." },
    { key = "banners", page = "UI Settings", label = "Banners",
        help = "Choose which banners, zone titles, countdowns and pop-ups appear." },
    { key = "duty", page = "UI Settings", label = "Duty List",
        help = "Change the Duty List and the quest progress line." },
    { key = "dialogue", page = "UI Settings", label = "Dialogue",
        help = "Change the text boxes NPCs speak in, the choices they offer and the balloons over heads." },
    { key = "nameplates", page = "Nameplate Settings", label = "General",
        help = "Change the names over units." },
    { key = "players", page = "Nameplate Settings", label = "Players",
        help = "Choose what shows over each group of players." },
    { key = "npcs", page = "Nameplate Settings", label = "Enemies & NPCs",
        help = "Choose what shows over enemies and NPCs." },
    { key = "markers", page = "Nameplate Settings", label = "Markers",
        help = "Change the target arrow, focus marker and soft target ring." },
    { key = "display", page = "Hotbar Settings", label = "Display",
        help = "Change how recast timers show on your slots, lock the hotbar and let Masque skin it." },
    { key = "crossbar", page = "Hotbar Settings", label = "Cross",
        help = "Turn on the cross hotbar and choose how it looks, responds and changes sets." },
    { key = "custom", page = "Hotbar Settings", label = "Custom",
        help = "Set up expanded hold, the W cross hotbar and which sets you cycle through." },
    { key = "sounds", page = "Sound Settings", label = "General",
        help = "Turn XIV Forever's sounds on or off and choose the sounds of its menus." },
    { key = "moments", page = "Sound Settings", label = "Moments",
        help = "Choose the sounds for alerts and big moments." },
    { key = "windows", page = "Sound Settings", label = "Windows",
        help = "Choose the sounds windows make as they open and close." },
    { key = "music", page = "Sound Settings", label = "Music",
        help = "Turn on XIV music, choose how it changes, and pick the music for each zone and dungeon." },
    { key = "gamepad", page = "Gamepad Settings", label = "Gamepad",
        help = "Choose which menu Open Main Menu opens, and the control guide." },
    { key = "bind_movement", page = "Keybind", label = "Movement",
        help = "Choose the buttons and keys that move you and the camera." },
    { key = "bind_targeting", page = "Keybind", label = "Targeting",
        help = "Choose the buttons and keys that pick targets, and the D-pad targeting buttons." },
    { key = "bind_shortcuts", page = "Keybind", label = "Shortcuts",
        help = "Choose the buttons and keys that open windows and menus." },
    { key = "bind_system", page = "Keybind", label = "System",
        help = "Choose the buttons and keys for settings, chat, the interface and logging out." },
    { key = "bind_hotbar", page = "Keybind", label = "Hotbar",
        help = "Choose the buttons that bring up the cross hotbar, change sets and reach the duty action and edit mode." },
    { key = "other", page = "Other Settings", label = "Other",
        help = "Sell grey items and repair at merchants, choose how XIV Forever works alongside other addons, keep an event log, or reset every setting." },
    { key = "hudHotbars", page = "HUD Layout", label = "Hotbars",
        help = "Move, resize and fade the cross hotbar and each half of the W cross hotbar, and fine-tune their spacing." },
    { key = "hudCharacter", page = "HUD Layout", label = "Character",
        help = "Move, resize and fade your HP and MP bar, EXP bar, rested moon, cast bar, job gauge and status bars." },
    { key = "hudTarget", page = "HUD Layout", label = "Target & Party",
        help = "Move, resize and fade the target and focus bars and the party list." },
    { key = "hudDuty", page = "HUD Layout", label = "Duty",
        help = "Move, resize and fade the Duty List and the quest progress line." },
    { key = "hudText", page = "HUD Layout", label = "Text & Banners",
        help = "Move and resize the text about you, the banners, the countdown, the Obtained pop-ups and the control guide." },
}

schema.list = {}
schema.byKey = {}

local function statusSample(stage)
    return xiv.StatusInfo.sample(stage)
end

local function targetSample(stage)
    return xiv.TargetBar.sample(stage)
end

local function partySample(stage)
    return xiv.PartyList.sample(stage)
end

local function castSample(stage)
    return xiv.CastBar.sample(stage)
end

local function damageSample(stage)
    return xiv.Damage.sample(stage)
end

local function paramSample(stage)
    return xiv.ParameterBar.sample(stage)
end

local function expSample(stage)
    return xiv.ExpBar.sample(stage)
end

local function crossbarSample(stage)
    return xiv.CrossbarView.sample(stage)
end

local function fadeSample(stage)
    return xiv.CrossbarView.sample(stage, "fade")
end

local function wideSample(stage)
    return xiv.CrossbarView.sample(stage, "wide")
end

local function recastSample(stage)
    return xiv.CrossbarView.sample(stage, "recast")
end

local function platesSample(stage)
    return xiv.Nameplates.sample(stage)
end

local function markersSample(stage)
    return xiv.Arrow.sample(stage)
end

local function bannerSample(key)
    return function(stage)
        return xiv.Banner.sample(stage, key)
    end
end

local function countdownSample(stage)
    return xiv.Countdown.sample(stage)
end

local function obtainedSample(stage)
    return xiv.Obtained.sample(stage)
end

local function restedSample(stage)
    return xiv.Rested.sample(stage)
end

local function jobGaugeSample(stage)
    return xiv.JobGauge.sample(stage)
end

local function dutySample(stage)
    return xiv.DutyList.sample(stage)
end

local function dungeonSample(stage)
    return xiv.DutyList.sample(stage, "dungeon")
end

local function raidSample(stage)
    return xiv.DutyList.sample(stage, "raid")
end

local function progressSample(stage)
    return xiv.QuestProgress.sample(stage)
end

local function cursorSample(stage)
    return xiv.WindowCursor.sample(stage)
end

local function guideSample(stage)
    return xiv.ControlGuide.sample(stage)
end

schema.SAMPLES = {
    ["Appearance"] = targetSample,
    ["Target bar"] = targetSample,
    ["Focus target bar"] = targetSample,
    ["Your status effects"] = statusSample,
    ["Status icons"] = statusSample,
    ["Enfeeblements"] = statusSample,
    ["Other effects"] = statusSample,
    ["Party list"] = partySample,
    ["Party status effects"] = partySample,
    ["Class icons"] = partySample,
    ["Cast bar"] = castSample,
    ["Damage numbers"] = damageSample,
    ["Text about you"] = damageSample,
    ["HP and MP"] = paramSample,
    ["EXP bar"] = expSample,
    ["General Settings"] = crossbarSample,
    ["Cross Hotbar Transparency"] = fadeSample,
    ["Cross Hotbar Size"] = crossbarSample,
    ["Cross Hotbar Display Type"] = crossbarSample,
    ["W Cross Hotbar Display Settings"] = crossbarSample,
    ["Hotbar Sets"] = crossbarSample,
    ["W Cross Hotbar"] = wideSample,
    ["Hotbar Display Settings"] = recastSample,
    ["Hotbar Text"] = crossbarSample,
    ["Hotbar Highlights"] = function(stage)
        return xiv.CrossbarView.sample(stage, "procs")
    end,
    ["Nameplates"] = platesSample,
    ["HP gauge"] = platesSample,
    ["Target arrow"] = markersSample,
    ["Focus"] = markersSample,
    ["Soft target"] = markersSample,
    ["Banners"] = bannerSample("questAccept"),
    ["Zone title"] = bannerSample("zone"),
    ["Countdown"] = countdownSample,
    ["Obtained pop-ups"] = obtainedSample,
    ["Rested marker"] = restedSample,
    ["Job gauge"] = jobGaugeSample,
    ["Duty List"] = dutySample,
    ["Duty List look"] = dutySample,
    ["Polestar"] = dutySample,
    ["Quest progress"] = progressSample,
    ["Control Guide"] = guideSample,
}

local XHB = { "xhb", "xhbWXL", "xhbWXR" }
schema.ELEMENTS = {
    ["Appearance"] = { "target", "focus" },
    ["Target bar"] = { "target" },
    ["Focus target bar"] = { "focus" },
    ["Your status effects"] = { "status" },
    ["Status icons"] = { "status" },
    ["Enfeeblements"] = { "statusDebuffs" },
    ["Other effects"] = { "statusOther" },
    ["Party list"] = { "party" },
    ["Party status effects"] = { "party" },
    ["Class icons"] = { "party" },
    ["Cast bar"] = { "castBar" },
    ["HP and MP"] = { "param" },
    ["EXP bar"] = { "exp" },
    ["Rested marker"] = { "rested" },
    ["Job gauge"] = { "jobGauge" },
    ["General Settings"] = XHB,
    ["Cross Hotbar"] = XHB,
    ["Cross Hotbar Transparency"] = XHB,
    ["Cross Hotbar Size"] = XHB,
    ["Cross Hotbar Display Type"] = XHB,
    ["Cross Hotbar Controls"] = XHB,
    ["W Cross Hotbar Display Settings"] = XHB,
    ["W Cross Hotbar"] = XHB,
    ["Left W Cross Hotbar"] = XHB,
    ["Right W Cross Hotbar"] = XHB,
    ["Expanded Hold Controls (Cannot Use Toggle Type)"] = XHB,
    ["Set Selection"] = XHB,
    ["Hotbar Sets"] = XHB,
    ["Abilities"] = XHB,
    ["Fine-Tuning"] = XHB,
    ["Hotbar Display Settings"] = XHB,
    ["Hotbar Text"] = XHB,
    ["Hotbar Highlights"] = XHB,
    ["Banners"] = { "XIVForeverBanner" },
    ["Zone title"] = { "XIVForeverZoneTitle" },
    ["Countdown"] = { "XIVForeverCountdown" },
    ["Duty List"] = { "duty" },
    ["Duty List look"] = { "duty" },
    ["Polestar"] = { "duty" },
    ["Quest progress"] = { "progress" },
    ["Control Guide"] = { "guide" },
}

local function add(entry)
    if entry.key and entry.default == nil then
        entry.default = xiv.DEFAULTS[entry.key]
    end
    entry.sample = entry.sample or schema.SAMPLES[entry.section]
    schema.list[#schema.list + 1] = entry
    if entry.key then
        schema.byKey[entry.key] = entry
    end
    return entry
end

local function withNote(module, text)
    return function()
        local note = xiv[module].note()
        if note then
            return text .. "\n\n" .. note
        end
        return text
    end
end

local SOFTENED = " Other colors are softened by Color softness and Color brightness under Appearance."

local function xivColors(swatch)
    local values = { { value = xiv.Appearance.XIV, label = "XIV", swatch = swatch, text = "The original color." } }
    for _, item in ipairs(xiv.Appearance.colors()) do
        values[#values + 1] = item
    end
    return function()
        return values
    end
end

local function classColors(module, field, original)
    local values = nil
    return function()
        if values then
            return values
        end
        local _, class = UnitClass("player")
        local color = RAID_CLASS_COLORS[class]
        values = {
            { value = xiv.Appearance.XIV, label = "XIV", swatch = xiv[module][field], text = original },
            { value = "class", label = "Class", swatch = { color.r, color.g, color.b }, text = "Your class's color." },
        }
        for _, item in ipairs(xiv.Appearance.colors()) do
            values[#values + 1] = item
        end
        return values
    end
end

local function offWhileDefault(key, label)
    return function()
        if xiv.setting(key) ~= "ffxiv" then
            return "Off while " .. label .. " is set to Default."
        end
        return nil
    end
end

local function offUnless(key, name)
    return function()
        if not xiv.setting(key) then
            return "Off until " .. name .. " is on."
        end
        return nil
    end
end

local function needsAll(...)
    local checks = { ... }
    return function()
        for _, check in ipairs(checks) do
            local reason = check()
            if reason then
                return reason
            end
        end
        return nil
    end
end

local needsCrossbar = offUnless("crossbar", "the cross hotbar")

local function crossbarChanged()
    if xiv.Crossbar then
        xiv.Crossbar.refresh()
    end
    if xiv.CrossbarView then
        xiv.CrossbarView.refresh()
    end
end

local function smartChanged()
    crossbarChanged()
    if xiv.Keybinds then
        xiv.Keybinds.claim()
    end
    if xiv.PartyNav then
        xiv.PartyNav.refresh()
    end
end

local function crossbarSwitch(on)
    if not xiv.Crossbar then
        return
    end
    if on then
        xiv.Crossbar.enable()
    else
        xiv.Crossbar.disable()
    end
end

local function menuKeyChanged()
    if xiv.Menu then
        xiv.Menu.claimOpen()
    end
end

local function viewChanged()
    if xiv.CrossbarView then
        xiv.CrossbarView.refresh()
    end
end

local function arrowChanged()
    xiv.Arrow.update(false)
end

local function partyChanged()
    xiv.Party.update()
end

local function mutesChanged()
    xiv.Sounds.applyMutes()
end

local function soundChanged(value)
    xiv.Sounds.applyMutes()
    xiv.Sounds.preview(value)
end

local function soundPreview(value)
    xiv.Sounds.preview(value)
end

local function windowPlay(group)
    return function()
        xiv.Sounds.playWindow(group)
    end
end

local function windowChanged(group)
    return function()
        xiv.Sounds.applyMutes()
        xiv.Sounds.playWindow(group)
    end
end

local function routes()
    local list = {}
    for set = 1, 8 do
        list[#list + 1] = { value = set .. "L", label = "Cross Hotbar " .. set .. " - Left" }
        list[#list + 1] = { value = set .. "R", label = "Cross Hotbar " .. set .. " - Right" }
    end
    list[#list + 1] = { value = "UL", label = "Cycle Up - Left", text = "The left side of the set after the one you're on." }
    list[#list + 1] = { value = "UR", label = "Cycle Up - Right", text = "The right side of the set after the one you're on." }
    list[#list + 1] = { value = "DL", label = "Cycle Down - Left", text = "The left side of the set before the one you're on." }
    list[#list + 1] = { value = "DR", label = "Cycle Down - Right", text = "The right side of the set before the one you're on." }
    list[#list + 1] = { value = "X1", label = "Extra bar 1",
        text = "A bar of 8 slots of its own." }
    list[#list + 1] = { value = "X2", label = "Extra bar 2",
        text = "A second bar of 8 slots of its own." }
    return list
end

schema.ARROW_COLORS = {
    ffxiv = { label = "By combat", text = "Gold until an enemy fights you, then red. Purple if someone else claimed it." },
    reaction = { label = "By reaction", text = "Red for enemies, gold for neutral ones until they fight." },
    white = { label = "White", text = "Plain white for every unit." },
}

local function arrowColors()
    local list = {}
    for _, choice in ipairs(xiv.Arrow.CHOICES) do
        local short = schema.ARROW_COLORS[choice.value]
        list[#list + 1] = { value = choice.value, label = short and short.label or choice.label, text = short and short.text or nil }
    end
    return list
end

local function soundValues(event)
    return function()
        local sounds = xiv.Sounds
        local list = { { value = "game", label = sounds.choiceLabel(event, "game") } }
        if sounds.hasGameSound(event) then
            list[#list + 1] = { value = "none", label = sounds.choiceLabel(event, "none") }
        end
        local default = xiv.SOUND_BY_KEY[event.sound]
        if default and default.pool ~= event.pool then
            list[#list + 1] = { value = default.key, label = default.label }
        end
        for _, sound in ipairs(xiv.SOUNDS) do
            if sound.pool == event.pool then
                list[#list + 1] = { value = sound.key, label = sound.label }
            end
        end
        return list
    end
end

local function soundText(event)
    return function()
        local sounds = xiv.Sounds
        local text = "The sound for this moment."
        if sounds.hasGameSound(event) then
            text = text .. " Any choice but Default replaces the usual sound."
        end
        local note = sounds.deferred(event) and sounds.deferNote(event)
        if note then
            text = text .. "\n\n" .. note
        end
        return text
    end
end

local function seconds(ticks)
    return string.format("%.1f s", ticks * 0.2)
end

local function plain(value)
    return tostring(value)
end

local function percent(value)
    return value .. "%"
end

local function pixels(value)
    return value .. " px"
end

local L = xiv.Layout

local function placeRows(add, base, prefix, name, stepX, stepY)
    local tip = base.tip or ""
    local function row(extra)
        local entry = {}
        for k, v in pairs(base) do
            entry[k] = v
        end
        for k, v in pairs(extra) do
            entry[k] = v
        end
        entry.tip = nil
        return add(entry)
    end
    local apply = base.apply
    row({ id = prefix .. "Move", kind = "action", label = "Move", button = "Move",
        run = function()
            xiv.Menu.place(prefix, name, base.previewBar)
        end,
        text = "Shows " .. name .. " on screen with an outline. Move it with the D-pad, or drag it with the mouse; "
            .. "where you let go, it takes the nearest anchor point. A keeps it, B puts it back, X moves it to where "
            .. "it starts." .. tip })
    row({ key = prefix .. "At", kind = "choice", label = "Anchor", values = L.POINTS,
        apply = function(value)
            L.reanchor(prefix)
            apply(value)
        end,
        text = "The point of the screen " .. name .. " is measured from. Changing it leaves " .. name
            .. " where it is. On a wider or narrower screen, it keeps its distance from this point." .. tip })
    row({ key = prefix .. "X", kind = "range", label = "Horizontal", range = L.range(prefix, 1, stepX), step = stepX,
        format = pixels, text = "Distance right of the anchor point, at 1080 lines. Left is negative." .. tip })
    row({ key = prefix .. "Y", kind = "range", label = "Vertical", range = L.range(prefix, 2, stepY), step = stepY,
        format = pixels, text = "Distance up from the anchor point, at 1080 lines. Down is negative." .. tip })
end

local function holdSeconds(value)
    return string.format("%.1f s", value)
end

local function fromTop(value)
    return value .. "% down"
end

local BANNER_GAME = {
    { value = "ffxiv", label = "XIV Forever", text = "Shows the XIV Forever banner." },
    { value = "game", label = "Default", text = "Shows the usual banner." },
    { value = "none", label = "Hidden", text = "No banner at all." },
}

local BANNER_PLAIN = {
    { value = "ffxiv", label = "On", text = "Shows the banner." },
    { value = "game", label = "Off", text = "No banner." },
}

local function bannersChanged()
    xiv.Banner.changed()
end

local function bannerShow(key)
    return function()
        xiv.Banner.preview(key)
    end
end

local function bannerText(key, text)
    return function()
        local note = xiv.Banner.note(key)
        if note then
            return text .. "\n\n" .. note
        end
        return text
    end
end

local function bannerFonts()
    local list = { { value = "", label = "XIV Forever",
        text = "Carved gold lettering with a dark halo." } }
    local lsm = xiv.sharedMedia()
    if lsm then
        for _, name in ipairs(lsm:List("font")) do
            list[#list + 1] = { value = name, label = name }
        end
    end
    return list
end

local LAYOUT_TIP = " Hold Back on this row to adjust it while watching the bar."

add({ key = "crossbar", tab = "crossbar", section = "General Settings", kind = "toggle", label = "Enable cross hotbar.",
    text = "Hold L2 or R2 to bring up your abilities. Turn off Controller Forever first, since both use the triggers.",
    apply = crossbarSwitch })
add({ key = "xhbAlways", tab = "crossbar", section = "General Settings", kind = "toggle",
    label = "Always display cross hotbar.", apply = viewChanged,
    text = "When off, the hotbar stays hidden until you press a trigger." })
add({ key = "xhbHelp", tab = "crossbar", section = "General Settings", kind = "toggle", label = "Display hotbar help.",
    apply = viewChanged,
    text = "Shows ability names above the bar you're holding." })
add({ key = "xhbDuty", tab = "crossbar", section = "General Settings", kind = "toggle", label = "Enable duty action input.",
    combat = true, apply = crossbarChanged,
    text = "While you hold a trigger, R3 uses the extra action some quests and fights give you." })
add({ key = "xhbEdit", tab = "crossbar", section = "General Settings", kind = "toggle", label = "Enable edit mode.",
    combat = true, apply = crossbarChanged,
    text = "Hold a trigger and press Back to edit the hotbar: pick a slot, then move, swap or clear it. Not available in combat or while the hotbar is locked." })
add({ key = "xhbPlaceEdit", tab = "crossbar", section = "General Settings", kind = "toggle", label = "Place from windows in edit mode.",
    combat = true, apply = crossbarChanged,
    text = "When a window offers to put something on a hotbar, edit mode opens with it ready to place. When off, the default editor opens, which only reaches sets 1 to 3." })
add({ key = "xhbGuide", tab = "crossbar", section = "General Settings", kind = "toggle", label = "Display control guide.",
    apply = viewChanged,
    text = "Shows button icons in the middle of the bar you're holding." })
add({ key = "xhbFadeIdle", tab = "crossbar", section = "Cross Hotbar Transparency", kind = "range", label = "Standard",
    min = 0, max = 100, step = 1, format = plain, apply = viewChanged,
    text = "How see-through the hotbar is when no trigger is held. 100 is invisible." })
add({ key = "xhbFadeActive", tab = "crossbar", section = "Cross Hotbar Transparency", kind = "range", label = "Active Set",
    min = 0, max = 100, step = 1, format = plain, apply = viewChanged,
    text = "How see-through the bar you're holding is. 100 is invisible." })
add({ key = "xhbFadeInactive", tab = "crossbar", section = "Cross Hotbar Transparency", kind = "range", label = "Inactive Set",
    min = 0, max = 100, step = 1, format = plain, apply = viewChanged,
    text = "How see-through the other bars are while you hold one. 100 is invisible." })
add({ key = "xhbSizeActive", tab = "crossbar", section = "Cross Hotbar Size", kind = "range", label = "Active Set",
    min = 100, max = 130, step = 1, format = percent, apply = viewChanged,
    text = "How much the bar you're holding grows." })
add({ key = "xhbSizeInactive", tab = "crossbar", section = "Cross Hotbar Size", kind = "range", label = "Inactive Set",
    min = 50, max = 100, step = 1, format = percent, apply = viewChanged,
    text = "How much the other bars shrink while you hold one." })
add({ key = "xhbActivation", tab = "crossbar", section = "Cross Hotbar Controls", kind = "choice", label = "Controls",
    text = "How L2 and R2 bring up their side of the cross hotbar.", combat = true, apply = crossbarChanged,
    values = {
        { value = "hold", label = "Hold", text = "The side stays up while you hold the trigger." },
        { value = "toggle", label = "Toggle", text = "Press to bring a side up, press again to put it away. Doesn't work with expanded hold or the W cross hotbar." },
        { value = "mixed", label = "Mixed", text = "Tap to keep a side up, or hold it like Hold. The W cross hotbar needs Hold." },
    } })
add({ key = "xhbDisplayType", tab = "crossbar", section = "Cross Hotbar Display Type", kind = "choice", label = "Display type",
    apply = viewChanged, text = "How the four diamonds are ordered.",
    values = {
        { value = 1, label = "D-pad + Action Buttons", text = "Each side shows its D-pad buttons, then its face buttons." },
        { value = 2, label = "D-pad + D-pad", text = "Both D-pad sets sit on the left and both face-button sets on the right." },
    } })
add({ key = "xhbShowTop", tab = "crossbar", section = "W Cross Hotbar Display Settings", kind = "toggle",
    label = "Always display WXHB.", apply = viewChanged,
    text = "Keeps both halves of the W cross hotbar on screen, even with its double tap turned off." })
add({ key = "xhbWXOnce", tab = "crossbar", section = "W Cross Hotbar Display Settings", kind = "toggle",
    label = "Return to XHB after WXHB input.", combat = true, apply = crossbarChanged,
    text = "After one action from the W cross hotbar, the bar goes back to the side of the trigger you're holding." })
add({ key = "xhbWXSeparate", tab = "crossbar", section = "W Cross Hotbar Display Settings", kind = "toggle",
    label = "Position WXHB separately from XHB.", apply = viewChanged,
    text = "Gives each half of the W cross hotbar its own place and size, set in HUD Layout > Hotbars." })
add({ key = "xhbTapTicks", tab = "crossbar", section = "W Cross Hotbar Display Settings", kind = "range",
    label = "WXHB input timer:", min = 2, max = 5, step = 1, format = seconds, combat = true, apply = crossbarChanged,
    text = "How quickly the second tap must follow the first." })
add({ key = "xhbSetChange", tab = "crossbar", section = "Hotbar Sets", kind = "toggle", label = "Change sets with R1.",
    combat = true, apply = crossbarChanged,
    text = "Hold R1 and press a button to pick a hotbar set. When off, R1 does its usual job." })
add({ key = "xhbForms", tab = "crossbar", section = "Hotbar Sets", kind = "toggle", label = "Sets follow forms.",
    combat = true, apply = crossbarChanged,
    text = "Forms and stances, such as druid forms and stealth, get their own sets (5 to 8)." })
add({ key = "xhbRankUp", tab = "crossbar", section = "Abilities", kind = "toggle", label = "Upgrade spell ranks.",
    text = "Slots switch to a spell's new rank when you learn it. Type /xiv ranks to upgrade every slot at once." })
add({ key = "xhbAutoPlace", tab = "crossbar", section = "Abilities", kind = "toggle", label = "Place new abilities.",
    text = "Puts newly learned abilities in the first free slot." })

add({ key = "xhbLR", tab = "custom", section = "Expanded Hold Controls (Cannot Use Toggle Type)", kind = "toggle",
    label = "Enable expanded controls with L2+R2.", combat = true, apply = crossbarChanged,
    text = "Hold one trigger, then the other, for a bar of 8 in the middle of the main row." })
add({ key = "xhbLRBar", tab = "custom", section = "Expanded Hold Controls (Cannot Use Toggle Type)", kind = "choice",
    label = "Display with: L2→R2", values = routes, picker = true, combat = true, apply = crossbarChanged,
    text = "The bar holding L2, then R2, brings up." })
add({ key = "xhbRLBar", tab = "custom", section = "Expanded Hold Controls (Cannot Use Toggle Type)", kind = "choice",
    label = "Display with: R2→L2", values = routes, picker = true, combat = true, apply = crossbarChanged,
    text = "The bar holding R2, then L2, brings up." })
add({ key = "xhbWX", tab = "custom", section = "W Cross Hotbar", kind = "toggle",
    label = "Enable WXHB with L2 and R2 double tap.", combat = true, apply = crossbarChanged,
    text = "Double tap L2 or R2 and hold the second press for that half of the W cross hotbar. It needs Hold controls." })
add({ key = "xhbWX8", tab = "custom", section = "W Cross Hotbar", kind = "choice", label = "Buttons",
    combat = true, apply = crossbarChanged, text = "Which buttons the W cross hotbar uses.",
    values = {
        { value = false, label = "Only action buttons", text = "Four slots on the face buttons. The D-pad keeps its usual job." },
        { value = true, label = "D-pad and action buttons", text = "Eight slots, like the main row." },
    } })
add({ key = "xhbWXL", tab = "custom", section = "W Cross Hotbar", kind = "choice",
    label = "Display with: Left/L2 double tap", values = routes, picker = true, combat = true, apply = crossbarChanged,
    text = "The bar a double tap on L2 brings up." })
add({ key = "xhbWXR", tab = "custom", section = "W Cross Hotbar", kind = "choice",
    label = "Display with: Right/R2 double tap", values = routes, picker = true, combat = true, apply = crossbarChanged,
    text = "The bar a double tap on R2 brings up." })
add({ key = "xhbAutoSwitch", tab = "custom", section = "Set Selection", kind = "toggle",
    label = "Enable auto hotbar switching when drawing/sheathing weapon.", combat = true, apply = crossbarChanged,
    text = "Combat counts as weapon drawn, and the rest of the time as sheathed. When combat starts or ends, switches to the first matching set below." })
add({ key = "xhbSheathedCustom", tab = "custom", section = "Set Selection", kind = "toggle",
    label = "Enable customization for when weapon is sheathed.", combat = true, apply = crossbarChanged,
    text = "Out of combat, tapping R1 only cycles through the hotbars ticked below." })
add({ key = "xhbSheathedSets", tab = "custom", section = "Set Selection", kind = "sets", label = "Sheathed hotbars",
    combat = true, apply = crossbarChanged,
    text = "Hotbars used out of combat. Pick one with left and right, then press A." })
add({ key = "xhbDrawnCustom", tab = "custom", section = "Set Selection", kind = "toggle",
    label = "Enable customization for when weapon is drawn.", combat = true, apply = crossbarChanged,
    text = "In combat, tapping R1 only cycles through the hotbars ticked below." })
add({ key = "xhbDrawnSets", tab = "custom", section = "Set Selection", kind = "sets", label = "Drawn hotbars",
    combat = true, apply = crossbarChanged,
    text = "Hotbars used in combat. Pick one with left and right, then press A." })

add({ key = "xhbCooldownText", tab = "display", section = "Hotbar Display Settings", kind = "toggle",
    label = "Display recast times.", apply = viewChanged,
    text = "Shows the time left on each cooldown." })
add({ key = "xhbRecastPos", tab = "display", section = "Hotbar Display Settings", kind = "choice",
    label = "Recast Timer Position", apply = viewChanged, text = "Where the recast seconds sit.",
    values = {
        { value = "corner", label = "Type 1: Bottom Left", text = "Small, in the bottom-left corner." },
        { value = "center", label = "Type 2: Centered", text = "Large, in the middle of the slot." },
    } })
add({ key = "xhbRecastStyle", tab = "display", section = "Hotbar Display Settings", kind = "choice",
    label = "Recast sweep", apply = viewChanged,
    text = "How a slot shows its recast. Masque skins keep their own look.",
    values = {
        { value = "ffxiv", label = "XIV Forever", text = "The icon darkens and lights back up clockwise, then flashes when ready." },
        { value = "game", label = "Default", text = "The usual dark sweep." },
    } })
add({ key = "xhbLock", tab = "display", section = "Hotbar Display Settings", kind = "toggle", label = "Lock hotbar.",
    apply = crossbarChanged,
    text = "Stops abilities from being dragged off or moved. A padlock shows while it's on." })

add({ key = "xhbProcStyle", tab = "display", section = "Hotbar Highlights", kind = "choice",
    label = "Proc highlight", apply = viewChanged,
    text = "How a slot shows an action that just got better: one that works only after a dodge, a parry or a kill, or on a target below 20% health, or one a proc made instant or free.",
    values = {
        { value = "ants", label = "XIV Forever", text = "Orange marching ants around the slot." },
        { value = "glow", label = "WoW glow", text = "XIV+: the game's gold proc glow." },
        { value = "off", label = "Off", text = "No highlight." },
    } })

add({ key = "xhbSuggest", tab = "display", section = "Hotbar Highlights", kind = "choice",
    label = "Suggestions from", apply = function()
        xiv.Suggestions.apply()
        xiv.Suggestions.hideHekili()
        viewChanged()
    end,
    text = "XIV+: in fights, lights the action a rotation helper suggests next with blue marching ants. It wins over a proc on the same slot.",
    values = {
        { value = "off", label = "Off", text = "No suggestions." },
        { value = "hekili", label = "Hekili", text = "Hekili Forever's Primary display. Needs Hekili Forever installed." },
    } })
add({ key = "hekiliHide", tab = "display", section = "Hotbar Highlights", kind = "toggle", label = "Hide Hekili.",
    apply = function()
        xiv.Suggestions.hideHekili()
    end,
    needs = function()
        if rawget(_G, "Hekili") == nil then
            return "Needs Hekili Forever."
        end
        if xiv.setting("xhbSuggest") ~= "hekili" then
            return "Only while suggestions come from Hekili."
        end
        return nil
    end,
    text = "While suggestions come from Hekili, its own icons, minimap button and pop-up messages hide, so its picks show only on your hotbar. Off gives Hekili its own settings back." })
add({ key = "xhbDispel", tab = "display", section = "Hotbar Highlights", kind = "toggle", label = "Smart dispels.",
    combat = true, apply = crossbarChanged,
    text = "XIV+: a dispel lights blue while you, your party or your target has something it removes, and greys out while nobody does. A press goes to your target first, then your soft target, then you, then your party. Purge and Dispel Magic also light for a buff on an enemy you target." })
add({ key = "xhbFlashBlue", tab = "display", section = "Hotbar Highlights", kind = "toggle", label = "Flash blue highlights.",
    apply = viewChanged,
    text = "Flashes a slot once when it lights blue, the way a proc does." })
add({ key = "xhbRefusedFlash", tab = "display", section = "Hotbar Highlights", kind = "toggle", label = "Red flash on refused presses.",
    text = "XIV+: a press the game refuses, such as not enough energy, out of range or not ready yet, flashes red instead of white." })

local function crossbarText()
    xiv.CrossbarView.styleText()
end

local function fontChoices()
    return xiv.Appearance.fonts()
end

local XHB_TEXT = "Hotbar Text"
add({ key = "xhbRecastFont", tab = "display", section = XHB_TEXT, kind = "choice", label = "Recast time font",
    values = fontChoices, picker = true, apply = crossbarText, sample = recastSample,
    text = "XIV+: the font for the seconds left on a recast. XIV keeps the bar's own Eurostile." })
add({ key = "xhbRecastSize", tab = "display", section = XHB_TEXT, kind = "range", label = "Recast time size",
    min = 50, max = 200, step = 5, format = percent, apply = crossbarText, sample = recastSample,
    text = "XIV+: how big the recast seconds are. 100% is XIV's size, in the corner or in the middle." })
add({ key = "xhbCountFont", tab = "display", section = XHB_TEXT, kind = "choice", label = "Stack count font",
    values = fontChoices, picker = true, apply = crossbarText,
    text = "XIV+: the font for charges and item counts in a slot's corner. XIV keeps the bar's own Eurostile." })
add({ key = "xhbCountSize", tab = "display", section = XHB_TEXT, kind = "range", label = "Stack count size",
    min = 50, max = 200, step = 5, format = percent, apply = crossbarText,
    text = "XIV+: how big charges and item counts are. 100% is XIV's size." })
add({ key = "xhbLabelFont", tab = "display", section = XHB_TEXT, kind = "choice", label = "Label font",
    values = fontChoices, picker = true, apply = crossbarText,
    text = "XIV+: the font for the trigger labels over each side, SET and its number, and the set button's box. XIV keeps the bar's own Miedinger." })
add({ key = "xhbLabelSize", tab = "display", section = XHB_TEXT, kind = "range", label = "Label size",
    min = 50, max = 200, step = 5, format = percent, apply = crossbarText,
    text = "XIV+: how big those labels are. 100% is XIV's size." })

placeRows(add, { tab = "hudHotbars", section = "Cross Hotbar", previewBar = true, apply = viewChanged, tip = LAYOUT_TIP },
    "xhb", "the cross hotbar", 5, 5)
add({ key = "xhbScale", tab = "hudHotbars", section = "Cross Hotbar", kind = "range", label = "Element Size", min = 60,
    max = 200, step = 5, format = percent, previewBar = true, apply = viewChanged,
    text = "The cross hotbar's size." .. LAYOUT_TIP })
add({ key = "xhbAlpha", tab = "hudHotbars", section = "Cross Hotbar", kind = "range", label = "Transparency", min = 0,
    max = 100, step = 1, format = plain, previewBar = true, apply = viewChanged,
    text = "How see-through the whole cross hotbar is. 100 is invisible." .. LAYOUT_TIP })
for _, half in ipairs({ { "L", "Left W Cross Hotbar", "left" }, { "R", "Right W Cross Hotbar", "right" } }) do
    local key, section, name = "xhbWX" .. half[1], half[2], half[3]
    local note = " Used when Position WXHB separately from XHB. is on."
    placeRows(add, { tab = "hudHotbars", section = section, previewBar = true, apply = viewChanged, tip = note .. LAYOUT_TIP },
        key, "the " .. name .. " half", 5, 5)
    add({ key = key .. "Scale", tab = "hudHotbars", section = section, kind = "range", label = "Element Size", min = 60,
        max = 200, step = 5, format = percent, previewBar = true, apply = viewChanged,
        text = "The " .. name .. " half's size." .. note .. LAYOUT_TIP })
    add({ key = key .. "Alpha", tab = "hudHotbars", section = section, kind = "range", label = "Transparency", min = 0,
        max = 100, step = 1, format = plain, previewBar = true, apply = viewChanged,
        text = "How see-through the " .. name .. " half is. 100 is invisible." .. note .. LAYOUT_TIP })
end
add({ key = "xhbButton", tab = "hudHotbars", section = "Fine-Tuning", kind = "range", label = "Button size", min = 28, max = 80,
    step = 2, format = pixels, previewBar = true, apply = viewChanged,
    text = "The size of each button." .. LAYOUT_TIP })
add({ key = "xhbButtonGap", tab = "hudHotbars", section = "Fine-Tuning", kind = "range", label = "Between buttons", min = 0,
    max = 30, step = 1, format = pixels, previewBar = true, apply = viewChanged,
    text = "The gap between the buttons in each diamond." .. LAYOUT_TIP })
add({ key = "xhbDiamondGap", tab = "hudHotbars", section = "Fine-Tuning", kind = "range", label = "Between diamonds", min = 0,
    max = 200, step = 2, format = pixels, previewBar = true, apply = viewChanged,
    text = "The gap between the D-pad and face-button diamonds on each side." .. LAYOUT_TIP })
add({ key = "xhbSideGap", tab = "hudHotbars", section = "Fine-Tuning", kind = "range", label = "Between sides", min = 10,
    max = 400, step = 2, format = pixels, previewBar = true, apply = viewChanged,
    text = "The gap between the left and right sides." .. LAYOUT_TIP })
add({ key = "xhbTopSpread", tab = "hudHotbars", section = "Fine-Tuning", kind = "range", label = "WXHB spread", min = -200,
    max = 400, step = 2, format = pixels, previewBar = true, apply = viewChanged,
    text = "How far out the W cross hotbar's halves sit from the sides below them." .. LAYOUT_TIP })
add({ key = "xhbTopRise", tab = "hudHotbars", section = "Fine-Tuning", kind = "range", label = "WXHB height", min = -60,
    max = 200, step = 1, format = pixels, previewBar = true, apply = viewChanged,
    text = "The gap between the W cross hotbar and the main row." .. LAYOUT_TIP })

local function gamePreset(value)
    if xiv.GameSettings then
        xiv.GameSettings.usePreset(value)
    end
end

local function gameMovement(value)
    if xiv.GameSettings then
        xiv.GameSettings.useMovement(value)
    end
end

local function gameRole()
    if xiv.GameSettings then
        xiv.GameSettings.refreshAuto()
    end
end

local function needsAuto()
    if xiv.setting("gameMovement") ~= "auto" then
        return "Off while Movement type isn't Auto."
    end
    return nil
end

local function gameMember(key)
    return function()
        if xiv.GameSettings then
            xiv.GameSettings.changed(key)
        end
    end
end

local function degrees(value)
    return value .. "°"
end

local function hundredths(value)
    return string.format("%.2f", value / 100)
end

local function delay(value)
    return string.format("%.2f s", value / 100)
end

local GAME_TIP = " Changing it turns the preset to Custom."

add({ key = "gamePreset", tab = "controls", section = "Preset", kind = "choice", label = "Controls, camera and targeting",
    apply = gamePreset,
    text = "Sets up movement, the camera and targeting in one go. You can still adjust each setting afterwards.",
    values = {
        { value = "off", label = "Off", text = "Leaves movement, camera and targeting as they are." },
        { value = "legacy", label = "XIV Forever", text = "Run where you point the stick; in a fight tanks backpedal, and healers and ranged face forward. The camera stays where you put it, and targeting stays on enemies fighting you." },
        { value = "wow", label = "Game Default", text = "The game's usual gamepad movement, camera and targeting." },
        { value = "custom", label = "Custom", text = "Your own choices below." },
    } })
add({ key = "gameMovement", tab = "controls", section = "Movement Settings", kind = "choice", label = "Movement type",
    apply = gameMovement, text = "How the left stick moves you. It sets the three settings below." .. GAME_TIP,
    values = {
        { value = "tank", label = "Tank", text = "Run where you point. In combat, face forward and backpedal when you pull back." },
        { value = "legacy", label = "360° Movement", text = "Run where you point the stick." },
        { value = "facing", label = "360° Face Forward", text = "Run where you point. Touch the right stick and you turn to face where the camera points." },
        { value = "auto", label = "Auto", text = "360° Movement out of combat. In combat, Tank for tanks, Face Forward for healers and ranged, 360° for melee." },
        { value = "custom", label = "Custom", text = "Set the strafe angles and turning below yourself." },
    } })
add({ key = "gameMovementRole", needs = needsAuto, tab = "controls", section = "Movement Settings", kind = "toggle",
    label = "Use your group role in dungeons.", apply = gameRole,
    text = "In dungeons and raids, Auto goes by the role you joined as." })
add({ key = "gameMoveAngle", tab = "controls", section = "Movement Settings", kind = "range", label = "Strafe angle",
    min = 0, max = 180, step = 5, format = degrees, apply = gameMember("gameMoveAngle"),
    text = "Below this stick angle you strafe. Past it, you turn to face the stick." .. GAME_TIP })
add({ key = "gameMoveAngleCombat", tab = "controls", section = "Movement Settings", kind = "range", label = "Strafe angle in combat",
    min = 0, max = 180, step = 5, format = degrees, apply = gameMember("gameMoveAngleCombat"),
    text = "The same, in combat." .. GAME_TIP })
add({ key = "gameTurnWithCamera", tab = "controls", section = "Movement Settings", kind = "choice", label = "Turn with the camera",
    apply = gameMember("gameTurnWithCamera"), text = "When turning the camera also turns your character." .. GAME_TIP,
    values = {
        { value = 0, label = "When moving" },
        { value = 1, label = "When moving or fighting" },
        { value = 3, label = "Moving, fighting or casting", text = "Out of a fight, casting doesn't turn you." },
        { value = 2, label = "Always" },
    } })
add({ key = "gameFaceMount", tab = "controls", section = "Movement Settings", kind = "toggle",
    label = "Face where you go when mounted, swimming or flying.", apply = gameMember("gameFaceMount"),
    text = "Always run toward the stick on a mount, in water and in the air. Applies out of combat." .. GAME_TIP })
add({ key = "gameRunThreshold", tab = "controls", section = "Movement Settings", kind = "range", label = "Run threshold",
    min = 10, max = 90, step = 5, format = percent, apply = gameMember("gameRunThreshold"),
    text = "How far you tilt the stick before you run instead of walk." .. GAME_TIP })

add({ key = "gameYawSpeed", tab = "controls", section = "3rd Person Camera", kind = "range", label = "Camera Speed (Stick)",
    min = 50, max = 500, step = 10, format = hundredths, apply = gameMember("gameYawSpeed"),
    text = "How fast the right stick turns the camera left and right." .. GAME_TIP })
add({ key = "gamePitchSpeed", tab = "controls", section = "3rd Person Camera", kind = "range", label = "Vertical camera speed",
    min = 50, max = 500, step = 10, format = hundredths, apply = gameMember("gamePitchSpeed"),
    text = "How fast the right stick tilts the camera up and down." .. GAME_TIP })
add({ key = "gameInvertY", tab = "controls", section = "3rd Person Camera", kind = "toggle", label = "Reverse Y-axis.",
    apply = gameMember("gameInvertY"), text = "Pushing the right stick up tilts the camera down." .. GAME_TIP })
add({ key = "gameInvertX", tab = "controls", section = "3rd Person Camera", kind = "toggle", label = "Reverse X-axis.",
    apply = gameMember("gameInvertX"), text = "Pushing the right stick left turns the camera right." .. GAME_TIP })
add({ key = "gameMaxZoom", tab = "controls", section = "3rd Person Camera", kind = "range", label = "Maximum zoom",
    min = 100, max = 260, step = 10, format = hundredths, apply = gameMember("gameMaxZoom"),
    text = "How far out the camera can zoom." .. GAME_TIP })
add({ key = "gamePivotOff", tab = "controls", section = "Camera Pivot", kind = "toggle", label = "Disable camera pivot.",
    apply = gameMember("gamePivotOff"),
    text = "The camera stays where you put it instead of swinging behind you as you run." .. GAME_TIP })
add({ key = "gamePivotDelay", tab = "controls", section = "Camera Pivot", kind = "range", label = "Pivot return delay",
    min = 0, max = 200, step = 5, format = delay, apply = gameMember("gamePivotDelay"),
    text = "How long the camera waits after you move it before swinging back behind you." .. GAME_TIP })
add({ key = "gamePivotSpeed", tab = "controls", section = "Camera Pivot", kind = "range", label = "Pivot speed",
    min = 25, max = 300, step = 5, format = hundredths, apply = gameMember("gamePivotSpeed"),
    text = "How fast the camera swings behind you." .. GAME_TIP })
add({ key = "gameCameraAdjust", tab = "controls", section = "Standard Type Camera Auto-adjustment", kind = "choice",
    label = "Auto-adjustment", apply = gameMember("gameCameraAdjust"),
    text = "When the camera turns to follow you while camera pivot is disabled." .. GAME_TIP,
    values = {
        { value = "moving", label = "Only When Moving" },
        { value = "always", label = "Always" },
        { value = "never", label = "Never" },
    } })
add({ key = "gameCameraY", tab = "controls", section = "Standard Type Camera Auto-adjustment", kind = "toggle",
    label = "Enable Y-axis auto-adjustment.", apply = gameMember("gameCameraY"),
    text = "With Only When Moving, the camera also levels its height as you move." .. GAME_TIP })

add({ key = "gameFullAuto", tab = "targeting", section = "Auto-target Settings", kind = "toggle", label = "Enable full auto-target.",
    apply = gameMember("gameFullAuto"), text = "An enemy that attacks you while you have no target becomes your target." .. GAME_TIP })
add({ key = "gameAutoTarget", tab = "targeting", section = "Auto-target Settings", kind = "toggle",
    label = "Auto-target according to priority.", apply = gameMember("gameAutoTarget"),
    text = "Using an action with no target picks one for you." .. GAME_TIP })
add({ key = "gameAutoPriority", tab = "targeting", section = "Auto-target Settings", kind = "choice", label = "Auto-target Priority",
    apply = gameMember("gameAutoPriority"), text = "Which enemy gets picked for you." .. GAME_TIP,
    values = {
        { value = 1, label = "Line of Sight", text = "The enemy in front of you." },
        { value = 2, label = "Closest Range", text = "Any enemy around you, nearest first." },
    } })
add({ key = "gameTargetType", tab = "targeting", section = "Target Type: Target Closest Enemies", kind = "choice", label = "Target type",
    apply = gameMember("gameTargetType"), text = "The order next-enemy targeting steps through." .. GAME_TIP,
    values = {
        { value = 1, label = "Type 1: Ignore Depth", text = "Enemies anywhere on screen, whatever their distance." },
        { value = 0, label = "Type 2: Cone", text = "Enemies in a cone in front of you, nearest first." },
    } })
add({ key = "gameCombatLock", tab = "targeting", section = "Target Type: Target Closest Enemies", kind = "choice",
    label = "Stay on enemies in the fight", apply = gameMember("gameCombatLock"),
    text = "While fighting, skip enemies that aren't part of the fight." .. GAME_TIP,
    values = {
        { value = 0, label = "Off" },
        { value = 1, label = "Enemies in combat" },
        { value = 2, label = "Enemies fighting you" },
    } })
add({ key = "targetSmart", tab = "targeting", section = "Target Type: Target Closest Enemies", kind = "toggle",
    label = "Target what you point at first.", combat = true, apply = smartChanged,
    text = "With no enemy targeted, cycling takes the enemy under the cursor or your soft target first. With one targeted, it always moves on to the next." })
add({ key = "xhbTargetCycle", needs = needsCrossbar, tab = "targeting", section = "Target Type: Target Closest Enemies",
    kind = "toggle", label = "Cycle enemies with L2/R2 + R1.", combat = true, apply = crossbarChanged,
    text = "While you hold a cross hotbar trigger, R1 targets the next enemy and L1 the previous one." })
add({ key = "gameSoftEnemy", tab = "targeting", section = "Soft Targeting", kind = "choice", label = "Enemy soft target",
    apply = gameMember("gameSoftEnemy"), text = "When the enemy you face is picked out for you, shown by the soft target ring." .. GAME_TIP,
    values = {
        { value = 0, label = "Off" },
        { value = 1, label = "With a gamepad" },
        { value = 2, label = "With keyboard and mouse" },
        { value = 3, label = "Always" },
    } })
add({ key = "gameSoftFriend", tab = "targeting", section = "Soft Targeting", kind = "choice", label = "Friendly soft target",
    apply = gameMember("gameSoftFriend"), text = "When the friend you face is picked out for you." .. GAME_TIP,
    values = {
        { value = 0, label = "Off" },
        { value = 1, label = "With a gamepad" },
        { value = 2, label = "With keyboard and mouse" },
        { value = 3, label = "Always" },
        { value = 4, label = "Out of fights", text = "XIV+: picks out the friend you face while you're out of a fight, with a gamepad, and never in one, so your spells keep to your real target." },
    } })
add({ key = "gameSoftForce", tab = "targeting", section = "Soft Targeting", kind = "choice", label = "Make it your target",
    apply = gameMember("gameSoftForce"), text = "Whether your soft target becomes your actual target." .. GAME_TIP,
    values = {
        { value = 0, label = "Off" },
        { value = 1, label = "Enemies" },
        { value = 2, label = "Friends" },
    } })
add({ key = "xhbAutoAttack", needs = needsCrossbar, tab = "targeting", section = "Actions", kind = "toggle",
    label = "Auto-attack with harmful actions.", combat = true, apply = crossbarChanged,
    text = "Harmful actions from the cross hotbar start your auto-attack too. Crowd control and actions used from stealth don't." })
add({ key = "xhbAttackHold", needs = needsCrossbar, tab = "targeting", section = "Actions", kind = "toggle",
    label = "Attack never turns off.", combat = true, apply = crossbarChanged,
    text = "Pressing Attack or Shoot again from the cross hotbar, or Interact on the enemy you have targeted, never stops your auto-attack." })
add({ key = "gameKeepAttack", tab = "targeting", section = "Actions", kind = "toggle",
    label = "Keep auto-attacking when you change targets.", apply = gameMember("gameKeepAttack"),
    text = "Auto-attack follows your new target." .. GAME_TIP })
add({ key = "gameSelfCast", tab = "targeting", section = "Actions", kind = "toggle",
    label = "Use helpful actions on yourself with no friend targeted.", apply = gameMember("gameSelfCast"),
    text = "A heal cast with an enemy or nothing targeted lands on you." .. GAME_TIP })
add({ key = "gameGroundCursor", tab = "targeting", section = "Actions", kind = "choice", label = "Ground target aiming",
    apply = gameMember("gameGroundCursor"), text = "How you aim spells cast on the ground." .. GAME_TIP,
    values = {
        { value = 0, label = "Off" },
        { value = 1, label = "Gamepad cursor" },
        { value = 2, label = "Cursor starts on target" },
    } })

local function navChanged()
    if xiv.PartyNav then
        xiv.PartyNav.refresh()
    end
end

local needsNav = offUnless("nav", "D-pad targeting")

add({ key = "nav", tab = "targeting", section = "D-pad Targeting", kind = "toggle", label = "Enable D-pad targeting.",
    apply = navChanged,
    text = "With no trigger held, the D-pad picks party members and enemies. When off, the D-pad keeps its usual actions." })
add({ key = "navDpad", needs = needsNav, tab = "targeting", section = "D-pad Targeting", kind = "choice", label = "D-pad mode",
    apply = navChanged, text = "What the D-pad does with no trigger held.",
    values = {
        { value = "target", label = "Targeting", text = "Up and down cycle through your party, left and right through enemies." },
        { value = "healer", label = "Healer", text = "Each direction moves to the next party or raid frame that way. Flick the right stick to cycle enemies." },
        { value = "spec", label = "Per spec", text = "Healer when most of your talent points are in healing. Targeting otherwise." },
    } })
add({ key = "navPets", needs = needsNav, tab = "targeting", section = "D-pad Targeting", kind = "toggle", label = "Include pets.",
    apply = navChanged,
    text = "Pets come after party members as you cycle, and the Healer D-pad stops on them." })
add({ key = "navRaid", needs = needsNav, tab = "targeting", section = "D-pad Targeting", kind = "toggle",
    label = "Cycle through the raid with L1 and left or right.", apply = navChanged,
    text = "In a raid, hold L1 and press left or right to cycle through the other groups." })
add({ key = "navTargetSelect", needs = needsNav, tab = "targeting", section = "Target Circle Settings", kind = "toggle",
    label = "Switch target circle to target select.", apply = navChanged,
    text = "When on, the D-pad changes your target. When off, it marks a party member with a target circle, so your next helpful action goes to them and you keep your enemy targeted." })
add({ key = "navKeep", needs = needsNav, tab = "targeting", section = "Target Circle Settings", kind = "toggle",
    label = "Keep the target circle after an action.", apply = navChanged,
    text = "The target circle stays on after each helpful action, until you pick someone else or press Cancel." })

local function dutyChanged()
    xiv.DutyList.changed()
end

local needsDutyList = offWhileDefault("dutyList", "Duty List")

add({ key = "mainMenu", tab = "gamepad", section = "Main Menu", kind = "choice", label = "Main menu",
    apply = menuKeyChanged,
    text = "Choose what Open Main Menu opens. It's Start until you change it under Keybind.",
    values = {
        { value = "ffxiv", label = "XIV Forever", text = "Opens this main menu. In combat, it opens the default menu." },
        { value = "game", label = "Default", text = "Start opens the default menu. Open this one from the Esc menu or with /xiv." },
    } })

local function controlsChanged()
    xiv.Pad.apply()
end

local needsSetChange = needsAll(needsCrossbar, offUnless("xhbSetChange", "Change sets with R1"))

local KEYBIND_OFF = {
    xhbLeft = needsCrossbar,
    xhbRight = needsCrossbar,
    setPick = needsSetChange,
    setNext = needsCrossbar,
    setPrev = needsCrossbar,
    dutyAction = needsAll(needsCrossbar, offUnless("xhbDuty", "duty action input")),
    editHotbar = needsAll(needsCrossbar, offUnless("xhbEdit", "edit mode")),
    navUp = needsNav,
    navDown = needsNav,
    navLeft = needsNav,
    navRight = needsNav,
    navMod = needsAll(needsNav, offUnless("navRaid", "raid cycling")),
    navConfirm = needsNav,
    navCancel = needsNav,
    navNext = needsNav,
    navPrev = needsNav,
    hudSelect = needsAll(needsDutyList, offUnless("dutyNav", "Controller cursor")),
    mainMenu = offWhileDefault("mainMenu", "Main menu"),
}

local function controlsPreset()
    xiv.Controls.switch()
    controlsChanged()
end

add({ key = "controls", tab = "bind_movement", kind = "choice", label = "Preset",
    combat = true, apply = controlsPreset,
    text = "Sets every row on these tabs. Each preset keeps the rows you change while it's chosen, so switching back brings your changes back.",
    values = {
        { value = "xivforever", label = "XIV Forever", text = "The cross hotbar on L2 and R2, sets and enemy targeting on R1, shortcuts on L1 + R1, and the face buttons, L1 and the D-pad's game uses left to the game." },
        { value = "xiv", label = "XIV", text = "Every button where XIV puts it. A selects a target and then acts on it, B cancels, X opens the map and Y jumps. L1 starts auto-run while you move and holds the shortcuts: L1 + R1 draws your weapon or dismounts, L1 + right stick zooms, L1 + D-pad up and down step through the enemies fighting you, L1 + a face button picks what D-pad left and right cycle, L1 + Back hides the interface and L1 + Start takes a screenshot. L3 draws your weapon and R3 changes the camera." },
        { value = "wow", label = "WoW", text = "The game's own controller layout beside the cross hotbar on L2 and R2. L1 and R1 hold the game's friendly and enemy targeting, L1 + R1 holds its shortcuts, with D-pad left and right changing sets, and the face buttons and D-pad do what the game gives them. L3 starts auto-run, R3 pings, Back puts the cursor on the Duty List and Start opens the game's radial menu." },
    } })

add({ id = "controlsReset", tab = "bind_movement", kind = "action", label = "Reset to Preset", button = "Reset",
    ask = "Put every row on these tabs back where the chosen preset has it? Your changes to the other presets stay.",
    run = function()
        xiv.Controls.reset()
        controlsChanged()
    end,
    text = "Puts every row on these tabs back where the chosen preset has it. Your changes to the other presets stay." })

local KEYBIND_TIP = " To set it, press A, hold any of L1, R1, L2, R2, Back and Start, then press and let go of a button. A key works too."

for _, action in ipairs(xiv.Actions.LIST) do
    add({ key = xiv.Controls.PREFIX .. action.key, chord = action.key, tab = "bind_" .. action.tab, kind = "chord",
        label = action.label, needs = KEYBIND_OFF[action.key], combat = true, apply = controlsChanged,
        text = action.help .. KEYBIND_TIP })
end

local function guideChanged()
    xiv.ControlGuide.changed()
end

local function guideShow()
    xiv.ControlGuide.changed()
    xiv.ControlGuide.preview()
end

local function needsGuide()
    if xiv.setting("guide") ~= "ffxiv" then
        return "Off unless Control guide is set to XIV Forever."
    end
    return nil
end

local GUIDE_TIP = " Shows the guide for a few seconds as you change it."

add({ key = "guide", tab = "gamepad", section = "Control Guide", kind = "choice", label = "Control guide",
    apply = guideChanged,
    text = "XIV+: what your buttons do right now, top left, in place of the game's controller legend. It changes while you hold L1, R1 or both, lists the Duty List cursor's buttons while it's on the list, and hides while you hold L2 or R2, in menus and with a keyboard and mouse.",
    values = {
        { value = "ffxiv", label = "XIV Forever", text = "Shows the XIV Forever control guide." },
        { value = "game", label = "Default", text = "Shows the game's controller legend, when it's on in the game's settings." },
        { value = "none", label = "Hidden", text = "No guide at all." },
    } })
add({ key = "guideBacking", needs = needsGuide, tab = "gamepad", section = "Control Guide", kind = "choice",
    label = "Background", apply = guideShow,
    text = "What sits behind the guide's text." .. GUIDE_TIP,
    values = {
        { value = "bare", label = "None", text = "Cream text with the HUD's glow and nothing behind it." },
        { value = "blue", label = "Blue", text = "A soft blue glow behind each line that runs into the next, in the blue of the cross hotbar's help, with white text." },
        { value = "pills", label = "Pills", text = "A blue pill behind each label, as the cross hotbar's help draws them." },
        { value = "duty", label = "Duty List", text = "A fainter blue glow behind each line with the Duty List's pale blue text." },
    } })

local function hintsChanged()
    xiv.MenuView.setStyle(xiv.Pad.style())
    xiv.Keybinds.hints()
    viewChanged()
    xiv.ControlGuide.changed()
end

add({ key = "buttonHints", tab = "gamepad", section = "Button Hints", kind = "choice", label = "Button icons",
    apply = hintsChanged,
    text = "How XIV Forever draws buttons: on the cross hotbar, in the control guide and menus, and over what you can use in front of you, where it shows the button that uses it.",
    values = {
        { value = "auto", label = "Auto", text = "Matches your controller: letters on Xbox-style pads, shapes on PlayStation pads." },
        { value = "native", label = "Auto (Native)", text = "As Auto, but the game draws its own icon over what you can use. It shows the game's interact button, even when Select Target is on another button." },
        { value = "letters", label = "Letters", text = "A, B, X and Y on every pad." },
        { value = "shapes", label = "Shapes", text = "Cross, circle, square and triangle on every pad." },
    } })

local function needsMenuGuard()
    if not xiv.Addons.menuGuard() then
        return "Needs the XIV Forever Menus addon."
    end
    return nil
end

add({ key = "sellGreys", tab = "other", section = "Merchants", kind = "toggle", label = "Sell grey items to merchants.",
    text = "XIV+: talking to a merchant sells the grey items in your bags, and chat says what they brought. A bag set to ignore Sell Junk keeps its items, and so does anything Polestar says a quest still needs." })
add({ key = "autoRepair", tab = "other", section = "Merchants", kind = "toggle", label = "Repair gear at merchants.",
    text = "XIV+: talking to a merchant who repairs fixes all your gear with your own money, after the grey items are sold. Chat shows the cost." })
add({ key = "eventLog", tab = "other", section = "Troubleshooting", kind = "toggle", label = "Keep an event log.",
    text = "Records button presses and other events so problems can be tracked down. Type /xiv mark the moment something goes wrong." })

local function worldNamesLogin()
    local note = xiv.WorldNames.loginNote()
    return note, note ~= nil
end

local function appearanceChanged()
    xiv.Appearance.refresh()
    xiv.TargetBar.preview("target")
    xiv.StatusInfo.preview()
    xiv.PartyList.preview()
end

add({ key = "textFont", tab = "appearance", section = "Appearance", kind = "choice", label = "Text font",
    apply = appearanceChanged, login = worldNamesLogin, values = function() return xiv.Appearance.fonts() end,
    text = "The font for names, labels and other words on the target and focus bars, party list, nameplates, cast bar, damage numbers and loot pop-ups. Zone titles and banners keep their own lettering. XIV keeps each element's own font. Fonts other addons share through LibSharedMedia are listed too." })
add({ key = "numberFont", tab = "appearance", section = "Appearance", kind = "choice", label = "Number font",
    apply = appearanceChanged, values = function() return xiv.Appearance.fonts() end,
    text = "The font for levels, HP and MP, percentages, cast and status timers, stack counts, damage numbers and EXP. XIV keeps each element's own font." })
add({ key = "textScale", tab = "appearance", section = "Appearance", kind = "range", label = "Text size",
    min = 70, max = 160, step = 5, format = percent, apply = appearanceChanged,
    text = "Scales the text on the same elements, and the level and letter marks on nameplates with it. Each line keeps its baseline, so labels stay on their bars and grow upward. Status timers and stack counts keep their room between icons, so they take their sizes from Status icons instead. Zone titles and banners keep their size." })
add({ key = "textEdge", tab = "appearance", section = "Appearance", kind = "choice", label = "Text outline",
    apply = appearanceChanged, text = "The edge around XIV Forever's text.",
    values = {
        { value = "xiv", label = "XIV", text = "Each element keeps its own edge: a soft colored glow on names and numbers, as in the original." },
        { value = "outline", label = "Thin", text = "A thin black outline." },
        { value = "thick", label = "Thick", text = "A thick black outline." },
        { value = "none", label = "None", text = "No outline or glow." },
    } })
add({ key = "colorSoftness", tab = "appearance", section = "Appearance", kind = "range", label = "Color softness",
    min = 0, max = 80, step = 5, format = percent, apply = appearanceChanged,
    text = "Mixes XIV+ colors toward grey, so class and dispel colors sit quieter. 0% is full color. It applies to the XIV+ edges on your status effects." })
add({ key = "colorBrightness", tab = "appearance", section = "Appearance", kind = "range", label = "Color brightness",
    min = 40, max = 100, step = 5, format = percent, apply = appearanceChanged,
    text = "How bright XIV+ colors are. 100% is full brightness." })
add({ key = "money", tab = "appearance", section = "Appearance", kind = "choice", label = "Money",
    text = "How amounts of money read in quest windows, conversations, loot pop-ups and merchant lines in chat.",
    values = {
        { value = "coins", label = "Gold, silver, copper", text = "The game's own: 1g 23s 45c." },
        { value = "gil", label = "Gil", text = "XIV's gil, one for each copper: 12,345 gil." },
    } })

schema.SIZES = { "xhbScale", "xhbWXLScale", "xhbWXRScale", "paramScale", "expScale", "restedSize", "castBarScale",
    "jobGaugeScale", "statusScale", "statusDebuffsScale", "statusOtherScale", "targetScale", "focusScale", "partyScale",
    "dutyScale", "progressScale", "talkScale", "guideScale", "bannerSize", "bannerZoneSize", "countdownSize",
    "obtainedSize" }
schema.SIZED = {}
schema.PLACES = {}
schema.PLACED = {}
for _, key in ipairs(schema.SIZES) do
    schema.SIZED[key] = true
    local prefix = string.match(key, "^(.-)Scale$") or string.match(key, "^(.-)Size$")
    schema.PLACES[key] = {}
    for _, place in ipairs({ prefix .. "X", prefix .. "Y" }) do
        if xiv.DEFAULTS[place] ~= nil then
            table.insert(schema.PLACES[key], place)
            schema.PLACED[place] = key
        end
    end
end

function schema.default(entry)
    local sized = schema.PLACED[entry.key]
    if sized then
        return entry.default * schema.default(schema.byKey[sized]) / 100
    end
    if not schema.SIZED[entry.key] or entry.key == "restedSize" and xiv.setting("expBar") == "ffxiv" then
        return entry.default
    end
    return xiv.setting("uiSize")
end

function schema.resize(key, value)
    local entry = schema.byKey[key]
    local was = xiv.setting(key)
    for _, place in ipairs(schema.PLACES[key]) do
        local spot = schema.byKey[place]
        local at = xiv.setting(place)
        local moved = schema.clamp(spot, at * value / was)
        if at == spot.default or at == spot.default * was / 100 then
            moved = spot.default * value / 100
        end
        if entry.readOnShow then
            xiv.store(place, moved)
        else
            schema.put(spot, moved)
        end
    end
    if entry.readOnShow then
        xiv.store(key, value)
    else
        schema.put(entry, value)
    end
end

add({ key = "uiSize", tab = "appearance", section = "Default UI Size", kind = "range", label = "Default Size",
    min = 60, max = 140, step = 5, format = percent,
    text = "The size Default puts each element on HUD Layout and the dialogue window back to. Sizes you've changed stay until you choose Apply All. Nameplates, damage numbers and text size keep their own." })
add({ id = "uiSizeAll", tab = "appearance", section = "Default UI Size", kind = "action",
    label = "Apply Change to All UI Components", button = "Apply All",
    ask = "Set every element to the Default Size? Sizes you've changed are replaced, and each element moves to keep its gaps.",
    settles = { "uiSize" },
    run = function()
        for _, key in ipairs(schema.SIZES) do
            local entry = schema.byKey[key]
            schema.resize(key, schema.clamp(entry, schema.default(entry)))
        end
    end,
    text = "Sets every element on HUD Layout and the dialogue window to the Default Size, including the ones you've resized, and moves each one away from or toward its anchor by the same share, so elements keep their gaps instead of growing into each other. The rested moon on the EXP bar keeps the bar's size." })

local function classIconsChanged()
    xiv.PartyList.changed()
    xiv.PartyList.preview()
    xiv.Nameplates.changed()
end

local function needsModels()
    if xiv.setting("partyPortrait") ~= "model" then
        return "Off until Party list is set to 3D portrait."
    end
    return nil
end

local function needsCustomIcons()
    if xiv.setting("classIcons") ~= "custom" then
        return "Off until Class icons is set to Custom."
    end
    return nil
end

add({ key = "classIcons", tab = "appearance", section = "Class icons", kind = "choice", label = "Class icons",
    apply = classIconsChanged,
    text = "The icons left of names on the party list and on players' nameplates. Party list and Nameplates below can show portraits instead. Display class icons under Party List and Class icon under Nameplate Settings turn them off.",
    values = {
        { value = "xiv", label = "XIV", text = "Each class takes the XIV job closest to it: Warrior, Paladin, Archer, Rogue, White Mage, Sage, Black Mage, Summoner and Conjurer." },
        { value = "wow", label = "WoW", text = "The game's own class icons." },
        { value = "framed", label = "WoW framed", text = "The game's own class icons inside the XIV bronze frame." },
        { value = "custom", label = "Custom", text = "Choose each class's icon below, from every XIV job and every WoW class, framed or not." },
    } })
add({ key = "partyPortrait", tab = "appearance", section = "Class icons", kind = "choice", label = "Party list",
    apply = classIconsChanged,
    text = "What the party list shows left of each member's name. A member too far away to see, or offline, shows their class icon.",
    values = {
        { value = "icon", label = "Class icon", text = "Their class icon, as Class icons sets it." },
        { value = "portrait", label = "Portrait", text = "Their face, as on the game's unit frames, inside the XIV bronze frame." },
        { value = "model", label = "3D portrait", text = "Their head, moving and blinking, inside the XIV bronze frame." },
    } })
add({ key = "platePortrait", tab = "appearance", section = "Class icons", kind = "choice", label = "Nameplates",
    apply = classIconsChanged,
    text = "What players' nameplates show left of the name. A player too far away to see shows their class icon.",
    values = {
        { value = "icon", label = "Class icon", text = "Their class icon, as Class icons sets it." },
        { value = "portrait", label = "Portrait", text = "Their face, as on the game's unit frames, inside the XIV bronze frame." },
    } })
add({ key = "portraitBack", tab = "appearance", section = "Class icons", kind = "choice", label = "3D portrait background",
    needs = needsModels, apply = classIconsChanged,
    text = "What shows behind each head on the party list. Flat portraits bring their own black background.",
    values = {
        { value = "role", label = "Role", text = "Blue for tanks, green for healers and red for everyone else, as on XIV job icons. In a group finder group each member's chosen role decides; elsewhere your own talents decide yours and a member's class decides theirs: warriors and paladins count as tanks, priests, shamans and druids as healers." },
        { value = "class", label = "Class", text = "The same shading in each member's class color." },
        { value = "black", label = "Black", text = "Plain black." },
    } })
for _, class in ipairs(xiv.JobIcons.CLASSES) do
    if class.playable then
        add({ key = class.key, tab = "appearance", section = "Class icons", kind = "choice", label = class.label,
            needs = needsCustomIcons, apply = classIconsChanged, swatches = true, picker = true,
            values = xiv.JobIcons.CHOICES, text = "The icon every " .. class.label .. " shows." })
    end
end

local function targetChanged()
    xiv.TargetBar.changed()
end

local function targetShow()
    xiv.TargetBar.changed()
    xiv.TargetBar.preview("target")
end

local function focusShow()
    xiv.TargetBar.changed()
    xiv.TargetBar.preview("focus")
end

local TARGET_TIP = " Shows a sample bar for a few seconds while you have no target."
local FOCUS_TIP = " Shows a sample bar for a few seconds while you have no focus."

add({ key = "targetBar", tab = "target", section = "Target bar", kind = "choice", label = "Target bar",
    apply = targetShow,
    text = "A slim bar across the top of the screen with your target's HP, casts and status effects.",
    values = {
        { value = "ffxiv", label = "XIV Forever", text = "Shows the XIV Forever target and focus bars." },
        { value = "game", label = "Default", text = "Leaves your target frames as they are." },
    } })
local needsTarget = offWhileDefault("targetBar", "Target bar")

local function needsTargetStatuses()
    local off = needsTarget()
    if off then
        return off
    end
    if xiv.setting("targetStatuses") == "none" then
        return "Off while Status effects is set to None."
    end
    return nil
end

local function target(entry)
    entry.tab = "target"
    entry.section = "Target bar"
    entry.needs = entry.needs or needsTarget
    entry.apply = entry.apply or targetChanged
    return add(entry)
end

target({ key = "targetColors", kind = "choice", label = "Colors",
    text = "How the bar, its name and the target's target are colored.",
    values = {
        { value = "xiv", label = "XIV", text = "By how the target stands with you: yellow enemies that turn pink once they fight, blue players and green NPCs, as in the original." },
        { value = "plus", label = "XIV+", text = "Players take their class color, softened by Color softness and Color brightness under Appearance. Everything else keeps the XIV colors." },
    } })
target({ key = "targetPercent", kind = "toggle", label = "Display target's remaining HP percentage.",
    text = "In combat, shows an enemy's HP percentage in place of its level." })
target({ key = "targetMark", kind = "toggle", label = "Display the target's raid marker.",
    text = "The skull, cross or other marker someone put on your target, before its name." })
target({ key = "targetCast", kind = "toggle", label = "Display the target's casts.",
    text = "The cast bar above the right end of the bar, with the spell's name. Casts you can interrupt get a pulsing ring." })
target({ key = "targetTot", kind = "toggle", label = "Display the target's target.",
    text = "Who your target is looking at, after two arrows at the right end of the bar." })
target({ key = "targetDots", kind = "toggle", label = "Display damage left on your DoTs.",
    text = "XIV+: darkens the part of the target's and focus's HP bar that your damage over time will still take. It's an estimate from your casts and the game's spell data, and the damage meter refines it after each fight." })
target({ key = "targetStatuses", kind = "choice", label = "Status effects", apply = function()
        xiv.TargetBar.changed()
    end,
    text = "Which of the target's statuses show under the bar.",
    values = {
        { value = "all", label = "All", text = "Buffs, then debuffs, as in the original." },
        { value = "debuffs", label = "Debuffs only", text = "Only the target's debuffs." },
        { value = "none", label = "None", text = "No statuses under the bar." },
    } })
target({ key = "targetMine", needs = needsTargetStatuses, kind = "toggle",
    label = "Display only detrimental effects you inflict on target.",
    text = "Shows only the debuffs you and your pet applied. Buffs still show." })
target({ key = "targetStatusSize", needs = needsTargetStatuses, kind = "range", label = "Status size", min = 50,
    max = 200, step = 5, format = percent,
    text = "The size of the statuses under the bar, against the bar. Element Size under HUD Layout scales both." })
target({ key = "targetLength", kind = "range", label = "Bar length", min = 50, max = 200, step = 5, format = percent,
    text = "How long the HP bar is. The cast bar and the target's target keep to its right end, and statuses wrap at its length." })
target({ key = "targetThickness", kind = "range", label = "Bar thickness", min = 4, max = 16, step = 1,
    format = pixels, text = "How thick the HP bar is. 7 is the original." })
placeRows(add, { tab = "hudTarget", section = "Target bar", apply = targetShow, tip = TARGET_TIP }, "target",
    "the target bar", 5, 2)
add({ key = "targetScale", tab = "hudTarget", section = "Target bar", kind = "range", label = "Element Size", min = 50,
    max = 200, step = 5, format = percent, apply = targetShow,
    text = "The bar's size." .. TARGET_TIP })
add({ key = "targetAlpha", tab = "hudTarget", section = "Target bar", kind = "range", label = "Transparency", min = 0,
    max = 100, step = 1, format = plain, apply = targetShow,
    text = "How see-through the bar is. 100 is invisible." .. TARGET_TIP })
add({ key = "focusBar", needs = needsTarget, tab = "target", section = "Focus target bar", kind = "toggle",
    label = "Focus target bar", apply = targetChanged,
    text = "A smaller bar for your focus target." })

local function needsFocus()
    local off = needsTarget()
    if off then
        return off
    end
    if not xiv.setting("focusBar") then
        return "Off while Focus target bar is off."
    end
    return nil
end

add({ key = "focusHead", needs = needsFocus, tab = "target", section = "Focus target bar", kind = "toggle",
    label = "Display the FOCUS TARGET label.", apply = targetChanged,
    text = "The small label above the focus bar." })
add({ key = "focusLength", needs = needsFocus, tab = "target", section = "Focus target bar", kind = "range",
    label = "Bar length", min = 50, max = 200, step = 5, format = percent, apply = targetChanged,
    text = "How long the focus bar's HP bar is." })
placeRows(add, { tab = "hudTarget", section = "Focus target bar", apply = focusShow, tip = FOCUS_TIP }, "focus",
    "the focus bar", 5, 2)
add({ key = "focusScale", tab = "hudTarget", section = "Focus target bar", kind = "range", label = "Element Size", min = 50,
    max = 200, step = 5, format = percent, apply = focusShow,
    text = "The bar's size." .. FOCUS_TIP })
add({ key = "focusAlpha", tab = "hudTarget", section = "Focus target bar", kind = "range", label = "Transparency", min = 0,
    max = 100, step = 1, format = plain, apply = focusShow,
    text = "How see-through the bar is. 100 is invisible." .. FOCUS_TIP })

add({ key = "arrow", tab = "markers", section = "Target arrow", kind = "toggle", label = "Target arrow",
    text = "An arrow over your target. It needs nameplates turned on for that kind of unit.",
    apply = arrowChanged })
add({ key = "arrowSize", tab = "markers", section = "Target arrow", kind = "range", label = "Size", min = 32,
    max = 160, step = 4, format = pixels, text = "How big the arrow is.", apply = arrowChanged })
add({ key = "arrowHeight", tab = "markers", section = "Target arrow", kind = "range", label = "Height",
    min = -60, max = 80, step = 2, format = pixels, text = "How far above the nameplate the arrow's tip sits. On XIV Forever's nameplates, 4 px rests it on the name.",
    apply = arrowChanged })
add({ key = "arrowSlide", tab = "markers", section = "Target arrow", kind = "toggle", label = "Slide in",
    text = "The arrow drops in and fades up when you pick a new target.", apply = arrowChanged })
add({ key = "arrowColor", tab = "markers", section = "Target arrow", kind = "choice", label = "Glow color",
    values = arrowColors, apply = arrowChanged,
    text = "The glow color around the markers. Friendly NPCs glow green, players blue and the dead gray." })
add({ key = "arrowAuto", tab = "markers", section = "Target arrow", kind = "toggle", label = "Auto-attack marker",
    text = "A ring of two arrows above the target arrow while you auto-attack.",
    apply = arrowChanged })
add({ key = "focusArrow", tab = "markers", section = "Focus", kind = "toggle", label = "Focus marker",
    text = "A marker over your focus target. Hidden while your focus is also your target.",
    apply = arrowChanged })
add({ key = "softRing", tab = "markers", section = "Soft target", kind = "toggle", label = "Soft target ring",
    text = "A thin turning ring around your soft target. It grows as the target gets closer, so it stays around the body.",
    apply = arrowChanged })
add({ key = "ringNav", tab = "markers", section = "Soft target", kind = "toggle", label = "Ring on D-pad party picks",
    text = "The ring also goes around the party member you pick with the D-pad, while their nameplate shows. In dungeons and raids the game keeps party nameplates from addons, so it can't show there.",
    apply = arrowChanged })
add({ key = "ringDrop", tab = "markers", section = "Soft target", kind = "range", label = "Ring offset",
    min = -40, max = 200, step = 2, format = pixels, apply = arrowChanged,
    text = "How far below the nameplate the ring sits. This is for a unit about 20 yards from the camera: nearer ones push it further down, farther ones pull it up." })
add({ key = "ringScale", tab = "markers", section = "Soft target", kind = "range", label = "Ring size",
    min = 50, max = 200, step = 5, format = percent, apply = arrowChanged,
    text = "The ring's size. This is for a unit about 20 yards from the camera: nearer ones get a bigger ring, farther ones a smaller one." })
local function partyListShow()
    xiv.PartyList.changed()
    xiv.PartyList.preview()
end

local needsPartyList = offWhileDefault("partyList", "Party list")

local function needsPartyStatuses()
    local off = needsPartyList()
    if off then
        return off
    end
    if xiv.setting("partyStatuses") == "none" then
        return "Off while Status effects is set to None."
    end
    return nil
end

local function needsPartyDebuffs()
    local off = needsPartyStatuses()
    if off then
        return off
    end
    if xiv.setting("partyStatuses") == "buffs" then
        return "Off while Status effects is set to Your buffs only."
    end
    return nil
end

local function party(entry)
    entry.tab = entry.tab or "party"
    entry.section = entry.section or "Party list"
    entry.needs = entry.needs or needsPartyList
    entry.apply = entry.apply or partyListShow
    return add(entry)
end

add({ key = "partyList", tab = "party", section = "Party list", kind = "choice", label = "Party list",
    apply = partyListShow,
    text = "Your party at a glance: HP, MP, casts and status effects.",
    values = {
        { value = "ffxiv", label = "XIV Forever", text = "Shows the XIV Forever party list." },
        { value = "game", label = "Default", text = "Leaves your party frames as they are." },
    } })
party({ key = "partyHideSolo", kind = "toggle", label = "Hide the list while you're solo.",
    text = "Shows the list only once you're in a group. Off, your own row stays up on its own, as in the original." })
party({ key = "partyColors", kind = "choice", label = "Colors",
    text = "How each member's HP bar and words are colored.",
    values = {
        { value = "xiv", label = "XIV", text = "Pale blue for everyone, as in the original." },
        { value = "plus", label = "XIV+", text = "Each member takes their class color, softened by Color softness and Color brightness under Appearance." },
    } })
party({ key = "partyJob", kind = "toggle", label = "Display class icons.",
    text = "Each member's class icon left of their name. Class icons under UI Settings > General chooses which icons." })
party({ key = "partyHealth", kind = "choice", label = "HP",
    text = "How each member's HP reads at the end of their HP bar.",
    values = {
        { value = "value", label = "Value", text = "Their HP as a number, as in the original." },
        { value = "percent", label = "Percent", text = "Their HP as a percentage of their maximum." },
    } })
party({ key = "partyPower", kind = "choice", label = "MP",
    text = "Which members get an MP bar beside their HP bar.",
    values = {
        { value = "all", label = "All", text = "Everyone, with rage and energy in the same bar, as in the original." },
        { value = "mana", label = "Mana only", text = "Only members who use mana." },
        { value = "none", label = "None", text = "No MP bars." },
    } })
party({ key = "partyCasts", kind = "toggle", label = "Display party members' casts.",
    text = "A cast bar with the spell's name in place of a member's name line while they cast." })
party({ key = "partyRange", kind = "range", label = "Out-of-range transparency", min = 0, max = 100, step = 5,
    format = plain, text = "How see-through members out of your range are. 100 is invisible." })
party({ key = "partyStatuses", section = "Party status effects", kind = "choice", label = "Status effects",
    text = "Which statuses show after each member's bars.",
    values = {
        { value = "all", label = "All", text = "Their debuffs, then the buffs you gave them, as in the original." },
        { value = "debuffs", label = "Debuffs only", text = "Only their debuffs." },
        { value = "buffs", label = "Your buffs only", text = "Only the buffs you gave them." },
        { value = "none", label = "None", text = "No statuses after the bars." },
    } })
party({ key = "partyDispellable", section = "Party status effects", needs = needsPartyDebuffs, kind = "toggle",
    label = "Display only debuffs you can remove.",
    text = "Hides the debuffs your class can't dispel, cure or cleanse." })
party({ key = "partyStatusMax", section = "Party status effects", needs = needsPartyStatuses, kind = "range",
    label = "Most statuses", min = 1, max = 10, step = 1, format = plain,
    text = "How many debuffs, and how many of your buffs, each member shows." })
party({ key = "partyStatusSize", section = "Party status effects", needs = needsPartyStatuses, kind = "range",
    label = "Status size", min = 50, max = 200, step = 5, format = percent,
    text = "The size of each member's statuses. They stay on whole pixels." })
placeRows(add, { needs = needsPartyList, tab = "hudTarget", section = "Party list", apply = partyListShow }, "party",
    "the party list", 2, 2)
add({ key = "partyScale", needs = needsPartyList, tab = "hudTarget", section = "Party list", kind = "range", label = "Element Size",
    min = 50, max = 200, step = 5, format = percent, apply = partyListShow,
    text = "Size of the party list." })
add({ key = "partyAlpha", needs = needsPartyList, tab = "hudTarget", section = "Party list", kind = "range", label = "Transparency",
    min = 0, max = 100, step = 1, format = plain, apply = partyListShow,
    text = "How see-through the list is. 100 is invisible." })
party({ key = "partySpacing", tab = "hudTarget", kind = "range", label = "Row spacing", min = 36, max = 80, step = 1,
    format = pixels, text = "The distance from one member's row to the next." })
party({ key = "partyGrow", tab = "hudTarget", kind = "choice", label = "Grow",
    text = "Which way the list fills as members join.",
    values = {
        { value = "down", label = "Down", text = "You at the top and the others below you, as in the original." },
        { value = "up", label = "Up", text = "You at the bottom and the others above you. Vertical still sets the list's top." },
    } })
add({ key = "partyTarget", tab = "party", section = "Party list", kind = "toggle", label = "Target highlight",
    text = "Outlines the party member you target in blue, and your soft target in yellow. Works on any party frames.",
    apply = partyChanged })

local function dutyShow()
    xiv.DutyList.changed()
    xiv.DutyList.preview()
end

local function duty(entry)
    entry.tab = entry.tab or "duty"
    entry.section = entry.section or "Duty List"
    entry.needs = entry.needs or needsDutyList
    entry.apply = entry.apply or dutyChanged
    return add(entry)
end

local function look(entry)
    entry.section = "Duty List look"
    return duty(entry)
end

local function polestar(text)
    return function()
        local note = xiv.DutyList.polestarNote()
        if note then
            return text .. "\n\n" .. note
        end
        return text
    end
end

local DUTY_TIP = " Shows samples for a few seconds when no quest is tracked."

add({ key = "dutyList", tab = "duty", section = "Duty List", kind = "choice", label = "Duty List",
    apply = dutyChanged,
    text = withNote("DutyList", "The quests you track, top right under the minimap: each quest's name with its kind, and under it what to do next. Done steps dim with a check. It replaces the game's quest tracker and Questie's; theirs come back after a reload when this is set to Default."),
    values = {
        { value = "ffxiv", label = "XIV Forever", text = "Shows the XIV Forever Duty List." },
        { value = "game", label = "Default", text = "Leaves the game's quest tracker as it is." },
    } })
local function dutyRange()
    return 1, xiv.DutyList.MOST
end

duty({ key = "dutyCount", kind = "range", label = "Quests shown", range = dutyRange, step = 1, format = plain,
    text = "How many quests the list shows at most." })
duty({ key = "dutyFilter", kind = "choice", label = "Quests",
    text = "Which quests the list draws from.",
    values = {
        { value = "tracked", label = "Tracked", text = "The quests you track, as the original." },
        { value = "zone", label = "This zone", text = "Tracked quests in the zone you're in." },
        { value = "log", label = "Whole log", text = "Every quest in your quest log, tracked or not." },
    } })
duty({ key = "dutySort", kind = "choice", label = "Order",
    text = "The order the quests go in.",
    values = {
        { value = "game", label = "Game", text = "The game's order, which follows distance when you change zones." },
        { value = "recent", label = "Recent", text = "The quest you last made progress on first." },
        { value = "near", label = "Nearest", text = "The closest quest first." },
        { value = "level", label = "Level", text = "The lowest level first." },
        { value = "ready", label = "Ready first", text = "Quests ready to turn in first." },
    } })
duty({ key = "dutyHereFirst", kind = "toggle", label = "This zone first",
    text = "Quests in the zone you're in go to the top, whatever the order." })
duty({ key = "dutyReady", kind = "choice", label = "Finished quests",
    text = "How quests ready to turn in show.",
    values = {
        { value = "full", label = "In full", text = "The name and where to turn it in, as the original." },
        { value = "name", label = "Name only", text = "Just the name with its green check." },
        { value = "last", label = "At the end", text = "In full, after the quests still in progress." },
    } })
duty({ key = "dutyDone", kind = "choice", label = "Done steps",
    text = "Steps you've finished in a quest still in progress.",
    values = {
        { value = "dim", label = "Dim", text = "Dimmed with a check, as the original." },
        { value = "hide", label = "Hide", text = "Only the steps left to do." },
    } })
duty({ key = "dutyInstance", kind = "choice", label = "In dungeons",
    text = "What the list shows inside a dungeon or raid.",
    values = {
        { value = "all", label = "Everything", text = "The same as outside." },
        { value = "zone", label = "This zone", text = "Only the quests for the dungeon you're in." },
        { value = "names", label = "Names only", text = "Quest names without their steps." },
        { value = "hide", label = "Hide", text = "No list inside." },
    } })
duty({ key = "dutyDungeon", kind = "toggle", label = "Duty information", sample = dungeonSample,
    text = "Inside a dungeon or raid, the list opens with its name and the bosses to defeat. The dungeon's quests come next, tracked or not. The bosses and quests come from Polestar, and Polestar's own dungeon tracker steps aside while this shows; without Polestar, only the name shows." })
local BOSS_STYLES = {
    { value = "progress", label = "Progress", text = "How many bosses you've defeated, with a bar, and the next one to defeat. Defeated bosses leave the list. The original shows its alliance raids this way." },
    { value = "count", label = "By count", text = "Every boss where there are six or fewer, Progress where there are more, as the original splits its duties." },
    { value = "all", label = "Every boss", text = "Every boss in order, as the original's dungeons. Defeated ones stay, dimmed with a check, and ones you haven't reached show as ???." },
    { value = "last", label = "Last defeated", text = "XIV+: the boss you last defeated stays checked off until the next one falls, then slides away. Ones you haven't reached show as ???." },
}
duty({ key = "dutyDungeonBosses", kind = "choice", label = "Bosses in dungeons", sample = dungeonSample,
    needs = needsAll(needsDutyList, offUnless("dutyDungeon", "Duty information")),
    text = "How Duty information shows a dungeon's bosses. Every boss by default, as the original's dungeons list them.",
    values = BOSS_STYLES })
duty({ key = "dutyRaidBosses", kind = "choice", label = "Bosses in raids", sample = raidSample,
    needs = needsAll(needsDutyList, offUnless("dutyDungeon", "Duty information")),
    text = "How Duty information shows a raid's bosses. Progress by default, as the original's alliance raids count theirs.",
    values = BOSS_STYLES })
duty({ key = "dutyTimer", kind = "toggle", label = "Elapsed time", sample = dungeonSample,
    needs = needsAll(needsDutyList, offUnless("dutyDungeon", "Duty information")),
    text = "XIV+: under the dungeon's name, a clock shows how long you've been in this run. A reload or a corpse run keeps the time; a reset or an hour away starts it again." })
duty({ key = "dutyFight", kind = "choice", label = "In fights",
    text = "What the list shows while you're fighting. XIV+ for anything but Everything.",
    values = {
        { value = "all", label = "Everything", text = "The same as out of a fight, as the original." },
        { value = "focus", label = "Focused quest", text = "XIV+: only the quest you focus, or the one Polestar guides you to." },
        { value = "hide", label = "Hide", text = "XIV+: no list in fights." },
    } })
duty({ key = "dutyItems", kind = "toggle", label = "Key items",
    text = "A quest's item beside its name, when the quest has one to use. Click it to use it." })
duty({ key = "dutyTips", kind = "toggle", label = "Quest tooltips",
    text = "Pointing at a quest shows its details, and a soft glow behind it." })
duty({ key = "dutyClicks", kind = "toggle", label = "Clicks",
    text = "Click a quest to focus it (click again to stop), Shift-click to stop tracking it, Ctrl-click to open it in the quest log, and right-click for a menu. Click Polestar's next step to choose a guide. The game's quest focus is what Polestar Quest Focus follows." })
duty({ key = "dutyNav", kind = "toggle", label = "Controller cursor",
    text = "The HUD Select button, set under Keybind, puts a cursor on the list. D-pad up and down move between quests and Polestar's next step, left moves onto a quest's key item and right back. A focuses the quest, uses the item, or opens Polestar's guides; X opens a menu; B leaves, and HUD Select again moves on to the game's open windows or leaves. Before the list, HUD Select stops on the text box while a voiced line shows there outside a conversation: X pauses, Y replays, B stops the line. Key items work in fights." })
look({ key = "dutyNameSize", kind = "range", label = "Name size", min = 50, max = 200, step = 5, format = percent,
    text = "The size of each quest's name and icon." })
look({ key = "dutyStepSize", kind = "range", label = "Step size", min = 50, max = 200, step = 5, format = percent,
    text = "The size of each step and its arrow." })
look({ key = "dutyWidth", kind = "range", label = "Width", min = 150, max = 700, step = 5, format = pixels,
    text = "Where long names and steps wrap, at 1080 lines." })
look({ key = "dutyZones", kind = "toggle", label = "Zone names",
    text = "XIV+: the quests grouped under the name of their zone." })
look({ key = "dutyLevels", kind = "toggle", label = "Quest levels",
    text = "XIV+: each quest's level in brackets before its name." })
look({ key = "dutyTags", kind = "toggle", label = "Quest tags",
    text = "XIV+: Elite, Dungeon, Raid and similar tags after a quest's name." })
look({ key = "dutyParty", kind = "toggle", label = "Party members",
    text = "XIV+: how many of your party are on a quest, as (+2) after its name." })
look({ key = "dutyNameColor", kind = "choice", label = "Name color",
    text = "The color of each quest's name.",
    values = {
        { value = "xiv", label = "XIV", text = "The original cream." },
        { value = "difficulty", label = "Difficulty", text = "XIV+: the game's difficulty color, from grey to red." },
    } })
look({ key = "dutyStepColor", kind = "choice", label = "Step color",
    text = "The color of each step.",
    values = {
        { value = "xiv", label = "XIV", text = "The original pale blue, done steps dimmed." },
        { value = "done", label = "Done green", text = "XIV+: done steps in green instead of dimmed." },
        { value = "count", label = "By count", text = "XIV+: steps with a count go from red to green as it fills, done steps green." },
    } })
look({ key = "dutyPanel", kind = "toggle", label = "Background",
    text = "XIV+: a soft dark panel behind the list, for busy or bright scenes." })
duty({ key = "dutyGuide", section = "Polestar", kind = "toggle", label = "Polestar's next step",
    text = polestar("Polestar's current destination at the top of the list, with the main story's arrow icon.") })
duty({ key = "dutyTravel", section = "Polestar", kind = "toggle", label = "Travel time",
    text = polestar("How long Polestar's route planner says it takes to get there, under Polestar's next step.") })
placeRows(duty, { tab = "hudDuty", apply = dutyShow, tip = DUTY_TIP }, "duty", "the Duty List", 2, 2)
duty({ key = "dutyScale", tab = "hudDuty", kind = "range", label = "Element Size", min = 50, max = 200, step = 5,
    format = percent, apply = dutyShow, text = "Size of the Duty List." .. DUTY_TIP })
duty({ key = "dutyAlpha", tab = "hudDuty", kind = "range", label = "Transparency", min = 0, max = 100, step = 1,
    format = plain, apply = dutyShow, text = "How see-through the list is. 100 is invisible." })

local function progressChanged()
    xiv.QuestProgress.changed()
end

local function progressShow()
    xiv.QuestProgress.layout()
    xiv.QuestProgress.preview()
end

local function needsProgress()
    if not xiv.setting("questProgress") then
        return "Off while Quest progress is off."
    end
    return nil
end

local PROGRESS_TIP = " Shows a sample line as you change it."

local function progressRow(entry)
    entry.tab = entry.tab or "duty"
    entry.section = "Quest progress"
    entry.needs = needsProgress
    entry.apply = entry.apply or progressShow
    return add(entry)
end

add({ key = "questProgress", tab = "duty", section = "Quest progress", kind = "toggle", label = "Quest progress",
    apply = progressChanged,
    text = "Your progress in blue above the middle of the screen as a quest objective moves, such as \"Kobold Vermin slain: 4/10\", in place of the game's yellow line." })
progressRow({ key = "progressHold", kind = "range", label = "Time shown", min = 1, max = 10, step = 0.1,
    format = holdSeconds, text = "How long each line stays before it fades." .. PROGRESS_TIP })
local function progressColors()
    return xivColors(xiv.QuestProgress.PALETTE.core)()
end

progressRow({ key = "progressColor", kind = "choice", label = "Color", swatches = true, picker = true,
    values = progressColors,
    text = "The line's color, on a darker band of the same color. XIV keeps the original blue." .. SOFTENED })
progressRow({ key = "progressSound", kind = "toggle", label = "Sound",
    text = "The game's sound for each line." })
progressRow({ key = "progressKinds", kind = "choice", label = "Lines",
    text = "Which messages show.",
    values = {
        { value = "all", label = "All", text = "Objectives and \"... completed.\" when a quest is done." },
        { value = "objectives", label = "Objectives", text = "Only objectives moving and finishing." },
    } })
progressRow({ key = "progressStack", kind = "choice", label = "New lines",
    text = "What a new line does when one is already showing.",
    values = {
        { value = "stack", label = "Stack", text = "Goes under it, as the original; up to three lines show at once, and the rest move up as the oldest fades." },
        { value = "replace", label = "Replace", text = "XIV+: takes its place." },
    } })
placeRows(add, { tab = "hudDuty", section = "Quest progress", needs = needsProgress, apply = progressShow,
    tip = PROGRESS_TIP }, "progress", "the quest progress line", 2, 2)
add({ key = "progressScale", tab = "hudDuty", section = "Quest progress", needs = needsProgress, kind = "range",
    label = "Element Size", min = 50, max = 200, step = 5, format = percent, apply = progressShow,
    text = "Size of the quest progress line." .. PROGRESS_TIP })

local function dialogueChanged()
    xiv.Dialogue.changed()
    xiv.Narrator.lendSpoken()
end

local function balloonsChanged()
    xiv.Balloons.changed()
end

local function cameraChanged()
    if not xiv.setting("dialogueCamera") then
        xiv.DialogueCamera.stop()
    end
end

local function needsDialogue()
    if not xiv.setting("dialogue") then
        return "Off while Text boxes is off."
    end
    return nil
end

local function needsQuestie()
    if not xiv.setting("dialogue") then
        return "Off while Text boxes is off."
    end
    if not xiv.QuestMarks.db then
        return "Needs the QuestieDB addon."
    end
    return nil
end

local function talk(entry)
    entry.tab = "dialogue"
    entry.section = entry.section or "Text boxes"
    entry.needs = entry.needs or needsDialogue
    return add(entry)
end

add({ key = "dialogue", tab = "dialogue", section = "Text boxes", kind = "toggle", label = "Text boxes",
    apply = dialogueChanged,
    text = "NPCs speak in XIV Forever's text box at the bottom of the screen, in place of the game's gossip, quest and book windows. A, Space or a click reads on; B or Escape leaves; the D-pad, the mouse wheel or 1 to 9 pick a choice. Steps aside while DialogueUI is loaded. With Spoken, pick XIV Forever as Spoken's narrator style and the pages turn with the voice." })
talk({ key = "dialogueStyles", kind = "toggle", label = "Box styles",
    text = "Books and letters on parchment, objects and places in the dark box, yells in the spiked box, and whispers and quests you hear again from the Duty List in the aetheric one; mechanical, ghostly and demonic speakers get boxes of their own. Off, every line uses the plain box." })
talk({ key = "dialogueCamera", kind = "toggle", label = "Camera", apply = cameraChanged,
    text = "While an NPC talks to you, the camera comes in over your shoulder and turns to them, and the cross hotbar steps away. When the talk ends the camera goes back. The first time, the game may ask whether to allow its experimental camera settings; accept to keep the camera move." })
talk({ key = "dialogueLines", kind = "toggle", label = "Yells and whispers",
    text = "NPC yells and whispers show in the text box for a few seconds." })
talk({ key = "questBanners", kind = "toggle", label = "Quest banners",
    text = "A picture at the top of a quest's offer, drawn from your own game: the quest giver beside the foe you're sent after, over the zone's map where that foe lives. Dungeon and raid quests show the dungeon's loading screen, and an elite or boss foe stands alone. Needs QuestieDB for the foe and the place; without it, the quest giver over the map where you stand." })
talk({ key = "talkScale", kind = "range", label = "Element Size", min = 50, max = 200, step = 5, format = percent,
    text = "Size of the text box and the choices." })
talk({ key = "dialogueChoices", section = "NPC menus", kind = "choice", label = "Choices",
    text = "Where an NPC's choices show.",
    values = {
        { value = "field", label = "Window", text = "A window in the middle of the screen, the hand on the choice, as out in the field." },
        { value = "band", label = "Cutscene", text = "XIV+: the band from cutscenes, across the lower screen." },
        { value = "auto", label = "Auto", text = "XIV+: the cutscene band when the choices only lead on in the conversation, as with guards. The window when the NPC has quests for you or a choice opens something else: goods, training, flights, the inn, the bank." },
    } })
talk({ key = "dialogueIcons", section = "NPC menus", kind = "choice", label = "Icons",
    text = "The icon beside a choice in an NPC's menu that opens something (goods, training, flights, the inn, the bank) or that a guard gives directions to.",
    values = {
        { value = "wow", label = "WoW", text = "The game's own icons, and its minimap icons for a guard's directions. A speech bubble on choices that only talk." },
        { value = "xiv", label = "XIV", text = "XIV+: XIV's map symbols: a bag for goods, a bed for the inn, a chocobo for flights, a bell for the bank, the market board for the auction house, a moogle's letter for the mailbox, and each class's and craft's guild for its trainer. Choices that only talk have none." },
        { value = "off", label = "None", text = "No icons; quests keep theirs." },
    } })
talk({ key = "dialogueLowQuests", section = "NPC menus", kind = "toggle", label = "Low-level quests",
    text = "Quests too far below your level to give much experience show after the others you can take. Off, they're left out." })
talk({ key = "dialogueLockedLevels", section = "NPC menus", needs = needsQuestie, kind = "range",
    label = "Quests above your level", min = 0, max = 10, step = 1,
    format = function(value)
        return value == 0 and "Off" or "+" .. value
    end,
    text = "XIV+: an NPC's quests that need up to this many levels more show greyed after the quests you're on, with the level they need. Off at 0." })
talk({ key = "dialogueLockedChains", section = "NPC menus", needs = needsQuestie, kind = "toggle",
    label = "Next in a chain",
    text = "XIV+: an NPC's quests that open once you finish a quest you're on show greyed after the quests you're on, naming that quest." })
talk({ key = "dialogueLockedPrereqs", section = "NPC menus", needs = needsQuestie, kind = "toggle",
    label = "Needing other quests",
    text = "XIV+: an NPC's quests that need a quest you haven't done or started show greyed after the quests you're on, naming that quest." })
talk({ key = "talkSpeed", section = "Reading", kind = "choice", label = "Text speed",
    text = "How fast an NPC's words type out. A, Space or a click shows the rest of the page at once. When Spoken voices a line, the voice sets the pace instead, as Voiced typing says.",
    values = {
        { value = "xiv", label = "XIV", text = "XIV's own pace: a full box in about half a second." },
        { value = "fast", label = "Fast", text = "XIV+: about 90 letters a second." },
        { value = "normal", label = "Normal", text = "XIV+: about 45 letters a second, a visual novel's usual pace." },
        { value = "slow", label = "Slow", text = "XIV+: about 25 letters a second." },
        { value = "instant", label = "Instant", text = "XIV+: the whole page at once." },
    } })
talk({ key = "talkFade", section = "Reading", kind = "choice", label = "Fade-in",
    text = "How each letter appears as the words type out.",
    values = {
        { value = "xiv", label = "XIV", text = "A quick fade along the typing edge." },
        { value = "soft", label = "Soft", text = "XIV+: each letter fades in over 0.3 seconds. With Instant text speed, the whole page fades in." },
        { value = "none", label = "Off", text = "XIV+: each letter appears whole." },
    } })
talk({ key = "talkAuto", section = "Reading", kind = "choice", label = "Auto-advance",
    text = "Pages turn by themselves once you've had time to read them, like a visual novel's auto mode. Choices and quest windows still wait for you. A voiced page turns a second after the voice ends.",
    values = {
        { value = "off", label = "Off", text = "Pages wait for A, Space or a click, as in XIV." },
        { value = "fast", label = "Fast", text = "XIV+: a second, plus 0.03 seconds for each letter on the page." },
        { value = "normal", label = "Normal", text = "XIV+: a second, plus 0.05 seconds for each letter on the page." },
        { value = "slow", label = "Slow", text = "XIV+: a second, plus 0.08 seconds for each letter on the page." },
    } })

do
    local function needsSpoken()
        if not xiv.setting("dialogue") then
            return "Off while Text boxes is off."
        end
        if rawget(_G, "Spoken") == nil then
            return "Needs Spoken."
        end
        return nil
    end

    local function spokenChanged()
        xiv.Narrator.lendSpoken()
    end

    local LENT = " While Text boxes is on this stands in for Spoken's own setting, which comes back when you turn Text boxes off."

    talk({ key = "talkVoiceType", section = "Voice", kind = "choice", label = "Voiced typing", needs = needsSpoken,
        text = "How the words of a line Spoken reads appear.",
        values = {
            { value = "letter", label = "Letters", text = "Each word types out letter by letter over the time the voice takes to say it." },
            { value = "word", label = "Words", text = "Each word appears whole as the voice reaches it, fading in as Fade-in says." },
            { value = "off", label = "Off", text = "The words type at your Text speed, whatever the voice does." },
        } })
    talk({ key = "talkHighlight", section = "Voice", kind = "toggle", label = "Highlight words", needs = needsSpoken,
        text = "The word the voice is saying lights up: red in the light box, gold in the dark ones." })
    talk({ key = "spokenGreetingFirst", section = "Voice", kind = "toggle", label = "NPC voice before reading",
        needs = needsSpoken, apply = spokenChanged,
        text = "On, an NPC says its own recorded hello first, and Spoken's reading and the words wait for it to end. Off, Spoken cuts the hello whenever it has something to read. An NPC with nothing to read always says its hello." .. LENT })
    talk({ key = "spokenGreetings", section = "Voice", kind = "choice", label = "Greetings", needs = needsSpoken,
        apply = spokenChanged,
        text = "How often Spoken reads the greeting in an NPC's window." .. LENT,
        values = {
            { value = "always", label = "Every time", text = "Every time you talk to them." },
            { value = "once", label = "Once", text = "Each greeting once. An NPC who says something new is read again." },
            { value = "session", label = "Once a session", text = "Each greeting once until you log out or reload." },
            { value = "never", label = "Never", text = "Greetings stay unread, so NPCs say their own hello. Quests are still read." },
        } })
    talk({ key = "spokenStop", section = "Voice", kind = "choice", label = "Voice stops", needs = needsSpoken,
        text = "When Spoken stops reading as you leave a conversation.",
        values = {
            { value = "accept", label = "Close or accept", text = "Leaving, going on to the next part of the conversation, accepting a quest or taking its reward stops the voice." },
            { value = "close", label = "Close", text = "Leaving or going on to the next part of the conversation stops the voice. After you accept a quest or take its reward, it reads to the end." },
            { value = "never", label = "Never", text = "Every line reads to the end, and the next one waits for it." },
        } })
    talk({ key = "listenFight", section = "Voice", kind = "choice", label = "Listen again in a fight",
        needs = needsSpoken,
        text = "What a quest you hear again from the Duty List's menu does when a fight starts.",
        values = {
            { value = "hide", label = "Hide the box", text = "The box fades away and the voice reads on. If it's still reading when the fight ends, the box comes back." },
            { value = "stop", label = "Stop", text = "The box fades away, then the voice fades out." },
            { value = "keep", label = "Keep showing", text = "The box stays and the voice reads on." },
        } })
end

local function needsUpgradeAddon()
    if not xiv.setting("dialogue") then
        return "Off while Text boxes is off."
    end
    if PawnIsItemAnUpgrade == nil and CheapUpgrades == nil then
        return "Needs Pawn or Cheap Upgrades."
    end
    return nil
end

talk({ key = "rewardUpgrades", section = "Quest rewards", needs = needsUpgradeAddon, kind = "toggle",
    label = "Upgrade marks",
    text = "XIV+: a blue arrow marks the quest reward that adds the most to your gear by Pawn's or Cheap Upgrades' score. It counts the score gained, not the percentage, so a reward for an empty slot wins only if it adds the most. How big an upgrade stays in each item's tooltip. Rewards your class can't use always show XIV's red cross." })
talk({ key = "rewardGil", section = "Quest rewards", kind = "choice", label = "Best sale",
    text = "Which reward choice a vendor pays the most for, a whole stack counted.",
    values = {
        { value = "off", label = "Off", text = "No hint." },
        { value = "coin", label = "Coin", text = "XIV+: a gil coin on that choice." },
        { value = "option", label = "Gil option", text = "XIV+: one more choice at the end, gil, showing the price. Picking it takes the item that sells for the most, and its tooltip names it." },
    } })
talk({ key = "rewardPick", section = "Quest rewards", kind = "choice", label = "Picked reward",
    text = "How the reward choice you picked is marked.",
    values = {
        { value = "glow", label = "WoW glow", text = "XIV+: WoW's own quest-pick glow, a thin gold line just inside the slot's edge." },
        { value = "ring", label = "XIV ring", text = "XIV's gold ring around the slot." },
    } })
add({ key = "balloons", tab = "dialogue", section = "Balloons", kind = "toggle", label = "Balloons",
    apply = balloonsChanged,
    text = "Chat bubbles over heads become XIV's speech balloons, for players and NPCs alike. Inside dungeons and raids the game keeps its own bubbles." })
local function statusShow()
    xiv.StatusInfo.changed()
    xiv.StatusInfo.preview()
end

local needsStatusInfo = offWhileDefault("statusInfo", "Your status effects")

local STATUS_TIP = " Shows samples for a few seconds; try it in game to see them in place."
local STATUS_SECTION = "Your status effects"
local ICON_SECTION = "Status icons"

local function statusRestyle()
    xiv.TargetBar.restyleStatuses()
    statusShow()
end

local function status(entry)
    entry.tab = entry.tab or "status"
    entry.apply = entry.apply or statusShow
    return add(entry)
end

local function bar(entry)
    entry.section = entry.section or STATUS_SECTION
    entry.needs = entry.needs or needsStatusInfo
    return status(entry)
end

status({ key = "statusInfo", section = STATUS_SECTION, kind = "choice", label = "Your status effects",
    text = "Your buffs, debuffs and weapon enchants in XIV Forever's status shapes, with their timers. Right-click one to cancel it.",
    values = {
        { value = "ffxiv", label = "XIV Forever", text = "Shows the XIV Forever status bar and hides the game's buffs." },
        { value = "game", label = "Default", text = "Leaves your buff and debuff frames as they are." },
    } })
placeRows(bar, { tab = "hudCharacter", apply = statusShow, tip = STATUS_TIP }, "status", "the status bar", 5, 2)
bar({ key = "statusScale", tab = "hudCharacter", kind = "range", label = "Element Size", min = 50, max = 200, step = 5, format = percent,
    text = "The size of the bar and its statuses." })
bar({ key = "statusAlpha", tab = "hudCharacter", kind = "range", label = "Transparency", min = 0, max = 100, step = 1, format = plain,
    text = "How see-through the bar is. 100 is invisible." })
bar({ key = "statusSplit", kind = "choice", label = "Layout",
    text = "Whether your statuses share one bar or split into three you can place apart.",
    values = {
        { value = "single", label = "Single element", text = "Buffs, weapon enchants and debuffs share one bar, with debuffs on a row of their own." },
        { value = "split", label = "Split into 3 groups", text = "Enhancements, enfeeblements and other effects each get a bar of their own, as in the original. Other effects are food, elixirs, flasks, world buffs and weapon enchants. Move, size and fade each bar under HUD Layout." },
    } })

local function needsSplit()
    local off = needsStatusInfo()
    if off then
        return off
    end
    if xiv.setting("statusSplit") ~= "split" then
        return "Only while Layout under Status is Split into 3 groups."
    end
    return nil
end

local STATUS_PARTS = {
    { prefix = "statusDebuffs", section = "Enfeeblements", name = "the enfeeblements bar", what = "your debuffs" },
    { prefix = "statusOther", section = "Other effects", name = "the other effects bar",
        what = "your food, elixirs, flasks, world buffs and weapon enchants" },
}

for _, part in ipairs(STATUS_PARTS) do
    local function partRow(entry)
        entry.section = part.section
        entry.needs = needsSplit
        entry.tab = "hudCharacter"
        return status(entry)
    end
    placeRows(partRow, { apply = statusShow, tip = STATUS_TIP }, part.prefix, part.name, 5, 2)
    partRow({ key = part.prefix .. "Scale", kind = "range", label = "Element Size", min = 50, max = 200, step = 5,
        format = percent, text = "The size of the bar holding " .. part.what .. "." })
    partRow({ key = part.prefix .. "Alpha", kind = "range", label = "Transparency", min = 0, max = 100, step = 1,
        format = plain, text = "How see-through the bar is. 100 is invisible." })
end

bar({ key = "statusPerRow", kind = "range", label = "Icons per row", min = 1, max = 40, step = 1, format = plain,
    text = "How many statuses fit on a row before the next row starts. This sets the bar's width. Debuffs always start a row of their own. Split into 3 groups, each bar takes this width." })
bar({ key = "statusGap", kind = "range", label = "Icon spacing", min = 0, max = 20, step = 1, format = pixels,
    text = "The gap between statuses in a row." })
bar({ key = "statusLine", kind = "range", label = "Row spacing", min = 0, max = 30, step = 1, format = pixels,
    text = "The gap between one row and the next. The timers hang into it, so a small gap lets them touch the row below." })
bar({ key = "statusFill", kind = "choice", label = "Fill from",
    text = "Which end of the bar statuses start from. The bar stays where it is.",
    values = {
        { value = "right", label = "Right", text = "Statuses start at the right end and run leftward, as in the original." },
        { value = "left", label = "Left", text = "Statuses start at the left end and run rightward. Set Icons per row to bring the left end closer." },
    } })
bar({ key = "statusSort", kind = "choice", label = "Order",
    text = "How statuses are ordered in their rows. With XIV+ edges, buffs are grouped by where they came from and each group keeps this order.",
    values = {
        { value = "default", label = "Gained", text = "Your own first, then in the order you gained them, as the game orders them." },
        { value = "time", label = "Time left", text = "Shortest time left first. Statuses without a timer come last." },
        { value = "name", label = "Name", text = "A to Z by name." },
    } })
bar({ key = "statusEdges", kind = "choice", label = "Edges",
    text = "How each status is outlined.",
    values = {
        { value = "xiv", label = "XIV", text = "A dark outline on every status, as the originals have." },
        { value = "plus", label = "XIV+", text = "Colors each buff's edge by where it came from: the caster's class, your weapon, a consumable or a world buff, and grey for anything else. Each debuff's edge takes its dispel type's color." },
    } })

local function needsPlusEdges()
    local off = needsStatusInfo()
    if off then
        return off
    end
    if xiv.setting("statusEdges") ~= "plus" then
        return "Only for XIV+ edges."
    end
    return nil
end

local function statusRepaint()
    xiv.StatusInfo.repaint()
    statusShow()
end

local function edgeColor(key, label, text)
    bar({ key = key, needs = needsPlusEdges, kind = "choice", label = label, swatches = true, picker = true,
        apply = statusRepaint, text = text, values = function() return xiv.Appearance.colors() end })
end

edgeColor("statusColorWeapon", "Weapon edge", "The XIV+ edge color on weapon enchants, such as poisons and sharpening stones.")
edgeColor("statusColorConsumable", "Consumable edge", "The XIV+ edge color on food, Well Fed, elixirs, flasks and potions.")
edgeColor("statusColorWorld", "World buff edge", "The XIV+ edge color on world buffs such as Rallying Cry of the Dragonslayer.")
edgeColor("statusColorOther", "Other edge", "The XIV+ edge color on buffs that fit no other group. Class buffs always take their class's color.")

local ICON_TEXT = " It applies on your bar, the target bar and the party list."

local function needsTimers()
    if not xiv.setting("statusTimer") then
        return "Off while Display time left is off."
    end
    return nil
end

local function icons(entry)
    entry.section = ICON_SECTION
    entry.apply = entry.apply or statusRestyle
    entry.text = entry.text .. ICON_TEXT
    return status(entry)
end

icons({ key = "statusZoom", kind = "range", label = "Icon zoom", min = 0, max = 50, step = 5, format = percent,
    text = "Zooms the art inside every status icon. 0% trims only the game's own frame from the art." })
icons({ key = "statusGloss", kind = "range", label = "Gloss", min = 0, max = 200, step = 5, format = percent,
    text = "The sheen across the top of every status icon. 100% is the original strength; it shows most on dark icons." })
icons({ key = "statusCountSize", kind = "range", label = "Stack count size", min = 50, max = 200, step = 5,
    format = percent, text = "The size of the stack counts on the icons. Text size under Appearance leaves them alone." })
icons({ key = "statusCountAt", kind = "choice", label = "Stack count position", text = "Where the stack counts sit on the icons.",
    values = {
        { value = "corner", label = "Top right", text = "In the top right corner, as in the original." },
        { value = "center", label = "Center", text = "In the middle of the art. If Time left sits on the icon too, the two overlap." },
        { value = "bottom", label = "Bottom right", text = "In the bottom right corner of the art." },
    } })
icons({ key = "statusCountEdge", kind = "choice", label = "Stack count edge", text = "What sets the stack counts apart from the art behind them.",
    values = {
        { value = "xiv", label = "XIV", text = "A thin shadow, as in the original. Text outline under Appearance applies." },
        { value = "shadow", label = "Shadow", text = "A deeper shadow down and to the right." },
        { value = "outline", label = "Outline", text = "A dark outline all around." },
        { value = "thick", label = "Thick outline", text = "A heavier dark outline all around." },
    } })
icons({ key = "statusTimer", kind = "toggle", label = "Display time left.",
    text = "The timer on every status." })
icons({ key = "statusTimerAt", needs = needsTimers, kind = "choice", label = "Time left position",
    text = "Where the timers sit.",
    values = {
        { value = "below", label = "Below", text = "Under the icon, as in the original." },
        { value = "icon", label = "On the icon", text = "Centered on the icon art." },
    } })
icons({ key = "statusTimerSize", needs = needsTimers, kind = "range", label = "Time left size", min = 50, max = 200,
    step = 5, format = percent, text = "The size of the timers. Text size under Appearance leaves them alone, since their room is set by the icon spacing." })
icons({ key = "statusDigits", needs = needsTimers, kind = "choice", label = "Timer digits",
    text = "How the digits in the timers are spaced.",
    values = {
        { value = "fixed", label = "Fixed width", text = "Every digit takes the same width, as in the original, so timers don't shift as they count down." },
        { value = "proportional", label = "Proportional", text = "Narrow digits take less room, so a 1 sits close to its neighbours and timers are a little narrower." },
    } })
icons({ key = "statusExpiring", needs = needsTimers, kind = "toggle", label = "Running-out warning",
    apply = function()
        xiv.TargetBar.restyleStatuses()
        statusShow()
    end,
    text = "Timers turn orange and pulse in their last 5 seconds." })

local function platesShow()
    xiv.Nameplates.refresh()
end

local function platesChanged()
    xiv.Nameplates.changed()
end

local needsPlates = offWhileDefault("nameplates", "Nameplates")

add({ key = "nameplates", tab = "nameplates", section = "Nameplates", kind = "choice", label = "Nameplates",
    apply = platesShow, combat = true, login = worldNamesLogin,
    text = withNote("Nameplates", "XIV Forever's names over enemies, players and NPCs: rank icons, levels, enemy-list letters and quest frames on enemies, class icons and guild tags on players, titles and quest markers on NPCs, an HP gauge, and raid markers. Players and Enemies & NPCs choose what shows for each group. Shows on the nameplates the game draws, so turn on enemy or friendly nameplates to see them."),
    values = {
        { value = "ffxiv", label = "XIV Forever", text = "Replaces the game's nameplates with XIV Forever's names." },
        { value = "game", label = "Default", text = "The game's own nameplates, with health bars, casts and debuffs." },
    } })
add({ key = "plateScale", needs = needsPlates, tab = "nameplates", section = "Nameplates", kind = "range",
    label = "Element Size", min = 50, max = 200, step = 5, format = percent, apply = platesShow,
    text = "The size of the names and the HP bar." })
add({ key = "plateY", needs = needsPlates, tab = "nameplates", section = "Nameplates", kind = "range",
    label = "Plates up / down", min = -60, max = 40, step = 2, format = pixels, apply = platesShow,
    text = "XIV+: moves every nameplate up, or down below 0, from where the game puts it over the head. DaylightUI's plates sat 20 lower." })
add({ key = "plateHeals", needs = needsPlates, tab = "nameplates", section = "HP gauge", kind = "toggle",
    label = "Incoming heals", apply = platesChanged,
    text = "XIV+: heals on their way show as a pale green stretch past the gauge's fill, as on the party list." })
add({ key = "plateShields", needs = needsPlates, tab = "nameplates", section = "HP gauge", kind = "toggle",
    label = "Shields", apply = platesChanged,
    text = "XIV+: absorb shields such as Power Word: Shield show as a gold stretch past the gauge's fill." })
add({ key = "plateDots", needs = needsPlates, tab = "nameplates", section = "HP gauge", kind = "toggle",
    label = "Damage over time left", apply = platesChanged,
    text = "XIV+: darkens the part of an enemy's gauge that your damage over time will still take. It's an estimate from your casts and the game's spell data, and the damage meter refines it after each fight." })

local function worldNamesShow()
    xiv.WorldNames.refresh()
    xiv.OwnPlate.refresh()
end

local function needsOwnPlate()
    local note = needsPlates()
    if note then
        return note
    end
    if xiv.setting("plateOwnName") ~= xiv.OwnPlate.MODE then
        return "Only while Your name is XIV Forever."
    end
    return nil
end

add({ key = "plateOwnName", needs = needsPlates, tab = "players", section = "You", kind = "choice",
    label = "Your name", apply = worldNamesShow, login = worldNamesLogin,
    text = "The game gives your own character no nameplate, so your name over your head needs a stand-in.",
    values = {
        { value = "off", label = "Off", text = "No name over your head. The game's own My name option decides." },
        { value = "xiv", label = "XIV Forever", text = "Your name drawn like the other plates and set up in the rows below, where the game would draw it. It follows your zoom, field of view, race, cat form and mount. Addons can't read the camera's tilt, so it sits a little high when you look down steeply and a little low when you look level. It doesn't follow jumps, or a wall or floor that pushes the camera in. The game's own name stays off." },
        { value = "game", label = "Game's name", text = "The name the game draws, right over your head but in the game's color, size and shadow. It takes the nameplates' lettering (Text font) from your next login; /reload isn't enough." },
    } })
add({ key = "plateSelfLift", needs = needsOwnPlate, tab = "players", section = "You", kind = "range",
    label = "Height", min = -100, max = 200, step = 5, format = percent, apply = function() xiv.OwnPlate.refresh() end,
    text = "XIV+: how far over your head your name floats. 0% is where the game draws your name. Each 100% adds the same gap for every race, so a gnome and a tauren see their names equally clear of their heads. It holds at every zoom." })

local PLATE_GROUPS = {
    self = { tab = "players", section = "You", text = "You, when Your name is XIV Forever.", needs = needsOwnPlate },
    party = { tab = "players", section = "Party members", text = "Players in your party." },
    alliance = { tab = "players", section = "Raid members", text = "Players in your raid but not your party." },
    friend = { tab = "players", section = "Friends", text = "Players on your friends list outside your group." },
    other = { tab = "players", section = "Other players", text = "Players of your faction outside your group and friends list." },
    faction = { tab = "players", section = "Other faction",
        text = "Players of the other faction you can't attack, such as those not flagged for PvP." },
    hostile = { tab = "players", section = "Hostile players", text = "Players you can attack." },
    npc = { tab = "npcs", section = "NPCs", text = "Characters you can't attack, and neutral townsfolk such as Booty Bay's merchants and quest givers until they fight you." },
    enemy = { tab = "npcs", section = "Enemies", text = "Creatures you can attack." },
}

local PLATE_COLORS = {
    self = { label = "Color", look = "pale cyan, the same as party members" },
    party = { label = "Color", look = "pale cyan" },
    alliance = { label = "Color", look = "green" },
    friend = { label = "Color", look = "orange" },
    other = { label = "Color", look = "light blue" },
    faction = { label = "Color", look = "light blue, the same as other players" },
    hostile = { label = "Color", look = "red" },
    npc = { label = "Color", look = "pale green" },
    unengaged = { label = "Before a fight", look = "pale yellow, before they fight you or your group" },
    engaged = { label = "In a fight", look = "pink, once they fight you or your group" },
    claimed = { label = "Claimed", look = "pale pink, once another player has tagged them" },
    defeated = { label = "Defeated", look = "grey, once defeated, hostile players too" },
}

local PLATE_NAME_WHEN = {
    { value = "always", label = "Always", text = "Always shown." },
    { value = "combat", label = "In combat", text = "Only while you're in combat." },
    { value = "peace", label = "Out of combat", text = "Only while you're out of combat." },
    { value = "target", label = "When targeted", text = "Only on your target." },
    { value = "never", label = "Never", text = "Never shown. The plate takes no clicks unless its HP gauge shows." },
}

local PLATE_BAR_WHEN = {
    { value = "always", label = "Always", text = "Always shown, even at full HP." },
    { value = "fight", label = "In a fight", fights = true,
        text = "While they fight you or your group, and while you have combo points on them. Otherwise once HP drops below full." },
    { value = "hurt", label = "When hurt", text = "Once HP drops below full." },
    { value = "never", label = "Never", text = "Never shown." },
}

local function plateBarWhen(fights)
    local list = {}
    for _, value in ipairs(PLATE_BAR_WHEN) do
        if fights or not value.fights then
            list[#list + 1] = value
        end
    end
    return list
end

for _, group in ipairs(xiv.Nameplates.GROUPS) do
    local about = PLATE_GROUPS[group.key]
    local function groupSample(stage)
        return xiv.Nameplates.sample(stage, group.key)
    end

    local function plate(entry)
        entry.tab = about.tab
        entry.section = about.section
        entry.needs = entry.needs or about.needs or needsPlates
        entry.apply = platesChanged
        entry.sample = groupSample
        entry.text = entry.text .. "\n\n" .. about.text
        return add(entry)
    end
    plate({ key = group.nameKey, kind = "choice", label = "Name", values = PLATE_NAME_WHEN,
        text = "When the name shows, with the icons, level, letter and guild beside it. Raid markers always show." })
    plate({ key = group.barKey, kind = "choice", label = "HP gauge", values = plateBarWhen(group.fights),
        text = "When the HP gauge under the name shows." })
    if group.barSpotKey then
        local barKey = group.barKey
        local needsBar = needsAll(about.needs or needsPlates, function()
            if xiv.setting(barKey) == "never" then
                return "Off while HP gauge is Never."
            end
            return nil
        end)
        local B = xiv.Nameplates.BAR
        plate({ key = group.barSpotKey, kind = "choice", label = "HP gauge place", values = xiv.Nameplates.BAR_SPOTS,
            needs = needsBar, text = "XIV+: where the HP gauge sits. Both places keep it clear of the name and class icon." })
        plate({ key = group.barYKey, kind = "range", label = "HP gauge up", min = -B.nudge, max = B.nudge, step = 1,
            format = pixels, needs = needsBar,
            text = "XIV+: nudges the HP gauge up, or down below 0. A nudge can push it into the name." })
    end
    if group.jobKey then
        plate({ key = group.jobKey, kind = "toggle", label = "Class icon",
            text = "Their class icon left of the name. Class icons under UI Settings > General chooses which icons." })
        plate({ key = group.guildKey, kind = "toggle", label = "Guild", text = "Their guild in «» after the name." })
    end
    local extra = group.extraKeys
    if extra.title then
        local needsTitle = needsAll(needsPlates, offUnless(extra.title, "Title"))
        plate({ key = extra.title, kind = "toggle", label = "Title",
            text = "Their title, such as Innkeeper or Flight Master, on a line under the name between small diamond brackets." })
        plate({ key = group.titleSizeKey, kind = "range", label = "Title size", min = 50, max = 150, step = 5,
            format = percent, needs = needsTitle,
            text = "How big the title and its brackets are next to the name. XIV is 100%, the name's own size. A smaller title moves up to keep the same gap under the name." })
        plate({ key = group.titleColorKey, kind = "choice", label = "Title color", swatches = true, picker = true,
            needs = needsTitle, values = xivColors(xiv.Nameplates.COLORS.npc.core),
            text = "The color of the title and its brackets. XIV keeps the name's color." .. SOFTENED })
    end
    if extra.quests and group.key == "npc" then
        plate({ key = extra.quests, kind = "toggle", label = "Quest markers",
            text = "A quest icon over the name. Its frame shows the kind of quest: a flame ring for dungeon, group and elite quests, a crest with a plus for class quests, and a speech bubble for the rest. Inside it, ! is a quest to take, circling arrows a repeatable one, an arrow the next step of a quest you're on, and a check mark a quest to turn in. Red with a key means you can't yet. Quests to take and to turn in, and class quests, need the QuestieDB addon; without it only next steps show." })
    end
    if extra.quests and group.key == "enemy" then
        plate({ key = extra.quests, kind = "toggle", label = "Quest targets",
            text = "An empty quest frame over enemies your quests still need, shaped by the kind of quest as on quest givers." })
    end
    if extra.count then
        plate({ key = extra.count, kind = "toggle", label = "Quest progress",
            needs = needsAll(needsPlates, offUnless(extra.quests, "Quest targets")),
            text = "XIV+: how far along the quest is, such as 4/10, beside the quest frame." })
    end
    if extra.quests then
        local Q = xiv.Nameplates.QUEST
        local needsQuest = needsAll(needsPlates,
            offUnless(extra.quests, group.key == "npc" and "Quest markers" or "Quest targets"))
        plate({ key = group.questSpotKey, kind = "choice", label = "Quest icon place", values = xiv.Nameplates.QUEST_SPOTS,
            needs = needsQuest,
            text = "Where the quest icon sits. Above the name is XIV's place. It stays there when the name or the HP gauge is hidden." })
        plate({ key = group.questXKey, kind = "range", label = "Quest icon across", min = -Q.nudge, max = Q.nudge, step = 1,
            format = pixels, needs = needsQuest, text = "XIV+: nudges the quest icon right, or left below 0." })
        plate({ key = group.questYKey, kind = "range", label = "Quest icon up", min = -Q.nudge, max = Q.nudge, step = 1,
            format = pixels, needs = needsQuest, text = "XIV+: nudges the quest icon up, or down below 0." })
    end
    for _, category in ipairs(group.colors) do
        local look = PLATE_COLORS[category]
        plate({ key = xiv.Nameplates.COLOR_KEYS[category], kind = "choice", label = look.label, swatches = true,
            picker = true, values = xivColors(xiv.Nameplates.COLORS[category].core),
            text = "The color of their name and HP gauge. XIV keeps the original " .. look.look .. "." .. SOFTENED })
    end
end

add({ key = "platePartyInstance", needs = needsPlates, tab = "players", section = "Party members", kind = "choice",
    label = "In dungeons and raids", apply = function() xiv.InstancePlates.apply() end,
    text = "Inside dungeons and raids the game won't let addons draw plates over the players in your group, so it draws its own there. This picks what it shows, for raid members too.",
    values = {
        { value = "hide", label = "Hidden", text = "No plates over your group or their pets. The party list shows everyone." },
        { value = "names", label = "Names only", text = "The game's plates with just the name, in the nameplates' font (Text font)." },
        { value = "plain", label = "Plain names", text = "No plates; the game writes each player's name over their head instead, as it does your own, in the nameplates' font. A font change reaches these names at your next login." },
        { value = "game", label = "Game's plates", text = "The game's own plates, HP bar and all." },
    } })

local function damageChanged()
    xiv.Damage.changed()
end

local function damageShow()
    xiv.Damage.changed()
    xiv.Damage.preview()
end

local function needsFlyText()
    if xiv.setting("damageNumbers") ~= "ffxiv" then
        return "Only for the XIV Forever numbers."
    end
    return nil
end

local function needsAboutYou()
    local off = needsFlyText()
    if off then
        return off
    end
    if not xiv.setting("damageIncoming") then
        return "Off while Text about you is off."
    end
    return nil
end

local function damage(entry)
    entry.tab = entry.tab or "combat"
    entry.section = entry.section or "Damage numbers"
    entry.needs = entry.needs or needsFlyText
    entry.apply = entry.apply or damageChanged
    return add(entry)
end

local DAMAGE_TIP = " Shows sample text as you change it."

local function damageLogin(entry)
    return xiv.Damage.loginNote(), xiv.Damage.changedSinceLogin(entry.key)
end

add({ key = "damageNumbers", tab = "combat", section = "Damage numbers", kind = "choice", label = "Damage numbers",
    apply = damageChanged, login = damageLogin,
    text = withNote("Damage", "Damage and healing numbers that rise from what you hit. Needs enemy nameplates on."),
    values = {
        { value = "ffxiv", label = "XIV Forever", text = "Shows the XIV Forever numbers." },
        { value = "styled", label = "Styled", text = "The usual numbers in the XIV Forever font. Takes effect after you log back in." },
        { value = "game", label = "Default", text = "Leaves damage numbers as they are." },
    } })
damage({ key = "damageGroups", kind = "choice", label = "In groups", login = damageLogin,
    text = withNote("Damage", "In a group, XIV Forever's numbers can't tell your hits from your party's."),
    values = {
        { value = "game", label = "Default", text = "Only your hits, in the XIV Forever font." },
        { value = "ffxiv", label = "XIV Forever", text = "XIV Forever's numbers, with your party's hits too." },
    } })
damage({ key = "damageHideXP", kind = "toggle", label = "Hide XP over kills", login = damageLogin,
    text = withNote("Damage", "Hides the game's purple XP number over what you kill; the Obtained pop-ups show your experience instead. The game reads this only as you log in, so a change takes effect the next time you log in. It needs Damage numbers and In groups on XIV Forever and enemy nameplates on as you log in, because the game's own numbers over enemies go blank with it. While it's in effect, changes to those wait until you log out, and turning enemy nameplates off leaves no numbers over enemies until then.") })
damage({ key = "damageNames", kind = "toggle", label = "Ability names",
    text = withNote("Damage", "Shows your ability's name before the number.") })
damage({ key = "damageIcon", kind = "choice", label = "Icon",
    text = withNote("Damage", "The small icon before a hit's number."),
    values = {
        { value = "type", label = "Damage type", text = "A sword for physical hits, a wand for magic." },
        { value = "spell", label = "Ability icon", text = "The icon of the ability that hit." },
        { value = "none", label = "None", text = "Just the name and number." },
    } })
damage({ key = "damageIncoming", kind = "toggle", label = "Text about you",
    text = withNote("Damage", "Damage you take, healing you receive and attacks you avoid. The game's own combat text over you is off while this shows.") })
damage({ key = "damageSize", kind = "range", label = "Size", min = 50, max = 200, step = 5, format = xiv.FlyText.sizeText,
    text = "The size of the numbers. Standard, Large and Maximum are the original's three sizes." })
damage({ key = "damageCritSize", kind = "range", label = "Critical hit size", min = 100, max = 200, step = 5,
    format = percent, text = "How big a critical hit is against other hits. 130% is the original." })
damage({ key = "damageCritMark", kind = "toggle", label = "Critical hit mark",
    text = "The ! after a critical hit's number, as in the original." })
damage({ key = "damageColorDealt", kind = "choice", label = "Damage dealt glow", swatches = true, picker = true,
    values = xivColors(xiv.FlyText.LOOKS.dealt.glow),
    text = "The glow around the damage you deal. XIV keeps the original orange." .. SOFTENED })
damage({ key = "damageColorTaken", needs = needsAboutYou, kind = "choice", label = "Damage taken glow",
    swatches = true, picker = true, values = xivColors(xiv.FlyText.LOOKS.taken.glow),
    text = "The glow around the damage you take. XIV keeps the original red." .. SOFTENED })
damage({ key = "damageColorHealed", needs = needsAboutYou, kind = "choice", label = "Healing glow",
    swatches = true, picker = true, values = xivColors(xiv.FlyText.LOOKS.healed.glow),
    text = "The glow around the healing you receive. XIV keeps the original green." .. SOFTENED })
damage({ key = "damageSelfX", needs = needsAboutYou, tab = "hudText", section = "Text about you", kind = "range",
    label = "Horizontal", range = L.fixed("BOTTOM", 1, 10), step = 10, format = pixels, apply = damageShow,
    text = "Where damage you take, healing and attacks you avoid start, from the center of the screen." .. DAMAGE_TIP })
damage({ key = "damageSelfY", needs = needsAboutYou, tab = "hudText", section = "Text about you", kind = "range",
    label = "Vertical", range = L.fixed("BOTTOM", 2, 10), step = 10, format = pixels, apply = damageShow,
    text = "Where damage you take, healing and attacks you avoid start, from the bottom of the screen." .. DAMAGE_TIP })

add({ key = "sleepScene", tab = "appearance", section = "Logging out", kind = "toggle", label = "Sleep to log out",
    text = "In an inn or a city, Log Out and /sleep settle you in for the night first. Press A to log out, or B to wake up." })

local function paramChanged()
    xiv.ParameterBar.changed()
end

local needsParam = offWhileDefault("paramBar", "HP and MP bar")

local function param(entry)
    entry.tab = entry.tab or "params"
    entry.section = "HP and MP"
    entry.needs = entry.needs or needsParam
    entry.apply = entry.apply or paramChanged
    return add(entry)
end

add({ key = "paramBar", tab = "params", section = "HP and MP", kind = "choice", label = "HP and MP bar",
    apply = paramChanged,
    text = "Your HP and MP as gauges with their numbers. While it's on, the default player frame and DaylightUI's are hidden; your pet's frame stays.",
    values = {
        { value = "ffxiv", label = "XIV Forever", text = "Shows the XIV Forever HP and MP bar." },
        { value = "game", label = "Default", text = "Leaves your player frame as it is." },
    } })
param({ key = "paramHpText", kind = "choice", label = "HP shown as", text = "The number under the HP gauge.",
    values = {
        { value = "value", label = "Value", text = "Your HP, as in the original." },
        { value = "percent", label = "Percent", text = "How full the gauge is." },
    } })
param({ key = "paramLabels", kind = "toggle", label = "Labels", text = "HP, MP and TP under each gauge's left end." })
param({ key = "paramValues", kind = "toggle", label = "Numbers", text = "Your HP, MP and TP under each gauge." })
param({ key = "paramFormMana", kind = "toggle", label = "Mana in forms",
    text = "In cat and bear form, druids see a third gauge: their mana beside their energy or rage. Off, they see only the form's." })
param({ key = "paramFormTP", kind = "choice", label = "TP out of forms",
    needs = needsAll(needsParam, offUnless("paramFormMana", "Mana in forms")),
    text = "What a druid's TP gauge does outside cat and bear form. The gauges fade and slide rather than jump.",
    values = {
        { value = "keep", label = "Keep", text = "TP stays, with the energy or rage of your last form. HP, MP and TP never move, like the original's three gauges." },
        { value = "fade", label = "Fade", text = "TP fades out and leaves its space empty, so HP and MP stay where they are." },
        { value = "center", label = "Fade and center", text = "TP fades out and HP and MP slide over to stay centered." },
    } })
param({ key = "paramHpColor", kind = "choice", label = "HP color", swatches = true, picker = true,
    values = classColors("ParameterBar", "HP_SWATCH", "The original green."),
    text = "The color the HP gauge fills with." .. SOFTENED })
param({ key = "paramPowerColors", kind = "choice", label = "MP and TP colors",
    text = "The colors the MP and TP gauges fill with.",
    values = {
        { value = "xiv", label = "XIV", text = "Pink MP and orange TP, as in the original. Rage and energy both show as TP." },
        { value = "game", label = "Game", text = "The game's colors: blue mana, red rage, yellow energy." .. SOFTENED },
    } })
param({ key = "paramShields", kind = "toggle", label = "Shields",
    text = "XIV+: absorb shields such as Power Word: Shield show as a gold stretch past the HP gauge's fill, and a gold line along its top for any part past your max HP." })
param({ key = "paramShieldGold", kind = "toggle", label = "Gold HP with a shield",
    text = "XIV+: your HP number turns gold while a shield is up. The game hides both your HP and the shield from addons, so it can't show them added together." })
param({ key = "paramHeals", kind = "toggle", label = "Incoming heals",
    text = "XIV+: heals on their way show as a pale green stretch past the HP gauge's fill." })
param({ key = "paramCost", kind = "toggle", label = "Spell cost",
    text = "XIV+: while you cast, the MP or TP the spell will use is shaded at the end of the gauge's fill." })
param({ key = "paramRegen", kind = "toggle", label = "Mana regen",
    text = "XIV+: after a spell that costs mana, a light crosses the MP gauge over the 5 seconds until your Spirit regen comes back. Another spell starts it over." })
param({ key = "paramLength", kind = "range", label = "Gauge length", min = 100, max = 200, step = 5, format = percent,
    text = "How long each gauge is. The numbers stay centered under them." })
param({ key = "paramGap", kind = "range", label = "Gauge gap", min = 0, max = 80, step = 1, format = pixels,
    text = "XIV+: space between the gauges, at 1080 lines. 0 sets them side by side, as in the original." })
param({ key = "paramFade", kind = "choice", label = "Fade out of fights",
    text = "XIV+: the bar fades while you're out of a fight, and comes back at once when one starts.",
    values = {
        { value = "never", label = "Off", text = "The bar never fades, as in the original." },
        { value = "idle", label = "Out of fights", text = "Fades whenever you're out of a fight." },
        { value = "full", label = "At full HP and MP", text = "Out of a fight, the bar fades once your HP and MP are both full, and comes back as soon as either drops. Without mana, full HP is enough." },
    } })
param({ key = "paramFaded", kind = "range", label = "Faded transparency", min = 5, max = 100, step = 5, format = plain,
    needs = needsAll(needsParam, function()
        if xiv.setting("paramFade") == "never" then
            return "Off while Fade out of fights is Off."
        end
        return nil
    end),
    text = "How see-through the bar gets when it fades. 100 is invisible. It stacks on the bar's Transparency under HUD Layout." })
placeRows(param, { tab = "hudCharacter", apply = paramChanged }, "param", "the HP and MP bar", 10, 2)
param({ key = "paramScale", tab = "hudCharacter", kind = "range", label = "Element Size", min = 50, max = 200, step = 5,
    format = percent, text = "The bar's size." })
param({ key = "paramAlpha", tab = "hudCharacter", kind = "range", label = "Transparency", min = 0, max = 100, step = 1,
    format = plain, text = "How see-through the bar is. 100 is invisible." })

local function expChanged()
    xiv.ExpBar.changed()
end

local needsExp = offWhileDefault("expBar", "EXP bar")

local function exp(entry)
    entry.tab = entry.tab or "params"
    entry.section = "EXP bar"
    entry.needs = needsExp
    entry.apply = entry.apply or expChanged
    return add(entry)
end

add({ key = "expBar", tab = "params", section = "EXP bar", kind = "choice", label = "EXP bar", apply = expChanged,
    text = "A thin bar with your class, level and EXP. While it's on, the default XP and reputation bars are hidden.",
    values = {
        { value = "ffxiv", label = "XIV Forever", text = "Shows the XIV Forever EXP bar." },
        { value = "game", label = "Default", text = "Leaves your XP bar as it is." },
    } })
exp({ key = "expText", kind = "toggle", label = "Class, level and EXP", text = "The line of text under the bar." })
exp({ key = "expRested", kind = "toggle", label = "Rested bonus",
    text = "A teal stretch past your EXP, as far as your rested bonus reaches." })
exp({ key = "expGains", kind = "toggle", label = "EXP gains",
    text = "XIV+: each EXP gain lights up for a moment before the fill grows into it, with the same timing as a heal on the HP bar." })
exp({ key = "expQuests", kind = "toggle", label = "Finished quests",
    text = "XIV+: the EXP from quests you've finished but not handed in, as a gold stretch past your EXP. The rested bonus starts after it." })
exp({ key = "expRepFlash", kind = "toggle", label = "Reputation gains",
    text = "XIV+: when you gain reputation, the bar shows that faction for 4 seconds: its name, your standing and how far into it you are, in the standing's color." })
exp({ key = "expAtMax", kind = "choice", label = "At max level", text = "What the bar does once you can't earn more EXP.",
    values = {
        { value = "show", label = "Show", text = "An empty bar reading EXP -/-, as in the original." },
        { value = "hide", label = "Hide", text = "The bar goes away." },
    } })
exp({ key = "expLength", kind = "range", label = "Bar length", min = 50, max = 200, step = 5, format = percent,
    text = "How long the bar is." })
placeRows(exp, { tab = "hudCharacter", apply = expChanged }, "exp", "the EXP bar", 10, 2)
exp({ key = "expScale", tab = "hudCharacter", kind = "range", label = "Element Size", min = 50, max = 200, step = 5,
    format = percent, text = "The bar's size." })
exp({ key = "expAlpha", tab = "hudCharacter", kind = "range", label = "Transparency", min = 0, max = 100, step = 1,
    format = plain, text = "How see-through the bar is. 100 is invisible." })

local function restedChanged()
    xiv.Rested.refresh()
end

local function restedShow()
    xiv.Rested.preview()
end

local RESTED_TIP = " Shows it for a few seconds as you change it."

add({ key = "restedMoon", tab = "params", section = "Rested marker", kind = "toggle", label = "Rested moon",
    apply = restedChanged,
    text = "A crescent moon while you're resting in an inn or city." })
add({ key = "restedSize", tab = "hudCharacter", section = "Rested marker", kind = "range", label = "Element Size", min = 50,
    max = 200, step = 5, format = percent, apply = restedShow,
    text = "The moon's size. While the EXP bar is on, it also grows with the bar's Element Size." .. RESTED_TIP })
local function restedOnBar()
    if xiv.setting("expBar") == "ffxiv" then
        return "Off while the EXP bar is on: the moon sits at its right end."
    end
    return nil
end

placeRows(add, { tab = "hudCharacter", section = "Rested marker", apply = restedShow, needs = restedOnBar, tip = RESTED_TIP },
    "rested", "the moon", 10, 10)

local function castBarChanged()
    xiv.CastBar.changed()
end

local function castBarShow()
    xiv.CastBar.changed()
    xiv.CastBar.preview()
end

local needsCastBar = offWhileDefault("castBar", "Cast bar")

local function cast(entry)
    entry.tab = entry.tab or "combat"
    entry.section = "Cast bar"
    entry.needs = needsCastBar
    entry.apply = entry.apply or castBarChanged
    return add(entry)
end

local CAST_TIP = " Plays a sample cast as you change it."

add({ key = "castBar", tab = "combat", section = "Cast bar", kind = "choice", label = "Cast bar",
    apply = castBarChanged,
    text = withNote("CastBar", "Your casts, with the spell's icon, name and time left."),
    values = {
        { value = "ffxiv", label = "XIV Forever", text = "Shows the XIV Forever cast bar." },
        { value = "game", label = "Default", text = "Leaves your cast bar as it is." },
    } })
cast({ key = "castBarIcon", kind = "toggle", label = "Spell icon", text = "The spell's icon, left of the bar." })
cast({ key = "castBarName", kind = "toggle", label = "Spell name", text = "The spell's name, above the bar." })
cast({ key = "castBarLabel", kind = "toggle", label = "CASTING", text = "The CASTING label under the bar's left end." })
cast({ key = "castBarTimer", kind = "toggle", label = "Time left", text = "The time left, under the bar's right end." })
cast({ key = "castBarInterrupt", kind = "toggle", label = "INTERRUPTED",
    text = "Flashes INTERRUPTED when a cast is cut off." })
cast({ key = "castBarColor", kind = "choice", label = "Bar color", swatches = true, picker = true, values = classColors("CastBar", "FILL_COLOR", "The original pink."),
    text = "The color the bar fills with. XIV keeps the original pink, and Class takes your class's color." .. SOFTENED })
cast({ key = "castBarLength", kind = "range", label = "Bar length", min = 100, max = 250, step = 5, format = percent,
    text = "How long the bar is. The time left keeps to its right end." })
placeRows(cast, { tab = "hudCharacter", apply = castBarShow, tip = CAST_TIP }, "castBar", "the cast bar", 10, 10)
cast({ key = "castBarScale", tab = "hudCharacter", kind = "range", label = "Element Size", min = 50, max = 200, step = 5,
    format = percent, apply = castBarShow, text = "The bar's size." .. CAST_TIP })
cast({ key = "castBarAlpha", tab = "hudCharacter", kind = "range", label = "Transparency", min = 0, max = 100, step = 1,
    format = plain, apply = castBarShow, text = "How see-through the bar is. 100 is invisible." .. CAST_TIP })

do
    local function jobGaugeChanged()
        xiv.JobGauge.changed()
    end

    local function jobGaugeShow()
        xiv.JobGauge.preview()
    end

    local function comboClass()
        local _, class = UnitClass("player")
        if not xiv.JobGauge.owned(class) then
            return "Only rogues and druids have combo points."
        end
        return nil
    end

    local needsJobGauge = needsAll(comboClass, offUnless("jobGauge", "the job gauge"))

    local function job(entry)
        entry.tab = entry.tab or "combat"
        entry.section = entry.section or "Job gauge"
        entry.needs = entry.needs or needsJobGauge
        entry.apply = entry.apply or jobGaugeShow
        return add(entry)
    end

    local JOB_TIP = " Shows it for a few seconds as you change it."

    local function comboSoundPreview(value)
        xiv.Sounds.preview(xiv.JobGauge.chimeKey(value))
    end

    local function comboAlignOnPlate()
        if xiv.setting("comboPlateLook") == xiv.JobGauge.LIMIT then
            return "Off while Look is Limit Break bar: the bar spans the gauge."
        end
        return nil
    end

    local function plainLook(key)
        return function()
            if xiv.setting(key) ~= xiv.JobGauge.PLAIN then
                return "Off unless Look is Plain bar."
            end
            return nil
        end
    end

    local COMBO_PIPS = {
        { value = "pips", label = "Same as Pips", text = "The shape the Pips setting picks." },
        { value = "chevron", label = "Chevrons", text = "Monk's gold chevrons." },
        { value = "diamond", label = "Diamonds", text = "Ninja's gold diamonds." },
        { value = "circle", label = "Circles", text = "Gold rings holding glass orbs, from Monk's Beast Chakra gauge." },
    }

    local COMBO_BARS = {
        { value = "limit", label = "Limit Break bar",
            text = "A Limit Break bar split in five, as wide as the HP gauge above it. Lit cells pulse, and it flashes white as you spend points." },
        { value = "plain", label = "Plain bar",
            text = "A bar like the HP gauge above it, split in five, in the style's color. Width sets how much of the gauge it spans. Lit cells pulse, and it flashes white as you spend points." },
    }

    local function comboLooks(withBars)
        local list = {}
        for _, value in ipairs(COMBO_PIPS) do
            list[#list + 1] = value
        end
        if withBars then
            for _, value in ipairs(COMBO_BARS) do
                list[#list + 1] = value
            end
        end
        return list
    end

    local COMBO_SIZE = " With pips, 100% is the simple gauge's size. With Limit Break bar, it sets the bar's height; 100% is the Limit Break gauge's height. With Plain bar, it sets how thick the bar is; 100% is the HP gauge's thickness."

    local COMBO_SOUNDS = {
        { value = "none", label = "Silent" },
        { value = "gaugeChime", label = "Gauge Chime", text = "The older job gauge chime." },
        { value = "gaugeFull", label = "Gauge Full", text = "The newer chime that plays as a job gauge fills." },
        { value = "lbCharged", label = "Limit Break Charged", text = "The sound as a Limit Break bar fills." },
        { value = "lbUnlocked", label = "Limit Break Unlocked" },
        { value = "lbActivated", label = "Limit Break Activated" },
    }

    local function comboSounds(...)
        local list = { ... }
        for _, value in ipairs(COMBO_SOUNDS) do
            list[#list + 1] = value
        end
        return list
    end

    local function comboParamOn()
        if xiv.setting("comboParam") == "off" then
            return "Off until By the TP gauge is Under or Right."
        end
        return nil
    end

    job({ key = "jobGauge", kind = "toggle", label = "Job gauge", needs = comboClass, apply = jobGaugeChanged,
        text = "Your combo points as a job gauge. Rogues always have it; druids have it in cat form. It shows the points on your target." })
    job({ key = "jobGaugeStyle", kind = "choice", label = "Style", needs = comboClass,
        text = "Which job's gauge your combo points take. It also sets the color of the simple pips and of the XIV+ points on the target bar, nameplate and TP gauge." .. JOB_TIP,
        values = {
            { value = "class", label = "By class", text = "Ninja's kunai for rogues, Monk's chakra for druids." },
            { value = "monk", label = "Monk", text = "Five chakra orbs in a tiger's head. Yellow pips in simple mode." },
            { value = "ninja", label = "Ninja", text = "Five kunai over a purple swirl. Purple pips in simple mode." },
        } })
    job({ key = "jobGaugeMode", kind = "choice", label = "Display", text = "How the job gauge looks." .. JOB_TIP,
        values = {
            { value = "normal", label = "Normal", text = "The job's full gauge art." },
            { value = "simple", label = "Simple", text = "A plain row of pips that shows the same points." },
        } })
    job({ key = "jobGaugePips", kind = "choice", label = "Pips", needs = comboClass,
        text = "The pips' shape in simple mode, and wherever an XIV+ Look is Same as Pips. Their color follows Style." .. JOB_TIP,
        values = {
            { value = "style", label = "By style", text = "Chevrons for Monk, diamonds for Ninja." },
            { value = "chevron", label = "Chevrons", text = "Monk's gold chevrons." },
            { value = "diamond", label = "Diamonds", text = "Ninja's gold diamonds." },
            { value = "circle", label = "Circles", text = "XIV+: gold rings holding glass orbs, from Monk's Beast Chakra gauge." },
        } })
    job({ key = "comboSound", kind = "choice", label = "Sound at 5 points", needs = comboClass, apply = comboSoundPreview,
        preview = comboSoundPreview, picker = true,
        text = "The sound as your combo points reach 5. It follows Sound Settings' Sounds switch.",
        values = comboSounds({ value = "style", label = "By style",
            text = "Monk's chime, as its Chakra gauge chimes at 5. Silent for Ninja, as Kazematoi is." }) })
    job({ key = "comboPointSound", kind = "choice", label = "Sound per point", needs = comboClass, apply = soundPreview,
        preview = soundPreview, picker = true,
        text = "XIV+: the sound as you gain each combo point. At 5, Sound at 5 points plays instead unless it's Silent. Limit Break Charged is what a Limit Break bar plays as each bar fills. It follows Sound Settings' Sounds switch.",
        values = comboSounds() })

    local onTargetBar = needsAll(comboClass, offUnless("comboTarget", "On the target bar"))
    job({ key = "comboTarget", section = "Target bar points", kind = "toggle", label = "On the target bar",
        apply = jobGaugeChanged, needs = needsAll(comboClass, offWhileDefault("targetBar", "Target bar")),
        text = "XIV+: your combo points under the target bar's HP gauge. The target's statuses move down to make room." })
    job({ key = "comboTargetLook", section = "Target bar points", kind = "choice", label = "Look", apply = jobGaugeChanged,
        needs = onTargetBar, text = "XIV+: how the points under the target bar look.", values = comboLooks(true) })
    job({ key = "comboTargetSize", section = "Target bar points", kind = "range", label = "Size", min = 25, max = 150,
        step = 5, format = percent, apply = jobGaugeChanged, needs = onTargetBar,
        text = "XIV+: how big the points under the target bar are." .. COMBO_SIZE })
    job({ key = "comboTargetGap", section = "Target bar points", kind = "range", label = "Gap", min = 0, max = 20, step = 1,
        format = pixels, apply = jobGaugeChanged, needs = onTargetBar,
        text = "XIV+: the space between the target bar's HP gauge and the points." })
    job({ key = "comboTargetWidth", section = "Target bar points", kind = "range", label = "Width", min = 20, max = 100,
        step = 5, format = percent, apply = jobGaugeChanged, needs = needsAll(onTargetBar, plainLook("comboTargetLook")),
        text = "XIV+: how much of the target bar's HP gauge the Plain bar spans, starting from its left end. 100% is the whole gauge." })

    local onNameplate = needsAll(comboClass, offUnless("comboPlate", "On the nameplate"))
    job({ key = "comboPlate", section = "Nameplate points", kind = "toggle", label = "On the nameplate",
        apply = jobGaugeChanged, needs = needsAll(comboClass, offWhileDefault("nameplates", "Nameplates")),
        text = "XIV+: your combo points under your target's HP gauge on its nameplate. They fade and hide with the HP gauge." })
    job({ key = "comboPlateLook", section = "Nameplate points", kind = "choice", label = "Look", apply = jobGaugeChanged,
        needs = onNameplate, text = "XIV+: how the points on the nameplate look.", values = comboLooks(true) })
    job({ key = "comboPlateSize", section = "Nameplate points", kind = "range", label = "Size", min = 25, max = 150,
        step = 5, format = percent, apply = jobGaugeChanged, needs = onNameplate,
        text = "XIV+: how big the points on the nameplate are, before the nameplate's own scale." .. COMBO_SIZE })
    job({ key = "comboPlateGap", section = "Nameplate points", kind = "range", label = "Gap", min = 0, max = 20, step = 1,
        format = pixels, apply = jobGaugeChanged, needs = onNameplate,
        text = "XIV+: the space between the nameplate's HP gauge and the points, before the nameplate's own scale." })
    job({ key = "comboPlateWidth", section = "Nameplate points", kind = "range", label = "Width", min = 20, max = 100,
        step = 5, format = percent, apply = jobGaugeChanged, needs = needsAll(onNameplate, plainLook("comboPlateLook")),
        text = "XIV+: how much of the nameplate's HP gauge the Plain bar spans. Alignment sets which end it starts from. 100% is the whole gauge." })
    job({ key = "comboPlateAlign", section = "Nameplate points", kind = "choice", label = "Alignment",
        apply = jobGaugeChanged, needs = needsAll(onNameplate, comboAlignOnPlate),
        text = "XIV+: where the pips, or a Plain bar narrower than the gauge, sit under the nameplate's HP gauge.",
        values = {
            { value = "left", label = "Left", text = "The points line up with the gauge's left end." },
            { value = "center", label = "Center", text = "The points are centered under the gauge." },
            { value = "right", label = "Right", text = "The points line up with the gauge's right end." },
        } })

    job({ key = "comboParam", section = "TP gauge points", kind = "choice", label = "By the TP gauge",
        apply = jobGaugeChanged, needs = needsAll(comboClass, offWhileDefault("paramBar", "HP and MP bar")),
        text = "XIV+: a row of pips with your TP gauge, as a dancer's feathers sit with its Esprit gauge.",
        values = {
            { value = "off", label = "Off", text = "No pips by the TP gauge." },
            { value = "under", label = "Under", text = "Under the gauge after the TP label, with the number moved to the gauge's right end." },
            { value = "right", label = "Right", text = "Past the gauge's right end." },
        } })
    job({ key = "comboParamLook", section = "TP gauge points", kind = "choice", label = "Look", apply = jobGaugeChanged,
        needs = needsAll(comboClass, comboParamOn), text = "XIV+: the pips' shape by the TP gauge.",
        values = comboLooks(false) })
    job({ key = "comboParamSize", section = "TP gauge points", kind = "range", label = "Size", min = 25, max = 150,
        step = 5, format = percent, apply = jobGaugeChanged, needs = needsAll(comboClass, comboParamOn),
        text = "XIV+: how big the pips by the TP gauge are. 100% is the simple gauge's size." })
    placeRows(job, { tab = "hudCharacter", apply = jobGaugeShow, tip = JOB_TIP }, "jobGauge", "the job gauge", 10, 10)
    job({ key = "jobGaugeScale", tab = "hudCharacter", kind = "range", label = "Element Size", min = 50, max = 200, step = 5,
        format = percent, text = "The gauge's size." .. JOB_TIP })
    job({ key = "jobGaugeAlpha", tab = "hudCharacter", kind = "range", label = "Transparency", min = 0, max = 100, step = 1,
        format = plain, text = "How see-through the gauge is. 100 is invisible." .. JOB_TIP })
end

add({ key = "windowCursor", tab = "appearance", section = "Windows", kind = "choice", label = "Window cursor",
    sample = cursorSample, apply = function()
        xiv.WindowCursor.paint()
    end,
    text = "The cursor you move with the D-pad in windows and menus.",
    values = {
        { value = "ffxiv", label = "XIV Forever", text = "A pointing hand, with the cursor sound as it moves." },
        { value = "game", label = "Default", text = "The default arrow, without a sound." },
    } })
add({ key = "contextMenus", tab = "appearance", section = "Windows", kind = "choice", label = "Context menus",
    text = "The menus that open on a target, a party member, a name in chat, the minimap and drop-down lists. A change shows the next time a menu opens.",
    values = {
        { value = "ffxiv", label = "XIV Forever", text = "A grey box with warm white entries and a dark band on the one you're on." },
        { value = "game", label = "Default", text = "The game's own menus." },
    } })
add({ key = "settingsColumn", tab = "appearance", section = "Windows", kind = "choice", label = "Settings sections",
    text = "How the column of sections down the left of this window looks.",
    values = {
        { value = "icons", label = "Icons", text = "An icon for each section, as in the original. The name of the one you're on shows above it." },
        { value = "names", label = "Icons and names", text = "XIV+: each icon has its section's name beside it." },
    } })

local SCREEN_TIP = " Shows a sample banner as you change it."
local ZONE_TIP = " Shows your zone's title as you change it."

add({ key = "banners", tab = "banners", section = "General", kind = "toggle", label = "Banners",
    text = "Turn off to go back to the usual banners.", apply = bannersChanged })
add({ key = "bannerQuestAccept", tab = "banners", section = "Moments", kind = "choice", label = "Quest accepted",
    values = BANNER_PLAIN, apply = bannersChanged, sample = bannerSample("questAccept"),
    text = bannerText("questAccept", "A gold banner when you accept a quest.") })
add({ key = "bannerQuestComplete", tab = "banners", section = "Moments", kind = "choice", label = "Quest turned in",
    values = BANNER_PLAIN, apply = bannersChanged, sample = bannerSample("questComplete"),
    text = bannerText("questComplete", "A gold banner when you turn in a quest.") })
add({ key = "bannerLevelUp", tab = "banners", section = "Moments", kind = "choice", label = "Level up",
    values = BANNER_GAME, apply = bannersChanged, sample = bannerSample("levelUp"),
    text = bannerText("levelUp", "A gold Level Up! banner.") })
add({ key = "bannerZone", tab = "banners", section = "Moments", kind = "choice", label = "New zone",
    values = BANNER_GAME, apply = bannersChanged, sample = bannerSample("zone"),
    text = bannerText("zone", "A carved gold title as you enter a new zone.") })
add({ key = "bannerArea", tab = "banners", section = "Moments", kind = "choice", label = "New area",
    values = BANNER_GAME, apply = bannersChanged, sample = bannerSample("area"),
    text = bannerText("area", "A smaller title as you reach a named place, such as a town.") })
add({ key = "bannerDutyStart", tab = "banners", section = "Moments", kind = "choice", label = "Duty commenced",
    values = BANNER_PLAIN, apply = bannersChanged, sample = bannerSample("dutyStart"),
    text = bannerText("dutyStart", "A banner as you enter a dungeon or raid. Shows once per run.") })
add({ key = "bannerDutyComplete", tab = "banners", section = "Moments", kind = "choice", label = "Duty complete",
    values = BANNER_PLAIN, apply = bannersChanged, sample = bannerSample("dutyComplete"),
    text = bannerText("dutyComplete", "A banner when you defeat the last boss of a dungeon or raid.") })
add({ key = "bannerDutyFailed", tab = "banners", section = "Moments", kind = "choice", label = "Duty failed",
    values = BANNER_PLAIN, apply = bannersChanged, sample = bannerSample("dutyFailed"),
    text = bannerText("dutyFailed", "A banner when your group wipes on a boss.") })
add({ key = "bannerY", tab = "hudText", section = "Banners", kind = "range", label = "Height", min = 5, max = 90,
    step = 1, format = fromTop, apply = bannerShow("questAccept"),
    text = "How far down the screen the banners sit." .. SCREEN_TIP })
add({ key = "bannerSize", tab = "hudText", section = "Banners", kind = "range", label = "Element Size", min = 40, max = 200,
    step = 5, format = percent, apply = bannerShow("questAccept"), readOnShow = true,
    text = "The banners' size." .. SCREEN_TIP })
add({ key = "bannerHold", tab = "banners", section = "Banners", kind = "range", label = "Time shown", min = 1,
    max = 10, step = 0.5, format = holdSeconds, apply = bannerShow("questAccept"),
    text = "How long each banner stays before it fades." .. SCREEN_TIP })
add({ key = "bannerDetail", tab = "banners", section = "Banners", kind = "toggle", label = "Quest name and level",
    text = "Shows the quest name or your new level under the banner." })
add({ key = "bannerZoneY", tab = "hudText", section = "Zone title", kind = "range", label = "Height", min = 5,
    max = 90, step = 1, format = fromTop, apply = bannerShow("zone"),
    text = "How far down the screen the zone title sits." .. ZONE_TIP })
add({ key = "bannerZoneSize", tab = "hudText", section = "Zone title", kind = "range", label = "Element Size", min = 40,
    max = 200, step = 5, format = percent, apply = bannerShow("zone"), readOnShow = true,
    text = "The zone title's size." .. ZONE_TIP })
add({ key = "bannerZoneHold", tab = "banners", section = "Zone title", kind = "range", label = "Time shown",
    min = 1, max = 10, step = 0.5, format = holdSeconds, apply = bannerShow("zone"),
    text = "How long the zone title stays before it fades." .. ZONE_TIP })
add({ key = "bannerRegion", tab = "banners", section = "Zone title", kind = "toggle", label = "Continent",
    text = "Shows the continent above the zone name." })
add({ key = "bannerZoneSub", tab = "banners", section = "Zone title", kind = "toggle", label = "Area under the name",
    text = "Shows where you arrived, such as a town, under the zone name." })
add({ key = "bannerPvP", tab = "banners", section = "Zone title", kind = "toggle", label = "PvP status",
    text = "Shows the PvP status, such as Contested Territory, under the title." })
add({ key = "bannerZoneColor", tab = "banners", section = "Zone title", kind = "choice", label = "Color",
    text = "The color of the zone title.",
    values = {
        { value = "gold", label = "Gold", text = "Always gold." },
        { value = "pvp", label = "By PvP status", text = "Blue in sanctuaries, green in friendly lands, red in enemy lands and orange where contested." },
    } })
add({ key = "bannerFont", tab = "banners", section = "Zone title", kind = "choice", label = "Font",
    values = bannerFonts, picker = true,
    text = "The font for the zone title and quest name." })

local function countdownChanged()
    xiv.Countdown.changed()
end

local function countdownShow()
    xiv.Countdown.preview()
end

local COUNTDOWN_TIP = " Plays a sample countdown as you change it."

add({ key = "countdown", tab = "banners", section = "Countdown", kind = "choice", label = "Pull countdown",
    values = BANNER_GAME, apply = countdownChanged,
    text = withNote("Countdown", "A big gold countdown when someone in your group starts a pull timer.") })
add({ key = "countdownY", tab = "hudText", section = "Countdown", kind = "range", label = "Height", min = 5, max = 90,
    step = 1, format = fromTop, apply = countdownShow,
    text = "How far down the screen the countdown sits." .. COUNTDOWN_TIP })
add({ key = "countdownSize", tab = "hudText", section = "Countdown", kind = "range", label = "Element Size", min = 40,
    max = 200, step = 5, format = percent, apply = countdownShow, readOnShow = true,
    text = "The countdown's size." .. COUNTDOWN_TIP })
add({ key = "countdownMessages", tab = "banners", section = "Countdown", kind = "toggle", label = "Battle commencing notices",
    text = "Shows Battle commencing notices at 20, 15, 10 and 5 seconds." })

local function obtainedChanged()
    xiv.Obtained.changed()
end

local function obtainedShow()
    xiv.Obtained.changed()
    if xiv.setting("obtained") == "ffxiv" then
        xiv.Obtained.preview()
    end
end

local OBTAINED_TIP = " Shows a sample as you change it."

add({ key = "obtained", tab = "banners", section = "Obtained pop-ups", kind = "choice", label = "Obtained pop-ups",
    apply = obtainedChanged,
    text = withNote("Obtained", "Items, money and experience appear beside your character as you get them."),
    values = {
        { value = "ffxiv", label = "XIV Forever", text = "Shows the XIV Forever pop-ups." },
        { value = "game", label = "Default", text = "Leaves loot to chat or your loot feed." },
    } })
add({ key = "obtainedItems", tab = "banners", section = "Obtained pop-ups", kind = "toggle", label = "Items",
    apply = obtainedChanged, text = "Items you loot, create, buy or get from a quest." })
add({ key = "obtainedMoney", tab = "banners", section = "Obtained pop-ups", kind = "toggle", label = "Money",
    apply = obtainedChanged, text = "Coins you loot, your share of a group's loot, and quest rewards." })
add({ key = "obtainedXP", tab = "banners", section = "Obtained pop-ups", kind = "toggle", label = "Experience",
    apply = obtainedChanged,
    text = "Experience you earn, with any rested bonus." })
add({ key = "obtainedQuality", tab = "banners", section = "Obtained pop-ups", kind = "choice",
    label = "Lowest item quality", apply = obtainedChanged, text = "Items below this quality don't show.",
    values = {
        { value = 0, label = "Poor", text = "Everything, gray items too." },
        { value = 1, label = "Common", text = "White items and up." },
        { value = 2, label = "Uncommon", text = "Green items and up." },
        { value = 3, label = "Rare", text = "Blue items and up." },
        { value = 4, label = "Epic", text = "Purple items and up." },
    } })
add({ key = "obtainedSize", tab = "hudText", section = "Obtained pop-ups", kind = "range", label = "Element Size", min = 50,
    max = 200, step = 5, format = percent, apply = obtainedShow,
    text = "The text's size." .. OBTAINED_TIP })
add({ key = "obtainedX", tab = "hudText", section = "Obtained pop-ups", kind = "range", label = "Across",
    range = L.fixed("CENTER", 1, 10), step = 10, format = pixels, apply = obtainedShow,
    text = "Distance from the center of the screen." .. OBTAINED_TIP })
add({ key = "obtainedY", tab = "hudText", section = "Obtained pop-ups", kind = "range", label = "Up",
    range = L.fixed("CENTER", 2, 10), step = 10, format = pixels, apply = obtainedShow,
    text = "How far above the center of the screen the pop-ups start." .. OBTAINED_TIP })
placeRows(add, { tab = "hudText", section = "Control Guide", needs = needsGuide, apply = guideShow, tip = GUIDE_TIP },
    "guide", "the control guide", 2, 2)
add({ key = "guideScale", needs = needsGuide, tab = "hudText", section = "Control Guide", kind = "range",
    label = "Element Size", min = 50, max = 200, step = 5, format = percent, apply = guideShow,
    text = "Size of the control guide." .. GUIDE_TIP })
add({ key = "guideAlpha", needs = needsGuide, tab = "hudText", section = "Control Guide", kind = "range",
    label = "Transparency", min = 0, max = 100, step = 1, format = plain, apply = guideShow,
    text = "How see-through the guide is. 100 is invisible." })

add({ key = "sounds", tab = "sounds", section = "General", kind = "toggle", label = "Sounds",
    text = "Turn off to go back to the usual sounds.", apply = mutesChanged })
add({ key = "soundsMenus", tab = "sounds", section = "General", kind = "toggle", label = "Menu sounds",
    text = "Sounds as you move, choose and go back in XIV Forever's menus." })
local function poolValues(...)
    local pools = {}
    for _, pool in ipairs({ ... }) do
        pools[pool] = true
    end
    return function()
        local list = { { value = "none", label = "Silent" } }
        for _, sound in ipairs(xiv.SOUNDS) do
            if pools[sound.pool] then
                list[#list + 1] = { value = sound.key, label = sound.label }
            end
        end
        return list
    end
end

add({ key = "soundCursor", tab = "sounds", section = "General", kind = "choice", label = "Cursor sound",
    values = poolValues("cursor"), apply = soundPreview, preview = soundPreview, picker = true,
    text = "The sound as the cursor moves or a value changes." })
add({ key = "soundAccept", tab = "sounds", section = "General", kind = "choice", label = "Accept sound",
    values = poolValues("short", "cursor"), apply = soundPreview, preview = soundPreview, picker = true,
    text = "The sound when you choose something." })
add({ key = "soundBack", tab = "sounds", section = "General", kind = "choice", label = "Back sound",
    values = poolValues("short", "cursor"), apply = soundPreview, preview = soundPreview, picker = true,
    text = "The sound when you go back or cancel." })
add({ key = "soundBlocked", tab = "sounds", section = "General", kind = "choice", label = "Blocked sound",
    values = poolValues("short", "cursor"), apply = soundPreview, preview = soundPreview, picker = true,
    text = "The sound when a press does nothing, such as at the end of a list." })
add({ key = "soundSwitch", tab = "sounds", section = "General", kind = "choice", label = "Switch sound",
    values = poolValues("short", "cursor"), apply = soundPreview, preview = soundPreview, picker = true,
    text = "The sound when a tab changes, and each time HUD Select puts the cursor on the Duty List or takes it off." })
add({ key = "soundLeave", tab = "sounds", section = "General", kind = "choice", label = "Leave sound",
    values = poolValues("short", "cursor"), apply = soundPreview, preview = soundPreview, picker = true,
    text = "The sound when B takes the cursor off the Duty List." })

local function musicChanged()
    xiv.Music.changed()
end

local function musicPreview(value)
    xiv.Music.preview(value)
end

local function musicText()
    local music = xiv.Music
    local text = "Plays XIV music in towns, fields, dungeons and fights. Turn off for the usual music."
    if not music.installed() then
        return text .. " Needs XIV Forever Music, a pack you build once from your own copy of XIV with the XIV Forever"
            .. " Music Importer. The steps are in MUSIC.md at github.com/waldnercharles/XIVForever."
    end
    local missing = music.missing()
    if missing > 0 then
        return text .. " " .. missing .. " tracks are missing from XIV Forever Music. Run the XIV Forever Music Importer"
            .. " again to add them."
    end
    return text
end

local function hour(value)
    return string.format("%d:00", value)
end

local function fadeSeconds(value)
    return string.format("%.1f s", value)
end

local function placeText(record)
    return "The place whose music plays in " .. record.name
        .. ". Its day, night, battle and boss music follow on their own. Mount and inn music still play over it."
end

local function addPlaces(section, list)
    local sorted = {}
    for _, record in ipairs(list) do
        if not record.alias then
            sorted[#sorted + 1] = record
        end
    end
    table.sort(sorted, function(a, b)
        return a.name < b.name
    end)
    for _, record in ipairs(sorted) do
        add({ key = record.key, tab = "music", section = section, kind = "choice", label = record.name,
            menuOnly = true, values = xiv.Music.values, preview = musicPreview, picker = true, apply = musicChanged,
            text = placeText(record) })
    end
end

add({ key = "music", tab = "music", section = "Music", kind = "toggle", label = "XIV music", apply = musicChanged,
    text = musicText })
add({ key = "musicBattle", tab = "music", section = "Music", kind = "toggle", label = "Battle music",
    apply = musicChanged, text = "Switches to the place's battle music while you fight, and its boss music in boss fights." })
add({ key = "musicMount", tab = "music", section = "Music", kind = "toggle", label = "Mount music",
    apply = musicChanged, text = "Plays the mount theme while you ride outside towns and dungeons." })
add({ key = "musicFade", tab = "music", section = "Music", kind = "range", label = "Fade out", min = 0, max = 5,
    step = 0.5, format = fadeSeconds, apply = musicChanged,
    text = "How long the music takes to fade out when it changes, such as when you cross into another zone or a fight ends. Battle music always cuts in quickly." })
add({ key = "musicNightFrom", tab = "music", section = "Music", kind = "range", label = "Night from", min = 0, max = 23,
    step = 1, format = hour, apply = musicChanged,
    text = "When places with night music change to it, by the server's clock." })
add({ key = "musicNightUntil", tab = "music", section = "Music", kind = "range", label = "Night until", min = 0,
    max = 23, step = 1, format = hour, apply = musicChanged,
    text = "When places change back to their day music, by the server's clock." })
xiv.Music.row = add({ tab = "music", section = "Where you are", kind = "choice", label = "This zone", menuOnly = true,
    values = xiv.Music.values, preview = musicPreview, picker = true, apply = musicChanged,
    text = "The place whose music plays where you are now. This changes the same setting as this zone's or dungeon's row below. Left and right jump between regions and duty types." })
addPlaces("Zones", xiv.Music.ZONES)
addPlaces("Dungeons", xiv.Music.DUNGEONS)
addPlaces("Raids", xiv.Music.RAIDS)

schema.WINDOW_SOUNDS = {
    { value = "ffxiv", label = "XIV Forever", text = "Uses the Window opens and Window closes sounds above." },
    { value = "game", label = "Default", text = "The usual sound for these windows." },
    { value = "none", label = "Silent", text = "No sound for these windows." },
}

add({ key = "menuEntries", needs = needsMenuGuard, tab = "other", section = "XIV Forever Menus", kind = "toggle",
    label = "Hide other addons' menu entries.",
    apply = function()
        xiv.Addons.holdMenus()
    end,
    text = "An entry another addon adds to a game menu, such as a player's menu, stops the controller from moving through that menu. They're hidden only while you play with a controller." })
add({ key = "xhbMasque", tab = "display", section = "Masque", kind = "toggle", label = "Let Masque skin the slots.",
    apply = viewChanged,
    text = "A Masque skin replaces the slot frames. Takes effect after a reload." })
add({ id = "resetAll", tab = "other", section = "Reset", kind = "action", label = "Reset all settings", button = "Reset",
    ask = "Put every XIV Forever setting back to its default and reload the interface? Your cross hotbar slots stay.",
    run = function()
        xiv.Options.resetAll()
    end,
    optionsRun = function()
        xiv.Options.confirmReset("click Reset again")
    end,
    text = "Puts every XIV Forever setting back to its default and reloads the interface. Your cross hotbar slots stay." })

local WINDOW_SOUND_TIP = "The sound these windows make as they open and close. Windows in a group share one sound."

schema.SOUND_SECTIONS = {
    { tab = "moments", label = "Targets and combat", events = { target = true, untarget = true, combat = true, error = true } },
    { tab = "moments", label = "Group", countdown = true,
        events = { invite = true, ready = true, lootWon = true, instance = true, partyFull = true, wipe = true } },
    { tab = "moments", label = "Quests and progress", events = { questAccept = true, questComplete = true, questReady = true,
        levelUp = true, spell = true, achievement = true } },
    { tab = "moments", label = "Items and sets", events = { loot = true, gearSet = true, hotbarSet = true } },
    { tab = "moments", label = "Chat and other", events = { chat = true, whisper = true, screenshot = true, camp = true } },
    { tab = "windows", label = "Windows and buttons", events = { open = true, close = true, click = true } },
}

function schema.addSounds()
    if schema.soundsAdded or not xiv.Sounds then
        return
    end
    schema.soundsAdded = true

    local placed = 0
    for _, place in ipairs(schema.SOUND_SECTIONS) do
        for _, event in ipairs(xiv.Sounds.EVENTS) do
            if place.events[event.key] then
                placed = placed + 1
                add({ key = xiv.Sounds.variable(event), tab = place.tab, section = place.label, kind = "choice",
                    label = event.label, default = event.sound, values = soundValues(event), text = soundText(event),
                    apply = soundChanged, preview = soundPreview, picker = true })
            end
        end
        if place.countdown then
            add({ key = "countdownTick", tab = place.tab, section = place.label, kind = "choice", label = "Countdown tick",
                values = poolValues("tick"), apply = soundPreview, preview = soundPreview, picker = true,
                text = "The sound with each number of the countdown, from 5 to 1." })
        end
    end
    assert(placed == #xiv.Sounds.EVENTS, "every sound event needs a place in schema.SOUND_SECTIONS")

    for _, group in ipairs(xiv.Sounds.WINDOWS) do
        add({ key = xiv.Sounds.windowVariable(group), tab = "windows", section = "Window groups", kind = "choice",
            label = group.label, default = group.default, values = schema.WINDOW_SOUNDS, apply = windowChanged(group),
            preview = windowPlay(group), text = WINDOW_SOUND_TIP })
    end
end

function schema.values(entry)
    if type(entry.values) == "function" then
        return entry.values()
    end
    if entry.kind == "toggle" then
        return { { value = true, label = "On" }, { value = false, label = "Off" } }
    end
    return entry.values or {}
end

function schema.button(entry)
    if type(entry.button) == "function" then
        return entry.button()
    end
    return entry.button or "Run"
end

function schema.text(entry)
    if type(entry.text) == "function" then
        return entry.text()
    end
    return entry.text or ""
end

function schema.get(entry)
    if not entry.key then
        return nil
    end
    local value = xiv.db()[entry.key]
    if value == nil then
        return entry.default
    end
    return value
end

function schema.index(entry, value)
    for i, item in ipairs(schema.values(entry)) do
        if item.value == value then
            return i
        end
    end
    return nil
end

function schema.label(entry, value)
    if entry.kind == "range" then
        if entry.format then
            return entry.format(value)
        end
        return tostring(value)
    end
    if entry.kind == "action" then
        return ""
    end
    if entry.kind == "chord" then
        return xiv.Controls.describeValue(entry.chord, value)
    end
    if entry.kind == "sets" then
        local list = {}
        for digit in tostring(value or ""):gmatch("%d") do
            list[#list + 1] = digit
        end
        return #list > 0 and ("Hotbar " .. table.concat(list, ", ")) or "None"
    end
    local list = schema.values(entry)
    local index = schema.index(entry, value)
    if index then
        return list[index].label
    end
    return tostring(value)
end

function schema.limits(entry)
    if entry.range then
        return entry.range()
    end
    return entry.min, entry.max
end

function schema.clamp(entry, value)
    if entry.kind ~= "range" or type(value) ~= "number" then
        return value
    end
    local low, high = schema.limits(entry)
    local step = entry.step or 1
    value = low + math.floor((value - low) / step + 0.5) * step
    return math.max(low, math.min(high, value))
end

function schema.apply(entry, value)
    if entry.apply then
        pcall(entry.apply, value)
    end
end

function schema.put(entry, value)
    if not entry.key or schema.get(entry) == value then
        return false
    end
    local setting = xiv.Options and xiv.Options.settings[entry.key]
    if setting then
        setting:SetValue(value)
        if schema.get(entry) == value then
            return true
        end
    end
    xiv.store(entry.key, value)
    schema.apply(entry, value)
    return true
end

function schema.set(entry, value)
    return schema.put(entry, schema.clamp(entry, value))
end

function schema.step(entry, delta)
    local value = schema.get(entry)
    if entry.kind == "range" then
        return schema.set(entry, (value or schema.limits(entry)) + delta * (entry.step or 1))
    end
    local list = schema.values(entry)
    if #list == 0 then
        return false
    end
    local index = schema.index(entry, value) or 1
    index = (index - 1 + delta) % #list + 1
    return schema.set(entry, list[index].value)
end

function schema.forTab(tab)
    schema.addSounds()
    local rows = {}
    local section = nil
    for _, entry in ipairs(schema.list) do
        if entry.tab == tab then
            if entry.section ~= section then
                section = entry.section
                rows[#rows + 1] = { section = section }
            end
            rows[#rows + 1] = { entry = entry }
        end
    end
    return rows
end

schema.addSounds()
