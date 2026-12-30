local _, xiv = ...

local badge = {}
xiv.ClassBadge = badge

badge.GOLD = { 216 / 255, 187 / 255, 125 / 255 }
badge.CREAM = { 238 / 255, 225 / 255, 197 / 255 }
badge.NAME = { gap = 10, y = 24.3, size = 23, icon = 30, middle = 22.5, space = 1 }
badge.LEVEL = { y = 27, size = 11.5, gap = 2 }
badge.SEARCH = { gap = 18, width = 150, after = 18, least = 100 }

local W, G = xiv.Window, xiv.GameWindow

function badge.letters(label, size, text)
    W.font(label, size, xiv.labelFont("Cinzel-Regular.ttf", text))
    label:SetText(text)
end

function badge.new(host)
    return { host = host, field = nil, icon = xiv.JobIcons.new(host, "ARTWORK", badge.NAME.icon),
        level = W.text(host, "RIGHT", badge.LEVEL.size, badge.CREAM), name = W.text(host, "RIGHT", badge.NAME.size, badge.GOLD) }
end

function badge.player()
    local name, class = UnitClass("player")
    return { name = name, class = class, level = UnitLevel("player") }
end

local function write(art, right, who)
    local N, V, host = badge.NAME, badge.LEVEL, art.host
    badge.letters(art.name, N.size, who.name)
    art.name:SetPoint("RIGHT", host, "TOPLEFT", right, -N.y)
    xiv.JobIcons.paint(art.icon, xiv.JobIcons.glyph(xiv.JobIcons.of(who.class)), nil, who.class, "icon")
    xiv.JobIcons.show(art.icon, true)

    local level = who.level and xiv.capitals(string.format(UNIT_LEVEL_TEMPLATE, who.level)) or ""
    W.font(art.level, V.size, xiv.labelFont("MiedingerMedium.ttf", level))
    art.level:SetText(level)
    local left = right - art.name:GetStringWidth() - N.space - N.icon
    art.icon:SetPoint("TOPLEFT", host, "TOPLEFT", left, -(N.middle - N.icon / 2))
    art.level:SetPoint("RIGHT", host, "TOPLEFT", left - V.gap, -V.y)
    return left
end

local function placeSearch(art, skin, box, left)
    local F, V = badge.SEARCH, badge.LEVEL
    local start = G.TITLE.x + W.TITLE.x + skin.title:GetStringWidth() + F.after
    local right = left - V.gap - art.level:GetStringWidth()
    art.level:SetShown(right - F.gap - start >= F.least)
    if not art.level:IsShown() then
        right = left
    end
    art.field = art.field or G.dressSearch(box)
    box:ClearAllPoints()
    box:SetPoint("TOPRIGHT", art.host, "TOPLEFT", right - F.gap, -G.SEARCH.y)
    G.layoutField(art.field, box, math.min(F.width, right - F.gap - start), G.SEARCH.height)
end

function badge.arrange(art, skin, box, who)
    placeSearch(art, skin, box, write(art, skin.face:GetWidth() - G.ROUND.x - G.ROUND.size / 2 - badge.NAME.gap, who))
end
