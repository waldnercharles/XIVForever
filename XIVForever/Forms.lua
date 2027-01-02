local _, xiv = ...

local forms = {}
xiv.Forms = forms

forms.CHECK = { size = 16, gap = 6, text = 12, lit = 0.35, dim = 0.45 }
forms.DROP = { height = 24, arrow = 8, left = 12, text = 24, right = 12, size = 12, on = { 1, 1, 1 }, off = { 0.5, 0.5, 0.5 } }
forms.ENTRY = { height = 24, pad = 6 }
forms.LANGUAGE = -3
forms.COMMENT = { pad = 6, size = 12, leading = 4, hint = { 0.64, 0.63, 0.63 },
    border = { "TopLeftTex", "TopRightTex", "TopTex", "BottomLeftTex", "BottomRightTex", "BottomTex", "LeftTex", "RightTex", "MiddleTex" } }

local W, G, F = xiv.Window, xiv.GameWindow, xiv.Field

function forms.mark(texture, alpha)
    local part = xiv.MenuView.PARTS.check
    texture:SetTexture(xiv.MenuView.TEXTURES .. part.file)
    texture:SetTexCoord(part.on[1] / part.w, part.on[2] / part.w, part.on[3] / part.h, part.on[4] / part.h)
    texture:SetAlpha(alpha or 1)
end

function forms.check(button)
    local C, part, draw = forms.CHECK, xiv.MenuView.PARTS.check, xiv.MenuView.draw
    G.quiet(button)
    button:SetSize(C.size, C.size)
    draw.image(button, "BACKGROUND", part, part.box):SetAllPoints(button)
    local lit = draw.image(button, "HIGHLIGHT", part, part.box)
    lit:SetAllPoints(button)
    lit:SetBlendMode("ADD")
    lit:SetAlpha(C.lit)
    for _, mark in pairs({ on = button:GetCheckedTexture(), off = button:GetDisabledCheckedTexture() }) do
        forms.mark(mark)
        mark:ClearAllPoints()
        mark:SetAllPoints(button)
    end
    G.watchEnabled(button, function(enabled)
        button:SetAlpha(enabled and 1 or C.dim)
    end)
end

function forms.checkLabel(button, text, color)
    local C = forms.CHECK
    local label = W.text(button, "LEFT", C.text, color)
    label:SetPoint("LEFT", button, "RIGHT", C.gap, 0)
    label:SetText(text)
    button:SetHitRectInsets(0, -(C.gap + label:GetStringWidth()), 0, 0)
    return label
end

local function paintDrop(drop, lit)
    local D, enabled = forms.DROP, drop.button:IsEnabled()
    local shade = not enabled and 0.6 or lit and 1.25 or 1
    for _, piece in ipairs({ drop.art.left, drop.art.middle, drop.art.right, drop.arrow }) do
        piece:SetVertexColor(shade, shade, shade)
    end
    W.ink(drop.button.Text, enabled and D.on or D.off)
end

function forms.drop(button)
    local D, part, draw = forms.DROP, xiv.MenuView.PARTS.drop, xiv.MenuView.draw
    xiv.park(button.Background, xiv.hiddenParent)
    xiv.park(button.Arrow, xiv.hiddenParent)
    local drop = { button = button, art = draw.threeSlice(button, "ARTWORK", part, part.field, part.cap), arrow = draw.image(button, "OVERLAY", part, part.arrow) }
    drop.arrow:SetSize(D.arrow, D.arrow)
    drop.arrow:SetPoint("LEFT", button, "LEFT", D.left, 0)

    W.font(button.Text, D.size)
    button.Text:SetJustifyH("LEFT")
    button.Text:SetShadowColor(0, 0, 0, 0.85)
    button.Text:SetShadowOffset(1, -1)
    hooksecurefunc(button, "OnButtonStateChanged", function()
        paintDrop(drop, button:IsMouseMotionFocus())
    end)
    button:HookScript("OnEnter", function()
        paintDrop(drop, true)
    end)
    button:HookScript("OnLeave", function()
        paintDrop(drop, false)
    end)
    paintDrop(drop, false)
    return drop
end

function forms.fitDrop(drop, width)
    local D, button = forms.DROP, drop.button
    button:SetSize(width, D.height)
    button.Text:ClearAllPoints()
    button.Text:SetPoint("LEFT", button, "LEFT", D.text, 0)
    button.Text:SetPoint("RIGHT", button, "RIGHT", -D.right, 0)
    xiv.MenuView.draw.layoutThree(drop.art, button, 0, 0, width, D.height)
end

function forms.putDrop(drop, parent, x, y, width)
    drop.button:ClearAllPoints()
    drop.button:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
    forms.fitDrop(drop, width)
end

function forms.comment(scroll, holder)
    local C, box = forms.COMMENT, scroll.EditBox
    for _, key in ipairs(C.border) do
        scroll[key]:SetAlpha(0)
    end
    W.font(box, C.size)
    box:SetTextColor(unpack(F.TEXT.color))
    box:SetSpacing(C.leading)
    W.font(box.Instructions, C.size)
    box.Instructions:SetSpacing(C.leading)
    W.ink(box.Instructions, C.hint)
    return { scroll = scroll, holder = holder, plate = F.plate(box, holder) }
end

function forms.putComment(comment, x, y, width, height)
    local pad, scroll = forms.COMMENT.pad, comment.scroll
    scroll:ClearAllPoints()
    scroll:SetPoint("TOPLEFT", comment.holder, "TOPLEFT", x + pad, -(y + pad))
    scroll:SetSize(width - 2 * pad, height - 2 * pad)
    scroll.EditBox:SetWidth(width - 2 * pad)
    scroll.EditBox.Instructions:SetWidth(width - 2 * pad)
    for _, art in ipairs({ comment.plate.back, comment.plate.ring }) do
        W.layoutInset(art, comment.holder, x, y, width, height, 1)
    end
end

local function refont(label)
    local _, size = label:GetFont()
    local _, green, blue = label:GetTextColor()
    W.font(label, size)
    if green > 0.75 and blue < 0.1 then
        W.ink(label, xiv.CardList.CREAM)
    end
end

local function back(frame)
    W.layoutInset(W.field(frame, "BACKGROUND", "field"), frame, 0, 0, frame:GetWidth(), frame:GetHeight(), 1)
end

local function dressCheck(button)
    forms.check(button)
    if button.Text then
        refont(button.Text)
    end
end

local function dressEntry(box)
    local E = forms.ENTRY
    for _, key in ipairs({ "Left", "Middle", "Mid", "Right" }) do
        if box[key] then
            box[key]:SetAlpha(0)
        end
    end
    F.layout(F.new(box, E.pad, E.pad), box:GetWidth(), E.height)
    if box.Text then
        box.Text:ClearAllPoints()
        box.Text:SetPoint("LEFT", box, "LEFT", E.pad, 0)
    end
end

local function dressComment(scroll)
    local pad = forms.COMMENT.pad
    local plate = forms.comment(scroll, scroll).plate
    for _, art in ipairs({ plate.back, plate.ring }) do
        W.layoutInset(art, scroll, -pad, -pad, scroll:GetWidth() + 2 * pad, scroll:GetHeight() + 2 * pad, 1)
    end
end

local function sliced(frame)
    return frame.Left and frame.Right and (frame.Middle or frame.Mid or frame.Center)
end

local function hideArt(frame)
    for _, region in ipairs({ frame:GetRegions() }) do
        if region:IsObjectType("Texture") then
            region:SetAlpha(0)
        end
    end
end

local function dressOne(child)
    if child.Track and child.Back then
        G.dressScroll(child)
    elseif child:IsObjectType("CheckButton") then
        dressCheck(child)
    elseif child:IsObjectType("EditBox") then
        if sliced(child) then
            dressEntry(child)
        end
    elseif child.TopLeftTex then
        dressComment(child)
    elseif child.OnButtonStateChanged and child.Background and child.Arrow and child.Text then
        forms.fitDrop(forms.drop(child), child:GetWidth())
        if child.Label then
            refont(child.Label)
        end
        if child.Language then
            child.Language:SetPoint("LEFT", child, "LEFT", forms.DROP.text, forms.LANGUAGE)
        end
    elseif child:IsObjectType("Button") and sliced(child) then
        G.layoutButton(G.dressButton(child), child:GetWidth())
    else
        return false
    end
    return true
end

local function dressRows(box)
    local seen = {}
    local function paint()
        for _, row in box:EnumerateFrames() do
            if not seen[row] then
                seen[row] = true
                forms.dressAll(row)
            end
        end
    end
    hooksecurefunc(box, "SetScrollTargetOffset", paint)
    if box:GetView() then
        paint()
    end
end

function forms.dressAll(frame, kept)
    for _, region in ipairs({ frame:GetRegions() }) do
        if region:IsObjectType("FontString") then
            refont(region)
        end
    end
    for _, child in ipairs({ frame:GetChildren() }) do
        if child.SetScrollTargetOffset then
            dressRows(child)
        elseif not (kept and kept[child]) and not dressOne(child) then
            if child.NineSlice then
                child.NineSlice:SetAlpha(0)
                if child.Bg then
                    hideArt(child)
                else
                    back(child)
                end
            elseif child.TopLeft and child.BottomRight then
                hideArt(child)
            end
            forms.dressAll(child, kept)
        end
    end
end
