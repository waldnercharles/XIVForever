local _, xiv = ...

local dispels = {}
xiv.Dispels = dispels

dispels.UNITS = { "target", "softfriend", "player", "party1", "party2", "party3", "party4" }
dispels.FILTER = { help = "HARMFUL|RAID", harm = "HELPFUL" }
dispels.OFFSCREEN = -40
dispels.REACH = 20000
dispels.groups = {}
dispels.groupOf = {}
dispels.found = {}
dispels.lights = {}
dispels.byUnit = {}
dispels.on = false

local PICK = [[
    local group = ...
    for i = 1, self:GetAttribute("xiv-group-" .. group) do
        local light = self:GetAttribute("xiv-group-" .. group .. "-" .. i)
        if self:GetFrameRef("xiv-light-" .. light):IsUnderMouse(true)
            and SecureCmdOptionParse(self:GetAttribute("xiv-light-" .. light .. "-if")) == "1" then
            return self:GetAttribute("xiv-light-" .. light .. "-unit")
        end
    end
    return nil
]]

local LOOK = [[
    if newstate ~= "idle" then
        return
    end
    local found = ","
    for group = 1, self:GetAttribute("xiv-groups") do
        if self:RunAttribute("xiv-pick", group) then
            found = found .. group .. ","
        end
    end
    if self:GetAttribute("xiv-found") ~= found then
        self:SetAttribute("xiv-found", found)
    end
    self:SetAttribute("state-xivlook", "tick")
]]

local function cover(button)
    button:EnableMouse(false)
    local reach = dispels.REACH
    local sheet = CreateFrame("Frame", nil, button, "SecureFrameTemplate")
    sheet:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -reach, reach)
    sheet:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", reach, -reach)
end

local function newLight(frame, unit, side, kind)
    local holder = CreateFrame("Frame", nil, UIParent, "SecureFrameTemplate")
    holder:SetSize(1, 1)
    holder:SetPoint("TOPRIGHT", UIParent, "BOTTOMLEFT", dispels.OFFSCREEN, dispels.OFFSCREEN)

    local container = CreateFrame("AuraContainer", nil, holder, "CustomAuraContainerTemplate, SecureFrameTemplate")
    container:SetSize(1, 1)
    container:SetPoint("CENTER", holder, "CENTER", 0, 0)
    container:SetUnit(unit)
    container:AddAuraSlot("dispel", dispels.FILTER[side], { templateNames = { "SecureFrameTemplate" },
        candidateFilters = { includeDispelTypes = { [kind] = true } }, initializeFrame = cover })

    local index = #dispels.lights + 1
    dispels.lights[index] = container
    local list = dispels.byUnit[unit]
    list[#list + 1] = container

    SecureHandlerSetFrameRef(frame, "xiv-light-" .. index, holder)
    frame:SetAttribute("xiv-light-" .. index .. "-unit", unit)
    frame:SetAttribute("xiv-light-" .. index .. "-if", "[@" .. unit .. "," .. side .. ",nodead] 1; 0")
    return index
end

local function addLights(frame, made, list, unit, side, kinds)
    for _, kind in ipairs(kinds) do
        local key = unit .. " " .. side .. " " .. kind
        local light = made[key]
        if not light then
            light = newLight(frame, unit, side, kind)
            made[key] = light
        end
        list[#list + 1] = light
    end
end

local function onAttribute(_, name, value)
    if name ~= "xiv-found" then
        return
    end
    wipe(dispels.found)
    if value then
        for group in value:gmatch("%d+") do
            dispels.found[tonumber(group)] = true
        end
    end
    xiv.CrossbarView.refreshLights()
end

local function refresh(unit)
    for _, container in ipairs(dispels.byUnit[unit]) do
        container:UpdateAllAuras()
    end
end

local function onTarget()
    refresh("target")
end

local function onSoftFriend()
    refresh("softfriend")
end

local function onRoster()
    for index = 1, 4 do
        refresh("party" .. index)
    end
end

function dispels.apply()
    local frame = dispels.frame
    assert(not InCombatLockdown())

    local on = xiv.setting("xhbDispel") and #dispels.groups > 0
    for group, entry in ipairs(dispels.groups) do
        for _, spell in ipairs(entry.spells) do
            frame:SetAttribute("xiv-spell-" .. spell, on and group or nil)
        end
    end
    for _, container in ipairs(dispels.lights) do
        container:SetEnabled(on)
    end
    frame:SetAttribute("xiv-groups", on and #dispels.groups or 0)

    dispels.on = on
    if on then
        RegisterStateDriver(frame, "xivlook", "idle")
        return
    end
    UnregisterStateDriver(frame, "xivlook")
    frame:SetAttribute("xiv-found", nil)
end

function dispels.build(header)
    local frame = CreateFrame("Frame", "XIVForeverDispels", UIParent, "SecureHandlerStateTemplate")
    frame:SetAttribute("xiv-pick", PICK)
    frame:SetAttribute("_onstate-xivlook", LOOK)
    frame:SetAttribute("xiv-groups", 0)
    SecureHandlerSetFrameRef(header, "xiv-dispels", frame)
    dispels.frame = frame

    local _, class = UnitClass("player")
    dispels.groups = xiv.DISPEL_SPELLS[class] or {}
    if #dispels.groups == 0 then
        return
    end

    local made = {}
    for _, unit in ipairs(dispels.UNITS) do
        dispels.byUnit[unit] = {}
    end
    for group, entry in ipairs(dispels.groups) do
        local list = {}
        for _, unit in ipairs(dispels.UNITS) do
            addLights(frame, made, list, unit, "help", entry.help)
            if unit == "target" then
                addLights(frame, made, list, unit, "harm", entry.harm)
            end
        end
        frame:SetAttribute("xiv-group-" .. group, #list)
        for index, light in ipairs(list) do
            frame:SetAttribute("xiv-group-" .. group .. "-" .. index, light)
        end
        for _, spell in ipairs(entry.spells) do
            dispels.groupOf[spell] = group
        end
    end

    frame:HookScript("OnAttributeChanged", onAttribute)
    xiv.on("PLAYER_TARGET_CHANGED", onTarget)
    xiv.on("PLAYER_SOFT_FRIEND_CHANGED", onSoftFriend)
    xiv.on("GROUP_ROSTER_UPDATE", onRoster)
end

function dispels.lit(spell)
    local group = dispels.groupOf[spell]
    return dispels.on and group ~= nil and dispels.found[group] == true
end

function dispels.idle(spell)
    local group = dispels.groupOf[spell]
    return dispels.on and group ~= nil and not dispels.found[group]
end
