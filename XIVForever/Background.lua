local _, xiv = ...

local background = {}
xiv.Background = background

background.SHARE = 0.05
background.RUSH = 0.2
background.LEAST = 0.25
background.MOST = 4
background.HIDDEN = { slice = 25, total = 500 }

background.workers = {}
background.deadline = math.huge
background.ease = math.huge
background.hidden = background.HIDDEN.total

local ticker = CreateFrame("Frame")
ticker:Hide()
background.ticker = ticker

function background.breathe()
    if debugprofilestop() > background.deadline then
        coroutine.yield()
    end
end

function background.relax()
    background.deadline = math.min(background.deadline, background.ease)
    background.breathe()
end

function background.add(run, rushed)
    local worker = { run = run, rushed = rushed, pass = nil, due = false }
    background.workers[#background.workers + 1] = worker
    return worker
end

function background.wake(worker)
    worker.due = true
    ticker:Show()
end

local function step(worker)
    if worker.pass == nil then
        worker.due = false
        worker.pass = coroutine.create(worker.run)
    end
    local ok, problem = coroutine.resume(worker.pass)
    if coroutine.status(worker.pass) == "dead" then
        worker.pass = nil
    end
    return not ok and problem or nil
end

local function rushing()
    for _, worker in ipairs(background.workers) do
        if (worker.pass or worker.due) and worker.rushed() then
            return true
        end
    end
    return false
end

local function slice(elapsed, share)
    if background.hidden > 0 then
        return math.min(background.HIDDEN.slice, background.hidden)
    end
    return math.max(background.LEAST, math.min(background.MOST, elapsed * 1000 * share))
end

ticker:SetScript("OnUpdate", function(_, elapsed)
    local rush = rushing()
    if InCombatLockdown() and not rush and background.hidden == 0 then
        return
    end

    local started = debugprofilestop()
    local problem, busy = nil, false
    background.ease = started + slice(elapsed, background.SHARE)
    background.deadline = rush and started + slice(elapsed, background.RUSH) or background.ease
    for _, worker in ipairs(background.workers) do
        while (worker.pass or worker.due) and problem == nil and debugprofilestop() < background.deadline do
            problem = step(worker)
        end
        busy = busy or worker.pass ~= nil or worker.due
    end
    background.deadline, background.ease = math.huge, math.huge
    background.hidden = math.max(0, background.hidden - (debugprofilestop() - started))

    ticker:SetShown(busy)
    assert(problem == nil, problem)
end)

xiv.on("LOADING_SCREEN_ENABLED", function()
    background.hidden = background.HIDDEN.total
end)
xiv.on("LOADING_SCREEN_DISABLED", function()
    background.hidden = 0
end)
