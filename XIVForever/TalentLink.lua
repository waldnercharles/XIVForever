local _, xiv = ...

local link = {}
xiv.TalentLink = link

link.SIZE = { core = 2, wide = 14, head = 12, sink = 2, lap = 2 }
link.WAYS = {
    down = { art = "down", near = "TOP", far = "BOTTOM", x = 0, y = 1, turned = false },
    up = { art = "down", near = "BOTTOM", far = "TOP", x = 0, y = -1, turned = true },
    right = { art = "across", near = "LEFT", far = "RIGHT", x = -1, y = 0, turned = false },
    left = { art = "across", near = "RIGHT", far = "LEFT", x = 1, y = 0, turned = true },
}
link.TINTS = { yellow = { 1, 0.88, 0.36 }, gray = { 0.32, 0.32, 0.32 }, locked = { 0.19, 0.19, 0.19 }, red = { 1, 0.32, 0.24 } }

local W, M = xiv.Window, xiv.TalentMotion
local drawn, lit = {}, {}
local talents = nil

local function round(value)
    return math.floor(value + 0.5)
end

local function newArt(edge)
    for _, key in ipairs({ "Line", "ArrowHead", "GhostLine", "GhostArrowHead" }) do
        edge[key]:SetAlpha(0)
    end
    return { down = W.link(edge, "ARTWORK", "down"), across = W.link(edge, "ARTWORK", "across") }
end

local function way(from, to)
    local fromX, fromY = from:GetCenter()
    local toX, toY = to:GetCenter()
    if math.abs(toY - fromY) > math.abs(toX - fromX) then
        return toY < fromY and link.WAYS.down or link.WAYS.up
    end
    return toX > fromX and link.WAYS.right or link.WAYS.left
end

local function seat(edge)
    local from, to = edge:GetStartButton(), edge:GetEndButton()
    if not from:IsRectValid() or not to:IsRectValid() then
        return
    end
    local Z, p, go = link.SIZE, xiv.Layout.pixels(edge), way(from, to)
    local core = math.max(1, round(Z.core * p))
    local k = core / (Z.core * p)
    local wide, long = Z.wide * k, Z.head * k

    local x, y = to:GetCenter()
    local halfX, halfY = to:GetWidth() / 2, to:GetHeight() / 2
    local joinX = x + go.x * (halfX - Z.sink + long)
    local joinY = y + go.y * (halfY - Z.sink + long)
    local shiftX = go.x ~= 0 and round(joinX * p) / p - joinX or (round(x * p - core / 2) + core / 2) / p - x
    local shiftY = go.y ~= 0 and round(joinY * p) / p - joinY or (round(y * p - core / 2) + core / 2) / p - y

    for name, art in pairs(drawn[edge]) do
        art.head:SetShown(name == go.art)
        art.shaft:SetShown(name == go.art)
    end
    local art = drawn[edge][go.art]
    W.turnLink(art, go.art, go.turned)
    art.head:SetSize(go.x ~= 0 and long or wide, go.x ~= 0 and wide or long)
    art.shaft:SetSize(wide, wide)
    art.head:ClearAllPoints()
    art.shaft:ClearAllPoints()
    art.head:SetPoint(go.far, to, go.near, shiftX - go.x * Z.sink, shiftY - go.y * Z.sink)
    art.shaft:SetPoint(go.far, art.head, go.near)
    art.shaft:SetPoint(go.near, from, go.far, go.x ~= 0 and go.x * Z.lap or shiftX, go.y ~= 0 and go.y * Z.lap or shiftY)
end

local function paint(edge)
    local tint = link.TINTS[string.match(edge.Line:GetAtlas(), "%a+$")]
    assert(tint)
    for _, art in pairs(drawn[edge]) do
        art.head:SetVertexColor(tint[1], tint[2], tint[3])
        art.shaft:SetVertexColor(tint[1], tint[2], tint[3])
    end
end

local function sink(edge)
    edge:SetFrameLevel(talents.ButtonsParent:GetFrameLevel() + 1)
end

local function follow(edge)
    local active, before = edge:GetEdgeInfo().isActive, lit[edge]
    local from, to = edge:GetStartButton(), edge:GetEndButton()
    local config = talents:GetConfigID()
    lit[edge] = { config = config, active = active, to = to }
    if active and before and not before.active and before.config == config and before.to == to and edge:IsVisible() then
        M.light(edge, from, to)
    end
    sink(edge)
    seat(edge)
    paint(edge)
end

function link.dress(frame)
    talents = frame
    for edge in talents.edgePool:EnumerateActive() do
        if not drawn[edge] then
            drawn[edge] = newArt(edge)
            hooksecurefunc(edge, "UpdateState", follow)
            follow(edge)
        end
        sink(edge)
        seat(edge)
    end
end
