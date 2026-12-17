local _, xiv = ...

local balloons = {}
xiv.Balloons = balloons

balloons.RECT = { 1096, 1216, 140, 208 }
balloons.TAIL = { 1098, 1130, 221, 257 }
balloons.SEAM = 1156
balloons.TEXEL = 0.5
balloons.CAP = 30
balloons.SIZE = 12
balloons.WRAP = 300
balloons.LEFT = 14.7
balloons.RIGHT = 17.2
balloons.TOP = 8.25
balloons.BOTTOM = 13.75
balloons.SCAN = 0.6
balloons.INK = { 0.16, 0.15, 0.13 }
balloons.GAME_LAYER = "BORDER"
balloons.TAIL_LAYER = { "ARTWORK", 7 }
balloons.STRING_LAYER = { "ARTWORK", 0 }
balloons.EVENTS = { "CHAT_MSG_SAY", "CHAT_MSG_YELL", "CHAT_MSG_PARTY", "CHAT_MSG_PARTY_LEADER", "CHAT_MSG_MONSTER_SAY",
    "CHAT_MSG_MONSTER_YELL", "CHAT_MSG_MONSTER_PARTY" }

balloons.skins = {}
balloons.scanUntil = 0
balloons.driver = CreateFrame("Frame")
balloons.driver:Hide()

local function coords(texture, x0, x1, y0, y1)
    local size = xiv.Talk.ATLAS
    texture:SetTexCoord(x0 / size, x1 / size, y0 / size, y1 / size)
end

local function units(frame)
    return UIParent:GetEffectiveScale() * xiv.Layout.unit() / frame:GetEffectiveScale()
end

local function piece(frame, x0, x1, y0, y1)
    local texture = frame:CreateTexture(nil, "BACKGROUND", nil, -8)
    texture:SetTexture(xiv.Talk.ART)
    texture:SetSnapToPixelGrid(false)
    texture:SetTexelSnappingBias(0)
    texture:Hide()
    coords(texture, x0, x1, y0, y1)
    return texture
end

local function build(frame)
    local skin = { pieces = {}, on = false, said = nil, w = 0, h = 0 }
    local r, c = balloons.RECT, balloons.CAP
    local xs = { r[1], r[1] + c, r[2] - c, r[2] }
    local ys = { r[3], r[3] + c, r[4] - c, r[4] }
    for row = 1, 2 do
        for col = 1, 3 do
            skin.pieces[#skin.pieces + 1] = piece(frame, xs[col], xs[col + 1], ys[row], ys[row + 1])
        end
    end
    skin.pieces[7] = piece(frame, xs[1], xs[2], ys[3], ys[4])
    skin.pieces[8] = piece(frame, xs[2], balloons.SEAM, ys[3], ys[4])
    skin.pieces[9] = piece(frame, balloons.SEAM, xs[3], ys[3], ys[4])
    skin.pieces[10] = piece(frame, xs[3], xs[4], ys[3], ys[4])
    local t = balloons.TAIL
    skin.tail = piece(frame, t[1], t[2], t[3], t[4])
    skin.text = frame:CreateFontString(nil, "ARTWORK")
    skin.text:SetFont(xiv.Talk.FONT, balloons.SIZE * units(frame), "")
    skin.text:SetJustifyH("CENTER")
    skin.text:SetNonSpaceWrap(true)
    skin.text:SetShadowOffset(0, 0)
    skin.text:SetTextColor(balloons.INK[1], balloons.INK[2], balloons.INK[3])
    skin.text:Hide()
    balloons.skins[frame] = skin
    return skin
end

local function put(frame, texture, x, y, w, h, shown)
    texture:ClearAllPoints()
    texture:SetPoint("TOPLEFT", frame, "BOTTOM", x, y)
    texture:SetSize(math.max(0.01, w), math.max(0.01, h))
    texture:SetShown(shown)
end

function balloons.layout(frame)
    local skin = balloons.skins[frame]
    local u = units(frame)
    local k = u * balloons.TEXEL
    local shown = skin.w > 0
    local t = balloons.TAIL
    local tw, th = (t[2] - t[1]) * k, (t[4] - t[3]) * k

    local narrowest = 2 * (balloons.CAP * k + tw / 2 - math.min(balloons.LEFT, balloons.RIGHT) * u)
    local w = math.max(skin.w, narrowest)
    local left = -w / 2 - balloons.LEFT * u
    local width = w + (balloons.LEFT + balloons.RIGHT) * u
    local height = skin.h + (balloons.TOP + balloons.BOTTOM) * u

    local cap = math.min(balloons.CAP * k, width / 2, height / 2)
    local xs = { 0, cap, width - cap }
    local ws = { cap, width - 2 * cap, cap }
    local ys = { 0, cap }
    local hs = { cap, height - 2 * cap }
    for row = 1, 2 do
        for col = 1, 3 do
            put(frame, skin.pieces[(row - 1) * 3 + col], left + xs[col], height - ys[row], ws[col], hs[row], shown)
        end
    end

    local a, b = -tw / 2, tw / 2
    put(frame, skin.pieces[7], left, cap, cap, cap, shown)
    put(frame, skin.pieces[8], left + cap, cap, a - left - cap, cap, shown)
    put(frame, skin.tail, a, cap, tw, th, shown)
    put(frame, skin.pieces[9], b, cap, left + width - cap - b, cap, shown)
    put(frame, skin.pieces[10], left + width - cap, cap, cap, cap, shown)

    skin.text:ClearAllPoints()
    skin.text:SetPoint("BOTTOM", frame, "BOTTOM", 0, balloons.BOTTOM * u)
    skin.text:SetShown(shown)
end

local function dress(frame, skin, on)
    skin.on = on
    if on then
        frame:DisableDrawLayer(balloons.GAME_LAYER)
        frame.Tail:SetDrawLayer(balloons.GAME_LAYER)
        frame.String:SetDrawLayer(balloons.GAME_LAYER)
        return
    end
    skin.said, skin.w, skin.h = nil, 0, 0
    for _, piece in ipairs(skin.pieces) do
        piece:Hide()
    end
    skin.tail:Hide()
    skin.text:Hide()
    frame:EnableDrawLayer(balloons.GAME_LAYER)
    frame.Tail:SetDrawLayer(balloons.TAIL_LAYER[1], balloons.TAIL_LAYER[2])
    frame.String:SetDrawLayer(balloons.STRING_LAYER[1], balloons.STRING_LAYER[2])
end

local function sync(frame)
    local skin = balloons.skins[frame] or build(frame)
    if not skin.on then
        dress(frame, skin, true)
    end

    local said = frame.String:GetText()
    if said and said ~= "" and said ~= skin.said then
        local u = units(frame)
        skin.said = said
        skin.text:SetFont(xiv.Talk.FONT, balloons.SIZE * u, "")
        skin.text:SetWidth(balloons.WRAP * u)
        skin.text:SetText(said)
    end

    local w, h = skin.text:GetWrappedWidth(), skin.text:GetStringHeight()
    if skin.said and (w ~= skin.w or h ~= skin.h) then
        skin.w, skin.h = w, h
        balloons.layout(frame)
    end
end

function balloons.scan()
    for _, bubble in ipairs(C_ChatBubbles.GetAllChatBubbles(false)) do
        sync(bubble:GetChildren())
    end
end

balloons.driver:SetScript("OnUpdate", function(self)
    balloons.scan()
    if GetTime() > balloons.scanUntil then
        self:Hide()
    end
end)

local function heard()
    if not xiv.setting("balloons") then
        return
    end
    balloons.scanUntil = GetTime() + balloons.SCAN
    balloons.driver:Show()
end

for _, event in ipairs(balloons.EVENTS) do
    xiv.on(event, heard)
end

function balloons.changed()
    if xiv.setting("balloons") then
        return
    end
    balloons.driver:Hide()
    for frame, skin in pairs(balloons.skins) do
        if skin.on then
            dress(frame, skin, false)
        end
    end
end

xiv.on("PLAYER_LOGIN", function()
    xiv.loadFont(xiv.Talk.FONT)
end)
