local _, xiv = ...

local tr = xiv.text

local split = {}
xiv.StackSplit = split

split.BOX = { width = 280, full = 130, bare = 96, x = 28, y = 22, size = 12, color = { 238 / 255, 225 / 255, 197 / 255 } }
split.FIELD = { x = 67, y = 47, w = 100, h = 24, text = 12, color = { 1, 1, 1 } }
split.STEP = { size = 28, y = 46, minus = 163, plus = 185, off = 0.5, lit = 1.25 }
split.BUTTON = { width = 100, left = 36, right = 144, y = 84 }

local W, G = xiv.Window, xiv.GameWindow

local frame, skin = nil, nil

local function place(region, x, y)
    region:ClearAllPoints()
    region:SetPoint("TOPLEFT", frame, "TOPLEFT", x, -y)
end

local function dressStep(button, name)
    local P = split.STEP
    for _, region in ipairs({ button:GetRegions() }) do
        region:SetAlpha(0)
    end
    local art = W.icon(button, "ARTWORK", name)
    art:SetAllPoints(button)

    local function paint(lit)
        local shade = not button:IsEnabled() and P.off or lit and P.lit or 1
        art:SetVertexColor(shade, shade, shade)
    end
    button:HookScript("OnEnter", function()
        paint(true)
    end)
    button:HookScript("OnLeave", function()
        paint(false)
    end)
    G.watchEnabled(button, function()
        paint(button:IsMouseOver())
    end)
    button:SetSize(P.size, P.size)
end

local function dressNumber(text)
    local F = split.FIELD
    text:SetDrawLayer("ARTWORK")
    text:SetJustifyH("CENTER")
    W.font(text, F.text)
    text:SetTextColor(F.color[1], F.color[2], F.color[3])
end

local function heading()
    local owner = frame.owner
    if owner.GetBagID and owner:GetBagID() or owner.GetBankTabID then
        return tr("Remove how many from stack?")
    end
    return tr("How many?")
end

local function arrange()
    local B, F, P, N = split.BOX, split.FIELD, split.STEP, split.BUTTON
    frame:SetScale(xiv.Layout.scale(xiv.Dialogs.PREFIX))
    G.layoutPanel(skin, B.width, frame.OkayButton:IsShown() and B.full or B.bare)
    skin.heading:SetText(heading())

    W.layoutInset(skin.field, skin.face, F.x, F.y, F.w, F.h, 1)
    frame.StackSplitText:ClearAllPoints()
    frame.StackSplitText:SetPoint("CENTER", frame, "TOPLEFT", F.x + F.w / 2, -(F.y + F.h / 2))
    frame.StackItemCountText:ClearAllPoints()
    frame.StackItemCountText:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -B.x, -B.y)

    place(frame.LeftButton, P.minus, P.y)
    place(frame.RightButton, P.plus, P.y)
    G.layoutButton(skin.okay, N.width)
    G.layoutButton(skin.cancel, N.width)
    place(frame.OkayButton, N.left, N.y)
    place(frame.CancelButton, N.right, N.y)
end

local function dress()
    local B = split.BOX
    skin = G.dressPanel(frame, frame, { frame.SingleItemSplitBackground, frame.MultiItemSplitBackground, frame.FrameGlow })
    skin.field = W.number(skin.face, "BORDER")
    skin.heading = W.label(skin.face)
    W.font(skin.heading, B.size)
    skin.heading:SetTextColor(B.color[1], B.color[2], B.color[3])
    place(skin.heading, B.x, B.y)

    dressNumber(frame.StackSplitText)
    dressNumber(frame.StackItemCountText)
    dressStep(frame.LeftButton, "minus")
    dressStep(frame.RightButton, "plus")
    skin.okay = G.dressButton(frame.OkayButton)
    skin.cancel = G.dressButton(frame.CancelButton)
end

local function same(entries)
    return entries
end

local function dressPrompts()
    if not skin.prompted and frame.footer.inputLegend then
        skin.prompted = true
        G.dressPrompts(skin, frame.footer.inputLegend, same)
    end
end

function split.setup()
    if xiv.Dialogs.needs() then
        return
    end
    frame = StackSplitFrame
    dress()
    hooksecurefunc(frame, "ChooseFrameType", arrange)
    hooksecurefunc(frame, "FocusGamepad", dressPrompts)
end

xiv.on("PLAYER_LOGIN", split.setup)
