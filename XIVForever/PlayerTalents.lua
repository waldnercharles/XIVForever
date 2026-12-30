local _, xiv = ...

local others = {}
xiv.PlayerTalents = others

others.DWELL = 0.4
others.GAP = 2
others.REST = 30
others.FRESH = 600
others.LEVEL = 10
others.ICON = 14

local known, tried, foreign = {}, {}, {}
local wanted, mine = nil, false
local lastAsked = -others.GAP

local function describe(groups, config)
    local ids, spent, points = {}, {}, {}
    for index, group in ipairs(groups) do
        ids[index] = group.groupID
    end
    for _, info in ipairs(C_Traits.GetGroupCurrencyInfo(config, ids)) do
        local currency = info.currencyInfos[1]
        spent[info.traitNodeGroupID] = currency and currency.spent or 0
    end

    local main, most = nil, 0
    for index, group in ipairs(groups) do
        points[index] = spent[group.groupID] or 0
        if points[index] > most then
            main, most = group, points[index]
        end
    end
    if not main then
        return nil
    end
    return string.format("|T%s:%d|t %s %s", main.icon, others.ICON, main.displayName, table.concat(points, "/"))
end

local function own()
    local groups, config = xiv.talentTrees()
    return config and describe(groups, config)
end

local function theirs()
    local id = Constants.TraitConsts.INSPECT_TRAIT_CONFIG_ID
    local config = C_Traits.HasValidInspectData() and C_Traits.GetConfigInfo(id)
    return config and describe(C_Traits.GetGroupDisplayInfoByTreeID(config.treeIDs[1]), id)
end

local function pointedAt()
    local data = GameTooltip:IsShown() and GameTooltip:IsTooltipType(Enum.TooltipDataType.Unit) and GameTooltip:GetPrimaryTooltipData()
    if not data or xiv.isSecret(data.guid) then
        return nil
    end
    return data.guid
end

local function busy()
    return InCombatLockdown() or InspectFrame and InspectFrame:IsShown() or PlayerSpellsFrame and PlayerSpellsFrame:IsInspecting()
end

local function ask(guid)
    if wanted ~= guid then
        return
    elseif pointedAt() ~= guid or busy() then
        wanted = nil
        return
    end

    local wait = lastAsked + others.GAP - GetTime()
    if wait > 0 then
        C_Timer.After(wait, function()
            ask(guid)
        end)
        return
    end

    wanted = nil
    local unit = UnitTokenFromGUID(guid)
    if unit and UnitLevel(unit) >= others.LEVEL and CanInspect(unit) then
        tried[guid] = GetTime()
        mine = true
        NotifyInspect(unit)
        mine = false
    end
end

local function want(guid)
    local answer, last = known[guid], tried[guid]
    if wanted == guid or foreign[guid] or answer and GetTime() - answer.at < others.FRESH or last and GetTime() - last < others.REST then
        return
    end
    wanted = guid
    C_Timer.After(others.DWELL, function()
        ask(guid)
    end)
end

local function write(tooltip, line)
    tooltip:AddLine(line, HIGHLIGHT_FONT_COLOR.r, HIGHLIGHT_FONT_COLOR.g, HIGHLIGHT_FONT_COLOR.b)
end

local function addLine(tooltip, data)
    if tooltip ~= GameTooltip or not xiv.setting("playerTalents") or xiv.isSecret(data.guid) or not data.guid
        or not C_PlayerInfo.GUIDIsPlayer(data.guid) then
        return
    end
    local mineToo = data.guid == UnitGUID("player")
    local line = mineToo and own() or known[data.guid] and known[data.guid].line
    if line then
        write(tooltip, line)
    end
    if not mineToo then
        want(data.guid)
    end
end

local function answered(_, guid)
    if xiv.isSecret(guid) then
        return
    end
    foreign[guid] = nil
    if not C_Traits.HasValidInspectData() then
        return
    end
    local before = known[guid] and known[guid].line
    known[guid] = { at = GetTime(), line = theirs() }
    if not before and known[guid].line and xiv.setting("playerTalents") and pointedAt() == guid then
        write(GameTooltip, known[guid].line)
        GameTooltip:Show()
    end
end

local function noteRequest(unit)
    lastAsked = GetTime()
    local guid = not mine and UnitGUID(unit)
    if guid and not xiv.isSecret(guid) then
        foreign[guid] = true
    end
end

xiv.on("PLAYER_LOGIN", function()
    hooksecurefunc("NotifyInspect", noteRequest)
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, addLine)
end)
xiv.on("INSPECT_READY", answered)
