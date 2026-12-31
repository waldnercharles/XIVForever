local _, xiv = ...

local outline = {}
xiv.Outline = outline

outline.CELLS = 6000
outline.CELL = 6
outline.GATHER = 70
outline.PAD = 24
outline.HOLE = 3600
outline.SPECK = 60
outline.SOFTEN = 12
outline.ROUND = 18
outline.FIT = 0.15
outline.RUN = 24
outline.FILL_FIT = 0.4
outline.SCAN = { columns = 96, rows = 64 }
outline.HALVINGS = 4
outline.FAR = 1e6
outline.BAND = 6

local cover = {}
local field = {}
local lineTop, lineBottom, lineX, lineSlope, lineNext = {}, {}, {}, {}, {}
local live, across, open = {}, {}, {}
local leftLow, leftHigh, rightLow, rightHigh = {}, {}, {}, {}

function outline.breathe()
end

local function gatherSpots(points, left, top, cell, columns)
    local taken, spots = {}, {}
    for at = 1, #points, 2 do
        local column = math.floor((points[at] - left) / cell + 0.5)
        local row = math.floor((points[at + 1] - top) / cell + 0.5)
        local spot = row * columns + column + 1
        if not taken[spot] then
            taken[spot] = true
            spots[#spots + 1] = spot
        end
    end

    return spots, taken
end

local function coverAround(spots, taken, columns, cells, reach)
    local starts, stops, rows = {}, {}, 0
    for down = -math.floor(reach), math.floor(reach) do
        local wide = math.floor(math.sqrt(reach * reach - down * down))
        rows = rows + 1
        starts[rows], stops[rows] = down * columns - wide, down * columns + wide + 1
    end

    for at = 1, cells do
        cover[at] = 0
    end
    for index = 1, #spots do
        local spot = spots[index]
        if taken[spot - 1] and taken[spot + 1] and taken[spot - columns] and taken[spot + columns] then
            cover[spot] = cover[spot] + 1
            cover[spot + 1] = cover[spot + 1] - 1
        else
            for row = 1, rows do
                local start, stop = spot + starts[row], spot + stops[row]
                cover[start] = cover[start] + 1
                cover[stop] = cover[stop] - 1
            end
        end
    end

    local far, run = outline.FAR, 0
    for at = 1, cells do
        run = run + cover[at]
        field[at] = run > 0 and far or 0
    end
end

local function stampLine(at, step, reach)
    for away = 1, reach do
        local cell = at + away * step
        local value = field[cell]
        if value == 0 then
            return
        end
        if value > away * away then
            field[cell] = away * away
        end
    end
end

local function stampCorner(at, shifts, squares)
    for index = 1, #squares do
        local cell, square = at + shifts[index], squares[index]
        if field[cell] > square then
            field[cell] = square
        end
    end
end

local function measureFromEdge(columns, rows, reach)
    local squares, rightDown, rightUp, leftDown, leftUp = {}, {}, {}, {}, {}
    for down = 1, math.floor(reach) do
        for across = 1, math.floor(math.sqrt(reach * reach - down * down)) do
            local count = #squares + 1
            squares[count] = down * down + across * across
            rightDown[count], rightUp[count] = across + down * columns, across - down * columns
            leftDown[count], leftUp[count] = down * columns - across, -down * columns - across
        end
    end

    local line = math.floor(reach)
    for row = 1, rows - 2 do
        for at = row * columns + 2, (row + 1) * columns - 1 do
            if field[at] == 0 then
                local left, right = field[at - 1] > 0, field[at + 1] > 0
                local up, down = field[at - columns] > 0, field[at + columns] > 0
                if left then
                    stampLine(at, -1, line)
                end
                if right then
                    stampLine(at, 1, line)
                end
                if up then
                    stampLine(at, -columns, line)
                    if left then
                        stampCorner(at, leftUp, squares)
                    end
                    if right then
                        stampCorner(at, rightUp, squares)
                    end
                end
                if down then
                    stampLine(at, columns, line)
                    if left then
                        stampCorner(at, leftDown, squares)
                    end
                    if right then
                        stampCorner(at, rightDown, squares)
                    end
                end
            end
        end
        outline.breathe()
    end
end

local function trace(columns, rows, level, cut)
    local after, edges = {}, {}
    local px, py = {}, {}
    local value, corner = {}, {}
    local edge = {}

    for row = 1, rows - 1 do
        local first = (row - 1) * columns + 1
        local upper, lower = field[first] >= level, field[first + columns] >= level
        for at = first, first + columns - 2 do
            local nextUpper, nextLower = field[at + 1] >= level, field[at + columns + 1] >= level
            if upper ~= lower or upper ~= nextUpper or upper ~= nextLower then
                corner[1], corner[2], corner[3], corner[4] = at, at + 1, at + columns + 1, at + columns
                value[1], value[2], value[3], value[4] = field[at], field[at + 1], field[at + columns + 1], field[at + columns]
                edge[1], edge[2], edge[3], edge[4] = 2 * at, 2 * at + 3, 2 * (at + columns), 2 * at + 1
                local enters, enter = 0, nil
                for side = 1, 4 do
                    local near, next = value[side], value[side % 4 + 1]
                    if (near >= level) ~= (next >= level) then
                        local key = edge[side]
                        if px[key] == nil then
                            local ax, ay = (corner[side] - 1) % columns, math.floor((corner[side] - 1) / columns)
                            local bx, by = (corner[side % 4 + 1] - 1) % columns, math.floor((corner[side % 4 + 1] - 1) / columns)
                            local share = cut(near, next, ax, ay, bx, by)
                            px[key], py[key] = ax + share * (bx - ax), ay + share * (by - ay)
                        end
                        if near < level then
                            enters, enter = enters + 1, key
                        end
                    end
                end
                for side = 1, 4 do
                    if value[side] >= level and value[side % 4 + 1] < level then
                        after[edge[side]] = enters == 1 and enter or edge[(side + 2) % 4 + 1]
                        edges[#edges + 1] = edge[side]
                    end
                end
            end
            upper, lower = nextUpper, nextLower
        end
        outline.breathe()
    end

    local loops = {}
    for _, start in ipairs(edges) do
        if after[start] then
            local loop, key = {}, start
            while after[key] do
                loop[#loop + 1], loop[#loop + 2] = px[key], py[key]
                key, after[key] = after[key], nil
            end
            loops[#loops + 1] = loop
        end
    end
    return loops
end

function outline.size(loop)
    local sum = 0
    local x, y = loop[#loop - 1], loop[#loop]
    for at = 1, #loop, 2 do
        sum = sum + x * loop[at + 1] - loop[at] * y
        x, y = loop[at], loop[at + 1]
    end
    return sum / 2
end

local function respace(loop, gap)
    local length = 0
    local x, y = loop[#loop - 1], loop[#loop]
    for at = 1, #loop, 2 do
        length = length + math.sqrt((loop[at] - x) ^ 2 + (loop[at + 1] - y) ^ 2)
        x, y = loop[at], loop[at + 1]
    end
    local count = math.max(12, math.floor(length / gap + 0.5))
    local step = length / count

    local out, made = {}, 0
    local passed = 0
    x, y = loop[#loop - 1], loop[#loop]
    for at = 1, #loop, 2 do
        local tx, ty = loop[at], loop[at + 1]
        local span = math.sqrt((tx - x) ^ 2 + (ty - y) ^ 2)
        while made < count and made * step <= passed + span do
            local share = span > 0 and (made * step - passed) / span or 0
            out[2 * made + 1], out[2 * made + 2] = x + share * (tx - x), y + share * (ty - y)
            made = made + 1
        end
        passed = passed + span
        x, y = tx, ty
    end
    return out, step
end

local function soften(loop, spread)
    local wide = math.ceil(2.5 * spread)
    local weights, total = {}, 1
    for off = 1, wide do
        weights[off] = math.exp(-off * off / (2 * spread * spread))
        total = total + 2 * weights[off]
    end

    local count = #loop / 2
    local xs, ys = {}, {}
    for at = 1, count + 2 * wide do
        local near = (at - wide - 1) % count
        xs[at], ys[at] = loop[2 * near + 1], loop[2 * near + 2]
    end

    local out = {}
    for at = 1, count do
        local middle = at + wide
        local x, y = xs[middle], ys[middle]
        for off = 1, wide do
            local weight, before, behind = weights[off], middle - off, middle + off
            x, y = x + weight * (xs[before] + xs[behind]), y + weight * (ys[before] + ys[behind])
        end
        out[2 * at - 1], out[2 * at] = x / total, y / total
    end
    return out
end

local function strays(loop, first, last, fit)
    local count = #loop / 2
    local x, y = loop[2 * first + 1], loop[2 * first + 2]
    local to = last % count
    local dx, dy = loop[2 * to + 1] - x, loop[2 * to + 2] - y
    local most = fit * math.sqrt(dx * dx + dy * dy)
    for at = first + 1, last - 1 do
        if math.abs((loop[2 * at + 1] - x) * dy - (loop[2 * at + 2] - y) * dx) > most then
            return true
        end
    end
    return false
end

local function thin(loop, fit)
    local count, out = #loop / 2, {}
    local at = 0
    while at < count do
        out[#out + 1], out[#out + 2] = loop[2 * at + 1], loop[2 * at + 2]
        local next = at + 1
        while next < count and next - at < outline.RUN and not strays(loop, at, next + 1, fit) do
            next = next + 1
        end
        at = next
    end
    return out
end

local function finish(loops, left, top, cell, spread)
    local out = {}
    for _, loop in ipairs(loops) do
        for at = 1, #loop, 2 do
            loop[at], loop[at + 1] = left + loop[at] * cell, top + loop[at + 1] * cell
        end
        local size = outline.size(loop)
        if size > outline.SPECK or size < -outline.HOLE then
            local even, step = respace(loop, outline.CELL)
            outline.breathe()
            local soft = soften(even, spread / step)
            outline.breathe()
            local slim = thin(soft, outline.FIT)
            if #slim > 4 then
                out[#out + 1] = slim
            end
            outline.breathe()
        end
    end
    return out
end

function outline.around(points)
    local gather = outline.GATHER
    local left, right, top, bottom = math.huge, -math.huge, math.huge, -math.huge
    for at = 1, #points, 2 do
        left, right = math.min(left, points[at]), math.max(right, points[at])
        top, bottom = math.min(top, points[at + 1]), math.max(bottom, points[at + 1])
    end
    local wide, tall = right - left + 2 * gather, bottom - top + 2 * gather
    local cell = math.max(outline.CELL, math.sqrt(wide * tall / outline.CELLS))
    left, top = left - gather - 2 * cell, top - gather - 2 * cell
    local columns, rows = math.ceil(wide / cell) + 5, math.ceil(tall / cell) + 5

    local spots, taken = gatherSpots(points, left, top, cell, columns)
    local level = (gather - outline.PAD) / cell + 0.5
    outline.breathe()
    coverAround(spots, taken, columns, columns * rows, gather / cell)
    outline.breathe()
    measureFromEdge(columns, rows, level + 1)

    local function between(near, next)
        local from = math.sqrt(near)
        return (from - level) / (from - math.sqrt(next))
    end
    return finish(trace(columns, rows, level * level, between), left, top, cell, math.min(outline.SOFTEN, 1.5 * cell))
end

local function scanCoarse(inside, left, top, wide, tall)
    local scan, hits = outline.SCAN, {}
    local first, last, high, low = nil, nil, nil, nil
    for row = 0, scan.rows do
        for column = 0, scan.columns do
            local hit = inside(left + column * wide, top + row * tall)
            hits[row * (scan.columns + 1) + column] = hit
            if hit then
                first, last = math.min(first or column, column), math.max(last or column, column)
                high, low = high or row, row
            end
        end
        outline.breathe()
    end
    return hits, first, last, high, low
end

local function settledAround(hits, column, row)
    local scan = outline.SCAN
    local hit = hits[row * (scan.columns + 1) + column] or false
    for near = math.max(row - 1, 0), math.min(row + 2, scan.rows) do
        for beside = math.max(column - 1, 0), math.min(column + 2, scan.columns) do
            if hits[near * (scan.columns + 1) + beside] ~= hit then
                return nil
            end
        end
    end
    return hit
end

function outline.within(inside, left, top, right, bottom)
    local scan = outline.SCAN
    local wide, tall = (right - left) / scan.columns, (bottom - top) / scan.rows
    local hits, first, last, high, low = scanCoarse(inside, left, top, wide, tall)
    if first == nil then
        return {}
    end

    local x, y = left + (first - 1) * wide, top + (high - 1) * tall
    local width, height = (last - first + 2) * wide, (low - high + 2) * tall
    local cell = math.max(outline.CELL, math.sqrt(width * height / outline.CELLS))
    local columns, rows = math.ceil(width / cell) + 3, math.ceil(height / cell) + 3
    x, y = x - cell, y - cell
    for row = 0, rows - 1 do
        local py = y + row * cell
        local down = math.floor((py - top) / tall)
        local seen, settled = nil, nil
        for column = 0, columns - 1 do
            local px = x + column * cell
            local across = math.floor((px - left) / wide)
            if across ~= seen then
                seen, settled = across, settledAround(hits, across, down)
            end
            local hit = settled
            if hit == nil then
                hit = inside(px, py)
            end
            field[row * columns + column + 1] = hit and 1 or 0
        end
        outline.breathe()
    end

    local function edge(near, _, ax, ay, bx, by)
        local low, high = 0, 1
        for _ = 1, outline.HALVINGS do
            local middle = (low + high) / 2
            local hit = inside(x + (ax + middle * (bx - ax)) * cell, y + (ay + middle * (by - ay)) * cell)
            if hit == (near == 1) then
                low = middle
            else
                high = middle
            end
        end
        return (low + high) / 2
    end
    return finish(trace(columns, rows, 0.5, edge), x, y, cell, outline.ROUND)
end

local function sortLive(count, middle)
    for at = 1, count do
        local line = live[at]
        local x = lineX[line] + lineSlope[line] * (middle - lineTop[line])
        local back = at - 1
        while back > 0 and across[back] > x do
            live[back + 1], across[back + 1] = live[back], across[back]
            back = back - 1
        end
        live[back + 1], across[back + 1] = line, x
    end
end

local function dropEnded(count, top)
    local kept = 0
    for at = 1, count do
        local line = live[at]
        if lineBottom[line] > top then
            kept = kept + 1
            live[kept] = line
        end
    end
    return kept
end

local function openBand(bands, slot, top, bottom, leftTop, leftBottom, rightTop, rightBottom, fit)
    local at, tall, left, right = #bands, bottom - top, leftBottom - leftTop, rightBottom - rightTop
    bands[at + 1], bands[at + 2], bands[at + 3], bands[at + 4] = top, bottom, leftTop, leftBottom
    bands[at + 5], bands[at + 6] = rightTop, rightBottom
    open[slot] = at
    leftLow[slot], leftHigh[slot] = (left - fit) / tall, (left + fit) / tall
    rightLow[slot], rightHigh[slot] = (right - fit) / tall, (right + fit) / tall
end

local function grow(bands, slot, bottom, leftTop, leftBottom, rightTop, rightBottom, fit)
    local at = open[slot]
    if math.abs(leftTop - bands[at + 4]) > 1e-6 or math.abs(rightTop - bands[at + 6]) > 1e-6 then
        return false
    end
    local tall, left, right = bottom - bands[at + 1], leftBottom - bands[at + 3], rightBottom - bands[at + 5]
    local leftSlope, rightSlope = left / tall, right / tall
    if leftSlope < leftLow[slot] or leftSlope > leftHigh[slot] or rightSlope < rightLow[slot] or rightSlope > rightHigh[slot] then
        return false
    end
    leftLow[slot], leftHigh[slot] = math.max(leftLow[slot], (left - fit) / tall), math.min(leftHigh[slot], (left + fit) / tall)
    rightLow[slot], rightHigh[slot] = math.max(rightLow[slot], (right - fit) / tall), math.min(rightHigh[slot], (right + fit) / tall)
    bands[at + 2], bands[at + 4], bands[at + 6] = bottom, leftBottom, rightBottom
    return true
end

local function gatherLines(loops)
    local starting, levels, lines = {}, {}, 0
    for _, loop in ipairs(loops) do
        local x, y = loop[#loop - 1], loop[#loop]
        for at = 1, #loop, 2 do
            local tx, ty = loop[at], loop[at + 1]
            if y ~= ty then
                lines = lines + 1
                local top = math.min(y, ty)
                lineTop[lines], lineBottom[lines] = top, math.max(y, ty)
                lineX[lines], lineSlope[lines] = y < ty and x or tx, (tx - x) / (ty - y)
                lineNext[lines], starting[top] = starting[top] or 0, lines
            end
            levels[#levels + 1] = ty
            x, y = tx, ty
        end
        outline.breathe()
    end
    table.sort(levels)
    outline.breathe()
    return starting, levels
end

function outline.bands(loops, fit)
    local starting, levels = gatherLines(loops)
    local bands, count = {}, 0
    for index = 1, #levels - 1 do
        local top, bottom = levels[index], levels[index + 1]
        if top < bottom then
            local before = count
            count = dropEnded(count, top)
            local line = starting[top] or 0
            while line > 0 do
                count = count + 1
                live[count] = line
                line = lineNext[line]
            end
            sortLive(count, (top + bottom) / 2)

            for slot = 1, count / 2 do
                local a, b = live[2 * slot - 1], live[2 * slot]
                local leftTop, leftBottom = lineX[a] + lineSlope[a] * (top - lineTop[a]), lineX[a] + lineSlope[a] * (bottom - lineTop[a])
                local rightTop, rightBottom = lineX[b] + lineSlope[b] * (top - lineTop[b]), lineX[b] + lineSlope[b] * (bottom - lineTop[b])
                if count ~= before or not grow(bands, slot, bottom, leftTop, leftBottom, rightTop, rightBottom, fit) then
                    openBand(bands, slot, top, bottom, leftTop, leftBottom, rightTop, rightBottom, fit)
                end
            end
            outline.breathe()
        end
    end
    return bands
end
