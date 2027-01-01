local _, xiv = ...

local tr = xiv.text

local quick = {}
xiv.QuickSynthesis = quick

quick.BOX = { width = 458, height = 168, level = 60 }
quick.ICON = { x = 14, y = 12, size = 40 }
quick.NAME = { x = 61, y = 31, size = 14, width = 290 }
quick.STEP = { done = 389, slash = 395, count = 401, y = 46, size = 22.4 }
quick.LINE = { x = 4, y = 57, width = 451 }
quick.TALLY = { x = 5, y = 60, width = 114, height = 96, cap = 7, left = 12, right = 112, size = 12, digits = 22.4, made = { 77, 95 }, ups = { 116, 134 } }
quick.GAUGE = { x = 130, y = 93, width = 312, height = 16, kind = "amount" }
quick.QUIT = { x = 325, y = 121, width = 118 }
quick.MADE = { 91 / 255, 181 / 255, 232 / 255 }
quick.UPS = { 160 / 255, 214 / 255, 90 / 255 }
quick.CLAIM = "quick-synthesis"
quick.BACK = "XIVForeverQuickQuit"
quick.LINGER = 1.5
quick.EVENTS = { "UNIT_SPELLCAST_SUCCEEDED", "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_FAILED" }

local W, G, S, L = xiv.Window, xiv.GameWindow, xiv.ItemSlot, xiv.RecipeList
local cover, panel, skin, art = nil, nil, nil, nil
local now = nil

local function padStyle()
    return InputUtil.IsGamepadUIEnabled() and not InCombatLockdown()
end

local function rank()
    return C_TradeSkillUI.GetBaseProfessionInfo().skillLevel
end

local function paint()
    art.done:SetText(math.min(now.done + 1, now.count))
    art.made:SetText(now.done)
    art.ups:SetText(math.max(0, rank() - now.rank))
end

local function close()
    if not now then
        return
    end
    local host = now.host
    cover:Hide()
    if padStyle() and host.frame:IsShown() then
        L.aim()
    end
end

local function finish()
    if not now or now.over then
        return
    end
    local asked = now
    asked.over = true
    art.quit.button:SetText(CLOSE)
    C_Timer.After(quick.LINGER, function()
        if now == asked then
            close()
        end
    end)
end

function quick.quit()
    if not now.over then
        C_TradeSkillUI.StopRecipeRepeat()
    end
    close()
end

local function follow()
    local _, _, _, started, ends, _, _, _, spell = UnitCastingInfo("player")
    if spell == now.entry.id then
        G.fillGauge(art.gauge, math.min(1, (GetTime() * 1000 - started) / (ends - started)))
    elseif now.over then
        G.fillGauge(art.gauge, now.done >= now.count and 1 or 0)
    end
end

local function text(justify, size, color, x, y, path)
    local label = W.text(panel, justify, size, color, path)
    label:SetPoint(justify, panel, "TOPLEFT", x, -y)
    return label
end

local function build()
    local B, I, N, P, T, A, digits = quick.BOX, quick.ICON, quick.NAME, quick.STEP, quick.TALLY, quick.LINE, xiv.RecipeDetails.DIGITS
    cover = CreateFrame("Frame")
    cover:EnableMouse(true)
    cover:EnableMouseWheel(true)
    cover:Hide()
    cover:SetScript("OnUpdate", follow)
    cover:SetScript("OnHide", function()
        local host = now.host
        now = nil
        cover:Hide()
        xiv.Binds.release(quick.CLAIM)
        host.reprompt()
    end)
    G.newPresser(cover, quick.BACK, quick.quit)

    panel = CreateFrame("Frame", nil, cover)
    skin = G.dressPanel(panel, panel, {})
    W.layoutLine(W.line(panel, "ARTWORK"), panel, A.x, A.y, A.width, 1)
    W.layoutInset(W.figureNine(panel, "BORDER", "panel", T.cap), panel, T.x, T.y, T.width, T.height, 1)
    local item = CreateFrame("Frame", nil, panel)
    W.put(item, panel, I.x, I.y, I.size, I.size)
    art = { item = item, icon = S.newRowIcon(item, item:CreateTexture(nil, "BORDER")), name = text("LEFT", N.size, L.CREAM, N.x, N.y),
        done = text("RIGHT", P.size, L.FAINT, P.done, P.y, digits), count = text("LEFT", P.size, L.FAINT, P.count, P.y, digits),
        made = text("RIGHT", T.digits, quick.MADE, T.right, T.made[2], digits), ups = text("RIGHT", T.digits, quick.UPS, T.right, T.ups[2], digits),
        gauge = G.newGauge(panel, quick.GAUGE), quit = G.newButton(panel, QUIT, quick.QUIT, false, quick.quit) }
    art.name:SetWidth(N.width)
    text("CENTER", P.size, L.FAINT, P.slash, P.y, digits):SetText("/")
    text("LEFT", T.size, L.FAINT, T.left, T.made[1]):SetText(tr("Succeeded"))
    text("LEFT", T.size, L.FAINT, T.left, T.ups[1]):SetText(tr("Skill-ups"))
end

function quick.shown()
    return now ~= nil
end

function quick.prompts()
    return { { keys = { "PAD2" }, text = now.over and CLOSE or QUIT } }
end

function quick.open(host, entry, count)
    if not cover then
        build()
    end
    local B, I = quick.BOX, quick.ICON
    now = { host = host, entry = entry, count = count, done = 0, rank = rank(), over = false }
    cover:SetParent(host.frame)
    cover:SetAllPoints(host.face)
    cover:SetFrameLevel(host.frame:GetFrameLevel() + B.level)
    panel:SetFrameLevel(cover:GetFrameLevel() + 1)
    G.layoutPanel(skin, B.width, B.height)
    panel:ClearAllPoints()
    panel:SetPoint("CENTER", host.face, "CENTER", 0, 0)
    cover:Show()

    S.placeRowIcon(art.icon, art.item, 0, I.size, 0)
    S.paintRowIcon(art.icon, entry.icon)
    art.name:SetText(entry.name)
    art.count:SetText(count)
    art.quit.button:SetText(QUIT)
    G.fillGauge(art.gauge, 0)
    paint()
    xiv.Binds.claim(quick.CLAIM, { PAD1 = quick.BACK, PAD2 = quick.BACK, ESCAPE = quick.BACK }, false, true, false, true)
    if padStyle() then
        SmartNavigation:HideCursor()
    end
    host.reprompt()
end

local function onCast(event, unit, _, spell)
    if not now or unit ~= "player" or spell ~= now.entry.id then
        return
    elseif event ~= "UNIT_SPELLCAST_SUCCEEDED" then
        finish()
        return
    end
    now.done = now.done + 1
    paint()
    if now.done >= now.count then
        finish()
    end
end

for _, event in ipairs(quick.EVENTS) do
    xiv.on(event, onCast)
end
xiv.on("UPDATE_TRADESKILL_CAST_STOPPED", finish)
xiv.on("SKILL_LINES_CHANGED", function()
    if now then
        paint()
    end
end)
