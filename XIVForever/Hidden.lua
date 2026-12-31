local _, xiv = ...

local hidden = {}
xiv.Hidden = hidden

hidden.SETTLE = 5
hidden.EVERY = 0.2
hidden.WIDTH = 100
hidden.WHITE = "Interface\\Buttons\\WHITE8X8"

hidden.askers = {}
hidden.fed = {}
hidden.frames = 0
hidden.nextAt = 0
hidden.reading = false
hidden.driver = nil

local function empty()
    for _, question in ipairs(hidden.fed) do
        question.bar:SetMinMaxValues(0, 1)
        question.bar:SetValue(0)
    end
    wipe(hidden.fed)
    hidden.reading = false
    hidden.frames = 0
end

local function feed(now)
    hidden.nextAt = now + hidden.EVERY
    hidden.frames = 0
    hidden.reading = true
    for _, asker in ipairs(hidden.askers) do
        if asker.on then
            asker.ask()
        end
    end
end

local function read(now)
    local changed = false
    for _, question in ipairs(hidden.fed) do
        changed = changed or question.over ~= question.crossed
        question.over = question.crossed
    end
    empty()
    for _, asker in ipairs(hidden.askers) do
        if asker.on then
            asker.heard(now, changed)
        end
    end
end

local function onUpdate()
    hidden.frames = hidden.frames + 1
    if hidden.frames < hidden.SETTLE then
        return
    end
    local now = GetTime()
    if hidden.reading then
        read(now)
    elseif now >= hidden.nextAt then
        feed(now)
    end
end

local function build()
    hidden.driver = CreateFrame("Frame", nil, UIParent)
    hidden.driver:Hide()
    hidden.driver:SetScript("OnUpdate", onUpdate)
end

function hidden.asker(ask, heard)
    if not hidden.driver then
        build()
    end
    local asker = { ask = ask, heard = heard, on = false }
    hidden.askers[#hidden.askers + 1] = asker
    return asker
end

function hidden.question(value, width)
    local bar = CreateFrame("StatusBar", nil, hidden.driver)
    bar:SetSize(hidden.WIDTH, 1)
    bar:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", 0, 0)
    bar:SetStatusBarTexture(hidden.WHITE)
    bar:SetAlpha(0)
    bar:SetMinMaxValues(0, 1)
    bar:SetValue(0)

    local edge = CreateFrame("Frame", nil, hidden.driver)
    edge:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, 0)
    edge:SetPoint("BOTTOMRIGHT", bar:GetStatusBarTexture(), "BOTTOMRIGHT", 0, 0)

    local question = { bar = bar, value = value, width = width, limit = 0, over = nil, crossed = false }
    edge:SetScript("OnSizeChanged", function() question.crossed = true end)
    return question
end

function hidden.ask(question, limit)
    question.crossed = false
    question.limit = limit
    question.bar:SetMinMaxValues(limit, limit + question.width)
    question.bar:SetValue(question.value())
    hidden.fed[#hidden.fed + 1] = question
end

function hidden.restart()
    empty()
    hidden.nextAt = 0
end

function hidden.turn(asker, on)
    if asker.on == on then
        return
    end
    asker.on = on
    hidden.restart()

    local wanted = false
    for _, other in ipairs(hidden.askers) do
        wanted = wanted or other.on
    end
    hidden.driver:SetShown(wanted)
end
