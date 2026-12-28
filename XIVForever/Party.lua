local _, xiv = ...

local party = {}
xiv.Party = party

party.STYLES = {
    hard = { file = "PartyHard", margin = 16, outset = 6 },
    soft = { file = "PartySoft", margin = 16, outset = 6 },
    both = { file = "PartyBoth", margin = 16, outset = 6 },
}
party.KINDS = { "hard", "soft", "both" }
party.GROUP_UNITS = { "^party%d+$", "^raid%d+$", "^partypet%d+$", "^raidpet%d+$" }
party.DAYLIGHT_KINDS = { "party", "raid" }
party.SCAN_DELAY = 1
party.RESCAN_GAP = 2

party.frames = {}
party.marks = {}
party.samples = nil
party.own = nil
party.lastScan = -math.huge
party.scanQueued = false

local function isGroupUnit(unit)
    for _, pattern in ipairs(party.GROUP_UNITS) do
        if string.match(unit, pattern) then
            return true
        end
    end
    return false
end

local function plainString(value)
    if type(value) ~= "string" or xiv.isSecret(value) then
        return nil
    end
    return value
end

local function unitOf(frame)
    local ok, unit = pcall(frame.GetAttribute, frame, "unit")
    unit = ok and plainString(unit) or nil
    if unit then
        return unit
    end
    return plainString(rawget(frame, "unit"))
end

local function parentOf(frame)
    local ok, parent = pcall(frame.GetParent, frame)
    if not ok or xiv.isSecret(parent) or parent == UIParent then
        return nil
    end
    return parent
end

local function forbidden(frame)
    if type(frame) ~= "table" or type(frame.IsForbidden) ~= "function" then
        return true
    end
    local ok, value = pcall(frame.IsForbidden, frame)
    return not ok or value == true
end

local function inGroup(unit)
    if not UnitExists(unit) then
        return false
    end
    if xiv.ask(UnitIsUnit, unit, "player") or xiv.ask(UnitIsUnit, unit, "pet") then
        return true
    end
    if xiv.ask(UnitPlayerOrPetInParty, unit) then
        return true
    end
    if xiv.ask(UnitPlayerOrPetInRaid, unit) then
        return true
    end
    return false
end

function party.scan()
    party.lastScan = GetTime()
    local found = {}
    local parents = {}
    local players = {}
    local frame = EnumerateFrames()
    while frame do
        if not forbidden(frame) and not rawget(frame, "xivPartyRow") then
            local unit = unitOf(frame)
            if unit and isGroupUnit(unit) then
                found[#found + 1] = frame
                local parent = parentOf(frame)
                if parent then
                    parents[parent] = true
                end
            elseif unit == "player" or unit == "pet" then
                players[#players + 1] = frame
            end
        end
        frame = EnumerateFrames(frame)
    end
    for _, player in ipairs(players) do
        local parent = parentOf(player)
        if parent and parents[parent] then
            found[#found + 1] = player
        end
    end
    party.frames = found
end

function party.queueScan()
    if party.scanQueued then
        return
    end
    party.scanQueued = true
    C_Timer.After(party.SCAN_DELAY, function()
        party.scanQueued = false
        party.scan()
        party.update()
    end)
end

local function overlay(frame, style)
    local mark = CreateFrame("Frame", nil, frame)
    mark:EnableMouse(false)
    mark:SetPoint("TOPLEFT", frame, "TOPLEFT", -style.outset, style.outset)
    mark:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", style.outset, -style.outset)
    local texture = mark:CreateTexture(nil, "BACKGROUND")
    texture:SetAllPoints()
    texture:SetTexture(xiv.MEDIA .. "Textures\\" .. style.file)
    if texture.SetTextureSliceMargins then
        texture:SetTextureSliceMargins(style.margin, style.margin, style.margin, style.margin)
    end
    mark:Hide()
    return mark
end

function party.newMark(frame, kind)
    local mark = overlay(frame, party.STYLES[kind])
    mark:SetFrameLevel(math.max(0, frame:GetFrameLevel() - 1))
    return mark
end

local function setMark(frame, wanted)
    local marks = party.marks[frame]
    if not wanted and not marks then
        return
    end
    if not marks then
        marks = {}
        party.marks[frame] = marks
    end
    for _, kind in ipairs(party.KINDS) do
        local mark = marks[kind]
        if kind == wanted then
            if not mark then
                mark = overlay(frame, party.STYLES[kind])
                marks[kind] = mark
            end
            mark:SetFrameLevel(math.max(0, frame:GetFrameLevel() - 1))
            mark:Show()
        elseif mark then
            mark:Hide()
        end
    end
end

local function shows(frame, unit, who)
    if not unit or not who then
        return false
    end
    local ok, visible = pcall(frame.IsVisible, frame)
    if not ok or xiv.isSecret(visible) or not visible then
        return false
    end
    return xiv.ask(UnitIsUnit, unit, who) == true
end

function party.candidates()
    local list = {}
    local seen = {}
    local api = xiv.daylight()
    if api and type(api.Frames) == "function" then
        for _, kind in ipairs(party.DAYLIGHT_KINDS) do
            local ok, iterate = pcall(api.Frames, kind)
            if ok and type(iterate) == "function" then
                for frame, unit in iterate do
                    if not seen[frame] and not forbidden(frame) then
                        seen[frame] = true
                        list[#list + 1] = { frame = frame, unit = plainString(unit) }
                    end
                end
            end
        end
    end
    for _, frame in ipairs(party.frames) do
        if not seen[frame] and not forbidden(frame) then
            seen[frame] = true
            list[#list + 1] = { frame = frame, unit = unitOf(frame) }
        end
    end
    if party.own then
        for _, entry in ipairs(party.own) do
            list[#list + 1] = entry
        end
    end
    if party.samples then
        for _, entry in ipairs(party.samples) do
            list[#list + 1] = entry
        end
    end
    return list
end

local function kindFor(isHard, isSoft)
    if isHard and isSoft then
        return "both"
    end
    if isHard then
        return "hard"
    end
    if isSoft then
        return "soft"
    end
    return nil
end

function party.update()
    local on = xiv.setting("partyTarget")
    local hard = nil
    local soft = nil
    if on and inGroup("target") then
        hard = "target"
    end
    local pick = xiv.PartyNav.pick()
    if on and pick then
        soft = pick
    elseif on and inGroup("softfriend") then
        soft = "softfriend"
    end
    local sampleHard = on and xiv.PartyNav.sampleTarget() or nil
    local sampleSoft = on and xiv.PartyNav.pickSample() or nil
    local hits = 0
    local live = {}
    for _, entry in ipairs(party.candidates()) do
        live[entry.frame] = true
        local isHard, isSoft
        if entry.sample then
            local visible = entry.frame:IsVisible()
            isHard = visible and entry.sample == sampleHard
            isSoft = visible and entry.sample == sampleSoft
        else
            isHard = shows(entry.frame, entry.unit, hard)
            isSoft = shows(entry.frame, entry.unit, soft)
        end
        if isHard then
            hits = hits + 1
        end
        setMark(entry.frame, kindFor(isHard, isSoft))
    end
    for frame in pairs(party.marks) do
        if not live[frame] then
            setMark(frame, nil)
        end
    end
    if hard and hits == 0 and GetTime() - party.lastScan > party.RESCAN_GAP then
        party.scan()
        party.update()
    end
end

xiv.on("PLAYER_TARGET_CHANGED", function()
    party.update()
end)

xiv.on("PLAYER_SOFT_FRIEND_CHANGED", function()
    party.update()
end)

xiv.on("GROUP_ROSTER_UPDATE", function()
    party.update()
    party.queueScan()
end)

xiv.on("PLAYER_ENTERING_WORLD", function()
    party.queueScan()
end)
