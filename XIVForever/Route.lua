local addon, xiv = ...

local tr = xiv.text

local route = {}
xiv.Route = route

route.VERSION = 3
route.LABELS = {
    pathlab = { tr("Show the way"), tr("Stop showing the way") },
    waypoint = { tr("Set a waypoint"), tr("Remove the waypoint") },
}
route.BUTTONS = {
    pathlab = { tr("Show the Way"), tr("Stop Route") },
    waypoint = { tr("Set Waypoint"), tr("Clear Waypoint") },
}
route.PLANNING = tr("Finding the way")
route.NO_WAY = tr("No way there on foot")
route.SOON = tr("%d yd, under a minute")
route.LATER = tr("%d yd, about %d min")
route.FOLDER = "AddOns/Pathlab/"

route.goal = nil
route.quest = nil
route.linked = false
route.searched = false
route.watchers = {}
route.hung = {}
route.shed = CreateFrame("Frame")
route.shed:Hide()

local function pathlab()
    local lab = rawget(_G, "PathlabAPI")
    if lab and lab.version >= route.VERSION then
        return lab
    end
    return nil
end

function route.available()
    return pathlab() ~= nil
end

function route.watch(fn)
    route.watchers[#route.watchers + 1] = fn
end

local function tell()
    for _, fn in ipairs(route.watchers) do
        fn()
    end
end

function route.placeButtons()
    local parent = xiv.setting("mapRouteButtons") and UIParent or route.shed
    for frame, place in pairs(route.hung) do
        if frame:GetParent() ~= parent then
            frame:SetParent(parent)
            frame:SetFrameStrata(place.strata)
            frame:SetFrameLevel(place.level)
        end
    end
end

local function findButtons()
    for _, frame in ipairs({ UIParent:GetChildren() }) do
        local source = not frame:IsForbidden() and frame:GetSourceLocation()
        if source and string.find(source, route.FOLDER, 1, true) then
            local _, anchor = frame:GetPoint(1)
            if anchor == Minimap then
                route.hung[frame] = { strata = frame:GetFrameStrata(), level = frame:GetFrameLevel() }
            end
        end
    end
    route.placeButtons()
end

local function heard(event, id)
    if event == "route" and not route.searched then
        route.searched = true
        C_Timer.After(0, findButtons)
    end
    if id == route.goal and event ~= "route" then
        route.goal, route.quest = nil, nil
    end
    tell()
end

function route.link()
    local lab = pathlab()
    if lab == nil or route.linked then
        return
    end
    route.linked = true
    lab.Subscribe(heard)
    C_Timer.After(0, findButtons)
end

function route.legs()
    local lab = pathlab()
    if lab and xiv.setting("mapRoute") then
        return lab.GetRoute()
    end
    return nil
end

function route.leading(id)
    if route.goal then
        return route.quest == id
    end
    return xiv.DutyList.waypoint == id and C_Map.HasUserWaypoint()
end

function route.label(id, words)
    local labels = pathlab() and words.pathlab or words.waypoint
    return labels[route.leading(id) and 2 or 1]
end

function route.can(id)
    if route.leading(id) then
        return true
    end
    local ui = xiv.QuestFacts.goal(id)
    return ui ~= nil and (pathlab() ~= nil or C_Map.CanSetUserWaypointOnMap(ui))
end

function route.stop()
    if route.goal then
        pathlab().ClearGoal(route.goal)
        route.goal, route.quest = nil, nil
    else
        C_Map.ClearUserWaypoint()
        C_SuperTrack.SetSuperTrackedUserWaypoint(false)
        xiv.DutyList.waypoint = nil
    end
    tell()
end

function route.to(ui, x, y, title, quest)
    local lab = pathlab()
    if lab then
        local ok, goal = lab.SetGoal(ui, x, y, title, { owner = addon })
        if ok then
            route.goal, route.quest = goal, quest
        end
    elseif C_Map.CanSetUserWaypointOnMap(ui) then
        C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(ui, x, y))
        C_SuperTrack.SetSuperTrackedUserWaypoint(true)
        xiv.DutyList.waypoint = quest
    end
    tell()
end

function route.toggle(id)
    if route.leading(id) then
        route.stop()
        return
    end
    local ui, x, y = xiv.QuestFacts.goal(id)
    route.to(ui, x, y, C_QuestLog.GetTitleForQuestID(id), id)
end

function route.status(id)
    if route.goal == nil or route.quest ~= id then
        return nil
    end
    local lab = pathlab()
    local goal, active, yards = lab.GetGoal(), lab.HasRoute()
    if goal == nil then
        return nil
    elseif goal.state == "noway" then
        return route.NO_WAY
    elseif not active then
        return route.PLANNING
    end
    yards = math.floor(yards + 0.5)
    local minutes = math.floor(goal.seconds / 60 + 0.5)
    if minutes < 1 then
        return string.format(route.SOON, yards)
    end
    return string.format(route.LATER, yards, minutes)
end

xiv.on("PLAYER_ENTERING_WORLD", route.link)
