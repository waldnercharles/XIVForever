local _, xiv = ...

local tr = xiv.text

local schema = {}
xiv.Schema = schema

schema.PAGES = {
    { label = tr("Control Settings"), short = tr("Control"), icon = 1 },
    { label = tr("UI Settings"), short = tr("UI"), icon = 2 },
    { label = tr("Nameplate Settings"), short = tr("Nameplates"), icon = 3 },
    { label = tr("Hotbar Settings"), short = tr("Hotbars"), icon = 4 },
    { label = tr("Sound Settings"), short = tr("Sounds"), icon = 5 },
    { label = tr("Gamepad Settings"), short = tr("Gamepad"), icon = 6 },
    { label = tr("Keybind"), short = tr("Keybind"), icon = 9 },
    { label = tr("Other Settings"), short = tr("Other"), icon = 7 },
    { label = tr("HUD Layout"), short = tr("HUD Layout"), icon = 8 },
}

schema.TABS = {
    { key = "controls", page = tr("Control Settings"), label = tr("General"),
        help = tr("Choose how you move, and how the camera turns, zooms and follows you.") },
    { key = "targeting", page = tr("Control Settings"), label = tr("Target"),
        help = tr("Choose how you pick targets with the D-pad, soft targeting and auto-target, and when you auto-attack.") },
    { key = "appearance", page = tr("UI Settings"), label = tr("General"),
        help = tr("Choose the fonts, text size, outline and color strength every element takes, the window cursor and sleeping to log out.") },
    { key = "params", page = tr("UI Settings"), label = tr("HP & EXP"),
        help = tr("Change your HP and MP bar, your EXP bar and the rested moon.") },
    { key = "target", page = tr("UI Settings"), label = tr("Target"),
        help = tr("Change the target and focus bars.") },
    { key = "party", page = tr("UI Settings"), label = tr("Party List"),
        help = tr("Change the party list.") },
    { key = "status", page = tr("UI Settings"), label = tr("Status"),
        help = tr("Change your status bar and every status icon.") },
    { key = "combat", page = tr("UI Settings"), label = tr("Combat"),
        help = tr("Change your cast bar, your job gauge and the damage numbers.") },
    { key = "banners", page = tr("UI Settings"), label = tr("Banners"),
        help = tr("Choose which banners, zone titles, countdowns and pop-ups appear.") },
    { key = "duty", page = tr("UI Settings"), label = tr("Duty List"),
        help = tr("Change the Duty List and the quest progress line.") },
    { key = "dialogue", page = tr("UI Settings"), label = tr("Dialogue"),
        help = tr("Change the text boxes NPCs speak in, the choices they offer and the balloons over heads.") },
    { key = "nameplates", page = tr("Nameplate Settings"), label = tr("General"),
        help = tr("Change the names over units.") },
    { key = "players", page = tr("Nameplate Settings"), label = tr("Players"),
        help = tr("Choose what shows over each group of players.") },
    { key = "npcs", page = tr("Nameplate Settings"), label = tr("Enemies & NPCs"),
        help = tr("Choose what shows over enemies and NPCs.") },
    { key = "markers", page = tr("Nameplate Settings"), label = tr("Markers"),
        help = tr("Change the target arrow, focus marker and soft target ring.") },
    { key = "display", page = tr("Hotbar Settings"), label = tr("Display"),
        help = tr("Change how recast timers show on your slots, lock the hotbar and let Masque skin it.") },
    { key = "crossbar", page = tr("Hotbar Settings"), label = tr("Cross"),
        help = tr("Turn on the cross hotbar and choose how it looks, responds and changes sets.") },
    { key = "custom", page = tr("Hotbar Settings"), label = tr("Custom"),
        help = tr("Set up expanded hold, the W cross hotbar and which sets you cycle through.") },
    { key = "combos", page = tr("Hotbar Settings"), label = tr("Combos"), listed = true,
        help = tr("Choose which abilities light up in a fight, in what order and when."),
        rows = function(rows) xiv.ComboEditor.addRows(rows) end,
        reset = function() return xiv.ComboEditor.reset() end },
    { key = "sounds", page = tr("Sound Settings"), label = tr("General"),
        help = tr("Turn XIV Forever's sounds on or off and choose the sounds of its menus.") },
    { key = "moments", page = tr("Sound Settings"), label = tr("Moments"),
        help = tr("Choose the sounds for alerts and big moments.") },
    { key = "windows", page = tr("Sound Settings"), label = tr("Windows"),
        help = tr("Choose the sounds windows make as they open and close.") },
    { key = "music", page = tr("Sound Settings"), label = tr("Music"),
        help = tr("Turn on XIV music, choose how it changes, and pick the music for each zone and dungeon.") },
    { key = "gamepad", page = tr("Gamepad Settings"), label = tr("Gamepad"),
        help = tr("Choose which menu Open Main Menu opens, and the control guide.") },
    { key = "bind_movement", page = tr("Keybind"), label = tr("Movement"),
        help = tr("Choose the buttons and keys that move you and the camera.") },
    { key = "bind_targeting", page = tr("Keybind"), label = tr("Targeting"),
        help = tr("Choose the buttons and keys that pick targets, and the D-pad targeting buttons.") },
    { key = "bind_shortcuts", page = tr("Keybind"), label = tr("Shortcuts"),
        help = tr("Choose the buttons and keys that open windows and menus.") },
    { key = "bind_system", page = tr("Keybind"), label = tr("System"),
        help = tr("Choose the buttons and keys for settings, chat, the interface and logging out.") },
    { key = "bind_hotbar", page = tr("Keybind"), label = tr("Hotbar"),
        help = tr("Choose the buttons that bring up the cross hotbar, change sets and reach the duty action and edit mode.") },
    { key = "other", page = tr("Other Settings"), label = tr("Other"),
        help = tr("Sell grey items and repair at merchants, choose how XIV Forever works alongside other addons, keep an event log, or reset every setting.") },
    { key = "hudHotbars", page = tr("HUD Layout"), label = tr("Hotbars"),
        help = tr("Move, resize and fade the cross hotbar and each half of the W cross hotbar, and fine-tune their spacing.") },
    { key = "hudCharacter", page = tr("HUD Layout"), label = tr("Character"),
        help = tr("Move, resize and fade your HP and MP bar, EXP bar, rested moon, cast bar, job gauge and status bars.") },
    { key = "hudTarget", page = tr("HUD Layout"), label = tr("Target & Party"),
        help = tr("Move, resize and fade the target and focus bars and the party list.") },
    { key = "hudDuty", page = tr("HUD Layout"), label = tr("Duty"),
        help = tr("Move, resize and fade the Duty List and the quest progress line.") },
    { key = "hudText", page = tr("HUD Layout"), label = tr("Text & Banners"),
        help = tr("Move and resize the text about you, the banners, the countdown, the Obtained pop-ups, the control guide and the text box.") },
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
    ["Status row"] = statusSample,
    ["Other effects"] = statusSample,
    ["Enfeeblements"] = statusSample,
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
    ["Status row"] = { "statusRow" },
    ["Other effects"] = { "statusOther" },
    ["Enfeeblements"] = { "statusDebuffs" },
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

local SOFTENED = tr(" Other colors are softened by Color softness and Color brightness under Appearance.")

local function xivColors(swatch)
    local values = { { value = xiv.Appearance.XIV, label = tr("XIV"), swatch = swatch, text = tr("The original color.") } }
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
            { value = xiv.Appearance.XIV, label = tr("XIV"), swatch = xiv[module][field], text = original },
            { value = "class", label = tr("Class"), swatch = { color.r, color.g, color.b }, text = tr("Your class's color.") },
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
            return tr("Off while %1 is set to Default.", label)
        end
        return nil
    end
end

local function offUnless(key, name)
    return function()
        if not xiv.setting(key) then
            return tr("Off until %1 is on.", name)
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

local needsCrossbar = offUnless("crossbar", tr("the cross hotbar"))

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
        list[#list + 1] = { value = set .. "L", label = tr("Cross Hotbar %1 - Left", set) }
        list[#list + 1] = { value = set .. "R", label = tr("Cross Hotbar %1 - Right", set) }
    end
    list[#list + 1] = { value = "UL", label = tr("Cycle Up - Left"), text = tr("The left side of the set after the one you're on.") }
    list[#list + 1] = { value = "UR", label = tr("Cycle Up - Right"), text = tr("The right side of the set after the one you're on.") }
    list[#list + 1] = { value = "DL", label = tr("Cycle Down - Left"), text = tr("The left side of the set before the one you're on.") }
    list[#list + 1] = { value = "DR", label = tr("Cycle Down - Right"), text = tr("The right side of the set before the one you're on.") }
    list[#list + 1] = { value = "X1", label = tr("Extra bar 1"),
        text = tr("A bar of 8 slots of its own.") }
    list[#list + 1] = { value = "X2", label = tr("Extra bar 2"),
        text = tr("A second bar of 8 slots of its own.") }
    return list
end

schema.ARROW_COLORS = {
    ffxiv = { label = tr("By combat"), text = tr("Gold until an enemy fights you, then red. Purple if someone else claimed it.") },
    reaction = { label = tr("By reaction"), text = tr("Red for enemies, gold for neutral ones until they fight.") },
    white = { label = tr("White"), text = tr("Plain white for every unit.") },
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
        local text = tr("The sound for this moment.")
        if sounds.hasGameSound(event) then
            text = text .. tr(" Any choice but Default replaces the usual sound.")
        end
        local note = sounds.deferred(event) and sounds.deferNote(event)
        if note then
            text = text .. "\n\n" .. note
        end
        return text
    end
end

local function seconds(ticks)
    return tr("%1 s", string.format("%.1f", ticks * 0.2))
end

local function plain(value)
    return tostring(value)
end

local function percent(value)
    return value .. "%"
end

local function pixels(value)
    return tr("%1 px", value)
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
    row({ id = prefix .. "Move", kind = "action", label = tr("Move"), button = tr("Move"),
        run = function()
            xiv.Menu.place(prefix, name, base.previewBar)
        end,
        text = tr("Shows %1 on screen with an outline. Move it with the D-pad, or drag it with the mouse; "
            .. "where you let go, it takes the nearest anchor point. A keeps it, B puts it back, X moves it to where "
            .. "it starts.", name) .. tip })
    row({ key = prefix .. "At", kind = "choice", label = tr("Anchor"), values = L.POINTS,
        apply = function(value)
            L.reanchor(prefix)
            apply(value)
        end,
        text = tr("The point of the screen %1 is measured from. Changing it leaves %1 where it is. On a wider or "
            .. "narrower screen, it keeps its distance from this point.", name) .. tip })
    row({ key = prefix .. "X", kind = "range", label = tr("Horizontal"), range = L.range(prefix, 1, stepX), step = stepX,
        format = pixels, text = tr("Distance right of the anchor point, in the game's UI units (pixels at 1080p). Left is negative.") .. tip })
    row({ key = prefix .. "Y", kind = "range", label = tr("Vertical"), range = L.range(prefix, 2, stepY), step = stepY,
        format = pixels, text = tr("Distance up from the anchor point, in the game's UI units (pixels at 1080p). Down is negative.") .. tip })
end

local function holdSeconds(value)
    return tr("%1 s", string.format("%.1f", value))
end

local function fromTop(value)
    return tr("%1% down", value)
end

local BANNER_GAME = {
    { value = "ffxiv", label = tr("XIV Forever"), text = tr("Shows the XIV Forever banner.") },
    { value = "game", label = tr("Default"), text = tr("Shows the usual banner.") },
    { value = "none", label = tr("Hidden"), text = tr("No banner at all.") },
}

local BANNER_PLAIN = {
    { value = "ffxiv", label = tr("On"), text = tr("Shows the banner.") },
    { value = "game", label = tr("Off"), text = tr("No banner.") },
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
    local list = { { value = "", label = tr("XIV Forever"),
        text = tr("Carved gold lettering with a dark halo.") } }
    local lsm = xiv.sharedMedia()
    if lsm then
        for _, name in ipairs(lsm:List("font")) do
            list[#list + 1] = { value = name, label = name }
        end
    end
    return list
end

local LAYOUT_TIP = tr(" Hold Back on this row to adjust it while watching the bar.")

add({ key = "crossbar", tab = "crossbar", section = "General Settings", kind = "toggle", label = tr("Enable cross hotbar."),
    text = tr("Hold L2 or R2 to bring up your abilities. Turn off Controller Forever first, since both use the triggers."),
    apply = crossbarSwitch })
add({ key = "xhbAlways", tab = "crossbar", section = "General Settings", kind = "toggle",
    label = tr("Always display cross hotbar."), apply = viewChanged,
    text = tr("When off, the hotbar stays hidden until you press a trigger.") })
add({ key = "xhbHelp", tab = "crossbar", section = "General Settings", kind = "toggle", label = tr("Display hotbar help."),
    apply = viewChanged,
    text = tr("Shows ability names above the bar you're holding.") })
add({ key = "xhbDuty", tab = "crossbar", section = "General Settings", kind = "toggle", label = tr("Enable duty action input."),
    combat = true, apply = crossbarChanged,
    text = tr("While you hold a trigger, R3 uses the extra action some quests and fights give you.") })
add({ key = "xhbEdit", tab = "crossbar", section = "General Settings", kind = "toggle", label = tr("Enable edit mode."),
    combat = true, apply = crossbarChanged,
    text = tr("Hold a trigger and press Back to edit the hotbar: pick a slot, then move, swap or clear it. Not available in combat or while the hotbar is locked.") })
add({ key = "xhbPlaceEdit", tab = "crossbar", section = "General Settings", kind = "toggle", label = tr("Place from windows in edit mode."),
    combat = true, apply = crossbarChanged,
    text = tr("When a window offers to put something on a hotbar, edit mode opens with it ready to place. When off, the default editor opens, which only reaches sets 1 to 3.") })
add({ key = "xhbGuide", tab = "crossbar", section = "General Settings", kind = "toggle", label = tr("Display control guide."),
    apply = viewChanged,
    text = tr("Shows button icons in the middle of the bar you're holding.") })
add({ key = "xhbFadeIdle", tab = "crossbar", section = "Cross Hotbar Transparency", kind = "range", label = tr("Standard"),
    min = 0, max = 100, step = 1, format = plain, apply = viewChanged,
    text = tr("How see-through the hotbar is when no trigger is held. 100 is invisible.") })
add({ key = "xhbFadeActive", tab = "crossbar", section = "Cross Hotbar Transparency", kind = "range", label = tr("Active Set"),
    min = 0, max = 100, step = 1, format = plain, apply = viewChanged,
    text = tr("How see-through the bar you're holding is. 100 is invisible.") })
add({ key = "xhbFadeInactive", tab = "crossbar", section = "Cross Hotbar Transparency", kind = "range", label = tr("Inactive Set"),
    min = 0, max = 100, step = 1, format = plain, apply = viewChanged,
    text = tr("How see-through the other bars are while you hold one. 100 is invisible.") })
add({ key = "xhbSizeActive", tab = "crossbar", section = "Cross Hotbar Size", kind = "range", label = tr("Active Set"),
    min = 100, max = 130, step = 1, format = percent, apply = viewChanged,
    text = tr("How much the bar you're holding grows.") })
add({ key = "xhbSizeInactive", tab = "crossbar", section = "Cross Hotbar Size", kind = "range", label = tr("Inactive Set"),
    min = 50, max = 100, step = 1, format = percent, apply = viewChanged,
    text = tr("How much the other bars shrink while you hold one.") })
add({ key = "xhbActivation", tab = "crossbar", section = "Cross Hotbar Controls", kind = "choice", label = tr("Controls"),
    text = tr("How L2 and R2 bring up their side of the cross hotbar."), combat = true, apply = crossbarChanged,
    values = {
        { value = "hold", label = tr("Hold"), text = tr("The side stays up while you hold the trigger.") },
        { value = "toggle", label = tr("Toggle"), text = tr("Press to bring a side up, press again to put it away. Doesn't work with expanded hold or the W cross hotbar.") },
        { value = "mixed", label = tr("Mixed"), text = tr("Tap to keep a side up, or hold it like Hold. The W cross hotbar needs Hold.") },
    } })
add({ key = "xhbDisplayType", tab = "crossbar", section = "Cross Hotbar Display Type", kind = "choice", label = tr("Display type"),
    apply = viewChanged, text = tr("How the four diamonds are ordered."),
    values = {
        { value = 1, label = tr("D-pad + Action Buttons"), text = tr("Each side shows its D-pad buttons, then its face buttons.") },
        { value = 2, label = tr("D-pad + D-pad"), text = tr("Both D-pad sets sit on the left and both face-button sets on the right.") },
    } })
add({ key = "xhbShowTop", tab = "crossbar", section = "W Cross Hotbar Display Settings", kind = "toggle",
    label = tr("Always display WXHB."), apply = viewChanged,
    text = tr("Keeps both halves of the W cross hotbar on screen, even with its double tap turned off.") })
add({ key = "xhbWXOnce", tab = "crossbar", section = "W Cross Hotbar Display Settings", kind = "toggle",
    label = tr("Return to XHB after WXHB input."), combat = true, apply = crossbarChanged,
    text = tr("After one action from the W cross hotbar, the bar goes back to the side of the trigger you're holding.") })
add({ key = "xhbWXSeparate", tab = "crossbar", section = "W Cross Hotbar Display Settings", kind = "toggle",
    label = tr("Position WXHB separately from XHB."), apply = viewChanged,
    text = tr("Gives each half of the W cross hotbar its own place and size, set in HUD Layout > Hotbars.") })
add({ key = "xhbTapTicks", tab = "crossbar", section = "W Cross Hotbar Display Settings", kind = "range",
    label = tr("WXHB input timer:"), min = 2, max = 5, step = 1, format = seconds, combat = true, apply = crossbarChanged,
    text = tr("How quickly the second tap must follow the first.") })
add({ key = "xhbSetChange", tab = "crossbar", section = "Hotbar Sets", kind = "toggle", label = tr("Change sets with R1."),
    combat = true, apply = crossbarChanged,
    text = tr("Hold R1 and press a button to pick a hotbar set. When off, R1 does its usual job.") })
add({ key = "xhbForms", tab = "crossbar", section = "Hotbar Sets", kind = "toggle", label = tr("Sets follow forms."),
    combat = true, apply = crossbarChanged,
    text = tr("Forms and stances, such as druid forms and stealth, get their own sets (5 to 8).") })
add({ key = "xhbRankUp", tab = "crossbar", section = "Abilities", kind = "toggle", label = tr("Upgrade spell ranks."),
    text = tr("Slots switch to a spell's new rank when you learn it. Type /xiv ranks to upgrade every slot at once.") })
add({ key = "xhbAutoPlace", tab = "crossbar", section = "Abilities", kind = "toggle", label = tr("Place new abilities."),
    text = tr("Puts newly learned abilities in the first free slot.") })

add({ key = "xhbLR", tab = "custom", section = "Expanded Hold Controls (Cannot Use Toggle Type)", kind = "toggle",
    label = tr("Enable expanded controls with L2+R2."), combat = true, apply = crossbarChanged,
    text = tr("Hold one trigger, then the other, for a bar of 8 in the middle of the main row.") })
add({ key = "xhbLRBar", tab = "custom", section = "Expanded Hold Controls (Cannot Use Toggle Type)", kind = "choice",
    label = tr("Display with: L2→R2"), values = routes, picker = true, combat = true, apply = crossbarChanged,
    text = tr("The bar holding L2, then R2, brings up.") })
add({ key = "xhbRLBar", tab = "custom", section = "Expanded Hold Controls (Cannot Use Toggle Type)", kind = "choice",
    label = tr("Display with: R2→L2"), values = routes, picker = true, combat = true, apply = crossbarChanged,
    text = tr("The bar holding R2, then L2, brings up.") })
add({ key = "xhbWX", tab = "custom", section = "W Cross Hotbar", kind = "toggle",
    label = tr("Enable WXHB with L2 and R2 double tap."), combat = true, apply = crossbarChanged,
    text = tr("Double tap L2 or R2 and hold the second press for that half of the W cross hotbar. It needs Hold controls.") })
add({ key = "xhbWX8", tab = "custom", section = "W Cross Hotbar", kind = "choice", label = tr("Buttons"),
    combat = true, apply = crossbarChanged, text = tr("Which buttons the W cross hotbar uses."),
    values = {
        { value = false, label = tr("Only action buttons"), text = tr("Four slots on the face buttons. The D-pad keeps its usual job.") },
        { value = true, label = tr("D-pad and action buttons"), text = tr("Eight slots, like the main row.") },
    } })
add({ key = "xhbWXL", tab = "custom", section = "W Cross Hotbar", kind = "choice",
    label = tr("Display with: Left/L2 double tap"), values = routes, picker = true, combat = true, apply = crossbarChanged,
    text = tr("The bar a double tap on L2 brings up.") })
add({ key = "xhbWXR", tab = "custom", section = "W Cross Hotbar", kind = "choice",
    label = tr("Display with: Right/R2 double tap"), values = routes, picker = true, combat = true, apply = crossbarChanged,
    text = tr("The bar a double tap on R2 brings up.") })
add({ key = "xhbAutoSwitch", tab = "custom", section = "Set Selection", kind = "toggle",
    label = tr("Enable auto hotbar switching when drawing/sheathing weapon."), combat = true, apply = crossbarChanged,
    text = tr("Combat counts as weapon drawn, and the rest of the time as sheathed. When combat starts or ends, switches to the first matching set below.") })
add({ key = "xhbSheathedCustom", tab = "custom", section = "Set Selection", kind = "toggle",
    label = tr("Enable customization for when weapon is sheathed."), combat = true, apply = crossbarChanged,
    text = tr("Out of combat, tapping R1 only cycles through the hotbars ticked below.") })
add({ key = "xhbSheathedSets", tab = "custom", section = "Set Selection", kind = "sets", label = tr("Sheathed hotbars"),
    combat = true, apply = crossbarChanged,
    text = tr("Hotbars used out of combat. Pick one with left and right, then press A.") })
add({ key = "xhbDrawnCustom", tab = "custom", section = "Set Selection", kind = "toggle",
    label = tr("Enable customization for when weapon is drawn."), combat = true, apply = crossbarChanged,
    text = tr("In combat, tapping R1 only cycles through the hotbars ticked below.") })
add({ key = "xhbDrawnSets", tab = "custom", section = "Set Selection", kind = "sets", label = tr("Drawn hotbars"),
    combat = true, apply = crossbarChanged,
    text = tr("Hotbars used in combat. Pick one with left and right, then press A.") })

add({ key = "xhbCooldownText", tab = "display", section = "Hotbar Display Settings", kind = "toggle",
    label = tr("Display recast times."), apply = viewChanged,
    text = tr("Shows the time left on each cooldown.") })
add({ key = "xhbRecastPos", tab = "display", section = "Hotbar Display Settings", kind = "choice",
    label = tr("Recast Timer Position"), apply = viewChanged, text = tr("Where the recast seconds sit."),
    values = {
        { value = "corner", label = tr("Type 1: Bottom Left"), text = tr("Small, in the bottom-left corner.") },
        { value = "center", label = tr("Type 2: Centered"), text = tr("Large, in the middle of the slot.") },
    } })
add({ key = "xhbRecastStyle", tab = "display", section = "Hotbar Display Settings", kind = "choice",
    label = tr("Recast sweep"), apply = viewChanged,
    text = tr("How a slot shows its recast. Masque skins keep their own look."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("The icon darkens and lights back up clockwise, then flashes when ready.") },
        { value = "game", label = tr("Default"), text = tr("The usual dark sweep.") },
    } })
add({ key = "xhbLock", tab = "display", section = "Hotbar Display Settings", kind = "toggle", label = tr("Lock hotbar."),
    apply = crossbarChanged,
    text = tr("Stops abilities from being dragged off or moved. A padlock shows while it's on.") })

add({ key = "xhbProcStyle", tab = "display", section = "Hotbar Highlights", kind = "choice",
    label = tr("Proc highlight"), apply = viewChanged,
    text = tr("How a slot shows an action that just got better: one that works only after a dodge, a parry or a kill, or on a target below 20% health, or one a proc made instant or free."),
    values = {
        { value = "ants", label = tr("XIV Forever"), text = tr("Orange marching ants around the slot.") },
        { value = "glow", label = tr("WoW glow"), text = tr("XIV+: the game's gold proc glow.") },
        { value = "off", label = tr("Off"), text = tr("No highlight.") },
    } })

add({ key = "xhbCombo", tab = "combos", section = "Combo Lights", kind = "toggle", label = tr("Combo lights."),
    combat = true, apply = crossbarChanged,
    text = tr("XIV+: in fights, lights the action to use next with blue marching ants, from a priority list for your class and talents. It only lights buttons and never presses one for you. It wins over a proc on the same slot.") })
add({ key = "xhbComboBehind", tab = "combos", section = "Combo Lights", kind = "choice", label = tr("Attacks from behind"),
    combat = true, apply = crossbarChanged, needs = offUnless("xhbCombo", tr("combo lights")),
    text = tr("When Shred, Backstab and other attacks from behind may light. The game doesn't tell addons where you stand."), values = {
        { value = "auto", label = tr("Automatic"), text = tr("Skipped while the target is attacking you, and for a moment after the game says you must be behind it.") },
        { value = "always", label = tr("Always"), text = tr("Lights them wherever you stand.") },
        { value = "never", label = tr("Never"), text = tr("Leaves them out.") },
    } })
add({ key = "xhbComboMoving", tab = "combos", section = "Combo Lights", kind = "toggle", label = tr("Skip cast times while moving."),
    combat = true, apply = crossbarChanged, needs = offUnless("xhbCombo", tr("combo lights")),
    text = tr("While you move, lights something you can use right away before a spell you'd have to stand still for. Turn it off to see what comes next once you stop.") })
add({ key = "comboBook", tab = "combos", section = "Combo Lights", kind = "hidden", label = tr("Combos"), hidden = true, menuOnly = true,
    apply = crossbarChanged })
add({ key = "xhbDispel", tab = "display", section = "Hotbar Highlights", kind = "toggle", label = tr("Smart dispels."),
    combat = true, apply = crossbarChanged,
    text = tr("XIV+: a dispel lights blue while you, your party or your target has something it removes, and greys out while nobody does. A press goes to your target first, then your soft target, then you, then your party. Purge and Dispel Magic also light for a buff on an enemy you target.") })
add({ key = "xhbFlashBlue", tab = "display", section = "Hotbar Highlights", kind = "toggle", label = tr("Flash blue highlights."),
    apply = viewChanged,
    text = tr("Flashes a slot once when it lights blue, the way a proc does.") })
add({ key = "xhbRefusedFlash", tab = "display", section = "Hotbar Highlights", kind = "toggle", label = tr("Red flash on refused presses."),
    text = tr("XIV+: a press the game refuses, such as not enough energy, out of range or not ready yet, flashes red instead of white.") })

local function crossbarText()
    xiv.CrossbarView.styleText()
end

local function fontChoices()
    return xiv.Appearance.fonts()
end

local XHB_TEXT = "Hotbar Text"
add({ key = "xhbRecastFont", tab = "display", section = XHB_TEXT, kind = "choice", label = tr("Recast time font"),
    values = fontChoices, picker = true, apply = crossbarText, sample = recastSample,
    text = tr("XIV+: the font for the seconds left on a recast. XIV keeps the bar's own Eurostile.") })
add({ key = "xhbRecastSize", tab = "display", section = XHB_TEXT, kind = "range", label = tr("Recast time size"),
    min = 50, max = 200, step = 5, format = percent, apply = crossbarText, sample = recastSample,
    text = tr("XIV+: how big the recast seconds are. 100% is XIV's size, in the corner or in the middle.") })
add({ key = "xhbCountFont", tab = "display", section = XHB_TEXT, kind = "choice", label = tr("Stack count font"),
    values = fontChoices, picker = true, apply = crossbarText,
    text = tr("XIV+: the font for charges and item counts in a slot's corner. XIV keeps the bar's own Eurostile.") })
add({ key = "xhbCountSize", tab = "display", section = XHB_TEXT, kind = "range", label = tr("Stack count size"),
    min = 50, max = 200, step = 5, format = percent, apply = crossbarText,
    text = tr("XIV+: how big charges and item counts are. 100% is XIV's size.") })
add({ key = "xhbLabelFont", tab = "display", section = XHB_TEXT, kind = "choice", label = tr("Label font"),
    values = fontChoices, picker = true, apply = crossbarText,
    text = tr("XIV+: the font for the trigger labels over each side, SET and its number, and the set button's box. XIV keeps the bar's own Miedinger.") })
add({ key = "xhbLabelSize", tab = "display", section = XHB_TEXT, kind = "range", label = tr("Label size"),
    min = 50, max = 200, step = 5, format = percent, apply = crossbarText,
    text = tr("XIV+: how big those labels are. 100% is XIV's size.") })

placeRows(add, { tab = "hudHotbars", section = "Cross Hotbar", previewBar = true, apply = viewChanged, tip = LAYOUT_TIP },
    "xhb", tr("the cross hotbar"), 5, 5)
add({ key = "xhbScale", tab = "hudHotbars", section = "Cross Hotbar", kind = "range", label = tr("Element Size"), min = 60,
    max = 200, step = 5, format = percent, previewBar = true, apply = viewChanged,
    text = tr("The cross hotbar's size.") .. LAYOUT_TIP })
add({ key = "xhbAlpha", tab = "hudHotbars", section = "Cross Hotbar", kind = "range", label = tr("Transparency"), min = 0,
    max = 100, step = 1, format = plain, previewBar = true, apply = viewChanged,
    text = tr("How see-through the whole cross hotbar is. 100 is invisible.") .. LAYOUT_TIP })
for _, half in ipairs({
    { key = "xhbWXL", section = "Left W Cross Hotbar", name = tr("the left half"), size = tr("The left half's size."),
        alpha = tr("How see-through the left half is. 100 is invisible.") },
    { key = "xhbWXR", section = "Right W Cross Hotbar", name = tr("the right half"), size = tr("The right half's size."),
        alpha = tr("How see-through the right half is. 100 is invisible.") },
}) do
    local key, section = half.key, half.section
    local note = tr(" Used when Position WXHB separately from XHB. is on.")
    placeRows(add, { tab = "hudHotbars", section = section, previewBar = true, apply = viewChanged, tip = note .. LAYOUT_TIP },
        key, half.name, 5, 5)
    add({ key = key .. "Scale", tab = "hudHotbars", section = section, kind = "range", label = tr("Element Size"), min = 60,
        max = 200, step = 5, format = percent, previewBar = true, apply = viewChanged,
        text = half.size .. note .. LAYOUT_TIP })
    add({ key = key .. "Alpha", tab = "hudHotbars", section = section, kind = "range", label = tr("Transparency"), min = 0,
        max = 100, step = 1, format = plain, previewBar = true, apply = viewChanged,
        text = half.alpha .. note .. LAYOUT_TIP })
end
add({ key = "xhbButton", tab = "hudHotbars", section = "Fine-Tuning", kind = "range", label = tr("Button size"), min = 28, max = 80,
    step = 2, format = pixels, previewBar = true, apply = viewChanged,
    text = tr("The size of each button.") .. LAYOUT_TIP })
add({ key = "xhbButtonGap", tab = "hudHotbars", section = "Fine-Tuning", kind = "range", label = tr("Between buttons"), min = 0,
    max = 30, step = 1, format = pixels, previewBar = true, apply = viewChanged,
    text = tr("The gap between the buttons in each diamond.") .. LAYOUT_TIP })
add({ key = "xhbDiamondGap", tab = "hudHotbars", section = "Fine-Tuning", kind = "range", label = tr("Between diamonds"), min = 0,
    max = 200, step = 2, format = pixels, previewBar = true, apply = viewChanged,
    text = tr("The gap between the D-pad and face-button diamonds on each side.") .. LAYOUT_TIP })
add({ key = "xhbSideGap", tab = "hudHotbars", section = "Fine-Tuning", kind = "range", label = tr("Between sides"), min = 10,
    max = 400, step = 2, format = pixels, previewBar = true, apply = viewChanged,
    text = tr("The gap between the left and right sides.") .. LAYOUT_TIP })
add({ key = "xhbTopSpread", tab = "hudHotbars", section = "Fine-Tuning", kind = "range", label = tr("WXHB spread"), min = -200,
    max = 400, step = 2, format = pixels, previewBar = true, apply = viewChanged,
    text = tr("How far out the W cross hotbar's halves sit from the sides below them.") .. LAYOUT_TIP })
add({ key = "xhbTopRise", tab = "hudHotbars", section = "Fine-Tuning", kind = "range", label = tr("WXHB height"), min = -60,
    max = 200, step = 1, format = pixels, previewBar = true, apply = viewChanged,
    text = tr("The gap between the W cross hotbar and the main row.") .. LAYOUT_TIP })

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
        return tr("Off while Movement type isn't Auto.")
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

local GAME_TIP = tr(" Changing it turns the preset to Custom.")

add({ key = "gamePreset", tab = "controls", section = "Preset", kind = "choice", label = tr("Controls, camera and targeting"),
    apply = gamePreset,
    text = tr("Sets up movement, the camera and targeting in one go. You can still adjust each setting afterwards."),
    values = {
        { value = "off", label = tr("Off"), text = tr("Leaves movement, camera and targeting as they are.") },
        { value = "legacy", label = tr("XIV Forever"), text = tr("Run where you point the stick; in a fight tanks backpedal, and healers and ranged face forward. The camera stays where you put it, and targeting stays on enemies fighting you.") },
        { value = "wow", label = tr("Game Default"), text = tr("The game's usual gamepad movement, camera and targeting.") },
        { value = "custom", label = tr("Custom"), text = tr("Your own choices below.") },
    } })
add({ key = "gameMovement", tab = "controls", section = "Movement Settings", kind = "choice", label = tr("Movement type"),
    apply = gameMovement, text = tr("How the left stick moves you. It sets the three settings below.") .. GAME_TIP,
    values = {
        { value = "tank", label = tr("Tank"), text = tr("Run where you point. In combat, face forward and backpedal when you pull back.") },
        { value = "legacy", label = tr("360° Movement"), text = tr("Run where you point the stick.") },
        { value = "facing", label = tr("360° Face Forward"), text = tr("Run where you point. Touch the right stick and you turn to face where the camera points.") },
        { value = "auto", label = tr("Auto"), text = tr("360° Movement out of combat. In combat, Tank for tanks, Face Forward for healers and ranged, 360° for melee.") },
        { value = "custom", label = tr("Custom"), text = tr("Set the strafe angles and turning below yourself.") },
    } })
add({ key = "gameMovementRole", needs = needsAuto, tab = "controls", section = "Movement Settings", kind = "toggle",
    label = tr("Use your group role in dungeons."), apply = gameRole,
    text = tr("In dungeons and raids, Auto goes by the role you joined as.") })
add({ key = "gameMoveAngle", tab = "controls", section = "Movement Settings", kind = "range", label = tr("Strafe angle"),
    min = 0, max = 180, step = 5, format = degrees, apply = gameMember("gameMoveAngle"),
    text = tr("Below this stick angle you strafe. Past it, you turn to face the stick.") .. GAME_TIP })
add({ key = "gameMoveAngleCombat", tab = "controls", section = "Movement Settings", kind = "range", label = tr("Strafe angle in combat"),
    min = 0, max = 180, step = 5, format = degrees, apply = gameMember("gameMoveAngleCombat"),
    text = tr("The same, in combat.") .. GAME_TIP })
add({ key = "gameTurnWithCamera", tab = "controls", section = "Movement Settings", kind = "choice", label = tr("Turn with the camera"),
    apply = gameMember("gameTurnWithCamera"), text = tr("When turning the camera also turns your character.") .. GAME_TIP,
    values = {
        { value = 0, label = tr("When moving") },
        { value = 1, label = tr("When moving or fighting") },
        { value = 3, label = tr("Moving, fighting or casting"), text = tr("Out of a fight, casting doesn't turn you.") },
        { value = 2, label = tr("Always") },
    } })
add({ key = "gameFaceMount", tab = "controls", section = "Movement Settings", kind = "toggle",
    label = tr("Face where you go when mounted, swimming or flying."), apply = gameMember("gameFaceMount"),
    text = tr("Always run toward the stick on a mount, in water and in the air. Applies out of combat.") .. GAME_TIP })
add({ key = "gameRunThreshold", tab = "controls", section = "Movement Settings", kind = "range", label = tr("Run threshold"),
    min = 10, max = 90, step = 5, format = percent, apply = gameMember("gameRunThreshold"),
    text = tr("How far you tilt the stick before you run instead of walk.") .. GAME_TIP })

add({ key = "gameYawSpeed", tab = "controls", section = "3rd Person Camera", kind = "range", label = tr("Camera Speed (Stick)"),
    min = 50, max = 500, step = 10, format = hundredths, apply = gameMember("gameYawSpeed"),
    text = tr("How fast the right stick turns the camera left and right.") .. GAME_TIP })
add({ key = "gamePitchSpeed", tab = "controls", section = "3rd Person Camera", kind = "range", label = tr("Vertical camera speed"),
    min = 50, max = 500, step = 10, format = hundredths, apply = gameMember("gamePitchSpeed"),
    text = tr("How fast the right stick tilts the camera up and down.") .. GAME_TIP })
add({ key = "gameInvertY", tab = "controls", section = "3rd Person Camera", kind = "toggle", label = tr("Reverse Y-axis."),
    apply = gameMember("gameInvertY"), text = tr("Pushing the right stick up tilts the camera down.") .. GAME_TIP })
add({ key = "gameInvertX", tab = "controls", section = "3rd Person Camera", kind = "toggle", label = tr("Reverse X-axis."),
    apply = gameMember("gameInvertX"), text = tr("Pushing the right stick left turns the camera right.") .. GAME_TIP })
add({ key = "gameMaxZoom", tab = "controls", section = "3rd Person Camera", kind = "range", label = tr("Maximum zoom"),
    min = 100, max = 260, step = 10, format = hundredths, apply = gameMember("gameMaxZoom"),
    text = tr("How far out the camera can zoom.") .. GAME_TIP })
add({ key = "gamePivotOff", tab = "controls", section = "Camera Pivot", kind = "toggle", label = tr("Disable camera pivot."),
    apply = gameMember("gamePivotOff"),
    text = tr("The camera stays where you put it instead of swinging behind you as you run.") .. GAME_TIP })
add({ key = "gamePivotDelay", tab = "controls", section = "Camera Pivot", kind = "range", label = tr("Pivot return delay"),
    min = 0, max = 200, step = 5, format = delay, apply = gameMember("gamePivotDelay"),
    text = tr("How long the camera waits after you move it before swinging back behind you.") .. GAME_TIP })
add({ key = "gamePivotSpeed", tab = "controls", section = "Camera Pivot", kind = "range", label = tr("Pivot speed"),
    min = 25, max = 300, step = 5, format = hundredths, apply = gameMember("gamePivotSpeed"),
    text = tr("How fast the camera swings behind you.") .. GAME_TIP })
add({ key = "gameCameraAdjust", tab = "controls", section = "Standard Type Camera Auto-adjustment", kind = "choice",
    label = tr("Auto-adjustment"), apply = gameMember("gameCameraAdjust"),
    text = tr("When the camera turns to follow you while camera pivot is disabled.") .. GAME_TIP,
    values = {
        { value = "moving", label = tr("Only When Moving") },
        { value = "always", label = tr("Always") },
        { value = "never", label = tr("Never") },
    } })
add({ key = "gameCameraY", tab = "controls", section = "Standard Type Camera Auto-adjustment", kind = "toggle",
    label = tr("Enable Y-axis auto-adjustment."), apply = gameMember("gameCameraY"),
    text = tr("With Only When Moving, the camera also levels its height as you move.") .. GAME_TIP })

do
    local function weaponChanged()
        xiv.Weapon.refresh()
    end
    add({ key = "weaponSheathe", tab = "controls", section = "Character Settings", kind = "toggle",
        label = tr("Auto-sheathe weapon when not in battle."), apply = weaponChanged,
        text = tr("Puts your weapon away once you've been out of a fight for a while. Casting and fishing hold it off.") })
    add({ key = "weaponSheatheDelay", needs = offUnless("weaponSheathe", tr("Auto-sheathe")), tab = "controls",
        section = "Character Settings", kind = "range", label = tr("Auto-sheathe Delay"), min = 1, max = 30, step = 1,
        format = function(value) return tr("%1 s", value) end, apply = weaponChanged,
        text = tr("How long after a fight, or after you draw it yourself, your weapon goes away.") })
    add({ key = "weaponDraw", tab = "controls", section = "Character Settings", kind = "toggle",
        label = tr("Draw weapon when a fight starts."), apply = weaponChanged,
        text = tr("Draws your weapon as you enter a fight. Hunters draw their bow or gun.") })
end

add({ key = "gameFullAuto", tab = "targeting", section = "Auto-target Settings", kind = "toggle", label = tr("Enable full auto-target."),
    apply = gameMember("gameFullAuto"), text = tr("An enemy that attacks you while you have no target becomes your target.") .. GAME_TIP })
add({ key = "gameAutoTarget", tab = "targeting", section = "Auto-target Settings", kind = "toggle",
    label = tr("Auto-target according to priority."), apply = gameMember("gameAutoTarget"),
    text = tr("Using an action with no target picks one for you.") .. GAME_TIP })
add({ key = "gameAutoPriority", tab = "targeting", section = "Auto-target Settings", kind = "choice", label = tr("Auto-target Priority"),
    apply = gameMember("gameAutoPriority"), text = tr("Which enemy gets picked for you.") .. GAME_TIP,
    values = {
        { value = 1, label = tr("Line of Sight"), text = tr("The enemy in front of you.") },
        { value = 2, label = tr("Closest Range"), text = tr("Any enemy around you, nearest first.") },
    } })
add({ key = "gameTargetType", tab = "targeting", section = "Target Type: Target Closest Enemies", kind = "choice", label = tr("Target type"),
    apply = gameMember("gameTargetType"), text = tr("The order next-enemy targeting steps through.") .. GAME_TIP,
    values = {
        { value = 1, label = tr("Type 1: Ignore Depth"), text = tr("Enemies anywhere on screen, whatever their distance.") },
        { value = 0, label = tr("Type 2: Cone"), text = tr("Enemies in a cone in front of you, nearest first.") },
    } })
add({ key = "gameCombatLock", tab = "targeting", section = "Target Type: Target Closest Enemies", kind = "choice",
    label = tr("Stay on enemies in the fight"), apply = gameMember("gameCombatLock"),
    text = tr("While fighting, skip enemies that aren't part of the fight.") .. GAME_TIP,
    values = {
        { value = 0, label = tr("Off") },
        { value = 1, label = tr("Enemies in combat") },
        { value = 2, label = tr("Enemies fighting you") },
    } })
add({ key = "targetSmart", tab = "targeting", section = "Target Type: Target Closest Enemies", kind = "toggle",
    label = tr("Target what you point at first."), combat = true, apply = smartChanged,
    text = tr("With no enemy targeted, cycling takes the enemy under the cursor or your soft target first. With one targeted, it always moves on to the next.") })
add({ key = "xhbTargetCycle", needs = needsCrossbar, tab = "targeting", section = "Target Type: Target Closest Enemies",
    kind = "toggle", label = tr("Cycle enemies with L2/R2 + R1."), combat = true, apply = crossbarChanged,
    text = tr("While you hold a cross hotbar trigger, R1 targets the next enemy and L1 the previous one.") })
add({ key = "gameSoftEnemy", tab = "targeting", section = "Soft Targeting", kind = "choice", label = tr("Enemy soft target"),
    apply = gameMember("gameSoftEnemy"), text = tr("When the enemy you face is picked out for you, shown by the soft target ring.") .. GAME_TIP,
    values = {
        { value = 0, label = tr("Off") },
        { value = 1, label = tr("With a gamepad") },
        { value = 2, label = tr("With keyboard and mouse") },
        { value = 3, label = tr("Always") },
    } })
add({ key = "gameSoftFriend", tab = "targeting", section = "Soft Targeting", kind = "choice", label = tr("Friendly soft target"),
    apply = gameMember("gameSoftFriend"), text = tr("When the friend you face is picked out for you.") .. GAME_TIP,
    values = {
        { value = 0, label = tr("Off") },
        { value = 1, label = tr("With a gamepad") },
        { value = 2, label = tr("With keyboard and mouse") },
        { value = 3, label = tr("Always") },
        { value = 4, label = tr("Out of fights"), text = tr("XIV+: picks out the friend you face while you're out of a fight, with a gamepad, and never in one, so your spells keep to your real target.") },
    } })
add({ key = "gameSoftForce", tab = "targeting", section = "Soft Targeting", kind = "choice", label = tr("Make it your target"),
    apply = gameMember("gameSoftForce"), text = tr("Whether your soft target becomes your actual target.") .. GAME_TIP,
    values = {
        { value = 0, label = tr("Off") },
        { value = 1, label = tr("Enemies") },
        { value = 2, label = tr("Friends") },
    } })
add({ key = "xhbAutoAttack", needs = needsCrossbar, tab = "targeting", section = "Actions", kind = "toggle",
    label = tr("Auto-attack with harmful actions."), combat = true, apply = crossbarChanged,
    text = tr("Harmful actions from the cross hotbar start your auto-attack too. Crowd control and actions used from stealth don't.") })
add({ key = "xhbAttackHold", needs = needsCrossbar, tab = "targeting", section = "Actions", kind = "toggle",
    label = tr("Attack never turns off."), combat = true, apply = crossbarChanged,
    text = tr("Pressing Attack or Shoot again from the cross hotbar, or Interact on the enemy you have targeted, never stops your auto-attack.") })
add({ key = "interactNew", tab = "targeting", section = "Actions", kind = "choice", label = tr("Interact on a new enemy"),
    combat = true, apply = function() xiv.Keybinds.selectKeys() end,
    text = tr("What Interact does to the enemy in front of you when you don't have a live enemy targeted."),
    values = {
        { value = "attack", label = tr("Target and attack"), text = tr("Targets it and starts your auto-attack at once, as the game does.") },
        { value = "ranged", label = tr("Target only, when you'd shoot"), text = tr("With a bow, gun, crossbow, thrown weapon or wand equipped, the first press only targets it, so you don't shoot it from afar by accident. Press Interact again to attack.") },
        { value = "target", label = tr("Target only"), text = tr("The first press only targets it, whatever you wield. Press Interact again to attack.") },
    } })
add({ key = "gameKeepAttack", tab = "targeting", section = "Actions", kind = "toggle",
    label = tr("Keep auto-attacking when you change targets."), apply = gameMember("gameKeepAttack"),
    text = tr("Auto-attack follows your new target.") .. GAME_TIP })
add({ key = "gameSelfCast", tab = "targeting", section = "Actions", kind = "toggle",
    label = tr("Use helpful actions on yourself with no friend targeted."), apply = gameMember("gameSelfCast"),
    text = tr("A heal cast with an enemy or nothing targeted lands on you.") .. GAME_TIP })
add({ key = "gameGroundCursor", tab = "targeting", section = "Actions", kind = "choice", label = tr("Ground target aiming"),
    apply = gameMember("gameGroundCursor"), text = tr("How you aim spells cast on the ground.") .. GAME_TIP,
    values = {
        { value = 0, label = tr("Off") },
        { value = 1, label = tr("Gamepad cursor") },
        { value = 2, label = tr("Cursor starts on target") },
    } })

local function navChanged()
    if xiv.PartyNav then
        xiv.PartyNav.refresh()
    end
end

local needsNav = offUnless("nav", tr("D-pad targeting"))

add({ key = "nav", tab = "targeting", section = "D-pad Targeting", kind = "toggle", label = tr("Enable D-pad targeting."),
    apply = navChanged,
    text = tr("With no trigger held, the D-pad picks party members and enemies. When off, the D-pad keeps its usual actions.") })
add({ key = "navDpad", needs = needsNav, tab = "targeting", section = "D-pad Targeting", kind = "choice", label = tr("D-pad mode"),
    apply = navChanged, text = tr("What the D-pad does with no trigger held."),
    values = {
        { value = "target", label = tr("Targeting"), text = tr("Up and down cycle through your party, left and right through enemies.") },
        { value = "healer", label = tr("Healer"), text = tr("Each direction moves to the next party or raid frame that way. Flick the right stick to cycle enemies.") },
        { value = "spec", label = tr("Per spec"), text = tr("Healer when most of your talent points are in healing. Targeting otherwise.") },
    } })
add({ key = "navPets", tab = "targeting", section = "D-pad Targeting", kind = "toggle", label = tr("Include pets."),
    needs = function()
        local off = needsNav()
        if off then
            return off
        end
        if xiv.PartyList.skipsPets() then
            return tr("Off while the party list skips pets.")
        end
        return nil
    end,
    apply = navChanged,
    text = tr("Pets come after party members as you cycle, and the Healer D-pad stops on them. Pets in the party list always count.") })
add({ key = "navRaid", needs = needsNav, tab = "targeting", section = "D-pad Targeting", kind = "toggle",
    label = tr("Cycle through the raid with L1 and left or right."), apply = navChanged,
    text = tr("In a raid, hold L1 and press left or right to cycle through the other groups.") })
do
    local filters = {
        { value = "all", label = tr("All"), text = tr("The enemies, then the friends, then the enemies again, nearest first.") },
        { value = "friends", label = tr("Friends"), text = tr("Friendly players and NPCs.") },
        { value = "enemies", label = tr("Enemies"), text = tr("Enemies only.") },
        { value = "party", label = tr("Party"), text = tr("Your party members.") },
        { value = "players", label = tr("Players"), text = tr("Friendly players.") },
        { value = "keep", label = tr("No change"), text = tr("Keeps the filter you were using.") },
    }
    add({ key = "filterSheathed", needs = needsNav, tab = "targeting", section = "Target Filter Settings", kind = "choice",
        label = tr("While weapon is sheathed"), values = filters, apply = navChanged,
        text = tr("What the D-pad cycles through when you sheathe your weapon. A Target Filter button changes it until you next draw or sheathe.") })
    add({ key = "filterDrawn", needs = needsNav, tab = "targeting", section = "Target Filter Settings", kind = "choice",
        label = tr("While weapon is drawn"), values = filters, apply = navChanged,
        text = tr("What the D-pad cycles through when you draw your weapon or a fight starts. A fight always counts as drawn.") })
end
add({ key = "navTargetSelect", needs = needsNav, tab = "targeting", section = "Target Circle Settings", kind = "toggle",
    label = tr("Switch target circle to target select."), apply = navChanged,
    text = tr("When on, the D-pad changes your target. When off, it marks a party member with a target circle, so your next helpful action goes to them and you keep your enemy targeted.") })
add({ key = "navKeep", needs = needsNav, tab = "targeting", section = "Target Circle Settings", kind = "toggle",
    label = tr("Keep the target circle after an action."), apply = navChanged,
    text = tr("The target circle stays on after each helpful action, until you pick someone else or press Cancel.") })

local function dutyChanged()
    xiv.DutyList.changed()
end

local needsDutyList = offWhileDefault("dutyList", tr("Duty List"))

add({ key = "mainMenu", tab = "gamepad", section = "Main Menu", kind = "choice", label = tr("Main menu"),
    apply = menuKeyChanged,
    text = tr("Choose what Open Main Menu opens. It's Start until you change it under Keybind."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Opens this main menu. In combat, it opens the default menu.") },
        { value = "game", label = tr("Default"), text = tr("Start opens the default menu. Open this one from the Esc menu or with /xiv.") },
    } })

do
    local function controlsChanged()
        xiv.Pad.apply()
    end

    local needsSetChange = needsAll(needsCrossbar, offUnless("xhbSetChange", tr("Change sets with R1")))

    local KEYBIND_OFF = {
        xhbLeft = needsCrossbar,
        xhbRight = needsCrossbar,
        setPick = needsSetChange,
        setNext = needsCrossbar,
        setPrev = needsCrossbar,
        dutyAction = needsAll(needsCrossbar, offUnless("xhbDuty", tr("duty action input"))),
        editHotbar = needsAll(needsCrossbar, offUnless("xhbEdit", tr("edit mode"))),
        navUp = needsNav,
        navDown = needsNav,
        navLeft = needsNav,
        navRight = needsNav,
        navMod = needsAll(needsNav, offUnless("navRaid", tr("raid cycling"))),
        navConfirm = needsNav,
        navCancel = needsNav,
        navNext = needsNav,
        navPrev = needsNav,
        hudSelect = needsAll(needsDutyList, offUnless("dutyNav", tr("Controller cursor"))),
        mainMenu = offWhileDefault("mainMenu", tr("Main menu")),
    }

    local function controlsPreset()
        xiv.Controls.switch()
        controlsChanged()
    end

    add({ key = "controls", tab = "bind_movement", kind = "choice", label = tr("Preset"),
        combat = true, apply = controlsPreset,
        text = tr("Sets every row on these tabs. Each preset keeps the rows you change while it's chosen, so switching back brings your changes back."),
        values = {
            { value = "xivforever", label = tr("XIV Forever"), text = tr("The cross hotbar on L2 and R2, sets and enemy targeting on R1, shortcuts on L1 + R1, and the face buttons, L1 and the D-pad's game uses left to the game.") },
            { value = "xiv", label = tr("XIV"), text = tr("Every button where XIV puts it. A selects a target and then acts on it, B cancels, X opens the map and Y jumps. L1 starts auto-run while you move and holds the shortcuts: L1 + R1 draws your weapon or dismounts, L1 + right stick zooms, L1 + D-pad up and down step through the enemies fighting you, L1 + a face button picks what D-pad left and right cycle, L1 + Back hides the interface and L1 + Start takes a screenshot. L3 draws your weapon and R3 changes the camera.") },
            { value = "wow", label = tr("WoW"), text = tr("The game's own controller layout beside the cross hotbar on L2 and R2. L1 and R1 hold the game's friendly and enemy targeting, L1 + R1 holds its shortcuts, with D-pad left and right changing sets, and the face buttons and D-pad do what the game gives them. L3 starts auto-run, R3 pings, Back puts the cursor on the Duty List and Start opens the game's radial menu.") },
        } })

    add({ id = "controlsReset", tab = "bind_movement", kind = "action", label = tr("Reset to Preset"), button = tr("Reset"),
        ask = tr("Put every row on these tabs back where the chosen preset has it? Your changes to the other presets stay."),
        run = function()
            xiv.Controls.reset()
            controlsChanged()
        end,
        text = tr("Puts every row on these tabs back where the chosen preset has it. Your changes to the other presets stay.") })

    local KEYBIND_TIP = tr(" To set it, press A, hold any of L1, R1, L2, R2, Back and Start, then press and let go of a button. A key works too.")

    for _, action in ipairs(xiv.Actions.LIST) do
        add({ key = xiv.Controls.PREFIX .. action.key, chord = action.key, tab = "bind_" .. action.tab, kind = "chord",
            label = action.label, needs = KEYBIND_OFF[action.key], combat = true, apply = controlsChanged,
            text = action.help .. KEYBIND_TIP })
    end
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
        return tr("Off unless Control guide is set to XIV Forever.")
    end
    return nil
end

local GUIDE_TIP = tr(" Shows the guide for a few seconds as you change it.")

add({ key = "guide", tab = "gamepad", section = "Control Guide", kind = "choice", label = tr("Control guide"),
    apply = guideChanged,
    text = tr("XIV+: what your buttons do right now, top left, in place of the game's controller legend. It changes while you hold L1, R1 or both, lists the Duty List cursor's buttons while it's on the list, and hides while you hold L2 or R2, in menus and with a keyboard and mouse."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Shows the XIV Forever control guide.") },
        { value = "game", label = tr("Default"), text = tr("Shows the game's controller legend, when it's on in the game's settings.") },
        { value = "none", label = tr("Hidden"), text = tr("No guide at all.") },
    } })
add({ key = "guideBacking", needs = needsGuide, tab = "gamepad", section = "Control Guide", kind = "choice",
    label = tr("Background"), apply = guideShow,
    text = tr("What sits behind the guide's text.") .. GUIDE_TIP,
    values = {
        { value = "bare", label = tr("None"), text = tr("Cream text with the HUD's glow and nothing behind it.") },
        { value = "blue", label = tr("Blue"), text = tr("A soft blue glow behind each line that runs into the next, in the blue of the cross hotbar's help, with white text.") },
        { value = "pills", label = tr("Pills"), text = tr("A blue pill behind each label, as the cross hotbar's help draws them.") },
        { value = "duty", label = tr("Duty List"), text = tr("A fainter blue glow behind each line with the Duty List's pale blue text.") },
    } })

local function hintsChanged()
    xiv.MenuView.setStyle(xiv.Pad.style())
    xiv.Keybinds.hints()
    viewChanged()
    xiv.ControlGuide.changed()
end

add({ key = "buttonHints", tab = "gamepad", section = "Button Hints", kind = "choice", label = tr("Button icons"),
    apply = hintsChanged,
    text = tr("How XIV Forever draws buttons: on the cross hotbar, in the control guide and menus, and over what you can use in front of you, where it shows the button that uses it."),
    values = {
        { value = "auto", label = tr("Auto"), text = tr("Matches your controller: letters on Xbox-style pads, shapes on PlayStation pads.") },
        { value = "native", label = tr("Auto (Native)"), text = tr("As Auto, but the game draws its own icon over what you can use. It shows the game's interact button, even when Select Target is on another button.") },
        { value = "letters", label = tr("Letters"), text = tr("A, B, X and Y on every pad.") },
        { value = "shapes", label = tr("Shapes"), text = tr("Cross, circle, square and triangle on every pad.") },
    } })

local function needsMenuGuard()
    if not xiv.Addons.menuGuard() then
        return tr("Needs the XIV Forever Menus addon.")
    end
    return nil
end

add({ key = "sellGreys", tab = "other", section = "Merchants", kind = "toggle", label = tr("Sell grey items to merchants."),
    text = tr("XIV+: talking to a merchant sells the grey items in your bags, and chat says what they brought. A bag set to ignore Sell Junk keeps its items, and so does anything Polestar says a quest still needs.") })
add({ key = "autoRepair", tab = "other", section = "Merchants", kind = "toggle", label = tr("Repair gear at merchants."),
    text = tr("XIV+: talking to a merchant who repairs fixes all your gear with your own money, after the grey items are sold. Chat shows the cost.") })
add({ key = "eventLog", tab = "other", section = "Troubleshooting", kind = "toggle", label = tr("Keep an event log."),
    text = tr("Records button presses and other events so problems can be tracked down. Type /xiv mark the moment something goes wrong.") })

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

add({ key = "textFont", tab = "appearance", section = "Appearance", kind = "choice", label = tr("Text font"),
    apply = appearanceChanged, login = worldNamesLogin, values = function() return xiv.Appearance.fonts() end,
    text = tr("The font for names, labels and other words on the target and focus bars, party list, nameplates, cast bar, damage numbers and loot pop-ups. Zone titles and banners keep their own lettering. XIV keeps each element's own font. Fonts other addons share through LibSharedMedia are listed too.") })
add({ key = "numberFont", tab = "appearance", section = "Appearance", kind = "choice", label = tr("Number font"),
    apply = appearanceChanged, values = function() return xiv.Appearance.fonts() end,
    text = tr("The font for levels, HP and MP, percentages, cast and status timers, stack counts, damage numbers and EXP. XIV keeps each element's own font.") })
add({ key = "textScale", tab = "appearance", section = "Appearance", kind = "range", label = tr("Text size"),
    min = 70, max = 160, step = 5, format = percent, apply = appearanceChanged,
    text = tr("Scales the text on the same elements, and the level and letter marks on nameplates with it. Each line keeps its baseline, so labels stay on their bars and grow upward. Status timers and stack counts keep their room between icons, so they take their sizes from Status icons instead. Zone titles and banners keep their size.") })
add({ key = "textEdge", tab = "appearance", section = "Appearance", kind = "choice", label = tr("Text outline"),
    apply = appearanceChanged, text = tr("The edge around XIV Forever's text."),
    values = {
        { value = "xiv", label = tr("XIV"), text = tr("Each element keeps its own edge: a soft colored glow on names and numbers, as in the original.") },
        { value = "outline", label = tr("Thin"), text = tr("A thin black outline.") },
        { value = "thick", label = tr("Thick"), text = tr("A thick black outline.") },
        { value = "none", label = tr("None"), text = tr("No outline or glow.") },
    } })
add({ key = "colorSoftness", tab = "appearance", section = "Appearance", kind = "range", label = tr("Color softness"),
    min = 0, max = 80, step = 5, format = percent, apply = appearanceChanged,
    text = tr("Mixes XIV+ colors toward grey, so class and dispel colors sit quieter. 0% is full color. It applies to the XIV+ edges on your status effects.") })
add({ key = "colorBrightness", tab = "appearance", section = "Appearance", kind = "range", label = tr("Color brightness"),
    min = 40, max = 100, step = 5, format = percent, apply = appearanceChanged,
    text = tr("How bright XIV+ colors are. 100% is full brightness.") })
add({ key = "money", tab = "appearance", section = "Appearance", kind = "choice", label = tr("Money"),
    text = tr("How amounts of money read in your bags, bank and mail, at a merchant, in the trade and loot windows, in item tooltips, quest windows, conversations, loot pop-ups and merchant lines in chat."),
    values = {
        { value = "coins", label = tr("Gold, silver, copper"), text = tr("The game's own: 1g 23s 45c.") },
        { value = "gil", label = tr("Gil"), text = tr("XIV's gil, one for each copper: 12,345 gil.") },
    }, apply = function()
        xiv.Inventory.apply()
        xiv.Bank.apply()
        xiv.Shop.apply()
        xiv.Mail.apply()
        xiv.Trade.apply()
        xiv.Loot.apply()
    end })

schema.SIZES = { "xhbScale", "xhbWXLScale", "xhbWXRScale", "paramScale", "expScale", "restedSize", "castBarScale",
    "jobGaugeScale", "statusScale", "statusRowScale", "statusOtherScale", "statusDebuffsScale", "targetScale",
    "focusScale", "partyScale", "dutyScale", "progressScale", "talkScale", "guideScale", "bannerSize",
    "bannerZoneSize", "countdownSize", "obtainedSize" }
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
    if entry.start then
        return entry.start()
    end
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

add({ key = "uiSize", tab = "appearance", section = "Default UI Size", kind = "range", label = tr("Default Size"),
    min = 60, max = 140, step = 5, format = percent,
    text = tr("The size Default puts each element on HUD Layout back to. Sizes you've changed stay until you choose Apply All. Nameplates, damage numbers and text size keep their own.") })
add({ id = "uiSizeAll", tab = "appearance", section = "Default UI Size", kind = "action",
    label = tr("Apply Change to All UI Components"), button = tr("Apply All"),
    ask = tr("Set every element to the Default Size? Sizes you've changed are replaced, and each element moves to keep its gaps."),
    settles = { "uiSize" },
    run = function()
        for _, key in ipairs(schema.SIZES) do
            local entry = schema.byKey[key]
            schema.resize(key, schema.clamp(entry, schema.default(entry)))
        end
    end,
    text = tr("Sets every element on HUD Layout to the Default Size, including the ones you've resized, and moves each one away from or toward its anchor by the same share, so elements keep their gaps instead of growing into each other. The rested moon on the EXP bar keeps the bar's size.") })

local function classIconsChanged()
    xiv.PartyList.changed()
    xiv.PartyList.preview()
    xiv.Nameplates.changed()
end

local function needsModels()
    if xiv.setting("partyPortrait") ~= "model" then
        return tr("Off until Party list is set to 3D portrait.")
    end
    return nil
end

local function needsCustomIcons()
    if xiv.setting("classIcons") ~= "custom" then
        return tr("Off until Class icons is set to Custom.")
    end
    return nil
end

add({ key = "classIcons", tab = "appearance", section = "Class icons", kind = "choice", label = tr("Class icons"),
    apply = classIconsChanged,
    text = tr("The icons left of names on the party list and on players' nameplates. Party list and Nameplates below can show portraits instead. Display class icons under Party List and Class icon under Nameplate Settings turn them off."),
    values = {
        { value = "xiv", label = tr("XIV"), text = tr("Each class takes the XIV job closest to it: Warrior, Paladin, Archer, Rogue, White Mage, Sage, Black Mage, Summoner and Conjurer.") },
        { value = "wow", label = tr("WoW"), text = tr("The game's own class icons.") },
        { value = "framed", label = tr("WoW framed"), text = tr("The game's own class icons inside the XIV bronze frame.") },
        { value = "custom", label = tr("Custom"), text = tr("Choose each class's icon below, from every XIV job and every WoW class, framed or not.") },
    } })
add({ key = "partyPortrait", tab = "appearance", section = "Class icons", kind = "choice", label = tr("Party list"),
    apply = classIconsChanged,
    text = tr("What the party list shows left of each member's name. A member too far away to see, or offline, shows their class icon."),
    values = {
        { value = "icon", label = tr("Class icon"), text = tr("Their class icon, as Class icons sets it.") },
        { value = "portrait", label = tr("Portrait"), text = tr("Their face, as on the game's unit frames, inside the XIV bronze frame.") },
        { value = "model", label = tr("3D portrait"), text = tr("Their head, moving and blinking, inside the XIV bronze frame.") },
    } })
add({ key = "platePortrait", tab = "appearance", section = "Class icons", kind = "choice", label = tr("Nameplates"),
    apply = classIconsChanged,
    text = tr("What players' nameplates show left of the name. A player too far away to see shows their class icon."),
    values = {
        { value = "icon", label = tr("Class icon"), text = tr("Their class icon, as Class icons sets it.") },
        { value = "portrait", label = tr("Portrait"), text = tr("Their face, as on the game's unit frames, inside the XIV bronze frame.") },
    } })
add({ key = "portraitBack", tab = "appearance", section = "Class icons", kind = "choice", label = tr("3D portrait background"),
    needs = needsModels, apply = classIconsChanged,
    text = tr("What shows behind each head on the party list. Flat portraits bring their own black background."),
    values = {
        { value = "role", label = tr("Role"), text = tr("Blue for tanks, green for healers and red for everyone else, as on XIV job icons. In a group finder group each member's chosen role decides; elsewhere your own talents decide yours and a member's class decides theirs: warriors and paladins count as tanks, priests, shamans and druids as healers.") },
        { value = "class", label = tr("Class"), text = tr("The same shading in each member's class color.") },
        { value = "black", label = tr("Black"), text = tr("Plain black.") },
    } })
for _, class in ipairs(xiv.JobIcons.CLASSES) do
    if class.playable then
        add({ key = class.key, tab = "appearance", section = "Class icons", kind = "choice", label = class.label,
            needs = needsCustomIcons, apply = classIconsChanged, swatches = true, picker = true,
            values = xiv.JobIcons.CHOICES, text = tr("The icon every %1 shows.", class.label) })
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

local TARGET_TIP = tr(" Shows a sample bar for a few seconds while you have no target.")
local FOCUS_TIP = tr(" Shows a sample bar for a few seconds while you have no focus.")

add({ key = "targetBar", tab = "target", section = "Target bar", kind = "choice", label = tr("Target bar"),
    apply = targetShow,
    text = tr("A slim bar across the top of the screen with your target's HP, casts and status effects."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Shows the XIV Forever target and focus bars.") },
        { value = "game", label = tr("Default"), text = tr("Leaves your target frames as they are.") },
    } })
local needsTarget = offWhileDefault("targetBar", tr("Target bar"))

local function needsTargetStatuses()
    local off = needsTarget()
    if off then
        return off
    end
    if xiv.setting("targetStatuses") == "none" then
        return tr("Off while Status effects is set to None.")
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

target({ key = "targetColors", kind = "choice", label = tr("Colors"),
    text = tr("How the bar, its name and the target's target are colored."),
    values = {
        { value = "xiv", label = tr("XIV"), text = tr("By how the target stands with you: yellow enemies that turn pink once they fight, blue players and green NPCs, as in the original.") },
        { value = "plus", label = tr("XIV+"), text = tr("Players take their class color, softened by Color softness and Color brightness under Appearance. Everything else keeps the XIV colors.") },
    } })
target({ key = "targetPercent", kind = "toggle", label = tr("Display target's remaining HP percentage."),
    text = tr("In combat, shows an enemy's HP percentage in place of its level.") })
target({ key = "targetMark", kind = "toggle", label = tr("Display the target's raid marker."),
    text = tr("The skull, cross or other marker someone put on your target, before its name.") })
target({ key = "targetCast", kind = "toggle", label = tr("Display the target's casts."),
    text = tr("The cast bar above the right end of the bar, with the spell's name. Casts you can interrupt get a pulsing ring.") })
target({ key = "targetTot", kind = "toggle", label = tr("Display the target's target."),
    text = tr("Who your target is looking at, after two arrows at the right end of the bar.") })
target({ key = "targetDots", kind = "toggle", label = tr("Display damage left on your DoTs."),
    text = tr("XIV+: darkens the part of the target's and focus's HP bar that your damage over time will still take. It's an estimate from your casts and the game's spell data, and the damage meter refines it after each fight.") })
target({ key = "targetStatuses", kind = "choice", label = tr("Status effects"), apply = function()
        xiv.TargetBar.changed()
    end,
    text = tr("Which of the target's statuses show under the bar."),
    values = {
        { value = "all", label = tr("All"), text = tr("Buffs, then debuffs, as in the original.") },
        { value = "debuffs", label = tr("Debuffs only"), text = tr("Only the target's debuffs.") },
        { value = "none", label = tr("None"), text = tr("No statuses under the bar.") },
    } })
target({ key = "targetMine", needs = needsTargetStatuses, kind = "toggle",
    label = tr("Display only detrimental effects you inflict on target."),
    text = tr("Shows only the debuffs you and your pet applied. Buffs still show.") })
target({ key = "targetStatusSize", needs = needsTargetStatuses, kind = "range", label = tr("Status size"), min = 50,
    max = 200, step = 5, format = percent,
    text = tr("The size of the statuses under the bar, against the bar. Element Size under HUD Layout scales both.") })
target({ key = "targetLength", kind = "range", label = tr("Bar length"), min = 50, max = 200, step = 5, format = percent,
    text = tr("How long the HP bar is. The cast bar and the target's target keep to its right end, and statuses wrap at its length.") })
target({ key = "targetThickness", kind = "range", label = tr("Bar thickness"), min = 4, max = 16, step = 1,
    format = pixels, text = tr("How thick the HP bar is. 7 is the original.") })
placeRows(add, { tab = "hudTarget", section = "Target bar", apply = targetShow, tip = TARGET_TIP }, "target",
    tr("the target bar"), 5, 2)
add({ key = "targetScale", tab = "hudTarget", section = "Target bar", kind = "range", label = tr("Element Size"), min = 50,
    max = 200, step = 5, format = percent, apply = targetShow,
    text = tr("The bar's size.") .. TARGET_TIP })
add({ key = "targetAlpha", tab = "hudTarget", section = "Target bar", kind = "range", label = tr("Transparency"), min = 0,
    max = 100, step = 1, format = plain, apply = targetShow,
    text = tr("How see-through the bar is. 100 is invisible.") .. TARGET_TIP })
add({ key = "focusBar", needs = needsTarget, tab = "target", section = "Focus target bar", kind = "toggle",
    label = tr("Focus target bar"), apply = targetChanged,
    text = tr("A smaller bar for your focus target.") })

local function needsFocus()
    local off = needsTarget()
    if off then
        return off
    end
    if not xiv.setting("focusBar") then
        return tr("Off while Focus target bar is off.")
    end
    return nil
end

add({ key = "focusHead", needs = needsFocus, tab = "target", section = "Focus target bar", kind = "toggle",
    label = tr("Display the FOCUS TARGET label."), apply = targetChanged,
    text = tr("The small label above the focus bar.") })
add({ key = "focusCast", needs = needsFocus, tab = "target", section = "Focus target bar", kind = "toggle",
    label = tr("Display the focus target's casts."), apply = targetChanged,
    text = tr("The cast bar above the focus bar, with the spell's name. Casts you can interrupt get a pulsing ring.") })
add({ key = "focusTot", needs = needsFocus, tab = "target", section = "Focus target bar", kind = "toggle",
    label = tr("Display the focus target's target."), apply = targetChanged,
    text = tr("XIV+: who your focus is looking at, after two arrows.") })
add({ key = "focusTotSpot", tab = "target", section = "Focus target bar", kind = "choice",
    label = tr("Focus target's target position"), apply = targetChanged,
    needs = function()
        local off = needsFocus()
        if off then
            return off
        end
        if not xiv.setting("focusTot") then
            return tr("Off while Display the focus target's target is off.")
        end
        return nil
    end,
    text = tr("Where the focus target's target sits."),
    values = {
        { value = "below", label = tr("Below"), text = tr("Under the focus bar, ending where it ends.") },
        { value = "indent", label = tr("Below, indented"), text = tr("Under the focus bar, a step down and to the right.") },
        { value = "right", label = tr("Right"), text = tr("After the focus bar's right end, where the target bar shows the target's target. If it meets the minimap, move the focus bar left under HUD Layout.") },
    } })
add({ key = "focusLength", needs = needsFocus, tab = "target", section = "Focus target bar", kind = "range",
    label = tr("Bar length"), min = 50, max = 200, step = 5, format = percent, apply = targetChanged,
    text = tr("How long the focus bar's HP bar is.") })
placeRows(add, { tab = "hudTarget", section = "Focus target bar", apply = focusShow, tip = FOCUS_TIP }, "focus",
    tr("the focus bar"), 5, 2)
add({ key = "focusScale", tab = "hudTarget", section = "Focus target bar", kind = "range", label = tr("Element Size"), min = 50,
    max = 200, step = 5, format = percent, apply = focusShow,
    text = tr("The bar's size.") .. FOCUS_TIP })
add({ key = "focusAlpha", tab = "hudTarget", section = "Focus target bar", kind = "range", label = tr("Transparency"), min = 0,
    max = 100, step = 1, format = plain, apply = focusShow,
    text = tr("How see-through the bar is. 100 is invisible.") .. FOCUS_TIP })

add({ key = "arrow", tab = "markers", section = "Target arrow", kind = "toggle", label = tr("Target arrow"),
    text = tr("An arrow over your target. It needs nameplates turned on for that kind of unit."),
    apply = arrowChanged })
add({ key = "arrowSize", tab = "markers", section = "Target arrow", kind = "range", label = tr("Size"), min = 32,
    max = 160, step = 4, format = pixels, text = tr("How big the arrow is."), apply = arrowChanged })
add({ key = "arrowHeight", tab = "markers", section = "Target arrow", kind = "range", label = tr("Height"),
    min = -60, max = 80, step = 2, format = pixels, text = tr("How far above the nameplate the arrow's tip sits. On XIV Forever's nameplates, 4 px rests it on the name."),
    apply = arrowChanged })
add({ key = "arrowSlide", tab = "markers", section = "Target arrow", kind = "toggle", label = tr("Slide in"),
    text = tr("The arrow drops in and fades up when you pick a new target."), apply = arrowChanged })
add({ key = "arrowColor", tab = "markers", section = "Target arrow", kind = "choice", label = tr("Glow color"),
    values = arrowColors, apply = arrowChanged,
    text = tr("The glow color around the markers. Friendly NPCs glow green, players blue and the dead gray.") })
add({ key = "arrowAuto", tab = "markers", section = "Target arrow", kind = "toggle", label = tr("Auto-attack marker"),
    text = tr("A ring of two arrows above the target arrow while you auto-attack."),
    apply = arrowChanged })
add({ key = "focusArrow", tab = "markers", section = "Focus", kind = "toggle", label = tr("Focus marker"),
    text = tr("A marker over your focus target. Hidden while your focus is also your target."),
    apply = arrowChanged })
add({ key = "softRing", tab = "markers", section = "Soft target", kind = "toggle", label = tr("Soft target ring"),
    text = tr("A thin turning ring around your soft target. It grows as the target gets closer, so it stays around the body."),
    apply = arrowChanged })
add({ key = "ringNav", tab = "markers", section = "Soft target", kind = "toggle", label = tr("Ring on D-pad party picks"),
    text = tr("The ring also goes around the party member you pick with the D-pad, while their nameplate shows. In dungeons and raids the game keeps party nameplates from addons, so it can't show there."),
    apply = arrowChanged })
add({ key = "ringDrop", tab = "markers", section = "Soft target", kind = "range", label = tr("Ring offset"),
    min = -40, max = 200, step = 2, format = pixels, apply = arrowChanged,
    text = tr("How far below the nameplate the ring sits. This is for a unit about 20 yards from the camera: nearer ones push it further down, farther ones pull it up.") })
add({ key = "ringScale", tab = "markers", section = "Soft target", kind = "range", label = tr("Ring size"),
    min = 50, max = 200, step = 5, format = percent, apply = arrowChanged,
    text = tr("The ring's size. This is for a unit about 20 yards from the camera: nearer ones get a bigger ring, farther ones a smaller one.") })
local function partyListShow()
    xiv.PartyList.changed()
    xiv.PartyList.preview()
end

local needsPartyList = offWhileDefault("partyList", tr("Party list"))

local function needsPartyStatuses()
    local off = needsPartyList()
    if off then
        return off
    end
    if xiv.setting("partyStatuses") == "none" then
        return tr("Off while Status effects is set to None.")
    end
    return nil
end

local function needsPartyDebuffs()
    local off = needsPartyStatuses()
    if off then
        return off
    end
    if xiv.setting("partyStatuses") == "buffs" then
        return tr("Off while Status effects is set to Your buffs only.")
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

add({ key = "partyList", tab = "party", section = "Party list", kind = "choice", label = tr("Party list"),
    apply = partyListShow,
    text = tr("Your party at a glance: HP, MP, casts and status effects."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Shows the XIV Forever party list.") },
        { value = "game", label = tr("Default"), text = tr("Leaves your party frames as they are.") },
    } })
party({ key = "partyHideSolo", kind = "toggle", label = tr("Hide the list while you're solo."),
    text = tr("Shows the list only once you're in a group. Off, your own row stays up on its own, as in the original.") })
party({ key = "partyPets", kind = "choice", label = tr("Pets"),
    text = tr("Whether pets join the list under your party, the way a chocobo companion does. Click one, or move to it with the D-pad, to target it."),
    values = {
        { value = "none", label = tr("None"), text = tr("No pets in the list. Your pet keeps the game's pet frame.") },
        { value = "mine", label = tr("Your pet"), text = tr("XIV+: your pet joins the list under your party, in place of the game's pet frame, with no number, as a chocobo has. Solo, its row shows even while the list hides.") },
        { value = "all", label = tr("All pets"), text = tr("XIV+: every party member's pet joins the list under your party, yours first.") },
    } })
party({ key = "partyPetIcon", kind = "choice", label = tr("Pet icons"),
    needs = function()
        local off = needsPartyList()
        if off then
            return off
        end
        if xiv.setting("partyPets") == "none" then
            return tr("Off while Pets is set to None.")
        end
        if not xiv.setting("partyJob") then
            return tr("Off while Display class icons is off.")
        end
        return nil
    end,
    text = tr("What a pet shows where a member's class icon goes."),
    values = {
        { value = "portrait", label = tr("Portrait"), text = tr("XIV+: the pet's own face in the class icon frame.") },
        { value = "chocobo", label = tr("Chocobo"), text = tr("The chocobo icon a companion has in the original, for every pet.") },
    } })
party({ key = "partyPetPower", kind = "toggle", label = tr("Display pets' MP."),
    needs = function()
        local off = needsPartyList()
        if off then
            return off
        end
        if xiv.setting("partyPets") == "none" then
            return tr("Off while Pets is set to None.")
        end
        if xiv.setting("partyPower") == "none" then
            return tr("Off while MP is set to None.")
        end
        return nil
    end,
    text = tr("XIV+: an MP bar beside each pet's HP bar for its mana or focus. MP decides which pets get one, as for members. A chocobo has none.") })
party({ key = "partyPetCasts", kind = "toggle", label = tr("Display pets' casts."),
    needs = function()
        local off = needsPartyList()
        if off then
            return off
        end
        if xiv.setting("partyPets") == "none" then
            return tr("Off while Pets is set to None.")
        end
        return nil
    end,
    text = tr("A cast bar with the spell's name in place of a pet's name line while it casts, as a chocobo has.") })
party({ key = "partyPetSkip", kind = "toggle", label = tr("Skip pets when selecting."),
    needs = function()
        local off = needsPartyList()
        if off then
            return off
        end
        if xiv.setting("partyPets") == "none" then
            return tr("Off while Pets is set to None.")
        end
        return nil
    end,
    text = tr("Clicking a pet's row doesn't target it, and the D-pad passes over every pet, as with pets in the original. Right-click still opens its menu.") })
party({ key = "partyColors", kind = "choice", label = tr("Colors"),
    text = tr("How each member's HP bar and words are colored."),
    values = {
        { value = "xiv", label = tr("XIV"), text = tr("Pale blue for everyone, as in the original.") },
        { value = "plus", label = tr("XIV+"), text = tr("Each member takes their class color, softened by Color softness and Color brightness under Appearance.") },
    } })
party({ key = "partyJob", kind = "toggle", label = tr("Display class icons."),
    text = tr("Each member's class icon left of their name. Class icons under UI Settings > General chooses which icons.") })
party({ key = "partyHealth", kind = "choice", label = tr("HP"),
    text = tr("How each member's HP reads at the end of their HP bar."),
    values = {
        { value = "value", label = tr("Value"), text = tr("Their HP as a number, as in the original.") },
        { value = "percent", label = tr("Percent"), text = tr("Their HP as a percentage of their maximum.") },
    } })
party({ key = "partyPower", kind = "choice", label = tr("MP"),
    text = tr("Which members get an MP bar beside their HP bar."),
    values = {
        { value = "all", label = tr("All"), text = tr("Everyone, with rage and energy in the same bar, as in the original.") },
        { value = "mana", label = tr("Mana only"), text = tr("Only members who use mana.") },
        { value = "none", label = tr("None"), text = tr("No MP bars.") },
    } })
party({ key = "partyCasts", kind = "toggle", label = tr("Display party members' casts."),
    text = tr("A cast bar with the spell's name in place of a member's name line while they cast.") })
party({ key = "partyRange", kind = "range", label = tr("Out-of-range transparency"), min = 0, max = 100, step = 5,
    format = plain, text = tr("How see-through members out of your range are. 100 is invisible.") })
party({ key = "partyStatuses", section = "Party status effects", kind = "choice", label = tr("Status effects"),
    text = tr("Which statuses show after each member's bars."),
    values = {
        { value = "all", label = tr("All"), text = tr("Their debuffs, then the buffs you gave them, as in the original.") },
        { value = "debuffs", label = tr("Debuffs only"), text = tr("Only their debuffs.") },
        { value = "buffs", label = tr("Your buffs only"), text = tr("Only the buffs you gave them.") },
        { value = "none", label = tr("None"), text = tr("No statuses after the bars.") },
    } })
party({ key = "partyDispellable", section = "Party status effects", needs = needsPartyDebuffs, kind = "toggle",
    label = tr("Display only debuffs you can remove."),
    text = tr("Hides the debuffs your class can't dispel, cure or cleanse.") })
party({ key = "partyStatusMax", section = "Party status effects", needs = needsPartyStatuses, kind = "range",
    label = tr("Most statuses"), min = 1, max = 10, step = 1, format = plain,
    text = tr("How many debuffs, and how many of your buffs, each member shows.") })
party({ key = "partyStatusSize", section = "Party status effects", needs = needsPartyStatuses, kind = "range",
    label = tr("Status size"), min = 50, max = 200, step = 5, format = percent,
    text = tr("The size of each member's statuses. They stay on whole pixels.") })
placeRows(add, { needs = needsPartyList, tab = "hudTarget", section = "Party list", apply = partyListShow }, "party",
    tr("the party list"), 2, 2)
add({ key = "partyScale", needs = needsPartyList, tab = "hudTarget", section = "Party list", kind = "range", label = tr("Element Size"),
    min = 50, max = 200, step = 5, format = percent, apply = partyListShow,
    text = tr("Size of the party list.") })
add({ key = "partyAlpha", needs = needsPartyList, tab = "hudTarget", section = "Party list", kind = "range", label = tr("Transparency"),
    min = 0, max = 100, step = 1, format = plain, apply = partyListShow,
    text = tr("How see-through the list is. 100 is invisible.") })
party({ key = "partySpacing", tab = "hudTarget", kind = "range", label = tr("Row spacing"), min = 36, max = 80, step = 1,
    format = pixels, text = tr("The distance from one member's row to the next.") })
party({ key = "partyGrow", tab = "hudTarget", kind = "choice", label = tr("Grow"),
    text = tr("Which way the list fills as members join."),
    values = {
        { value = "down", label = tr("Down"), text = tr("You at the top and the others below you, as in the original.") },
        { value = "up", label = tr("Up"), text = tr("You at the bottom and the others above you. Vertical still sets the list's top.") },
    } })
add({ key = "partyTarget", tab = "party", section = "Party list", kind = "toggle", label = tr("Target highlight"),
    text = tr("Outlines the party member you target in blue, and your soft target in yellow. Works on any party frames."),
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

local DUTY_TIP = tr(" Shows samples for a few seconds when no quest is tracked.")

add({ key = "dutyList", tab = "duty", section = "Duty List", kind = "choice", label = tr("Duty List"),
    apply = dutyChanged,
    text = withNote("DutyList", tr("The quests you track, top right under the minimap: each quest's name with its kind, and under it what to do next. Done steps dim with a check. It replaces the game's quest tracker and Questie's; theirs come back after a reload when this is set to Default.")),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Shows the XIV Forever Duty List.") },
        { value = "game", label = tr("Default"), text = tr("Leaves the game's quest tracker as it is.") },
    } })
local function dutyRange()
    return 1, xiv.DutyList.MOST
end

duty({ key = "dutyCount", kind = "range", label = tr("Quests shown"), range = dutyRange, step = 1, format = plain,
    text = tr("How many quests the list shows at most.") })
duty({ key = "dutyFilter", kind = "choice", label = tr("Quests"),
    text = tr("Which quests the list draws from."),
    values = {
        { value = "tracked", label = tr("Tracked"), text = tr("The quests you track, as the original.") },
        { value = "zone", label = tr("This zone"), text = tr("Tracked quests in the zone you're in.") },
        { value = "log", label = tr("Whole log"), text = tr("Every quest in your quest log, tracked or not.") },
    } })
duty({ key = "dutySort", kind = "choice", label = tr("Order"),
    text = tr("The order the quests go in."),
    values = {
        { value = "game", label = tr("Game"), text = tr("The game's order, which follows distance when you change zones.") },
        { value = "recent", label = tr("Recent"), text = tr("The quest you last made progress on first.") },
        { value = "near", label = tr("Nearest"), text = tr("The closest quest first.") },
        { value = "level", label = tr("Level"), text = tr("The lowest level first.") },
        { value = "ready", label = tr("Ready first"), text = tr("Quests ready to turn in first.") },
    } })
duty({ key = "dutyHereFirst", kind = "toggle", label = tr("This zone first"),
    text = tr("Quests in the zone you're in go to the top, whatever the order.") })
duty({ key = "dutyReady", kind = "choice", label = tr("Finished quests"),
    text = tr("How quests ready to turn in show."),
    values = {
        { value = "full", label = tr("In full"), text = tr("The name and where to turn it in, as the original.") },
        { value = "name", label = tr("Name only"), text = tr("Just the name with its green check.") },
        { value = "last", label = tr("At the end"), text = tr("In full, after the quests still in progress.") },
    } })
duty({ key = "dutyDone", kind = "choice", label = tr("Done steps"),
    text = tr("Steps you've finished in a quest still in progress."),
    values = {
        { value = "dim", label = tr("Dim"), text = tr("Dimmed with a check, as the original.") },
        { value = "hide", label = tr("Hide"), text = tr("Only the steps left to do.") },
    } })
duty({ key = "dutyInstance", kind = "choice", label = tr("In dungeons"),
    text = tr("What the list shows inside a dungeon or raid."),
    values = {
        { value = "all", label = tr("Everything"), text = tr("The same as outside.") },
        { value = "zone", label = tr("This zone"), text = tr("Only the quests for the dungeon you're in.") },
        { value = "names", label = tr("Names only"), text = tr("Quest names without their steps.") },
        { value = "hide", label = tr("Hide"), text = tr("No list inside.") },
    } })
duty({ key = "dutyDungeon", kind = "toggle", label = tr("Duty information"), sample = dungeonSample,
    text = tr("Inside a dungeon or raid, the list opens with its name and the bosses to defeat. The dungeon's quests come next, tracked or not. Polestar's own dungeon tracker steps aside while this shows.") })
local BOSS_STYLES = {
    { value = "progress", label = tr("Progress"), text = tr("How many bosses you've defeated, with a bar, and the next one to defeat. Defeated bosses leave the list. The original shows its alliance raids this way.") },
    { value = "count", label = tr("By count"), text = tr("Every boss where there are six or fewer, Progress where there are more, as the original splits its duties.") },
    { value = "all", label = tr("Every boss"), text = tr("Every boss in order, as the original's dungeons. Defeated ones stay, dimmed with a check, and ones you haven't reached show as ???.") },
    { value = "last", label = tr("Last defeated"), text = tr("XIV+: the boss you last defeated stays checked off until the next one falls, then slides away. Ones you haven't reached show as ???.") },
}
duty({ key = "dutyDungeonBosses", kind = "choice", label = tr("Bosses in dungeons"), sample = dungeonSample,
    needs = needsAll(needsDutyList, offUnless("dutyDungeon", tr("Duty information"))),
    text = tr("How Duty information shows a dungeon's bosses. Every boss by default, as the original's dungeons list them."),
    values = BOSS_STYLES })
duty({ key = "dutyRaidBosses", kind = "choice", label = tr("Bosses in raids"), sample = raidSample,
    needs = needsAll(needsDutyList, offUnless("dutyDungeon", tr("Duty information"))),
    text = tr("How Duty information shows a raid's bosses. Progress by default, as the original's alliance raids count theirs."),
    values = BOSS_STYLES })
duty({ key = "dutyTimer", kind = "toggle", label = tr("Elapsed time"), sample = dungeonSample,
    needs = needsAll(needsDutyList, offUnless("dutyDungeon", tr("Duty information"))),
    text = tr("XIV+: under the dungeon's name, a clock shows how long you've been in this run. A reload or a corpse run keeps the time; a reset or an hour away starts it again.") })
duty({ key = "dutyFight", kind = "choice", label = tr("In fights"),
    text = tr("What the list shows while you're fighting. XIV+ for anything but Everything."),
    values = {
        { value = "all", label = tr("Everything"), text = tr("The same as out of a fight, as the original.") },
        { value = "focus", label = tr("Focused quest"), text = tr("XIV+: only the quest you focus, or the one Polestar guides you to.") },
        { value = "hide", label = tr("Hide"), text = tr("XIV+: no list in fights.") },
    } })
duty({ key = "dutyItems", kind = "toggle", label = tr("Key items"),
    text = tr("A quest's item beside its name, when the quest has one to use. Click it to use it.") })
duty({ key = "dutyTips", kind = "toggle", label = tr("Quest tooltips"),
    text = tr("Pointing at a quest shows its details, and a soft glow behind it.") })
duty({ key = "dutyClicks", kind = "toggle", label = tr("Clicks"),
    text = tr("Click a quest to focus it (click again to stop), Shift-click to stop tracking it, Ctrl-click to open it in the quest log, and right-click for a menu. Click Polestar's next step to choose a guide. The game's quest focus is what Polestar Quest Focus follows.") })
duty({ key = "dutyNav", kind = "toggle", label = tr("Controller cursor"),
    text = tr("The HUD Select button, set under Keybind, puts a cursor on the list. D-pad up and down move between quests and Polestar's next step, left moves onto a quest's key item and right back. A focuses the quest, uses the item, or opens Polestar's guides; X opens a menu; B leaves, and HUD Select again moves on to the map or the game's windows, whichever are open, or leaves. Before the list, HUD Select stops on the text box while a voiced line shows there outside a conversation: X pauses, Y replays, B stops the line. Key items work in fights.") })
look({ key = "dutyNameSize", kind = "range", label = tr("Name size"), min = 50, max = 200, step = 5, format = percent,
    text = tr("The size of each quest's name and icon.") })
look({ key = "dutyStepSize", kind = "range", label = tr("Step size"), min = 50, max = 200, step = 5, format = percent,
    text = tr("The size of each step and its arrow.") })
look({ key = "dutyWidth", kind = "range", label = tr("Width"), min = 150, max = 700, step = 5, format = pixels,
    text = tr("Where long names and steps wrap, in the game's UI units.") })
look({ key = "dutyZones", kind = "toggle", label = tr("Zone names"),
    text = tr("XIV+: the quests grouped under the name of their zone.") })
look({ key = "dutyLevels", kind = "toggle", label = tr("Quest levels"),
    text = tr("XIV+: each quest's level in brackets before its name.") })
look({ key = "dutyTags", kind = "toggle", label = tr("Quest tags"),
    text = tr("XIV+: Elite, Dungeon, Raid and similar tags after a quest's name.") })
look({ key = "dutyParty", kind = "toggle", label = tr("Party members"),
    text = tr("XIV+: how many of your party are on a quest, as (+2) after its name.") })
look({ key = "dutyNameColor", kind = "choice", label = tr("Name color"),
    text = tr("The color of each quest's name."),
    values = {
        { value = "xiv", label = tr("XIV"), text = tr("The original cream.") },
        { value = "difficulty", label = tr("Difficulty"), text = tr("XIV+: the game's difficulty color, from grey to red.") },
    } })
look({ key = "dutyStepColor", kind = "choice", label = tr("Step color"),
    text = tr("The color of each step."),
    values = {
        { value = "xiv", label = tr("XIV"), text = tr("The original pale blue, done steps dimmed.") },
        { value = "done", label = tr("Done green"), text = tr("XIV+: done steps in green instead of dimmed.") },
        { value = "count", label = tr("By count"), text = tr("XIV+: steps with a count go from red to green as it fills, done steps green.") },
    } })
look({ key = "dutyPanel", kind = "toggle", label = tr("Background"),
    text = tr("XIV+: a soft dark panel behind the list, for busy or bright scenes.") })
duty({ key = "dutyGuide", section = "Polestar", kind = "toggle", label = tr("Polestar's next step"),
    text = polestar(tr("Polestar's current destination at the top of the list, with the main story's arrow icon.")) })
duty({ key = "dutyTravel", section = "Polestar", kind = "toggle", label = tr("Travel time"),
    text = polestar(tr("How long Polestar's route planner says it takes to get there, under Polestar's next step.")) })
placeRows(duty, { tab = "hudDuty", apply = dutyShow, tip = DUTY_TIP }, "duty", tr("the Duty List"), 2, 2)
duty({ key = "dutyScale", tab = "hudDuty", kind = "range", label = tr("Element Size"), min = 50, max = 200, step = 5,
    format = percent, apply = dutyShow, text = tr("Size of the Duty List.") .. DUTY_TIP })
duty({ key = "dutyAlpha", tab = "hudDuty", kind = "range", label = tr("Transparency"), min = 0, max = 100, step = 1,
    format = plain, apply = dutyShow, text = tr("How see-through the list is. 100 is invisible.") })

local function progressChanged()
    xiv.QuestProgress.changed()
end

local function progressShow()
    xiv.QuestProgress.layout()
    xiv.QuestProgress.preview()
end

local function needsProgress()
    if not xiv.setting("questProgress") then
        return tr("Off while Quest progress is off.")
    end
    return nil
end

local PROGRESS_TIP = tr(" Shows a sample line as you change it.")

local function progressRow(entry)
    entry.tab = entry.tab or "duty"
    entry.section = "Quest progress"
    entry.needs = needsProgress
    entry.apply = entry.apply or progressShow
    return add(entry)
end

add({ key = "questProgress", tab = "duty", section = "Quest progress", kind = "toggle", label = tr("Quest progress"),
    apply = progressChanged,
    text = tr("Your progress in blue above the middle of the screen as a quest objective moves, such as \"Kobold Vermin slain: 4/10\", in place of the game's yellow line.") })
progressRow({ key = "progressHold", kind = "range", label = tr("Time shown"), min = 1, max = 10, step = 0.1,
    format = holdSeconds, text = tr("How long each line stays before it fades.") .. PROGRESS_TIP })
local function progressColors()
    return xivColors(xiv.QuestProgress.PALETTE.core)()
end

progressRow({ key = "progressColor", kind = "choice", label = tr("Color"), swatches = true, picker = true,
    values = progressColors,
    text = tr("The line's color, on a darker band of the same color. XIV keeps the original blue.") .. SOFTENED })
progressRow({ key = "progressSound", kind = "toggle", label = tr("Sound"),
    text = tr("The game's sound for each line.") })
progressRow({ key = "progressKinds", kind = "choice", label = tr("Lines"),
    text = tr("Which messages show."),
    values = {
        { value = "all", label = tr("All"), text = tr("Objectives and \"... completed.\" when a quest is done.") },
        { value = "objectives", label = tr("Objectives"), text = tr("Only objectives moving and finishing.") },
    } })
progressRow({ key = "progressStack", kind = "choice", label = tr("New lines"),
    text = tr("What a new line does when one is already showing."),
    values = {
        { value = "stack", label = tr("Stack"), text = tr("Goes under it, as the original; up to three lines show at once, and the rest move up as the oldest fades.") },
        { value = "replace", label = tr("Replace"), text = tr("XIV+: takes its place.") },
    } })
placeRows(add, { tab = "hudDuty", section = "Quest progress", needs = needsProgress, apply = progressShow,
    tip = PROGRESS_TIP }, "progress", tr("the quest progress line"), 2, 2)
add({ key = "progressScale", tab = "hudDuty", section = "Quest progress", needs = needsProgress, kind = "range",
    label = tr("Element Size"), min = 50, max = 200, step = 5, format = percent, apply = progressShow,
    text = tr("Size of the quest progress line. 100% matches the game's yellow quest text; 125% is XIV's size.") .. PROGRESS_TIP })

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
        return tr("Off while Text boxes is off.")
    end
    return nil
end

local function needsQuestie()
    if not xiv.setting("dialogue") then
        return tr("Off while Text boxes is off.")
    end
    if not xiv.QuestMarks.db then
        return tr("Needs the QuestieDB addon.")
    end
    return nil
end

local function talk(entry)
    entry.tab = "dialogue"
    entry.section = entry.section or "Text boxes"
    entry.needs = entry.needs or needsDialogue
    return add(entry)
end

add({ key = "dialogue", tab = "dialogue", section = "Text boxes", kind = "toggle", label = tr("Text boxes"),
    apply = dialogueChanged,
    text = tr("NPCs speak in XIV Forever's text box at the bottom of the screen, in place of the game's gossip, quest and book windows. A, Space or a click reads on; B or Escape leaves; the D-pad, the mouse wheel or 1 to 9 pick a choice. Steps aside while DialogueUI is loaded. With Spoken, pick XIV Forever as Spoken's narrator style and the pages turn with the voice. Move and size the box under HUD Layout > Text & Banners.") })
talk({ key = "dialogueStyles", kind = "toggle", label = tr("Box styles"),
    text = tr("Books and letters on parchment, objects and places in the dark box, yells in the spiked box, and whispers and quests you hear again from the Duty List in the aetheric one; mechanical, ghostly and demonic speakers get boxes of their own. Off, every line uses the plain box.") })
talk({ key = "dialogueCamera", kind = "toggle", label = tr("Camera"), apply = cameraChanged,
    text = tr("While an NPC talks to you, the camera comes in over your shoulder and turns to them, and the cross hotbar steps away. When the talk ends the camera goes back. The first time, the game may ask whether to allow its experimental camera settings; accept to keep the camera move.") })
talk({ key = "dialogueLines", kind = "toggle", label = tr("Yells and whispers"),
    text = tr("NPC yells and whispers show in the text box for a few seconds.") })
talk({ key = "questBanners", kind = "toggle", label = tr("Quest banners"),
    text = tr("A picture at the top of a quest's offer, drawn from your own game: the quest giver beside the foe you're sent after, over the zone's map where that foe lives. Dungeon and raid quests show the dungeon's loading screen, and an elite or boss foe stands alone. Needs QuestieDB for the foe and the place; without it, the quest giver over the map where you stand.") })
talk({ key = "dialogueChoices", section = "NPC menus", kind = "choice", label = tr("Choices"),
    text = tr("Where an NPC's choices show."),
    values = {
        { value = "field", label = tr("Window"), text = tr("A window in the middle of the screen, the hand on the choice, as out in the field.") },
        { value = "band", label = tr("Cutscene"), text = tr("XIV+: the band from cutscenes, across the lower screen.") },
        { value = "auto", label = tr("Auto"), text = tr("XIV+: the cutscene band when the choices only lead on in the conversation, as with guards. The window when the NPC has quests for you or a choice opens something else: goods, training, flights, the inn, the bank.") },
    } })
talk({ key = "dialogueIcons", section = "NPC menus", kind = "choice", label = tr("Icons"),
    text = tr("The icon beside a choice in an NPC's menu that opens something (goods, training, flights, the inn, the bank) or that a guard gives directions to."),
    values = {
        { value = "wow", label = tr("WoW"), text = tr("The game's own icons, and its minimap icons for a guard's directions. A speech bubble on choices that only talk.") },
        { value = "xiv", label = tr("XIV"), text = tr("XIV+: XIV's map symbols: a bag for goods, a bed for the inn, a chocobo for flights, a bell for the bank, the market board for the auction house, a moogle's letter for the mailbox, and each class's and craft's guild for its trainer. Choices that only talk have none.") },
        { value = "off", label = tr("None"), text = tr("No icons; quests keep theirs.") },
    } })
talk({ key = "dialogueLowQuests", section = "NPC menus", kind = "toggle", label = tr("Low-level quests"),
    text = tr("Quests too far below your level to give much experience show after the others you can take. Off, they're left out.") })
talk({ key = "dialogueLockedLevels", section = "NPC menus", needs = needsQuestie, kind = "range",
    label = tr("Quests above your level"), min = 0, max = 10, step = 1,
    format = function(value)
        return value == 0 and tr("Off") or "+" .. value
    end,
    text = tr("XIV+: an NPC's quests that need up to this many levels more show greyed after the quests you're on, with the level they need. Off at 0.") })
talk({ key = "dialogueLockedChains", section = "NPC menus", needs = needsQuestie, kind = "toggle",
    label = tr("Next in a chain"),
    text = tr("XIV+: an NPC's quests that open once you finish a quest you're on show greyed after the quests you're on, naming that quest.") })
talk({ key = "dialogueLockedPrereqs", section = "NPC menus", needs = needsQuestie, kind = "toggle",
    label = tr("Needing other quests"),
    text = tr("XIV+: an NPC's quests that need a quest you haven't done or started show greyed after the quests you're on, naming that quest.") })
talk({ key = "talkSpeed", section = "Reading", kind = "choice", label = tr("Text speed"),
    text = tr("How fast an NPC's words type out. A, Space or a click shows the rest of the page at once. When Spoken voices a line, the voice sets the pace instead, as Voiced typing says."),
    values = {
        { value = "xiv", label = tr("XIV"), text = tr("XIV's own pace: a full box in about half a second.") },
        { value = "fast", label = tr("Fast"), text = tr("XIV+: about 90 letters a second.") },
        { value = "normal", label = tr("Normal"), text = tr("XIV+: about 45 letters a second, a visual novel's usual pace.") },
        { value = "slow", label = tr("Slow"), text = tr("XIV+: about 25 letters a second.") },
        { value = "instant", label = tr("Instant"), text = tr("XIV+: the whole page at once.") },
    } })
talk({ key = "talkFade", section = "Reading", kind = "choice", label = tr("Fade-in"),
    text = tr("How each letter appears as the words type out."),
    values = {
        { value = "xiv", label = tr("XIV"), text = tr("A quick fade along the typing edge.") },
        { value = "soft", label = tr("Soft"), text = tr("XIV+: each letter fades in over 0.3 seconds. With Instant text speed, the whole page fades in.") },
        { value = "none", label = tr("Off"), text = tr("XIV+: each letter appears whole.") },
    } })
talk({ key = "talkAuto", section = "Reading", kind = "choice", label = tr("Auto-advance"),
    text = tr("Pages turn by themselves once you've had time to read them, like a visual novel's auto mode. Choices and quest windows still wait for you. A voiced page turns a second after the voice ends."),
    values = {
        { value = "off", label = tr("Off"), text = tr("Pages wait for A, Space or a click, as in XIV.") },
        { value = "fast", label = tr("Fast"), text = tr("XIV+: a second, plus 0.03 seconds for each letter on the page.") },
        { value = "normal", label = tr("Normal"), text = tr("XIV+: a second, plus 0.05 seconds for each letter on the page.") },
        { value = "slow", label = tr("Slow"), text = tr("XIV+: a second, plus 0.08 seconds for each letter on the page.") },
    } })

do
    local function needsSpoken()
        if not xiv.setting("dialogue") then
            return tr("Off while Text boxes is off.")
        end
        if rawget(_G, "Spoken") == nil then
            return tr("Needs Spoken.")
        end
        return nil
    end

    local function spokenChanged()
        xiv.Narrator.lendSpoken()
    end

    local LENT = tr(" While Text boxes is on this stands in for Spoken's own setting, which comes back when you turn Text boxes off.")

    talk({ key = "talkVoiceType", section = "Voice", kind = "choice", label = tr("Voiced typing"), needs = needsSpoken,
        text = tr("How the words of a line Spoken reads appear."),
        values = {
            { value = "letter", label = xiv.sense("Letters", "typing"), text = tr("Each word types out letter by letter over the time the voice takes to say it.") },
            { value = "word", label = tr("Words"), text = tr("Each word appears whole as the voice reaches it, fading in as Fade-in says.") },
            { value = "off", label = tr("Off"), text = tr("The words type at your Text speed, whatever the voice does.") },
        } })
    talk({ key = "talkHighlight", section = "Voice", kind = "toggle", label = tr("Highlight words"), needs = needsSpoken,
        text = tr("The word the voice is saying lights up: red in the light box, gold in the dark ones.") })
    talk({ key = "spokenGreetingFirst", section = "Voice", kind = "toggle", label = tr("NPC voice before reading"),
        needs = needsSpoken, apply = spokenChanged,
        text = tr("On, an NPC says its own recorded hello first, and Spoken's reading and the words wait for it to end. Off, Spoken cuts the hello whenever it has something to read. An NPC with nothing to read always says its hello.") .. LENT })
    talk({ key = "spokenGreetings", section = "Voice", kind = "choice", label = tr("Greetings"), needs = needsSpoken,
        apply = spokenChanged,
        text = tr("How often Spoken reads the greeting in an NPC's window.") .. LENT,
        values = {
            { value = "always", label = tr("Every time"), text = tr("Every time you talk to them.") },
            { value = "once", label = tr("Once"), text = tr("Each greeting once. An NPC who says something new is read again.") },
            { value = "session", label = tr("Once a session"), text = tr("Each greeting once until you log out or reload.") },
            { value = "never", label = tr("Never"), text = tr("Greetings stay unread, so NPCs say their own hello. Quests are still read.") },
        } })
    talk({ key = "spokenStop", section = "Voice", kind = "choice", label = tr("Voice stops"), needs = needsSpoken,
        text = tr("When Spoken stops reading as you leave a conversation."),
        values = {
            { value = "accept", label = tr("Close or accept"), text = tr("Leaving, going on to the next part of the conversation, accepting a quest or taking its reward stops the voice.") },
            { value = "close", label = xiv.sense("Close", "voice"), text = tr("Leaving or going on to the next part of the conversation stops the voice. After you accept a quest or take its reward, it reads to the end.") },
            { value = "never", label = tr("Never"), text = tr("Every line reads to the end, and the next one waits for it.") },
        } })
    talk({ key = "listenFight", section = "Voice", kind = "choice", label = tr("Listen again in a fight"),
        needs = needsSpoken,
        text = tr("What a quest you hear again from the Duty List's menu does when a fight starts."),
        values = {
            { value = "hide", label = tr("Hide the box"), text = tr("The box fades away and the voice reads on. If it's still reading when the fight ends, the box comes back.") },
            { value = "stop", label = tr("Stop"), text = tr("The box fades away, then the voice fades out.") },
            { value = "keep", label = tr("Keep showing"), text = tr("The box stays and the voice reads on.") },
        } })
end

talk({ key = "rewardUpgrades", section = "Quest rewards", kind = "toggle", label = tr("Upgrade marks"),
    text = tr("XIV+: a blue arrow marks the quest reward that would raise your gear score the most. Rewards your class can't use always show XIV's red cross.") })
talk({ key = "rewardGil", section = "Quest rewards", kind = "choice", label = tr("Best sale"),
    text = tr("Which reward choice a vendor pays the most for, a whole stack counted."),
    values = {
        { value = "off", label = tr("Off"), text = tr("No hint.") },
        { value = "coin", label = tr("Coin"), text = tr("XIV+: a gil coin on that choice.") },
        { value = "option", label = tr("Gil option"), text = tr("XIV+: one more choice at the end, gil, showing the price. Picking it takes the item that sells for the most, and its tooltip names it.") },
    } })
talk({ key = "rewardPick", section = "Quest rewards", kind = "choice", label = tr("Picked reward"),
    text = tr("How the reward choice you picked is marked."),
    values = {
        { value = "glow", label = tr("WoW glow"), text = tr("XIV+: WoW's own quest-pick glow, a thin gold line just inside the slot's edge.") },
        { value = "ring", label = tr("XIV ring"), text = tr("XIV's gold ring around the slot.") },
    } })
add({ key = "balloons", tab = "dialogue", section = "Balloons", kind = "toggle", label = tr("Balloons"),
    apply = balloonsChanged,
    text = tr("Chat bubbles over heads become XIV's speech balloons, for players and NPCs alike. Inside dungeons and raids the game keeps its own bubbles.") })
local function statusShow()
    xiv.StatusInfo.changed()
    xiv.StatusInfo.preview()
end

local needsStatusInfo = offWhileDefault("statusInfo", tr("Your status effects"))

local function needsArrangement(wanted, reason)
    return function()
        local off = needsStatusInfo()
        if off or wanted[xiv.setting("statusSplit")] then
            return off
        end
        return reason
    end
end

local STATUS_NEEDS = {
    bars = needsArrangement({ single = true, split = true }, tr("Not while Layout under Status is One row.")),
    row = needsArrangement({ row = true }, tr("Only while Layout under Status is One row.")),
    split = needsArrangement({ split = true }, tr("Only while Layout under Status is Split into 3 groups.")),
}

function STATUS_NEEDS.inOneRow()
    return xiv.setting("statusSplit") == "row"
end

function STATUS_NEEDS.whileOwn(needs, owns)
    return function()
        local off = needs()
        if off or owns() then
            return off
        end
        return tr("Only while Attach to on HUD Layout is Custom.")
    end
end

STATUS_NEEDS.own = STATUS_NEEDS.whileOwn(STATUS_NEEDS.bars, function()
    return xiv.StatusInfo.ownPlaces() > 0
end)
STATUS_NEEDS.ownRow = STATUS_NEEDS.whileOwn(STATUS_NEEDS.row, function()
    return xiv.setting("statusRowSpot") == xiv.STATUS_OWN_PLACE
end)

local STATUS_TIP = tr(" Shows samples for a few seconds; try it in game to see them in place.")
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

status({ key = "statusInfo", section = STATUS_SECTION, kind = "choice", label = tr("Your status effects"),
    text = tr("Your buffs, debuffs and weapon enchants in XIV Forever's status shapes, with their timers. Right-click one to cancel it."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Shows the XIV Forever status bar and hides the game's buffs.") },
        { value = "game", label = tr("Default"), text = tr("Leaves your buff and debuff frames as they are.") },
    } })

local STATUS_SPOTS = {
    main = {},
    others = { { value = xiv.STATUS_UNDER_BUFFS, label = tr("Your buffs"),
        text = tr("Sits right by the bar with your buffs, and closes up while a bar between them is empty.") } },
    row = {
        { value = "top", label = tr("Top corners"), text = tr("Buffs start in the top left corner and debuffs in the top right.") },
        { value = "bottom", label = tr("Bottom corners"), text = tr("Buffs start in the bottom left corner and debuffs in the bottom right.") },
    },
}
for _, point in ipairs(L.POINTS) do
    local side = L.SIDES[point.value]
    if side[1] ~= 0 and side[2] ~= 0 then
        table.insert(STATUS_SPOTS.main, point)
        table.insert(STATUS_SPOTS.others, point)
    end
end
for _, spots in pairs(STATUS_SPOTS) do
    table.insert(spots, { value = xiv.STATUS_OWN_PLACE, label = tr("Custom"),
        text = tr("Stays where Move, Anchor, Horizontal and Vertical below put it.") })
end

function STATUS_SPOTS.rows(add, needs, prefix, name, values, text)
    local spot = prefix .. "Spot"
    add({ key = spot, tab = "hudCharacter", needs = needs, kind = "choice", label = tr("Attach to"), values = values,
        apply = function(value)
            if value == xiv.STATUS_OWN_PLACE and values ~= STATUS_SPOTS.row then
                xiv.StatusInfo.takeOwnPlace(prefix)
            end
            statusShow()
        end,
        text = text or tr("Attaches %1 to a corner of the screen, where it keeps clear of the minimap, the control guide, the target bar and the rest of your HUD. If one of them moves, so does the bar. Custom keeps it where you put it.", name) })
    placeRows(add, { tab = "hudCharacter", apply = statusShow, tip = STATUS_TIP, needs = function()
        local off = needs()
        if off or xiv.setting(spot) == xiv.STATUS_OWN_PLACE then
            return off
        end
        return tr("Only while Attach to is Custom.")
    end }, prefix, name, 5, 2)
end

STATUS_SPOTS.rows(bar, STATUS_NEEDS.bars, "status", tr("the status bar"), STATUS_SPOTS.main)
bar({ key = "statusScale", tab = "hudCharacter", needs = STATUS_NEEDS.bars, kind = "range", label = tr("Element Size"),
    min = 50, max = 200, step = 5, format = percent, text = tr("The size of the bar and its statuses.") })
bar({ key = "statusAlpha", tab = "hudCharacter", needs = STATUS_NEEDS.bars, kind = "range", label = tr("Transparency"),
    min = 0, max = 100, step = 1, format = plain, text = tr("How see-through the bar is. 100 is invisible.") })
bar({ key = "statusSplit", kind = "choice", label = tr("Layout"),
    text = tr("Whether your statuses share one bar, start from both sides of the screen, or split into three bars you can place apart."),
    values = {
        { value = "single", label = tr("Single element"), text = tr("Buffs, weapon enchants and debuffs share one bar, with debuffs on a row of their own.") },
        { value = "row", label = tr("One row"), text = tr("Buffs start in the top left corner and debuffs in the top right, with the icons closer together. Under Status row on HUD Layout, they can start from the bottom instead, or share one row above the target bar, as in the original.") },
        { value = "split", label = tr("Split into 3 groups"), text = tr("Enhancements, other effects and enfeeblements each get a bar of their own, as in the original. Other effects are food, elixirs, flasks, world buffs and weapon enchants. The bars stack, and close up when one is empty. On HUD Layout, Attach to gives each its own corner.") },
    } })

for _, part in ipairs({
    { prefix = "statusRow", section = "Status row", needs = STATUS_NEEDS.row, name = tr("the status row"),
        size = tr("The size of the row and its statuses."), spots = STATUS_SPOTS.row,
        spotText = tr("Where the row starts from. In the corners, both ends keep clear of the minimap, the control guide, the target bar and the rest of your HUD. Custom is one row in one place: above the target bar, as in the original, until you move it.") },
    { prefix = "statusOther", section = "Other effects", needs = STATUS_NEEDS.split, name = tr("the other effects bar"),
        size = tr("The size of the bar holding your food, elixirs, flasks, world buffs and weapon enchants."),
        spots = STATUS_SPOTS.others },
    { prefix = "statusDebuffs", section = "Enfeeblements", needs = STATUS_NEEDS.split, name = tr("the enfeeblements bar"),
        size = tr("The size of the bar holding your debuffs."), spots = STATUS_SPOTS.others },
}) do
    local function partRow(entry)
        entry.section = part.section
        entry.needs = entry.needs or part.needs
        entry.tab = "hudCharacter"
        return status(entry)
    end
    STATUS_SPOTS.rows(partRow, part.needs, part.prefix, part.name, part.spots, part.spotText)
    partRow({ key = part.prefix .. "Scale", kind = "range", label = tr("Element Size"), min = 50, max = 200, step = 5,
        format = percent, text = part.size })
    partRow({ key = part.prefix .. "Alpha", kind = "range", label = tr("Transparency"), min = 0, max = 100, step = 1,
        format = plain, text = tr("How see-through the bar is. 100 is invisible.") })
end

bar({ key = "statusRowLength", needs = STATUS_NEEDS.ownRow, kind = "range", label = tr("Row length"), min = 10, max = 40,
    step = 1, format = plain,
    text = tr("How many statuses fit across the one row. Debuffs get two fifths of it, and buffs the rest; more of either start a second row. The original fits 20.") })
bar({ key = "statusPerRow", needs = STATUS_NEEDS.bars, kind = "range", label = tr("Icons per row"), min = 1, max = 40,
    step = 1, format = plain,
    text = tr("How many statuses fit on a row before the next row starts. Debuffs always start a row of their own. Attached to a corner, a row ends sooner where it would run into something.") })
bar({ key = "statusGap", needs = STATUS_NEEDS.bars, away = STATUS_NEEDS.inOneRow, kind = "range", label = tr("Icon spacing"), min = 0,
    max = 20, step = 1, format = pixels, text = tr("The gap between statuses in a row.") })
bar({ key = "statusRowGap", needs = STATUS_NEEDS.row, away = function() return not STATUS_NEEDS.inOneRow() end, kind = "range",
    label = tr("Icon spacing (One row)"), min = 0, max = 20, step = 1, format = pixels,
    text = tr("The gap between statuses in the one row. The original's is 1.") })
bar({ key = "statusLine", kind = "range", label = tr("Row spacing"), min = 0, max = 30, step = 1, format = pixels,
    text = tr("The gap between one row and the next. The timers hang into it, so a small gap lets them touch the row below.") })
bar({ key = "statusFill", needs = STATUS_NEEDS.own, kind = "choice", label = tr("Fill from"),
    text = tr("Which end of the bar statuses start from. The bar stays where it is. In a corner of the screen, they start from the corner."),
    values = {
        { value = "right", label = tr("Right"), text = tr("Statuses start at the right end and run leftward.") },
        { value = "left", label = tr("Left"), text = tr("Statuses start at the left end and run rightward. Set Icons per row to bring the left end closer.") },
    } })
bar({ key = "statusSort", kind = "choice", label = tr("Order"),
    text = tr("How statuses are ordered in their rows. With XIV+ edges, buffs are grouped by where they came from and each group keeps this order."),
    values = {
        { value = "default", label = tr("Gained"), text = tr("Your own first, then in the order you gained them, as the game orders them.") },
        { value = "time", label = tr("Time left"), text = tr("Shortest time left first. Statuses without a timer come last.") },
        { value = "name", label = xiv.sense("Name", "sort"), text = tr("A to Z by name.") },
    } })
bar({ key = "statusEdges", kind = "choice", label = tr("Edges"),
    text = tr("How each status is outlined."),
    values = {
        { value = "xiv", label = tr("XIV"), text = tr("A dark outline on every status, as the originals have.") },
        { value = "plus", label = tr("XIV+"), text = tr("Colors each buff's edge by where it came from: the caster's class, your weapon, a consumable or a world buff, and grey for anything else. Each debuff's edge takes its dispel type's color.") },
    } })

local function needsPlusEdges()
    local off = needsStatusInfo()
    if off then
        return off
    end
    if xiv.setting("statusEdges") ~= "plus" then
        return tr("Only for XIV+ edges.")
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

edgeColor("statusColorWeapon", tr("Weapon edge"), tr("The XIV+ edge color on weapon enchants, such as poisons and sharpening stones."))
edgeColor("statusColorConsumable", tr("Consumable edge"), tr("The XIV+ edge color on food, Well Fed, elixirs, flasks and potions."))
edgeColor("statusColorWorld", tr("World buff edge"), tr("The XIV+ edge color on world buffs such as Rallying Cry of the Dragonslayer."))
edgeColor("statusColorOther", tr("Other edge"), tr("The XIV+ edge color on buffs that fit no other group. Class buffs always take their class's color."))

local ICON_TEXT = tr(" It applies on your bar, the target bar and the party list.")

local function needsTimers()
    if not xiv.setting("statusTimer") then
        return tr("Off while Display time left is off.")
    end
    return nil
end

local function icons(entry)
    entry.section = ICON_SECTION
    entry.apply = entry.apply or statusRestyle
    entry.text = entry.text .. ICON_TEXT
    return status(entry)
end

icons({ key = "statusZoom", kind = "range", label = tr("Icon zoom"), min = 0, max = 50, step = 5, format = percent,
    text = tr("Zooms the art inside every status icon. 0% trims only the game's own frame from the art.") })
icons({ key = "statusGloss", kind = "range", label = tr("Gloss"), min = 0, max = 200, step = 5, format = percent,
    text = tr("The sheen across the top of every status icon. 100% is the original strength; it shows most on dark icons.") })
icons({ key = "statusCountSize", kind = "range", label = tr("Stack count size"), min = 50, max = 200, step = 5,
    format = percent, text = tr("The size of the stack counts on the icons. Text size under Appearance leaves them alone.") })
icons({ key = "statusCountAt", kind = "choice", label = tr("Stack count position"), text = tr("Where the stack counts sit on the icons."),
    values = {
        { value = "corner", label = tr("Top right"), text = tr("In the top right corner, as in the original.") },
        { value = "center", label = tr("Center"), text = tr("In the middle of the art. If Time left sits on the icon too, the two overlap.") },
        { value = "bottom", label = tr("Bottom right"), text = tr("In the bottom right corner of the art.") },
    } })
icons({ key = "statusCountEdge", kind = "choice", label = tr("Stack count edge"), text = tr("What sets the stack counts apart from the art behind them."),
    values = {
        { value = "xiv", label = tr("XIV"), text = tr("A thin shadow, as in the original. Text outline under Appearance applies.") },
        { value = "shadow", label = tr("Shadow"), text = tr("A deeper shadow down and to the right.") },
        { value = "outline", label = tr("Outline"), text = tr("A dark outline all around.") },
        { value = "thick", label = tr("Thick outline"), text = tr("A heavier dark outline all around.") },
    } })
icons({ key = "statusTimer", kind = "toggle", label = tr("Display time left."),
    text = tr("The timer on every status.") })
icons({ key = "statusTimerAt", needs = needsTimers, kind = "choice", label = tr("Time left position"),
    text = tr("Where the timers sit."),
    values = {
        { value = "below", label = tr("Below"), text = tr("Under the icon, as in the original.") },
        { value = "icon", label = tr("On the icon"), text = tr("Centered on the icon art.") },
    } })
icons({ key = "statusTimerSize", needs = needsTimers, kind = "range", label = tr("Time left size"), min = 50, max = 200,
    step = 5, format = percent, text = tr("The size of the timers. Text size under Appearance leaves them alone, since their room is set by the icon spacing.") })
icons({ key = "statusDigits", needs = needsTimers, kind = "choice", label = tr("Timer digits"),
    text = tr("How the digits in the timers are spaced."),
    values = {
        { value = "fixed", label = tr("Fixed width"), text = tr("Every digit takes the same width, as in the original, so timers don't shift as they count down.") },
        { value = "proportional", label = tr("Proportional"), text = tr("Narrow digits take less room, so a 1 sits close to its neighbours and timers are a little narrower.") },
    } })
icons({ key = "statusExpiring", needs = needsTimers, kind = "toggle", label = tr("Running-out warning"),
    apply = function()
        xiv.TargetBar.restyleStatuses()
        statusShow()
    end,
    text = tr("Timers turn orange and pulse in their last 5 seconds.") })

local function platesShow()
    xiv.Nameplates.refresh()
end

local function platesChanged()
    xiv.Nameplates.changed()
end

local needsPlates = offWhileDefault("nameplates", tr("Nameplates"))

add({ key = "nameplates", tab = "nameplates", section = "Nameplates", kind = "choice", label = tr("Nameplates"),
    apply = platesShow, combat = true, login = worldNamesLogin,
    text = withNote("Nameplates", tr("XIV Forever's names over enemies, players and NPCs: rank icons, levels, enemy-list letters and quest frames on enemies, class icons and guild tags on players, titles and quest markers on NPCs, an HP gauge, and raid markers. Players and Enemies & NPCs choose what shows for each group. Shows on the nameplates the game draws, so turn on enemy or friendly nameplates to see them.")),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Replaces the game's nameplates with XIV Forever's names.") },
        { value = "game", label = tr("Default"), text = tr("The game's own nameplates, with health bars, casts and debuffs.") },
    } })
add({ key = "plateScale", needs = needsPlates, tab = "nameplates", section = "Nameplates", kind = "range",
    label = tr("Element Size"), min = 50, max = 200, step = 5, format = percent, apply = platesShow,
    text = tr("The size of the names and the HP bar.") })
add({ key = "plateY", needs = needsPlates, tab = "nameplates", section = "Nameplates", kind = "range",
    label = tr("Plates up / down"), min = -60, max = 40, step = 2, format = pixels, apply = platesShow,
    text = tr("XIV+: moves every nameplate up, or down below 0, from where the game puts it over the head. DaylightUI's plates sat 20 lower.") })
add({ key = "plateHeals", needs = needsPlates, tab = "nameplates", section = "HP gauge", kind = "toggle",
    label = tr("Incoming heals"), apply = platesChanged,
    text = tr("XIV+: heals on their way show as a pale green stretch past the gauge's fill, as on the party list.") })
add({ key = "plateShields", needs = needsPlates, tab = "nameplates", section = "HP gauge", kind = "toggle",
    label = tr("Shields"), apply = platesChanged,
    text = tr("XIV+: absorb shields such as Power Word: Shield show as a gold stretch past the gauge's fill.") })
add({ key = "plateDots", needs = needsPlates, tab = "nameplates", section = "HP gauge", kind = "toggle",
    label = tr("Damage over time left"), apply = platesChanged,
    text = tr("XIV+: darkens the part of an enemy's gauge that your damage over time will still take. It's an estimate from your casts and the game's spell data, and the damage meter refines it after each fight.") })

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
        return tr("Only while Your name is XIV Forever.")
    end
    return nil
end

add({ key = "plateOwnName", needs = needsPlates, tab = "players", section = "You", kind = "choice",
    label = tr("Your name"), apply = worldNamesShow, login = worldNamesLogin,
    text = tr("The game gives your own character no nameplate, so your name over your head needs a stand-in."),
    values = {
        { value = "off", label = tr("Off"), text = tr("No name over your head. The game's own My name option decides.") },
        { value = "xiv", label = tr("XIV Forever"), text = tr("Your name drawn like the other plates and set up in the rows below, where the game would draw it. It follows your zoom, field of view, race, cat form and mount. Addons can't read the camera's tilt, so it sits a little high when you look down steeply and a little low when you look level. It doesn't follow jumps, or a wall or floor that pushes the camera in. The game's own name stays off.") },
        { value = "game", label = tr("Game's name"), text = tr("The name the game draws, right over your head but in the game's color, size and shadow. It takes the nameplates' lettering (Text font) from your next login; /reload isn't enough.") },
    } })
add({ key = "plateSelfLift", needs = needsOwnPlate, tab = "players", section = "You", kind = "range",
    label = tr("Height"), min = -100, max = 200, step = 5, format = percent, apply = function() xiv.OwnPlate.refresh() end,
    text = tr("XIV+: how far over your head your name floats. 0% is where the game draws your name. Each 100% adds the same gap for every race, so a gnome and a tauren see their names equally clear of their heads. It holds at every zoom.") })

local PLATE_GROUPS = {
    self = { tab = "players", section = "You", text = tr("You, when Your name is XIV Forever."), needs = needsOwnPlate },
    party = { tab = "players", section = "Party members", text = tr("Players in your party.") },
    alliance = { tab = "players", section = "Raid members", text = tr("Players in your raid but not your party.") },
    friend = { tab = "players", section = "Friends", text = tr("Players on your friends list outside your group.") },
    other = { tab = "players", section = "Other players", text = tr("Players of your faction outside your group and friends list.") },
    faction = { tab = "players", section = "Other faction",
        text = tr("Players of the other faction you can't attack, such as those not flagged for PvP.") },
    hostile = { tab = "players", section = "Hostile players", text = tr("Players you can attack.") },
    npc = { tab = "npcs", section = "NPCs", text = tr("Characters you can't attack, and neutral townsfolk such as Booty Bay's merchants and quest givers until they fight you.") },
    enemy = { tab = "npcs", section = "Enemies", text = tr("Creatures you can attack.") },
}

local PLATE_COLORS = {
    self = { label = tr("Color"), look = tr("pale cyan, the same as party members") },
    party = { label = tr("Color"), look = tr("pale cyan") },
    alliance = { label = tr("Color"), look = tr("green") },
    friend = { label = tr("Color"), look = tr("orange") },
    other = { label = tr("Color"), look = tr("light blue") },
    faction = { label = tr("Color"), look = tr("light blue, the same as other players") },
    hostile = { label = tr("Color"), look = tr("red") },
    npc = { label = tr("Color"), look = tr("pale green") },
    unengaged = { label = tr("Before a fight"), look = tr("pale yellow, before they fight you or your group") },
    engaged = { label = tr("In a fight"), look = tr("pink, once they fight you or your group") },
    claimed = { label = tr("Claimed"), look = tr("pale pink, once another player has tagged them") },
    defeated = { label = tr("Defeated"), look = tr("grey, once defeated, hostile players too") },
}

local PLATE_NAME_WHEN = {
    { value = "always", label = tr("Always"), text = tr("Always shown.") },
    { value = "combat", label = tr("In combat"), text = tr("Only while you're in combat.") },
    { value = "peace", label = tr("Out of combat"), text = tr("Only while you're out of combat.") },
    { value = "target", label = tr("When targeted"), text = tr("Only on your target.") },
    { value = "never", label = tr("Never"), text = tr("Never shown. The plate takes no clicks unless its HP gauge shows.") },
}

local PLATE_BAR_WHEN = {
    { value = "always", label = tr("Always"), text = tr("Always shown, even at full HP.") },
    { value = "fight", label = tr("In a fight"), fights = true,
        text = tr("While they fight you or your group, and while you have combo points on them. Otherwise once HP drops below full.") },
    { value = "hurt", label = tr("When hurt"), text = tr("Once HP drops below full.") },
    { value = "never", label = tr("Never"), text = tr("Never shown.") },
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
    plate({ key = group.nameKey, kind = "choice", label = tr("Name"), values = PLATE_NAME_WHEN,
        text = tr("When the name shows, with the icons, level, letter and guild beside it. Raid markers always show.") })
    plate({ key = group.barKey, kind = "choice", label = tr("HP gauge"), values = plateBarWhen(group.fights),
        text = tr("When the HP gauge under the name shows.") })
    if group.barSpotKey then
        local barKey = group.barKey
        local needsBar = needsAll(about.needs or needsPlates, function()
            if xiv.setting(barKey) == "never" then
                return tr("Off while HP gauge is Never.")
            end
            return nil
        end)
        local B = xiv.Nameplates.BAR
        plate({ key = group.barSpotKey, kind = "choice", label = tr("HP gauge place"), values = xiv.Nameplates.BAR_SPOTS,
            needs = needsBar, text = tr("XIV+: where the HP gauge sits. Both places keep it clear of the name and class icon.") })
        plate({ key = group.barYKey, kind = "range", label = tr("HP gauge up"), min = -B.nudge, max = B.nudge, step = 1,
            format = pixels, needs = needsBar,
            text = tr("XIV+: nudges the HP gauge up, or down below 0. A nudge can push it into the name.") })
    end
    if group.jobKey then
        plate({ key = group.jobKey, kind = "toggle", label = tr("Class icon"),
            text = tr("Their class icon left of the name. Class icons under UI Settings > General chooses which icons.") })
        plate({ key = group.guildKey, kind = "toggle", label = tr("Guild"), text = tr("Their guild in «» after the name.") })
    end
    local extra = group.extraKeys
    if extra.title then
        local needsTitle = needsAll(needsPlates, offUnless(extra.title, tr("Title")))
        plate({ key = extra.title, kind = "toggle", label = tr("Title"),
            text = tr("Their title, such as Innkeeper or Flight Master, on a line under the name between small diamond brackets.") })
        plate({ key = group.titleSizeKey, kind = "range", label = tr("Title size"), min = 50, max = 150, step = 5,
            format = percent, needs = needsTitle,
            text = tr("How big the title and its brackets are next to the name. XIV is 100%, the name's own size. A smaller title moves up to keep the same gap under the name.") })
        plate({ key = group.titleColorKey, kind = "choice", label = tr("Title color"), swatches = true, picker = true,
            needs = needsTitle, values = xivColors(xiv.Nameplates.COLORS.npc.core),
            text = tr("The color of the title and its brackets. XIV keeps the name's color.") .. SOFTENED })
    end
    if extra.quests and group.key == "npc" then
        plate({ key = extra.quests, kind = "toggle", label = tr("Quest markers"),
            text = tr("A quest icon over the name. Its frame shows the kind of quest: a flame ring for dungeon, group and elite quests, a crest with a plus for class quests, and a speech bubble for the rest. Inside it, ! is a quest to take, circling arrows a repeatable one, an arrow the next step of a quest you're on, and a check mark a quest to turn in. Red with a key means you can't yet. Quests to take and to turn in, and class quests, need the QuestieDB addon; without it only next steps show.") })
    end
    if extra.quests and group.key == "enemy" then
        plate({ key = extra.quests, kind = "toggle", label = tr("Quest targets"),
            text = tr("An empty quest frame over enemies your quests still need, shaped by the kind of quest as on quest givers.") })
    end
    if extra.count then
        plate({ key = extra.count, kind = "toggle", label = tr("Quest progress"),
            needs = needsAll(needsPlates, offUnless(extra.quests, tr("Quest targets"))),
            text = tr("XIV+: how far along the quest is, such as 4/10, beside the quest frame.") })
    end
    if extra.casts then
        plate({ key = extra.casts, kind = "toggle", label = tr("Cast bar"),
            text = tr("What they're casting, on the target bar's cast bar under the HP gauge. Casts you can interrupt turn red and get a pulsing ring. The original keeps this for bosses and powerful foes. Here everyone who casts gets it, even while the name and HP gauge are hidden.") })
    end
    if extra.quests then
        local Q = xiv.Nameplates.QUEST
        local needsQuest = needsAll(needsPlates,
            offUnless(extra.quests, group.key == "npc" and tr("Quest markers") or tr("Quest targets")))
        plate({ key = group.questSpotKey, kind = "choice", label = tr("Quest icon place"), values = xiv.Nameplates.QUEST_SPOTS,
            needs = needsQuest,
            text = tr("Where the quest icon sits. Above the name is XIV's place. It stays there when the name or the HP gauge is hidden.") })
        plate({ key = group.questXKey, kind = "range", label = tr("Quest icon across"), min = -Q.nudge, max = Q.nudge, step = 1,
            format = pixels, needs = needsQuest, text = tr("XIV+: nudges the quest icon right, or left below 0.") })
        plate({ key = group.questYKey, kind = "range", label = tr("Quest icon up"), min = -Q.nudge, max = Q.nudge, step = 1,
            format = pixels, needs = needsQuest, text = tr("XIV+: nudges the quest icon up, or down below 0.") })
    end
    for _, category in ipairs(group.colors) do
        local look = PLATE_COLORS[category]
        plate({ key = xiv.Nameplates.COLOR_KEYS[category], kind = "choice", label = look.label, swatches = true,
            picker = true, values = xivColors(xiv.Nameplates.COLORS[category].core),
            text = tr("The color of their name and HP gauge. XIV keeps the original %1.", look.look) .. SOFTENED })
    end
end

add({ key = "platePartyInstance", needs = needsPlates, tab = "players", section = "Party members", kind = "choice",
    label = tr("In dungeons and raids"), apply = function() xiv.InstancePlates.apply() end,
    text = tr("Inside dungeons and raids the game won't let addons draw plates over the players in your group, so it draws its own there. This picks what it shows, for raid members too."),
    values = {
        { value = "hide", label = tr("Hidden"), text = tr("No plates over your group or their pets. The party list shows everyone.") },
        { value = "names", label = tr("Names only"), text = tr("The game's plates with just the name, in the nameplates' font (Text font).") },
        { value = "plain", label = tr("Plain names"), text = tr("No plates; the game writes each player's name over their head instead, as it does your own, in the nameplates' font. A font change reaches these names at your next login.") },
        { value = "game", label = tr("Game's plates"), text = tr("The game's own plates, HP bar and all.") },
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
        return tr("Only for the XIV Forever numbers.")
    end
    return nil
end

local function needsAboutYou()
    local off = needsFlyText()
    if off then
        return off
    end
    if not xiv.setting("damageIncoming") then
        return tr("Off while Text about you is off.")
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

local DAMAGE_TIP = tr(" Shows sample text as you change it.")

local function damageLogin(entry)
    return xiv.Damage.loginNote(), xiv.Damage.changedSinceLogin(entry.key)
end

add({ key = "damageNumbers", tab = "combat", section = "Damage numbers", kind = "choice", label = tr("Damage numbers"),
    apply = damageChanged, login = damageLogin,
    text = withNote("Damage", tr("Damage and healing numbers that rise from what you hit. Needs enemy nameplates on.")),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Shows the XIV Forever numbers.") },
        { value = "styled", label = tr("Styled"), text = tr("The usual numbers in the XIV Forever font. Takes effect after you log back in.") },
        { value = "game", label = tr("Default"), text = tr("Leaves damage numbers as they are.") },
    } })
damage({ key = "damageGroups", kind = "choice", label = tr("In groups"), login = damageLogin,
    text = withNote("Damage", tr("In a group, XIV Forever's numbers can't tell your hits from your party's.")),
    values = {
        { value = "game", label = tr("Default"), text = tr("Only your hits, in the XIV Forever font.") },
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("XIV Forever's numbers, with your party's hits too.") },
    } })
damage({ key = "damageHideXP", kind = "toggle", label = tr("Hide XP over kills"), login = damageLogin,
    text = withNote("Damage", tr("Hides the game's purple XP number over what you kill; the Obtained pop-ups show your experience instead. The game reads this only as you log in, so a change takes effect the next time you log in. It needs Damage numbers and In groups on XIV Forever and enemy nameplates on as you log in, because the game's own numbers over enemies go blank with it. While it's in effect, changes to those wait until you log out, and turning enemy nameplates off leaves no numbers over enemies until then.")) })
damage({ key = "damageNames", kind = "toggle", label = tr("Ability names"),
    text = withNote("Damage", tr("Shows your ability's name before the number.")) })
damage({ key = "damageIcon", kind = "choice", label = tr("Icon"),
    text = withNote("Damage", tr("The small icon before a hit's number.")),
    values = {
        { value = "type", label = tr("Damage type"), text = tr("A sword for physical hits, a wand for magic.") },
        { value = "spell", label = tr("Ability icon"), text = tr("The icon of the ability that hit.") },
        { value = "none", label = tr("None"), text = tr("Just the name and number.") },
    } })
damage({ key = "damageIncoming", kind = "toggle", label = tr("Text about you"),
    text = withNote("Damage", tr("Damage you take, healing you receive and attacks you avoid. The game's own combat text over you is off while this shows.")) })
damage({ key = "damageSize", kind = "range", label = tr("Size"), min = 50, max = 200, step = 5, format = xiv.FlyText.sizeText,
    text = tr("The size of the numbers. Standard, Large and Maximum are the original's three sizes.") })
damage({ key = "damageCritSize", kind = "range", label = tr("Critical hit size"), min = 100, max = 200, step = 5,
    format = percent, text = tr("How big a critical hit is against other hits. 130% is the original.") })
damage({ key = "damageCritMark", kind = "toggle", label = tr("Critical hit mark"),
    text = tr("The ! after a critical hit's number, as in the original.") })
damage({ key = "damageColorDealt", kind = "choice", label = tr("Damage dealt glow"), swatches = true, picker = true,
    values = xivColors(xiv.FlyText.LOOKS.dealt.glow),
    text = tr("The glow around the damage you deal. XIV keeps the original orange.") .. SOFTENED })
damage({ key = "damageColorTaken", needs = needsAboutYou, kind = "choice", label = tr("Damage taken glow"),
    swatches = true, picker = true, values = xivColors(xiv.FlyText.LOOKS.taken.glow),
    text = tr("The glow around the damage you take. XIV keeps the original red.") .. SOFTENED })
damage({ key = "damageColorHealed", needs = needsAboutYou, kind = "choice", label = tr("Healing glow"),
    swatches = true, picker = true, values = xivColors(xiv.FlyText.LOOKS.healed.glow),
    text = tr("The glow around the healing you receive. XIV keeps the original green.") .. SOFTENED })
damage({ key = "damageSelfX", needs = needsAboutYou, tab = "hudText", section = "Text about you", kind = "range",
    label = tr("Horizontal"), range = L.fixed("BOTTOM", 1, 10), step = 10, format = pixels, apply = damageShow,
    text = tr("Where damage you take, healing and attacks you avoid start, from the center of the screen.") .. DAMAGE_TIP })
damage({ key = "damageSelfY", needs = needsAboutYou, tab = "hudText", section = "Text about you", kind = "range",
    label = tr("Vertical"), range = L.fixed("BOTTOM", 2, 10), step = 10, format = pixels, apply = damageShow,
    text = tr("Where damage you take, healing and attacks you avoid start, from the bottom of the screen.") .. DAMAGE_TIP })

add({ key = "sleepScene", tab = "appearance", section = "Logging out", kind = "toggle", label = tr("Sleep to log out"),
    text = tr("In an inn or a city, Log Out and /sleep settle you in for the night first. Press A to log out, or B to wake up.") })

local function paramChanged()
    xiv.ParameterBar.changed()
end

local needsParam = offWhileDefault("paramBar", tr("HP and MP bar"))

local function param(entry)
    entry.tab = entry.tab or "params"
    entry.section = "HP and MP"
    entry.needs = entry.needs or needsParam
    entry.apply = entry.apply or paramChanged
    return add(entry)
end

add({ key = "paramBar", tab = "params", section = "HP and MP", kind = "choice", label = tr("HP and MP bar"),
    apply = paramChanged,
    text = tr("Your HP and MP as gauges with their numbers. While it's on, the default player frame and DaylightUI's are hidden; your pet's frame stays."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Shows the XIV Forever HP and MP bar.") },
        { value = "game", label = tr("Default"), text = tr("Leaves your player frame as it is.") },
    } })
param({ key = "paramHpText", kind = "choice", label = tr("HP shown as"), text = tr("The number under the HP gauge."),
    values = {
        { value = "value", label = tr("Value"), text = tr("Your HP, as in the original.") },
        { value = "percent", label = tr("Percent"), text = tr("How full the gauge is.") },
    } })
param({ key = "paramLabels", kind = "toggle", label = tr("Labels"), text = tr("HP, MP and TP under each gauge's left end.") })
param({ key = "paramFilter", kind = "toggle", label = tr("Target filter"), needs = needsAll(needsParam, needsNav),
    text = tr("Over the HP gauge, what D-pad left and right cycle through. The sword shows whether your weapon is drawn or sheathed. After you pick a filter yourself, its button shows instead.") })
param({ key = "paramValues", kind = "toggle", label = tr("Numbers"), text = tr("Your HP, MP and TP under each gauge.") })
param({ key = "paramFormMana", kind = "toggle", label = tr("Mana in forms"),
    text = tr("In cat and bear form, druids see a third gauge: their mana beside their energy or rage. Off, they see only the form's.") })
param({ key = "paramFormTP", kind = "choice", label = tr("TP out of forms"),
    needs = needsAll(needsParam, offUnless("paramFormMana", tr("Mana in forms"))),
    text = tr("What a druid's TP gauge does outside cat and bear form. The gauges fade and slide rather than jump."),
    values = {
        { value = "keep", label = tr("Keep"), text = tr("TP stays, with the energy or rage of your last form. HP, MP and TP never move, like the original's three gauges.") },
        { value = "fade", label = tr("Fade"), text = tr("TP fades out and leaves its space empty, so HP and MP stay where they are.") },
        { value = "center", label = tr("Fade and center"), text = tr("TP fades out and HP and MP slide over to stay centered.") },
    } })
param({ key = "paramHpColor", kind = "choice", label = tr("HP color"), swatches = true, picker = true,
    values = classColors("ParameterBar", "HP_SWATCH", tr("The original green.")),
    text = tr("The color the HP gauge fills with.") .. SOFTENED })
param({ key = "paramPowerColors", kind = "choice", label = tr("MP and TP colors"),
    text = tr("The colors the MP and TP gauges fill with."),
    values = {
        { value = "xiv", label = tr("XIV"), text = tr("Pink MP and orange TP, as in the original. Rage and energy both show as TP.") },
        { value = "game", label = tr("Game"), text = tr("The game's colors: blue mana, red rage, yellow energy.") .. SOFTENED },
    } })
param({ key = "paramShields", kind = "toggle", label = tr("Shields"),
    text = tr("XIV+: absorb shields such as Power Word: Shield show as a gold stretch past the HP gauge's fill, and a gold line along its top for any part past your max HP.") })
param({ key = "paramShieldGold", kind = "toggle", label = tr("Gold HP with a shield"),
    text = tr("XIV+: your HP number turns gold while a shield is up. The game hides both your HP and the shield from addons, so it can't show them added together.") })
param({ key = "paramHeals", kind = "toggle", label = tr("Incoming heals"),
    text = tr("XIV+: heals on their way show as a pale green stretch past the HP gauge's fill.") })
param({ key = "paramCost", kind = "toggle", label = tr("Spell cost"),
    text = tr("XIV+: while you cast, the MP or TP the spell will use is shaded at the end of the gauge's fill.") })
param({ key = "paramRegen", kind = "toggle", label = tr("Mana regen"),
    text = tr("XIV+: after a spell that costs mana, a light crosses the MP gauge over the 5 seconds until your Spirit regen comes back. Another spell starts it over.") })
param({ key = "paramLength", kind = "range", label = tr("Gauge length"), min = 100, max = 200, step = 5, format = percent,
    text = tr("How long each gauge is. The numbers stay centered under them.") })
param({ key = "paramGap", kind = "range", label = tr("Gauge gap"), min = 0, max = 80, step = 1, format = pixels,
    text = tr("XIV+: space between the gauges, in the game's UI units. 0 sets them side by side, as in the original.") })
param({ key = "paramFade", kind = "choice", label = tr("Fade out of fights"),
    text = tr("XIV+: the bar fades while you're out of a fight, and comes back at once when one starts."),
    values = {
        { value = "never", label = tr("Off"), text = tr("The bar never fades, as in the original.") },
        { value = "idle", label = tr("Out of fights"), text = tr("Fades whenever you're out of a fight.") },
        { value = "full", label = tr("At full HP and MP"), text = tr("Out of a fight, the bar fades once your HP and MP are both full, and comes back as soon as either drops. Without mana, full HP is enough.") },
    } })
param({ key = "paramFaded", kind = "range", label = tr("Faded transparency"), min = 5, max = 100, step = 5, format = plain,
    needs = needsAll(needsParam, function()
        if xiv.setting("paramFade") == "never" then
            return tr("Off while Fade out of fights is Off.")
        end
        return nil
    end),
    text = tr("How see-through the bar gets when it fades. 100 is invisible. It stacks on the bar's Transparency under HUD Layout.") })
placeRows(param, { tab = "hudCharacter", apply = paramChanged }, "param", tr("the HP and MP bar"), 10, 2)
param({ key = "paramScale", tab = "hudCharacter", kind = "range", label = tr("Element Size"), min = 50, max = 200, step = 5,
    format = percent, text = tr("The bar's size.") })
param({ key = "paramAlpha", tab = "hudCharacter", kind = "range", label = tr("Transparency"), min = 0, max = 100, step = 1,
    format = plain, text = tr("How see-through the bar is. 100 is invisible.") })

local function expChanged()
    xiv.ExpBar.changed()
end

local needsExp = offWhileDefault("expBar", tr("EXP bar"))

local function exp(entry)
    entry.tab = entry.tab or "params"
    entry.section = "EXP bar"
    entry.needs = needsExp
    entry.apply = entry.apply or expChanged
    return add(entry)
end

add({ key = "expBar", tab = "params", section = "EXP bar", kind = "choice", label = tr("EXP bar"), apply = expChanged,
    text = tr("A thin bar with your class, level and EXP. While it's on, the default XP and reputation bars are hidden."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Shows the XIV Forever EXP bar.") },
        { value = "game", label = tr("Default"), text = tr("Leaves your XP bar as it is.") },
    } })
exp({ key = "expText", kind = "toggle", label = tr("Class, level and EXP"), text = tr("The line of text under the bar.") })
exp({ key = "expRested", kind = "toggle", label = tr("Rested bonus"),
    text = tr("A teal stretch past your EXP, as far as your rested bonus reaches.") })
exp({ key = "expGains", kind = "toggle", label = tr("EXP gains"),
    text = tr("XIV+: each EXP gain lights up for a moment before the fill grows into it, with the same timing as a heal on the HP bar.") })
exp({ key = "expQuests", kind = "toggle", label = tr("Finished quests"),
    text = tr("XIV+: the EXP from quests you've finished but not handed in, as a gold stretch past your EXP. The rested bonus starts after it.") })
exp({ key = "expRepFlash", kind = "toggle", label = tr("Reputation gains"),
    text = tr("XIV+: when you gain reputation, the bar shows that faction for 4 seconds: its name, your standing and how far into it you are, in the standing's color.") })
exp({ key = "expAtMax", kind = "choice", label = tr("At max level"), text = tr("What the bar does once you can't earn more EXP."),
    values = {
        { value = "show", label = tr("Show"), text = tr("An empty bar reading EXP -/-, as in the original.") },
        { value = "hide", label = tr("Hide"), text = tr("The bar goes away.") },
    } })
exp({ key = "expLength", kind = "range", label = tr("Bar length"), min = 50, max = 200, step = 5, format = percent,
    text = tr("How long the bar is.") })
placeRows(exp, { tab = "hudCharacter", apply = expChanged }, "exp", tr("the EXP bar"), 10, 2)
exp({ key = "expScale", tab = "hudCharacter", kind = "range", label = tr("Element Size"), min = 50, max = 200, step = 5,
    format = percent, text = tr("The bar's size.") })
exp({ key = "expAlpha", tab = "hudCharacter", kind = "range", label = tr("Transparency"), min = 0, max = 100, step = 1,
    format = plain, text = tr("How see-through the bar is. 100 is invisible.") })

local function restedChanged()
    xiv.Rested.refresh()
end

local function restedShow()
    xiv.Rested.preview()
end

local RESTED_TIP = tr(" Shows it for a few seconds as you change it.")

add({ key = "restedMoon", tab = "params", section = "Rested marker", kind = "toggle", label = tr("Rested moon"),
    apply = restedChanged,
    text = tr("A crescent moon while you're resting in an inn or city.") })
add({ key = "restedSize", tab = "hudCharacter", section = "Rested marker", kind = "range", label = tr("Element Size"), min = 50,
    max = 200, step = 5, format = percent, apply = restedShow,
    text = tr("The moon's size. While the EXP bar is on, it also grows with the bar's Element Size.") .. RESTED_TIP })
local function restedOnBar()
    if xiv.setting("expBar") == "ffxiv" then
        return tr("Off while the EXP bar is on: the moon sits at its right end.")
    end
    return nil
end

placeRows(add, { tab = "hudCharacter", section = "Rested marker", apply = restedShow, needs = restedOnBar, tip = RESTED_TIP },
    "rested", tr("the moon"), 10, 10)

add({ key = "mapReplace", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Map"),
    needs = xiv.MapCommand.needs, apply = function() xiv.MapCommand.apply() end,
    text = tr("XIV Forever's map in place of the game's. The game's map key opens it, and so does Map in the main menu, on the Keybind tabs and in the minimap's menu. Off gives them all back to the game's map.") })
add({ key = "minimapPaper", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Minimap"),
    needs = xiv.MapCommand.needs, apply = function() xiv.Minimap.refresh() end,
    text = tr("XIV Forever's minimap in place of the game's: your zone's map in a gold ring at the top right. In a cave or a building it moves in closer. Off brings the game's minimap back.") })
add({ key = "minimapGame", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Minimap in dungeons"),
    needs = function()
        if not xiv.setting("minimapPaper") then
            return tr("Only while Minimap is on.")
        end
        return nil
    end,
    text = tr("Where the zone's map can't follow you, such as in dungeons, the gold ring shows the ground around you in the map's colors. The way you face is always up there. Off brings the game's minimap back.") })
add({ key = "minimapZoom", tab = "appearance", section = "Map Settings", kind = "range", label = tr("Zoom"), min = 50, max = 300,
    step = 5, format = percent, apply = function() xiv.Minimap.refresh() end,
    text = tr("How close the minimap shows the ground. The mouse wheel and the + and − buttons change it too. Outdoors it stops at about 240%, and in some cities at about 125%.") })
add({ key = "minimapScale", tab = "appearance", section = "Map Settings", kind = "range", label = tr("Minimap size"), min = 50,
    max = 150, step = 5, format = percent, apply = function() xiv.Minimap.refresh() end,
    text = tr("The size of the minimap, its letters and buttons, and the coordinates under it. 100% is as large as the game's own minimap. It stays in the top right corner; the Duty List moves down to clear it.") })
add({ key = "minimapQuests", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Quests on the minimap"),
    apply = function() xiv.Minimap.refresh() end,
    text = tr("Marks your quests on the minimap. An orange arrow at the ring points to each quest on your Duty List that's farther away.") })
add({ key = "minimapAreas", tab = "appearance", section = "Map Settings", kind = "choice", label = tr("Quest areas on the minimap"),
    apply = function() xiv.Minimap.refresh() end,
    text = tr("Shades where your unfinished quests are done on the minimap too."),
    values = {
        { value = "off", label = tr("Off"), text = tr("Only the map shades them.") },
        { value = "picked", label = tr("Picked quest"), text = tr("The quest you last picked on the map or focused on the Duty List, in blue.") },
        { value = "tracked", label = tr("Tracked quests"), text = tr("That one in blue, and the quests on your Duty List in orange.") },
        { value = "all", label = tr("All quests"), text = tr("That one in blue, and every other quest in orange.") },
    } })
add({ key = "minimapOffers", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("New quests on the minimap"),
    apply = function() xiv.Minimap.refresh() end,
    needs = function()
        if not xiv.QuestMarks.db then
            return tr("Needs the QuestieDB addon.")
        end
        return nil
    end,
    text = tr("Marks people near you with a quest you can take on the minimap.") })
add({ key = "minimapIcons", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Cog menu icons"),
    text = tr("XIV+: an icon beside each line of the menu under the minimap's cog. What you can track and your addons show their own.") })
add({ key = "mapScale", tab = "appearance", section = "Map Settings", kind = "range", label = tr("Map size"), min = 50,
    max = 150, step = 5, format = percent, apply = function() xiv.MapWindow.relayout() end,
    text = tr("The size of the map and everything on it, the Journal beside it included. It follows the game's UI scale and shrinks to fit when your screen has no room. The map's gold corner sizes it too, keeping its top left where it is.") })
add({ id = "mapCenter", tab = "appearance", section = "Map Settings", kind = "action", label = tr("Map position"), button = xiv.sense("Center", "action"),
    run = function()
        xiv.store("mapX", 0)
        xiv.store("mapY", 0)
        xiv.MapWindow.relayout()
    end,
    text = tr("Puts the map back in the middle of your screen. Drag it by the strip along its top, or by the Journal's title, to move it.") })
add({ key = "mapIcons", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Map icons"),
    apply = function() xiv.MapWindow.applyTools() end,
    text = tr("Marks your quests on the map and shades where they are done, along with the quests you can take, the services and the entrances below. The eye button on the map's left does the same.") })
add({ key = "mapAreas", tab = "appearance", section = "Map Settings", kind = "choice", label = tr("Quest areas"),
    apply = function() xiv.MapWindow.applyTools() end,
    text = tr("Shades where your unfinished quests are done on the map."),
    values = {
        { value = "picked", label = tr("Under the cursor"), text = tr("Only the quest your cursor is on, in blue: its line in the Journal or its marker, with the mouse or the controller. When it's on none, the one you picked last.") },
        { value = "tracked", label = tr("Tracked quests too"), text = tr("That one in blue, and the quests on your Duty List in orange. Tick a quest in the Journal to add it.") },
        { value = "all", label = tr("All quests too"), text = tr("That one in blue, and every other quest in orange.") },
        { value = "off", label = tr("Off"), text = tr("No shading. The quests' markers stay.") },
    } })
add({ key = "mapShapes", tab = "appearance", section = "Map Settings", kind = "choice", label = tr("Area shapes"),
    apply = function()
        xiv.QuestAreas.forget()
        xiv.MapWindow.applyTools()
        xiv.Minimap.refresh()
    end,
    needs = function()
        if not xiv.QuestMarks.db then
            return tr("Needs the QuestieDB addon.")
        end
        return nil
    end,
    text = tr("How a quest's area is drawn, on the map and the minimap."),
    values = {
        { value = "spawns", label = tr("Around the spots"), text = tr("XIV+: follows every spot QuestieDB knows for what's left to do. A quest it has no spots for gets the game's area.") },
        { value = "game", label = tr("The game's"), text = tr("The area the game's own map shows, with its corners rounded.") },
    } })
add({ key = "mapOffers", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Quests you can take"),
    apply = function() xiv.MapWindow.applyTools() end,
    needs = function()
        if not xiv.setting("mapIcons") then
            return tr("Only while Map icons is on.")
        elseif not xiv.QuestMarks.db then
            return tr("Needs the QuestieDB addon.")
        end
        return nil
    end,
    text = tr("Marks everyone on the zone's map with a quest for your level, class and race. Point at one for its quests; click it, or press A with a controller, to head there.") })
add({ key = "mapServices", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Services"),
    apply = function() xiv.MapWindow.applyTools() end,
    needs = function()
        if not xiv.setting("mapIcons") then
            return tr("Only while Map icons is on.")
        elseif not xiv.QuestMarks.db then
            return tr("Needs the QuestieDB addon.")
        end
        return nil
    end,
    text = tr("Marks flight masters, inns, banks, auctioneers, battlemasters and repairs on the zone's map. Where they stand too close together, one stands for the rest until you zoom in, and its tip names them all.") })
add({ key = "mapDungeons", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Dungeon entrances"),
    apply = function() xiv.MapWindow.applyTools() end,
    needs = function()
        return not xiv.setting("mapIcons") and tr("Only while Map icons is on.") or nil
    end,
    text = tr("Marks the way into each dungeon and raid, with its name. Click the name, or use the mark's menu with a controller, for the map inside. A few newer ones show up after your first visit.") })
add({ key = "mapCaves", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Caves and mines"),
    apply = function() xiv.MapWindow.applyTools() end,
    needs = function()
        return not xiv.setting("mapIcons") and tr("Only while Map icons is on.") or nil
    end,
    text = tr("Marks the mouths of caves, mines and crypts once you zoom in. Point at one for its name; click it, or press A with a controller, to head there.") })
add({ key = "mapPartyClass", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Party in class colors"),
    apply = function() xiv.MapParty.gather() end,
    text = tr("XIV+: marks each party member on the map and the minimap in their class color. Off keeps XIV's colors.") })
add({ key = "minimapPartyDots", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("The game's party dots"),
    apply = function() xiv.MapParty.gather() end,
    needs = function()
        if not xiv.setting("minimapPaper") then
            return tr("Only while Minimap is on.")
        end
        return nil
    end,
    text = tr("XIV+: party members show on the minimap as the game's own dots. An arrow at the ring still points to anyone farther away.") })
add({ key = "mapRoute", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("PathLab's route"),
    apply = function() xiv.MapRoute.redraw() end,
    needs = function()
        if not xiv.Route.available() then
            return tr("Needs the PathLab addon.")
        end
        return nil
    end,
    text = tr("XIV+: draws the way PathLab found on the map and the minimap, faint where you ride a flight or a ship. A quest's Show the Way asks PathLab for one; without PathLab it sets the game's waypoint instead.") })
add({ key = "mapRouteButtons", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("PathLab's buttons"),
    apply = function() xiv.Route.placeButtons() end,
    needs = function()
        if not xiv.Route.available() then
            return tr("Needs the PathLab addon.")
        end
        return nil
    end,
    text = tr("Shows PathLab's own row of buttons and its notes beside the minimap. Either way, its settings are in the game's Options, under AddOns.") })
add({ key = "mapOpen", tab = "appearance", section = "Map Settings", kind = "choice", label = tr("Opens on"),
    text = tr("What the map shows when you open it."),
    values = {
        { value = "you", label = xiv.sense("You", "map"), text = tr("Closer in, with you in the middle.") },
        { value = "last", label = tr("Last view"), text = tr("Where you left it, or on you once you're in another zone.") },
        { value = "zone", label = tr("Whole zone"), text = tr("All of the zone you're in.") },
    } })
add({ key = "mapHints", tab = "appearance", section = "Map Settings", kind = "choice", label = tr("Button hints"),
    apply = function() xiv.MapWindow.redrawHints() end,
    text = tr("The controller buttons named under the map."),
    values = {
        { value = "short", label = tr("Short"), text = tr("XIV+: only the buttons that matter for what's under the crosshair. Hold L1 for the rest.") },
        { value = "all", label = tr("All"), text = tr("Every button the map uses, all the time.") },
    } })
add({ key = "mapBeyond", tab = "appearance", section = "Map Settings", kind = "choice", label = tr("Neighboring zones"),
    apply = function() xiv.MapWindow.reframe() end,
    text = tr("What the map shows past the zone you're looking at. Scroll into another zone and that one takes over, title ribbon and all."),
    values = {
        { value = "fade", label = tr("Fade in"), text = tr("XIV+: faint while you look at a whole zone, and drawn in full as you zoom in.") },
        { value = "show", label = tr("Always drawn"), text = tr("XIV+: one map without breaks at any zoom.") },
        { value = "hide", label = tr("Blank paper"), text = tr("Only the zone you're looking at, with its border and its exits.") },
    } })
add({ key = "mapLand", tab = "appearance", section = "Map Settings", kind = "choice", label = tr("Land colors"),
    apply = function() xiv.MapWindow.reframe() end,
    text = tr("How the ground you can walk on is colored, on the map and the minimap."),
    values = {
        { value = "full", label = tr("Full"), text = tr("What's there, in XIV's colors: yellow grass, warm sand, and lavender snow and rock.") },
        { value = "soft", label = tr("Soft"), text = tr("The same colors at about half strength.") },
        { value = "even", label = tr("Even"), text = tr("One pale yellow everywhere.") },
    } })
add({ key = "mapRooms", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Rooms in buildings"),
    apply = function() xiv.MapFloors.refresh() end,
    text = tr("XIV+: zoom in close, on the map or the minimap, and buildings show their rooms in place of their roofs. The one you're in shows the floor you're on, others their ground floor. Caves always show while you're in one.") })
add({ key = "mapNames", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Show place names"),
    apply = function() xiv.MapWindow.applyTools() end,
    text = tr("Names places and exits on the map. The T button on the map's left does the same.") })
add({ key = "mapLock", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Keep the map open"),
    apply = function() xiv.MapWindow.applyTools() end,
    text = tr("Escape no longer closes the map, and B only gives the controller back to your character. HUD Select (Back) goes back to the map. The padlock on the map's left does the same, and the round button at its corner always closes it.") })
add({ key = "mapPlaceSize", tab = "appearance", section = "Map Settings", kind = "range", label = tr("Place names"), min = 50,
    max = 200, step = 5, format = percent, apply = function() xiv.MapWindow.restyle() end,
    text = tr("The size of the area names on the map.") })
add({ key = "mapExitSize", tab = "appearance", section = "Map Settings", kind = "range", label = tr("Exit names"), min = 50,
    max = 200, step = 5, format = percent, apply = function() xiv.MapWindow.restyle() end,
    text = tr("The size of the zone names beside the map's exit arrows.") })
add({ key = "mapAllNames", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Name every area"),
    apply = function() xiv.MapWindow.restyle() end,
    text = tr("Shows every area's name on the map at any zoom, where it fits. Off names the largest areas first and adds smaller ones as you zoom in.") })
add({ key = "mapTitle", tab = "appearance", section = "Map Settings", kind = "choice", label = tr("Title letters"),
    apply = function() xiv.MapWindow.retitle() end,
    text = tr("The letters on the map's title ribbon. The header at the map's top left always names the zone in plain letters."),
    values = {
        { value = "eorzean", label = tr("Eorzean"), text = tr("The zone's name in Eorzean, a script that swaps each letter for its own. Plain in languages whose names aren't in Latin letters.") },
        { value = "plain", label = tr("Plain"), text = tr("The zone's name in plain letters.") },
    } })
add({ key = "mapLog", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Journal beside the map"),
    apply = function() xiv.MapWindow.relayout() end,
    text = tr("XIV+: the Journal's quest list inside the map's frame, your zone's first. Pick a quest to see where it is and what's left to do, tick its box to track it on the Duty List, and right-click for the Duty List's quest menu. With a controller, the D-pad steps through it.") })
add({ key = "mapLogSide", tab = "appearance", section = "Map Settings", kind = "choice", label = tr("Journal side"),
    apply = function() xiv.MapWindow.relayout() end,
    needs = function()
        if not xiv.setting("mapLog") then
            return tr("Only while Journal beside the map is on.")
        end
        return nil
    end,
    text = tr("Which side of the map the Journal is on."),
    values = {
        { value = "right", label = tr("Right"), text = tr("On the map's right, where the game docks its quest log.") },
        { value = "left", label = tr("Left"), text = tr("On the map's left, beside the map's header.") },
    } })
add({ key = "mapDetails", tab = "appearance", section = "Map Settings", kind = "choice", label = tr("Quest details"),
    apply = function() xiv.MapWindow.relayout() end,
    text = tr("XIV+: the picked quest's objectives, rewards, story and chain beside the map. With QuestieDB they also say who drops what you need and who to return to. With a controller, press right on the D-pad to go in, scroll with the right stick, and leave with B."),
    values = {
        { value = "page", label = tr("Over the list"), text = tr("XIV's quest page takes the Journal's place when you select a quest: click it, or press A on it. Back returns to the list. With Journal beside the map off, the page opens over the map.") },
        { value = "below", label = tr("Under the list"), text = tr("Fills the empty space under the Journal's quests, and follows as you move through them. With Journal beside the map off, XIV's quest page opens over the map.") },
        { value = "beside", label = tr("Next to the list"), text = tr("XIV's quest page opens over the map, next to the Journal, and follows as you move through the quests.") },
        { value = "off", label = tr("Off"), text = tr("Only the quest's steps, under its name in the Journal.") },
    } })
add({ key = "mapFly", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Fly to places"),
    text = tr("XIV+: picking a quest or another zone, or going back to yourself, flies the map there in one arc that rises, travels and settles, instead of jumping.") })
add({ key = "mapFlySpeed", tab = "appearance", section = "Map Settings", kind = "range", label = tr("Flight speed"), min = 50,
    max = 200, step = 10, format = percent,
    needs = function()
        if not xiv.setting("mapFly") then
            return tr("Only while Fly to places is on.")
        end
        return nil
    end,
    text = tr("How fast the map flies. A far place takes longer, up to about two and a half seconds.") })
add({ key = "mapMoveFade", tab = "appearance", section = "Map Settings", kind = "range", label = tr("Fade while moving"), min = 0,
    max = 100, step = 5, format = percent,
    text = tr("How see-through the map turns while you move. The starburst button on the map's left turns it on and off. With a controller, the map waits until you stand still to take it.") })
add({ key = "mapFightHide", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Hide during fights"),
    text = tr("The map goes away when a fight starts and comes back when it ends, just as you left it. You can still open it during the fight.") })
add({ key = "serverBar", tab = "appearance", section = "Server Info Bar", kind = "toggle", label = tr("Server info bar"),
    apply = function() xiv.ServerInfo.apply() end,
    text = tr("Your ruleset, unread mail, your connection and the time, centered above the minimap.") })
add({ key = "serverScale", tab = "appearance", section = "Server Info Bar", kind = "range", label = tr("Size"), min = 50,
    max = 150, step = 5, format = percent, apply = function() xiv.ServerInfo.apply() end,
    needs = function()
        if not xiv.setting("serverBar") then
            return tr("Only while the server info bar is on.")
        end
        return nil
    end,
    text = tr("The size of the server info bar. It stays centered above the minimap.") })
add({ key = "serverClock", tab = "appearance", section = "Server Info Bar", kind = "choice", label = tr("Time shown"),
    apply = function() xiv.ServerInfo.apply() end,
    needs = function()
        if not xiv.setting("serverBar") then
            return tr("Only while the server info bar is on.")
        end
        return nil
    end,
    text = tr("Which clocks the server info bar shows."),
    values = {
        { value = "local", label = tr("Local time"), text = tr("Your computer's clock, marked LT.") },
        { value = "server", label = tr("Server time"), text = tr("The realm's clock, marked ST. The game's day and night follow it.") },
        { value = "both", label = tr("Both"), text = tr("Local time, then server time.") },
    } })
add({ key = "serverClock24", tab = "appearance", section = "Server Info Bar", kind = "toggle", label = tr("24-hour clock"),
    apply = function() xiv.ServerInfo.apply() end,
    needs = function()
        if not xiv.setting("serverBar") then
            return tr("Only while the server info bar is on.")
        end
        return nil
    end,
    text = tr("Shows 16:20 instead of 4:20 p.m.") })
add({ key = "serverPing", tab = "appearance", section = "Server Info Bar", kind = "toggle", label = tr("Latency in numbers"),
    apply = function() xiv.ServerInfo.apply() end,
    needs = function()
        if not xiv.setting("serverBar") then
            return tr("Only while the server info bar is on.")
        end
        return nil
    end,
    text = tr("XIV+: your latency in milliseconds beside the connection bars. Hovering over the bars shows it either way.") })

local function castBarChanged()
    xiv.CastBar.changed()
end

local function castBarShow()
    xiv.CastBar.changed()
    xiv.CastBar.preview()
end

local needsCastBar = offWhileDefault("castBar", tr("Cast bar"))

local function cast(entry)
    entry.tab = entry.tab or "combat"
    entry.section = "Cast bar"
    entry.needs = needsCastBar
    entry.apply = entry.apply or castBarChanged
    return add(entry)
end

local CAST_TIP = tr(" Plays a sample cast as you change it.")

add({ key = "castBar", tab = "combat", section = "Cast bar", kind = "choice", label = tr("Cast bar"),
    apply = castBarChanged,
    text = withNote("CastBar", tr("Your casts, with the spell's icon, name and time left.")),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Shows the XIV Forever cast bar.") },
        { value = "game", label = tr("Default"), text = tr("Leaves your cast bar as it is.") },
    } })
cast({ key = "castBarIcon", kind = "toggle", label = tr("Spell icon"), text = tr("The spell's icon, left of the bar.") })
cast({ key = "castBarName", kind = "toggle", label = tr("Spell name"), text = tr("The spell's name, above the bar.") })
cast({ key = "castBarLabel", kind = "toggle", label = tr("CASTING"), text = tr("The CASTING label under the bar's left end.") })
cast({ key = "castBarTimer", kind = "toggle", label = tr("Time left"), text = tr("The time left, under the bar's right end.") })
cast({ key = "castBarInterrupt", kind = "toggle", label = tr("INTERRUPTED"),
    text = tr("Flashes INTERRUPTED when a cast is cut off.") })
cast({ key = "castBarColor", kind = "choice", label = tr("Bar color"), swatches = true, picker = true, values = classColors("CastBar", "FILL_COLOR", tr("The original pink.")),
    text = tr("The color the bar fills with. XIV keeps the original pink, and Class takes your class's color.") .. SOFTENED })
cast({ key = "castBarLength", kind = "range", label = tr("Bar length"), min = 100, max = 250, step = 5, format = percent,
    text = tr("How long the bar is. The time left keeps to its right end.") })
placeRows(cast, { tab = "hudCharacter", apply = castBarShow, tip = CAST_TIP }, "castBar", tr("the cast bar"), 10, 10)
cast({ key = "castBarScale", tab = "hudCharacter", kind = "range", label = tr("Element Size"), min = 50, max = 200, step = 5,
    format = percent, apply = castBarShow, text = tr("The bar's size.") .. CAST_TIP })
cast({ key = "castBarAlpha", tab = "hudCharacter", kind = "range", label = tr("Transparency"), min = 0, max = 100, step = 1,
    format = plain, apply = castBarShow, text = tr("How see-through the bar is. 100 is invisible.") .. CAST_TIP })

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
            return tr("Only rogues and druids have combo points.")
        end
        return nil
    end

    local needsJobGauge = needsAll(comboClass, offUnless("jobGauge", tr("the job gauge")))

    local function job(entry)
        entry.tab = entry.tab or "combat"
        entry.section = entry.section or "Job gauge"
        entry.needs = entry.needs or needsJobGauge
        entry.apply = entry.apply or jobGaugeShow
        return add(entry)
    end

    local JOB_TIP = tr(" Shows it for a few seconds as you change it.")

    local function comboSoundPreview(value)
        xiv.Sounds.preview(xiv.JobGauge.chimeKey(value))
    end

    local function comboAlignOnPlate()
        if xiv.setting("comboPlateLook") == xiv.JobGauge.LIMIT then
            return tr("Off while Look is Limit Break bar: the bar spans the gauge.")
        end
        return nil
    end

    local function plainLook(key)
        return function()
            if xiv.setting(key) ~= xiv.JobGauge.PLAIN then
                return tr("Off unless Look is Plain bar.")
            end
            return nil
        end
    end

    local COMBO_PIPS = {
        { value = "pips", label = tr("Same as Pips"), text = tr("The shape the Pips setting picks.") },
        { value = "chevron", label = tr("Chevrons"), text = tr("Monk's gold chevrons.") },
        { value = "diamond", label = tr("Diamonds"), text = tr("Ninja's gold diamonds.") },
        { value = "circle", label = tr("Circles"), text = tr("Gold rings holding glass orbs, from Monk's Beast Chakra gauge.") },
    }

    local COMBO_BARS = {
        { value = "limit", label = tr("Limit Break bar"),
            text = tr("A Limit Break bar split in five, as wide as the HP gauge above it. Lit cells pulse, and it flashes white as you spend points.") },
        { value = "plain", label = tr("Plain bar"),
            text = tr("A bar like the HP gauge above it, split in five, in the style's color. Width sets how much of the gauge it spans. Lit cells pulse, and it flashes white as you spend points.") },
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

    local COMBO_SIZE = tr(" With pips, 100% is the simple gauge's size. With Limit Break bar, it sets the bar's height; 100% is the Limit Break gauge's height. With Plain bar, it sets how thick the bar is; 100% is the HP gauge's thickness.")

    local COMBO_SOUNDS = {
        { value = "none", label = tr("Silent") },
        { value = "gaugeChime", label = tr("Gauge Chime"), text = tr("The older job gauge chime.") },
        { value = "gaugeFull", label = tr("Gauge Full"), text = tr("The newer chime that plays as a job gauge fills.") },
        { value = "lbCharged", label = tr("Limit Break Charged"), text = tr("The sound as a Limit Break bar fills.") },
        { value = "lbUnlocked", label = tr("Limit Break Unlocked") },
        { value = "lbActivated", label = tr("Limit Break Activated") },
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
            return tr("Off until By the TP gauge is Under or Right.")
        end
        return nil
    end

    job({ key = "jobGauge", kind = "toggle", label = tr("Job gauge"), needs = comboClass, apply = jobGaugeChanged,
        text = tr("Your combo points as a job gauge. Rogues always have it; druids have it in cat form. It shows the points on your target.") })
    job({ key = "jobGaugeStyle", kind = "choice", label = tr("Style"), needs = comboClass,
        text = tr("Which job's gauge your combo points take. It also sets the color of the simple pips and of the XIV+ points on the target bar, nameplate and TP gauge.") .. JOB_TIP,
        values = {
            { value = "class", label = tr("By class"), text = tr("Ninja's kunai for rogues, Monk's chakra for druids.") },
            { value = "monk", label = tr("Monk"), text = tr("Five chakra orbs in a tiger's head. Yellow pips in simple mode.") },
            { value = "ninja", label = tr("Ninja"), text = tr("Five kunai over a purple swirl. Purple pips in simple mode.") },
        } })
    job({ key = "jobGaugeMode", kind = "choice", label = tr("Display"), text = tr("How the job gauge looks.") .. JOB_TIP,
        values = {
            { value = "normal", label = tr("Normal"), text = tr("The job's full gauge art.") },
            { value = "simple", label = tr("Simple"), text = tr("A plain row of pips that shows the same points.") },
        } })
    job({ key = "jobGaugePips", kind = "choice", label = tr("Pips"), needs = comboClass,
        text = tr("The pips' shape in simple mode, and wherever an XIV+ Look is Same as Pips. Their color follows Style.") .. JOB_TIP,
        values = {
            { value = "style", label = tr("By style"), text = tr("Chevrons for Monk, diamonds for Ninja.") },
            { value = "chevron", label = tr("Chevrons"), text = tr("Monk's gold chevrons.") },
            { value = "diamond", label = tr("Diamonds"), text = tr("Ninja's gold diamonds.") },
            { value = "circle", label = tr("Circles"), text = tr("XIV+: gold rings holding glass orbs, from Monk's Beast Chakra gauge.") },
        } })
    job({ key = "comboSound", kind = "choice", label = tr("Sound at 5 points"), needs = comboClass, apply = comboSoundPreview,
        preview = comboSoundPreview, picker = true,
        text = tr("The sound as your combo points reach 5. It follows Sound Settings' Sounds switch."),
        values = comboSounds({ value = "style", label = tr("By style"),
            text = tr("Monk's chime, as its Chakra gauge chimes at 5. Silent for Ninja, as Kazematoi is.") }) })
    job({ key = "comboPointSound", kind = "choice", label = tr("Sound per point"), needs = comboClass, apply = soundPreview,
        preview = soundPreview, picker = true,
        text = tr("XIV+: the sound as you gain each combo point. At 5, Sound at 5 points plays instead unless it's Silent. Limit Break Charged is what a Limit Break bar plays as each bar fills. It follows Sound Settings' Sounds switch."),
        values = comboSounds() })

    local onTargetBar = needsAll(comboClass, offUnless("comboTarget", tr("On the target bar")))
    job({ key = "comboTarget", section = "Target bar points", kind = "toggle", label = tr("On the target bar"),
        apply = jobGaugeChanged, needs = needsAll(comboClass, offWhileDefault("targetBar", tr("Target bar"))),
        text = tr("XIV+: your combo points under the target bar's HP gauge. The target's statuses move down to make room.") })
    job({ key = "comboTargetLook", section = "Target bar points", kind = "choice", label = tr("Look"), apply = jobGaugeChanged,
        needs = onTargetBar, text = tr("XIV+: how the points under the target bar look."), values = comboLooks(true) })
    job({ key = "comboTargetSize", section = "Target bar points", kind = "range", label = tr("Size"), min = 25, max = 150,
        step = 5, format = percent, apply = jobGaugeChanged, needs = onTargetBar,
        text = tr("XIV+: how big the points under the target bar are.") .. COMBO_SIZE })
    job({ key = "comboTargetGap", section = "Target bar points", kind = "range", label = tr("Gap"), min = 0, max = 20, step = 1,
        format = pixels, apply = jobGaugeChanged, needs = onTargetBar,
        text = tr("XIV+: the space between the target bar's HP gauge and the points.") })
    job({ key = "comboTargetWidth", section = "Target bar points", kind = "range", label = tr("Width"), min = 20, max = 100,
        step = 5, format = percent, apply = jobGaugeChanged, needs = needsAll(onTargetBar, plainLook("comboTargetLook")),
        text = tr("XIV+: how much of the target bar's HP gauge the Plain bar spans, starting from its left end. 100% is the whole gauge.") })

    local onNameplate = needsAll(comboClass, offUnless("comboPlate", tr("On the nameplate")))
    job({ key = "comboPlate", section = "Nameplate points", kind = "toggle", label = tr("On the nameplate"),
        apply = jobGaugeChanged, needs = needsAll(comboClass, offWhileDefault("nameplates", tr("Nameplates"))),
        text = tr("XIV+: your combo points under your target's HP gauge on its nameplate. They fade and hide with the HP gauge.") })
    job({ key = "comboPlateLook", section = "Nameplate points", kind = "choice", label = tr("Look"), apply = jobGaugeChanged,
        needs = onNameplate, text = tr("XIV+: how the points on the nameplate look."), values = comboLooks(true) })
    job({ key = "comboPlateSize", section = "Nameplate points", kind = "range", label = tr("Size"), min = 25, max = 150,
        step = 5, format = percent, apply = jobGaugeChanged, needs = onNameplate,
        text = tr("XIV+: how big the points on the nameplate are, before the nameplate's own scale.") .. COMBO_SIZE })
    job({ key = "comboPlateGap", section = "Nameplate points", kind = "range", label = tr("Gap"), min = 0, max = 20, step = 1,
        format = pixels, apply = jobGaugeChanged, needs = onNameplate,
        text = tr("XIV+: the space between the nameplate's HP gauge and the points, before the nameplate's own scale.") })
    job({ key = "comboPlateWidth", section = "Nameplate points", kind = "range", label = tr("Width"), min = 20, max = 100,
        step = 5, format = percent, apply = jobGaugeChanged, needs = needsAll(onNameplate, plainLook("comboPlateLook")),
        text = tr("XIV+: how much of the nameplate's HP gauge the Plain bar spans. Alignment sets which end it starts from. 100% is the whole gauge.") })
    job({ key = "comboPlateAlign", section = "Nameplate points", kind = "choice", label = tr("Alignment"),
        apply = jobGaugeChanged, needs = needsAll(onNameplate, comboAlignOnPlate),
        text = tr("XIV+: where the pips, or a Plain bar narrower than the gauge, sit under the nameplate's HP gauge."),
        values = {
            { value = "left", label = tr("Left"), text = tr("The points line up with the gauge's left end.") },
            { value = "center", label = tr("Center"), text = tr("The points are centered under the gauge.") },
            { value = "right", label = tr("Right"), text = tr("The points line up with the gauge's right end.") },
        } })

    job({ key = "comboParam", section = "TP gauge points", kind = "choice", label = tr("By the TP gauge"),
        apply = jobGaugeChanged, needs = needsAll(comboClass, offWhileDefault("paramBar", tr("HP and MP bar"))),
        text = tr("XIV+: a row of pips with your TP gauge, as a dancer's feathers sit with its Esprit gauge."),
        values = {
            { value = "off", label = tr("Off"), text = tr("No pips by the TP gauge.") },
            { value = "under", label = tr("Under"), text = tr("Under the gauge after the TP label, with the number moved to the gauge's right end.") },
            { value = "right", label = tr("Right"), text = tr("Past the gauge's right end.") },
        } })
    job({ key = "comboParamLook", section = "TP gauge points", kind = "choice", label = tr("Look"), apply = jobGaugeChanged,
        needs = needsAll(comboClass, comboParamOn), text = tr("XIV+: the pips' shape by the TP gauge."),
        values = comboLooks(false) })
    job({ key = "comboParamSize", section = "TP gauge points", kind = "range", label = tr("Size"), min = 25, max = 150,
        step = 5, format = percent, apply = jobGaugeChanged, needs = needsAll(comboClass, comboParamOn),
        text = tr("XIV+: how big the pips by the TP gauge are. 100% is the simple gauge's size.") })
    placeRows(job, { tab = "hudCharacter", apply = jobGaugeShow, tip = JOB_TIP }, "jobGauge", tr("the job gauge"), 10, 10)
    job({ key = "jobGaugeScale", tab = "hudCharacter", kind = "range", label = tr("Element Size"), min = 50, max = 200, step = 5,
        format = percent, text = tr("The gauge's size.") .. JOB_TIP })
    job({ key = "jobGaugeAlpha", tab = "hudCharacter", kind = "range", label = tr("Transparency"), min = 0, max = 100, step = 1,
        format = plain, text = tr("How see-through the gauge is. 100 is invisible.") .. JOB_TIP })
end

add({ key = "windowCursor", tab = "appearance", section = "Windows", kind = "choice", label = tr("Window cursor"),
    sample = cursorSample, apply = function()
        xiv.WindowCursor.paint()
    end,
    text = tr("The cursor you move with the D-pad in windows and menus."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("A pointing hand, with the cursor sound as it moves.") },
        { value = "game", label = tr("Default"), text = tr("The default arrow, without a sound.") },
    } })
add({ key = "contextMenus", tab = "appearance", section = "Windows", kind = "choice", label = tr("Context menus"),
    text = tr("The menus that open on a target, a party member, a name in chat, the minimap and drop-down lists. A change shows the next time a menu opens."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("A grey box with warm white entries and a dark band on the one you're on.") },
        { value = "game", label = tr("Default"), text = tr("The game's own menus.") },
    } })
add({ key = "bags", tab = "appearance", section = "Windows", kind = "choice", label = tr("Bags"),
    needs = function() return xiv.Inventory.needs() end,
    text = tr("Your bags' window. A change shows after /reload."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("One dark window with a tab for each bag. LB and RB go through the tabs.") },
        { value = "game", label = tr("Default"), text = tr("The game's own bags.") },
    } })
add({ key = "bagsLayout", tab = "appearance", section = "Windows", kind = "choice", label = tr("Bag layout"),
    needs = function() return xiv.Inventory.needsBags() end, apply = function() xiv.Inventory.apply() end,
    text = tr("How much of your bags shows at once."),
    values = {
        { value = "all", label = tr("All bags"), text = tr("Every slot you have, ten across. X on a tab folds that bag away.") },
        { value = "two", label = tr("Two bags"), text = tr("Two bags side by side. The tabs turn the page.") },
        { value = "one", label = tr("One bag"), text = tr("A narrow window with one bag. The tabs turn the page.") },
    } })
add({ key = "bagsAt", tab = "appearance", section = "Windows", kind = "choice", label = tr("Bags: Anchor"), values = L.POINTS,
    needs = function() return xiv.Inventory.needsBags() end, apply = function() xiv.Inventory.apply() end,
    text = tr("The point of the screen the bags are measured from.") })
add({ key = "bagsX", tab = "appearance", section = "Windows", kind = "range", label = tr("Bags: Horizontal"),
    range = L.range("bags", 1, 10), step = 10, format = pixels, needs = function() return xiv.Inventory.needsBags() end,
    apply = function() xiv.Inventory.apply() end,
    text = tr("Distance right of the anchor point, in the game's UI units (pixels at 1080p). Left is negative.") })
add({ key = "bagsY", tab = "appearance", section = "Windows", kind = "range", label = tr("Bags: Vertical"),
    range = L.range("bags", 2, 10), step = 10, format = pixels, needs = function() return xiv.Inventory.needsBags() end,
    apply = function() xiv.Inventory.apply() end,
    text = tr("Distance up from the anchor point, in the game's UI units (pixels at 1080p). Down is negative.") })
add({ key = "bagsScale", tab = "appearance", section = "Windows", kind = "range", label = tr("Bags: Size"), min = 50, max = 200,
    step = 5, format = percent, needs = function() return xiv.Inventory.needsBags() end,
    apply = function() xiv.Inventory.apply() end,
    text = tr("How big the bags are. A window too tall for your screen shrinks to fit.") })
add({ key = "bank", tab = "appearance", section = "Windows", kind = "choice", label = tr("Bank"),
    needs = function() return xiv.Inventory.needs() end,
    text = tr("Your bank's window. A change shows after /reload."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("The same dark window as the bags, ten slots across.") },
        { value = "game", label = tr("Default"), text = tr("The game's own bank.") },
    } })
add({ key = "bankScale", tab = "appearance", section = "Windows", kind = "range", label = tr("Bank: Size"), min = 50, max = 200,
    step = 5, format = percent, needs = function() return xiv.Bank.needs() end,
    apply = function() xiv.Bank.apply() end,
    text = tr("How big the bank is. A window too tall for your screen shrinks to fit.") })
add({ key = "merchant", tab = "appearance", section = "Windows", kind = "choice", label = tr("Merchant"),
    text = tr("The window where you buy from a merchant. A change shows after /reload."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("The same dark window as the bags, with one list of items, their prices and how many are in your bags.") },
        { value = "game", label = tr("Default"), text = tr("The game's own merchant window.") },
    } })
add({ key = "merchantScale", tab = "appearance", section = "Windows", kind = "range", label = tr("Merchant: Size"), min = 50, max = 200,
    step = 5, format = percent, needs = function() return xiv.Shop.needs() end,
    apply = function() xiv.Shop.apply() end,
    text = tr("How big the merchant window is. A window too tall for your screen shrinks to fit.") })
add({ key = "merchantIcons", tab = "appearance", section = "Windows", kind = "choice", label = tr("Merchant: Icons"),
    needs = function() return xiv.Shop.needs() end,
    apply = function() xiv.Shop.apply() end,
    text = tr("The pictures on the merchant window's buttons for repairs and junk."),
    values = {
        { value = "wow", label = tr("WoW"), text = tr("The game's own anvil, hammer and money bag.") },
        { value = "xiv", label = tr("XIV"), text = tr("XIV's wrench, hammer and gold pouch.") },
    } })
add({ key = "merchantRepairs", tab = "appearance", section = "Windows", kind = "choice", label = tr("Merchant: Repairs"),
    needs = function() return xiv.Shop.needs() end,
    apply = function() xiv.Shop.apply() end,
    text = tr("How you repair gear at a merchant."),
    values = {
        { value = "window", label = tr("Window"), text = tr("One icon opens a window that lists your damaged gear, with the condition and cost of each item. Choose an item to repair it, or Repair All for the whole list.") },
        { value = "icons", label = tr("Icons"), text = tr("XIV+: icons in the merchant window repair everything or one item at a time.") },
    } })
add({ key = "repairAsk", tab = "appearance", section = "Windows", kind = "choice", label = tr("Merchant: Ask before repairs"),
    needs = function() return xiv.Repairs.needs() end, values = function() return xiv.Repairs.asks() end,
    text = tr("Whether the repair window shows the cost and asks Yes or No first.") })
add({ key = "mail", tab = "appearance", section = "Windows", kind = "choice", label = tr("Mail"),
    text = tr("The mailbox, an open letter and the page where you write one. A change shows after /reload."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("XIV's letter list, letter paper and letter editor.") },
        { value = "game", label = tr("Default"), text = tr("The game's own mailbox.") },
    } })
add({ key = "mailScale", tab = "appearance", section = "Windows", kind = "range", label = tr("Mail: Size"), min = 50, max = 200,
    step = 5, format = percent, needs = function() return xiv.Mail.needs() end,
    apply = function() xiv.Mail.apply() end,
    text = tr("How big the mail windows are. A window too tall for your screen shrinks to fit.") })
add({ key = "mailIcons", tab = "appearance", section = "Windows", kind = "choice", label = tr("Mail: Icons"),
    needs = function() return xiv.Mail.needs() end,
    apply = function() xiv.Mail.apply() end,
    text = tr("The picture beside each letter in the list."),
    values = {
        { value = "xiv", label = tr("XIV"), text = tr("XIV's envelope, gift or coin purse. It turns gray once you've read the letter.") },
        { value = "wow", label = tr("WoW"), text = tr("The icon of the item in the letter, or the game's envelope.") },
    } })
add({ key = "character", tab = "appearance", section = "Windows", kind = "choice", label = tr("Character"),
    text = tr("Your gear, attributes, gear sets and titles, with reputation, skills and currency on the other tabs. A change shows after /reload."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("XIV's Character window: attributes on the left, your gear on the right.") },
        { value = "game", label = tr("Default"), text = tr("The game's own Character window.") },
    } })
add({ key = "characterScale", tab = "appearance", section = "Windows", kind = "range", label = tr("Character: Size"), min = 50, max = 200,
    step = 5, format = percent, needs = function() return xiv.Character.needs() end,
    apply = function() xiv.Character.apply() end,
    text = tr("How big the Character window is. A window too tall for your screen shrinks to fit.") })
add({ key = "spellbook", tab = "appearance", section = "Windows", kind = "choice", label = tr("Spellbook"),
    text = tr("Your spells, your pet's spells and your outfits. A change shows after /reload."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("XIV's Actions & Traits window: categories on the left, spells on the right.") },
        { value = "game", label = tr("Default"), text = tr("The game's own spellbook.") },
    } })
add({ key = "spellbookColumns", tab = "appearance", section = "Windows", kind = "choice", label = tr("Spellbook: Columns"),
    needs = function() return xiv.Spellbook.needs() end, apply = function() xiv.PlayerSpells.apply() end,
    text = tr("How many spells sit side by side. With a controller, %1 in the spellbook's gear menu switches this too.", SPELLBOOK_COMPACT_VIEW),
    values = {
        { value = "three", label = tr("Three"), text = tr("As wide as XIV's window.") },
        { value = "two", label = tr("Two"), text = tr("A narrower window that scrolls more.") },
    } })
add({ key = "spellbookIcons", tab = "appearance", section = "Windows", kind = "toggle", label = tr("Spellbook: Category icons"),
    needs = function() return xiv.Spellbook.needs() end, apply = function() xiv.PlayerSpells.apply() end,
    text = tr("Show an icon beside each category on the left.") })
add({ key = "spellbookLessons", tab = "appearance", section = "Windows", kind = "toggle", label = tr("Spellbook: Unlearned spells"),
    needs = function() return xiv.Spellbook.needs() end, apply = function() xiv.PlayerSpells.apply() end,
    text = tr("List the next rank or spell you can learn below the ones you know, with its level. A gold level means you can learn it now.") })
add({ key = "spellbookScale", tab = "appearance", section = "Windows", kind = "range", label = tr("Spellbook: Size"), min = 50, max = 200,
    step = 5, format = percent, needs = function() return xiv.Spellbook.needs() end,
    apply = function() xiv.PlayerSpells.apply() end,
    text = tr("How big the spellbook is. A window too tall for your screen shrinks to fit.") })
add({ key = "talents", tab = "appearance", section = "Windows", kind = "choice", label = tr("Talents"),
    text = tr("Your talents, and the talents of players you inspect. A change shows after /reload."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("WoW's talent paintings in an XIV window: three trees side by side, and builds you can save and load.") },
        { value = "game", label = tr("Default"), text = tr("The game's own talents window.") },
    } })
add({ key = "talentsScale", tab = "appearance", section = "Windows", kind = "range", label = tr("Talents: Size"), min = 50, max = 200,
    step = 5, format = percent, needs = function() return xiv.TalentPage.needs() end,
    apply = function() xiv.PlayerSpells.apply() end,
    text = tr("How big the talents window is. A window too tall for your screen shrinks to fit.") })
add({ key = "playerTalents", tab = "appearance", section = "Windows", kind = "toggle", label = tr("Talents in player tooltips"),
    text = tr("XIV+: pointing at a player shows their main talent tree and their points in all three. The player has to be close enough to inspect, and the first time takes a moment. Nobody is looked up during a fight.") })
add({ key = "trade", tab = "appearance", section = "Windows", kind = "choice", label = tr("Trade"),
    text = tr("The window where you trade with another player. A change shows after /reload."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("The same dark window as the bags, with your side of the trade above the other player's.") },
        { value = "game", label = tr("Default"), text = tr("The game's own trade window.") },
    } })
add({ key = "tradeScale", tab = "appearance", section = "Windows", kind = "range", label = tr("Trade: Size"), min = 50, max = 200,
    step = 5, format = percent, needs = function() return xiv.Trade.needs() end,
    apply = function() xiv.Trade.apply() end,
    text = tr("How big the trade window is. A window too tall for your screen shrinks to fit.") })
add({ key = "tradeGil", tab = "appearance", section = "Windows", kind = "toggle", label = tr("Trade: Show gil"),
    needs = function() return xiv.Trade.gilNeeds() end,
    apply = function() xiv.Trade.apply() end,
    text = tr("Shows the total in gil beside the gold, silver and copper, on both sides of the trade. Turn it off to see only the coins.") })
add({ key = "loot", tab = "appearance", section = "Windows", kind = "choice", label = tr("Loot"),
    text = tr("The window with what a corpse or a chest holds. A change shows after /reload."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("The same dark window as the bags, with the item icons beside their names.") },
        { value = "game", label = tr("Default"), text = tr("The game's own loot window.") },
    } })
add({ key = "lootScale", tab = "appearance", section = "Windows", kind = "range", label = tr("Loot: Size"), min = 50, max = 200,
    step = 5, format = percent, needs = function() return xiv.Loot.needs() end,
    apply = function() xiv.Loot.apply() end,
    text = tr("How big the loot window is.") })
add({ key = "rolls", tab = "appearance", section = "Windows", kind = "choice", label = tr("Loot rolls"),
    text = tr("Where you choose %1, %2 or %3 for your group's loot. A change shows after /reload.", NEED, GREED, PASS),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("One panel with every item your group is rolling for. Pick an item, then %1, %2 or %3. The X folds the panel away until you click it.", NEED, GREED, PASS) },
        { value = "game", label = tr("Default"), text = tr("The game's own box for each item.") },
    } })
add({ key = "rollsAt", tab = "appearance", section = "Windows", kind = "choice", label = tr("Loot rolls: Anchor"), values = L.POINTS,
    needs = function() return xiv.Rolls.needs() end, apply = function() xiv.Rolls.apply() end,
    text = tr("The point of the screen the roll panel is measured from.") })
add({ key = "rollsX", tab = "appearance", section = "Windows", kind = "range", label = tr("Loot rolls: Horizontal"),
    range = L.range("rolls", 1, 10), step = 10, format = pixels, needs = function() return xiv.Rolls.needs() end,
    apply = function() xiv.Rolls.apply() end,
    text = tr("Distance right of the anchor point, in the game's UI units (pixels at 1080p). Left is negative.") })
add({ key = "rollsY", tab = "appearance", section = "Windows", kind = "range", label = tr("Loot rolls: Vertical"),
    range = L.range("rolls", 2, 10), step = 10, format = pixels, needs = function() return xiv.Rolls.needs() end,
    apply = function() xiv.Rolls.apply() end,
    text = tr("Distance up from the anchor point, in the game's UI units (pixels at 1080p). Down is negative.") })
add({ key = "rollsScale", tab = "appearance", section = "Windows", kind = "range", label = tr("Loot rolls: Size"), min = 50, max = 200,
    step = 5, format = percent, needs = function() return xiv.Rolls.needs() end,
    apply = function() xiv.Rolls.apply() end,
    text = tr("How big the roll panel is.") })
add({ key = "rollsFit", tab = "appearance", section = "Windows", kind = "toggle", label = tr("Loot rolls: Fit to items"),
    needs = function() return xiv.Rolls.needs() end,
    apply = function() xiv.Rolls.apply() end,
    text = tr("Makes the roll panel only as big as its items need. Turn it off to always have XIV's full size.") })
add({ key = "dialogs", tab = "appearance", section = "Windows", kind = "choice", label = tr("Pop-ups"),
    text = tr("The boxes that ask you something, such as before an item is deleted, and the one that splits a stack. A change shows after /reload."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("The same dark window as the bags, with XIV's buttons.") },
        { value = "game", label = tr("Default"), text = tr("The game's own boxes.") },
    } })
add({ key = "dialogsScale", tab = "appearance", section = "Windows", kind = "range", label = tr("Pop-ups: Size"), min = 50, max = 200,
    step = 5, format = percent, needs = function() return xiv.Dialogs.needs() end,
    apply = function() xiv.Dialogs.apply() end,
    text = tr("How big the pop-ups are.") })
for _, row in ipairs({
    { "itemQuality", tr("Show item quality colors."), tr("XIV+: a ring in the quality color around uncommon and better items in your bags, bank and mail, and their names in that color at a merchant. Color softness and Color brightness under Appearance quiet it.") },
    { "itemQuest", tr("Show a ring on quest items."), tr("XIV+: a gold ring around quest items in your bags and bank. It wins over the quality color.") },
    { "itemNew", tr("Show a glow on new items."), tr("XIV+: an item you just got glows in your bags until you look at it.") },
    { "itemStacks", tr("Combine stacks."), tr("XIV+: several stacks of the same item take one slot in your bags and bank, with the whole amount on it. Two bags and One bag combine within each bag.") },
    { "itemCategories", tr("Sort items into categories."), tr("XIV+: equipment, consumables, quest items and so on under their own headings in your bags and bank, with your empty slots as one. In your bags it needs the All bags layout.") },
}) do
    add({ key = row[1], tab = "appearance", section = "Windows", kind = "toggle", label = row[2], text = row[3],
        needs = function()
            if row[1] == "itemQuality" and not xiv.Shop.needs() then
                return nil
            end
            return xiv.Bank.needs() and xiv.Inventory.needsBags()
        end,
        apply = function()
            xiv.Inventory.apply()
            xiv.Bank.apply()
            xiv.Shop.apply()
            xiv.Loot.apply()
            xiv.Rolls.apply()
        end })
end
add({ key = "settingsColumn", tab = "appearance", section = "Windows", kind = "choice", label = tr("Settings sections"),
    text = tr("How the column of sections down the left of this window looks."),
    values = {
        { value = "icons", label = tr("Icons"), text = tr("An icon for each section, as in the original. The name of the one you're on shows above it.") },
        { value = "names", label = tr("Icons and names"), text = tr("XIV+: each icon has its section's name beside it.") },
    } })

add({ key = "characterScore", tab = "appearance", section = "Gear Score", kind = "choice", label = tr("Character window number"),
    needs = function() return xiv.Character.needs() end, apply = function() xiv.Character.apply() end,
    text = tr("The number beside your character in the Character window and in the gear set list."),
    values = {
        { value = "score", label = tr("Gear score"),
            text = tr("How good your gear is for your role. Ten points are worth one item level of gear made for it.") },
        { value = "level", label = STAT_AVERAGE_ITEM_LEVEL, text = tr("The average level of what you wear, whatever its stats.") },
    } })
add({ key = xiv.GearChoice.key(xiv.GearChoice.class()), tab = "appearance", section = "Gear Score", kind = "choice", label = tr("Gear score role"),
    apply = function() xiv.GearScore.apply() end, values = function() return xiv.GearChoice.values() end,
    text = tr("Decides how much each stat counts. The weights for each role come from the WoWSims Forever simulator at level 60; below it Stamina and Spirit count too. Every class keeps its own choice. With Pawn, its scales are listed as well.") })
add({ key = "gearTip", tab = "appearance", section = "Gear Score", kind = "toggle", label = tr("Gear score in tooltips"),
    text = tr("XIV+: an item's tooltip shows how much your gear score would change if you wore it.") })
add({ key = "gearMarks", tab = "appearance", section = "Gear Score", kind = "toggle", label = tr("Upgrade arrows"),
    apply = function() xiv.GearScore.apply() end,
    text = tr("XIV+: a blue arrow marks items that would raise your gear score, in your bags and bank, at a merchant, when you loot or roll, and when you pick gear for a slot.") })
for _, stat in ipairs(xiv.GearChoice.statsOf(xiv.GearChoice.class())) do
    add({ key = xiv.GearChoice.statKey(xiv.GearChoice.class(), stat), tab = "appearance", section = "Gear Score", kind = "range",
        label = xiv.GearChoice.label(stat), min = 0, max = xiv.GearChoice.MOST, format = xiv.GearChoice.written, menuOnly = true,
        away = function() return not xiv.GearChoice.owns() end, start = function() return xiv.GearChoice.usual(stat) end,
        apply = function() xiv.GearScore.apply() end,
        text = tr("How much one point counts, or 1% where the name says so. The default is what it counts for your role, with your best attribute at 1.") })
end

local SCREEN_TIP = tr(" Shows a sample banner as you change it.")
local ZONE_TIP = tr(" Shows your zone's title as you change it.")

add({ key = "banners", tab = "banners", section = "General", kind = "toggle", label = tr("Banners"),
    text = tr("Turn off to go back to the usual banners."), apply = bannersChanged })
add({ key = "bannerQuestAccept", tab = "banners", section = "Moments", kind = "choice", label = tr("Quest accepted"),
    values = BANNER_PLAIN, apply = bannersChanged, sample = bannerSample("questAccept"),
    text = bannerText("questAccept", tr("A gold banner when you accept a quest.")) })
add({ key = "bannerQuestComplete", tab = "banners", section = "Moments", kind = "choice", label = tr("Quest turned in"),
    values = BANNER_PLAIN, apply = bannersChanged, sample = bannerSample("questComplete"),
    text = bannerText("questComplete", tr("A gold banner when you turn in a quest.")) })
add({ key = "bannerLevelUp", tab = "banners", section = "Moments", kind = "choice", label = tr("Level up"),
    values = BANNER_GAME, apply = bannersChanged, sample = bannerSample("levelUp"),
    text = bannerText("levelUp", tr("A gold Level Up! banner.")) })
add({ key = "bannerZone", tab = "banners", section = "Moments", kind = "choice", label = tr("New zone"),
    values = BANNER_GAME, apply = bannersChanged, sample = bannerSample("zone"),
    text = bannerText("zone", tr("A carved gold title as you enter a new zone.")) })
add({ key = "bannerArea", tab = "banners", section = "Moments", kind = "choice", label = tr("New area"),
    values = BANNER_GAME, apply = bannersChanged, sample = bannerSample("area"),
    text = bannerText("area", tr("A smaller title as you reach a named place, such as a town.")) })
add({ key = "bannerDutyStart", tab = "banners", section = "Moments", kind = "choice", label = tr("Duty commenced"),
    values = BANNER_PLAIN, apply = bannersChanged, sample = bannerSample("dutyStart"),
    text = bannerText("dutyStart", tr("A banner as you enter a dungeon or raid. Shows once per run.")) })
add({ key = "bannerDutyComplete", tab = "banners", section = "Moments", kind = "choice", label = tr("Duty complete"),
    values = BANNER_PLAIN, apply = bannersChanged, sample = bannerSample("dutyComplete"),
    text = bannerText("dutyComplete", tr("A banner when you defeat the last boss of a dungeon or raid.")) })
add({ key = "bannerDutyFailed", tab = "banners", section = "Moments", kind = "choice", label = tr("Duty failed"),
    values = BANNER_PLAIN, apply = bannersChanged, sample = bannerSample("dutyFailed"),
    text = bannerText("dutyFailed", tr("A banner when your group wipes on a boss.")) })
add({ key = "bannerY", tab = "hudText", section = "Banners", kind = "range", label = tr("Height"), min = 5, max = 90,
    step = 1, format = fromTop, apply = bannerShow("questAccept"),
    text = tr("How far down the screen the banners sit.") .. SCREEN_TIP })
add({ key = "bannerSize", tab = "hudText", section = "Banners", kind = "range", label = tr("Element Size"), min = 40, max = 200,
    step = 5, format = percent, apply = bannerShow("questAccept"), readOnShow = true,
    text = tr("The banners' size.") .. SCREEN_TIP })
add({ key = "bannerHold", tab = "banners", section = "Banners", kind = "range", label = tr("Time shown"), min = 1,
    max = 10, step = 0.5, format = holdSeconds, apply = bannerShow("questAccept"),
    text = tr("How long each banner stays before it fades.") .. SCREEN_TIP })
add({ key = "bannerDetail", tab = "banners", section = "Banners", kind = "toggle", label = tr("Quest name and level"),
    text = tr("Shows the quest name or your new level under the banner.") })
add({ key = "bannerZoneY", tab = "hudText", section = "Zone title", kind = "range", label = tr("Height"), min = 5,
    max = 90, step = 1, format = fromTop, apply = bannerShow("zone"),
    text = tr("How far down the screen the zone title sits.") .. ZONE_TIP })
add({ key = "bannerZoneSize", tab = "hudText", section = "Zone title", kind = "range", label = tr("Element Size"), min = 40,
    max = 200, step = 5, format = percent, apply = bannerShow("zone"), readOnShow = true,
    text = tr("The zone title's size.") .. ZONE_TIP })
add({ key = "bannerZoneHold", tab = "banners", section = "Zone title", kind = "range", label = tr("Time shown"),
    min = 1, max = 10, step = 0.5, format = holdSeconds, apply = bannerShow("zone"),
    text = tr("How long the zone title stays before it fades.") .. ZONE_TIP })
add({ key = "bannerRegion", tab = "banners", section = "Zone title", kind = "toggle", label = tr("Continent"),
    text = tr("Shows the continent above the zone name.") })
add({ key = "bannerZoneSub", tab = "banners", section = "Zone title", kind = "toggle", label = tr("Area under the name"),
    text = tr("Shows where you arrived, such as a town, under the zone name.") })
add({ key = "bannerPvP", tab = "banners", section = "Zone title", kind = "toggle", label = tr("PvP status"),
    text = tr("Shows the PvP status, such as Contested Territory, under the title.") })
add({ key = "bannerZoneColor", tab = "banners", section = "Zone title", kind = "choice", label = tr("Color"),
    text = tr("The color of the zone title."),
    values = {
        { value = "gold", label = tr("Gold"), text = tr("Always gold.") },
        { value = "pvp", label = tr("By PvP status"), text = tr("Blue in sanctuaries, green in friendly lands, red in enemy lands and orange where contested.") },
    } })
add({ key = "bannerFont", tab = "banners", section = "Zone title", kind = "choice", label = tr("Font"),
    values = bannerFonts, picker = true,
    text = tr("The font for the zone title and quest name.") })

local function countdownChanged()
    xiv.Countdown.changed()
end

local function countdownShow()
    xiv.Countdown.preview()
end

local COUNTDOWN_TIP = tr(" Plays a sample countdown as you change it.")

add({ key = "countdown", tab = "banners", section = "Countdown", kind = "choice", label = tr("Pull countdown"),
    values = BANNER_GAME, apply = countdownChanged,
    text = withNote("Countdown", tr("A big gold countdown when someone in your group starts a pull timer.")) })
add({ key = "countdownY", tab = "hudText", section = "Countdown", kind = "range", label = tr("Height"), min = 5, max = 90,
    step = 1, format = fromTop, apply = countdownShow,
    text = tr("How far down the screen the countdown sits.") .. COUNTDOWN_TIP })
add({ key = "countdownSize", tab = "hudText", section = "Countdown", kind = "range", label = tr("Element Size"), min = 40,
    max = 200, step = 5, format = percent, apply = countdownShow, readOnShow = true,
    text = tr("The countdown's size.") .. COUNTDOWN_TIP })
add({ key = "countdownMessages", tab = "banners", section = "Countdown", kind = "toggle", label = tr("Battle commencing notices"),
    text = tr("Shows Battle commencing notices at 20, 15, 10 and 5 seconds.") })

local function obtainedChanged()
    xiv.Obtained.changed()
end

local function obtainedShow()
    xiv.Obtained.changed()
    if xiv.setting("obtained") == "ffxiv" then
        xiv.Obtained.preview()
    end
end

local OBTAINED_TIP = tr(" Shows a sample as you change it.")

add({ key = "obtained", tab = "banners", section = "Obtained pop-ups", kind = "choice", label = tr("Obtained pop-ups"),
    apply = obtainedChanged,
    text = withNote("Obtained", tr("Items, money and experience appear beside your character as you get them.")),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Shows the XIV Forever pop-ups.") },
        { value = "game", label = tr("Default"), text = tr("Leaves loot to chat or your loot feed.") },
    } })
add({ key = "obtainedItems", tab = "banners", section = "Obtained pop-ups", kind = "toggle", label = tr("Items"),
    apply = obtainedChanged, text = tr("Items you loot, create, buy or get from a quest.") })
add({ key = "obtainedMoney", tab = "banners", section = "Obtained pop-ups", kind = "toggle", label = tr("Money"),
    apply = obtainedChanged, text = tr("Coins you loot, your share of a group's loot, and quest rewards.") })
add({ key = "obtainedXP", tab = "banners", section = "Obtained pop-ups", kind = "toggle", label = tr("Experience"),
    apply = obtainedChanged,
    text = tr("Experience you earn, with any rested bonus.") })
add({ key = "obtainedQuality", tab = "banners", section = "Obtained pop-ups", kind = "choice",
    label = tr("Lowest item quality"), apply = obtainedChanged, text = tr("Items below this quality don't show."),
    values = {
        { value = 0, label = tr("Poor"), text = tr("Everything, gray items too.") },
        { value = 1, label = tr("Common"), text = tr("White items and up.") },
        { value = 2, label = tr("Uncommon"), text = tr("Green items and up.") },
        { value = 3, label = tr("Rare"), text = tr("Blue items and up.") },
        { value = 4, label = tr("Epic"), text = tr("Purple items and up.") },
    } })
add({ key = "obtainedSize", tab = "hudText", section = "Obtained pop-ups", kind = "range", label = tr("Element Size"), min = 50,
    max = 200, step = 5, format = percent, apply = obtainedShow,
    text = tr("The text's size.") .. OBTAINED_TIP })
add({ key = "obtainedX", tab = "hudText", section = "Obtained pop-ups", kind = "range", label = tr("Across"),
    range = L.fixed("CENTER", 1, 10), step = 10, format = pixels, apply = obtainedShow,
    text = tr("Distance from the center of the screen.") .. OBTAINED_TIP })
add({ key = "obtainedY", tab = "hudText", section = "Obtained pop-ups", kind = "range", label = tr("Up"),
    range = L.fixed("CENTER", 2, 10), step = 10, format = pixels, apply = obtainedShow,
    text = tr("How far above the center of the screen the pop-ups start.") .. OBTAINED_TIP })
placeRows(add, { tab = "hudText", section = "Control Guide", needs = needsGuide, apply = guideShow, tip = GUIDE_TIP },
    "guide", tr("the control guide"), 2, 2)
add({ key = "guideScale", needs = needsGuide, tab = "hudText", section = "Control Guide", kind = "range",
    label = tr("Element Size"), min = 50, max = 200, step = 5, format = percent, apply = guideShow,
    text = tr("Size of the control guide.") .. GUIDE_TIP })
add({ key = "guideAlpha", needs = needsGuide, tab = "hudText", section = "Control Guide", kind = "range",
    label = tr("Transparency"), min = 0, max = 100, step = 1, format = plain, apply = guideShow,
    text = tr("How see-through the guide is. 100 is invisible.") })
do
    local TALK_TIP = tr(" Shows a sample text box for a few seconds when no NPC is talking.")
    local function talkShow()
        if xiv.setting("dialogue") then
            xiv.Talk.preview()
        end
    end
    placeRows(add, { tab = "hudText", section = "Text box", needs = needsDialogue, apply = talkShow, tip = TALK_TIP },
        "talk", tr("the text box"), 2, 2)
    add({ key = "talkScale", needs = needsDialogue, tab = "hudText", section = "Text box", kind = "range",
        label = tr("Element Size"), min = 50, max = 200, step = 5, format = percent, apply = talkShow,
        text = tr("Size of the text box, the NPC choices and the quest windows.") .. TALK_TIP })
end

add({ key = "sounds", tab = "sounds", section = "General", kind = "toggle", label = tr("Sounds"),
    text = tr("Turn off to go back to the usual sounds."), apply = mutesChanged })
add({ key = "soundsMenus", tab = "sounds", section = "General", kind = "toggle", label = tr("Menu sounds"),
    text = tr("Sounds as you move, choose and go back in XIV Forever's menus.") })
local function poolValues(...)
    local pools = {}
    for _, pool in ipairs({ ... }) do
        pools[pool] = true
    end
    return function()
        local list = { { value = "none", label = tr("Silent") } }
        for _, sound in ipairs(xiv.SOUNDS) do
            if pools[sound.pool] then
                list[#list + 1] = { value = sound.key, label = sound.label }
            end
        end
        return list
    end
end

add({ key = "soundCursor", tab = "sounds", section = "General", kind = "choice", label = tr("Cursor sound"),
    values = poolValues("cursor"), apply = soundPreview, preview = soundPreview, picker = true,
    text = tr("The sound as the cursor moves or a value changes.") })
add({ key = "soundAccept", tab = "sounds", section = "General", kind = "choice", label = tr("Accept sound"),
    values = poolValues("short", "cursor"), apply = soundPreview, preview = soundPreview, picker = true,
    text = tr("The sound when you choose something.") })
add({ key = "soundBack", tab = "sounds", section = "General", kind = "choice", label = tr("Back sound"),
    values = poolValues("short", "cursor"), apply = soundPreview, preview = soundPreview, picker = true,
    text = tr("The sound when you go back or cancel.") })
add({ key = "soundBlocked", tab = "sounds", section = "General", kind = "choice", label = tr("Blocked sound"),
    values = poolValues("short", "cursor"), apply = soundPreview, preview = soundPreview, picker = true,
    text = tr("The sound when a press does nothing, such as at the end of a list.") })
add({ key = "soundSwitch", tab = "sounds", section = "General", kind = "choice", label = tr("Switch sound"),
    values = poolValues("short", "cursor"), apply = soundPreview, preview = soundPreview, picker = true,
    text = tr("The sound when a tab changes, and each time HUD Select puts the cursor on the Duty List or takes it off.") })
add({ key = "soundLeave", tab = "sounds", section = "General", kind = "choice", label = tr("Leave sound"),
    values = poolValues("short", "cursor"), apply = soundPreview, preview = soundPreview, picker = true,
    text = tr("The sound when B takes the cursor off the Duty List.") })

local function musicChanged()
    xiv.Music.changed()
end

local function musicPreview(value)
    xiv.Music.preview(value)
end

local function musicText()
    local music = xiv.Music
    local text = tr("Plays XIV music in towns, fields, dungeons and fights. Turn off for the usual music.")
    if not music.installed() then
        return text .. tr(" Needs XIV Forever Music, a pack you build once from your own copy of XIV with the XIV Forever"
            .. " Music Importer. The steps are in MUSIC.md at github.com/waldnercharles/XIVForever.")
    end
    local missing = music.missing()
    if missing > 0 then
        return text .. tr(" Tracks missing from XIV Forever Music: %1. Run the XIV Forever Music Importer again to add"
            .. " them.", missing)
    end
    return text
end

local function hour(value)
    return string.format("%d:00", value)
end

local function fadeSeconds(value)
    return tr("%1 s", string.format("%.1f", value))
end

local function placeText(record)
    return tr("The place whose music plays in %1. Its day, night, battle and boss music follow on their own. Mount and"
        .. " inn music still play over it.", record.name)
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

add({ key = "music", tab = "music", section = "Music", kind = "toggle", label = tr("XIV music"), apply = musicChanged,
    text = musicText })
add({ key = "musicBattle", tab = "music", section = "Music", kind = "toggle", label = tr("Battle music"),
    apply = musicChanged, text = tr("Switches to the place's battle music while you fight, and its boss music in boss fights.") })
add({ key = "musicMount", tab = "music", section = "Music", kind = "toggle", label = tr("Mount music"),
    apply = musicChanged, text = tr("Plays the mount theme while you ride outside towns and dungeons.") })
add({ key = "musicFade", tab = "music", section = "Music", kind = "range", label = tr("Fade out"), min = 0, max = 5,
    step = 0.5, format = fadeSeconds, apply = musicChanged,
    text = tr("How long the music takes to fade out when it changes, such as when you cross into another zone or a fight ends. Battle music always cuts in quickly.") })
add({ key = "musicNightFrom", tab = "music", section = "Music", kind = "range", label = tr("Night from"), min = 0, max = 23,
    step = 1, format = hour, apply = musicChanged,
    text = tr("When places with night music change to it, by the server's clock.") })
add({ key = "musicNightUntil", tab = "music", section = "Music", kind = "range", label = tr("Night until"), min = 0,
    max = 23, step = 1, format = hour, apply = musicChanged,
    text = tr("When places change back to their day music, by the server's clock.") })
xiv.Music.row = add({ tab = "music", section = "Where you are", kind = "choice", label = tr("This zone"), menuOnly = true,
    values = xiv.Music.values, preview = musicPreview, picker = true, apply = musicChanged,
    text = tr("The place whose music plays where you are now. This changes the same setting as this zone's or dungeon's row below. Left and right jump between regions and duty types.") })
addPlaces("Zones", xiv.Music.ZONES)
addPlaces("Dungeons", xiv.Music.DUNGEONS)
addPlaces("Raids", xiv.Music.RAIDS)

schema.WINDOW_SOUNDS = {
    { value = "ffxiv", label = tr("XIV Forever"), text = tr("Uses the Window opens and Window closes sounds above.") },
    { value = "game", label = tr("Default"), text = tr("The usual sound for these windows.") },
    { value = "none", label = tr("Silent"), text = tr("No sound for these windows.") },
}

add({ key = "menuEntries", needs = needsMenuGuard, tab = "other", section = "XIV Forever Menus", kind = "toggle",
    label = tr("Hide other addons' menu entries."),
    apply = function()
        xiv.Addons.holdMenus()
    end,
    text = tr("An entry another addon adds to a game menu, such as a player's menu, stops the controller from moving through that menu. They're hidden only while you play with a controller.") })
add({ key = "xhbMasque", tab = "display", section = "Masque", kind = "toggle", label = tr("Let Masque skin the slots."),
    apply = viewChanged,
    text = tr("A Masque skin replaces the slot frames. Takes effect after a reload.") })
add({ id = "resetAll", tab = "other", section = "Reset", kind = "action", label = tr("Reset all settings"), button = tr("Reset"),
    ask = tr("Put every XIV Forever setting back to its default and reload the interface? Your cross hotbar slots stay."),
    run = function()
        xiv.Options.resetAll()
    end,
    optionsRun = function()
        xiv.Options.confirmReset(tr("click Reset again"))
    end,
    text = tr("Puts every XIV Forever setting back to its default and reloads the interface. Your cross hotbar slots stay.") })

local WINDOW_SOUND_TIP = tr("The sound these windows make as they open and close. Windows in a group share one sound.")

schema.SOUND_SECTIONS = {
    { tab = "moments", section = "Targets and combat", events = { target = true, untarget = true, combat = true, error = true } },
    { tab = "moments", section = "Group", countdown = true,
        events = { invite = true, ready = true, lootWon = true, instance = true, partyFull = true, wipe = true } },
    { tab = "moments", section = "Quests and progress", events = { questAccept = true, questComplete = true, questReady = true,
        levelUp = true, spell = true, achievement = true } },
    { tab = "moments", section = "Items and sets", events = { loot = true, gearSet = true, hotbarSet = true } },
    { tab = "moments", section = "Chat and other", events = { chat = true, whisper = true, screenshot = true, camp = true } },
    { tab = "windows", section = "Windows and buttons", events = { open = true, close = true, click = true, mailbox = true,
        mailboxClose = true } },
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
                add({ key = xiv.Sounds.variable(event), tab = place.tab, section = place.section, kind = "choice",
                    label = event.label, default = event.sound, values = soundValues(event), text = soundText(event),
                    apply = soundChanged, preview = soundPreview, picker = true })
            end
        end
        if place.countdown then
            add({ key = "countdownTick", tab = place.tab, section = place.section, kind = "choice", label = tr("Countdown tick"),
                values = poolValues("tick"), apply = soundPreview, preview = soundPreview, picker = true,
                text = tr("The sound with each number of the countdown, from 5 to 1.") })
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
        return { { value = true, label = tr("On") }, { value = false, label = tr("Off") } }
    end
    return entry.values or {}
end

function schema.button(entry)
    if type(entry.button) == "function" then
        return entry.button()
    end
    return entry.button or tr("Run")
end

function schema.text(entry)
    if type(entry.text) == "function" then
        return entry.text()
    end
    return entry.text or ""
end

function schema.get(entry)
    if entry.read then
        return entry.read()
    end
    if not entry.key then
        return nil
    end
    local value = xiv.db()[entry.key]
    if value == nil then
        return entry.start and entry.start() or entry.default
    end
    return value
end

function schema.save(entry, value)
    if entry.start and value == entry.start() then
        value = entry.default
    end
    xiv.store(entry.key, value)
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
        return #list > 0 and tr("Hotbar %1", table.concat(list, ", ")) or tr("None")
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
    if schema.get(entry) == value or not entry.key and not entry.write then
        return false
    end
    if entry.write then
        entry.write(value)
        return true
    end
    local setting = xiv.Options and xiv.Options.settings[entry.key]
    if setting then
        setting:SetValue(value)
        if schema.get(entry) == value then
            return true
        end
    end
    schema.save(entry, value)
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
        if entry.tab == tab and not entry.hidden and not (entry.away and entry.away()) then
            if entry.section ~= section then
                section = entry.section
                rows[#rows + 1] = { section = section }
            end
            rows[#rows + 1] = { entry = entry }
        end
    end
    for _, known in ipairs(schema.TABS) do
        if known.key == tab and known.rows then
            known.rows(rows)
        end
    end
    return rows
end

schema.addSounds()
