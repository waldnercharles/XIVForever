local _, xiv = ...

local tr = xiv.text

local view = {}
xiv.CrossbarView = view

view.SIZE = 44
view.RISE_EXTRA = 5.5
view.LABEL_ROOM = 0.8
view.PLATE_PAD = 0.45
view.PLATE_EDGE = 0.9
view.LABEL_FONT = 0.29
view.LABEL_Y = 0.37
view.SET_FONT = 0.31
view.SET_NUMBER_FONT = 0.43
view.SET_Y = 0.36
view.SET_GAP = 0.12
view.BOX_STROKE = 0.39
view.BOX_FONT = 0.27
view.BOX_PAD = 0.3
view.BOX_MIN = 0.75
view.LINE_TOP = 0.45
view.LINE_BOTTOM = 1.65
view.LINE_WIDTH = 0.22
view.LOCK_Y = 1.9
view.LOCK_W = 0.34
view.LOCK_H = 0.41
view.HELP_FONT = 0.33
view.RECAST_FONT = 0.36
view.RECAST_LARGE = 0.52
view.COUNT_FONT = 0.34
view.STOCK_FONT = 0.32
view.STOCK_EDGE = 0.07
view.STOCK = "x %s"
view.HELP_ROWS = { 1.46, 0.97, 0.97, 0.49 }
view.HELP_SPREAD = { 0, -0.25, 0.25, 0 }
view.HELP_LINES = { { 1, 5 }, { 2, 3, 6, 7 }, { 4, 8 } }
view.HELP_GAP = 0.5
view.helpBlocks = { at = {}, count = {} }
view.HELP_PILL_H = 0.75
view.HELP_PILL_PAD = 0.9
view.GUIDE_PIECE = 0.27
view.GUIDE_OFFSET = 0.21
view.GUIDE_SPOTS = { { 0, -1 }, { -1, 0 }, { 1, 0 }, { 0, 1 } }
view.PICK_NUMBER = 0.38
view.PICK_PIECE = 0.26
view.PICK_LABEL = 0.28
view.LEVEL_ACTIVE = 40
view.LEVEL_IDLE = 4
view.FADE_TIME = 0.12
view.GROW_TIME = 0.1
view.PLATE_TIME = 0.1
view.FLASH_TIME = 0.25
view.PRESS_PEAK = 1
view.PRESS_TIME = 0.4
view.PUSH_INSET = 0.06
view.PUSH_SHADE = 0.7
view.REFUSED_WAIT = 0.4
view.WHITE = { 1, 1, 1 }
view.REFUSED_COLOR = { 1, 0.2, 0.15 }
view.READY_TIME = 0.35
view.ANTS_RATE = 12
view.ANTS_FRAMES = 8
view.GLOW_SPILL = 1.4
view.RANGE_SECONDS = 0.25
view.TEXTURES = xiv.MEDIA .. "Textures\\Crossbar\\"
view.FONT_CAPS = xiv.wordFont("MiedingerMedium.ttf")
view.FONT_DIGITS = xiv.MEDIA .. "Fonts\\MiedingerMedium.ttf"
view.FONT_NUMBER = xiv.MEDIA .. "Fonts\\EurostileBold.ttf"
view.FONT_HELP = xiv.wordFont("AxisMedium.ttf")
view.LABEL_COLOR = { 0.86, 0.86, 0.84 }
view.TINT_UNUSABLE = { 0.4, 0.4, 0.4 }
view.TINT_MANA = { 0.45, 0.55, 1 }
view.TINT_RANGE = { 0.85, 0.25, 0.25 }
view.SWIPE_GAME = { 0, 0, 0, 0.75 }
view.SWIPE = view.TEXTURES .. "IconSwipe"
view.MASK = xiv.MEDIA .. "Textures\\IconMask"
view.RECAST = {
    dark = view.TEXTURES .. "RecastDark",
    light = view.TEXTURES .. "RecastLight",
    edge = view.TEXTURES .. "RecastEdge",
    ready = view.TEXTURES .. "RecastReady",
}
view.CROSS = {
    file = "Cross", w = 512, h = 512,
    plate = { 0, 208, 0, 208 }, plateCap = 96,
    divider = { 211, 227, 4, 145 },
    box = { 242, 352, 0, 56 }, boxCap = 30, boxInset = { 13, 14, 13.5, 14.5 },
    pill = { 172, 488, 338, 400 }, pillCap = 72,
    current = { 243, 319, 58, 134 },
    unlocked = { 361, 399, 2, 47 },
    locked = { 401, 439, 2, 47 },
    dpad = { { 192, 224, 256, 288 }, { 160, 192, 256, 288 }, { 128, 160, 256, 288 }, { 224, 256, 256, 288 } },
    face = {
        Letters = { { 32, 64, 288, 320 }, { 0, 32, 288, 320 }, { 64, 96, 288, 320 }, { 96, 128, 288, 320 } },
        Shapes = { { 32, 64, 256, 288 }, { 0, 32, 256, 288 }, { 64, 96, 256, 288 }, { 96, 128, 256, 288 } },
    },
}
view.FRAME = {
    file = "Frame", w = 512, h = 512,
    frame = { 0, 96, 0, 96 },
    empty = { 384, 480, 0, 96 },
    flash = { 192, 288, 0, 96 },
    glow = { 0, 144, 96, 240 },
    fit = { scale = 1.2, x = -0.1, y = 0.075 },
}
view.ANTS = {
    orange = { file = view.TEXTURES .. "Frame", w = 512, h = 512, left = 144, top = 96, cell = 96, columns = 3 },
    blue = { file = view.TEXTURES .. "AntsBlue", w = 512, h = 256, left = 0, top = 0, cell = 96, columns = 4 },
}
view.PICK_SPOTS = { { -1.55, -0.78 }, { -2.33, 0 }, { -0.77, 0 }, { -1.55, 0.78 }, { 1.55, -0.78 }, { 0.77, 0 }, { 2.33, 0 }, { 1.55, 0.78 } }
view.PICK_PIECES = { { -1.55, -0.3 }, { -1.85, 0 }, { -1.25, 0 }, { -1.55, 0.3 }, { 1.55, -0.3 }, { 1.25, 0 }, { 1.85, 0 }, { 1.55, 0.3 } }
view.PANEL = { pad = 16, zoom = 3, gap = 24 }
view.SAMPLE_SPELLS = { 133, 2136, 122, 116, 1953, 118, 2139, 12051, 1459, 5143, 120, 11426, 2948, 2120, 168, 1463 }
view.SAMPLE_OFFSET = { mainL = 0, mainR = 8, topL = 8, topR = 0 }
view.SAMPLE_LIT = { [3] = true, [6] = true }
view.SAMPLE_RECASTS = {
    [2] = { time = 8, spent = 2 },
    [3] = { time = 25, spent = 12.5 },
    [5] = { time = 15, spent = 13.5 },
    [8] = { time = 480, spent = 48 },
}
view.slots = {}
view.groups = {}
view.anims = {}
view.fades = {}
view.lit = {}
view.pushed = {}
view.pressSlot = nil
view.pressAt = 0
view.onBar = {}
view.heals = {}
view.suggested = nil
view.exact = nil
view.away = false
view.ticker = nil
view.queued = false
view.antsFrame = 0
view.antsClock = 0
view.panel = nil

local crossbar = xiv.Crossbar

local recastFont = CreateFont("XIVForeverRecastFont")
local recastLarge = CreateFont("XIVForeverRecastFontLarge")

local function S(units)
    return units * view.SIZE
end

local function textFont(key, own)
    local chosen = xiv.setting(key)
    if chosen ~= xiv.Appearance.XIV and xiv.loadFont(chosen) then
        return chosen
    end
    return own
end

local function textScale(key)
    return xiv.setting(key) / 100
end

local function fontRecasts()
    local font, k = textFont("xhbRecastFont", view.FONT_NUMBER), textScale("xhbRecastSize")
    recastFont:SetFont(font, S(view.RECAST_FONT) * k, "OUTLINE")
    recastLarge:SetFont(font, S(view.RECAST_LARGE) * k, "OUTLINE")
end

local function fontCount(slot)
    local k = textScale("xhbCountSize")
    slot.count:SetFont(textFont("xhbCountFont", view.FONT_NUMBER), S(view.COUNT_FONT) * k, "OUTLINE")
    slot.stock:SetFont(textFont("xhbCountFont", view.FONT_HELP), S(view.STOCK_FONT) * k, "OUTLINE")
end

local function clamped(key, low, high)
    local value = tonumber(xiv.setting(key)) or xiv.DEFAULTS[key]
    return math.max(low, math.min(high, value))
end

function view.measure()
    local g = {}
    g.size = clamped("xhbButton", 28, 80)
    g.gap = clamped("xhbButtonGap", 0, 30)
    g.rise = g.gap + view.RISE_EXTRA
    g.spots = {
        { g.size + g.gap, 0 },
        { 0, (g.size + g.rise) / 2 },
        { 2 * (g.size + g.gap), (g.size + g.rise) / 2 },
        { g.size + g.gap, g.size + g.rise },
    }
    g.diamondW = 3 * g.size + 2 * g.gap
    g.diamondH = 2 * g.size + g.rise
    g.diamondGap = clamped("xhbDiamondGap", 0, 200)
    g.sideW = 2 * g.diamondW + g.diamondGap
    g.sideGap = clamped("xhbSideGap", 10, 400)
    g.bothW = 2 * g.diamondW + g.sideGap
    g.mainW = 2 * g.sideW + g.sideGap
    g.spread = clamped("xhbTopSpread", -200, 400)
    g.topRise = clamped("xhbTopRise", -60, 200)
    g.mainTop = g.diamondH + g.topRise
    g.mainY = g.mainTop + g.diamondH / 2
    g.topY = g.diamondH / 2
    g.middle = g.mainW / 2
    g.height = g.mainTop + g.diamondH + g.size * view.LABEL_ROOM
    g.mainL = { g.sideW / 2, g.mainY }
    g.mainR = { g.sideW + g.sideGap + g.sideW / 2, g.mainY }
    g.both = { g.middle, g.mainY }
    g.topL = { g.mainL[1] - g.spread, g.topY }
    g.topR = { g.mainR[1] + g.spread, g.topY }
    g.type = xiv.setting("xhbDisplayType") == 2 and 2 or 1
    g.grown = clamped("xhbSizeActive", 100, 130) / 100
    g.shrunk = clamped("xhbSizeInactive", 50, 100) / 100
    g.key = table.concat({ g.size, g.gap, g.diamondGap, g.sideGap, g.spread, g.topRise, g.type }, ":")
    return g
end

local function coords(texture, sheet, rect)
    texture:SetTexCoord(rect[1] / sheet.w, rect[2] / sheet.w, rect[3] / sheet.h, rect[4] / sheet.h)
end

local function art(parent, layer, sheet, rect, sublevel)
    local texture = parent:CreateTexture(nil, layer, nil, sublevel or 0)
    texture:SetTexture(view.TEXTURES .. sheet.file)
    coords(texture, sheet, rect)
    texture:SetSnapToPixelGrid(false)
    texture:SetTexelSnappingBias(0)
    return texture
end

local function caps(parent, size)
    local label = parent:CreateFontString(nil, "OVERLAY")
    label:SetFont(view.FONT_CAPS, size, "")
    label:SetTextColor(view.LABEL_COLOR[1], view.LABEL_COLOR[2], view.LABEL_COLOR[3])
    label:SetShadowColor(0, 0, 0, 0.9)
    label:SetShadowOffset(1, -1)
    return label
end

local function nine(parent, layer, sheet, rect, cap, edge)
    local l, r, t, b = rect[1], rect[2], rect[3], rect[4]
    local xs = { l, l + cap, r - cap, r }
    local ys = { t, t + cap, b - cap, b }
    local pieces = {}
    for row = 1, 3 do
        for col = 1, 3 do
            pieces[#pieces + 1] = art(parent, layer, sheet, { xs[col], xs[col + 1], ys[row], ys[row + 1] })
        end
    end
    pieces.edge = edge
    return pieces
end

local function layoutNine(pieces, parent, x, y, width, height)
    local e = math.min(pieces.edge, width / 2, height / 2)
    local xs = { x, x + e, x + width - e }
    local ws = { e, width - e * 2, e }
    local ys = { y, y + e, y + height - e }
    local hs = { e, height - e * 2, e }
    local index = 0
    for row = 1, 3 do
        for col = 1, 3 do
            index = index + 1
            local piece = pieces[index]
            piece:ClearAllPoints()
            piece:SetPoint("TOPLEFT", parent, "TOPLEFT", xs[col], -ys[row])
            piece:SetSize(math.max(0.01, ws[col]), math.max(0.01, hs[row]))
        end
    end
end

local function alphaNine(pieces, alpha)
    for index = 1, 9 do
        pieces[index]:SetAlpha(alpha)
        pieces[index]:SetShown(alpha > 0)
    end
end

local function three(parent, layer, sheet, rect, cap)
    local l, r, t, b = rect[1], rect[2], rect[3], rect[4]
    return {
        left = art(parent, layer, sheet, { l, l + cap, t, b }),
        middle = art(parent, layer, sheet, { l + cap, r - cap, t, b }),
        right = art(parent, layer, sheet, { r - cap, r, t, b }),
        ratio = cap / (b - t),
    }
end

local function layoutThree(slice, parent, x, y, width, height)
    local cap = math.min(width / 2, slice.ratio * height)
    slice.left:ClearAllPoints()
    slice.left:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
    slice.left:SetSize(cap, height)
    slice.middle:ClearAllPoints()
    slice.middle:SetPoint("TOPLEFT", parent, "TOPLEFT", x + cap, -y)
    slice.middle:SetSize(math.max(0.01, width - cap * 2), height)
    slice.right:ClearAllPoints()
    slice.right:SetPoint("TOPLEFT", parent, "TOPLEFT", x + width - cap, -y)
    slice.right:SetSize(cap, height)
end

local function showThree(slice, shown)
    slice.left:SetShown(shown)
    slice.middle:SetShown(shown)
    slice.right:SetShown(shown)
end

local function animate(name, from, to, duration, apply, done)
    view.anims[name] = { from = from, to = to, start = GetTime(), duration = duration, apply = apply, done = done }
    apply(from)
    if view.driver then
        view.driver:Show()
    end
end

local function actionApi()
    return rawget(_G, "C_ActionBar")
end

local function apiFunction(name)
    local api = actionApi()
    if api and type(api[name]) == "function" then
        return api[name]
    end
    return rawget(_G, name)
end

local function texture(action)
    local own = xiv.OwnActions.at(action)
    if own then
        return xiv.OwnActions.icon(own)
    end
    return xiv.ask(apiFunction("GetActionTexture"), action)
end

local function usable(action)
    local own = xiv.OwnActions.at(action)
    if own then
        return xiv.OwnActions.usable(own), false
    end
    local fn = apiFunction("IsUsableAction")
    if type(fn) ~= "function" then
        return true, false
    end
    local ok, isUsable, lacking = pcall(fn, action)
    if not ok or xiv.isSecret(isUsable) or xiv.isSecret(lacking) then
        return true, false
    end
    return isUsable, lacking
end

local function inRange(action)
    local own = xiv.OwnActions.at(action)
    if own then
        return nil
    end
    local value = xiv.ask(apiFunction("IsActionInRange"), action)
    if value == nil then
        return nil
    end
    if value == 0 or value == false then
        return false
    end
    return true
end

local function isCurrent(action)
    local own = xiv.OwnActions.at(action)
    if own then
        return false
    end
    local current = xiv.ask(apiFunction("IsCurrentAction"), action)
    local repeating = xiv.ask(apiFunction("IsAutoRepeatAction"), action)
    return (current or repeating) and true or false
end

local function actionSpell(action)
    local info = rawget(_G, "GetActionInfo")
    if type(info) ~= "function" then
        return nil
    end
    local ok, kind, id, subType = pcall(info, action)
    if not ok or xiv.isSecret(kind) or xiv.isSecret(id) or xiv.isSecret(subType) then
        return nil
    end
    if kind == "spell" or (kind == "macro" and subType == "spell") then
        return id
    end
    return nil
end

local function setCooldown(cooldown, action)
    local own = xiv.OwnActions.at(action)
    if own then
        xiv.OwnActions.setCooldown(cooldown, own)
        return
    end
    local api = actionApi()
    if api and api.GetActionCooldownDuration and cooldown.SetCooldownFromDurationObject then
        local ok, duration = pcall(api.GetActionCooldownDuration, action)
        if ok and duration and pcall(cooldown.SetCooldownFromDurationObject, cooldown, duration) then
            return
        end
    end
    if api and api.GetActionCooldown then
        local ok, info = pcall(api.GetActionCooldown, action)
        if ok and type(info) == "table" and pcall(cooldown.SetCooldown, cooldown, info.startTime, info.duration, info.modRate) then
            return
        end
    end
    local legacy = rawget(_G, "GetActionCooldown")
    if type(legacy) == "function" then
        local ok, start, duration = pcall(legacy, action)
        if ok and start and pcall(cooldown.SetCooldown, cooldown, start, duration) then
            return
        end
    end
    cooldown:Clear()
end

local function styleRecast(slot, sweep)
    local cooldown = slot.cooldown
    local recast = slot.recast
    slot.recastStyle = sweep
    if sweep then
        cooldown:SetSwipeTexture(view.RECAST.dark)
        cooldown:SetSwipeColor(1, 1, 1, 1)
        recast:SetSwipeTexture(view.RECAST.light)
        recast:SetSwipeColor(1, 1, 1, 1)
        recast:SetDrawEdge(true)
        recast:SetEdgeTexture(view.RECAST.edge)
        recast:SetUseCircularEdge(true)
        recast:Show()
        return
    end
    cooldown:SetSwipeTexture(view.SWIPE)
    cooldown:SetSwipeColor(unpack(view.SWIPE_GAME))
    recast:Clear()
    recast:Hide()
end

local function clearCount(slot)
    slot.count:SetText("")
    slot.stock:SetText("")
end

local function usesItems(action)
    return xiv.ask(apiFunction("IsConsumableAction"), action) or xiv.ask(apiFunction("IsStackableAction"), action)
end

local function setCount(slot, action)
    clearCount(slot)
    local own = xiv.OwnActions.at(action)
    if own then
        local left = xiv.OwnActions.amount(own)
        if left then
            slot.stock:SetFormattedText(view.STOCK, left)
        end
        return
    end
    local ok, value = pcall(apiFunction("GetActionDisplayCount"), action)
    if ok and usesItems(action) then
        slot.stock:SetFormattedText(view.STOCK, value)
    elseif ok then
        slot.count:SetText(value)
    end
end

local function actionName(action)
    local own = xiv.OwnActions.at(action)
    if own then
        return own.label
    end
    local info = rawget(_G, "GetActionInfo")
    local ok, kind, id = pcall(info, action)
    if not ok or xiv.isSecret(kind) or xiv.isSecret(id) then
        return nil
    end
    local name = nil
    if kind == "spell" and C_Spell and C_Spell.GetSpellName then
        name = xiv.ask(C_Spell.GetSpellName, id)
    elseif kind == "item" and C_Item and C_Item.GetItemNameByID then
        name = xiv.ask(C_Item.GetItemNameByID, id)
    end
    if not name then
        name = xiv.ask(rawget(_G, "GetActionText"), action)
    end
    if type(name) ~= "string" or name == "" then
        return nil
    end
    return name
end

local function placeCountdown(slot, center)
    if not slot.countdown or slot.recastCenter == center then
        return
    end
    slot.recastCenter = center
    slot.cooldown:SetCountdownFont(center and "XIVForeverRecastFontLarge" or "XIVForeverRecastFont")
    slot.countdown:ClearAllPoints()
    if center then
        slot.countdown:SetPoint("CENTER", slot, "CENTER", 0, 0)
    else
        slot.countdown:SetPoint("BOTTOMLEFT", slot, "BOTTOMLEFT", view.SIZE * 0.04, view.SIZE * 0.02)
    end
end

local function setAnts(slot, frame)
    local sheet = view.ANTS[slot.light]
    local column = frame % sheet.columns
    local row = math.floor(frame / sheet.columns)
    local left = sheet.left + column * sheet.cell
    local top = sheet.top + row * sheet.cell
    slot.ants:SetTexCoord(left / sheet.w, (left + sheet.cell) / sheet.w, top / sheet.h, (top + sheet.cell) / sheet.h)
end

local function alertOf(slot)
    if not slot.alert then
        slot.alert = CreateFrame("Frame", nil, slot.top, "ActionButtonSpellAlertTemplate")
        slot.alert:SetSize(view.SIZE * view.GLOW_SPILL, view.SIZE * view.GLOW_SPILL)
        slot.alert:SetPoint("CENTER", slot, "CENTER", 0, 0)
    end
    return slot.alert
end

local function hideAlert(slot)
    if slot.alert then
        slot.alert.ProcStartAnim:Stop()
        slot.alert:Hide()
    end
end

local function colorOf(slot)
    if view.suggested and slot.combo == view.suggested and (not view.exact or slot.spell == view.exact)
        or xiv.Dispels.lit(slot.spell) then
        return "blue"
    end
    if slot.proc then
        return "orange"
    end
    return nil
end

local function setTint(slot)
    local color = nil
    if slot.action and slot.filled then
        local ok, lacking = usable(slot.action)
        if lacking then
            color = view.TINT_MANA
        elseif not ok or xiv.Dispels.idle(slot.spell) then
            color = view.TINT_UNUSABLE
        elseif inRange(slot.action) == false then
            color = view.TINT_RANGE
        end
    end
    local shade = slot.pushed and view.PUSH_SHADE or 1
    if color then
        slot.icon:SetVertexColor(color[1] * shade, color[2] * shade, color[3] * shade)
    else
        slot.icon:SetVertexColor(shade, shade, shade)
    end
end

local function actionOf(slot)
    local group = slot.group
    if group.key == "both" then
        local tag = crossbar.routeTag(view.bothMode or "LR")
        return crossbar.routeSlot(tag, slot.index)
    end
    if group.row == "main" then
        return crossbar.slotFor(crossbar.baseSet(), group.side, slot.index)
    end
    return crossbar.routeSlot(group.side == "L" and "wxl" or "wxr", slot.index)
end

function view.locked()
    if xiv.setting("xhbLock") then
        return true
    end
    local settings = rawget(_G, "Settings")
    if type(settings) == "table" and type(settings.GetValue) == "function" then
        local ok, value = pcall(settings.GetValue, "lockActionBars")
        if ok and not xiv.isSecret(value) then
            return value and true or false
        end
    end
    return false
end

function view.canPickUp()
    if InCombatLockdown() then
        return false
    end
    if not view.locked() then
        return true
    end
    if xiv.setting("xhbLock") then
        return false
    end
    local modified = rawget(_G, "IsModifiedClick")
    if type(modified) ~= "function" then
        return false
    end
    local ok, held = pcall(modified, "PICKUPACTION")
    return ok and held and true or false
end

local function drop(slot)
    if not slot.action or not GetCursorInfo() or InCombatLockdown() then
        return
    end
    crossbar.place(slot.action)
    view.refreshSlots()
end

local function dragOff(slot)
    if not slot.action or not view.canPickUp() then
        return
    end
    local own = xiv.OwnActions.at(slot.action)
    if own then
        xiv.OwnActions.startDrag(own.key, slot.action)
        return
    end
    crossbar.pickup(slot.action)
    view.refreshSlots()
end

local function onClick(slot, mouse)
    if GetCursorInfo() then
        drop(slot)
        return
    end
    if mouse == "RightButton" and slot.action and slot.filled and view.canPickUp() then
        if xiv.OwnActions.at(slot.action) then
            xiv.OwnActions.set(slot.action, nil)
            return
        end
        crossbar.pickup(slot.action)
        ClearCursor()
        view.refreshSlots()
    end
end

local function onEnter(slot)
    if not slot.action or not slot.filled then
        return
    end
    local own = xiv.OwnActions.at(slot.action)
    if own then
        xiv.OwnActions.tooltip(slot, own, "ANCHOR_TOP")
        return
    end
    GameTooltip:SetOwner(slot, "ANCHOR_TOP")
    pcall(GameTooltip.SetAction, GameTooltip, slot.action)
    GameTooltip:Show()
end

local function onLeave()
    GameTooltip:Hide()
end

local function fade(texture, peak, duration)
    texture.fadeStart = GetTime()
    texture.fadePeak = peak
    texture.fadeTime = duration
    texture:SetAlpha(peak)
    texture:Show()
    view.fades[texture] = true
    view.driver:Show()
end

local function flashSlot(slot, color, peak, duration)
    slot.flash:SetVertexColor(color[1], color[2], color[3])
    fade(slot.flash, peak, duration)
end

local function gains(slot, spell, color)
    if slot.lightSpell ~= spell or color == slot.light then
        return false
    end
    if color == "orange" then
        return not slot.light
    end
    return color == "blue" and xiv.setting("xhbFlashBlue")
end

local function setLight(slot, spell, color, glow)
    local gained = gains(slot, spell, color)
    slot.lightSpell = spell
    if slot.light == color and slot.lightGlow == glow then
        return
    end
    local wasGlow = slot.light and slot.lightGlow
    slot.light = color
    slot.lightGlow = glow
    if not color then
        view.lit[slot] = nil
        slot.ants:Hide()
        hideAlert(slot)
        return
    end
    if glow then
        view.lit[slot] = nil
        slot.ants:Hide()
        if not wasGlow then
            local alert = alertOf(slot)
            alert:Show()
            alert.ProcStartAnim:Play()
        end
        return
    end
    hideAlert(slot)
    view.lit[slot] = true
    slot.ants:SetTexture(view.ANTS[color].file)
    setAnts(slot, view.antsFrame)
    slot.ants:Show()
    view.driver:Show()
    if gained and slot:IsVisible() then
        flashSlot(slot, view.WHITE, 0.85, view.FLASH_TIME)
    end
end

local function onRecastDone(cooldown)
    local slot = cooldown:GetParent()
    if slot.recastStyle and slot.filled and slot:IsVisible() then
        fade(slot.ready, 1, view.READY_TIME)
    end
end

local function frameArt(slot, parent, layer, rect, sublevel)
    local size = view.SIZE
    local fit = view.FRAME.fit
    local region = art(parent, layer, view.FRAME, rect, sublevel)
    region:SetSize(size * fit.scale, size * fit.scale)
    region:SetPoint("TOPLEFT", slot, "TOPLEFT", size * fit.x, size * fit.y)
    return region
end

local function makeSlot(board, group, cluster, index)
    local size = view.SIZE
    local slot = CreateFrame("Button", nil, cluster)
    slot:SetSize(size, size)
    slot:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    slot:RegisterForDrag("LeftButton")
    slot.group = group
    slot.index = index
    slot.empty = frameArt(slot, slot, "BACKGROUND", view.FRAME.empty)
    slot.icon = slot:CreateTexture(nil, "ARTWORK")
    slot.icon:SetAllPoints()
    slot.icon:SetTexCoord(0.06, 0.94, 0.06, 0.94)
    slot.highlight = frameArt(slot, slot, "HIGHLIGHT", view.FRAME.flash)
    slot.highlight:SetBlendMode("ADD")
    slot.highlight:SetAlpha(0.35)
    slot.recast = CreateFrame("Cooldown", nil, slot, "CooldownFrameTemplate")
    slot.recast:SetAllPoints(slot.icon)
    slot.recast:SetDrawBling(false)
    slot.recast:SetHideCountdownNumbers(true)
    slot.recast:SetReverse(true)
    slot.recast:Hide()
    slot.cooldown = CreateFrame("Cooldown", nil, slot, "CooldownFrameTemplate")
    slot.cooldown:SetAllPoints(slot.icon)
    slot.cooldown:SetDrawBling(false)
    slot.cooldown:SetSwipeColor(unpack(view.SWIPE_GAME))
    slot.cooldown:SetCountdownFont("XIVForeverRecastFont")
    slot.cooldown:SetScript("OnCooldownDone", onRecastDone)
    slot.countdown = slot.cooldown.GetCountdownFontString and slot.cooldown:GetCountdownFontString()
    slot.top = CreateFrame("Frame", nil, slot)
    slot.top:SetAllPoints()
    slot.frame = frameArt(slot, slot.top, "ARTWORK", view.FRAME.frame)
    slot.mask = slot:CreateMaskTexture()
    slot.mask:SetTexture(view.MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    slot.mask:SetAllPoints(slot.frame)
    slot.icon:AddMaskTexture(slot.mask)
    slot.ready = slot:CreateTexture(nil, "OVERLAY")
    slot.ready:SetAllPoints()
    slot.ready:SetTexture(view.RECAST.ready)
    slot.ready:SetBlendMode("ADD")
    slot.ready:AddMaskTexture(slot.mask)
    slot.ready:Hide()
    slot.current = art(slot.top, "OVERLAY", view.FRAME, view.FRAME.glow, 1)
    slot.current:SetSize(size * 1.8, size * 1.8)
    slot.current:SetPoint("CENTER", slot, "CENTER", 0, size * 0.01)
    slot.current:SetBlendMode("ADD")
    slot.current:Hide()
    slot.ants = frameArt(slot, slot.top, "OVERLAY", view.FRAME.frame, 2)
    slot.ants:Hide()
    slot.flash = frameArt(slot, slot.top, "OVERLAY", view.FRAME.flash, 3)
    slot.flash:SetBlendMode("ADD")
    slot.flash:Hide()
    slot.count = slot.top:CreateFontString(nil, "OVERLAY")
    slot.stock = slot.top:CreateFontString(nil, "OVERLAY")
    fontCount(slot)
    slot.count:SetPoint("BOTTOMRIGHT", slot, "BOTTOMRIGHT", -size * 0.03, size * 0.03)
    slot.stock:SetPoint("BOTTOMRIGHT", slot, "BOTTOMRIGHT", size * view.STOCK_EDGE, 0)
    slot:SetScript("OnReceiveDrag", drop)
    slot:SetScript("OnDragStart", dragOff)
    slot:SetScript("OnDragStop", xiv.OwnActions.stopDrag)
    slot:SetScript("OnClick", onClick)
    slot:SetScript("OnEnter", onEnter)
    slot:SetScript("OnLeave", onLeave)
    board.slots[#board.slots + 1] = slot
    group.slots[index] = slot
    cluster.slots[#cluster.slots + 1] = slot
    return slot
end

local function makeCluster(board, group, index)
    local cluster = CreateFrame("Frame", nil, group)
    cluster.group = group
    cluster.slots = {}
    for spot = 1, 4 do
        makeSlot(board, group, cluster, (index - 1) * 4 + spot)
    end
    cluster.guideFrame = CreateFrame("Frame", nil, cluster)
    cluster.guideFrame:SetAllPoints()
    cluster.guide = {}
    for spot = 1, 4 do
        local piece = art(cluster.guideFrame, "ARTWORK", view.CROSS, view.CROSS.dpad[1])
        cluster.guide[spot] = piece
    end
    cluster.guideFrame:Hide()
    group.clusters[index] = cluster
    return cluster
end

local function makeGroup(board, key, row, side, parent)
    local group = CreateFrame("Frame", nil, parent)
    group.key, group.row, group.side = key, row, side
    group.slots = {}
    group.clusters = {}
    group.spot = { 1, 2 }
    group.plate = nine(group, "BACKGROUND", view.CROSS, view.CROSS.plate, view.CROSS.plateCap, S(view.PLATE_EDGE))
    alphaNine(group.plate, 0)
    group.plate2 = nine(group, "BACKGROUND", view.CROSS, view.CROSS.plate, view.CROSS.plateCap, S(view.PLATE_EDGE))
    alphaNine(group.plate2, 0)
    group.plateAlpha = 0
    group.grow = 1
    makeCluster(board, group, 1)
    makeCluster(board, group, 2)
    if row == "main" then
        group.label = caps(group, S(view.LABEL_FONT))
    end
    group.helpFrame = CreateFrame("Frame", nil, group)
    group.help = {}
    for index = 1, 8 do
        local line = {}
        line.pill = three(group.helpFrame, "BACKGROUND", view.CROSS, view.CROSS.pill, view.CROSS.pillCap)
        line.text = group.helpFrame:CreateFontString(nil, "OVERLAY")
        line.text:SetFont(view.FONT_HELP, S(view.HELP_FONT), "")
        line.text:SetTextColor(1, 1, 1)
        line.text:SetShadowColor(0, 0.1, 0.25, 1)
        line.text:SetShadowOffset(1, -1)
        line.text:SetWordWrap(false)
        group.help[index] = line
    end
    group.helpFrame:Hide()
    board.groups[key] = group
    return group
end

local function layoutGroup(group, g)
    local width = group.key == "both" and g.bothW or g.sideW
    group.width = width
    group.centers = { g.diamondW / 2, width - g.diamondW / 2 }
    group.split = g.type == 2 and group.row == "main"
    if group.split and group.side == "L" then
        group.centers = { g.diamondW / 2, g.sideW + g.sideGap + g.diamondW / 2 }
    elseif group.split then
        group.centers = { -g.sideGap - g.diamondW / 2, g.sideW - g.diamondW / 2 }
    end
    group:SetSize(width, g.diamondH)
    local scale = g.size / view.SIZE
    for _, cluster in ipairs(group.clusters) do
        cluster:SetSize(g.diamondW, g.diamondH)
        for spot, slot in ipairs(cluster.slots) do
            local pos = g.spots[spot]
            slot:SetScale(scale)
            slot:ClearAllPoints()
            slot:SetPoint("TOPLEFT", cluster, "TOPLEFT", pos[1] / scale, -pos[2] / scale)
        end
        local size = g.size * view.GUIDE_PIECE
        local offset = g.size * view.GUIDE_OFFSET
        for spot, piece in ipairs(cluster.guide) do
            local dir = view.GUIDE_SPOTS[spot]
            piece:SetSize(size, size)
            piece:ClearAllPoints()
            piece:SetPoint("CENTER", cluster, "CENTER", dir[1] * offset, -dir[2] * offset)
        end
    end
    if group.label then
        group.label:SetFont(textFont("xhbLabelFont", view.FONT_CAPS), g.size * view.LABEL_FONT * textScale("xhbLabelSize"),
            "")
        group.label:ClearAllPoints()
        group.label:SetPoint("CENTER", group, "TOPLEFT", width / 2, -g.size * view.LABEL_Y)
    end
    group.helpFrame:SetSize(width, g.diamondH)
    group.helpFrame:ClearAllPoints()
    group.helpFrame:SetPoint("CENTER", group, "CENTER", 0, 0)
    for _, line in ipairs(group.help) do
        line.text:SetFont(view.FONT_HELP, g.size * view.HELP_FONT, "")
    end
end

local function placeGroup(group, g)
    local scale = group.grow
    for index, cluster in ipairs(group.clusters) do
        local spot = group.spot[index]
        cluster:SetShown(spot ~= nil)
        if spot then
            cluster:SetScale(scale)
            cluster:ClearAllPoints()
            cluster:SetPoint("CENTER", group, "TOPLEFT", group.centers[spot] / scale, -g.diamondH / 2 / scale)
        end
    end
end

local function layoutCover(pieces, group, g, first, last)
    local grow = g.grown
    local pad = g.size * view.PLATE_PAD * grow
    local half = g.diamondW * grow / 2
    local left, right = nil, nil
    for index = first, last do
        local spot = group.spot[index]
        if spot then
            local x = group.centers[spot]
            left = math.min(left or x - half, x - half)
            right = math.max(right or x + half, x + half)
        end
    end
    local height = g.diamondH * grow
    pieces.edge = g.size * view.PLATE_EDGE * grow
    layoutNine(pieces, group, left - pad, (g.diamondH - height) / 2 - pad, right - left + pad * 2, height + pad * 2)
end

local function layoutPlate(group, g)
    if group.split then
        layoutCover(group.plate, group, g, 1, 1)
        layoutCover(group.plate2, group, g, 2, 2)
        return
    end
    layoutCover(group.plate, group, g, 1, 2)
end

local function levelGroup(group, base)
    if group.levelBase == base then
        return
    end
    group.levelBase = base
    group:SetFrameLevel(base)
    for _, cluster in ipairs(group.clusters) do
        cluster:SetFrameLevel(base)
        cluster.guideFrame:SetFrameLevel(base + 6)
    end
    for _, slot in pairs(group.slots) do
        slot:SetFrameLevel(base + 1)
        slot.recast:SetFrameLevel(base + 2)
        slot.cooldown:SetFrameLevel(base + 3)
        slot.top:SetFrameLevel(base + 4)
    end
    group.helpFrame:SetFrameLevel(base + 6)
end

local function makeMarks(board)
    local main = board.main
    board.divider = art(main, "ARTWORK", view.CROSS, view.CROSS.divider)
    board.lock = art(main, "OVERLAY", view.CROSS, view.CROSS.locked)
    board.setText = caps(main, S(view.SET_FONT))
    board.setText:SetText(tr("SET"))
    board.setNumber = caps(main, S(view.SET_NUMBER_FONT))
    board.box = three(main, "ARTWORK", view.CROSS, view.CROSS.box, view.CROSS.boxCap)
    board.boxText = caps(main, S(view.BOX_FONT))
end

local function buildPick(root)
    local pick = CreateFrame("Frame", nil, root)
    pick:SetSize(S(5.6), S(2.6))
    pick:SetFrameLevel(root:GetFrameLevel() + 60)
    pick.current = art(pick, "BACKGROUND", view.CROSS, view.CROSS.current)
    pick.current:SetSize(S(0.66), S(0.66))
    pick.current:SetBlendMode("ADD")
    pick.pieces = {}
    pick.numbers = {}
    for index = 1, 8 do
        local piece = art(pick, "ARTWORK", view.CROSS, view.CROSS.dpad[1])
        piece:SetSize(S(view.PICK_PIECE), S(view.PICK_PIECE))
        piece:SetPoint("CENTER", pick, "CENTER", S(view.PICK_PIECES[index][1]), -S(view.PICK_PIECES[index][2]))
        pick.pieces[index] = piece
        local number = pick:CreateFontString(nil, "OVERLAY")
        number:SetFont(view.FONT_DIGITS, S(view.PICK_NUMBER), "")
        number:SetShadowColor(0, 0, 0, 0.9)
        number:SetShadowOffset(1, -1)
        number:SetPoint("CENTER", pick, "CENTER", S(view.PICK_SPOTS[index][1]), -S(view.PICK_SPOTS[index][2]))
        number:SetText(crossbar.PICK[index])
        pick.numbers[index] = number
    end
    pick.label = caps(pick, S(view.PICK_LABEL))
    pick.label:SetPoint("CENTER", pick, "CENTER", 0, -S(1.18))
    pick.label:SetText(tr("CHANGE SET"))
    pick:Hide()
    view.pick = pick
end

function view.build()
    if view.root then
        return view.root
    end
    fontRecasts()
    local root = CreateFrame("Frame", "XIVForeverCrossbarView", UIParent)
    root:SetFrameStrata("MEDIUM")
    view.root = root
    local main = CreateFrame("Frame", nil, root)
    main:SetAllPoints()
    view.main = main
    view.tops = {
        L = CreateFrame("Frame", "XIVForeverWXHBLeft", root),
        R = CreateFrame("Frame", "XIVForeverWXHBRight", root),
    }
    xiv.Layout.add("xhb", root)
    xiv.Layout.obstruct(root)
    xiv.Layout.add("xhbWXL", view.tops.L)
    xiv.Layout.add("xhbWXR", view.tops.R)
    makeGroup(view, "mainL", "main", "L", main)
    makeGroup(view, "mainR", "main", "R", main)
    makeGroup(view, "topL", "top", "L", view.tops.L)
    makeGroup(view, "topR", "top", "R", view.tops.R)
    makeGroup(view, "both", "both", "B", main)
    makeMarks(view)
    buildPick(main)
    view.layout()
    view.driver = CreateFrame("Frame", nil, root)
    view.driver:SetScript("OnUpdate", view.update)
    view.driver:Hide()
    for index = 1, crossbar.SLOTS do
        local press = rawget(_G, "XIVForeverPress" .. index)
        if press then
            press:HookScript("OnClick", function(_, _, down)
                view.press(index, down)
            end)
        end
    end
    local masque = xiv.setting("xhbMasque") and LibStub and LibStub("Masque", true)
    if masque then
        local ok, group = pcall(masque.Group, masque, "XIV Forever", "Cross Hotbar")
        if ok and group then
            view.masqued = true
            for _, slot in ipairs(view.slots) do
                slot.icon:RemoveMaskTexture(slot.mask)
                pcall(group.AddButton, group, slot, {
                    Icon = slot.icon,
                    Cooldown = slot.cooldown,
                    Normal = slot.frame,
                    Count = slot.count,
                    Highlight = slot.highlight,
                }, "Action")
            end
        end
    end
    return root
end

local function layoutGroups(board, g)
    for key, group in pairs(board.groups) do
        layoutGroup(group, g)
        group:ClearAllPoints()
        if group.row == "top" then
            group:SetPoint("CENTER", group:GetParent(), "CENTER", 0, 0)
        else
            group:SetPoint("CENTER", board.main, "TOPLEFT", g[key][1], -g[key][2])
        end
        placeGroup(group, g)
    end
end

local function layoutMarks(board, g)
    local lineTop = g.mainTop + g.size * view.LINE_TOP
    local lineBottom = g.mainTop + g.size * view.LINE_BOTTOM
    board.divider:SetSize(g.size * view.LINE_WIDTH, lineBottom - lineTop)
    board.divider:ClearAllPoints()
    board.divider:SetPoint("TOP", board.main, "TOPLEFT", g.middle, -lineTop)
    board.lock:SetSize(g.size * view.LOCK_W, g.size * view.LOCK_H)
    board.lock:ClearAllPoints()
    board.lock:SetPoint("CENTER", board.main, "TOPLEFT", g.middle, -(g.mainTop + g.size * view.LOCK_Y))
    local font, size = textFont("xhbLabelFont", view.FONT_CAPS), g.size * textScale("xhbLabelSize")
    board.setText:SetFont(font, size * view.SET_FONT, "")
    board.setNumber:SetFont(textFont("xhbLabelFont", view.FONT_DIGITS), size * view.SET_NUMBER_FONT, "")
    board.boxText:SetFont(font, size * view.BOX_FONT, "")
end

function view.layout()
    local g = view.measure()
    if view.geo and view.geo.key == g.key then
        view.geo = g
        return false
    end
    view.geo = g
    view.root:SetSize(g.mainW, g.height)
    view.tops.L:SetSize(g.sideW, g.diamondH)
    view.tops.R:SetSize(g.sideW, g.diamondH)
    layoutGroups(view, g)
    layoutMarks(view, g)
    return true
end

local function lit(mode)
    if mode == "L" then
        return "mainL"
    end
    if mode == "R" then
        return "mainR"
    end
    if mode == "WXL" then
        return "topL"
    end
    if mode == "WXR" then
        return "topR"
    end
    if mode == "LR" or mode == "RL" then
        return "both"
    end
    return nil
end

local function push(slot, on)
    slot.pushed = on
    if not view.masqued then
        local inset = on and S(view.PUSH_INSET) or 0
        slot.icon:ClearAllPoints()
        slot.icon:SetPoint("TOPLEFT", slot, "TOPLEFT", inset, -inset)
        slot.icon:SetPoint("BOTTOMRIGHT", slot, "BOTTOMRIGHT", -inset, inset)
    end
    setTint(slot)
end

function view.press(index, down)
    local held = view.pushed[index]
    if held then
        view.pushed[index] = nil
        push(held, false)
    end
    if not down then
        return
    end

    local key = lit(crossbar.state().mode)
    local group = key and view.groups[key]
    local slot = group and group.slots[index]
    if not slot or not slot:IsVisible() then
        return
    end

    view.pushed[index] = slot
    push(slot, true)
    flashSlot(slot, view.WHITE, view.PRESS_PEAK, view.PRESS_TIME)
    view.pressSlot, view.pressAt = slot, GetTime()
end

function view.refused()
    local slot = view.pressSlot
    if not slot or GetTime() - view.pressAt > view.REFUSED_WAIT or not xiv.setting("xhbRefusedFlash") then
        return
    end
    view.pressSlot = nil
    flashSlot(slot, view.REFUSED_COLOR, view.PRESS_PEAK, view.PRESS_TIME)
end

function view.update()
    local now = GetTime()
    local busy = false
    local finished = {}
    for name, anim in pairs(view.anims) do
        local t = 1
        if anim.duration > 0 then
            t = math.min(1, math.max(0, (now - anim.start) / anim.duration))
        end
        local eased = 1 - (1 - t) * (1 - t)
        anim.apply(anim.from + (anim.to - anim.from) * eased)
        if t >= 1 then
            finished[#finished + 1] = name
        else
            busy = true
        end
    end
    for _, name in ipairs(finished) do
        local anim = view.anims[name]
        view.anims[name] = nil
        if anim and anim.done then
            anim.done()
        end
    end
    for texture in pairs(view.fades) do
        local t = (now - texture.fadeStart) / texture.fadeTime
        if t >= 1 then
            texture:Hide()
            view.fades[texture] = nil
        else
            texture:SetAlpha(texture.fadePeak * (1 - t))
            busy = true
        end
    end
    if next(view.lit) then
        busy = true
        if now - view.antsClock >= 1 / view.ANTS_RATE then
            view.antsClock = now
            view.antsFrame = (view.antsFrame + 1) % view.ANTS_FRAMES
            for slot in pairs(view.lit) do
                setAnts(slot, view.antsFrame)
            end
        end
    end
    if not busy then
        view.driver:Hide()
    end
end

local function setPlate(group, on)
    local target = on and 1 or 0
    if group.plateTarget == target then
        return
    end
    group.plateTarget = target
    if not on then
        view.anims["plate" .. group.key] = nil
        group.plateAlpha = 0
        alphaNine(group.plate, 0)
        alphaNine(group.plate2, 0)
        return
    end
    animate("plate" .. group.key, group.plateAlpha, target, view.PLATE_TIME, function(value)
        group.plateAlpha = value
        alphaNine(group.plate, value)
        alphaNine(group.plate2, group.split and value or 0)
    end)
end

local function setGrow(group, target, snap)
    if group.growTarget == target then
        placeGroup(group, view.geo)
        return
    end
    group.growTarget = target
    if snap then
        view.anims["grow" .. group.key] = nil
        group.grow = target
        placeGroup(group, view.geo)
        return
    end
    animate("grow" .. group.key, group.grow, target, view.GROW_TIME, function(value)
        group.grow = value
        placeGroup(group, view.geo)
    end)
end

local function setSpots(group, four)
    if group.row == "top" and four then
        group.spot = { nil, group.side == "L" and 1 or 2 }
    else
        group.spot = { 1, 2 }
    end
end

local function placeTops(g, separate)
    for side, holder in pairs(view.tops) do
        local prefix = side == "L" and "xhbWXL" or "xhbWXR"
        local group = side == "L" and view.groups.topL or view.groups.topR
        if separate then
            if holder:GetParent() ~= UIParent then
                holder:SetParent(UIParent)
                holder:SetFrameStrata("MEDIUM")
                group.levelBase = nil
            end
            xiv.Layout.place(holder, prefix)
            holder:SetAlpha(1 - clamped(prefix .. "Alpha", 0, 100) / 100)
        else
            if holder:GetParent() ~= view.root then
                holder:SetParent(view.root)
                group.levelBase = nil
            end
            local center = side == "L" and g.topL or g.topR
            holder:SetScale(1)
            holder:SetAlpha(1)
            holder:ClearAllPoints()
            holder:SetPoint("CENTER", view.root, "TOPLEFT", center[1], -center[2])
        end
        holder:Show()
    end
end

function view.updateTints()
    if not view.root or not view.root:IsShown() then
        return
    end
    for _, slot in ipairs(view.slots) do
        if slot:IsVisible() then
            setTint(slot)
        end
    end
end

local function suggest()
    local onBar, heals = view.onBar, view.heals
    wipe(onBar)
    wipe(heals)
    for _, slot in ipairs(view.slots) do
        if slot.combo then
            onBar[slot.combo] = slot.spell
            heals[slot.spell] = xiv.HEAL_SPELLS[slot.spell] and true
        end
    end
    view.suggested, view.exact = xiv.Combos.next(onBar, heals)
end

local function applyLights()
    local glow = xiv.setting("xhbProcStyle") == "glow"
    for _, slot in ipairs(view.slots) do
        local color = slot.filled and colorOf(slot) or nil
        setLight(slot, slot.spell, color, glow and color == "orange")
        setTint(slot)
    end
end

function view.refreshSlots()
    if not view.root or not view.root:IsShown() then
        return
    end
    local numbers = xiv.setting("xhbCooldownText") and true or false
    local center = xiv.setting("xhbRecastPos") == "center"
    local sweep = xiv.setting("xhbRecastStyle") == "ffxiv" and not view.masqued
    local style = xiv.setting("xhbProcStyle")
    for _, slot in ipairs(view.slots) do
        local action = actionOf(slot)
        local filled = crossbar.hasAction(action)
        slot.action = action
        slot.filled = filled
        local name = filled and actionName(action) or nil
        if name or slot.nameAction ~= action or not filled then
            slot.name = name
            slot.nameAction = action
        end
        placeCountdown(slot, center)
        local icon = filled and texture(action) or nil
        slot.icon:SetTexture(icon)
        slot.icon:SetShown(icon ~= nil)
        local own = xiv.OwnActions.at(action)
        slot.empty:SetShown(not filled or own ~= nil and own.clear == true)
        slot.frame:SetShown(filled)
        slot.cooldown:SetHideCountdownNumbers(not numbers)
        if not view.masqued and slot.recastStyle ~= sweep then
            styleRecast(slot, sweep)
        end
        if filled then
            setCooldown(slot.cooldown, action)
            if sweep then
                setCooldown(slot.recast, action)
            end
            setCount(slot, action)
        else
            slot.cooldown:Clear()
            slot.recast:Clear()
            clearCount(slot)
        end
        slot.current:SetShown(filled and isCurrent(action))
        local spell = filled and actionSpell(action) or nil
        slot.spell = spell
        slot.combo = spell and xiv.Combos.keyOf[spell] or nil
        slot.proc = spell ~= nil and style ~= "off" and xiv.Procs.lit(spell)
    end
    suggest()
    applyLights()
end

function view.slotUnder(frames)
    for _, slot in ipairs(view.slots) do
        if tContains(frames, slot) and slot:IsVisible() then
            return slot.action
        end
    end
    return nil
end

function view.refreshLights()
    if not view.root or not view.root:IsShown() then
        return
    end
    applyLights()
end

function view.relight()
    if not view.root or not view.root:IsShown() then
        return
    end
    local suggested, exact = view.suggested, view.exact
    suggest()
    if view.suggested ~= suggested or view.exact ~= exact then
        applyLights()
    end
end

function view.queue()
    if view.queued then
        return
    end
    view.queued = true
    C_Timer.After(0, function()
        view.queued = false
        view.refreshSlots()
    end)
end

local function startTicker()
    if view.ticker or type(C_Timer.NewTicker) ~= "function" then
        return
    end
    view.ticker = C_Timer.NewTicker(view.RANGE_SECONDS, view.updateTints)
end

local function stopTicker()
    if view.ticker then
        view.ticker:Cancel()
        view.ticker = nil
    end
end

local function spreadNames(help, row, gap)
    local at, count, blocks = view.helpBlocks.at, view.helpBlocks.count, 0
    local offset, before = 0, nil
    for _, index in ipairs(row) do
        local line = help[index]
        if line.width then
            if before then
                offset = offset + (before.width + line.width) / 2 + gap
            end
            line.offset, before = offset, line

            blocks = blocks + 1
            at[blocks], count[blocks] = line.x - offset, 1
            while blocks > 1 and at[blocks] < at[blocks - 1] do
                local both = count[blocks - 1] + count[blocks]
                at[blocks - 1] = (at[blocks - 1] * count[blocks - 1] + at[blocks] * count[blocks]) / both
                count[blocks - 1] = both
                blocks = blocks - 1
            end
        end
    end

    local block, used = 1, 0
    for _, index in ipairs(row) do
        local line = help[index]
        if line.width then
            if used == count[block] then
                block, used = block + 1, 0
            end
            used = used + 1
            line.x = at[block] + line.offset
        end
    end
end

local function setHelp(group, g, on, guide)
    local frame = group.helpFrame
    for index, line in ipairs(group.help) do
        local slot = group.slots[index]
        local spot = group.spot[index <= 4 and 1 or 2]
        local name = on and spot and slot.filled and slot.name or nil
        line.text:SetText(name or "")
        line.text:SetShown(name ~= nil)
        showThree(line.pill, name ~= nil)
        line.width = nil
        if name then
            local outward = spot == 1 and -g.diamondW / 2 or g.diamondW / 2
            line.x = group.centers[spot] + outward + view.HELP_SPREAD[(index - 1) % 4 + 1] * group.width
            line.width = line.text:GetStringWidth()
        end
    end
    for _, row in ipairs(view.HELP_LINES) do
        spreadNames(group.help, row, g.size * view.HELP_GAP)
    end

    local low, high = math.huge, -math.huge
    for index, line in ipairs(group.help) do
        if line.width then
            local y = view.HELP_ROWS[(index - 1) % 4 + 1] * g.size
            local width = line.width + g.size * view.HELP_PILL_PAD * 2
            local height = g.size * view.HELP_PILL_H
            local left = line.x - width / 2
            line.text:ClearAllPoints()
            line.text:SetPoint("CENTER", frame, "TOPLEFT", line.x, y)
            layoutThree(line.pill, frame, left, -y - height / 2, width, height)
            low = math.min(low, left)
            high = math.max(high, left + width)
        end
    end
    frame:SetShown(on)
    local faces = view.CROSS.face[xiv.Pad.style()] or view.CROSS.face.Letters
    for index, cluster in ipairs(group.clusters) do
        for spot, piece in ipairs(cluster.guide) do
            coords(piece, view.CROSS, index == 1 and view.CROSS.dpad[spot] or faces[spot])
        end
        cluster.guideFrame:SetShown(guide)
    end
    return low, high
end

local function setMain(shown)
    local target = shown and 1 or 0
    if view.mainTarget == target then
        return
    end
    view.mainTarget = target
    view.main:Show()
    animate("main", view.main:GetAlpha(), target, view.FADE_TIME, function(value)
        view.main:SetAlpha(value)
    end, function()
        if view.mainTarget == 0 then
            view.main:Hide()
        end
    end)
end

local function dressGroup(group, g, four, level)
    setSpots(group, four)
    group.helpFrame:SetScale(g.grown)
    levelGroup(group, level)
    layoutPlate(group, g)
    if group.label then
        local trigger = group.side == "L" and xiv.Pad.LEFT_TRIGGER or xiv.Pad.RIGHT_TRIGGER
        group.label:SetText(xiv.Pad.keyName(trigger))
    end
end

local function drawLabel(board, g, word, number)
    local y = g.mainTop + g.diamondH + g.size * view.SET_Y
    local gap = g.size * view.SET_GAP
    board.setText:SetText(word)
    board.setNumber:SetText(number)
    coords(board.lock, view.CROSS, view.locked() and view.CROSS.locked or view.CROSS.unlocked)
    board.setNumber:ClearAllPoints()
    board.setNumber:SetPoint("RIGHT", board.main, "TOPLEFT", g.middle - gap, -y)
    board.setText:ClearAllPoints()
    board.setText:SetPoint("BOTTOMRIGHT", board.setNumber, "BOTTOMLEFT", -g.size * 0.08, 0)
    local changeable = xiv.setting("xhbSetChange") and true or false
    showThree(board.box, changeable)
    board.boxText:SetShown(changeable)
    if not changeable then
        return
    end
    board.boxText:SetText(xiv.Pad.keyName(xiv.Pad.SET_KEY))
    local inset = view.CROSS.boxInset
    local source = view.CROSS.box
    local scale = g.size * view.BOX_STROKE / (source[4] - source[3] - inset[3] - inset[4])
    local stroke = math.max(g.size * view.BOX_MIN, board.boxText:GetStringWidth() + g.size * view.BOX_PAD * 2)
    local width = stroke + (inset[1] + inset[2]) * scale
    local height = (source[4] - source[3]) * scale
    local left = g.middle + gap - inset[1] * scale
    local top = y - height / 2 + (inset[3] - inset[4]) * scale / 2
    layoutThree(board.box, board.main, left, top, width, height)
    board.boxText:ClearAllPoints()
    board.boxText:SetPoint("CENTER", board.main, "TOPLEFT", g.middle + gap + stroke / 2, -y)
end

local function setLabel()
    local state = crossbar.state()
    local word, number = tr("SET"), tostring(crossbar.baseSet())
    if state.mode == "LR" or state.mode == "RL" then
        local set, side = crossbar.route(crossbar.routeTag(state.mode))
        word = set == "X" and tr("EXTRA") or tr("SET")
        number = tostring(set == "X" and side or set)
    end
    drawLabel(view, view.geo, word, number)
end

local function setPick(picking)
    local pick = view.pick
    if not picking then
        pick:Hide()
        return
    end
    local style = xiv.Pad.style()
    local faces = view.CROSS.face[style] or view.CROSS.face.Letters
    for index = 1, 8 do
        local rect = index <= 4 and view.CROSS.dpad[index] or faces[index - 4]
        coords(pick.pieces[index], view.CROSS, rect)
    end
    local current = crossbar.baseSet()
    for index, number in ipairs(pick.numbers) do
        local on = crossbar.PICK[index] == current
        if on then
            pick.current:ClearAllPoints()
            pick.current:SetPoint("CENTER", number, "CENTER", 0, 0)
            number:SetTextColor(1, 1, 1)
        else
            number:SetTextColor(view.LABEL_COLOR[1], view.LABEL_COLOR[2], view.LABEL_COLOR[3])
        end
    end
    local g = view.geo
    pick:ClearAllPoints()
    pick:SetPoint("CENTER", view.root, "TOPLEFT", g.middle, -(g.topY - S(0.2)))
    pick:Show()
end

local function transparency(key)
    return 1 - clamped(key, 0, 100) / 100
end

function view.stepAway(on)
    view.away = on
    if view.root then
        view.root:SetAlpha(on and 0 or transparency("xhbAlpha"))
    end
end

function view.refresh()
    if not crossbar.enabled then
        if view.root then
            view.root:Hide()
            view.tops.L:Hide()
            view.tops.R:Hide()
            view.mainTarget = nil
        end
        stopTicker()
        return
    end
    view.build()
    view.layout()
    local g = view.geo
    xiv.Layout.place(view.root, "xhb")
    view.root:SetAlpha(view.away and 0 or transparency("xhbAlpha"))
    view.root:Show()
    placeTops(g, xiv.setting("xhbWXSeparate") and true or false)
    local state = crossbar.state()
    local active = lit(state.mode)
    if active == "both" then
        view.bothMode = state.mode
    end
    local preview = view.preview and true or false
    local expanded = active == "both"
    local allTop = preview or (xiv.setting("xhbShowTop") and true or false)
    local four = not xiv.setting("xhbWX8")
    local visible = {
        mainL = not expanded,
        mainR = not expanded,
        both = expanded,
        topL = allTop or active == "topL",
        topR = allTop or active == "topR",
    }
    local idle = transparency("xhbFadeIdle")
    local using = transparency("xhbFadeActive")
    local other = transparency("xhbFadeInactive")
    local help = xiv.setting("xhbHelp") and true or false
    local guide = xiv.setting("xhbGuide") and true or false
    setMain(preview or xiv.setting("xhbAlways") or state.mode ~= "none")
    for key, group in pairs(view.groups) do
        dressGroup(group, g, four, active == key and view.LEVEL_ACTIVE or view.LEVEL_IDLE)
        group:SetShown(visible[key])
        setPlate(group, active == key)
        local grow = 1
        local alpha = idle
        if active == key then
            grow = g.grown
            alpha = using
        elseif active then
            grow = g.shrunk
            alpha = other
        end
        setGrow(group, grow, active == nil)
        for _, slot in ipairs(group.slots) do
            slot:SetAlpha(alpha)
        end
    end
    view.divider:SetShown(not expanded)
    setLabel()
    setPick(state.mode == "PICK")
    view.refreshSlots()
    for key, group in pairs(view.groups) do
        setHelp(group, g, help and active == key, guide and active == key)
    end
    startTicker()
end

function view.setPreview(on)
    on = on and true or false
    if view.preview == on then
        return
    end
    view.preview = on
    if crossbar.enabled then
        view.refresh()
    end
end

local function newBoard(parent)
    return { main = CreateFrame("Frame", nil, parent), groups = {}, slots = {} }
end

local function runRecast(slot, start)
    slot.cooldown:SetCooldown(start, slot.loop)
    if slot.recastStyle then
        slot.recast:SetCooldown(start, slot.loop)
    end
end

local function loopRecast(cooldown)
    runRecast(cooldown:GetParent(), GetTime())
end

local function newPanel(stage)
    fontRecasts()
    local root = CreateFrame("Frame", nil, stage)
    root:SetSize(1, 1)
    local panel = { root = root, held = newBoard(root), idle = newBoard(root), recasts = newBoard(root) }

    local held = panel.held
    held.tops = { L = CreateFrame("Frame", nil, held.main), R = CreateFrame("Frame", nil, held.main) }
    makeGroup(held, "mainL", "main", "L", held.main)
    makeGroup(held, "mainR", "main", "R", held.main)
    makeGroup(held, "topL", "top", "L", held.tops.L)
    makeGroup(held, "topR", "top", "R", held.tops.R)
    makeMarks(held)

    local idle = panel.idle
    makeGroup(idle, "mainL", "main", "L", idle.main)
    makeGroup(idle, "mainR", "main", "R", idle.main)
    makeMarks(idle)

    local recasts = panel.recasts
    makeGroup(recasts, "mainL", "main", "L", recasts.main)

    for _, board in ipairs({ held, idle, recasts }) do
        for key, group in pairs(board.groups) do
            for index, slot in ipairs(group.slots) do
                local spell = view.SAMPLE_SPELLS[view.SAMPLE_OFFSET[key] + index]
                slot.filled = true
                slot.name = C_Spell.GetSpellName(spell)
                slot.icon:SetTexture(C_Spell.GetSpellTexture(spell))
                slot.empty:Hide()
            end
        end
    end

    for index, recast in pairs(view.SAMPLE_RECASTS) do
        local slot = recasts.groups.mainL.slots[index]
        slot.loop = recast.time
        slot.cooldown:SetScript("OnCooldownDone", loopRecast)
    end
    return panel
end

local function snapGroup(group, g, plate, grow, alpha)
    alphaNine(group.plate, plate and 1 or 0)
    alphaNine(group.plate2, plate and group.split and 1 or 0)
    group.grow = grow
    placeGroup(group, g)
    for _, slot in ipairs(group.slots) do
        slot:SetAlpha(alpha)
    end
end

local function placeBoard(board, root, g, x, y)
    board.main:SetSize(g.mainW, g.height)
    board.main:ClearAllPoints()
    board.main:SetPoint("TOPLEFT", root, "TOPLEFT", x, -y)
end

local function drawRecasts(panel, g)
    local board = panel.recasts
    local group = board.groups.mainL
    layoutGroups(board, g)
    dressGroup(group, g, false, panel.root:GetFrameLevel() + view.LEVEL_IDLE)
    snapGroup(group, g, false, 1, 1)

    local numbers = xiv.setting("xhbCooldownText") and true or false
    local center = xiv.setting("xhbRecastPos") == "center"
    local sweep = xiv.setting("xhbRecastStyle") == "ffxiv" and not view.masqued
    local now = GetTime()
    for index, slot in ipairs(group.slots) do
        slot.cooldown:SetHideCountdownNumbers(not numbers)
        placeCountdown(slot, center)
        if slot.recastStyle ~= sweep then
            styleRecast(slot, sweep)
        end
        local recast = view.SAMPLE_RECASTS[index]
        if recast then
            runRecast(slot, now - recast.spent)
        end
    end

    placeBoard(board, panel.root, g, 0, -g.mainTop)
    return g.sideW, g.diamondH
end

local function heldBox(g, tops, help, low, high)
    local pad = g.size * view.PLATE_PAD * g.grown
    local left = g.diamondW * (1 - g.grown) / 2 - pad
    local top = g.mainY - g.diamondH * g.grown / 2 - pad
    local right = g.mainW
    local bottom = math.max(g.height, g.mainY + g.diamondH * g.grown / 2 + pad)

    if tops then
        local inset = g.diamondW * (1 - g.shrunk) / 2
        left = math.min(left, g.topL[1] - g.sideW / 2 + inset)
        right = math.max(right, g.topR[1] + g.sideW / 2 - inset)
        top = math.min(top, g.topY - g.diamondH * g.shrunk / 2)
    end
    if help then
        local middle = g.sideW / 2
        local rise = (view.HELP_ROWS[1] + view.HELP_PILL_H / 2) * g.size
        left = math.min(left, middle + (low - middle) * g.grown)
        right = math.max(right, middle + (high - middle) * g.grown)
        top = math.min(top, g.mainY - (g.diamondH / 2 + rise) * g.grown)
    end

    return left, top, right, bottom
end

local function drawBar(panel, g, rest, tops)
    local root, held, idle = panel.root, panel.held, panel.idle
    local level = root:GetFrameLevel()
    local four = not xiv.setting("xhbWX8")
    local help = xiv.setting("xhbHelp") and true or false
    local guide = xiv.setting("xhbGuide") and true or false
    local using = transparency("xhbFadeActive")
    local other = transparency("xhbFadeInactive")

    layoutGroups(held, g)
    layoutMarks(held, g)
    drawLabel(held, g, tr("SET"), "1")
    for side, holder in pairs(held.tops) do
        local center = side == "L" and g.topL or g.topR
        holder:SetSize(g.sideW, g.diamondH)
        holder:ClearAllPoints()
        holder:SetPoint("CENTER", held.main, "TOPLEFT", center[1], -center[2])
        holder:SetShown(tops)
    end
    for key, group in pairs(held.groups) do
        local on = key == "mainL"
        dressGroup(group, g, four, level + (on and view.LEVEL_ACTIVE or view.LEVEL_IDLE))
        snapGroup(group, g, on, on and g.grown or g.shrunk, on and using or other)
    end
    local low, high = setHelp(held.groups.mainL, g, help, guide)
    local left, top, right, bottom = heldBox(g, tops, help, low, high)

    local y = 0
    if rest then
        layoutGroups(idle, g)
        layoutMarks(idle, g)
        drawLabel(idle, g, tr("SET"), "1")
        local alpha = transparency("xhbFadeIdle")
        for _, group in pairs(idle.groups) do
            dressGroup(group, g, four, level + view.LEVEL_IDLE)
            snapGroup(group, g, false, 1, alpha)
        end
        placeBoard(idle, root, g, -left, -g.mainTop)
        y = g.height - g.mainTop + view.PANEL.gap
    end
    placeBoard(held, root, g, -left, y - top)
    return right - left, y + bottom - top
end

local function lightSamples(panel, on)
    local style = xiv.setting("xhbProcStyle")
    local color = on and style ~= "off" and "orange" or nil
    for index, slot in ipairs(panel.held.groups.mainL.slots) do
        setLight(slot, nil, view.SAMPLE_LIT[index] and color or nil, style == "glow")
    end
end

function view.sample(stage, state)
    if not xiv.setting("crossbar") then
        return nil
    end
    local panel = view.panel
    if not panel then
        panel = newPanel(stage)
        view.panel = panel
    end

    local g = view.measure()
    local recast = state == "recast"
    local rest = state == "fade" and xiv.setting("xhbAlways") and true or false
    panel.held.main:SetShown(not recast)
    panel.idle.main:SetShown(rest)
    panel.recasts.main:SetShown(recast)
    local width, height
    if recast then
        width, height = drawRecasts(panel, g)
    else
        width, height = drawBar(panel, g, rest, state == "wide" or xiv.setting("xhbShowTop") and true or false)
    end
    lightSamples(panel, state == "procs")

    local P = view.PANEL
    local unit = UIParent:GetEffectiveScale() * xiv.Layout.scale("xhb") / stage:GetEffectiveScale()
    local room = math.min((stage:GetWidth() - 2 * P.pad) / (width * unit),
        (stage:GetHeight() - 2 * P.pad) / (height * unit))
    local zoom = room
    if room >= 1 then
        zoom = math.min(P.zoom, math.floor(room))
    end

    local root = panel.root
    root:SetSize(width, height)
    root:SetScale(zoom * unit)
    root:ClearAllPoints()
    root:SetPoint("CENTER", stage, "CENTER", 0, 0)
    return root, zoom
end

function view.styleText()
    fontRecasts()
    local boards = { view }
    if view.panel then
        boards = { view, view.panel.held, view.panel.idle, view.panel.recasts }
    end
    for _, board in ipairs(boards) do
        for _, slot in ipairs(board.slots) do
            fontCount(slot)
            slot.recastCenter = nil
        end
    end
    if not view.root then
        return
    end
    view.geo = nil
    view.refresh()
    view.refreshSlots()
end

xiv.watchFonts(function(path)
    for _, key in ipairs({ "xhbRecastFont", "xhbCountFont", "xhbLabelFont" }) do
        if xiv.setting(key) == path then
            view.styleText()
            return
        end
    end
end)

crossbar.onChange(view.refresh)

for _, event in ipairs({
    "ACTIONBAR_SLOT_CHANGED", "ACTIONBAR_UPDATE_COOLDOWN", "ACTIONBAR_UPDATE_USABLE", "ACTIONBAR_UPDATE_STATE",
    "ACTION_USABLE_CHANGED", "SPELL_UPDATE_COOLDOWN", "SPELL_UPDATE_USABLE", "SPELL_UPDATE_CHARGES", "PLAYER_TARGET_CHANGED",
    "SPELLS_CHANGED", "BAG_UPDATE_DELAYED", "UPDATE_MACROS", "SPELL_ACTIVATION_OVERLAY_GLOW_SHOW",
    "SPELL_ACTIVATION_OVERLAY_GLOW_HIDE", "START_AUTOREPEAT_SPELL", "STOP_AUTOREPEAT_SPELL", "PLAYER_ENTER_COMBAT",
    "PLAYER_LEAVE_COMBAT", "UPDATE_SHAPESHIFT_FORM", "PLAYER_ENTERING_WORLD",
}) do
    xiv.on(event, view.queue)
end

local function onPlayer(_, unit)
    if unit == "player" then
        view.queue()
    end
end

xiv.on("UNIT_POWER_UPDATE", onPlayer)
xiv.on("UNIT_AURA", onPlayer)
xiv.on("UI_ERROR_MESSAGE", view.refused)
xiv.on("UNIT_SPELLCAST_FAILED", function(_, unit)
    if unit == "player" then
        view.refused()
    end
end)

view.draw = { art = art, three = three, layoutThree = layoutThree, showThree = showThree, texture = texture, actionName = actionName }
