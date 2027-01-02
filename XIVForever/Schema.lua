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
        help = tr("Choose which abilities light up in a fight, and set their order and conditions."),
        rows = function(rows) xiv.ComboEditor.addRows(rows) end,
        reset = function() return xiv.ComboEditor.reset() end },
    { key = "items", page = tr("Hotbar Settings"), label = tr("Items"), listed = true,
        help = tr("Choose which buffs and items the item buttons use. Place the buttons from the Items page of the spellbook."),
        rows = function(rows) xiv.OwnBuffs.addRows(rows) end,
        reset = function() return xiv.OwnBuffs.reset() end },
    { key = "sounds", page = tr("Sound Settings"), label = tr("General"),
        help = tr("Turn XIV Forever's sounds on or off and choose the sounds of its menus.") },
    { key = "moments", page = tr("Sound Settings"), label = tr("Moments"),
        help = tr("Choose the sounds for alerts and big moments.") },
    { key = "windows", page = tr("Sound Settings"), label = tr("Windows"),
        help = tr("Choose the sounds windows make as they open and close.") },
    { key = "music", page = tr("Sound Settings"), label = tr("Music"),
        help = tr("Turn on XIV music, choose how it changes, and pick the music for each zone and dungeon.") },
    { key = "gamepad", page = tr("Gamepad Settings"), label = tr("Gamepad"),
        help = tr("Choose which menu Open Main Menu opens, and set up the control guide.") },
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
        help = tr("Set up merchants, other addons and the event log, or reset every setting.") },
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

local SOFTENED = tr(" Color softness and Color brightness under Appearance soften the other colors.")

local function xivColors(swatch)
    local values = { { value = xiv.Appearance.XIV, label = tr("XIV"), swatch = swatch, text = tr("Use XIV's color.") } }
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
            { value = "class", label = tr("Class"), swatch = { color.r, color.g, color.b }, text = tr("Use your class's color.") },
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
            return tr("Change %1 from Default to use this setting.", label)
        end
        return nil
    end
end

local function offUnless(key, name)
    return function()
        if not xiv.setting(key) then
            return tr("Turn on %1 to use this setting.", name)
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
    list[#list + 1] = { value = "UL", label = tr("Cycle Up - Left"), text = tr("Show the left side of the next set.") }
    list[#list + 1] = { value = "UR", label = tr("Cycle Up - Right"), text = tr("Show the right side of the next set.") }
    list[#list + 1] = { value = "DL", label = tr("Cycle Down - Left"), text = tr("Show the left side of the previous set.") }
    list[#list + 1] = { value = "DR", label = tr("Cycle Down - Right"), text = tr("Show the right side of the previous set.") }
    list[#list + 1] = { value = "X1", label = tr("Extra bar 1"),
        text = tr("Show a separate bar of 8 slots.") }
    list[#list + 1] = { value = "X2", label = tr("Extra bar 2"),
        text = tr("Show a second separate bar of 8 slots.") }
    return list
end

schema.ARROW_COLORS = {
    ffxiv = { label = tr("By combat"), text = tr("Glow gold until an enemy fights you, then red. Glow purple when another player has claimed it.") },
    reaction = { label = tr("By reaction"), text = tr("Glow red for enemies. Glow gold for neutral units until they fight.") },
    white = { label = tr("White"), text = tr("Glow white for every unit.") },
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
        local text = tr("Choose the sound for this event.")
        if sounds.hasGameSound(event) then
            text = text .. tr(" Any choice other than Default replaces the usual sound.")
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

local function moveText(name)
    return tr("Show %1 on screen with an outline and move it with the D-pad or the mouse. Press A to keep the new place, B to undo, or X to return it to its starting place. It attaches to the nearest anchor point.", name)
end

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
        text = moveText(name) .. tip })
    row({ key = prefix .. "At", kind = "choice", label = tr("Anchor"), values = L.POINTS,
        apply = function(value)
            L.reanchor(prefix)
            apply(value)
        end,
        text = tr("Choose the point of the screen that %1 is measured from. It stays in place when you change this, and keeps its distance from this point on wider or narrower screens.", name) .. tip })
    row({ key = prefix .. "X", kind = "range", label = tr("Horizontal"), range = L.range(prefix, 1, stepX), step = stepX,
        format = pixels, text = tr("Set the distance to the right of the anchor point, in UI units (pixels at 1080p). Use a negative number to move left.") .. tip })
    row({ key = prefix .. "Y", kind = "range", label = tr("Vertical"), range = L.range(prefix, 2, stepY), step = stepY,
        format = pixels, text = tr("Set the distance up from the anchor point, in UI units (pixels at 1080p). Use a negative number to move down.") .. tip })
end

local function holdSeconds(value)
    return tr("%1 s", string.format("%.1f", value))
end

local function fromTop(value)
    return tr("%1% down", value)
end

local BANNER_GAME = {
    { value = "ffxiv", label = tr("XIV Forever"), text = tr("Show the XIV Forever banner.") },
    { value = "game", label = tr("Default"), text = tr("Show the default banner.") },
    { value = "none", label = tr("Hidden"), text = tr("Show no banner.") },
}

local BANNER_PLAIN = {
    { value = "ffxiv", label = tr("On"), text = tr("Show the banner.") },
    { value = "game", label = tr("Off"), text = tr("Hide the banner.") },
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
        text = tr("Use carved gold letters with a dark halo.") } }
    local lsm = xiv.sharedMedia()
    if lsm then
        for _, name in ipairs(lsm:List("font")) do
            list[#list + 1] = { value = name, label = name }
        end
    end
    return list
end

local LAYOUT_TIP = tr(" Hold Back on this row to see the bar while you adjust it.")

add({ key = "crossbar", tab = "crossbar", section = "General Settings", kind = "toggle", label = tr("Enable cross hotbar."),
    text = tr("Show the cross hotbar when you hold L2 or R2. Turn off Controller Forever first, because both addons use the triggers."),
    apply = crossbarSwitch })
add({ key = "xhbAlways", tab = "crossbar", section = "General Settings", kind = "toggle",
    label = tr("Always display cross hotbar."), apply = viewChanged,
    text = tr("Keep the hotbar on screen at all times. When this is off, the hotbar appears when you press a trigger.") })
add({ key = "xhbHelp", tab = "crossbar", section = "General Settings", kind = "toggle", label = tr("Display hotbar help."),
    apply = viewChanged,
    text = tr("Show ability names above the bar you are holding.") })
add({ key = "xhbDuty", tab = "crossbar", section = "General Settings", kind = "toggle", label = tr("Enable duty action input."),
    combat = true, apply = crossbarChanged,
    text = tr("Press R3 while you hold a trigger to use the extra action that some quests and fights give you.") })
add({ key = "xhbEdit", tab = "crossbar", section = "General Settings", kind = "toggle", label = tr("Enable edit mode."),
    combat = true, apply = crossbarChanged,
    text = tr("Press Back while you hold a trigger to edit the hotbar. Select a slot, then move, swap or clear it. Edit mode is not available in combat or while the hotbar is locked.") })
add({ key = "xhbPlaceEdit", tab = "crossbar", section = "General Settings", kind = "toggle", label = tr("Place from windows in edit mode."),
    combat = true, apply = crossbarChanged,
    text = tr("Open edit mode when a window offers to put something on a hotbar. When this is off, the default editor opens, which reaches only sets 1 to 3.") })
add({ key = "xhbGuide", tab = "crossbar", section = "General Settings", kind = "toggle", label = tr("Display control guide."),
    apply = viewChanged,
    text = tr("Show button icons in the middle of the bar you are holding.") })
add({ key = "xhbFadeIdle", tab = "crossbar", section = "Cross Hotbar Transparency", kind = "range", label = tr("Standard"),
    min = 0, max = 100, step = 1, format = plain, apply = viewChanged,
    text = tr("Set how transparent the hotbar is while you hold no trigger. At 100, it is invisible.") })
add({ key = "xhbFadeActive", tab = "crossbar", section = "Cross Hotbar Transparency", kind = "range", label = tr("Active Set"),
    min = 0, max = 100, step = 1, format = plain, apply = viewChanged,
    text = tr("Set how transparent the bar you are holding is. At 100, it is invisible.") })
add({ key = "xhbFadeInactive", tab = "crossbar", section = "Cross Hotbar Transparency", kind = "range", label = tr("Inactive Set"),
    min = 0, max = 100, step = 1, format = plain, apply = viewChanged,
    text = tr("Set how transparent the other bars are while you hold one. At 100, they are invisible.") })
add({ key = "xhbSizeActive", tab = "crossbar", section = "Cross Hotbar Size", kind = "range", label = tr("Active Set"),
    min = 100, max = 130, step = 1, format = percent, apply = viewChanged,
    text = tr("Set how much the bar you are holding grows.") })
add({ key = "xhbSizeInactive", tab = "crossbar", section = "Cross Hotbar Size", kind = "range", label = tr("Inactive Set"),
    min = 50, max = 100, step = 1, format = percent, apply = viewChanged,
    text = tr("Set how much the other bars shrink while you hold one.") })
add({ key = "xhbActivation", tab = "crossbar", section = "Cross Hotbar Controls", kind = "choice", label = tr("Controls"),
    text = tr("Choose how L2 and R2 bring up their side of the cross hotbar."), combat = true, apply = crossbarChanged,
    values = {
        { value = "hold", label = tr("Hold"), text = tr("Show a side while you hold its trigger.") },
        { value = "toggle", label = tr("Toggle"), text = tr("Press a trigger to show its side, and press it again to hide it. Expanded hold and the W cross hotbar do not work with this choice.") },
        { value = "mixed", label = tr("Mixed"), text = tr("Tap a trigger to keep its side up, or hold it as with Hold. The W cross hotbar needs Hold.") },
    } })
add({ key = "xhbDisplayType", tab = "crossbar", section = "Cross Hotbar Display Type", kind = "choice", label = tr("Display type"),
    apply = viewChanged, text = tr("Choose the order of the four diamonds."),
    values = {
        { value = 1, label = tr("D-pad + Action Buttons"), text = tr("Place the D-pad buttons, then the face buttons, on each side.") },
        { value = 2, label = tr("D-pad + D-pad"), text = tr("Place both D-pad diamonds on the left and both face-button diamonds on the right.") },
    } })
add({ key = "xhbShowTop", tab = "crossbar", section = "W Cross Hotbar Display Settings", kind = "toggle",
    label = tr("Always display WXHB."), apply = viewChanged,
    text = tr("Keep both halves of the W cross hotbar on screen, even while its double tap is off.") })
add({ key = "xhbWXOnce", tab = "crossbar", section = "W Cross Hotbar Display Settings", kind = "toggle",
    label = tr("Return to XHB after WXHB input."), combat = true, apply = crossbarChanged,
    text = tr("Return to the side of the trigger you are holding after one action from the W cross hotbar.") })
add({ key = "xhbWXSeparate", tab = "crossbar", section = "W Cross Hotbar Display Settings", kind = "toggle",
    label = tr("Position WXHB separately from XHB."), apply = viewChanged,
    text = tr("Give each half of the W cross hotbar its own place and size. Set them under HUD Layout > Hotbars.") })
add({ key = "xhbTapTicks", tab = "crossbar", section = "W Cross Hotbar Display Settings", kind = "range",
    label = tr("WXHB input timer:"), min = 2, max = 5, step = 1, format = seconds, combat = true, apply = crossbarChanged,
    text = tr("Set how quickly the second tap must follow the first.") })
add({ key = "xhbSetChange", tab = "crossbar", section = "Hotbar Sets", kind = "toggle", label = tr("Change sets with R1."),
    combat = true, apply = crossbarChanged,
    text = tr("Hold R1 and press a button to choose a hotbar set. When this is off, R1 keeps its usual function.") })
add({ key = "xhbForms", tab = "crossbar", section = "Hotbar Sets", kind = "toggle", label = tr("Sets follow forms."),
    combat = true, apply = crossbarChanged,
    text = tr("Give forms and stances, such as druid forms and stealth, their own sets (5 to 8).") })
add({ key = "xhbRankUp", tab = "crossbar", section = "Abilities", kind = "toggle", label = tr("Upgrade spell ranks."),
    text = tr("Switch slots to a spell's new rank when you learn it. Type /xiv ranks to upgrade every slot at once.") })
add({ key = "xhbAutoPlace", tab = "crossbar", section = "Abilities", kind = "toggle", label = tr("Place new abilities."),
    text = tr("Place newly learned abilities in the first free slot.") })

add({ key = "xhbLR", tab = "custom", section = "Expanded Hold Controls (Cannot Use Toggle Type)", kind = "toggle",
    label = tr("Enable expanded controls with L2+R2."), combat = true, apply = crossbarChanged,
    text = tr("Hold one trigger, then the other, to show a bar of 8 slots in the middle of the main row.") })
add({ key = "xhbLRBar", tab = "custom", section = "Expanded Hold Controls (Cannot Use Toggle Type)", kind = "choice",
    label = tr("Display with: L2→R2"), values = routes, picker = true, combat = true, apply = crossbarChanged,
    text = tr("Choose the bar that appears when you hold L2, then R2.") })
add({ key = "xhbRLBar", tab = "custom", section = "Expanded Hold Controls (Cannot Use Toggle Type)", kind = "choice",
    label = tr("Display with: R2→L2"), values = routes, picker = true, combat = true, apply = crossbarChanged,
    text = tr("Choose the bar that appears when you hold R2, then L2.") })
add({ key = "xhbWX", tab = "custom", section = "W Cross Hotbar", kind = "toggle",
    label = tr("Enable WXHB with L2 and R2 double tap."), combat = true, apply = crossbarChanged,
    text = tr("Double tap L2 or R2 and hold the second press to show that half of the W cross hotbar. Set Controls to Hold to use this.") })
add({ key = "xhbWX8", tab = "custom", section = "W Cross Hotbar", kind = "choice", label = tr("Buttons"),
    combat = true, apply = crossbarChanged, text = tr("Choose which buttons the W cross hotbar uses."),
    values = {
        { value = false, label = tr("Only action buttons"), text = tr("Use four slots on the face buttons. The D-pad keeps its usual function.") },
        { value = true, label = tr("D-pad and action buttons"), text = tr("Use eight slots, as on the main row.") },
    } })
add({ key = "xhbWXL", tab = "custom", section = "W Cross Hotbar", kind = "choice",
    label = tr("Display with: Left/L2 double tap"), values = routes, picker = true, combat = true, apply = crossbarChanged,
    text = tr("Choose the bar that a double tap on L2 shows.") })
add({ key = "xhbWXR", tab = "custom", section = "W Cross Hotbar", kind = "choice",
    label = tr("Display with: Right/R2 double tap"), values = routes, picker = true, combat = true, apply = crossbarChanged,
    text = tr("Choose the bar that a double tap on R2 shows.") })
add({ key = "xhbAutoSwitch", tab = "custom", section = "Set Selection", kind = "toggle",
    label = tr("Enable auto hotbar switching when drawing/sheathing weapon."), combat = true, apply = crossbarChanged,
    text = tr("Switch to the first matching set below when combat starts or ends. Combat counts as drawn, and the rest of the time counts as sheathed.") })
add({ key = "xhbSheathedCustom", tab = "custom", section = "Set Selection", kind = "toggle",
    label = tr("Enable customization for when weapon is sheathed."), combat = true, apply = crossbarChanged,
    text = tr("Cycle only through the hotbars ticked below when you tap R1 out of combat.") })
add({ key = "xhbSheathedSets", tab = "custom", section = "Set Selection", kind = "sets", label = tr("Sheathed hotbars"),
    combat = true, apply = crossbarChanged,
    text = tr("Choose the hotbars to use out of combat. Select one with left and right, then press A.") })
add({ key = "xhbDrawnCustom", tab = "custom", section = "Set Selection", kind = "toggle",
    label = tr("Enable customization for when weapon is drawn."), combat = true, apply = crossbarChanged,
    text = tr("Cycle only through the hotbars ticked below when you tap R1 in combat.") })
add({ key = "xhbDrawnSets", tab = "custom", section = "Set Selection", kind = "sets", label = tr("Drawn hotbars"),
    combat = true, apply = crossbarChanged,
    text = tr("Choose the hotbars to use in combat. Select one with left and right, then press A.") })

add({ key = "xhbCooldownText", tab = "display", section = "Hotbar Display Settings", kind = "toggle",
    label = tr("Display recast times."), apply = viewChanged,
    text = tr("Show the time left on each cooldown.") })
add({ key = "xhbRecastPos", tab = "display", section = "Hotbar Display Settings", kind = "choice",
    label = tr("Recast Timer Position"), apply = viewChanged, text = tr("Choose where the recast seconds appear."),
    values = {
        { value = "corner", label = tr("Type 1: Bottom Left"), text = tr("Show small numbers in the bottom left corner.") },
        { value = "center", label = tr("Type 2: Centered"), text = tr("Show large numbers in the middle of the slot.") },
    } })
add({ key = "xhbRecastStyle", tab = "display", section = "Hotbar Display Settings", kind = "choice",
    label = tr("Recast sweep"), apply = viewChanged,
    text = tr("Choose how a slot shows its recast. Masque skins keep their own look."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Darken the icon, light it up again clockwise, and flash it when the action is ready.") },
        { value = "game", label = tr("Default"), text = tr("Use the default dark sweep.") },
    } })
add({ key = "xhbLock", tab = "display", section = "Hotbar Display Settings", kind = "toggle", label = tr("Lock hotbar."),
    apply = crossbarChanged,
    text = tr("Prevent abilities from being moved or dragged off. A padlock appears while the hotbar is locked.") })

add({ key = "xhbProcStyle", tab = "display", section = "Hotbar Highlights", kind = "choice",
    label = tr("Proc highlight"), apply = viewChanged,
    text = tr("Choose how a slot marks an action that a proc made instant, free or usable. This includes actions that work only after a dodge, a parry or a kill, or on a target below 20% health."),
    values = {
        { value = "ants", label = tr("XIV Forever"), text = tr("Show orange marching ants around the slot.") },
        { value = "glow", label = tr("WoW glow"), text = tr("XIV+: Show WoW's gold proc glow.") },
        { value = "off", label = tr("Off"), text = tr("Show no highlight.") },
    } })

add({ key = "xhbCombo", tab = "combos", section = "Combo Lights", kind = "toggle", label = tr("Combo lights."),
    combat = true, apply = crossbarChanged,
    text = tr("XIV+: Light the next action to use in a fight with blue marching ants. The lights follow a priority list for your class and talents, and never press a button for you. They replace the proc highlight on the same slot.") })
add({ key = "xhbComboBehind", tab = "combos", section = "Combo Lights", kind = "choice", label = tr("Attacks from behind"),
    combat = true, apply = crossbarChanged, needs = offUnless("xhbCombo", tr("combo lights")),
    text = tr("Choose when Shred, Backstab and other attacks from behind may light. Addons cannot read where you stand."), values = {
        { value = "auto", label = tr("Automatic"), text = tr("Skip them while the target attacks you, and for a moment after the game says you must be behind it.") },
        { value = "always", label = tr("Always"), text = tr("Light them wherever you stand.") },
        { value = "never", label = tr("Never"), text = tr("Never light them.") },
    } })
add({ key = "xhbComboMoving", tab = "combos", section = "Combo Lights", kind = "toggle", label = tr("Skip cast times while moving."),
    combat = true, apply = crossbarChanged, needs = offUnless("xhbCombo", tr("combo lights")),
    text = tr("Light an action you can use while moving before a spell with a cast time. Turn this off to see what comes next once you stop.") })
add({ key = "comboBook", tab = "combos", section = "Combo Lights", kind = "hidden", label = tr("Combos"), hidden = true, menuOnly = true,
    apply = crossbarChanged })
for _, name in ipairs(xiv.OwnBuffs.offered("elixir")) do
    add({ key = xiv.OwnBuffs.key("elixir", name), tab = "items", section = "Elixirs", kind = "toggle", menuOnly = true,
        label = xiv.OwnBuffs.ASPECTS[name].label, apply = xiv.OwnBuffs.apply,
        start = function() return xiv.OwnBuffs.usual("elixir", name) end,
        text = tr("Use the best elixir for this in your bags. The default follows your role in Gear Score.") })
end
for _, name in ipairs(xiv.OwnBuffs.offered("scroll")) do
    add({ key = xiv.OwnBuffs.key("scroll", name), tab = "items", section = "Scrolls", kind = "toggle", menuOnly = true,
        label = xiv.OwnBuffs.ASPECTS[name].label, apply = xiv.OwnBuffs.apply,
        start = function() return xiv.OwnBuffs.usual("scroll", name) end,
        text = tr("Use the best scroll for this in your bags. The button skips a scroll while an elixir or a class buff gives as much.") })
end
add({ key = xiv.OwnBuffs.key("flask"), tab = "items", section = "Flask, food and weapon", kind = "choice", label = tr("Flask"),
    menuOnly = true, apply = xiv.OwnBuffs.apply, values = function() return xiv.OwnBuffs.values("flask") end,
    text = tr("Choose which flask the Flask button uses.") })
add({ key = xiv.OwnBuffs.key("meal"), tab = "items", section = "Flask, food and weapon", kind = "choice", label = tr("Buff Food"),
    menuOnly = true, apply = xiv.OwnBuffs.apply, values = function() return xiv.OwnBuffs.values("meal") end,
    text = tr("Choose which food the Buff Food button uses. The button waits while you are Well Fed.") })
add({ key = xiv.OwnBuffs.key("main"), tab = "items", section = "Flask, food and weapon", kind = "choice", label = INVTYPE_WEAPONMAINHAND,
    menuOnly = true, apply = xiv.OwnBuffs.apply, values = xiv.OwnBuffs.coats,
    text = tr("Choose what the Weapon Coating button puts on your main hand weapon.") })
add({ key = xiv.OwnBuffs.key("off"), tab = "items", section = "Flask, food and weapon", kind = "choice", label = INVTYPE_WEAPONOFFHAND,
    menuOnly = true, apply = xiv.OwnBuffs.apply, values = xiv.OwnBuffs.coats,
    text = tr("Choose what the Weapon Coating button puts on your off hand weapon.") })
add({ key = xiv.OwnBuffs.WISHES, tab = "items", section = "Elixirs", kind = "hidden", label = tr("Items"), hidden = true, menuOnly = true,
    apply = xiv.OwnBuffs.apply })
add({ key = "xhbDispel", tab = "display", section = "Hotbar Highlights", kind = "toggle", label = tr("Smart dispels."),
    combat = true, apply = crossbarChanged,
    text = tr("XIV+: Light a dispel blue while you, your party or your target has something it removes, and grey it out otherwise. It goes to your target first, then your soft target, then you, then your party. Purge and Dispel Magic also light for a buff on an enemy target.") })
add({ key = "xhbFlashBlue", tab = "display", section = "Hotbar Highlights", kind = "toggle", label = tr("Flash blue highlights."),
    apply = viewChanged,
    text = tr("Flash a slot once when it lights blue.") })
add({ key = "xhbRefusedFlash", tab = "display", section = "Hotbar Highlights", kind = "toggle", label = tr("Red flash on refused presses."),
    text = tr("XIV+: Flash a slot red instead of white when the game refuses the press, such as when you are out of range.") })

local function crossbarText()
    xiv.CrossbarView.styleText()
end

local function fontChoices()
    return xiv.Appearance.fonts()
end

local XHB_TEXT = "Hotbar Text"
add({ key = "xhbRecastFont", tab = "display", section = XHB_TEXT, kind = "choice", label = tr("Recast time font"),
    values = fontChoices, picker = true, apply = crossbarText, sample = recastSample,
    text = tr("XIV+: Choose the font for the recast seconds. XIV uses Eurostile.") })
add({ key = "xhbRecastSize", tab = "display", section = XHB_TEXT, kind = "range", label = tr("Recast time size"),
    min = 50, max = 200, step = 5, format = percent, apply = crossbarText, sample = recastSample,
    text = tr("XIV+: Set the size of the recast seconds. 100% is XIV's size.") })
add({ key = "xhbCountFont", tab = "display", section = XHB_TEXT, kind = "choice", label = tr("Stack count font"),
    values = fontChoices, picker = true, apply = crossbarText,
    text = tr("XIV+: Choose the font for charges and item counts. XIV uses Eurostile for charges and AXIS for item counts.") })
add({ key = "xhbCountSize", tab = "display", section = XHB_TEXT, kind = "range", label = tr("Stack count size"),
    min = 50, max = 200, step = 5, format = percent, apply = crossbarText,
    text = tr("XIV+: Set the size of charges and item counts. 100% is XIV's size.") })
add({ key = "xhbLabelFont", tab = "display", section = XHB_TEXT, kind = "choice", label = tr("Label font"),
    values = fontChoices, picker = true, apply = crossbarText,
    text = tr("XIV+: Choose the font for the trigger labels, the set number and the set button's box. XIV uses Miedinger.") })
add({ key = "xhbLabelSize", tab = "display", section = XHB_TEXT, kind = "range", label = tr("Label size"),
    min = 50, max = 200, step = 5, format = percent, apply = crossbarText,
    text = tr("XIV+: Set the size of the labels. 100% is XIV's size.") })

placeRows(add, { tab = "hudHotbars", section = "Cross Hotbar", previewBar = true, apply = viewChanged, tip = LAYOUT_TIP },
    "xhb", tr("the cross hotbar"), 5, 5)
add({ key = "xhbScale", tab = "hudHotbars", section = "Cross Hotbar", kind = "range", label = tr("Element Size"), min = 60,
    max = 200, step = 5, format = percent, previewBar = true, apply = viewChanged,
    text = tr("Set the size of the cross hotbar.") .. LAYOUT_TIP })
add({ key = "xhbAlpha", tab = "hudHotbars", section = "Cross Hotbar", kind = "range", label = tr("Transparency"), min = 0,
    max = 100, step = 1, format = plain, previewBar = true, apply = viewChanged,
    text = tr("Set how transparent the whole cross hotbar is. At 100, it is invisible.") .. LAYOUT_TIP })
for _, half in ipairs({
    { key = "xhbWXL", section = "Left W Cross Hotbar", name = tr("the left half"), size = tr("Set the size of the left half."),
        alpha = tr("Set how transparent the left half is. At 100, it is invisible.") },
    { key = "xhbWXR", section = "Right W Cross Hotbar", name = tr("the right half"), size = tr("Set the size of the right half."),
        alpha = tr("Set how transparent the right half is. At 100, it is invisible.") },
}) do
    local key, section = half.key, half.section
    local note = tr(" Turn on Position WXHB separately from XHB to use this.")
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
    text = tr("Set the size of each button.") .. LAYOUT_TIP })
add({ key = "xhbButtonGap", tab = "hudHotbars", section = "Fine-Tuning", kind = "range", label = tr("Between buttons"), min = 0,
    max = 30, step = 1, format = pixels, previewBar = true, apply = viewChanged,
    text = tr("Set the gap between the buttons in each diamond.") .. LAYOUT_TIP })
add({ key = "xhbDiamondGap", tab = "hudHotbars", section = "Fine-Tuning", kind = "range", label = tr("Between diamonds"), min = 0,
    max = 200, step = 2, format = pixels, previewBar = true, apply = viewChanged,
    text = tr("Set the gap between the D-pad and face-button diamonds on each side.") .. LAYOUT_TIP })
add({ key = "xhbSideGap", tab = "hudHotbars", section = "Fine-Tuning", kind = "range", label = tr("Between sides"), min = 10,
    max = 400, step = 2, format = pixels, previewBar = true, apply = viewChanged,
    text = tr("Set the gap between the left and right sides.") .. LAYOUT_TIP })
add({ key = "xhbTopSpread", tab = "hudHotbars", section = "Fine-Tuning", kind = "range", label = tr("WXHB spread"), min = -200,
    max = 400, step = 2, format = pixels, previewBar = true, apply = viewChanged,
    text = tr("Set how far out the halves of the W cross hotbar sit from the sides below them.") .. LAYOUT_TIP })
add({ key = "xhbTopRise", tab = "hudHotbars", section = "Fine-Tuning", kind = "range", label = tr("WXHB height"), min = -60,
    max = 200, step = 1, format = pixels, previewBar = true, apply = viewChanged,
    text = tr("Set the gap between the W cross hotbar and the main row.") .. LAYOUT_TIP })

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
        return tr("Set Movement type to Auto to use this setting.")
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

local GAME_TIP = tr(" Changing this turns the preset to Custom.")

add({ key = "gamePreset", tab = "controls", section = "Preset", kind = "choice", label = tr("Controls, camera and targeting"),
    apply = gamePreset,
    text = tr("Set up movement, the camera and targeting at once. You can still change each setting afterwards."),
    values = {
        { value = "off", label = tr("Off"), text = tr("Leave movement, the camera and targeting as they are.") },
        { value = "legacy", label = tr("XIV Forever"), text = tr("Run where you point the stick. In combat, tanks backpedal, and healers and ranged face forward. The camera stays where you put it, and targeting stays on enemies in the fight.") },
        { value = "wow", label = tr("Game Default"), text = tr("Use the default gamepad movement, camera and targeting.") },
        { value = "custom", label = tr("Custom"), text = tr("Use your own choices below.") },
    } })
add({ key = "gameMovement", tab = "controls", section = "Movement Settings", kind = "choice", label = tr("Movement type"),
    apply = gameMovement, text = tr("Choose how the left stick moves you. This sets the three settings below.") .. GAME_TIP,
    values = {
        { value = "tank", label = tr("Tank"), text = tr("Run where you point the stick. In combat, face forward and backpedal when you pull back.") },
        { value = "legacy", label = tr("360° Movement"), text = tr("Run where you point the stick.") },
        { value = "facing", label = tr("360° Face Forward"), text = tr("Run where you point the stick. Touch the right stick to face where the camera points.") },
        { value = "auto", label = tr("Auto"), text = tr("Use 360° Movement out of combat. In combat, use Tank for tanks, 360° Face Forward for healers and ranged, and 360° Movement for melee.") },
        { value = "custom", label = tr("Custom"), text = tr("Set the strafe angles and turning yourself below.") },
    } })
add({ key = "gameMovementRole", needs = needsAuto, tab = "controls", section = "Movement Settings", kind = "toggle",
    label = tr("Use your group role in dungeons."), apply = gameRole,
    text = tr("Let Auto follow the role you joined with in dungeons and raids.") })
add({ key = "gameMoveAngle", tab = "controls", section = "Movement Settings", kind = "range", label = tr("Strafe angle"),
    min = 0, max = 180, step = 5, format = degrees, apply = gameMember("gameMoveAngle"),
    text = tr("Set the stick angle up to which you strafe. Past this angle, you turn to face the stick.") .. GAME_TIP })
add({ key = "gameMoveAngleCombat", tab = "controls", section = "Movement Settings", kind = "range", label = tr("Strafe angle in combat"),
    min = 0, max = 180, step = 5, format = degrees, apply = gameMember("gameMoveAngleCombat"),
    text = tr("Set the strafe angle for combat.") .. GAME_TIP })
add({ key = "gameTurnWithCamera", tab = "controls", section = "Movement Settings", kind = "choice", label = tr("Turn with the camera"),
    apply = gameMember("gameTurnWithCamera"), text = tr("Choose when turning the camera also turns your character.") .. GAME_TIP,
    values = {
        { value = 0, label = tr("When moving") },
        { value = 1, label = tr("When moving or fighting") },
        { value = 3, label = tr("Moving, fighting or casting"), text = tr("Turn while you move, fight or cast. Out of combat, casting does not turn you.") },
        { value = 2, label = tr("Always") },
    } })
add({ key = "gameFaceMount", tab = "controls", section = "Movement Settings", kind = "toggle",
    label = tr("Face where you go when mounted, swimming or flying."), apply = gameMember("gameFaceMount"),
    text = tr("Always run toward the stick on a mount, in water and in the air. This applies out of combat.") .. GAME_TIP })
add({ key = "gameRunThreshold", tab = "controls", section = "Movement Settings", kind = "range", label = tr("Run threshold"),
    min = 10, max = 90, step = 5, format = percent, apply = gameMember("gameRunThreshold"),
    text = tr("Set how far you tilt the stick before you run instead of walk.") .. GAME_TIP })

add({ key = "gameYawSpeed", tab = "controls", section = "3rd Person Camera", kind = "range", label = tr("Camera Speed (Stick)"),
    min = 50, max = 500, step = 10, format = hundredths, apply = gameMember("gameYawSpeed"),
    text = tr("Set how fast the right stick turns the camera left and right.") .. GAME_TIP })
add({ key = "gamePitchSpeed", tab = "controls", section = "3rd Person Camera", kind = "range", label = tr("Vertical camera speed"),
    min = 50, max = 500, step = 10, format = hundredths, apply = gameMember("gamePitchSpeed"),
    text = tr("Set how fast the right stick tilts the camera up and down.") .. GAME_TIP })
add({ key = "gameInvertY", tab = "controls", section = "3rd Person Camera", kind = "toggle", label = tr("Reverse Y-axis."),
    apply = gameMember("gameInvertY"), text = tr("Tilt the camera down when you push the right stick up.") .. GAME_TIP })
add({ key = "gameInvertX", tab = "controls", section = "3rd Person Camera", kind = "toggle", label = tr("Reverse X-axis."),
    apply = gameMember("gameInvertX"), text = tr("Turn the camera right when you push the right stick left.") .. GAME_TIP })
add({ key = "gameMaxZoom", tab = "controls", section = "3rd Person Camera", kind = "range", label = tr("Maximum zoom"),
    min = 100, max = 260, step = 10, format = hundredths, apply = gameMember("gameMaxZoom"),
    text = tr("Set how far out the camera can zoom.") .. GAME_TIP })
add({ key = "gamePivotOff", tab = "controls", section = "Camera Pivot", kind = "toggle", label = tr("Disable camera pivot."),
    apply = gameMember("gamePivotOff"),
    text = tr("Keep the camera where you put it instead of letting it swing behind you as you run.") .. GAME_TIP })
add({ key = "gamePivotDelay", tab = "controls", section = "Camera Pivot", kind = "range", label = tr("Pivot return delay"),
    min = 0, max = 200, step = 5, format = delay, apply = gameMember("gamePivotDelay"),
    text = tr("Set how long the camera waits after you move it before it swings back behind you.") .. GAME_TIP })
add({ key = "gamePivotSpeed", tab = "controls", section = "Camera Pivot", kind = "range", label = tr("Pivot speed"),
    min = 25, max = 300, step = 5, format = hundredths, apply = gameMember("gamePivotSpeed"),
    text = tr("Set how fast the camera swings behind you.") .. GAME_TIP })
add({ key = "gameCameraAdjust", tab = "controls", section = "Standard Type Camera Auto-adjustment", kind = "choice",
    label = tr("Auto-adjustment"), apply = gameMember("gameCameraAdjust"),
    text = tr("Choose when the camera turns to follow you while camera pivot is disabled.") .. GAME_TIP,
    values = {
        { value = "moving", label = tr("Only When Moving") },
        { value = "always", label = tr("Always") },
        { value = "never", label = tr("Never") },
    } })
add({ key = "gameCameraY", tab = "controls", section = "Standard Type Camera Auto-adjustment", kind = "toggle",
    label = tr("Enable Y-axis auto-adjustment."), apply = gameMember("gameCameraY"),
    text = tr("Level the camera's height as you move. This applies when Auto-adjustment is set to Only When Moving.") .. GAME_TIP })

do
    local function weaponChanged()
        xiv.Weapon.refresh()
    end
    add({ key = "weaponSheathe", tab = "controls", section = "Character Settings", kind = "toggle",
        label = tr("Auto-sheathe weapon when not in battle."), apply = weaponChanged,
        text = tr("Put your weapon away after you have been out of combat for a while. Casting and fishing delay this.") })
    add({ key = "weaponSheatheDelay", needs = offUnless("weaponSheathe", tr("Auto-sheathe")), tab = "controls",
        section = "Character Settings", kind = "range", label = tr("Auto-sheathe Delay"), min = 1, max = 30, step = 1,
        format = function(value) return tr("%1 s", value) end, apply = weaponChanged,
        text = tr("Set how long your weapon stays out after a fight, or after you draw it yourself.") })
    add({ key = "weaponDraw", tab = "controls", section = "Character Settings", kind = "toggle",
        label = tr("Draw weapon when a fight starts."), apply = weaponChanged,
        text = tr("Draw your weapon when you enter combat. Hunters draw their bow or gun.") })
end

add({ key = "gameFullAuto", tab = "targeting", section = "Auto-target Settings", kind = "toggle", label = tr("Enable full auto-target."),
    apply = gameMember("gameFullAuto"), text = tr("Target an enemy that attacks you while you have no target.") .. GAME_TIP })
add({ key = "gameAutoTarget", tab = "targeting", section = "Auto-target Settings", kind = "toggle",
    label = tr("Auto-target according to priority."), apply = gameMember("gameAutoTarget"),
    text = tr("Pick a target automatically when you use an action with no target.") .. GAME_TIP })
add({ key = "gameAutoPriority", tab = "targeting", section = "Auto-target Settings", kind = "choice", label = tr("Auto-target Priority"),
    apply = gameMember("gameAutoPriority"), text = tr("Choose which enemy auto-target picks.") .. GAME_TIP,
    values = {
        { value = 1, label = tr("Line of Sight"), text = tr("Pick the enemy in front of you.") },
        { value = 2, label = tr("Closest Range"), text = tr("Pick the nearest enemy around you.") },
    } })
add({ key = "gameTargetType", tab = "targeting", section = "Target Type: Target Closest Enemies", kind = "choice", label = tr("Target type"),
    apply = gameMember("gameTargetType"), text = tr("Choose the order in which next-enemy targeting steps through enemies.") .. GAME_TIP,
    values = {
        { value = 1, label = tr("Type 1: Ignore Depth"), text = tr("Step through the enemies on screen, at any distance.") },
        { value = 0, label = tr("Type 2: Cone"), text = tr("Step through the enemies in a cone in front of you, nearest first.") },
    } })
add({ key = "gameCombatLock", tab = "targeting", section = "Target Type: Target Closest Enemies", kind = "choice",
    label = tr("Stay on enemies in the fight"), apply = gameMember("gameCombatLock"),
    text = tr("Skip enemies that are not part of the fight while you are in combat.") .. GAME_TIP,
    values = {
        { value = 0, label = tr("Off") },
        { value = 1, label = tr("Enemies in combat") },
        { value = 2, label = tr("Enemies fighting you") },
    } })
add({ key = "targetSmart", tab = "targeting", section = "Target Type: Target Closest Enemies", kind = "toggle",
    label = tr("Target what you point at first."), combat = true, apply = smartChanged,
    text = tr("Target the enemy under the cursor, or your soft target, first when you cycle with no enemy targeted. With an enemy targeted, cycling moves on to the next one.") })
add({ key = "xhbTargetCycle", needs = needsCrossbar, tab = "targeting", section = "Target Type: Target Closest Enemies",
    kind = "toggle", label = tr("Cycle enemies with L2/R2 + R1."), combat = true, apply = crossbarChanged,
    text = tr("Target the next enemy with R1 and the previous one with L1 while you hold a cross hotbar trigger.") })
add({ key = "gameSoftEnemy", tab = "targeting", section = "Soft Targeting", kind = "choice", label = tr("Enemy soft target"),
    apply = gameMember("gameSoftEnemy"), text = tr("Choose when the game picks out the enemy you face. The soft target ring marks it.") .. GAME_TIP,
    values = {
        { value = 0, label = tr("Off") },
        { value = 1, label = tr("With a gamepad") },
        { value = 2, label = tr("With keyboard and mouse") },
        { value = 3, label = tr("Always") },
    } })
add({ key = "gameSoftFriend", tab = "targeting", section = "Soft Targeting", kind = "choice", label = tr("Friendly soft target"),
    apply = gameMember("gameSoftFriend"), text = tr("Choose when the game picks out the friend you face.") .. GAME_TIP,
    values = {
        { value = 0, label = tr("Off") },
        { value = 1, label = tr("With a gamepad") },
        { value = 2, label = tr("With keyboard and mouse") },
        { value = 3, label = tr("Always") },
        { value = 4, label = tr("Out of fights"), text = tr("XIV+: Pick out the friend you face only while you are out of combat with a gamepad. In combat, your spells stay on your real target.") },
    } })
add({ key = "gameSoftForce", tab = "targeting", section = "Soft Targeting", kind = "choice", label = tr("Make it your target"),
    apply = gameMember("gameSoftForce"), text = tr("Choose whether your soft target becomes your actual target.") .. GAME_TIP,
    values = {
        { value = 0, label = tr("Off") },
        { value = 1, label = tr("Enemies") },
        { value = 2, label = tr("Friends") },
    } })
add({ key = "xhbAutoAttack", needs = needsCrossbar, tab = "targeting", section = "Actions", kind = "toggle",
    label = tr("Auto-attack with harmful actions."), combat = true, apply = crossbarChanged,
    text = tr("Start your auto-attack when you use a harmful action from the cross hotbar. Crowd control and actions from stealth do not start it.") })
add({ key = "xhbAttackHold", needs = needsCrossbar, tab = "targeting", section = "Actions", kind = "toggle",
    label = tr("Attack never turns off."), combat = true, apply = crossbarChanged,
    text = tr("Keep auto-attacking when you press Attack or Shoot again on the cross hotbar, or Interact on your target.") })
add({ key = "interactNew", tab = "targeting", section = "Actions", kind = "choice", label = tr("Interact on a new enemy"),
    combat = true, apply = function() xiv.Keybinds.selectKeys() end,
    text = tr("Choose what Interact does to the enemy in front of you while you have no living enemy targeted."),
    values = {
        { value = "attack", label = tr("Target and attack"), text = tr("Target the enemy and start your auto-attack at once, as the game does.") },
        { value = "ranged", label = tr("Target only, when you'd shoot"), text = tr("Only target the enemy on the first press while you have a bow, gun, crossbow, thrown weapon or wand equipped. Press Interact again to attack.") },
        { value = "target", label = tr("Target only"), text = tr("Only target the enemy on the first press, whatever weapon you use. Press Interact again to attack.") },
    } })
add({ key = "gameKeepAttack", tab = "targeting", section = "Actions", kind = "toggle",
    label = tr("Keep auto-attacking when you change targets."), apply = gameMember("gameKeepAttack"),
    text = tr("Continue your auto-attack on the new target when you change targets.") .. GAME_TIP })
add({ key = "gameSelfCast", tab = "targeting", section = "Actions", kind = "toggle",
    label = tr("Use helpful actions on yourself with no friend targeted."), apply = gameMember("gameSelfCast"),
    text = tr("Cast helpful actions on yourself when you target an enemy or nothing.") .. GAME_TIP })
add({ key = "gameGroundCursor", tab = "targeting", section = "Actions", kind = "choice", label = tr("Ground target aiming"),
    apply = gameMember("gameGroundCursor"), text = tr("Choose how you aim spells cast on the ground.") .. GAME_TIP,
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
    text = tr("Select party members and enemies with the D-pad while you hold no trigger. When this is off, the D-pad keeps its usual functions.") })
add({ key = "navDpad", needs = needsNav, tab = "targeting", section = "D-pad Targeting", kind = "choice", label = tr("D-pad mode"),
    apply = navChanged, text = tr("Choose what the D-pad does while you hold no trigger."),
    values = {
        { value = "target", label = tr("Targeting"), text = tr("Cycle through your party with up and down, and through enemies with left and right.") },
        { value = "healer", label = tr("Healer"), text = tr("Move to the next party or raid frame in the direction you press. Flick the right stick to cycle through enemies.") },
        { value = "spec", label = tr("Per spec"), text = tr("Use Healer when most of your talent points are in healing, and Targeting otherwise.") },
    } })
add({ key = "navPets", tab = "targeting", section = "D-pad Targeting", kind = "toggle", label = tr("Include pets."),
    needs = function()
        local off = needsNav()
        if off then
            return off
        end
        if xiv.PartyList.skipsPets() then
            return tr("Turn off Skip pets when selecting to use this setting.")
        end
        return nil
    end,
    apply = navChanged,
    text = tr("Include pets after party members as you cycle, and let the Healer D-pad stop on them. Pets in the party list always count.") })
add({ key = "navRaid", needs = needsNav, tab = "targeting", section = "D-pad Targeting", kind = "toggle",
    label = tr("Cycle through the raid with L1 and left or right."), apply = navChanged,
    text = tr("Hold L1 and press left or right in a raid to cycle through the other groups.") })
do
    local filters = {
        { value = "all", label = tr("All"), text = tr("Cycle through the enemies, then the friends, nearest first.") },
        { value = "friends", label = tr("Friends"), text = tr("Cycle through friendly players and NPCs.") },
        { value = "enemies", label = tr("Enemies"), text = tr("Cycle through enemies only.") },
        { value = "party", label = tr("Party"), text = tr("Cycle through your party members.") },
        { value = "players", label = tr("Players"), text = tr("Cycle through friendly players.") },
        { value = "keep", label = tr("No change"), text = tr("Keep the filter you last used.") },
    }
    add({ key = "filterSheathed", needs = needsNav, tab = "targeting", section = "Target Filter Settings", kind = "choice",
        label = tr("While weapon is sheathed"), values = filters, apply = navChanged,
        text = tr("Choose what the D-pad cycles through when you sheathe your weapon. A Target Filter button changes this until you next draw or sheathe.") })
    add({ key = "filterDrawn", needs = needsNav, tab = "targeting", section = "Target Filter Settings", kind = "choice",
        label = tr("While weapon is drawn"), values = filters, apply = navChanged,
        text = tr("Choose what the D-pad cycles through when you draw your weapon or combat starts. Combat always counts as drawn.") })
end
add({ key = "navTargetSelect", needs = needsNav, tab = "targeting", section = "Target Circle Settings", kind = "toggle",
    label = tr("Switch target circle to target select."), apply = navChanged,
    text = tr("Change your target with the D-pad. When this is off, the D-pad marks a party member with a target circle. Your next helpful action goes to them, and your enemy stays targeted.") })
add({ key = "navKeep", needs = needsNav, tab = "targeting", section = "Target Circle Settings", kind = "toggle",
    label = tr("Keep the target circle after an action."), apply = navChanged,
    text = tr("Keep the target circle after each helpful action until you select someone else or press Cancel.") })

local function dutyChanged()
    xiv.DutyList.changed()
end

local needsDutyList = offWhileDefault("dutyList", tr("Duty List"))

add({ key = "mainMenu", tab = "gamepad", section = "Main Menu", kind = "choice", label = tr("Main menu"),
    apply = menuKeyChanged,
    text = tr("Choose what Open Main Menu opens. Start opens it until you change the button under Keybind."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Open the XIV Forever main menu. In combat, the default menu opens instead.") },
        { value = "game", label = tr("Default"), text = tr("Open the default menu. The Esc menu and /xiv open the XIV Forever menu.") },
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
        text = tr("Set every row on these tabs at once. Each preset remembers the rows you change while it is chosen."),
        values = {
            { value = "xivforever", label = tr("XIV Forever"), text = tr("Use L2 and R2 for the cross hotbar, R1 for sets and enemy targeting, and L1 + R1 for shortcuts. The face buttons, L1 and the D-pad keep their default functions.") },
            { value = "xiv", label = tr("XIV"), text = tr("Place every button where XIV has it. A selects a target and then acts on it, B cancels, X opens the map and Y jumps. L1 starts auto-run while you move and holds the shortcuts, such as L1 + R1 to draw your weapon or dismount. L3 also draws your weapon, and R3 changes the camera.") },
            { value = "wow", label = tr("WoW"), text = tr("Use WoW's controller layout beside the cross hotbar on L2 and R2. L1 targets friends, R1 targets enemies, and L1 + R1 holds WoW's shortcuts. L3 starts auto-run, R3 pings, Back puts the cursor on the Duty List and Start opens the radial menu.") },
        } })

    add({ id = "controlsReset", tab = "bind_movement", kind = "action", label = tr("Reset to Preset"), button = tr("Reset"),
        ask = tr("Put every row on these tabs back to the chosen preset? Your changes to the other presets stay."),
        run = function()
            xiv.Controls.reset()
            controlsChanged()
        end,
        text = tr("Put every row on these tabs back to the chosen preset. Your changes to the other presets stay.") })

    local KEYBIND_TIP = tr(" To set it, press A, then press and let go of a button. You can hold L1, R1, L2, R2, Back or Start with it. A key also works.")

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
        return tr("Set Control guide to XIV Forever to use this setting.")
    end
    return nil
end

local GUIDE_TIP = tr(" The guide appears for a few seconds when you change this.")

add({ key = "guide", tab = "gamepad", section = "Control Guide", kind = "choice", label = tr("Control guide"),
    apply = guideChanged,
    text = tr("XIV+: Show what your buttons do at the top left, in place of WoW's controller legend. The guide changes while you hold L1 or R1. It hides while you hold L2 or R2, in menus, and while you use a keyboard and mouse."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Show the XIV Forever control guide.") },
        { value = "game", label = tr("Default"), text = tr("Show WoW's controller legend, if you have it on in the game's settings.") },
        { value = "none", label = tr("Hidden"), text = tr("Show no guide.") },
    } })
add({ key = "guideBacking", needs = needsGuide, tab = "gamepad", section = "Control Guide", kind = "choice",
    label = tr("Background"), apply = guideShow,
    text = tr("Choose the background behind the guide's text.") .. GUIDE_TIP,
    values = {
        { value = "bare", label = tr("None"), text = tr("Use cream text with a glow and no background.") },
        { value = "blue", label = tr("Blue"), text = tr("Use white text on a soft blue glow.") },
        { value = "pills", label = tr("Pills"), text = tr("Use a blue pill behind each label, as in the cross hotbar's help.") },
        { value = "duty", label = tr("Duty List"), text = tr("Use the Duty List's pale blue text on a fainter blue glow.") },
    } })

local function hintsChanged()
    xiv.MenuView.setStyle(xiv.Pad.style())
    xiv.Keybinds.hints()
    viewChanged()
    xiv.ControlGuide.changed()
end

add({ key = "buttonHints", tab = "gamepad", section = "Button Hints", kind = "choice", label = tr("Button icons"),
    apply = hintsChanged,
    text = tr("Choose how XIV Forever draws button icons on the cross hotbar, in the control guide and menus, and over objects you can use."),
    values = {
        { value = "auto", label = tr("Auto"), text = tr("Match your controller. Xbox-style pads show letters, and PlayStation pads show shapes.") },
        { value = "native", label = tr("Auto (Native)"), text = tr("Match your controller, but let the game draw its own icon over objects you can use. That icon shows the game's interact button, even when Select Target is on another button.") },
        { value = "letters", label = tr("Letters"), text = tr("Show A, B, X and Y on every controller.") },
        { value = "shapes", label = tr("Shapes"), text = tr("Show cross, circle, square and triangle on every controller.") },
    } })

local function needsMenuGuard()
    if not xiv.Addons.menuGuard() then
        return tr("Install the XIV Forever Menus addon to use this setting.")
    end
    return nil
end

add({ key = "sellGreys", tab = "other", section = "Merchants", kind = "toggle", label = tr("Sell grey items to merchants."),
    text = tr("XIV+: Sell the grey items in your bags when you talk to a merchant. The chat shows what they brought. Bags set to ignore Sell Junk keep their items, and so does anything Polestar marks for a quest.") })
add({ key = "autoRepair", tab = "other", section = "Merchants", kind = "toggle", label = tr("Repair gear at merchants."),
    text = tr("XIV+: Repair all your gear with your own money when you talk to a merchant who repairs. The chat shows the cost.") })
add({ key = "eventLog", tab = "other", section = "Troubleshooting", kind = "toggle", label = tr("Keep an event log."),
    text = tr("Record button presses and other events to help track down problems. Type /xiv mark when something goes wrong.") })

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
    text = tr("Choose the font for names, labels and other words on the HUD. Zone titles and banners keep their own lettering. The list includes fonts that other addons share through LibSharedMedia.") })
add({ key = "numberFont", tab = "appearance", section = "Appearance", kind = "choice", label = tr("Number font"),
    apply = appearanceChanged, values = function() return xiv.Appearance.fonts() end,
    text = tr("Choose the font for levels, HP and MP, percentages, timers, stack counts, damage numbers and EXP.") })
add({ key = "textScale", tab = "appearance", section = "Appearance", kind = "range", label = tr("Text size"),
    min = 70, max = 160, step = 5, format = percent, apply = appearanceChanged,
    text = tr("Set the size of the text on the same elements. Zone titles and banners keep their size, and status timers and stack counts have their own sizes under Status icons.") })
add({ key = "textEdge", tab = "appearance", section = "Appearance", kind = "choice", label = tr("Text outline"),
    apply = appearanceChanged, text = tr("Choose the edge around XIV Forever's text."),
    values = {
        { value = "xiv", label = tr("XIV"), text = tr("Use each element's own soft colored glow, as in XIV.") },
        { value = "outline", label = tr("Thin"), text = tr("Use a thin black outline.") },
        { value = "thick", label = tr("Thick"), text = tr("Use a thick black outline.") },
        { value = "none", label = tr("None"), text = tr("Use no outline or glow.") },
    } })
add({ key = "colorSoftness", tab = "appearance", section = "Appearance", kind = "range", label = tr("Color softness"),
    min = 0, max = 80, step = 5, format = percent, apply = appearanceChanged,
    text = tr("Set how far to mix XIV+ colors toward grey. 0% is full color. This applies to the XIV+ edges on your status effects.") })
add({ key = "colorBrightness", tab = "appearance", section = "Appearance", kind = "range", label = tr("Color brightness"),
    min = 40, max = 100, step = 5, format = percent, apply = appearanceChanged,
    text = tr("Set the brightness of XIV+ colors. 100% is full brightness.") })
add({ key = "money", tab = "appearance", section = "Appearance", kind = "choice", label = tr("Money"),
    text = tr("Choose how amounts of money read in windows, item tooltips, loot pop-ups and merchant lines in chat."),
    values = {
        { value = "coins", label = tr("Gold, silver, copper"), text = tr("Show gold, silver and copper: 1g 23s 45c.") },
        { value = "gil", label = tr("Gil"), text = tr("Show gil, one for each copper: 12,345 gil.") },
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
    "focusScale", "partyScale", "dutyScale", "progressScale", "talkScale", "yellScale", "guideScale", "bannerSize",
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
    text = tr("Set the size that Default gives each element on HUD Layout. Sizes you have changed stay until you choose Apply All. Nameplates, damage numbers and text keep their own sizes.") })
add({ id = "uiSizeAll", tab = "appearance", section = "Default UI Size", kind = "action",
    label = tr("Apply Change to All UI Components"), button = tr("Apply All"),
    ask = tr("Set every element to the Default Size? This replaces the sizes you have changed and moves each element to keep its gaps."),
    settles = { "uiSize" },
    run = function()
        for _, key in ipairs(schema.SIZES) do
            local entry = schema.byKey[key]
            schema.resize(key, schema.clamp(entry, schema.default(entry)))
        end
    end,
    text = tr("Set every element on HUD Layout to the Default Size, including the ones you have resized. Each element moves to keep its gaps. The rested moon on the EXP bar keeps the bar's size.") })

local function classIconsChanged()
    xiv.PartyList.changed()
    xiv.PartyList.preview()
    xiv.Nameplates.changed()
end

local function needsModels()
    if xiv.setting("partyPortrait") ~= "model" then
        return tr("Set Party list to 3D portrait to use this setting.")
    end
    return nil
end

local function needsCustomIcons()
    if xiv.setting("classIcons") ~= "custom" then
        return tr("Set Class icons to Custom to use this setting.")
    end
    return nil
end

add({ key = "classIcons", tab = "appearance", section = "Class icons", kind = "choice", label = tr("Class icons"),
    apply = classIconsChanged,
    text = tr("Choose the icons left of names on the party list and on players' nameplates. Use Party list and Nameplates below to show portraits instead."),
    values = {
        { value = "xiv", label = tr("XIV"), text = tr("Use the XIV job closest to each class: Warrior, Paladin, Archer, Rogue, White Mage, Sage, Black Mage, Summoner and Conjurer.") },
        { value = "wow", label = tr("WoW"), text = tr("Use WoW's class icons.") },
        { value = "framed", label = tr("WoW framed"), text = tr("Use WoW's class icons inside XIV's bronze frame.") },
        { value = "custom", label = tr("Custom"), text = tr("Choose an icon for each class below. The list holds every XIV job and every WoW class, with or without a frame.") },
    } })
add({ key = "partyPortrait", tab = "appearance", section = "Class icons", kind = "choice", label = tr("Party list"),
    apply = classIconsChanged,
    text = tr("Choose what the party list shows left of each member's name. Members who are far away or offline show their class icon."),
    values = {
        { value = "icon", label = tr("Class icon"), text = tr("Show their class icon, as Class icons sets it.") },
        { value = "portrait", label = tr("Portrait"), text = tr("Show their portrait inside XIV's bronze frame.") },
        { value = "model", label = tr("3D portrait"), text = tr("Show their moving 3D head inside XIV's bronze frame.") },
    } })
add({ key = "platePortrait", tab = "appearance", section = "Class icons", kind = "choice", label = tr("Nameplates"),
    apply = classIconsChanged,
    text = tr("Choose what players' nameplates show left of the name. Players too far away to see show their class icon."),
    values = {
        { value = "icon", label = tr("Class icon"), text = tr("Show their class icon, as Class icons sets it.") },
        { value = "portrait", label = tr("Portrait"), text = tr("Show their portrait inside XIV's bronze frame.") },
    } })
add({ key = "portraitBack", tab = "appearance", section = "Class icons", kind = "choice", label = tr("3D portrait background"),
    needs = needsModels, apply = classIconsChanged,
    text = tr("Choose the background behind each head on the party list. Flat portraits keep their own black background."),
    values = {
        { value = "role", label = tr("Role"), text = tr("Use blue for tanks, green for healers and red for everyone else. The group finder role decides the color. Elsewhere, talents decide yours and class decides theirs.") },
        { value = "class", label = tr("Class"), text = tr("Use each member's class color.") },
        { value = "black", label = tr("Black"), text = tr("Use plain black.") },
    } })
for _, class in ipairs(xiv.JobIcons.CLASSES) do
    if class.playable then
        add({ key = class.key, tab = "appearance", section = "Class icons", kind = "choice", label = class.label,
            needs = needsCustomIcons, apply = classIconsChanged, swatches = true, picker = true,
            values = xiv.JobIcons.CHOICES, text = tr("Choose the icon for every %1.", class.label) })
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

local TARGET_TIP = tr(" A sample bar appears for a few seconds while you have no target.")
local FOCUS_TIP = tr(" A sample bar appears for a few seconds while you have no focus.")

add({ key = "targetBar", tab = "target", section = "Target bar", kind = "choice", label = tr("Target bar"),
    apply = targetShow,
    text = tr("Choose the bar that shows your target's HP, casts and status effects at the top of the screen."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Show the XIV Forever target and focus bars.") },
        { value = "game", label = tr("Default"), text = tr("Leave your target frames as they are.") },
    } })
local needsTarget = offWhileDefault("targetBar", tr("Target bar"))

local function needsTargetStatuses()
    local off = needsTarget()
    if off then
        return off
    end
    if xiv.setting("targetStatuses") == "none" then
        return tr("Change Status effects from None to use this setting.")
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
    text = tr("Choose the colors of the bar, its name and the target's target."),
    values = {
        { value = "xiv", label = tr("XIV"), text = tr("Color units by how they stand with you, as in XIV. Enemies are yellow and turn pink once they fight, players are blue, and NPCs are green.") },
        { value = "plus", label = tr("XIV+"), text = tr("Color players by class. Everything else keeps the XIV colors. Color softness and Color brightness under Appearance soften the class colors.") },
    } })
target({ key = "targetPercent", kind = "toggle", label = tr("Display target's remaining HP percentage."),
    text = tr("Show an enemy's HP percentage in place of its level in combat.") })
target({ key = "targetMark", kind = "toggle", label = tr("Display the target's raid marker."),
    text = tr("Show the target's raid marker, such as the skull or cross, left of the bar.") })
target({ key = "targetCast", kind = "toggle", label = tr("Display the target's casts."),
    text = tr("Show a cast bar with the spell's name above the right end of the bar. A pulsing ring marks casts you can interrupt.") })
target({ key = "targetTot", kind = "toggle", label = tr("Display the target's target."),
    text = tr("Show your target's target after two arrows at the right end of the bar.") })
target({ key = "targetDots", kind = "toggle", label = tr("Display damage left on your DoTs."),
    text = tr("XIV+: Darken the part of the target's and focus's HP bar that your damage over time will still take. This is an estimate from your casts, and the damage meter refines it after each fight.") })
target({ key = "targetStatuses", kind = "choice", label = tr("Status effects"), apply = function()
        xiv.TargetBar.changed()
    end,
    text = tr("Choose which of the target's statuses appear under the bar."),
    values = {
        { value = "all", label = tr("All"), text = tr("Show buffs, then debuffs, as in XIV.") },
        { value = "debuffs", label = tr("Debuffs only"), text = tr("Show only the target's debuffs.") },
        { value = "none", label = tr("None"), text = tr("Show no statuses under the bar.") },
    } })
target({ key = "targetMine", needs = needsTargetStatuses, kind = "toggle",
    label = tr("Display only detrimental effects you inflict on target."),
    text = tr("Show only the debuffs that you and your pet applied. Buffs still appear.") })
target({ key = "targetStatusSize", needs = needsTargetStatuses, kind = "range", label = tr("Status size"), min = 50,
    max = 200, step = 5, format = percent,
    text = tr("Set the size of the statuses relative to the bar. Element Size under HUD Layout scales both.") })
target({ key = "targetLength", kind = "range", label = tr("Bar length"), min = 50, max = 200, step = 5, format = percent,
    text = tr("Set the length of the HP bar. The cast bar and the target's target stay at its right end, and statuses wrap at its length.") })
target({ key = "targetThickness", kind = "range", label = tr("Bar thickness"), min = 4, max = 16, step = 1,
    format = pixels, text = tr("Set the thickness of the HP bar. XIV uses 7.") })
placeRows(add, { tab = "hudTarget", section = "Target bar", apply = targetShow, tip = TARGET_TIP }, "target",
    tr("the target bar"), 5, 2)
add({ key = "targetScale", tab = "hudTarget", section = "Target bar", kind = "range", label = tr("Element Size"), min = 50,
    max = 200, step = 5, format = percent, apply = targetShow,
    text = tr("Set the size of the bar.") .. TARGET_TIP })
add({ key = "targetAlpha", tab = "hudTarget", section = "Target bar", kind = "range", label = tr("Transparency"), min = 0,
    max = 100, step = 1, format = plain, apply = targetShow,
    text = tr("Set how transparent the bar is. At 100, it is invisible.") .. TARGET_TIP })
add({ key = "focusBar", needs = needsTarget, tab = "target", section = "Focus target bar", kind = "toggle",
    label = tr("Focus target bar"), apply = targetChanged,
    text = tr("Show a smaller bar for your focus target.") })

local function needsFocus()
    local off = needsTarget()
    if off then
        return off
    end
    if not xiv.setting("focusBar") then
        return tr("Turn on Focus target bar to use this setting.")
    end
    return nil
end

add({ key = "focusHead", needs = needsFocus, tab = "target", section = "Focus target bar", kind = "toggle",
    label = tr("Display the FOCUS TARGET label."), apply = targetChanged,
    text = tr("Show the small FOCUS TARGET label above the focus bar.") })
add({ key = "focusCast", needs = needsFocus, tab = "target", section = "Focus target bar", kind = "toggle",
    label = tr("Display the focus target's casts."), apply = targetChanged,
    text = tr("Show a cast bar with the spell's name above the focus bar. A pulsing ring marks casts you can interrupt.") })
add({ key = "focusTot", needs = needsFocus, tab = "target", section = "Focus target bar", kind = "toggle",
    label = tr("Display the focus target's target."), apply = targetChanged,
    text = tr("XIV+: Show your focus target's target after two arrows.") })
add({ key = "focusTotSpot", tab = "target", section = "Focus target bar", kind = "choice",
    label = tr("Focus target's target position"), apply = targetChanged,
    needs = function()
        local off = needsFocus()
        if off then
            return off
        end
        if not xiv.setting("focusTot") then
            return tr("Turn on Display the focus target's target to use this setting.")
        end
        return nil
    end,
    text = tr("Choose where the focus target's target appears."),
    values = {
        { value = "below", label = tr("Below"), text = tr("Place it under the focus bar, in line with the bar's right end.") },
        { value = "indent", label = tr("Below, indented"), text = tr("Place it under the focus bar, a step down and to the right.") },
        { value = "right", label = tr("Right"), text = tr("Place it after the focus bar's right end, as on the target bar. If it meets the minimap, move the focus bar left under HUD Layout.") },
    } })
add({ key = "focusLength", needs = needsFocus, tab = "target", section = "Focus target bar", kind = "range",
    label = tr("Bar length"), min = 50, max = 200, step = 5, format = percent, apply = targetChanged,
    text = tr("Set the length of the focus bar's HP bar.") })
placeRows(add, { tab = "hudTarget", section = "Focus target bar", apply = focusShow, tip = FOCUS_TIP }, "focus",
    tr("the focus bar"), 5, 2)
add({ key = "focusScale", tab = "hudTarget", section = "Focus target bar", kind = "range", label = tr("Element Size"), min = 50,
    max = 200, step = 5, format = percent, apply = focusShow,
    text = tr("Set the size of the bar.") .. FOCUS_TIP })
add({ key = "focusAlpha", tab = "hudTarget", section = "Focus target bar", kind = "range", label = tr("Transparency"), min = 0,
    max = 100, step = 1, format = plain, apply = focusShow,
    text = tr("Set how transparent the bar is. At 100, it is invisible.") .. FOCUS_TIP })

add({ key = "arrow", tab = "markers", section = "Target arrow", kind = "toggle", label = tr("Target arrow"),
    text = tr("Show an arrow over your target. Turn on nameplates for that kind of unit to see it."),
    apply = arrowChanged })
add({ key = "arrowSize", tab = "markers", section = "Target arrow", kind = "range", label = tr("Size"), min = 32,
    max = 160, step = 4, format = pixels, text = tr("Set the size of the arrow."), apply = arrowChanged })
add({ key = "arrowHeight", tab = "markers", section = "Target arrow", kind = "range", label = tr("Height"),
    min = -60, max = 80, step = 2, format = pixels, text = tr("Set how far above the nameplate the arrow's tip sits. On XIV Forever's nameplates, 4 px rests it on the name."),
    apply = arrowChanged })
add({ key = "arrowSlide", tab = "markers", section = "Target arrow", kind = "toggle", label = tr("Slide in"),
    text = tr("Drop the arrow in and fade it up when you select a new target."), apply = arrowChanged })
add({ key = "arrowColor", tab = "markers", section = "Target arrow", kind = "choice", label = tr("Glow color"),
    values = arrowColors, apply = arrowChanged,
    text = tr("Choose the glow color around the markers. Friendly NPCs glow green, players glow blue and the dead glow gray.") })
add({ key = "arrowAuto", tab = "markers", section = "Target arrow", kind = "toggle", label = tr("Auto-attack marker"),
    text = tr("Show a ring of two arrows above the target arrow while you auto-attack."),
    apply = arrowChanged })
add({ key = "focusArrow", tab = "markers", section = "Focus", kind = "toggle", label = tr("Focus marker"),
    text = tr("Show a marker over your focus target. It hides while your focus is also your target."),
    apply = arrowChanged })
add({ key = "softRing", tab = "markers", section = "Soft target", kind = "toggle", label = tr("Soft target ring"),
    text = tr("Show a thin turning ring around your soft target. The ring grows as the target gets closer."),
    apply = arrowChanged })
add({ key = "ringNav", tab = "markers", section = "Soft target", kind = "toggle", label = tr("Ring on D-pad party picks"),
    text = tr("Show the ring around the party member you select with the D-pad while their nameplate shows. It cannot appear in dungeons and raids, because the game keeps party nameplates from addons there."),
    apply = arrowChanged })
add({ key = "ringDrop", tab = "markers", section = "Soft target", kind = "range", label = tr("Ring offset"),
    min = -40, max = 200, step = 2, format = pixels, apply = arrowChanged,
    text = tr("Set how far below the nameplate the ring sits for a unit about 20 yards from the camera. The ring sits lower on nearer units and higher on farther ones.") })
add({ key = "ringScale", tab = "markers", section = "Soft target", kind = "range", label = tr("Ring size"),
    min = 50, max = 200, step = 5, format = percent, apply = arrowChanged,
    text = tr("Set the size of the ring for a unit about 20 yards from the camera. The ring grows on nearer units and shrinks on farther ones.") })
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
        return tr("Change Status effects from None to use this setting.")
    end
    return nil
end

local function needsPartyDebuffs()
    local off = needsPartyStatuses()
    if off then
        return off
    end
    if xiv.setting("partyStatuses") == "buffs" then
        return tr("Set Status effects to All or Debuffs only to use this setting.")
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
    text = tr("Choose the list that shows your party's HP, MP, casts and status effects."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Show the XIV Forever party list.") },
        { value = "game", label = tr("Default"), text = tr("Leave your party frames as they are.") },
    } })
party({ key = "partyHideSolo", kind = "toggle", label = tr("Hide the list while you're solo."),
    text = tr("Show the list only while you are in a group. When this is off, your own row stays on screen while you are solo.") })
party({ key = "partyPets", kind = "choice", label = tr("Pets"),
    text = tr("Choose which pets join the list under your party. Click a pet, or move to it with the D-pad, to target it."),
    values = {
        { value = "none", label = tr("None"), text = tr("Show no pets in the list. Your pet keeps the default pet frame.") },
        { value = "mine", label = tr("Your pet"), text = tr("XIV+: Show your pet under your party in place of the default pet frame. Its row stays while you are solo, even if the list hides.") },
        { value = "all", label = tr("All pets"), text = tr("XIV+: Show every party member's pet under your party, yours first.") },
    } })
party({ key = "partyPetIcon", kind = "choice", label = tr("Pet icons"),
    needs = function()
        local off = needsPartyList()
        if off then
            return off
        end
        if xiv.setting("partyPets") == "none" then
            return tr("Change Pets from None to use this setting.")
        end
        if not xiv.setting("partyJob") then
            return tr("Turn on Display class icons to use this setting.")
        end
        return nil
    end,
    text = tr("Choose the icon beside each pet."),
    values = {
        { value = "portrait", label = tr("Portrait"), text = tr("XIV+: Show the pet's portrait in the class icon frame.") },
        { value = "chocobo", label = tr("Chocobo"), text = tr("Show XIV's chocobo icon for every pet.") },
    } })
party({ key = "partyPetPower", kind = "toggle", label = tr("Display pets' MP."),
    needs = function()
        local off = needsPartyList()
        if off then
            return off
        end
        if xiv.setting("partyPets") == "none" then
            return tr("Change Pets from None to use this setting.")
        end
        if xiv.setting("partyPower") == "none" then
            return tr("Change MP from None to use this setting.")
        end
        return nil
    end,
    text = tr("XIV+: Show an MP bar beside each pet's HP bar for its mana or focus. The MP setting decides which pets get one.") })
party({ key = "partyPetCasts", kind = "toggle", label = tr("Display pets' casts."),
    needs = function()
        local off = needsPartyList()
        if off then
            return off
        end
        if xiv.setting("partyPets") == "none" then
            return tr("Change Pets from None to use this setting.")
        end
        return nil
    end,
    text = tr("Show a cast bar with the spell's name in place of a pet's name while it casts.") })
party({ key = "partyPetSkip", kind = "toggle", label = tr("Skip pets when selecting."),
    needs = function()
        local off = needsPartyList()
        if off then
            return off
        end
        if xiv.setting("partyPets") == "none" then
            return tr("Change Pets from None to use this setting.")
        end
        return nil
    end,
    text = tr("Prevent clicks and the D-pad from targeting pets, as in XIV. Right-click still opens a pet's menu.") })
party({ key = "partyColors", kind = "choice", label = tr("Colors"),
    text = tr("Choose the colors of each member's HP bar and text."),
    values = {
        { value = "xiv", label = tr("XIV"), text = tr("Use pale blue for everyone, as in XIV.") },
        { value = "plus", label = tr("XIV+"), text = tr("Use each member's class color. Color softness and Color brightness under Appearance soften it.") },
    } })
party({ key = "partyJob", kind = "toggle", label = tr("Display class icons."),
    text = tr("Show each member's class icon left of their name. Choose the icons with Class icons under UI Settings > General.") })
party({ key = "partyHealth", kind = "choice", label = tr("HP"),
    text = tr("Choose how HP reads at the end of each member's HP bar."),
    values = {
        { value = "value", label = tr("Value"), text = tr("Show HP as a number, as in XIV.") },
        { value = "percent", label = tr("Percent"), text = tr("Show HP as a percentage of the maximum.") },
    } })
party({ key = "partyPower", kind = "choice", label = tr("MP"),
    text = tr("Choose which members have an MP bar beside their HP bar."),
    values = {
        { value = "all", label = tr("All"), text = tr("Show a bar for everyone, as in XIV. Rage and energy use the same bar.") },
        { value = "mana", label = tr("Mana only"), text = tr("Show a bar only for members who use mana.") },
        { value = "none", label = tr("None"), text = tr("Show no MP bars.") },
    } })
party({ key = "partyCasts", kind = "toggle", label = tr("Display party members' casts."),
    text = tr("Show a cast bar with the spell's name in place of a member's name while they cast.") })
party({ key = "partyRange", kind = "range", label = tr("Out-of-range transparency"), min = 0, max = 100, step = 5,
    format = plain, text = tr("Set how transparent members out of your range are. At 100, they are invisible.") })
party({ key = "partyStatuses", section = "Party status effects", kind = "choice", label = tr("Status effects"),
    text = tr("Choose which statuses appear after each member's bars."),
    values = {
        { value = "all", label = tr("All"), text = tr("Show their debuffs, then the buffs you gave them, as in XIV.") },
        { value = "debuffs", label = tr("Debuffs only"), text = tr("Show only their debuffs.") },
        { value = "buffs", label = tr("Your buffs only"), text = tr("Show only the buffs you gave them.") },
        { value = "none", label = tr("None"), text = tr("Show no statuses after the bars.") },
    } })
party({ key = "partyDispellable", section = "Party status effects", needs = needsPartyDebuffs, kind = "toggle",
    label = tr("Display only debuffs you can remove."),
    text = tr("Hide the debuffs that your class cannot remove.") })
party({ key = "partyStatusMax", section = "Party status effects", needs = needsPartyStatuses, kind = "range",
    label = tr("Most statuses"), min = 1, max = 10, step = 1, format = plain,
    text = tr("Set how many debuffs, and how many of your buffs, each member shows.") })
party({ key = "partyStatusSize", section = "Party status effects", needs = needsPartyStatuses, kind = "range",
    label = tr("Status size"), min = 50, max = 200, step = 5, format = percent,
    text = tr("Set the size of each member's statuses.") })
placeRows(add, { needs = needsPartyList, tab = "hudTarget", section = "Party list", apply = partyListShow }, "party",
    tr("the party list"), 2, 2)
add({ key = "partyScale", needs = needsPartyList, tab = "hudTarget", section = "Party list", kind = "range", label = tr("Element Size"),
    min = 50, max = 200, step = 5, format = percent, apply = partyListShow,
    text = tr("Set the size of the party list.") })
add({ key = "partyAlpha", needs = needsPartyList, tab = "hudTarget", section = "Party list", kind = "range", label = tr("Transparency"),
    min = 0, max = 100, step = 1, format = plain, apply = partyListShow,
    text = tr("Set how transparent the list is. At 100, it is invisible.") })
party({ key = "partySpacing", tab = "hudTarget", kind = "range", label = tr("Row spacing"), min = 36, max = 80, step = 1,
    format = pixels, text = tr("Set the distance from one member's row to the next.") })
party({ key = "partyGrow", tab = "hudTarget", kind = "choice", label = tr("Grow"),
    text = tr("Choose which way the list fills as members join."),
    values = {
        { value = "down", label = tr("Down"), text = tr("Place yourself at the top and the others below you, as in XIV.") },
        { value = "up", label = tr("Up"), text = tr("Place yourself at the bottom and the others above you. Vertical still sets the top of the list.") },
    } })
add({ key = "partyTarget", tab = "party", section = "Party list", kind = "toggle", label = tr("Target highlight"),
    text = tr("Outline the party member you target in blue, and your soft target in yellow. This works on any party frames."),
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

local DUTY_TIP = tr(" Samples appear for a few seconds while you track no quest.")

add({ key = "dutyList", tab = "duty", section = "Duty List", kind = "choice", label = tr("Duty List"),
    apply = dutyChanged,
    text = withNote("DutyList", tr("Show the quests you track, and what to do next in each one, under the minimap. The Duty List replaces the default quest tracker and Questie's. Set this to Default and type /reload to bring them back.")),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Show the XIV Forever Duty List.") },
        { value = "game", label = tr("Default"), text = tr("Leave the default quest tracker as it is.") },
    } })
local function dutyRange()
    return 1, xiv.DutyList.MOST
end

duty({ key = "dutyCount", kind = "range", label = tr("Quests shown"), range = dutyRange, step = 1, format = plain,
    text = tr("Set how many quests the list shows at most.") })
duty({ key = "dutyFilter", kind = "choice", label = tr("Quests"),
    text = tr("Choose which quests the list shows."),
    values = {
        { value = "tracked", label = tr("Tracked"), text = tr("Show the quests you track, as in XIV.") },
        { value = "zone", label = tr("This zone"), text = tr("Show the tracked quests in your current zone.") },
        { value = "log", label = tr("Whole log"), text = tr("Show every quest in your quest log, tracked or not.") },
    } })
duty({ key = "dutySort", kind = "choice", label = tr("Order"),
    text = tr("Choose the order of the quests."),
    values = {
        { value = "game", label = tr("Game"), text = tr("Use WoW's order, which follows distance when you change zones.") },
        { value = "recent", label = tr("Recent"), text = tr("Put the quest you last made progress on first.") },
        { value = "near", label = tr("Nearest"), text = tr("Put the closest quest first.") },
        { value = "level", label = tr("Level"), text = tr("Put the lowest level first.") },
        { value = "ready", label = tr("Ready first"), text = tr("Put quests ready to turn in first.") },
    } })
duty({ key = "dutyHereFirst", kind = "toggle", label = tr("This zone first"),
    text = tr("Put quests in your current zone at the top, whatever the order.") })
duty({ key = "dutyReady", kind = "choice", label = tr("Finished quests"),
    text = tr("Choose how quests ready to turn in appear."),
    values = {
        { value = "full", label = tr("In full"), text = tr("Show the name and where to turn the quest in, as in XIV.") },
        { value = "name", label = tr("Name only"), text = tr("Show only the name with a green check.") },
        { value = "last", label = tr("At the end"), text = tr("Show them in full, after the quests still in progress.") },
    } })
duty({ key = "dutyDone", kind = "choice", label = tr("Done steps"),
    text = tr("Choose how finished steps appear while a quest is in progress."),
    values = {
        { value = "dim", label = tr("Dim"), text = tr("Dim them and add a check, as in XIV.") },
        { value = "hide", label = tr("Hide"), text = tr("Show only the steps left to do.") },
    } })
duty({ key = "dutyInstance", kind = "choice", label = tr("In dungeons"),
    text = tr("Choose what the list shows inside a dungeon or raid."),
    values = {
        { value = "all", label = tr("Everything"), text = tr("Show the same list as outside.") },
        { value = "zone", label = tr("This zone"), text = tr("Show only the quests for the dungeon you are in.") },
        { value = "names", label = tr("Names only"), text = tr("Show quest names without their steps.") },
        { value = "hide", label = tr("Hide"), text = tr("Hide the list inside.") },
    } })
duty({ key = "dutyDungeon", kind = "toggle", label = tr("Duty information"), sample = dungeonSample,
    text = tr("Show the dungeon's name and its bosses at the top of the list inside a dungeon or raid. The dungeon's quests come next, tracked or not. This replaces Polestar's dungeon tracker.") })
local BOSS_STYLES = {
    { value = "progress", label = tr("Progress"), text = tr("Show how many bosses you have defeated, with a bar, and the next one to defeat. XIV shows its alliance raids this way.") },
    { value = "count", label = tr("By count"), text = tr("Use Every boss for six bosses or fewer, and Progress for more, as in XIV.") },
    { value = "all", label = tr("Every boss"), text = tr("Show every boss in order. Defeated bosses dim and get a check, and bosses you have not reached show as ???.") },
    { value = "last", label = tr("Last defeated"), text = tr("XIV+: Keep the boss you last defeated checked off until the next one falls. Bosses you have not reached show as ???.") },
}
duty({ key = "dutyDungeonBosses", kind = "choice", label = tr("Bosses in dungeons"), sample = dungeonSample,
    needs = needsAll(needsDutyList, offUnless("dutyDungeon", tr("Duty information"))),
    text = tr("Choose how Duty information shows a dungeon's bosses."),
    values = BOSS_STYLES })
duty({ key = "dutyRaidBosses", kind = "choice", label = tr("Bosses in raids"), sample = raidSample,
    needs = needsAll(needsDutyList, offUnless("dutyDungeon", tr("Duty information"))),
    text = tr("Choose how Duty information shows a raid's bosses."),
    values = BOSS_STYLES })
duty({ key = "dutyTimer", kind = "toggle", label = tr("Elapsed time"), sample = dungeonSample,
    needs = needsAll(needsDutyList, offUnless("dutyDungeon", tr("Duty information"))),
    text = tr("XIV+: Show how long you have been in this run under the dungeon's name. The time starts again after a reset or an hour away.") })
duty({ key = "dutyFight", kind = "choice", label = tr("In fights"),
    text = tr("Choose what the list shows while you fight."),
    values = {
        { value = "all", label = tr("Everything"), text = tr("Show the same list as out of combat.") },
        { value = "focus", label = tr("Focused quest"), text = tr("XIV+: Show only the quest you focus, or the one Polestar guides you to.") },
        { value = "hide", label = tr("Hide"), text = tr("XIV+: Hide the list in combat.") },
    } })
duty({ key = "dutyItems", kind = "toggle", label = tr("Key items"),
    text = tr("Show a quest's usable item beside its name. Click the item to use it.") })
duty({ key = "dutyTips", kind = "toggle", label = tr("Quest tooltips"),
    text = tr("Show a quest's details when you point at it.") })
duty({ key = "dutyClicks", kind = "toggle", label = tr("Clicks"),
    text = tr("Click a quest to focus it, and click again to stop. Shift-click to stop tracking it, Ctrl-click to open it in the quest log, and right-click for a menu. Click Polestar's next step to choose a guide.") })
duty({ key = "dutyNav", kind = "toggle", label = tr("Controller cursor"),
    text = tr("Press HUD Select to put a cursor on the list. Press up and down to move between quests, and left to move to a quest's item. Press A to focus the quest or use the item, X to open a menu, and B to leave. While a voiced line plays in the text box, HUD Select stops there first: X pauses, Y replays and B stops the line.") })
look({ key = "dutyNameSize", kind = "range", label = tr("Name size"), min = 50, max = 200, step = 5, format = percent,
    text = tr("Set the size of each quest's name and icon.") })
look({ key = "dutyStepSize", kind = "range", label = tr("Step size"), min = 50, max = 200, step = 5, format = percent,
    text = tr("Set the size of each step and its arrow.") })
look({ key = "dutyWidth", kind = "range", label = tr("Width"), min = 150, max = 700, step = 5, format = pixels,
    text = tr("Set the width at which long names and steps wrap, in UI units.") })
look({ key = "dutyZones", kind = "toggle", label = tr("Zone names"),
    text = tr("XIV+: Group the quests under the name of their zone.") })
look({ key = "dutyLevels", kind = "toggle", label = tr("Quest levels"),
    text = tr("XIV+: Show each quest's level in brackets before its name.") })
look({ key = "dutyTags", kind = "toggle", label = tr("Quest tags"),
    text = tr("XIV+: Show Elite, Dungeon, Raid and similar tags after a quest's name.") })
look({ key = "dutyParty", kind = "toggle", label = tr("Party members"),
    text = tr("XIV+: Show how many party members are on a quest, as (+2) after its name.") })
look({ key = "dutyNameColor", kind = "choice", label = tr("Name color"),
    text = tr("Choose the color of each quest's name."),
    values = {
        { value = "xiv", label = tr("XIV"), text = tr("Use XIV's cream.") },
        { value = "difficulty", label = tr("Difficulty"), text = tr("XIV+: Use WoW's difficulty colors, from grey to red.") },
    } })
look({ key = "dutyStepColor", kind = "choice", label = tr("Step color"),
    text = tr("Choose the color of each step."),
    values = {
        { value = "xiv", label = tr("XIV"), text = tr("Use XIV's pale blue, and dim finished steps.") },
        { value = "done", label = tr("Done green"), text = tr("XIV+: Show finished steps in green instead of dimmed.") },
        { value = "count", label = tr("By count"), text = tr("XIV+: Turn steps with a count from red to green as the count fills.") },
    } })
look({ key = "dutyPanel", kind = "toggle", label = tr("Background"),
    text = tr("XIV+: Show a soft dark panel behind the list.") })
duty({ key = "dutyGuide", section = "Polestar", kind = "toggle", label = tr("Polestar's next step"),
    text = polestar(tr("Show Polestar's current destination at the top of the list.")) })
duty({ key = "dutyTravel", section = "Polestar", kind = "toggle", label = tr("Travel time"),
    text = polestar(tr("Show how long Polestar expects the trip to its next step to take.")) })
placeRows(duty, { tab = "hudDuty", apply = dutyShow, tip = DUTY_TIP }, "duty", tr("the Duty List"), 2, 2)
duty({ key = "dutyScale", tab = "hudDuty", kind = "range", label = tr("Element Size"), min = 50, max = 200, step = 5,
    format = percent, apply = dutyShow, text = tr("Set the size of the Duty List.") .. DUTY_TIP })
duty({ key = "dutyAlpha", tab = "hudDuty", kind = "range", label = tr("Transparency"), min = 0, max = 100, step = 1,
    format = plain, apply = dutyShow, text = tr("Set how transparent the list is. At 100, it is invisible.") })

local function progressChanged()
    xiv.QuestProgress.changed()
end

local function progressShow()
    xiv.QuestProgress.layout()
    xiv.QuestProgress.preview()
end

local function needsProgress()
    if not xiv.setting("questProgress") then
        return tr("Turn on Quest progress to use this setting.")
    end
    return nil
end

local PROGRESS_TIP = tr(" A sample line appears when you change this.")

local function progressRow(entry)
    entry.tab = entry.tab or "duty"
    entry.section = "Quest progress"
    entry.needs = needsProgress
    entry.apply = entry.apply or progressShow
    return add(entry)
end

add({ key = "questProgress", tab = "duty", section = "Quest progress", kind = "toggle", label = tr("Quest progress"),
    apply = progressChanged,
    text = tr("Show your progress in blue above the middle of the screen when a quest objective changes, such as \"Kobold Vermin slain: 4/10\". This replaces WoW's yellow line.") })
progressRow({ key = "progressHold", kind = "range", label = tr("Time shown"), min = 1, max = 10, step = 0.1,
    format = holdSeconds, text = tr("Set how long each line stays before it fades.") .. PROGRESS_TIP })
local function progressColors()
    return xivColors(xiv.QuestProgress.PALETTE.core)()
end

progressRow({ key = "progressColor", kind = "choice", label = tr("Color"), swatches = true, picker = true,
    values = progressColors,
    text = tr("Choose the color of the line. XIV uses blue.") .. SOFTENED })
progressRow({ key = "progressSound", kind = "toggle", label = tr("Sound"),
    text = tr("Play WoW's sound for each line.") })
progressRow({ key = "progressKinds", kind = "choice", label = tr("Lines"),
    text = tr("Choose which messages appear."),
    values = {
        { value = "all", label = tr("All"), text = tr("Show objectives, and \"... completed.\" when a quest is done.") },
        { value = "objectives", label = tr("Objectives"), text = tr("Show objectives only.") },
    } })
progressRow({ key = "progressStack", kind = "choice", label = tr("New lines"),
    text = tr("Choose what a new line does while another one shows."),
    values = {
        { value = "stack", label = tr("Stack"), text = tr("Place it under the older line, as in XIV. Up to three lines show at once.") },
        { value = "replace", label = tr("Replace"), text = tr("XIV+: Replace the older line.") },
    } })
placeRows(add, { tab = "hudDuty", section = "Quest progress", needs = needsProgress, apply = progressShow,
    tip = PROGRESS_TIP }, "progress", tr("the quest progress line"), 2, 2)
add({ key = "progressScale", tab = "hudDuty", section = "Quest progress", needs = needsProgress, kind = "range",
    label = tr("Element Size"), min = 50, max = 200, step = 5, format = percent, apply = progressShow,
    text = tr("Set the size of the quest progress line. 100% matches WoW's yellow quest text, and 125% is XIV's size.") .. PROGRESS_TIP })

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
        return tr("Turn on Text boxes to use this setting.")
    end
    return nil
end

local function needsQuestie()
    if not xiv.setting("dialogue") then
        return tr("Turn on Text boxes to use this setting.")
    end
    if not xiv.QuestMarks.db then
        return tr("Install the QuestieDB addon to use this setting.")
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
    text = tr("Show what NPCs say in XIV Forever's text box, in place of WoW's gossip, quest and book windows. Press A to read on and B to leave, and use the D-pad, the mouse wheel or 1 to 9 to select a choice. The text box stays off while DialogueUI is loaded. To turn pages with the voice, choose XIV Forever as Spoken's narrator style.") })
talk({ key = "dialogueStyles", kind = "toggle", label = tr("Box styles"),
    text = tr("Change the box to suit the speaker, such as parchment for books, spikes for yells and a dark box for objects. When this is off, every line uses the plain box.") })
talk({ key = "dialogueCamera", kind = "toggle", label = tr("Camera"), apply = cameraChanged,
    text = tr("Move the camera over your shoulder and turn it to the NPC who talks to you. The cross hotbar hides until the talk ends. The game may ask once to allow experimental camera settings. Accept to keep the camera move.") })
talk({ key = "dialogueLines", kind = "toggle", label = tr("Yells and whispers"),
    text = tr("Show NPC yells and whispers in the text box for a few seconds. Set their place on HUD Layout, under Text & Banners.") })
talk({ key = "questBanners", kind = "toggle", label = tr("Quest banners"),
    text = tr("Show a picture at the top of a quest's offer, with the quest giver, the enemy and the zone's map. Dungeon and raid quests show the dungeon's loading screen. QuestieDB supplies the enemy and the place.") })
talk({ key = "dialogueChoices", section = "NPC menus", kind = "choice", label = tr("Choices"),
    text = tr("Choose where an NPC's choices appear."),
    values = {
        { value = "field", label = tr("Window"), text = tr("Show the choices in a window in the middle of the screen.") },
        { value = "band", label = tr("Cutscene"), text = tr("XIV+: Show the choices in the band from XIV's cutscenes, across the lower screen.") },
        { value = "auto", label = tr("Auto"), text = tr("XIV+: Use the cutscene band when the choices only continue the conversation. Use the window when the NPC has quests, goods, training, flights, an inn or a bank.") },
    } })
talk({ key = "dialogueIcons", section = "NPC menus", kind = "choice", label = tr("Icons"),
    text = tr("Choose the icon beside a choice that opens something, such as goods or training, or that a guard gives directions to."),
    values = {
        { value = "wow", label = tr("WoW"), text = tr("Use WoW's icons. Choices that only talk show a speech bubble.") },
        { value = "xiv", label = tr("XIV"), text = tr("XIV+: Use XIV's map symbols, such as a bag for goods and a chocobo for flights. Choices that only talk have no icon.") },
        { value = "off", label = tr("None"), text = tr("Show no icons. Quests keep theirs.") },
    } })
talk({ key = "dialogueLowQuests", section = "NPC menus", kind = "toggle", label = tr("Low-level quests"),
    text = tr("Show quests too far below your level to give much experience, after the others. When this is off, the menu leaves them out.") })
talk({ key = "dialogueLockedLevels", section = "NPC menus", needs = needsQuestie, kind = "range",
    label = tr("Quests above your level"), min = 0, max = 10, step = 1,
    format = function(value)
        return value == 0 and tr("Off") or "+" .. value
    end,
    text = tr("XIV+: Show an NPC's quests that need up to this many more levels in grey, with the level they need. Set this to 0 to hide them.") })
talk({ key = "dialogueLockedChains", section = "NPC menus", needs = needsQuestie, kind = "toggle",
    label = tr("Next in a chain"),
    text = tr("XIV+: Show an NPC's quests that open once you finish a quest you are on. They appear in grey with that quest's name.") })
talk({ key = "dialogueLockedPrereqs", section = "NPC menus", needs = needsQuestie, kind = "toggle",
    label = tr("Needing other quests"),
    text = tr("XIV+: Show an NPC's quests that need another quest you have not done or started. They appear in grey with that quest's name.") })
talk({ key = "talkSpeed", section = "Reading", kind = "choice", label = tr("Text speed"),
    text = tr("Choose how fast an NPC's words appear. Press A to show the rest of the page at once. When Spoken voices a line, Voiced typing sets the pace."),
    values = {
        { value = "xiv", label = tr("XIV"), text = tr("Fill a whole box in about half a second, as in XIV.") },
        { value = "fast", label = tr("Fast"), text = tr("XIV+: Show about 90 letters a second.") },
        { value = "normal", label = tr("Normal"), text = tr("XIV+: Show about 45 letters a second.") },
        { value = "slow", label = tr("Slow"), text = tr("XIV+: Show about 25 letters a second.") },
        { value = "instant", label = tr("Instant"), text = tr("XIV+: Show the whole page at once.") },
    } })
talk({ key = "talkFade", section = "Reading", kind = "choice", label = tr("Fade-in"),
    text = tr("Choose how each letter appears."),
    values = {
        { value = "xiv", label = tr("XIV"), text = tr("Fade letters in quickly along the typing edge, as in XIV.") },
        { value = "soft", label = tr("Soft"), text = tr("XIV+: Fade each letter in over 0.3 seconds. With Instant text speed, the whole page fades in.") },
        { value = "none", label = tr("Off"), text = tr("XIV+: Show each letter whole.") },
    } })
talk({ key = "talkAuto", section = "Reading", kind = "choice", label = tr("Auto-advance"),
    text = tr("Turn pages automatically after you have had time to read them. Choices and quest windows still wait for you. A voiced page turns a second after the voice ends."),
    values = {
        { value = "off", label = tr("Off"), text = tr("Wait for A, Space or a click, as in XIV.") },
        { value = "fast", label = tr("Fast"), text = tr("XIV+: Wait a second, plus 0.03 seconds for each letter on the page.") },
        { value = "normal", label = tr("Normal"), text = tr("XIV+: Wait a second, plus 0.05 seconds for each letter on the page.") },
        { value = "slow", label = tr("Slow"), text = tr("XIV+: Wait a second, plus 0.08 seconds for each letter on the page.") },
    } })

do
    local function needsSpoken()
        if not xiv.setting("dialogue") then
            return tr("Turn on Text boxes to use this setting.")
        end
        if rawget(_G, "Spoken") == nil then
            return tr("Install the Spoken addon to use this setting.")
        end
        return nil
    end

    local function spokenChanged()
        xiv.Narrator.lendSpoken()
    end

    local LENT = tr(" While Text boxes is on, this replaces Spoken's own setting.")

    talk({ key = "talkVoiceType", section = "Voice", kind = "choice", label = tr("Voiced typing"), needs = needsSpoken,
        text = tr("Choose how the words of a voiced line appear."),
        values = {
            { value = "letter", label = xiv.sense("Letters", "typing"), text = tr("Type out each word letter by letter as the voice says it.") },
            { value = "word", label = tr("Words"), text = tr("Show each word whole as the voice reaches it.") },
            { value = "off", label = tr("Off"), text = tr("Type the words at your Text speed, whatever the voice does.") },
        } })
    talk({ key = "talkHighlight", section = "Voice", kind = "toggle", label = tr("Highlight words"), needs = needsSpoken,
        text = tr("Light up the word the voice is saying.") })
    talk({ key = "spokenGreetingFirst", section = "Voice", kind = "toggle", label = tr("NPC voice before reading"),
        needs = needsSpoken, apply = spokenChanged,
        text = tr("Let an NPC's recorded hello finish before Spoken reads. When this is off, Spoken cuts the hello short whenever it has something to read.") .. LENT })
    talk({ key = "spokenGreetings", section = "Voice", kind = "choice", label = tr("Greetings"), needs = needsSpoken,
        apply = spokenChanged,
        text = tr("Choose how often Spoken reads an NPC's greeting.") .. LENT,
        values = {
            { value = "always", label = tr("Every time"), text = tr("Read the greeting every time you talk to them.") },
            { value = "once", label = tr("Once"), text = tr("Read each greeting once. Spoken reads an NPC again when their greeting changes.") },
            { value = "session", label = tr("Once a session"), text = tr("Read each greeting once until you log out or reload.") },
            { value = "never", label = tr("Never"), text = tr("Never read greetings. NPCs say their own hello, and Spoken still reads quests.") },
        } })
    talk({ key = "spokenStop", section = "Voice", kind = "choice", label = tr("Voice stops"), needs = needsSpoken,
        text = tr("Choose when Spoken stops reading as you leave a conversation."),
        values = {
            { value = "accept", label = tr("Close or accept"), text = tr("Stop when you leave, continue the conversation, accept a quest or take its reward.") },
            { value = "close", label = xiv.sense("Close", "voice"), text = tr("Stop when you leave or continue the conversation. After you accept a quest or take its reward, the voice reads to the end.") },
            { value = "never", label = tr("Never"), text = tr("Always read to the end. The next line waits for it.") },
        } })
    talk({ key = "listenFight", section = "Voice", kind = "choice", label = tr("Listen again in a fight"),
        needs = needsSpoken,
        text = tr("Choose what happens to a quest you listen to again when a fight starts."),
        values = {
            { value = "hide", label = tr("Hide the box"), text = tr("Fade the box out and let the voice read on. If it is still reading when the fight ends, the box returns.") },
            { value = "stop", label = tr("Stop"), text = tr("Fade the box out, then the voice.") },
            { value = "keep", label = tr("Keep showing"), text = tr("Keep the box on screen and let the voice read on.") },
        } })
end

talk({ key = "rewardUpgrades", section = "Quest rewards", kind = "toggle", label = tr("Upgrade marks"),
    text = tr("XIV+: Mark the best upgrade among a quest's rewards with a blue arrow, also in the map's quest details. When the gear score stays the same, an empty slot, more armor or more weapon damage decides. XIV's red cross always marks rewards your class cannot use.") })
talk({ key = "rewardGil", section = "Quest rewards", kind = "choice", label = tr("Best sale"),
    text = tr("Choose how to mark the reward that sells for the most. A stack counts as a whole."),
    values = {
        { value = "off", label = tr("Off"), text = tr("Show no mark.") },
        { value = "coin", label = tr("Coin"), text = tr("XIV+: Show a gil coin on that reward.") },
        { value = "option", label = tr("Gil option"), text = tr("XIV+: Add a gil choice that shows its price. It takes the item that sells for the most.") },
    } })
talk({ key = "rewardPick", section = "Quest rewards", kind = "choice", label = tr("Picked reward"),
    text = tr("Choose how to mark the reward you select."),
    values = {
        { value = "glow", label = tr("WoW glow"), text = tr("XIV+: Show WoW's thin gold glow inside the slot.") },
        { value = "ring", label = tr("XIV ring"), text = tr("Show XIV's gold ring around the slot.") },
    } })
add({ key = "balloons", tab = "dialogue", section = "Balloons", kind = "toggle", label = tr("Balloons"),
    apply = balloonsChanged,
    text = tr("Show chat bubbles as XIV's speech balloons. Dungeons and raids keep WoW's bubbles.") })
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
    bars = needsArrangement({ single = true, split = true }, tr("Change Layout under Status from One row to use this setting.")),
    row = needsArrangement({ row = true }, tr("Set Layout under Status to One row to use this setting.")),
    split = needsArrangement({ split = true }, tr("Set Layout under Status to Split into 3 groups to use this setting.")),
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
        return tr("Choose Custom under Attach to on HUD Layout to use this setting.")
    end
end

STATUS_NEEDS.own = STATUS_NEEDS.whileOwn(STATUS_NEEDS.bars, function()
    return xiv.StatusInfo.ownPlaces() > 0
end)
STATUS_NEEDS.ownRow = STATUS_NEEDS.whileOwn(STATUS_NEEDS.row, function()
    return xiv.setting("statusRowSpot") == xiv.STATUS_OWN_PLACE
end)

local STATUS_TIP = tr(" Samples appear for a few seconds.")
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
    text = tr("Choose how your buffs, debuffs and weapon enchants appear. Right-click one to cancel it."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Show the XIV Forever status bar in place of the default buffs.") },
        { value = "game", label = tr("Default"), text = tr("Leave your buff and debuff frames as they are.") },
    } })

local STATUS_SPOTS = {
    main = {},
    others = { { value = xiv.STATUS_UNDER_BUFFS, label = tr("Your buffs"),
        text = tr("Place it beside the bar with your buffs. It closes up while a bar between them is empty.") } },
    row = {
        { value = "top", label = tr("Top corners"), text = tr("Start buffs in the top left corner and debuffs in the top right corner.") },
        { value = "bottom", label = tr("Bottom corners"), text = tr("Start buffs in the bottom left corner and debuffs in the bottom right corner.") },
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
        text = tr("Keep it where Move, Anchor, Horizontal and Vertical below put it.") })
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
        text = text or tr("Attach %1 to a corner of the screen, clear of the minimap, the target bar and the rest of the HUD. Choose Custom to place it yourself.", name) })
    placeRows(add, { tab = "hudCharacter", apply = statusShow, tip = STATUS_TIP, needs = function()
        local off = needs()
        if off or xiv.setting(spot) == xiv.STATUS_OWN_PLACE then
            return off
        end
        return tr("Choose Custom under Attach to before you use this setting.")
    end }, prefix, name, 5, 2)
end

STATUS_SPOTS.rows(bar, STATUS_NEEDS.bars, "status", tr("the status bar"), STATUS_SPOTS.main)
bar({ key = "statusScale", tab = "hudCharacter", needs = STATUS_NEEDS.bars, kind = "range", label = tr("Element Size"),
    min = 50, max = 200, step = 5, format = percent, text = tr("Set the size of the bar and its statuses.") })
bar({ key = "statusAlpha", tab = "hudCharacter", needs = STATUS_NEEDS.bars, kind = "range", label = tr("Transparency"),
    min = 0, max = 100, step = 1, format = plain, text = tr("Set how transparent the bar is. At 100, it is invisible.") })
bar({ key = "statusSplit", kind = "choice", label = tr("Layout"),
    text = tr("Choose whether your statuses share one bar, start from both sides of the screen, or use three separate bars."),
    values = {
        { value = "single", label = tr("Single element"), text = tr("Show buffs, weapon enchants and debuffs in one bar. Debuffs have a row of their own.") },
        { value = "row", label = tr("One row"), text = tr("Start buffs in the top left corner and debuffs in the top right corner. Use Status row on HUD Layout to start from the bottom, or to share one row above the target bar as in XIV.") },
        { value = "split", label = tr("Split into 3 groups"), text = tr("Show enhancements, other effects and enfeeblements in separate bars, as in XIV. Other effects are food, elixirs, flasks, world buffs and weapon enchants. Use Attach to on HUD Layout to give each bar its own corner.") },
    } })

for _, part in ipairs({
    { prefix = "statusRow", section = "Status row", needs = STATUS_NEEDS.row, name = tr("the status row"),
        size = tr("Set the size of the row and its statuses."), spots = STATUS_SPOTS.row,
        spotText = tr("Choose where the row starts. In the corners, both ends keep clear of the minimap, the target bar and the rest of the HUD. Custom keeps one row in one place, above the target bar until you move it.") },
    { prefix = "statusOther", section = "Other effects", needs = STATUS_NEEDS.split, name = tr("the other effects bar"),
        size = tr("Set the size of the bar with your food, elixirs, flasks, world buffs and weapon enchants."),
        spots = STATUS_SPOTS.others },
    { prefix = "statusDebuffs", section = "Enfeeblements", needs = STATUS_NEEDS.split, name = tr("the enfeeblements bar"),
        size = tr("Set the size of the bar with your debuffs."), spots = STATUS_SPOTS.others },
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
        format = plain, text = tr("Set how transparent the bar is. At 100, it is invisible.") })
end

bar({ key = "statusRowLength", needs = STATUS_NEEDS.ownRow, kind = "range", label = tr("Row length"), min = 10, max = 40,
    step = 1, format = plain,
    text = tr("Set how many statuses fit across the row. Debuffs take two fifths of it, and buffs take the rest. XIV fits 20.") })
bar({ key = "statusPerRow", needs = STATUS_NEEDS.bars, kind = "range", label = tr("Icons per row"), min = 1, max = 40,
    step = 1, format = plain,
    text = tr("Set how many statuses fit on a row. Debuffs always start a row of their own. In a corner, a row ends sooner where it would meet another element.") })
bar({ key = "statusGap", needs = STATUS_NEEDS.bars, away = STATUS_NEEDS.inOneRow, kind = "range", label = tr("Icon spacing"), min = 0,
    max = 20, step = 1, format = pixels, text = tr("Set the gap between statuses in a row.") })
bar({ key = "statusRowGap", needs = STATUS_NEEDS.row, away = function() return not STATUS_NEEDS.inOneRow() end, kind = "range",
    label = tr("Icon spacing (One row)"), min = 0, max = 20, step = 1, format = pixels,
    text = tr("Set the gap between statuses in the one row. XIV uses 1.") })
bar({ key = "statusLine", kind = "range", label = tr("Row spacing"), min = 0, max = 30, step = 1, format = pixels,
    text = tr("Set the gap between rows. With a small gap, the timers touch the row below.") })
bar({ key = "statusFill", needs = STATUS_NEEDS.own, kind = "choice", label = tr("Fill from"),
    text = tr("Choose the end of the bar where statuses start. In a corner of the screen, they start from the corner."),
    values = {
        { value = "right", label = tr("Right"), text = tr("Start at the right end and fill leftward.") },
        { value = "left", label = tr("Left"), text = tr("Start at the left end and fill rightward. Set Icons per row to bring the left end closer.") },
    } })
bar({ key = "statusSort", kind = "choice", label = tr("Order"),
    text = tr("Choose the order of statuses in their rows. XIV+ edges group buffs by their source first."),
    values = {
        { value = "default", label = tr("Gained"), text = tr("Show your own first, then the others in the order you gained them.") },
        { value = "time", label = tr("Time left"), text = tr("Show the shortest time left first. Statuses without a timer come last.") },
        { value = "name", label = xiv.sense("Name", "sort"), text = tr("Sort by name from A to Z.") },
    } })
bar({ key = "statusEdges", kind = "choice", label = tr("Edges"),
    text = tr("Choose the outline of each status."),
    values = {
        { value = "xiv", label = tr("XIV"), text = tr("Use a dark outline on every status, as in XIV.") },
        { value = "plus", label = tr("XIV+"), text = tr("Color each buff's edge by its source: the caster's class, your weapon, a consumable or a world buff. Color each debuff's edge by its dispel type.") },
    } })

local function needsPlusEdges()
    local off = needsStatusInfo()
    if off then
        return off
    end
    if xiv.setting("statusEdges") ~= "plus" then
        return tr("Set Edges to XIV+ to use this setting.")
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

edgeColor("statusColorWeapon", tr("Weapon edge"), tr("Choose the edge color for weapon enchants, such as poisons and sharpening stones."))
edgeColor("statusColorConsumable", tr("Consumable edge"), tr("Choose the edge color for food, Well Fed, elixirs, flasks and potions."))
edgeColor("statusColorWorld", tr("World buff edge"), tr("Choose the edge color for world buffs, such as Rallying Cry of the Dragonslayer."))
edgeColor("statusColorOther", tr("Other edge"), tr("Choose the edge color for buffs that fit no other group. Class buffs always use their class's color."))

local ICON_TEXT = tr(" This applies to your bar, the target bar and the party list.")

local function needsTimers()
    if not xiv.setting("statusTimer") then
        return tr("Turn on Display time left to use this setting.")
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
    text = tr("Set how far to zoom into the art of every status icon. 0% trims only WoW's icon border.") })
icons({ key = "statusGloss", kind = "range", label = tr("Gloss"), min = 0, max = 200, step = 5, format = percent,
    text = tr("Set the strength of the sheen across the top of every status icon. 100% is XIV's strength.") })
icons({ key = "statusCountSize", kind = "range", label = tr("Stack count size"), min = 50, max = 200, step = 5,
    format = percent, text = tr("Set the size of the stack counts on the icons.") })
icons({ key = "statusCountAt", kind = "choice", label = tr("Stack count position"), text = tr("Choose where the stack counts sit on the icons."),
    values = {
        { value = "corner", label = tr("Top right"), text = tr("Show them in the top right corner, as in XIV.") },
        { value = "center", label = tr("Center"), text = tr("Show them in the middle. They overlap the timer when it also sits on the icon.") },
        { value = "bottom", label = tr("Bottom right"), text = tr("Show them in the bottom right corner.") },
    } })
icons({ key = "statusCountEdge", kind = "choice", label = tr("Stack count edge"), text = tr("Choose the edge around the stack counts."),
    values = {
        { value = "xiv", label = tr("XIV"), text = tr("Use a thin shadow, as in XIV. Text outline under Appearance also applies.") },
        { value = "shadow", label = tr("Shadow"), text = tr("Use a deeper shadow down and to the right.") },
        { value = "outline", label = tr("Outline"), text = tr("Use a dark outline.") },
        { value = "thick", label = tr("Thick outline"), text = tr("Use a heavier dark outline.") },
    } })
icons({ key = "statusTimer", kind = "toggle", label = tr("Display time left."),
    text = tr("Show a timer on every status.") })
icons({ key = "statusTimerAt", needs = needsTimers, kind = "choice", label = tr("Time left position"),
    text = tr("Choose where the timers sit."),
    values = {
        { value = "below", label = tr("Below"), text = tr("Show them under the icon, as in XIV.") },
        { value = "icon", label = tr("On the icon"), text = tr("Show them in the center of the icon.") },
    } })
icons({ key = "statusTimerSize", needs = needsTimers, kind = "range", label = tr("Time left size"), min = 50, max = 200,
    step = 5, format = percent, text = tr("Set the size of the timers.") })
icons({ key = "statusDigits", needs = needsTimers, kind = "choice", label = tr("Timer digits"),
    text = tr("Choose the spacing of the digits in the timers."),
    values = {
        { value = "fixed", label = tr("Fixed width"), text = tr("Give every digit the same width, as in XIV. Timers stay still as they count down.") },
        { value = "proportional", label = tr("Proportional"), text = tr("Give narrow digits less room. Timers become a little narrower.") },
    } })
icons({ key = "statusExpiring", needs = needsTimers, kind = "toggle", label = tr("Running-out warning"),
    apply = function()
        xiv.TargetBar.restyleStatuses()
        statusShow()
    end,
    text = tr("Turn timers orange and pulse them in their last 5 seconds.") })

local function platesShow()
    xiv.Nameplates.refresh()
end

local function platesChanged()
    xiv.Nameplates.changed()
end

local needsPlates = offWhileDefault("nameplates", tr("Nameplates"))

add({ key = "nameplates", tab = "nameplates", section = "Nameplates", kind = "choice", label = tr("Nameplates"),
    apply = platesShow, combat = true, login = worldNamesLogin,
    text = withNote("Nameplates", tr("Choose the names and markers over enemies, players and NPCs. Use the Players and Enemies & NPCs tabs to set what each group shows. Turn on enemy or friendly nameplates in the game to see them.")),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Show XIV Forever's names in place of WoW's nameplates.") },
        { value = "game", label = tr("Default"), text = tr("Use WoW's nameplates, with health bars, casts and debuffs.") },
    } })
add({ key = "plateScale", needs = needsPlates, tab = "nameplates", section = "Nameplates", kind = "range",
    label = tr("Element Size"), min = 50, max = 200, step = 5, format = percent, apply = platesShow,
    text = tr("Set the size of the names and the HP gauge.") })
add({ key = "plateY", needs = needsPlates, tab = "nameplates", section = "Nameplates", kind = "range",
    label = tr("Plates up / down"), min = -60, max = 40, step = 2, format = pixels, apply = platesShow,
    text = tr("XIV+: Move every nameplate up, or use a negative number to move it down.") })
add({ key = "plateMarkSize", needs = needsPlates, tab = "nameplates", section = "Nameplates", kind = "range",
    label = tr("Raid marker size"), min = 25, max = 150, step = 5, format = percent, apply = platesChanged,
    sample = function(stage)
        return xiv.Nameplates.sample(stage, nil, xiv.Nameplates.PANEL.mark)
    end,
    text = tr("Set the size of the raid marker above a name, such as the skull or cross. XIV uses 100%.") })
add({ key = "plateHeals", needs = needsPlates, tab = "nameplates", section = "HP gauge", kind = "toggle",
    label = tr("Incoming heals"), apply = platesChanged,
    text = tr("XIV+: Show incoming heals as a pale green stretch past the gauge's fill.") })
add({ key = "plateShields", needs = needsPlates, tab = "nameplates", section = "HP gauge", kind = "toggle",
    label = tr("Shields"), apply = platesChanged,
    text = tr("XIV+: Show absorb shields, such as Power Word: Shield, as a gold stretch past the gauge's fill.") })
add({ key = "plateDots", needs = needsPlates, tab = "nameplates", section = "HP gauge", kind = "toggle",
    label = tr("Damage over time left"), apply = platesChanged,
    text = tr("XIV+: Darken the part of an enemy's gauge that your damage over time will still take. This is an estimate from your casts, and the damage meter refines it after each fight.") })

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
        return tr("Set Your name to XIV Forever to use this setting.")
    end
    return nil
end

add({ key = "plateOwnName", needs = needsPlates, tab = "players", section = "You", kind = "choice",
    label = tr("Your name"), apply = worldNamesShow, login = worldNamesLogin,
    text = tr("Choose the name over your own head. The game gives your character no nameplate, so XIV Forever draws a stand-in."),
    values = {
        { value = "off", label = tr("Off"), text = tr("Show no name. The My name option in the game's settings still applies.") },
        { value = "xiv", label = tr("XIV Forever"), text = tr("Draw your name like the other nameplates, with the rows below. The name follows your zoom and mount. It sits a little off when you look steeply down or level, because addons cannot read the camera's tilt.") },
        { value = "game", label = tr("Game's name"), text = tr("Use the name that the game draws, in the game's color, size and shadow. It takes the Text font from your next login.") },
    } })
add({ key = "plateSelfLift", needs = needsOwnPlate, tab = "players", section = "You", kind = "range",
    label = tr("Height"), min = -100, max = 200, step = 5, format = percent, apply = function() xiv.OwnPlate.refresh() end,
    text = tr("XIV+: Set how far over your head your name floats. 0% is where the game draws it.") })

local PLATE_GROUPS = {
    self = { tab = "players", section = "You", text = tr("These rows apply to you while Your name is set to XIV Forever."), needs = needsOwnPlate },
    party = { tab = "players", section = "Party members", text = tr("These rows apply to players in your party.") },
    alliance = { tab = "players", section = "Raid members", text = tr("These rows apply to players in your raid but not your party.") },
    friend = { tab = "players", section = "Friends", text = tr("These rows apply to players on your friends list outside your group.") },
    other = { tab = "players", section = "Other players", text = tr("These rows apply to players of your faction outside your group and friends list.") },
    faction = { tab = "players", section = "Other faction",
        text = tr("These rows apply to players of the other faction you cannot attack, such as those not flagged for PvP.") },
    hostile = { tab = "players", section = "Hostile players", text = tr("These rows apply to players you can attack.") },
    npc = { tab = "npcs", section = "NPCs", text = tr("These rows apply to characters you cannot attack, and to neutral townsfolk until they fight you.") },
    enemy = { tab = "npcs", section = "Enemies", text = tr("These rows apply to creatures you can attack.") },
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
    { value = "always", label = tr("Always"), text = tr("Always show it.") },
    { value = "combat", label = tr("In combat"), text = tr("Show it only while you are in combat.") },
    { value = "peace", label = tr("Out of combat"), text = tr("Show it only while you are out of combat.") },
    { value = "target", label = tr("When targeted"), text = tr("Show it only on your target.") },
    { value = "never", label = tr("Never"), text = tr("Never show it. The plate takes no clicks unless its HP gauge shows.") },
}

local PLATE_BAR_WHEN = {
    { value = "always", label = tr("Always"), text = tr("Always show it, even at full HP.") },
    { value = "fight", label = tr("In a fight"), fights = true,
        text = tr("Show it while they fight you or your group, and while you have combo points on them. Otherwise, show it once HP drops below full.") },
    { value = "hurt", label = tr("When hurt"), text = tr("Show it once HP drops below full.") },
    { value = "never", label = tr("Never"), text = tr("Never show it.") },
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
        text = tr("Choose when the name shows, together with its icons, level, letter and guild. Raid markers always show.") })
    plate({ key = group.barKey, kind = "choice", label = tr("HP gauge"), values = plateBarWhen(group.fights),
        text = tr("Choose when the HP gauge under the name shows.") })
    if group.barSpotKey then
        local barKey = group.barKey
        local needsBar = needsAll(about.needs or needsPlates, function()
            if xiv.setting(barKey) == "never" then
                return tr("Change HP gauge from Never to use this setting.")
            end
            return nil
        end)
        local B = xiv.Nameplates.BAR
        plate({ key = group.barSpotKey, kind = "choice", label = tr("HP gauge place"), values = xiv.Nameplates.BAR_SPOTS,
            needs = needsBar, text = tr("XIV+: Choose where the HP gauge sits. Both places keep it clear of the name and class icon.") })
        plate({ key = group.barYKey, kind = "range", label = tr("HP gauge up"), min = -B.nudge, max = B.nudge, step = 1,
            format = pixels, needs = needsBar,
            text = tr("XIV+: Move the HP gauge up, or use a negative number to move it down.") })
    end
    if group.jobKey then
        plate({ key = group.jobKey, kind = "toggle", label = tr("Class icon"),
            text = tr("Show their class icon left of the name. Choose the icons with Class icons under UI Settings > General.") })
        plate({ key = group.guildKey, kind = "toggle", label = tr("Guild"), text = tr("Show their guild in «» after the name.") })
    end
    local extra = group.extraKeys
    if extra.title then
        local needsTitle = needsAll(needsPlates, offUnless(extra.title, tr("Title")))
        plate({ key = extra.title, kind = "toggle", label = tr("Title"),
            text = tr("Show their title, such as Innkeeper or Flight Master, under the name.") })
        plate({ key = group.titleSizeKey, kind = "range", label = tr("Title size"), min = 50, max = 150, step = 5,
            format = percent, needs = needsTitle,
            text = tr("Set the size of the title relative to the name. XIV uses 100%.") })
        plate({ key = group.titleColorKey, kind = "choice", label = tr("Title color"), swatches = true, picker = true,
            needs = needsTitle, values = xivColors(xiv.Nameplates.COLORS.npc.core),
            text = tr("Choose the color of the title. XIV uses the name's color.") .. SOFTENED })
    end
    if extra.quests and group.key == "npc" then
        plate({ key = extra.quests, kind = "toggle", label = tr("Quest markers"),
            text = tr("Show a quest icon over the name. The frame shows the kind of quest, and the symbol shows whether you can take it, continue it or turn it in. A red icon with a key marks a quest you cannot take yet. Install the QuestieDB addon to see quests to take and to turn in.") })
    end
    if extra.quests and group.key == "enemy" then
        plate({ key = extra.quests, kind = "toggle", label = tr("Quest targets"),
            text = tr("Show an empty quest frame over enemies that your quests still need.") })
    end
    if extra.count then
        plate({ key = extra.count, kind = "toggle", label = tr("Quest progress"),
            needs = needsAll(needsPlates, offUnless(extra.quests, tr("Quest targets"))),
            text = tr("XIV+: Show how far along the quest is, such as 4/10, beside the quest frame.") })
    end
    if extra.casts then
        plate({ key = extra.casts, kind = "toggle", label = tr("Cast bar"),
            text = tr("Show what they are casting under the HP gauge. Casts you can interrupt turn red and get a pulsing ring. The cast bar appears even while the name and HP gauge are hidden.") })
    end
    if extra.quests then
        local Q = xiv.Nameplates.QUEST
        local needsQuest = needsAll(needsPlates,
            offUnless(extra.quests, group.key == "npc" and tr("Quest markers") or tr("Quest targets")))
        plate({ key = group.questSpotKey, kind = "choice", label = tr("Quest icon place"), values = xiv.Nameplates.QUEST_SPOTS,
            needs = needsQuest,
            text = tr("Choose where the quest icon sits. XIV places it above the name.") })
        plate({ key = group.questXKey, kind = "range", label = tr("Quest icon across"), min = -Q.nudge, max = Q.nudge, step = 1,
            format = pixels, needs = needsQuest, text = tr("XIV+: Move the quest icon right, or use a negative number to move it left.") })
        plate({ key = group.questYKey, kind = "range", label = tr("Quest icon up"), min = -Q.nudge, max = Q.nudge, step = 1,
            format = pixels, needs = needsQuest, text = tr("XIV+: Move the quest icon up, or use a negative number to move it down.") })
    end
    for _, category in ipairs(group.colors) do
        local look = PLATE_COLORS[category]
        plate({ key = xiv.Nameplates.COLOR_KEYS[category], kind = "choice", label = look.label, swatches = true,
            picker = true, values = xivColors(xiv.Nameplates.COLORS[category].core),
            text = tr("Choose the color of their name and HP gauge. XIV uses %1.", look.look) .. SOFTENED })
    end
end

add({ key = "platePartyInstance", needs = needsPlates, tab = "players", section = "Party members", kind = "choice",
    label = tr("In dungeons and raids"), apply = function() xiv.InstancePlates.apply() end,
    text = tr("Choose what the game draws over your party and raid inside dungeons and raids. Addons cannot draw nameplates there."),
    values = {
        { value = "hide", label = tr("Hidden"), text = tr("Show no plates over your group or their pets.") },
        { value = "names", label = tr("Names only"), text = tr("Show WoW's plates with only the name, in the Text font.") },
        { value = "plain", label = tr("Plain names"), text = tr("Show each player's name over their head without a plate. A font change reaches these names at your next login.") },
        { value = "game", label = tr("Game's plates"), text = tr("Show WoW's full plates with the HP bar.") },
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
        return tr("Set Damage numbers to XIV Forever to use this setting.")
    end
    return nil
end

local function needsAboutYou()
    local off = needsFlyText()
    if off then
        return off
    end
    if not xiv.setting("damageIncoming") then
        return tr("Turn on Text about you to use this setting.")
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

local DAMAGE_TIP = tr(" Sample text appears when you change this.")

local function damageLogin(entry)
    return xiv.Damage.loginNote(), xiv.Damage.changedSinceLogin(entry.key)
end

add({ key = "damageNumbers", tab = "combat", section = "Damage numbers", kind = "choice", label = tr("Damage numbers"),
    apply = damageChanged, login = damageLogin,
    text = withNote("Damage", tr("Choose how damage and healing numbers rise from what you hit. Turn on enemy nameplates to see them.")),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Show the XIV Forever numbers.") },
        { value = "styled", label = tr("Styled"), text = tr("Show WoW's numbers in the XIV Forever font. The change applies after you log in again.") },
        { value = "game", label = tr("Default"), text = tr("Leave damage numbers as they are.") },
    } })
damage({ key = "damageGroups", kind = "choice", label = tr("In groups"), login = damageLogin,
    text = withNote("Damage", tr("Choose which numbers you see in a group. XIV Forever's numbers cannot tell your hits from your party's.")),
    values = {
        { value = "game", label = tr("Default"), text = tr("Show only your hits, in the XIV Forever font.") },
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Show XIV Forever's numbers, including your party's hits.") },
    } })
damage({ key = "damageHideXP", kind = "toggle", label = tr("Hide XP over kills"), login = damageLogin,
    text = withNote("Damage", tr("Hide the purple XP number over your kills. The Obtained pop-ups show your experience instead. The change applies at your next login. Set Damage numbers and In groups to XIV Forever and turn on enemy nameplates first. While this is on, changes to those settings also wait until you log out.")) })
damage({ key = "damageNames", kind = "toggle", label = tr("Ability names"),
    text = withNote("Damage", tr("Show your ability's name before the number.")) })
damage({ key = "damageIcon", kind = "choice", label = tr("Icon"),
    text = withNote("Damage", tr("Choose the small icon before a hit's number.")),
    values = {
        { value = "type", label = tr("Damage type"), text = tr("Show a sword for physical hits and a wand for magic.") },
        { value = "spell", label = tr("Ability icon"), text = tr("Show the icon of the ability that hit.") },
        { value = "none", label = tr("None"), text = tr("Show only the name and number.") },
    } })
damage({ key = "damageIncoming", kind = "toggle", label = tr("Text about you"),
    text = withNote("Damage", tr("Show damage you take, healing you receive and attacks you avoid. This replaces WoW's combat text over you.")) })
damage({ key = "damageSize", kind = "range", label = tr("Size"), min = 50, max = 200, step = 5, format = xiv.FlyText.sizeText,
    text = tr("Set the size of the numbers. Standard, Large and Maximum are XIV's three sizes.") })
damage({ key = "damageCritSize", kind = "range", label = tr("Critical hit size"), min = 100, max = 200, step = 5,
    format = percent, text = tr("Set the size of a critical hit relative to other hits. XIV uses 130%.") })
damage({ key = "damageCritMark", kind = "toggle", label = tr("Critical hit mark"),
    text = tr("Show an ! after a critical hit's number, as in XIV.") })
damage({ key = "damageColorDealt", kind = "choice", label = tr("Damage dealt glow"), swatches = true, picker = true,
    values = xivColors(xiv.FlyText.LOOKS.dealt.glow),
    text = tr("Choose the glow around the damage you deal. XIV uses orange.") .. SOFTENED })
damage({ key = "damageColorTaken", needs = needsAboutYou, kind = "choice", label = tr("Damage taken glow"),
    swatches = true, picker = true, values = xivColors(xiv.FlyText.LOOKS.taken.glow),
    text = tr("Choose the glow around the damage you take. XIV uses red.") .. SOFTENED })
damage({ key = "damageColorHealed", needs = needsAboutYou, kind = "choice", label = tr("Healing glow"),
    swatches = true, picker = true, values = xivColors(xiv.FlyText.LOOKS.healed.glow),
    text = tr("Choose the glow around the healing you receive. XIV uses green.") .. SOFTENED })
damage({ key = "damageSelfX", needs = needsAboutYou, tab = "hudText", section = "Text about you", kind = "range",
    label = tr("Horizontal"), range = L.fixed("BOTTOM", 1, 10), step = 10, format = pixels, apply = damageShow,
    text = tr("Set where the text starts, measured from the center of the screen.") .. DAMAGE_TIP })
damage({ key = "damageSelfY", needs = needsAboutYou, tab = "hudText", section = "Text about you", kind = "range",
    label = tr("Vertical"), range = L.fixed("BOTTOM", 2, 10), step = 10, format = pixels, apply = damageShow,
    text = tr("Set where the text starts, measured from the bottom of the screen.") .. DAMAGE_TIP })

add({ key = "sleepScene", tab = "appearance", section = "Logging out", kind = "toggle", label = tr("Sleep to log out"),
    text = tr("Lie down for the night first when you log out or type /sleep in an inn or a city. Press A to log out, or B to wake up.") })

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
    text = tr("Choose how your HP and MP appear. The XIV Forever bar replaces the default player frame and DaylightUI's. Your pet's frame stays."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Show the XIV Forever HP and MP bar.") },
        { value = "game", label = tr("Default"), text = tr("Leave your player frame as it is.") },
    } })
param({ key = "paramHpText", kind = "choice", label = tr("HP shown as"), text = tr("Choose the number under the HP gauge."),
    values = {
        { value = "value", label = tr("Value"), text = tr("Show your HP, as in XIV.") },
        { value = "percent", label = tr("Percent"), text = tr("Show how full the gauge is.") },
    } })
param({ key = "paramLabels", kind = "toggle", label = tr("Labels"), text = tr("Show HP, MP and TP under the left end of each gauge.") })
param({ key = "paramFilter", kind = "toggle", label = tr("Target filter"), needs = needsAll(needsParam, needsNav),
    text = tr("Show what D-pad left and right cycle through, over the HP gauge. The sword shows whether your weapon is drawn or sheathed.") })
param({ key = "paramValues", kind = "toggle", label = tr("Numbers"), text = tr("Show your HP, MP and TP under each gauge.") })
param({ key = "paramFormMana", kind = "toggle", label = tr("Mana in forms"),
    text = tr("Show a druid's mana beside their energy or rage in cat and bear form.") })
param({ key = "paramFormTP", kind = "choice", label = tr("TP out of forms"),
    needs = needsAll(needsParam, offUnless("paramFormMana", tr("Mana in forms"))),
    text = tr("Choose what a druid's TP gauge does outside cat and bear form."),
    values = {
        { value = "keep", label = tr("Keep"), text = tr("Keep the TP gauge, with the energy or rage of your last form.") },
        { value = "fade", label = tr("Fade"), text = tr("Fade the TP gauge out and leave its space empty.") },
        { value = "center", label = tr("Fade and center"), text = tr("Fade the TP gauge out and center HP and MP.") },
    } })
param({ key = "paramHpColor", kind = "choice", label = tr("HP color"), swatches = true, picker = true,
    values = classColors("ParameterBar", "HP_SWATCH", tr("Use XIV's green.")),
    text = tr("Choose the color of the HP gauge.") .. SOFTENED })
param({ key = "paramPowerColors", kind = "choice", label = tr("MP and TP colors"),
    text = tr("Choose the colors of the MP and TP gauges."),
    values = {
        { value = "xiv", label = tr("XIV"), text = tr("Use pink for MP and orange for TP, as in XIV. Rage and energy both show as TP.") },
        { value = "game", label = tr("Game"), text = tr("Use WoW's colors: blue mana, red rage and yellow energy.") .. SOFTENED },
    } })
param({ key = "paramShields", kind = "toggle", label = tr("Shields"),
    text = tr("XIV+: Show absorb shields, such as Power Word: Shield, as a gold stretch past the HP gauge's fill. A gold line along the top shows any part past your maximum HP.") })
param({ key = "paramShieldGold", kind = "toggle", label = tr("Gold HP with a shield"),
    text = tr("XIV+: Turn your HP number gold while you have a shield. Addons cannot add the two together, because the game hides both numbers.") })
param({ key = "paramHeals", kind = "toggle", label = tr("Incoming heals"),
    text = tr("XIV+: Show incoming heals as a pale green stretch past the HP gauge's fill.") })
param({ key = "paramCost", kind = "toggle", label = tr("Spell cost"),
    text = tr("XIV+: Shade the MP or TP that a spell will use while you cast it.") })
param({ key = "paramRegen", kind = "toggle", label = tr("Mana regen"),
    text = tr("XIV+: Move a light across the MP gauge for 5 seconds after a spell costs mana. Your Spirit regeneration returns when it reaches the end.") })
param({ key = "paramLength", kind = "range", label = tr("Gauge length"), min = 100, max = 200, step = 5, format = percent,
    text = tr("Set the length of each gauge.") })
param({ key = "paramGap", kind = "range", label = tr("Gauge gap"), min = 0, max = 80, step = 1, format = pixels,
    text = tr("XIV+: Set the gap between the gauges, in UI units. XIV uses 0.") })
param({ key = "paramFade", kind = "choice", label = tr("Fade out of fights"),
    text = tr("XIV+: Fade the bar while you are out of combat. It returns at once when a fight starts."),
    values = {
        { value = "never", label = tr("Off"), text = tr("Never fade the bar, as in XIV.") },
        { value = "idle", label = tr("Out of fights"), text = tr("Fade the bar whenever you are out of combat.") },
        { value = "full", label = tr("At full HP and MP"), text = tr("Fade the bar out of combat once your HP and MP are both full. It returns as soon as either drops.") },
    } })
param({ key = "paramFaded", kind = "range", label = tr("Faded transparency"), min = 5, max = 100, step = 5, format = plain,
    needs = needsAll(needsParam, function()
        if xiv.setting("paramFade") == "never" then
            return tr("Change Fade out of fights from Off to use this setting.")
        end
        return nil
    end),
    text = tr("Set how transparent the bar gets when it fades. At 100, it is invisible. This adds to the bar's Transparency under HUD Layout.") })
placeRows(param, { tab = "hudCharacter", apply = paramChanged }, "param", tr("the HP and MP bar"), 10, 2)
param({ key = "paramScale", tab = "hudCharacter", kind = "range", label = tr("Element Size"), min = 50, max = 200, step = 5,
    format = percent, text = tr("Set the size of the bar.") })
param({ key = "paramAlpha", tab = "hudCharacter", kind = "range", label = tr("Transparency"), min = 0, max = 100, step = 1,
    format = plain, text = tr("Set how transparent the bar is. At 100, it is invisible.") })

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
    text = tr("Choose how your class, level and EXP appear. The XIV Forever bar replaces the default XP and reputation bars."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Show the XIV Forever EXP bar.") },
        { value = "game", label = tr("Default"), text = tr("Leave your XP bar as it is.") },
    } })
exp({ key = "expText", kind = "toggle", label = tr("Class, level and EXP"), text = tr("Show the line of text under the bar.") })
exp({ key = "expRested", kind = "toggle", label = tr("Rested bonus"),
    text = tr("Show your rested bonus as a teal stretch past your EXP.") })
exp({ key = "expGains", kind = "toggle", label = tr("EXP gains"),
    text = tr("XIV+: Light up each EXP gain for a moment before the fill grows into it.") })
exp({ key = "expQuests", kind = "toggle", label = tr("Finished quests"),
    text = tr("XIV+: Show the EXP from finished quests you have not turned in, as a gold stretch past your EXP.") })
exp({ key = "expRepFlash", kind = "toggle", label = tr("Reputation gains"),
    text = tr("XIV+: Show the faction's name and your standing on the bar for 4 seconds when you gain reputation.") })
exp({ key = "expAtMax", kind = "choice", label = tr("At max level"), text = tr("Choose what the bar does once you cannot earn more EXP."),
    values = {
        { value = "show", label = tr("Show"), text = tr("Show an empty bar that reads EXP -/-, as in XIV.") },
        { value = "hide", label = tr("Hide"), text = tr("Hide the bar.") },
    } })
exp({ key = "expLength", kind = "range", label = tr("Bar length"), min = 50, max = 200, step = 5, format = percent,
    text = tr("Set the length of the bar.") })
placeRows(exp, { tab = "hudCharacter", apply = expChanged }, "exp", tr("the EXP bar"), 10, 2)
exp({ key = "expScale", tab = "hudCharacter", kind = "range", label = tr("Element Size"), min = 50, max = 200, step = 5,
    format = percent, text = tr("Set the size of the bar.") })
exp({ key = "expAlpha", tab = "hudCharacter", kind = "range", label = tr("Transparency"), min = 0, max = 100, step = 1,
    format = plain, text = tr("Set how transparent the bar is. At 100, it is invisible.") })

local function restedChanged()
    xiv.Rested.refresh()
end

local function restedShow()
    xiv.Rested.preview()
end

local RESTED_TIP = tr(" It appears for a few seconds when you change this.")

add({ key = "restedMoon", tab = "params", section = "Rested marker", kind = "toggle", label = tr("Rested moon"),
    apply = restedChanged,
    text = tr("Show a crescent moon while you rest in an inn or city.") })
add({ key = "restedSize", tab = "hudCharacter", section = "Rested marker", kind = "range", label = tr("Element Size"), min = 50,
    max = 200, step = 5, format = percent, apply = restedShow,
    text = tr("Set the size of the moon. The EXP bar's Element Size also scales it.") .. RESTED_TIP })
local function restedOnBar()
    if xiv.setting("expBar") == "ffxiv" then
        return tr("Set EXP bar to Default to use this setting. The moon sits at the EXP bar's right end.")
    end
    return nil
end

placeRows(add, { tab = "hudCharacter", section = "Rested marker", apply = restedShow, needs = restedOnBar, tip = RESTED_TIP },
    "rested", tr("the moon"), 10, 10)

add({ key = "mapReplace", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Map"),
    needs = xiv.MapCommand.needs, apply = function() xiv.MapCommand.apply() end,
    text = tr("Use XIV Forever's map in place of WoW's. Open it with the map key, or with Map in the main menu or the minimap's menu.") })
add({ key = "minimapPaper", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Minimap"),
    needs = xiv.MapCommand.needs, apply = function() xiv.Minimap.refresh() end,
    text = tr("Use XIV Forever's minimap in place of WoW's. It moves in closer in caves and buildings.") })
add({ key = "minimapGame", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Minimap in dungeons"),
    needs = function()
        if not xiv.setting("minimapPaper") then
            return tr("Turn on Minimap to use this setting.")
        end
        return nil
    end,
    text = tr("Show the ground around you in the gold ring where the zone's map cannot follow you, such as in dungeons. When this is off, WoW's minimap returns there.") })
add({ key = "minimapZoom", tab = "appearance", section = "Map Settings", kind = "range", label = tr("Zoom"), min = 50, max = 300,
    step = 5, format = percent, apply = function() xiv.Minimap.refresh() end,
    text = tr("Set how close the minimap shows the ground. The mouse wheel and the + and − buttons also change it. The zoom stops at about 240% outdoors, and at about 125% in some cities.") })
add({ key = "minimapScale", tab = "appearance", section = "Map Settings", kind = "range", label = tr("Minimap size"), min = 50,
    max = 150, step = 5, format = percent, apply = function() xiv.Minimap.refresh() end,
    text = tr("Set the size of the minimap, its buttons and its coordinates. 100% matches WoW's minimap. The Duty List moves down to make room.") })
add({ key = "minimapQuests", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Quests on the minimap"),
    apply = function() xiv.Minimap.refresh() end,
    text = tr("Show your quests on the minimap. An orange arrow at the ring points to each quest on your Duty List that is farther away.") })
add({ key = "minimapAreas", tab = "appearance", section = "Map Settings", kind = "choice", label = tr("Quest areas on the minimap"),
    apply = function() xiv.Minimap.refresh() end,
    text = tr("Choose which quest areas the minimap shades."),
    values = {
        { value = "off", label = tr("Off"), text = tr("Shade quest areas only on the map.") },
        { value = "picked", label = tr("Picked quest"), text = tr("Shade the quest you last selected on the map or focused on the Duty List, in blue.") },
        { value = "tracked", label = tr("Tracked quests"), text = tr("Shade that quest in blue, and the quests on your Duty List in orange.") },
        { value = "all", label = tr("All quests"), text = tr("Shade that quest in blue, and every other quest in orange.") },
    } })
add({ key = "minimapOffers", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("New quests on the minimap"),
    apply = function() xiv.Minimap.refresh() end,
    needs = function()
        if not xiv.QuestMarks.db then
            return tr("Install the QuestieDB addon to use this setting.")
        end
        return nil
    end,
    text = tr("Show people near you who have a quest you can take on the minimap.") })
add({ key = "minimapIcons", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Cog menu icons"),
    text = tr("XIV+: Show an icon beside each line of the minimap's cog menu.") })
add({ key = "mapScale", tab = "appearance", section = "Map Settings", kind = "range", label = tr("Map size"), min = 50,
    max = 150, step = 5, format = percent, apply = function() xiv.MapWindow.relayout() end,
    text = tr("Set the size of the map and the Journal beside it. The map shrinks to fit when your screen has no room. The gold corner of the map also changes its size.") })
add({ id = "mapCenter", tab = "appearance", section = "Map Settings", kind = "action", label = tr("Map position"), button = xiv.sense("Center", "action"),
    run = function()
        xiv.store("mapX", 0)
        xiv.store("mapY", 0)
        xiv.MapWindow.relayout()
    end,
    text = tr("Put the map back in the middle of your screen. Drag the strip along its top, or the Journal's title, to move it.") })
add({ key = "mapIcons", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Map icons"),
    apply = function() xiv.MapWindow.applyTools() end,
    text = tr("Show quests, quest areas, services and entrances on the map. The eye button on the map's left does the same.") })
add({ key = "mapAreas", tab = "appearance", section = "Map Settings", kind = "choice", label = tr("Quest areas"),
    apply = function() xiv.MapWindow.applyTools() end,
    text = tr("Choose which quest areas the map shades."),
    values = {
        { value = "picked", label = tr("Under the cursor"), text = tr("Shade only the quest under your cursor, in blue. With no quest under it, the map shades the one you last selected.") },
        { value = "tracked", label = tr("Tracked quests too"), text = tr("Shade that quest in blue, and the quests on your Duty List in orange. Tick a quest in the Journal to add it.") },
        { value = "all", label = tr("All quests too"), text = tr("Shade that quest in blue, and every other quest in orange.") },
        { value = "off", label = tr("Off"), text = tr("Shade no areas. The quest markers stay.") },
    } })
add({ key = "mapShapes", tab = "appearance", section = "Map Settings", kind = "choice", label = tr("Area shapes"),
    apply = function()
        xiv.QuestAreas.forget()
        xiv.MapWindow.applyTools()
        xiv.Minimap.refresh()
    end,
    needs = function()
        if not xiv.QuestMarks.db then
            return tr("Install the QuestieDB addon to use this setting.")
        end
        return nil
    end,
    text = tr("Choose how the map and the minimap draw a quest's area."),
    values = {
        { value = "spawns", label = tr("Around the spots"), text = tr("XIV+: Draw the area around every spot QuestieDB knows for what is left to do. Other quests use WoW's area.") },
        { value = "game", label = tr("The game's"), text = tr("Draw the area from WoW's map, with rounded corners.") },
    } })
add({ key = "mapOffers", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Quests you can take"),
    apply = function() xiv.MapWindow.applyTools() end,
    needs = function()
        if not xiv.setting("mapIcons") then
            return tr("Turn on Map icons to use this setting.")
        elseif not xiv.QuestMarks.db then
            return tr("Install the QuestieDB addon to use this setting.")
        end
        return nil
    end,
    text = tr("Show everyone in the zone who has a quest for your level, class and race. Point at a marker to see the quests. Click it, or press A on it, to head there.") })
add({ key = "mapServices", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Services"),
    apply = function() xiv.MapWindow.applyTools() end,
    needs = function()
        if not xiv.setting("mapIcons") then
            return tr("Turn on Map icons to use this setting.")
        elseif not xiv.QuestMarks.db then
            return tr("Install the QuestieDB addon to use this setting.")
        end
        return nil
    end,
    text = tr("Show flight masters, inns, banks, auctioneers, battlemasters and repairs. Services that stand close together share one icon until you zoom in.") })
add({ key = "mapDungeons", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Dungeon entrances"),
    apply = function() xiv.MapWindow.applyTools() end,
    needs = function()
        return not xiv.setting("mapIcons") and tr("Turn on Map icons to use this setting.") or nil
    end,
    text = tr("Show the entrance and name of each dungeon and raid. Click the name, or use the marker's menu, to open the map inside. A few newer ones appear after your first visit.") })
add({ key = "mapCaves", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Caves and mines"),
    apply = function() xiv.MapWindow.applyTools() end,
    needs = function()
        return not xiv.setting("mapIcons") and tr("Turn on Map icons to use this setting.") or nil
    end,
    text = tr("Show the entrances of caves, mines and crypts when you zoom in. Click one, or press A on it, to head there.") })
add({ key = "mapPartyClass", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Party in class colors"),
    apply = function() xiv.MapParty.gather() end,
    text = tr("XIV+: Show each party member in their class color. When this is off, the maps use XIV's colors.") })
add({ key = "minimapPartyDots", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("The game's party dots"),
    apply = function() xiv.MapParty.gather() end,
    needs = function()
        if not xiv.setting("minimapPaper") then
            return tr("Turn on Minimap to use this setting.")
        end
        return nil
    end,
    text = tr("XIV+: Show party members on the minimap as WoW's dots. An arrow at the ring still points to anyone farther away.") })
add({ key = "mapRoute", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("PathLab's route"),
    apply = function() xiv.MapRoute.redraw() end,
    needs = function()
        if not xiv.Route.available() then
            return tr("Install the PathLab addon to use this setting.")
        end
        return nil
    end,
    text = tr("XIV+: Draw PathLab's route to the focused quest on the map and the minimap. The line is faint where you ride a flight or a ship. Choose Show the Way in a quest's menu to focus that quest.") })
add({ key = "mapRouteButtons", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("PathLab's buttons"),
    apply = function() xiv.Route.placeButtons() end,
    needs = function()
        if not xiv.Route.available() then
            return tr("Install the PathLab addon to use this setting.")
        end
        return nil
    end,
    text = tr("Show PathLab's own buttons and notes beside the minimap.") })
add({ key = "mapOpen", tab = "appearance", section = "Map Settings", kind = "choice", label = tr("Opens on"),
    text = tr("Choose what the map shows when you open it."),
    values = {
        { value = "you", label = xiv.sense("You", "map"), text = tr("Show the area around you up close.") },
        { value = "last", label = tr("Last view"), text = tr("Show the place where you left it, or your position once you are in another zone.") },
        { value = "zone", label = tr("Whole zone"), text = tr("Show all of your current zone.") },
    } })
add({ key = "mapHints", tab = "appearance", section = "Map Settings", kind = "choice", label = tr("Button hints"),
    apply = function() xiv.MapWindow.redrawHints() end,
    text = tr("Choose which controller buttons the map lists below it."),
    values = {
        { value = "short", label = tr("Short"), text = tr("XIV+: Show only the buttons for what is under the crosshair. Hold L1 to see the rest.") },
        { value = "all", label = tr("All"), text = tr("Always show every button the map uses.") },
    } })
add({ key = "mapBeyond", tab = "appearance", section = "Map Settings", kind = "choice", label = tr("Neighboring zones"),
    apply = function() xiv.MapWindow.reframe() end,
    text = tr("Choose what the map shows past the edge of the zone. Scroll into another zone to switch the map to it."),
    values = {
        { value = "fade", label = tr("Fade in"), text = tr("XIV+: Show neighboring zones faintly, and in full as you zoom in.") },
        { value = "show", label = tr("Always drawn"), text = tr("XIV+: Show neighboring zones in full at any zoom.") },
        { value = "hide", label = tr("Blank paper"), text = tr("Show only the zone you are looking at, with its border and its exits.") },
    } })
add({ key = "mapLand", tab = "appearance", section = "Map Settings", kind = "choice", label = tr("Land colors"),
    apply = function() xiv.MapWindow.reframe() end,
    text = tr("Choose how the map and the minimap color the ground you can walk on."),
    values = {
        { value = "full", label = tr("Full"), text = tr("Use XIV's colors for each kind of ground, such as yellow grass, warm sand and lavender snow.") },
        { value = "soft", label = tr("Soft"), text = tr("Use the same colors at about half strength.") },
        { value = "even", label = tr("Even"), text = tr("Use one pale yellow everywhere.") },
    } })
add({ key = "mapRooms", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Rooms in buildings"),
    apply = function() xiv.MapFloors.refresh() end,
    text = tr("XIV+: Show the rooms inside buildings when you zoom in close. The building you are in shows your floor. Caves always show while you are in one.") })
add({ key = "mapNames", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Show place names"),
    apply = function() xiv.MapWindow.applyTools() end,
    text = tr("Show the names of places and exits on the map. The T button on the map's left does the same.") })
add({ key = "mapLock", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Keep the map open"),
    apply = function() xiv.MapWindow.applyTools() end,
    text = tr("Keep the map open when you press Escape or B. B gives the controller back to your character, and HUD Select returns to the map. The padlock on the map's left does the same.") })
add({ key = "mapPlaceSize", tab = "appearance", section = "Map Settings", kind = "range", label = tr("Place names"), min = 50,
    max = 200, step = 5, format = percent, apply = function() xiv.MapWindow.restyle() end,
    text = tr("Set the size of the area names on the map.") })
add({ key = "mapExitSize", tab = "appearance", section = "Map Settings", kind = "range", label = tr("Exit names"), min = 50,
    max = 200, step = 5, format = percent, apply = function() xiv.MapWindow.restyle() end,
    text = tr("Set the size of the zone names beside the map's exit arrows.") })
add({ key = "mapAllNames", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Name every area"),
    apply = function() xiv.MapWindow.restyle() end,
    text = tr("Show every area's name at any zoom, where it fits. When this is off, the names of smaller areas appear as you zoom in.") })
add({ key = "mapTitle", tab = "appearance", section = "Map Settings", kind = "choice", label = tr("Title letters"),
    apply = function() xiv.MapWindow.retitle() end,
    text = tr("Choose the letters on the map's title ribbon."),
    values = {
        { value = "eorzean", label = tr("Eorzean"), text = tr("Write the zone's name in the Eorzean script. Languages without Latin letters use plain letters.") },
        { value = "plain", label = tr("Plain"), text = tr("Write the zone's name in plain letters.") },
    } })
add({ key = "mapLog", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Journal beside the map"),
    apply = function() xiv.MapWindow.relayout() end,
    text = tr("XIV+: Show the Journal's quest list inside the map's frame. Select a quest to see where it is and what is left to do, and tick its box to track it. With a controller, use the D-pad to move through it.") })
add({ key = "mapLogSide", tab = "appearance", section = "Map Settings", kind = "choice", label = tr("Journal side"),
    apply = function() xiv.MapWindow.relayout() end,
    needs = function()
        if not xiv.setting("mapLog") then
            return tr("Turn on Journal beside the map to use this setting.")
        end
        return nil
    end,
    text = tr("Choose the side of the map where the Journal appears."),
    values = {
        { value = "right", label = tr("Right"), text = tr("Place the Journal on the right.") },
        { value = "left", label = tr("Left"), text = tr("Place the Journal on the left.") },
    } })
add({ key = "mapDetails", tab = "appearance", section = "Map Settings", kind = "choice", label = tr("Quest details"),
    apply = function() xiv.MapWindow.relayout() end,
    text = tr("XIV+: Choose where the selected quest's objectives, rewards and story appear. With a controller, press right on the D-pad to enter them, scroll with the right stick and leave with B."),
    values = {
        { value = "page", label = tr("Over the list"), text = tr("Show the quest's page in place of the Journal when you select a quest. Back returns to the list. With Journal beside the map off, the page opens over the map.") },
        { value = "below", label = tr("Under the list"), text = tr("Show the quest's page in the empty space under the Journal's quests. With Journal beside the map off, the page opens over the map.") },
        { value = "beside", label = tr("Next to the list"), text = tr("Show the quest's page over the map, next to the Journal.") },
        { value = "off", label = tr("Off"), text = tr("Show only the quest's steps, under its name in the Journal.") },
    } })
add({ key = "mapFly", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Fly to places"),
    text = tr("XIV+: Move the map in one smooth arc when you select a quest or another zone, instead of jumping.") })
add({ key = "mapFlySpeed", tab = "appearance", section = "Map Settings", kind = "range", label = tr("Flight speed"), min = 50,
    max = 200, step = 10, format = percent,
    needs = function()
        if not xiv.setting("mapFly") then
            return tr("Turn on Fly to places to use this setting.")
        end
        return nil
    end,
    text = tr("Set how fast the map flies. Far places take longer, up to about two and a half seconds.") })
add({ key = "mapMoveFade", tab = "appearance", section = "Map Settings", kind = "range", label = tr("Fade while moving"), min = 0,
    max = 100, step = 5, format = percent,
    text = tr("Set how transparent the map turns while you move. The starburst button on the map's left turns this on and off.") })
add({ key = "mapFightHide", tab = "appearance", section = "Map Settings", kind = "toggle", label = tr("Hide during fights"),
    text = tr("Hide the map when a fight starts, and show it again when the fight ends. You can still open it during the fight.") })
add({ key = "serverBar", tab = "appearance", section = "Server Info Bar", kind = "toggle", label = tr("Server info bar"),
    apply = function() xiv.ServerInfo.apply() end,
    text = tr("Show your ruleset, unread mail, connection and the time above the minimap.") })
add({ key = "serverScale", tab = "appearance", section = "Server Info Bar", kind = "range", label = tr("Size"), min = 50,
    max = 150, step = 5, format = percent, apply = function() xiv.ServerInfo.apply() end,
    needs = function()
        if not xiv.setting("serverBar") then
            return tr("Turn on Server info bar to use this setting.")
        end
        return nil
    end,
    text = tr("Set the size of the server info bar.") })
add({ key = "serverClock", tab = "appearance", section = "Server Info Bar", kind = "choice", label = tr("Time shown"),
    apply = function() xiv.ServerInfo.apply() end,
    needs = function()
        if not xiv.setting("serverBar") then
            return tr("Turn on Server info bar to use this setting.")
        end
        return nil
    end,
    text = tr("Choose which clocks the server info bar shows."),
    values = {
        { value = "local", label = tr("Local time"), text = tr("Show your computer's clock, marked LT.") },
        { value = "server", label = tr("Server time"), text = tr("Show the server's clock, marked ST. Day and night in the game follow it.") },
        { value = "both", label = tr("Both"), text = tr("Show local time, then server time.") },
    } })
add({ key = "serverClock24", tab = "appearance", section = "Server Info Bar", kind = "toggle", label = tr("24-hour clock"),
    apply = function() xiv.ServerInfo.apply() end,
    needs = function()
        if not xiv.setting("serverBar") then
            return tr("Turn on Server info bar to use this setting.")
        end
        return nil
    end,
    text = tr("Show 16:20 instead of 4:20 p.m.") })
add({ key = "serverPing", tab = "appearance", section = "Server Info Bar", kind = "toggle", label = tr("Latency in numbers"),
    apply = function() xiv.ServerInfo.apply() end,
    needs = function()
        if not xiv.setting("serverBar") then
            return tr("Turn on Server info bar to use this setting.")
        end
        return nil
    end,
    text = tr("XIV+: Show your latency in milliseconds beside the connection bars.") })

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

local CAST_TIP = tr(" A sample cast plays when you change this.")

add({ key = "castBar", tab = "combat", section = "Cast bar", kind = "choice", label = tr("Cast bar"),
    apply = castBarChanged,
    text = withNote("CastBar", tr("Choose how your casts appear.")),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Show the XIV Forever cast bar.") },
        { value = "game", label = tr("Default"), text = tr("Leave your cast bar as it is.") },
    } })
cast({ key = "castBarIcon", kind = "toggle", label = tr("Spell icon"), text = tr("Show the spell's icon left of the bar.") })
cast({ key = "castBarName", kind = "toggle", label = tr("Spell name"), text = tr("Show the spell's name above the bar.") })
cast({ key = "castBarLabel", kind = "toggle", label = tr("CASTING"), text = tr("Show the CASTING label under the left end of the bar.") })
cast({ key = "castBarTimer", kind = "toggle", label = tr("Time left"), text = tr("Show the time left under the right end of the bar.") })
cast({ key = "castBarInterrupt", kind = "toggle", label = tr("INTERRUPTED"),
    text = tr("Flash INTERRUPTED when something interrupts your cast.") })
cast({ key = "castBarColor", kind = "choice", label = tr("Bar color"), swatches = true, picker = true, values = classColors("CastBar", "FILL_COLOR", tr("Use XIV's pink.")),
    text = tr("Choose the color of the bar.") .. SOFTENED })
cast({ key = "castBarLength", kind = "range", label = tr("Bar length"), min = 100, max = 250, step = 5, format = percent,
    text = tr("Set the length of the bar. The time left stays at its right end.") })
placeRows(cast, { tab = "hudCharacter", apply = castBarShow, tip = CAST_TIP }, "castBar", tr("the cast bar"), 10, 10)
cast({ key = "castBarScale", tab = "hudCharacter", kind = "range", label = tr("Element Size"), min = 50, max = 200, step = 5,
    format = percent, apply = castBarShow, text = tr("Set the size of the bar.") .. CAST_TIP })
cast({ key = "castBarAlpha", tab = "hudCharacter", kind = "range", label = tr("Transparency"), min = 0, max = 100, step = 1,
    format = plain, apply = castBarShow, text = tr("Set how transparent the bar is. At 100, it is invisible.") .. CAST_TIP })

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

    local JOB_TIP = tr(" It appears for a few seconds when you change this.")

    local function comboSoundPreview(value)
        xiv.Sounds.preview(xiv.JobGauge.chimeKey(value))
    end

    local function comboAlignOnPlate()
        if xiv.setting("comboPlateLook") == xiv.JobGauge.LIMIT then
            return tr("Choose a Look other than Limit Break bar to use this setting. That bar always spans the gauge.")
        end
        return nil
    end

    local function plainLook(key)
        return function()
            if xiv.setting(key) ~= xiv.JobGauge.PLAIN then
                return tr("Set Look to Plain bar to use this setting.")
            end
            return nil
        end
    end

    local COMBO_PIPS = {
        { value = "pips", label = tr("Same as Pips"), text = tr("Use the shape from the Pips setting.") },
        { value = "chevron", label = tr("Chevrons"), text = tr("Use Monk's gold chevrons.") },
        { value = "diamond", label = tr("Diamonds"), text = tr("Use Ninja's gold diamonds.") },
        { value = "circle", label = tr("Circles"), text = tr("Use glass orbs in gold rings, from Monk's Beast Chakra gauge.") },
    }

    local COMBO_BARS = {
        { value = "limit", label = tr("Limit Break bar"),
            text = tr("Use a Limit Break bar split in five, as wide as the HP gauge above it. Lit cells pulse, and the bar flashes white as you spend points.") },
        { value = "plain", label = tr("Plain bar"),
            text = tr("Use a plain bar split in five, in the style's color. Width sets how much of the HP gauge it spans. Lit cells pulse, and the bar flashes white as you spend points.") },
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

    local COMBO_SIZE = tr(" With pips, 100% is the simple gauge's size. With Limit Break bar, this sets the height. With Plain bar, this sets the thickness.")

    local COMBO_SOUNDS = {
        { value = "none", label = tr("Silent") },
        { value = "gaugeChime", label = tr("Gauge Chime"), text = tr("Play the older job gauge chime.") },
        { value = "gaugeFull", label = tr("Gauge Full"), text = tr("Play the newer chime of a full job gauge.") },
        { value = "lbCharged", label = tr("Limit Break Charged"), text = tr("Play the sound of a filled Limit Break bar.") },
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
            return tr("Set By the TP gauge to Under or Right to use this setting.")
        end
        return nil
    end

    job({ key = "jobGauge", kind = "toggle", label = tr("Job gauge"), needs = comboClass, apply = jobGaugeChanged,
        text = tr("Show your combo points as a job gauge. Rogues always see it, and druids see it in cat form.") })
    job({ key = "jobGaugeStyle", kind = "choice", label = tr("Style"), needs = comboClass,
        text = tr("Choose which job's gauge shows your combo points. This also sets the color of the pips and of the points elsewhere.") .. JOB_TIP,
        values = {
            { value = "class", label = tr("By class"), text = tr("Use Ninja's kunai for rogues and Monk's chakra for druids.") },
            { value = "monk", label = tr("Monk"), text = tr("Use five chakra orbs in a tiger's head. Simple mode uses yellow pips.") },
            { value = "ninja", label = tr("Ninja"), text = tr("Use five kunai over a purple swirl. Simple mode uses purple pips.") },
        } })
    job({ key = "jobGaugeMode", kind = "choice", label = tr("Display"), text = tr("Choose how the job gauge looks.") .. JOB_TIP,
        values = {
            { value = "normal", label = tr("Normal"), text = tr("Show the job's full gauge art.") },
            { value = "simple", label = tr("Simple"), text = tr("Show a plain row of pips.") },
        } })
    job({ key = "jobGaugePips", kind = "choice", label = tr("Pips"), needs = comboClass,
        text = tr("Choose the shape of the pips in simple mode, and wherever Look is set to Same as Pips.") .. JOB_TIP,
        values = {
            { value = "style", label = tr("By style"), text = tr("Use chevrons for Monk and diamonds for Ninja.") },
            { value = "chevron", label = tr("Chevrons"), text = tr("Use Monk's gold chevrons.") },
            { value = "diamond", label = tr("Diamonds"), text = tr("Use Ninja's gold diamonds.") },
            { value = "circle", label = tr("Circles"), text = tr("XIV+: Use glass orbs in gold rings, from Monk's Beast Chakra gauge.") },
        } })
    job({ key = "comboSound", kind = "choice", label = tr("Sound at 5 points"), needs = comboClass, apply = comboSoundPreview,
        preview = comboSoundPreview, picker = true,
        text = tr("Choose the sound for reaching 5 combo points. Turn on Sounds under Sound Settings to hear it."),
        values = comboSounds({ value = "style", label = tr("By style"),
            text = tr("Play Monk's chime for the Monk style. The Ninja style stays silent, as in XIV.") }) })
    job({ key = "comboPointSound", kind = "choice", label = tr("Sound per point"), needs = comboClass, apply = soundPreview,
        preview = soundPreview, picker = true,
        text = tr("XIV+: Choose the sound for each combo point you gain. At 5 points, Sound at 5 points plays instead unless it is Silent."),
        values = comboSounds() })

    local onTargetBar = needsAll(comboClass, offUnless("comboTarget", tr("On the target bar")))
    job({ key = "comboTarget", section = "Target bar points", kind = "toggle", label = tr("On the target bar"),
        apply = jobGaugeChanged, needs = needsAll(comboClass, offWhileDefault("targetBar", tr("Target bar"))),
        text = tr("XIV+: Show your combo points under the target bar's HP gauge. The target's statuses move down to make room.") })
    job({ key = "comboTargetLook", section = "Target bar points", kind = "choice", label = tr("Look"), apply = jobGaugeChanged,
        needs = onTargetBar, text = tr("XIV+: Choose how the points under the target bar look."), values = comboLooks(true) })
    job({ key = "comboTargetSize", section = "Target bar points", kind = "range", label = tr("Size"), min = 25, max = 150,
        step = 5, format = percent, apply = jobGaugeChanged, needs = onTargetBar,
        text = tr("XIV+: Set the size of the points under the target bar.") .. COMBO_SIZE })
    job({ key = "comboTargetGap", section = "Target bar points", kind = "range", label = tr("Gap"), min = 0, max = 20, step = 1,
        format = pixels, apply = jobGaugeChanged, needs = onTargetBar,
        text = tr("XIV+: Set the gap between the target bar's HP gauge and the points.") })
    job({ key = "comboTargetWidth", section = "Target bar points", kind = "range", label = tr("Width"), min = 20, max = 100,
        step = 5, format = percent, apply = jobGaugeChanged, needs = needsAll(onTargetBar, plainLook("comboTargetLook")),
        text = tr("XIV+: Set how much of the target bar's HP gauge the Plain bar spans, from its left end. 100% is the whole gauge.") })

    local onNameplate = needsAll(comboClass, offUnless("comboPlate", tr("On the nameplate")))
    job({ key = "comboPlate", section = "Nameplate points", kind = "toggle", label = tr("On the nameplate"),
        apply = jobGaugeChanged, needs = needsAll(comboClass, offWhileDefault("nameplates", tr("Nameplates"))),
        text = tr("XIV+: Show your combo points under the HP gauge on your target's nameplate.") })
    job({ key = "comboPlateLook", section = "Nameplate points", kind = "choice", label = tr("Look"), apply = jobGaugeChanged,
        needs = onNameplate, text = tr("XIV+: Choose how the points on the nameplate look."), values = comboLooks(true) })
    job({ key = "comboPlateSize", section = "Nameplate points", kind = "range", label = tr("Size"), min = 25, max = 150,
        step = 5, format = percent, apply = jobGaugeChanged, needs = onNameplate,
        text = tr("XIV+: Set the size of the points on the nameplate.") .. COMBO_SIZE })
    job({ key = "comboPlateGap", section = "Nameplate points", kind = "range", label = tr("Gap"), min = 0, max = 20, step = 1,
        format = pixels, apply = jobGaugeChanged, needs = onNameplate,
        text = tr("XIV+: Set the gap between the nameplate's HP gauge and the points.") })
    job({ key = "comboPlateWidth", section = "Nameplate points", kind = "range", label = tr("Width"), min = 20, max = 100,
        step = 5, format = percent, apply = jobGaugeChanged, needs = needsAll(onNameplate, plainLook("comboPlateLook")),
        text = tr("XIV+: Set how much of the nameplate's HP gauge the Plain bar spans. 100% is the whole gauge. Alignment sets the end it starts from.") })
    job({ key = "comboPlateAlign", section = "Nameplate points", kind = "choice", label = tr("Alignment"),
        apply = jobGaugeChanged, needs = needsAll(onNameplate, comboAlignOnPlate),
        text = tr("XIV+: Choose where the points sit under the nameplate's HP gauge."),
        values = {
            { value = "left", label = tr("Left"), text = tr("Align the points with the left end of the gauge.") },
            { value = "center", label = tr("Center"), text = tr("Center the points under the gauge.") },
            { value = "right", label = tr("Right"), text = tr("Align the points with the right end of the gauge.") },
        } })

    job({ key = "comboParam", section = "TP gauge points", kind = "choice", label = tr("By the TP gauge"),
        apply = jobGaugeChanged, needs = needsAll(comboClass, offWhileDefault("paramBar", tr("HP and MP bar"))),
        text = tr("XIV+: Show a row of pips by your TP gauge."),
        values = {
            { value = "off", label = tr("Off"), text = tr("Show no pips by the TP gauge.") },
            { value = "under", label = tr("Under"), text = tr("Place the pips under the gauge, after the TP label. The number moves to the gauge's right end.") },
            { value = "right", label = tr("Right"), text = tr("Place the pips past the right end of the gauge.") },
        } })
    job({ key = "comboParamLook", section = "TP gauge points", kind = "choice", label = tr("Look"), apply = jobGaugeChanged,
        needs = needsAll(comboClass, comboParamOn), text = tr("XIV+: Choose the shape of the pips by the TP gauge."),
        values = comboLooks(false) })
    job({ key = "comboParamSize", section = "TP gauge points", kind = "range", label = tr("Size"), min = 25, max = 150,
        step = 5, format = percent, apply = jobGaugeChanged, needs = needsAll(comboClass, comboParamOn),
        text = tr("XIV+: Set the size of the pips by the TP gauge. 100% is the simple gauge's size.") })
    placeRows(job, { tab = "hudCharacter", apply = jobGaugeShow, tip = JOB_TIP }, "jobGauge", tr("the job gauge"), 10, 10)
    job({ key = "jobGaugeScale", tab = "hudCharacter", kind = "range", label = tr("Element Size"), min = 50, max = 200, step = 5,
        format = percent, text = tr("Set the size of the gauge.") .. JOB_TIP })
    job({ key = "jobGaugeAlpha", tab = "hudCharacter", kind = "range", label = tr("Transparency"), min = 0, max = 100, step = 1,
        format = plain, text = tr("Set how transparent the gauge is. At 100, it is invisible.") .. JOB_TIP })
end

add({ key = "windowCursor", tab = "appearance", section = "Windows", kind = "choice", label = tr("Window cursor"),
    sample = cursorSample, apply = function()
        xiv.WindowCursor.paint()
    end,
    text = tr("Choose the cursor you move with the D-pad in windows and menus."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Use a pointing hand that makes a sound as it moves.") },
        { value = "game", label = tr("Default"), text = tr("Use the default arrow, without a sound.") },
    } })
add({ key = "contextMenus", tab = "appearance", section = "Windows", kind = "choice", label = tr("Context menus"),
    text = tr("Choose the look of the menus for targets, party members, names in chat, the minimap and drop-down lists. The change applies to the next menu you open."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Use XIV's grey menu, with a dark band on the current entry.") },
        { value = "game", label = tr("Default"), text = tr("Use WoW's menus.") },
    } })
add({ key = "bags", tab = "appearance", section = "Windows", kind = "choice", label = tr("Bags"),
    needs = function() return xiv.Inventory.needs() end,
    text = tr("Choose the look of your bags. The change applies after /reload."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Use one dark window with a tab for each bag. LB and RB change tabs.") },
        { value = "game", label = tr("Default"), text = tr("Use WoW's bags.") },
    } })
add({ key = "bagsLayout", tab = "appearance", section = "Windows", kind = "choice", label = tr("Bag layout"),
    needs = function() return xiv.Inventory.needsBags() end, apply = function() xiv.Inventory.apply() end,
    text = tr("Choose how much of your bags shows at once."),
    values = {
        { value = "all", label = tr("All bags"), text = tr("Show every slot, ten across. Press X on a tab to fold that bag away.") },
        { value = "two", label = tr("Two bags"), text = tr("Show two bags side by side. The tabs turn the page.") },
        { value = "one", label = tr("One bag"), text = tr("Show one bag in a narrow window. The tabs turn the page.") },
    } })
add({ key = "bagsAt", tab = "appearance", section = "Windows", kind = "choice", label = tr("Bags: Anchor"), values = L.POINTS,
    needs = function() return xiv.Inventory.needsBags() end, apply = function() xiv.Inventory.apply() end,
    text = tr("Choose the point of the screen that the bags are measured from.") })
add({ key = "bagsX", tab = "appearance", section = "Windows", kind = "range", label = tr("Bags: Horizontal"),
    range = L.range("bags", 1, 10), step = 10, format = pixels, needs = function() return xiv.Inventory.needsBags() end,
    apply = function() xiv.Inventory.apply() end,
    text = tr("Set the distance to the right of the anchor point, in UI units (pixels at 1080p). Use a negative number to move left.") })
add({ key = "bagsY", tab = "appearance", section = "Windows", kind = "range", label = tr("Bags: Vertical"),
    range = L.range("bags", 2, 10), step = 10, format = pixels, needs = function() return xiv.Inventory.needsBags() end,
    apply = function() xiv.Inventory.apply() end,
    text = tr("Set the distance up from the anchor point, in UI units (pixels at 1080p). Use a negative number to move down.") })
add({ key = "bagsScale", tab = "appearance", section = "Windows", kind = "range", label = tr("Bags: Size"), min = 50, max = 200,
    step = 5, format = percent, needs = function() return xiv.Inventory.needsBags() end,
    apply = function() xiv.Inventory.apply() end,
    text = tr("Set the size of the bags. The window shrinks to fit your screen.") })
add({ key = "bank", tab = "appearance", section = "Windows", kind = "choice", label = tr("Bank"),
    needs = function() return xiv.Inventory.needs() end,
    text = tr("Choose the look of your bank. The change applies after /reload."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Use the same dark window as the bags, ten slots across.") },
        { value = "game", label = tr("Default"), text = tr("Use WoW's bank.") },
    } })
add({ key = "bankScale", tab = "appearance", section = "Windows", kind = "range", label = tr("Bank: Size"), min = 50, max = 200,
    step = 5, format = percent, needs = function() return xiv.Bank.needs() end,
    apply = function() xiv.Bank.apply() end,
    text = tr("Set the size of the bank. The window shrinks to fit your screen.") })
add({ key = "merchant", tab = "appearance", section = "Windows", kind = "choice", label = tr("Merchant"),
    text = tr("Choose the look of the merchant window. The change applies after /reload."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Use the same dark window as the bags. One list shows the items, their prices and how many you have.") },
        { value = "game", label = tr("Default"), text = tr("Use WoW's merchant window.") },
    } })
add({ key = "merchantScale", tab = "appearance", section = "Windows", kind = "range", label = tr("Merchant: Size"), min = 50, max = 200,
    step = 5, format = percent, needs = function() return xiv.Shop.needs() end,
    apply = function() xiv.Shop.apply() end,
    text = tr("Set the size of the merchant window. The window shrinks to fit your screen.") })
add({ key = "merchantIcons", tab = "appearance", section = "Windows", kind = "choice", label = tr("Merchant: Icons"),
    needs = function() return xiv.Shop.needs() end,
    apply = function() xiv.Shop.apply() end,
    text = tr("Choose the icons on the merchant window's buttons for repairs and junk."),
    values = {
        { value = "wow", label = tr("WoW"), text = tr("Use WoW's anvil, hammer and money bag.") },
        { value = "xiv", label = tr("XIV"), text = tr("Use XIV's wrench, hammer and gold pouch.") },
    } })
add({ key = "merchantRepairs", tab = "appearance", section = "Windows", kind = "choice", label = tr("Merchant: Repairs"),
    needs = function() return xiv.Shop.needs() end,
    apply = function() xiv.Shop.apply() end,
    text = tr("Choose how you repair gear at a merchant."),
    values = {
        { value = "window", label = tr("Window"), text = tr("Open a window that lists your damaged gear with its condition and cost. Choose one item to repair it, or Repair All for the whole list.") },
        { value = "icons", label = tr("Icons"), text = tr("XIV+: Repair everything, or one item at a time, with icons in the merchant window.") },
    } })
add({ key = "repairAsk", tab = "appearance", section = "Windows", kind = "choice", label = tr("Merchant: Ask before repairs"),
    needs = function() return xiv.Repairs.needs() end, values = function() return xiv.Repairs.asks() end,
    text = tr("Choose whether the repair window shows the cost and asks Yes or No first.") })
add({ key = "mail", tab = "appearance", section = "Windows", kind = "choice", label = tr("Mail"),
    text = tr("Choose the look of the mailbox, letters and the page where you write one. The change applies after /reload."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Use XIV's letter list, letter paper and letter editor.") },
        { value = "game", label = tr("Default"), text = tr("Use WoW's mailbox.") },
    } })
add({ key = "mailScale", tab = "appearance", section = "Windows", kind = "range", label = tr("Mail: Size"), min = 50, max = 200,
    step = 5, format = percent, needs = function() return xiv.Mail.needs() end,
    apply = function() xiv.Mail.apply() end,
    text = tr("Set the size of the mail windows. The windows shrink to fit your screen.") })
add({ key = "mailIcons", tab = "appearance", section = "Windows", kind = "choice", label = tr("Mail: Icons"),
    needs = function() return xiv.Mail.needs() end,
    apply = function() xiv.Mail.apply() end,
    text = tr("Choose the icon beside each letter in the list."),
    values = {
        { value = "xiv", label = tr("XIV"), text = tr("Show XIV's envelope, gift or coin purse. The icon turns gray once you have read the letter.") },
        { value = "wow", label = tr("WoW"), text = tr("Show the icon of the item in the letter, or WoW's envelope.") },
    } })
add({ key = "character", tab = "appearance", section = "Windows", kind = "choice", label = tr("Character"),
    text = tr("Choose the look of the window with your gear, attributes, gear sets, titles, reputation, skills and currency. The change applies after /reload."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Use XIV's Character window, with attributes on the left and your gear on the right.") },
        { value = "game", label = tr("Default"), text = tr("Use WoW's Character window.") },
    } })
add({ key = "characterScale", tab = "appearance", section = "Windows", kind = "range", label = tr("Character: Size"), min = 50, max = 200,
    step = 5, format = percent, needs = function() return xiv.Character.needs() end,
    apply = function() xiv.Character.apply() end,
    text = tr("Set the size of the Character window. The window shrinks to fit your screen.") })
add({ key = "spellbook", tab = "appearance", section = "Windows", kind = "choice", label = tr("Spellbook"),
    text = tr("Choose the look of the window with your spells, your pet's spells and your outfits. The change applies after /reload."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Use XIV's Actions & Traits window, with categories on the left and spells on the right.") },
        { value = "game", label = tr("Default"), text = tr("Use WoW's spellbook.") },
    } })
add({ key = "spellbookColumns", tab = "appearance", section = "Windows", kind = "choice", label = tr("Spellbook: Columns"),
    needs = function() return xiv.Spellbook.needs() end, apply = function() xiv.PlayerSpells.apply() end,
    text = tr("Choose how many spells sit side by side. With a controller, %1 in the spellbook's gear menu does the same.", SPELLBOOK_COMPACT_VIEW),
    values = {
        { value = "three", label = tr("Three"), text = tr("Use a window as wide as XIV's.") },
        { value = "two", label = tr("Two"), text = tr("Use a narrower window that scrolls more.") },
    } })
add({ key = "spellbookIcons", tab = "appearance", section = "Windows", kind = "toggle", label = tr("Spellbook: Category icons"),
    needs = function() return xiv.Spellbook.needs() end, apply = function() xiv.PlayerSpells.apply() end,
    text = tr("Show an icon beside each category on the left.") })
add({ key = "spellbookLessons", tab = "appearance", section = "Windows", kind = "toggle", label = tr("Spellbook: Unlearned spells"),
    needs = function() return xiv.Spellbook.needs() end, apply = function() xiv.PlayerSpells.apply() end,
    text = tr("Show the next rank or spell you can learn below the ones you know, with its level. A gold level means you can learn it now.") })
add({ key = "spellbookScale", tab = "appearance", section = "Windows", kind = "range", label = tr("Spellbook: Size"), min = 50, max = 200,
    step = 5, format = percent, needs = function() return xiv.Spellbook.needs() end,
    apply = function() xiv.PlayerSpells.apply() end,
    text = tr("Set the size of the spellbook. The window shrinks to fit your screen.") })
add({ key = "talents", tab = "appearance", section = "Windows", kind = "choice", label = tr("Talents"),
    text = tr("Choose the look of the window with your talents, and the talents of players you inspect. The change applies after /reload."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Use an XIV window with WoW's talent paintings. It shows three trees side by side, and saves and loads builds.") },
        { value = "game", label = tr("Default"), text = tr("Use WoW's talents window.") },
    } })
add({ key = "talentsScale", tab = "appearance", section = "Windows", kind = "range", label = tr("Talents: Size"), min = 50, max = 200,
    step = 5, format = percent, needs = function() return xiv.TalentPage.needs() end,
    apply = function() xiv.PlayerSpells.apply() end,
    text = tr("Set the size of the talents window. The window shrinks to fit your screen.") })
add({ key = "playerTalents", tab = "appearance", section = "Windows", kind = "toggle", label = tr("Talents in player tooltips"),
    text = tr("XIV+: Show a player's main talent tree, and their points in all three, in their tooltip. The player must be close enough to inspect, and you must be out of combat.") })
add({ key = "trade", tab = "appearance", section = "Windows", kind = "choice", label = tr("Trade"),
    text = tr("Choose the look of the window where you trade with another player. The change applies after /reload."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Use the same dark window as the bags, with your side of the trade above the other player's.") },
        { value = "game", label = tr("Default"), text = tr("Use WoW's trade window.") },
    } })
add({ key = "tradeScale", tab = "appearance", section = "Windows", kind = "range", label = tr("Trade: Size"), min = 50, max = 200,
    step = 5, format = percent, needs = function() return xiv.Trade.needs() end,
    apply = function() xiv.Trade.apply() end,
    text = tr("Set the size of the trade window. The window shrinks to fit your screen.") })
add({ key = "tradeGil", tab = "appearance", section = "Windows", kind = "toggle", label = tr("Trade: Show gil"),
    needs = function() return xiv.Trade.gilNeeds() end,
    apply = function() xiv.Trade.apply() end,
    text = tr("Show the total in gil beside the gold, silver and copper on both sides of the trade. Turn this off to see only the coins.") })
add({ key = "trainer", tab = "appearance", section = "Windows", kind = "choice", label = tr("Trainer"),
    text = tr("Choose the look of the window where you learn spells and recipes from a trainer. The change applies after /reload."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Use the same dark window as the bags. Three tabs show what you can learn now, what you can learn later and what you have learned.") },
        { value = "game", label = tr("Default"), text = tr("Use WoW's trainer window.") },
    } })
add({ key = "trainerScale", tab = "appearance", section = "Windows", kind = "range", label = tr("Trainer: Size"), min = 50, max = 200,
    step = 5, format = percent, needs = function() return xiv.Trainer.needs() end,
    apply = function() xiv.Trainer.apply() end,
    text = tr("Set the size of the trainer window. The window shrinks to fit your screen.") })
add({ key = "trainerHeads", tab = "appearance", section = "Windows", kind = "toggle", label = tr("Trainer: Show categories"),
    needs = function() return xiv.Trainer.needs() end,
    apply = function() xiv.Trainer.apply() end,
    text = tr("Sort what a trainer teaches under headings. Turn this off to see one plain list.") })
add({ key = "stable", tab = "appearance", section = "Windows", kind = "choice", label = tr("Pet stable"),
    text = tr("Choose the look of the window where you stable your pets. The change applies after /reload."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Use an XIV window. It shows the chosen pet with its level, loyalty, mood, diet and the abilities it can learn.") },
        { value = "game", label = tr("Default"), text = tr("Use WoW's stable window.") },
    } })
add({ key = "stableScale", tab = "appearance", section = "Windows", kind = "range", label = tr("Pet stable: Size"), min = 50, max = 200,
    step = 5, format = percent, needs = function() return xiv.Stable.needs() end,
    apply = function() xiv.Stable.apply() end,
    text = tr("Set the size of the stable window. The window shrinks to fit your screen.") })
add({ key = "social", tab = "appearance", section = "Windows", kind = "choice", label = tr("Social"),
    text = tr("Choose the look of the window with your friends and your group. The change applies after /reload."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Use an XIV window. It lists your party or raid, your friends, recent allies and friend requests.") },
        { value = "game", label = tr("Default"), text = tr("Use WoW's social window.") },
    } })
add({ key = "socialScale", tab = "appearance", section = "Windows", kind = "range", label = tr("Social: Size"), min = 50, max = 200,
    step = 5, format = percent, needs = function() return xiv.Social.needs() end,
    apply = function() xiv.Social.apply() end,
    text = tr("Set the size of the social window. The window shrinks to fit your screen.") })
add({ key = "groupFinder", tab = "appearance", section = "Windows", kind = "choice", label = tr("Group Finder"),
    text = tr("Choose the look of the Group Finder. The change applies after /reload."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Use an XIV window. It lists your group, finds other groups and searches for players.") },
        { value = "game", label = tr("Default"), text = tr("Use WoW's Group Finder.") },
    } })
add({ key = "groupFinderScale", tab = "appearance", section = "Windows", kind = "range", label = tr("Group Finder: Size"), min = 50, max = 200,
    step = 5, format = percent, needs = function() return xiv.GroupFinder.needs() end,
    apply = function()
        xiv.GroupFinder.apply()
        xiv.RoleCheck.apply()
    end,
    text = tr("Set the size of the Group Finder. The window shrinks to fit your screen.") })
add({ key = "guild", tab = "appearance", section = "Windows", kind = "choice", label = tr("Guild"),
    text = tr("Choose the look of the guild window. The change applies after /reload."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Use an XIV window. It shows the guild's chat, members, information and news, and your communities.") },
        { value = "game", label = tr("Default"), text = tr("Use WoW's guild window.") },
    } })
add({ key = "guildScale", tab = "appearance", section = "Windows", kind = "range", label = tr("Guild: Size"), min = 50, max = 200,
    step = 5, format = percent, needs = function() return xiv.Guild.needs() end,
    apply = function() xiv.Guild.apply() end,
    text = tr("Set the size of the guild window. The window shrinks to fit your screen.") })
add({ key = "professions", tab = "appearance", section = "Windows", kind = "choice", label = tr("Professions"),
    text = tr("Choose the look of the professions window. The change applies after /reload."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Use a crafting log with the recipe groups, the recipes and the materials side by side.") },
        { value = "game", label = tr("Default"), text = tr("Use WoW's professions window.") },
    } })
add({ key = "professionsScale", tab = "appearance", section = "Windows", kind = "range", label = tr("Professions: Size"), min = 50, max = 200,
    step = 5, format = percent, needs = function() return xiv.Crafting.needsOn() end,
    apply = function() xiv.Crafting.apply() end,
    text = tr("Set the size of the professions window. The window shrinks to fit your screen.") })
add({ key = "synthesisGame", tab = "appearance", section = "Windows", kind = "toggle", label = tr("Professions: Synthesis minigame"),
    needs = function() return xiv.Crafting.needsOn() end,
    apply = function() xiv.Crafting.apply() end,
    text = tr("Play a synthesis as in XIV before each craft. The craft starts when you win, and losing uses no materials. Turn this off to craft right away. The window always has a button for the other way.") })
add({ key = "loot", tab = "appearance", section = "Windows", kind = "choice", label = tr("Loot"),
    text = tr("Choose the look of the window with what a corpse or a chest holds. The change applies after /reload."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Use the same dark window as the bags, with the item icons beside their names.") },
        { value = "game", label = tr("Default"), text = tr("Use WoW's loot window.") },
    } })
add({ key = "lootScale", tab = "appearance", section = "Windows", kind = "range", label = tr("Loot: Size"), min = 50, max = 200,
    step = 5, format = percent, needs = function() return xiv.Loot.needs() end,
    apply = function() xiv.Loot.apply() end,
    text = tr("Set the size of the loot window.") })
add({ key = "rolls", tab = "appearance", section = "Windows", kind = "choice", label = tr("Loot rolls"),
    text = tr("Choose the look of the window where you choose %1, %2 or %3 for your group's loot. The change applies after /reload.", NEED, GREED, PASS),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Use one panel for every item your group rolls for. Select an item, then choose %1, %2 or %3. The X folds the panel away until you click it.", NEED, GREED, PASS) },
        { value = "game", label = tr("Default"), text = tr("Use WoW's separate box for each item.") },
    } })
add({ id = "rollsMove", tab = "appearance", section = "Windows", kind = "action", label = tr("Loot rolls: Move"), button = tr("Move"),
    needs = function() return xiv.Rolls.needs() end,
    run = function() xiv.Menu.place("rolls", tr("the roll panel")) end,
    text = moveText(tr("the roll panel")) .. tr(" You can also drag the panel with the left mouse button while you roll.") })
add({ key = "rollsAt", tab = "appearance", section = "Windows", kind = "choice", label = tr("Loot rolls: Anchor"), values = L.POINTS,
    needs = function() return xiv.Rolls.needs() end,
    apply = function()
        L.reanchor("rolls")
        xiv.Rolls.preview()
    end,
    text = tr("Choose the point of the screen that the roll panel is measured from.") })
add({ key = "rollsX", tab = "appearance", section = "Windows", kind = "range", label = tr("Loot rolls: Horizontal"),
    range = L.range("rolls", 1, 10), step = 10, format = pixels, needs = function() return xiv.Rolls.needs() end,
    apply = function() xiv.Rolls.preview() end,
    text = tr("Set the distance to the right of the anchor point, in UI units (pixels at 1080p). Use a negative number to move left.") })
add({ key = "rollsY", tab = "appearance", section = "Windows", kind = "range", label = tr("Loot rolls: Vertical"),
    range = L.range("rolls", 2, 10), step = 10, format = pixels, needs = function() return xiv.Rolls.needs() end,
    apply = function() xiv.Rolls.preview() end,
    text = tr("Set the distance up from the anchor point, in UI units (pixels at 1080p). Use a negative number to move down.") })
add({ key = "rollsScale", tab = "appearance", section = "Windows", kind = "range", label = tr("Loot rolls: Size"), min = 50, max = 200,
    step = 5, format = percent, needs = function() return xiv.Rolls.needs() end,
    apply = function() xiv.Rolls.preview() end,
    text = tr("Set the size of the roll panel.") })
add({ key = "rollsFit", tab = "appearance", section = "Windows", kind = "toggle", label = tr("Loot rolls: Fit to items"),
    needs = function() return xiv.Rolls.needs() end,
    apply = function() xiv.Rolls.preview() end,
    text = tr("Fit the roll panel to its items. Turn this off to always use XIV's full size.") })
add({ key = "dialogs", tab = "appearance", section = "Windows", kind = "choice", label = tr("Pop-ups"),
    text = tr("Choose the look of the pop-ups that ask you something, and the one that splits a stack. The change applies after /reload."),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Use the same dark window as the bags, with XIV's buttons.") },
        { value = "game", label = tr("Default"), text = tr("Use WoW's pop-ups.") },
    } })
add({ key = "dialogsScale", tab = "appearance", section = "Windows", kind = "range", label = tr("Pop-ups: Size"), min = 50, max = 200,
    step = 5, format = percent, needs = function() return xiv.Dialogs.needs() end,
    apply = function() xiv.Dialogs.apply() end,
    text = tr("Set the size of the pop-ups.") })
for _, row in ipairs({
    { "itemQuality", tr("Show item quality colors."), tr("XIV+: Show a ring in the quality color around uncommon and better items in your bags, bank and mail, and color their names at a merchant. Color softness and Color brightness under Appearance soften it.") },
    { "itemQuest", tr("Show a ring on quest items."), tr("XIV+: Show a gold ring around quest items in your bags and bank. It replaces the quality color.") },
    { "itemNew", tr("Show a glow on new items."), tr("XIV+: Make a new item glow in your bags until you look at it.") },
    { "itemStacks", tr("Combine stacks."), tr("XIV+: Show several stacks of the same item in one slot, with the total amount. Two bags and One bag combine stacks within each bag.") },
    { "itemCategories", tr("Sort items into categories."), tr("XIV+: Group the items in your bags and bank under headings, such as equipment and consumables. In your bags, this needs the All bags layout.") },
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
    text = tr("Choose how the column of sections on the left of this window looks."),
    values = {
        { value = "icons", label = tr("Icons"), text = tr("Show an icon for each section, as in XIV. The current section's name shows above it.") },
        { value = "names", label = tr("Icons and names"), text = tr("XIV+: Show each section's name beside its icon.") },
    } })

add({ key = "characterScore", tab = "appearance", section = "Gear Score", kind = "choice", label = tr("Character window number"),
    needs = function() return xiv.Character.needs() end, apply = function() xiv.Character.apply() end,
    text = tr("Choose the number beside your character in the Character window and in the gear set list."),
    values = {
        { value = "score", label = tr("Gear score"),
            text = tr("Show how good your gear is for your role. Ten points equal one item level of gear made for it.") },
        { value = "level", label = STAT_AVERAGE_ITEM_LEVEL, text = tr("Show the average item level of your gear, whatever its stats.") },
    } })
add({ key = xiv.GearChoice.key(xiv.GearChoice.class()), tab = "appearance", section = "Gear Score", kind = "choice", label = tr("Gear score role"),
    apply = function() xiv.GearScore.apply() end, values = function() return xiv.GearChoice.values() end,
    text = tr("Choose the role that decides how much each stat counts. The weights come from the WoWSims Forever simulator at level 60. Below level 60, Stamina and Spirit also count. Each class keeps its own choice. The list includes Pawn's scales.") })
add({ key = "gearTip", tab = "appearance", section = "Gear Score", kind = "toggle", label = tr("Gear score in tooltips"),
    text = tr("XIV+: Show in an item's tooltip how much your gear score would change if you wore it.") })
add({ key = "gearMarks", tab = "appearance", section = "Gear Score", kind = "toggle", label = tr("Upgrade arrows"),
    apply = function() xiv.GearScore.apply() end,
    text = tr("XIV+: Mark items that would raise your gear score with a blue arrow in your bags and bank, at a merchant, when you loot or roll, and when you choose gear for a slot. When the gear score stays the same, the arrow marks items that fill an empty slot or have more armor or weapon damage.") })
for _, stat in ipairs(xiv.GearChoice.statsOf(xiv.GearChoice.class())) do
    add({ key = xiv.GearChoice.statKey(xiv.GearChoice.class(), stat), tab = "appearance", section = "Gear Score", kind = "range",
        label = xiv.GearChoice.label(stat), min = 0, max = xiv.GearChoice.MOST, format = xiv.GearChoice.written, menuOnly = true,
        away = function() return not xiv.GearChoice.owns() end, start = function() return xiv.GearChoice.usual(stat) end,
        apply = function() xiv.GearScore.apply() end,
        text = tr("Set how much one point counts, or 1% where the name says so. The default is the weight for your role, with your best attribute at 1.") })
end

local SCREEN_TIP = tr(" A sample banner appears when you change this.")
local ZONE_TIP = tr(" Your zone's title appears when you change this.")

add({ key = "banners", tab = "banners", section = "General", kind = "toggle", label = tr("Banners"),
    text = tr("Show XIV Forever's banners. Turn this off to use the default banners."), apply = bannersChanged })
add({ key = "bannerQuestAccept", tab = "banners", section = "Moments", kind = "choice", label = tr("Quest accepted"),
    values = BANNER_PLAIN, apply = bannersChanged, sample = bannerSample("questAccept"),
    text = bannerText("questAccept", tr("Show a gold banner when you accept a quest.")) })
add({ key = "bannerQuestComplete", tab = "banners", section = "Moments", kind = "choice", label = tr("Quest turned in"),
    values = BANNER_PLAIN, apply = bannersChanged, sample = bannerSample("questComplete"),
    text = bannerText("questComplete", tr("Show a gold banner when you turn in a quest.")) })
add({ key = "bannerLevelUp", tab = "banners", section = "Moments", kind = "choice", label = tr("Level up"),
    values = BANNER_GAME, apply = bannersChanged, sample = bannerSample("levelUp"),
    text = bannerText("levelUp", tr("Show a gold Level Up! banner when you gain a level.")) })
add({ key = "bannerZone", tab = "banners", section = "Moments", kind = "choice", label = tr("New zone"),
    values = BANNER_GAME, apply = bannersChanged, sample = bannerSample("zone"),
    text = bannerText("zone", tr("Show a carved gold title when you enter a new zone.")) })
add({ key = "bannerArea", tab = "banners", section = "Moments", kind = "choice", label = tr("New area"),
    values = BANNER_GAME, apply = bannersChanged, sample = bannerSample("area"),
    text = bannerText("area", tr("Show a smaller title when you reach a named place, such as a town.")) })
add({ key = "bannerDutyStart", tab = "banners", section = "Moments", kind = "choice", label = tr("Duty commenced"),
    values = BANNER_PLAIN, apply = bannersChanged, sample = bannerSample("dutyStart"),
    text = bannerText("dutyStart", tr("Show a banner when you enter a dungeon or raid. It appears once per run.")) })
add({ key = "bannerDutyComplete", tab = "banners", section = "Moments", kind = "choice", label = tr("Duty complete"),
    values = BANNER_PLAIN, apply = bannersChanged, sample = bannerSample("dutyComplete"),
    text = bannerText("dutyComplete", tr("Show a banner when you defeat the last boss of a dungeon or raid.")) })
add({ key = "bannerDutyFailed", tab = "banners", section = "Moments", kind = "choice", label = tr("Duty failed"),
    values = BANNER_PLAIN, apply = bannersChanged, sample = bannerSample("dutyFailed"),
    text = bannerText("dutyFailed", tr("Show a banner when a boss defeats your group.")) })
add({ key = "bannerY", tab = "hudText", section = "Banners", kind = "range", label = tr("Height"), min = 5, max = 90,
    step = 1, format = fromTop, apply = bannerShow("questAccept"),
    text = tr("Set how far down the screen the banners sit.") .. SCREEN_TIP })
add({ key = "bannerSize", tab = "hudText", section = "Banners", kind = "range", label = tr("Element Size"), min = 40, max = 200,
    step = 5, format = percent, apply = bannerShow("questAccept"), readOnShow = true,
    text = tr("Set the size of the banners.") .. SCREEN_TIP })
add({ key = "bannerHold", tab = "banners", section = "Banners", kind = "range", label = tr("Time shown"), min = 1,
    max = 10, step = 0.5, format = holdSeconds, apply = bannerShow("questAccept"),
    text = tr("Set how long each banner stays before it fades.") .. SCREEN_TIP })
add({ key = "bannerDetail", tab = "banners", section = "Banners", kind = "toggle", label = tr("Quest name and level"),
    text = tr("Show the quest's name or your new level under the banner.") })
add({ key = "bannerZoneY", tab = "hudText", section = "Zone title", kind = "range", label = tr("Height"), min = 5,
    max = 90, step = 1, format = fromTop, apply = bannerShow("zone"),
    text = tr("Set how far down the screen the zone title sits.") .. ZONE_TIP })
add({ key = "bannerZoneSize", tab = "hudText", section = "Zone title", kind = "range", label = tr("Element Size"), min = 40,
    max = 200, step = 5, format = percent, apply = bannerShow("zone"), readOnShow = true,
    text = tr("Set the size of the zone title.") .. ZONE_TIP })
add({ key = "bannerZoneHold", tab = "banners", section = "Zone title", kind = "range", label = tr("Time shown"),
    min = 1, max = 10, step = 0.5, format = holdSeconds, apply = bannerShow("zone"),
    text = tr("Set how long the zone title stays before it fades.") .. ZONE_TIP })
add({ key = "bannerRegion", tab = "banners", section = "Zone title", kind = "toggle", label = tr("Continent"),
    text = tr("Show the continent above the zone name.") })
add({ key = "bannerZoneSub", tab = "banners", section = "Zone title", kind = "toggle", label = tr("Area under the name"),
    text = tr("Show where you arrived, such as a town, under the zone name.") })
add({ key = "bannerPvP", tab = "banners", section = "Zone title", kind = "toggle", label = tr("PvP status"),
    text = tr("Show the PvP status, such as Contested Territory, under the title.") })
add({ key = "bannerZoneColor", tab = "banners", section = "Zone title", kind = "choice", label = tr("Color"),
    text = tr("Choose the color of the zone title."),
    values = {
        { value = "gold", label = tr("Gold"), text = tr("Always use gold.") },
        { value = "pvp", label = tr("By PvP status"), text = tr("Use blue in sanctuaries, green in friendly lands, red in enemy lands and orange in contested lands.") },
    } })
add({ key = "bannerFont", tab = "banners", section = "Zone title", kind = "choice", label = tr("Font"),
    values = bannerFonts, picker = true,
    text = tr("Choose the font for the zone title and quest name.") })

local function countdownChanged()
    xiv.Countdown.changed()
end

local function countdownShow()
    xiv.Countdown.preview()
end

local COUNTDOWN_TIP = tr(" A sample countdown plays when you change this.")

add({ key = "countdown", tab = "banners", section = "Countdown", kind = "choice", label = tr("Pull countdown"),
    values = BANNER_GAME, apply = countdownChanged,
    text = withNote("Countdown", tr("Show a large gold countdown when someone in your group starts a pull timer.")) })
add({ key = "countdownY", tab = "hudText", section = "Countdown", kind = "range", label = tr("Height"), min = 5, max = 90,
    step = 1, format = fromTop, apply = countdownShow,
    text = tr("Set how far down the screen the countdown sits.") .. COUNTDOWN_TIP })
add({ key = "countdownSize", tab = "hudText", section = "Countdown", kind = "range", label = tr("Element Size"), min = 40,
    max = 200, step = 5, format = percent, apply = countdownShow, readOnShow = true,
    text = tr("Set the size of the countdown.") .. COUNTDOWN_TIP })
add({ key = "countdownMessages", tab = "banners", section = "Countdown", kind = "toggle", label = tr("Battle commencing notices"),
    text = tr("Show Battle commencing notices at 20, 15, 10 and 5 seconds.") })

local function obtainedChanged()
    xiv.Obtained.changed()
end

local function obtainedShow()
    xiv.Obtained.changed()
    if xiv.setting("obtained") == "ffxiv" then
        xiv.Obtained.preview()
    end
end

local OBTAINED_TIP = tr(" A sample appears when you change this.")

add({ key = "obtained", tab = "banners", section = "Obtained pop-ups", kind = "choice", label = tr("Obtained pop-ups"),
    apply = obtainedChanged,
    text = withNote("Obtained", tr("Choose how items, money and experience appear as you get them.")),
    values = {
        { value = "ffxiv", label = tr("XIV Forever"), text = tr("Show the XIV Forever pop-ups beside your character.") },
        { value = "game", label = tr("Default"), text = tr("Leave loot to chat or your loot feed.") },
    } })
add({ key = "obtainedItems", tab = "banners", section = "Obtained pop-ups", kind = "toggle", label = tr("Items"),
    apply = obtainedChanged, text = tr("Show items you loot, create, buy or get from a quest.") })
add({ key = "obtainedMoney", tab = "banners", section = "Obtained pop-ups", kind = "toggle", label = tr("Money"),
    apply = obtainedChanged, text = tr("Show coins you loot, your share of a group's loot, and quest rewards.") })
add({ key = "obtainedXP", tab = "banners", section = "Obtained pop-ups", kind = "toggle", label = tr("Experience"),
    apply = obtainedChanged,
    text = tr("Show experience you earn, with any rested bonus.") })
add({ key = "obtainedQuality", tab = "banners", section = "Obtained pop-ups", kind = "choice",
    label = tr("Lowest item quality"), apply = obtainedChanged, text = tr("Choose the lowest item quality that shows."),
    values = {
        { value = 0, label = tr("Poor"), text = tr("Show everything, gray items too.") },
        { value = 1, label = tr("Common"), text = tr("Show white items and better.") },
        { value = 2, label = tr("Uncommon"), text = tr("Show green items and better.") },
        { value = 3, label = tr("Rare"), text = tr("Show blue items and better.") },
        { value = 4, label = tr("Epic"), text = tr("Show purple items and better.") },
    } })
add({ key = "obtainedSize", tab = "hudText", section = "Obtained pop-ups", kind = "range", label = tr("Element Size"), min = 50,
    max = 200, step = 5, format = percent, apply = obtainedShow,
    text = tr("Set the size of the text.") .. OBTAINED_TIP })
add({ key = "obtainedX", tab = "hudText", section = "Obtained pop-ups", kind = "range", label = tr("Across"),
    range = L.fixed("CENTER", 1, 10), step = 10, format = pixels, apply = obtainedShow,
    text = tr("Set the distance from the center of the screen.") .. OBTAINED_TIP })
add({ key = "obtainedY", tab = "hudText", section = "Obtained pop-ups", kind = "range", label = tr("Up"),
    range = L.fixed("CENTER", 2, 10), step = 10, format = pixels, apply = obtainedShow,
    text = tr("Set how far above the center of the screen the pop-ups start.") .. OBTAINED_TIP })
placeRows(add, { tab = "hudText", section = "Control Guide", needs = needsGuide, apply = guideShow, tip = GUIDE_TIP },
    "guide", tr("the control guide"), 2, 2)
add({ key = "guideScale", needs = needsGuide, tab = "hudText", section = "Control Guide", kind = "range",
    label = tr("Element Size"), min = 50, max = 200, step = 5, format = percent, apply = guideShow,
    text = tr("Set the size of the control guide.") .. GUIDE_TIP })
add({ key = "guideAlpha", needs = needsGuide, tab = "hudText", section = "Control Guide", kind = "range",
    label = tr("Transparency"), min = 0, max = 100, step = 1, format = plain, apply = guideShow,
    text = tr("Set how transparent the guide is. At 100, it is invisible.") })
do
    local TALK_TIP = tr(" A sample text box appears for a few seconds when no NPC is talking.")
    local function talkShow()
        if xiv.setting("dialogue") then
            xiv.Talk.preview()
        end
    end
    placeRows(add, { tab = "hudText", section = "Text box", needs = needsDialogue, apply = talkShow, tip = TALK_TIP },
        "talk", tr("the text box"), 2, 2)
    add({ key = "talkScale", needs = needsDialogue, tab = "hudText", section = "Text box", kind = "range",
        label = tr("Element Size"), min = 50, max = 200, step = 5, format = percent, apply = talkShow,
        text = tr("Set the size of the text box, the NPC choices and the quest windows.") .. TALK_TIP })
    local function yellShow()
        if xiv.setting("dialogue") then
            xiv.Talk.preview(true)
        end
    end
    placeRows(add, { tab = "hudText", section = "Yells and whispers", needs = needsDialogue, apply = yellShow, tip = TALK_TIP },
        "yell", tr("the yell box"), 2, 2)
    add({ key = "yellScale", needs = needsDialogue, tab = "hudText", section = "Yells and whispers", kind = "range",
        label = tr("Element Size"), min = 50, max = 200, step = 5, format = percent, apply = yellShow,
        text = tr("Set the size of the box for yells and whispers.") .. TALK_TIP })
end

add({ key = "sounds", tab = "sounds", section = "General", kind = "toggle", label = tr("Sounds"),
    text = tr("Play XIV Forever's sounds. Turn this off to use the default sounds."), apply = mutesChanged })
add({ key = "soundsMenus", tab = "sounds", section = "General", kind = "toggle", label = tr("Menu sounds"),
    text = tr("Play sounds as you move, choose and go back in XIV Forever's menus.") })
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
    text = tr("Choose the sound for moving the cursor or changing a value.") })
add({ key = "soundAccept", tab = "sounds", section = "General", kind = "choice", label = tr("Accept sound"),
    values = poolValues("short", "cursor"), apply = soundPreview, preview = soundPreview, picker = true,
    text = tr("Choose the sound for accepting a choice.") })
add({ key = "soundBack", tab = "sounds", section = "General", kind = "choice", label = tr("Back sound"),
    values = poolValues("short", "cursor"), apply = soundPreview, preview = soundPreview, picker = true,
    text = tr("Choose the sound for going back or canceling.") })
add({ key = "soundBlocked", tab = "sounds", section = "General", kind = "choice", label = tr("Blocked sound"),
    values = poolValues("short", "cursor"), apply = soundPreview, preview = soundPreview, picker = true,
    text = tr("Choose the sound for a press that does nothing, such as at the end of a list.") })
add({ key = "soundSwitch", tab = "sounds", section = "General", kind = "choice", label = tr("Switch sound"),
    values = poolValues("short", "cursor"), apply = soundPreview, preview = soundPreview, picker = true,
    text = tr("Choose the sound for changing tabs. It also plays when HUD Select puts the cursor on the Duty List or takes it off.") })
add({ key = "soundLeave", tab = "sounds", section = "General", kind = "choice", label = tr("Leave sound"),
    values = poolValues("short", "cursor"), apply = soundPreview, preview = soundPreview, picker = true,
    text = tr("Choose the sound for leaving the Duty List with B.") })

local function musicChanged()
    xiv.Music.changed()
end

local function musicPreview(value)
    xiv.Music.preview(value)
end

local function musicText()
    local music = xiv.Music
    local text = tr("Play XIV music in towns, fields, dungeons and fights. Turn this off to hear WoW's music.")
    if not music.installed() then
        return text .. tr(" Build XIV Forever Music first. The XIV Forever Music Importer makes it once from your own copy of XIV. Find the steps in MUSIC.md at github.com/waldnercharles/XIVForever.")
    end
    local missing = music.missing()
    if missing > 0 then
        return text .. tr(" XIV Forever Music is missing these tracks: %1. Run the XIV Forever Music Importer again to add them.", missing)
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
    return tr("Choose the place whose music plays in %1. Its day, night, battle and boss music follow. Mount and inn music still play over it.", record.name)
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
    apply = musicChanged, text = tr("Switch to the place's battle music while you fight, and to its boss music in boss fights.") })
add({ key = "musicMount", tab = "music", section = "Music", kind = "toggle", label = tr("Mount music"),
    apply = musicChanged, text = tr("Play the mount theme while you ride outside towns and dungeons.") })
add({ key = "musicFade", tab = "music", section = "Music", kind = "range", label = tr("Fade out"), min = 0, max = 5,
    step = 0.5, format = fadeSeconds, apply = musicChanged,
    text = tr("Set how long the music takes to fade out when it changes. Battle music always starts quickly.") })
add({ key = "musicNightFrom", tab = "music", section = "Music", kind = "range", label = tr("Night from"), min = 0, max = 23,
    step = 1, format = hour, apply = musicChanged,
    text = tr("Set the server time when places change to their night music.") })
add({ key = "musicNightUntil", tab = "music", section = "Music", kind = "range", label = tr("Night until"), min = 0,
    max = 23, step = 1, format = hour, apply = musicChanged,
    text = tr("Set the server time when places change back to their day music.") })
xiv.Music.row = add({ tab = "music", section = "Where you are", kind = "choice", label = tr("This zone"), menuOnly = true,
    values = xiv.Music.values, preview = musicPreview, picker = true, apply = musicChanged,
    text = tr("Choose the place whose music plays where you are now. This also changes the row for this zone or dungeon below. Press left or right to jump between regions and duty types.") })
addPlaces("Zones", xiv.Music.ZONES)
addPlaces("Dungeons", xiv.Music.DUNGEONS)
addPlaces("Raids", xiv.Music.RAIDS)

schema.WINDOW_SOUNDS = {
    { value = "ffxiv", label = tr("XIV Forever"), text = tr("Use the Window opens and Window closes sounds above.") },
    { value = "game", label = tr("Default"), text = tr("Use WoW's sounds for these windows.") },
    { value = "none", label = tr("Silent"), text = tr("Play no sound for these windows.") },
}

add({ key = "menuEntries", needs = needsMenuGuard, tab = "other", section = "XIV Forever Menus", kind = "toggle",
    label = tr("Hide other addons' menu entries."),
    apply = function()
        xiv.Addons.holdMenus()
    end,
    text = tr("Hide the entries that other addons add to WoW's menus while you play with a controller. These entries stop the controller from moving through the menu.") })
add({ key = "xhbMasque", tab = "display", section = "Masque", kind = "toggle", label = tr("Let Masque skin the slots."),
    apply = viewChanged,
    text = tr("Let a Masque skin replace the slot frames. The change applies after /reload.") })
add({ id = "resetAll", tab = "other", section = "Reset", kind = "action", label = tr("Reset all settings"), button = tr("Reset"),
    ask = tr("Put every XIV Forever setting back to its default and reload the interface? Your cross hotbar slots stay."),
    run = function()
        xiv.Options.resetAll()
    end,
    optionsRun = function()
        xiv.Options.confirmReset(tr("click Reset again"))
    end,
    text = tr("Put every XIV Forever setting back to its default and reload the interface. Your cross hotbar slots stay.") })

local WINDOW_SOUND_TIP = tr("Choose the sounds these windows make as they open and close.")

schema.SOUND_SECTIONS = {
    { tab = "moments", section = "Targets and combat", events = { target = true, untarget = true, combat = true, error = true } },
    { tab = "moments", section = "Group", countdown = true,
        events = { invite = true, ready = true, lootWon = true, instance = true, partyFull = true, wipe = true } },
    { tab = "moments", section = "Quests and progress", events = { questAccept = true, questComplete = true, questReady = true,
        levelUp = true, spell = true, achievement = true } },
    { tab = "moments", section = "Items and sets", events = { loot = true, buy = true, repair = true, gearSet = true,
        hotbarSet = true } },
    { tab = "moments", section = "Chat and other", events = { chat = true, whisper = true, screenshot = true, camp = true } },
    { tab = "windows", section = "Windows and buttons", events = { open = true, close = true, click = true, bags = true,
        bagsClose = true } },
    { tab = "windows", section = "Places", events = { mailbox = true, mailboxClose = true, vendor = true, vendorClose = true,
        bank = true, bankClose = true } },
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
                text = tr("Choose the sound for each number of the countdown, from 5 to 1.") })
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
    if value == nil and entry.start then
        return entry.start()
    elseif value == nil then
        return entry.default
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
