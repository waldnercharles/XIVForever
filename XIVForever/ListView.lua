local _, xiv = ...

local listView = {}
xiv.ListView = listView

local W, L = xiv.Window, xiv.Layout

local function place(view)
    if not xiv.GameWindow.free(view.sheet) then
        return
    end
    local spare = math.max(0, view.total - view.box.height)
    view.offset = math.max(0, math.min(view.offset, spare))
    view.sheet:SetPoint("TOPLEFT", view.clip, "TOPLEFT", 0, L.snap(view.offset, L.pixels(view.clip)))

    local B = view.box
    W.layoutThumb(view.thumb, view.parent, B.thumb, B.y, B.thumbWidth, B.height, B.height / math.max(view.total, B.height),
        spare > 0 and view.offset / spare or 0)
    if view.moved then
        view.moved()
    end
end

function listView.new(parent, box, moved)
    local clip = CreateFrame("Frame", nil, parent)
    W.put(clip, parent, box.x, box.y, box.width, box.height)
    clip:SetClipsChildren(true)
    local sheet = CreateFrame("Frame", nil, clip)
    sheet:SetSize(box.width, box.height)

    local view = { parent = parent, box = box, clip = clip, sheet = sheet, thumb = W.thumb(parent), total = 0, offset = 0, moved = moved }
    parent:EnableMouseWheel(true)
    parent:SetScript("OnMouseWheel", function(_, delta)
        listView.scroll(view, view.offset - delta * box.step)
    end)
    return view
end

function listView.fit(view, total)
    view.total = total
    place(view)
end

function listView.scroll(view, offset)
    view.offset = offset
    place(view)
end

function listView.reveal(view, top, bottom)
    if top < view.offset then
        listView.scroll(view, top)
    elseif bottom > view.offset + view.box.height then
        listView.scroll(view, bottom - view.box.height)
    end
end
