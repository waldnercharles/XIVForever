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
route.REACH = 40
route.SETTLE = 3
route.NEAR = 30
route.FOLLOWED = "quest"
route.GRACE = 0.15

route.goal = nil
route.quest = nil
route.focus = nil
route.done = nil
route.turned = false
route.waiting = nil
route.steps = {}
route.count = 0
route.at = 1
route.x = nil
route.y = nil
route.linked = false
route.planning = nil
route.waited = 0
route.searched = false
route.watchers = {}
route.hung = {}
route.shed = CreateFrame("Frame")
route.shed:Hide()
route.looker = CreateFrame("Frame")
route.looker:Hide()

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

local function stepAt(index)
    local step = route.steps[index]
    if step == nil then
        step = {}
        route.steps[index] = step
    end
    return step
end

local function gather()
    local count, along = 0, 0
    for _, leg in ipairs(pathlab().GetRoute() or {}) do
        local points = leg.points
        for at = 1, #points - 1 do
            count = count + 1
            local step = stepAt(count)
            local from, to = points[at], points[at + 1]
            step.map, step.ride, step.rough = leg.map, leg.kind == "ride", false
            step.first, step.last = at == 1, at == #points - 1
            step.x, step.y, step.toX, step.toY = from.x, from.y, to.x, to.y
            step.from = along
            along = along + math.sqrt((to.x - from.x) ^ 2 + (to.y - from.y) ^ 2)
            step.to = along
        end
    end
    route.count, route.at, route.x, route.y = count, 1, nil, nil
end

local function sketch(goal)
    local map, x, y = xiv.PaperMap.standing()
    if map ~= goal.map then
        return
    end
    local step = stepAt(1)
    step.map, step.ride, step.rough = map, false, true
    step.first, step.last = true, true
    step.x, step.y, step.toX, step.toY = x, y, goal.x, goal.y
    step.from, step.to = 0, math.sqrt((goal.x - x) ^ 2 + (goal.y - y) ^ 2)
    route.count, route.at, route.x, route.y = 1, 1, nil, nil
end

local function away(step, x, y)
    local dx, dy = step.toX - step.x, step.toY - step.y
    local length = dx * dx + dy * dy
    local t = 0
    if length > 0 then
        t = math.max(0, math.min(1, ((x - step.x) * dx + (y - step.y) * dy) / length))
    end
    return (step.x + dx * t - x) ^ 2 + (step.y + dy * t - y) ^ 2
end

function route.advance(map, x, y)
    if x == route.x and y == route.y then
        return
    end
    route.x, route.y = x, y

    local steps, here = route.steps, route.at
    local index = here
    while index > 1 and steps[here].from - steps[index - 1].to < route.REACH do
        index = index - 1
    end
    local nearest = math.huge
    while index <= route.count and steps[index].from - steps[here].to < route.REACH do
        if steps[index].map == map then
            local distance = away(steps[index], x, y)
            if distance < nearest then
                nearest, route.at = distance, index
            end
        end
        index = index + 1
    end
end

route.looker:SetScript("OnUpdate", function(_, elapsed)
    if pathlab().HasRoute() then
        route.looker:Hide()
        route.planning = nil
        gather()
        tell()
        return
    end

    local early = route.waited < route.GRACE
    route.waited = route.waited + elapsed
    if early and route.waited >= route.GRACE then
        sketch(pathlab().GetGoal())
        tell()
    end
end)

local function heard(event, id)
    if event == "route" and not route.searched then
        route.searched = true
        C_Timer.After(0, findButtons)
    end
    if id == route.goal and event ~= "route" then
        route.goal, route.quest = nil, nil
    end

    local lab = pathlab()
    local goal = lab.GetGoal()
    local planning = goal and goal.state == "planning" and not lab.HasRoute() and goal.id or nil
    if planning and planning == route.planning then
        return
    end
    route.planning, route.waited = planning, 0
    route.looker:SetShown(planning ~= nil)
    gather()
    tell()
end

local function focused()
    local id = C_SuperTrack.GetSuperTrackedQuestID()
    return id ~= 0 and id or nil
end

function route.leading(id)
    local lab = pathlab()
    if lab == nil then
        return xiv.DutyList.waypoint == id and C_Map.HasUserWaypoint()
    elseif route.goal then
        return route.quest == id
    end
    return focused() == id and (route.waiting ~= nil or lab.GetGoal() ~= nil)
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

local function strays(goal, ui, x, y)
    local map, spot = C_Map.GetWorldPosFromMapPos(ui, CreateVector2D(x, y))
    return goal.map ~= map or (goal.x - spot.x) ^ 2 + (goal.y - spot.y) ^ 2 > route.NEAR ^ 2
end

local function lead()
    route.waiting = nil
    local id, goal = route.focus, pathlab().GetGoal()
    local ours = route.goal ~= nil and route.quest == id
    local followed = route.goal == nil and goal and goal.source and string.find(goal.source, route.FOLLOWED, 1, true)
    if goal == nil or route.turned and (ours or followed) then
        local ui, x, y = xiv.QuestFacts.goal(id)
        if ui and (goal == nil or strays(goal, ui, x, y)) then
            route.to(ui, x, y, C_QuestLog.GetTitleForQuestID(id), id)
            return
        elseif ui == nil and ours then
            pathlab().ClearGoal(route.goal)
            return
        end
    end
    tell()
end

local function finished(id)
    local count = C_QuestLog.IsComplete(id) and 1 or 0
    for _, objective in ipairs(C_QuestLog.GetQuestObjectives(id) or {}) do
        if objective.finished then
            count = count + 1
        end
    end
    return count
end

local function attend()
    local id = focused()
    local done = id and finished(id)
    local same = id == route.focus
    if same and done == route.done then
        return
    end

    if route.goal and not same and (route.quest or id) then
        pathlab().ClearGoal(route.goal)
    end
    route.focus, route.done = id, done
    route.turned = id ~= nil and (same or C_QuestLog.IsComplete(id))

    if route.waiting then
        route.waiting:Cancel()
        route.waiting = nil
    end
    if same then
        lead()
        return
    end

    if id then
        route.waiting = C_Timer.NewTimer(route.SETTLE, lead)
    end
    tell()
end

function route.stop(id)
    if pathlab() == nil then
        C_Map.ClearUserWaypoint()
        C_SuperTrack.SetSuperTrackedUserWaypoint(false)
        xiv.DutyList.waypoint = nil
        tell()
        return
    end
    if id and focused() == id then
        C_SuperTrack.SetSuperTrackedQuestID(0)
    end
    if route.goal then
        pathlab().ClearGoal(route.goal)
    end
    attend()
end

function route.toggle(id)
    if route.leading(id) then
        route.stop(id)
    elseif pathlab() then
        if route.goal then
            pathlab().ClearGoal(route.goal)
        end
        C_SuperTrack.SetSuperTrackedQuestID(id)
        route.focus = nil
        attend()
    else
        local ui, x, y = xiv.QuestFacts.goal(id)
        route.to(ui, x, y, C_QuestLog.GetTitleForQuestID(id), id)
    end
end

function route.status(id)
    local lab = pathlab()
    if lab == nil or not route.leading(id) then
        return nil
    end
    local goal, active, yards = lab.GetGoal(), lab.HasRoute()
    if goal == nil then
        return route.PLANNING
    elseif goal.state == "arrived" then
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

function route.link()
    local lab = pathlab()
    if lab == nil or route.linked then
        return
    end
    route.linked = true
    lab.Subscribe(heard)
    xiv.on("SUPER_TRACKING_CHANGED", attend)
    xiv.on("QUEST_LOG_UPDATE", attend)
    attend()
    gather()
    C_Timer.After(0, findButtons)
end

xiv.on("PLAYER_ENTERING_WORLD", route.link)
