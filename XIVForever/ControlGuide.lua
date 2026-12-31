local _, xiv = ...

local tr = xiv.text

local guide = {}
xiv.ControlGuide = guide

local G = xiv.GlowText
local A = xiv.Appearance

local function rgb(r, g, b)
    return { r / 255, g / 255, b / 255 }
end

guide.FONT = xiv.wordFont("AxisMedium.ttf")
guide.TEXT = 15
guide.GLYPH = 24
guide.PITCH = 26
guide.GAP = 5
guide.OVERLAP = 4
guide.MOST = 10
guide.COLUMN_GAP = 28
guide.INSET = 20
guide.PILL_PAD = 14
guide.PILL_H = 22
guide.TICK = 0.1
guide.PREVIEW = 3
guide.SIDE = { pad = 16, zoom = 2 }
guide.LEGEND = "GamepadShowPersistentInputLegend"
guide.RINGS = { { key = "glow", r = 0.5, a = 0.1 }, { key = "glow", r = 1.2, a = 0.5 } }
guide.SHADOW = { 0, 0.1, 0.25, 1 }
guide.ART = xiv.MEDIA .. "Textures\\Crossbar\\Cross"
guide.ART_SIZE = 512
guide.PILL = { 172, 488, 338, 400 }
guide.PILL_CAP = 72
guide.GLOW = xiv.MEDIA .. "Textures\\GuideGlow"
guide.GLOW_CAP = 0.75
guide.GLOW_FLAT = { 0.875, 0.9375 }
guide.CLOUD = { left = 10, rise = 8, right = 16, fall = 20, spread = 18 }
guide.CLOUD_COLOR = rgb(0, 73, 132)
guide.STYLES = {
    bare = { core = rgb(248, 234, 202), glow = rgb(105, 82, 18) },
    blue = { cloud = 0.62, fade = 0.55, core = { 1, 1, 1 }, glow = { 1, 1, 1 }, shadow = true },
    pills = { pills = true, core = { 1, 1, 1 }, glow = { 1, 1, 1 }, shadow = true },
    duty = { cloud = 0.45, fade = 0.55, core = rgb(205, 230, 240), glow = rgb(22, 86, 114) },
}
guide.CLICKS = { { key = "PADLSTICK", game = tr("Auto-Run") }, { key = "PADRSTICK", game = tr("Ping") } }
guide.KEY_ORDER = {
    PAD4 = 1, PAD2 = 2, PAD3 = 3, PAD1 = 4, PADDUP = 5, PADDRIGHT = 6, PADDDOWN = 7, PADDLEFT = 8,
    PADLSTICK = 9, PADRSTICK = 10, PADFORWARD = 11, PADBACK = 12, PADRSTICKVERTICAL = 13,
}
guide.GAME_SHORTCUTS = {
    { key = "PADDUP", label = tr("Quest Tracker") },
    { key = "PADDDOWN", label = tr("Chat") },
    { key = "PADDLEFT", label = tr("Previous Action Page") },
    { key = "PADDRIGHT", label = tr("Next Action Page") },
    { key = "PAD4", label = tr("Buffs") },
    { key = "PAD1", label = tr("Focus Target") },
    { key = "PAD3", label = tr("Draw or Sheathe") },
    { key = "PAD2", label = tr("Bags") },
    { key = "PADRSTICK", label = tr("Flip Camera") },
    { key = "PADLSTICK", label = tr("Center Camera") },
    { key = "PADRSTICKVERTICAL", label = tr("Zoom") },
}
guide.FACE = { up = "PAD4", down = "PAD1", left = "PAD3", right = "PAD2" }
guide.FACE_ORDER = { "PAD4", "PAD2", "PAD3", "PAD1" }
guide.DPAD = { up = "PADDUP", down = "PADDDOWN", left = "PADDLEFT", right = "PADDRIGHT" }
guide.TALK_MODES = { playing = "talkVoiced", paused = "talkPaused" }
guide.SET_KEYS = {}
guide.SET_LABELS = {}
for slot, set in ipairs(xiv.Crossbar.PICK) do
    guide.SET_KEYS[set] = xiv.Pad.SLOT_KEYS[slot]
    guide.SET_LABELS[set] = tr("Set %1", set)
end

guide.list = {}
guide.count = 0
guide.mode = nil
guide.flags = nil
guide.dirty = true
guide.remeasure = false
guide.previewUntil = 0
guide.clock = 0

local function add(label, a, b)
    local count = guide.count + 1
    local row = guide.list[count]
    if not row then
        row = {}
        guide.list[count] = row
    end
    row.label, row.a, row.b = label, a, b
    guide.count = count
end

local function drawn(key)
    return xiv.MenuView.CELLS[key] ~= nil
end

local function one(label, key)
    if key == "" then
        return
    end
    if drawn(key) then
        add(label, key)
        return
    end
    add(xiv.Pad.describe(key) .. ": " .. label)
end

local function two(label, a, b)
    if a == "" or b == "" then
        return
    end
    if drawn(a) and drawn(b) then
        add(label, a, b)
        return
    end
    add(xiv.Pad.describe(a) .. " + " .. xiv.Pad.describe(b) .. ": " .. label)
end

local function upDown(label, up, down)
    if up == "PADDUP" and down == "PADDDOWN" then
        add(label, "DIRPADVERTICAL")
        return
    end
    two(label, up, down)
end

local function leftRight(label, left, right)
    if left == "PADDLEFT" and right == "PADDRIGHT" then
        add(label, "DIRPADHORIZONTAL")
        return
    end
    two(label, left, right)
end

local function chord(label, value)
    if value == "" then
        return
    end
    local parts = xiv.Controls.parts(value)
    if #parts == 1 and drawn(parts[1].key) then
        add(label, parts[1].key)
        return
    end
    if #parts == 2 and drawn(parts[1].key) and drawn(parts[2].key) then
        add(label, parts[1].key, parts[2].key)
        return
    end
    add(xiv.Controls.describe(value) .. ": " .. label)
end

local function setKeys()
    return xiv.Crossbar.enabled and xiv.setting("xhbSetChange") and xiv.Pad.SET_KEY ~= ""
end

local function layerKeys()
    return setKeys() and xiv.Keybinds.layerOn()
end

local function healer()
    return xiv.PartyNav.built and xiv.PartyNav.header:GetAttribute("xiv-mode") == "healer"
end

local function raidNav()
    return xiv.setting("nav") and xiv.setting("navRaid") and IsInRaid() and xiv.Pad.NAV_MOD ~= ""
end

local function shortcuts()
    if layerKeys() then
        one(tr("(Hold) Shortcuts"), xiv.Pad.SET_KEY)
    elseif not setKeys() then
        one(tr("(Hold) Shortcuts"), "PADRSHOULDER")
    end
end

local function navRows()
    local P = xiv.Pad
    if healer() then
        if P.NAV_UP == "PADDUP" and P.NAV_DOWN == "PADDDOWN" and P.NAV_LEFT == "PADDLEFT" and P.NAV_RIGHT == "PADDRIGHT" then
            add(tr("Party List Cursor"), "DIRPAD")
        else
            upDown(tr("Party List Cursor"), P.NAV_UP, P.NAV_DOWN)
            leftRight(tr("Party List Cursor"), P.NAV_LEFT, P.NAV_RIGHT)
        end
        if P.NAV_PREV == "PADRSTICKLEFT" and P.NAV_NEXT == "PADRSTICKRIGHT" then
            add(tr("(Flick) Cycle Enemies"), "PADRSTICKHORIZONTAL")
        else
            two(tr("(Flick) Cycle Enemies"), P.NAV_PREV, P.NAV_NEXT)
        end
        return
    end
    upDown(xiv.setting("navTargetSelect") and tr("Target Party Members") or tr("Cycle Party List"), P.NAV_UP, P.NAV_DOWN)
    leftRight(tr("Cycle Enemies"), P.NAV_LEFT, P.NAV_RIGHT)
end

local function l1Label()
    local run = xiv.AutoRun
    if run.on and run.hold then
        return tr("%1, (Hold) Shortcuts", xiv.Actions.get("autoRun").label)
    end
    if run.on then
        return xiv.Actions.get("autoRun").label
    end
    if run.hold then
        return tr("(Hold) Shortcuts")
    end
    return nil
end

local function faceRows()
    for _, key in ipairs(guide.FACE_ORDER) do
        local owner = xiv.Controls.owner(key)
        if owner and xiv.Controls.isGeneric(owner) then
            one(owner.label, key)
        end
    end
end

local function playRows()
    local P = xiv.Pad
    if setKeys() then
        local tap = xiv.Controls.tapOf(P.SET_KEY)
        one(tr("%1, (Hold) Choose Set", tap and tap.label or tr("Next Enemy")), P.SET_KEY)
    else
        one(tr("(Tap/Hold) Enemy Targeting"), "PADRSHOULDER")
    end
    local l1 = l1Label()
    if l1 then
        one(l1, "PADLSHOULDER")
    elseif raidNav() then
        one(tr("(Hold) Alliance List"), P.NAV_MOD)
    else
        one(tr("(Tap/Hold) Friendly Targeting"), "PADLSHOULDER")
    end
    if layerKeys() then
        two(tr("(Hold) Shortcuts"), xiv.Keybinds.LAYER_MOD, P.SET_KEY)
    elseif not setKeys() then
        two(tr("(Hold) Shortcuts"), "PADLSHOULDER", "PADRSHOULDER")
    end
    if xiv.setting("nav") then
        navRows()
    end
    faceRows()
    for _, click in ipairs(guide.CLICKS) do
        local owner = xiv.Controls.owner(click.key)
        one(owner and owner.label or click.game, click.key)
    end
    if xiv.setting("mainMenu") == "ffxiv" and not InCombatLockdown() then
        chord(tr("Main Menu"), xiv.Controls.first("mainMenu"))
    end
    if xiv.setting("dutyNav") and xiv.DutyList.shows() and P.HUD ~= "" then
        chord(tr("Duty List Cursor"), P.HUD)
    end
end

local function friendlyRows()
    local swap = GetCVarBool("GamepadSwapFriendlyTargetActions")
    local face = swap and guide.DPAD or guide.FACE
    if IsInGroup() and not swap then
        add(tr("Target Party Members"), "DIRPAD")
    end
    one(tr("Mark Target"), face.up)
    one(tr("Target Yourself"), face.down)
    if UnitExists("pet") then
        one(tr("Target Pet"), face.left)
    end
    one(tr("Assist"), face.right)
    shortcuts()
end

local function hostileRows()
    local face = GetCVarBool("GamepadSwapHostileTargetActions") and guide.DPAD or guide.FACE
    one(tr("Mark Target"), face.up)
    one(tr("Last Enemy"), face.down)
    one(tr("Ranged Attack"), face.left)
    one(tr("Assist"), face.right)
    one(tr("(Hold) Shortcuts"), "PADLSHOULDER")
end

local function sortedRows(list)
    table.sort(list, function(a, b)
        return (guide.KEY_ORDER[a.key] or 99) < (guide.KEY_ORDER[b.key] or 99)
    end)
    for _, entry in ipairs(list) do
        one(entry.label, entry.key)
    end
end

local function gameShortcutRows()
    local list = {}
    local taken = {}
    for _, entry in ipairs(xiv.Controls.generic(xiv.Controls.LAYER)) do
        list[#list + 1] = { label = entry.action.label, key = entry.key }
        taken[entry.key] = true
    end
    for _, row in ipairs(guide.GAME_SHORTCUTS) do
        if not taken[row.key] then
            list[#list + 1] = row
        end
    end
    sortedRows(list)
end

local function layerRows()
    local list = {}
    for _, entry in ipairs(xiv.Controls.generic(xiv.Controls.LAYER)) do
        list[#list + 1] = { label = entry.action.label, key = entry.key }
    end
    if xiv.Keybinds.zoomOn() then
        list[#list + 1] = { label = xiv.Actions.get("zoom").label, key = "PADRSTICKVERTICAL" }
    end
    sortedRows(list)
end

local function l1Rows()
    local list = {}
    for _, entry in ipairs(xiv.Controls.generic(xiv.Controls.L1)) do
        list[#list + 1] = { label = entry.action.label, key = entry.key }
    end
    if xiv.Controls.stickHeld("zoom") == xiv.Controls.L1 then
        list[#list + 1] = { label = xiv.Actions.get("zoom").label, key = "PADRSTICKVERTICAL" }
    end
    sortedRows(list)
    if raidNav() and xiv.Pad.NAV_MOD == "PADLSHOULDER" then
        leftRight(tr("Alliance List"), xiv.Pad.NAV_LEFT, xiv.Pad.NAV_RIGHT)
    end
end

local function pickRows()
    for set = 1, xiv.Crossbar.SETS do
        one(guide.SET_LABELS[set], guide.SET_KEYS[set])
    end
    if layerKeys() then
        one(tr("(Hold) Shortcuts"), xiv.Keybinds.LAYER_MOD)
    end
end

local function windowRows()
    one(tr("Window Cursor"), xiv.Binds.FOCUS_KEY)
    one(tr("Previous Window"), "PADLTRIGGER")
    one(tr("Next Window"), "PADRTRIGGER")
end

local function dutyRows()
    local header = xiv.DutyNav.header
    upDown(tr("Move Cursor"), header:GetAttribute("xiv-key-up"), header:GetAttribute("xiv-key-down"))
    leftRight(tr("Key Item"), header:GetAttribute("xiv-key-left"), header:GetAttribute("xiv-key-right"))
    one(tr("Select"), header:GetAttribute("xiv-key-confirm"))
    one(tr("Quest Menu"), header:GetAttribute("xiv-key-sub"))
    one(tr("Leave"), header:GetAttribute("xiv-key-cancel"))
end

local function voiceRows(pause, replay)
    local voicing = xiv.Talk.voicing()
    if voicing then
        one(voicing == "paused" and tr("Resume") or tr("Pause"), pause)
        one(tr("Replay"), replay)
    end
end

local function boxRows()
    local header = xiv.DutyNav.header
    voiceRows(header:GetAttribute("xiv-key-pause"), header:GetAttribute("xiv-key-replay"))
    one(tr("Stop"), header:GetAttribute("xiv-key-cancel"))
    one(tr("Switch"), header:GetAttribute("xiv-key-hud"))
end

local function talkRows()
    one(xiv.sense("Next", "talk"), "PAD1")
    voiceRows("PAD3", "PAD4")
    one(tr("Leave"), "PAD2")
end

local function dutyMenuRows()
    local header = xiv.DutyNav.header
    upDown(tr("Move Cursor"), header:GetAttribute("xiv-key-up"), header:GetAttribute("xiv-key-down"))
    one(tr("Confirm"), header:GetAttribute("xiv-key-confirm"))
    one(tr("Back"), header:GetAttribute("xiv-key-cancel"))
end

guide.ROWS = {
    play = playRows,
    friendly = friendlyRows,
    hostile = hostileRows,
    shortcuts = gameShortcutRows,
    layer = layerRows,
    l1 = l1Rows,
    pick = pickRows,
    window = windowRows,
    duty = dutyRows,
    box = boxRows,
    boxPaused = boxRows,
    talk = talkRows,
    talkVoiced = talkRows,
    talkPaused = talkRows,
    dutyMenu = dutyMenuRows,
}

function guide.fill(mode)
    guide.count = 0
    guide.ROWS[mode]()
end

local function hidden()
    if xiv.Menu.isOpen() or xiv.HudMenu.isOpen() or xiv.CrossbarEdit.active or xiv.Sleep.active then
        return true
    end
    return GamepadRadial:IsShown() or GameMenuFrame:IsShown() or GamepadHudMode:IsShown()
end

local function state()
    if guide.previewUntil > GetTime() then
        return "play"
    end
    if xiv.setting("guide") ~= "ffxiv" or not xiv.GameSettings.gamepad() or hidden() then
        return "hidden"
    end
    local header = xiv.Crossbar.enabled and xiv.Crossbar.header
    if header then
        if header:GetAttribute("xiv-layer-on") == 1 then
            return "layer"
        end
        local mode = header:GetAttribute("xiv-mode")
        if mode == "PICK" then
            return "pick"
        end
        if mode and mode ~= "none" then
            return "hidden"
        end
    end
    local voicing = xiv.Talk.voicing()
    if xiv.DutyNav.active() then
        local mode = xiv.DutyNav.header:GetAttribute("xiv-mode")
        if mode == "menu" then
            return "dutyMenu"
        end
        if mode == "box" then
            return voicing == "paused" and "boxPaused" or "box"
        end
        return "duty"
    end
    if xiv.Dialogue.isOpen() and xiv.Talk.isOpen() then
        return guide.TALK_MODES[voicing] or "talk"
    end
    if xiv.Keybinds.l1Held then
        return "l1"
    end
    local held = GamepadMode.GetTargetingModifierVisualState()
    if GamepadMode.IsHUDBindingModifierDown() or held == GamepadTargetingState.BOTH then
        return "shortcuts"
    end
    if held == GamepadTargetingState.FRIENDLY then
        return "friendly"
    end
    if held == GamepadTargetingState.HOSTILE then
        return "hostile"
    end
    if not InCombatLockdown() and xiv.Binds.uiFocused() then
        return "window"
    end
    return "play"
end

local function flags()
    local bits = 0
    if InCombatLockdown() then
        bits = bits + 1
    end
    if IsInGroup() then
        bits = bits + 2
    end
    if IsInRaid() then
        bits = bits + 4
    end
    if UnitExists("pet") then
        bits = bits + 8
    end
    if healer() then
        bits = bits + 16
    end
    return bits
end

local function cut(texture, rect)
    local size = guide.ART_SIZE
    texture:SetTexture(guide.ART)
    texture:SetTexCoord(rect[1] / size, rect[2] / size, rect[3] / size, rect[4] / size)
    texture:SetSnapToPixelGrid(false)
    texture:SetTexelSnappingBias(0)
end

local function newCloud(root)
    local cloud = {
        left = root:CreateTexture(nil, "BACKGROUND"),
        middle = root:CreateTexture(nil, "BACKGROUND"),
        right = root:CreateTexture(nil, "BACKGROUND"),
    }
    local flat = guide.GLOW_FLAT
    for _, piece in pairs(cloud) do
        piece:SetTexture(guide.GLOW)
        piece:SetSnapToPixelGrid(false)
        piece:SetTexelSnappingBias(0)
    end
    cloud.left:SetTexCoord(0, guide.GLOW_CAP, 0, 1)
    cloud.middle:SetTexCoord(flat[1], flat[2], 0, 1)
    cloud.right:SetTexCoord(guide.GLOW_CAP, 0, 0, 1)
    return cloud
end

local from = CreateColor(0, 0, 0, 0)
local to = CreateColor(0, 0, 0, 0)

local function spread(piece, root, x0, x1, top, height, a0, a1)
    local color = guide.CLOUD_COLOR
    piece:ClearAllPoints()
    piece:SetPoint("TOPLEFT", root, "TOPLEFT", x0, -top)
    piece:SetSize(math.max(0.01, x1 - x0), height)
    from:SetRGBA(color[1], color[2], color[3], a0)
    to:SetRGBA(color[1], color[2], color[3], a1)
    piece:SetGradient("HORIZONTAL", from, to)
end

local function placeCloud(cloud, root, left, right, rowY, style)
    local c = guide.CLOUD
    local rise = left - c.left
    local fall = right + c.right
    local inner = rise + 3 * c.rise
    local outer = math.max(inner, fall - 3 * c.fall)
    local top = rowY - 3 * c.spread
    local height = 6 * c.spread

    local alpha, fade = style.cloud, style.fade
    local near = alpha * (1 - fade * (inner - rise) / (fall - rise))
    local at = alpha * (1 - fade * math.min(1, (outer - rise) / (fall - rise)))
    local tail = alpha * (1 - fade)

    spread(cloud.left, root, rise - 3 * c.rise, inner, top, height, alpha, near)
    spread(cloud.middle, root, inner, outer, top, height, near, at)
    spread(cloud.right, root, outer, outer + 6 * c.fall, top, height, at, tail)
end

local function showCloud(cloud, shown)
    cloud.left:SetShown(shown)
    cloud.middle:SetShown(shown)
    cloud.right:SetShown(shown)
end

local function newPill(root)
    local l, r, t, b = guide.PILL[1], guide.PILL[2], guide.PILL[3], guide.PILL[4]
    local cap = guide.PILL_CAP
    local pill = {
        left = root:CreateTexture(nil, "BACKGROUND", nil, 1),
        middle = root:CreateTexture(nil, "BACKGROUND", nil, 1),
        right = root:CreateTexture(nil, "BACKGROUND", nil, 1),
        ratio = cap / (b - t),
    }
    cut(pill.left, { l, l + cap, t, b })
    cut(pill.middle, { l + cap, r - cap, t, b })
    cut(pill.right, { r - cap, r, t, b })
    return pill
end

local function placePill(pill, root, x, y, width, height)
    local cap = math.min(width / 2, pill.ratio * height)
    pill.left:ClearAllPoints()
    pill.left:SetPoint("TOPLEFT", root, "TOPLEFT", x, -y)
    pill.left:SetSize(cap, height)
    pill.middle:ClearAllPoints()
    pill.middle:SetPoint("TOPLEFT", root, "TOPLEFT", x + cap, -y)
    pill.middle:SetSize(math.max(0.01, width - cap * 2), height)
    pill.right:ClearAllPoints()
    pill.right:SetPoint("TOPLEFT", root, "TOPLEFT", x + width - cap, -y)
    pill.right:SetSize(cap, height)
end

local function showPill(pill, shown)
    pill.left:SetShown(shown)
    pill.middle:SetShown(shown)
    pill.right:SetShown(shown)
end

local function newRow(root)
    local row = {
        glyphs = { root:CreateTexture(nil, "OVERLAY"), root:CreateTexture(nil, "OVERLAY") },
        widths = { 0, 0 },
        text = G.new(root, guide.FONT, guide.TEXT, guide.RINGS, A.TEXT),
        pill = newPill(root),
        cloud = newCloud(root),
    }
    return row
end

local function newView(parent)
    local root = CreateFrame("Frame", nil, parent)
    root:SetSize(1, 1)
    return { root = root, rows = {}, ends = {}, shown = 0 }
end

local function setGlyph(texture, key)
    local view = xiv.MenuView
    if not key then
        texture:Hide()
        return 0
    end
    local cell = view.CELLS[key]
    texture:SetTexture(view.TEXTURES .. (view.GLYPH_FILES[xiv.Pad.style()] or view.GLYPH_FILES.Letters))
    texture:SetTexCoord(cell[1] / view.GLYPH_TEXTURE_W, (cell[1] + cell[3]) / view.GLYPH_TEXTURE_W,
        cell[2] / view.GLYPH_TEXTURE_H, (cell[2] + cell[4]) / view.GLYPH_TEXTURE_H)
    local width = cell[3] * guide.GLYPH / view.GLYPH
    texture:SetSize(width, guide.GLYPH)
    texture:Show()
    return width
end

local function paintRow(row, style)
    G.paint(row.text, style)
    for _, ring in ipairs(row.text.rings) do
        for _, copy in ipairs(ring.copies) do
            copy:SetShown(not style.shadow)
        end
    end
    local fs = row.text.fs
    if style.shadow then
        local s = guide.SHADOW
        fs:SetShadowColor(s[1], s[2], s[3], s[4])
        fs:SetShadowOffset(1, -1)
    else
        fs:SetShadowOffset(0, 0)
    end
end

local function arrange(view)
    local root = view.root
    local count = view.shown
    local style = guide.STYLES[xiv.setting("guideBacking")]
    local per = math.ceil(count / math.ceil(count / guide.MOST))
    local inset = guide.INSET
    local left, right = inset, inset
    local measured = true

    for index = 1, count do
        local row = view.rows[index]
        local slot = (index - 1) % per
        if slot == 0 and index > 1 then
            left = right + guide.COLUMN_GAP
        end
        local y = inset + slot * guide.PITCH
        local x = left
        for g = 1, 2 do
            local width = row.widths[g]
            if width > 0 then
                local glyph = row.glyphs[g]
                glyph:ClearAllPoints()
                glyph:SetPoint("TOPLEFT", root, "TOPLEFT", x, -(y + (guide.PITCH - guide.GLYPH) / 2))
                x = x + width - guide.OVERLAP
            end
        end
        if x > left then
            x = x + guide.OVERLAP + guide.GAP
        end
        local fs = row.text.fs
        fs:ClearAllPoints()
        fs:SetPoint("LEFT", root, "TOPLEFT", x, -(y + guide.PITCH / 2))
        local width = fs:GetStringWidth()
        if width == 0 then
            measured = false
        end
        placePill(row.pill, root, x - guide.PILL_PAD, y + (guide.PITCH - guide.PILL_H) / 2, width + 2 * guide.PILL_PAD,
            guide.PILL_H)
        showPill(row.pill, style.pills == true)
        view.ends[slot + 1] = x + width
        right = math.max(right, x + width)
    end

    for index = 1, count do
        local row = view.rows[index]
        local line = index <= per and style.cloud ~= nil
        if line then
            placeCloud(row.cloud, root, inset, view.ends[index], inset + (index - 1) * guide.PITCH + guide.PITCH / 2, style)
        end
        showCloud(row.cloud, line)
    end

    local width = right + inset
    local height = 2 * inset + math.min(per, count) * guide.PITCH
    root:SetSize(width, height)
    return width, height, measured
end

local function draw(view)
    local style = guide.STYLES[xiv.setting("guideBacking")]
    for index = 1, guide.count do
        local entry = guide.list[index]
        local row = view.rows[index]
        if not row then
            row = newRow(view.root)
            view.rows[index] = row
        end
        row.widths[1] = setGlyph(row.glyphs[1], entry.a)
        row.widths[2] = setGlyph(row.glyphs[2], entry.b)
        G.set(row.text, entry.label)
        G.show(row.text, true)
        paintRow(row, style)
    end
    for index = guide.count + 1, view.shown do
        local row = view.rows[index]
        row.glyphs[1]:Hide()
        row.glyphs[2]:Hide()
        G.show(row.text, false)
        showPill(row.pill, false)
        showCloud(row.cloud, false)
    end
    view.shown = guide.count
    return arrange(view)
end

guide.live = newView(UIParent)
local frame = guide.live.root
frame:SetFrameStrata("LOW")
frame:Hide()
guide.frame = frame

local usual = CreateFrame("Frame", nil, UIParent)
xiv.Layout.obstruct(usual, function()
    return xiv.setting("guide") == "ffxiv" and xiv.GameSettings.gamepad()
end)
guide.usual = usual

function guide.layout()
    xiv.Layout.place(frame, "guide")
    xiv.Layout.clearOf(frame, "guide", xiv.Layout.frames.party)
    frame:SetAlpha(1 - xiv.setting("guideAlpha") / 100)

    if guide.mode == "play" and not InCombatLockdown() then
        usual:SetScale(frame:GetScale())
        usual:SetSize(frame:GetSize())
        usual:ClearAllPoints()
        usual:SetPoint(frame:GetPoint(1))
    end
end

local function render()
    if guide.mode == "hidden" then
        frame:Hide()
        xiv.Layout.touch()
        return
    end
    guide.fill(guide.mode)
    if guide.count == 0 then
        frame:Hide()
        return
    end
    local _, _, measured = draw(guide.live)
    guide.remeasure = not measured
    guide.layout()
    frame:Show()
end

function guide.update()
    local mode, bits = state(), flags()
    if mode == guide.mode and bits == guide.flags and not guide.dirty then
        return
    end
    guide.mode, guide.flags, guide.dirty = mode, bits, false
    render()
end

function guide.claimLegend()
    if xiv.setting("guide") == "game" then
        xiv.clearTempCVar(guide.LEGEND)
        return
    end
    xiv.setTempCVar(guide.LEGEND, "0")
end

local driver = CreateFrame("Frame")
driver:Hide()

function guide.changed()
    guide.claimLegend()
    driver:SetShown(xiv.setting("guide") == "ffxiv")
    guide.dirty = true
    guide.update()
end

function guide.preview()
    guide.previewUntil = GetTime() + guide.PREVIEW
    guide.dirty = true
    guide.update()
    C_Timer.After(guide.PREVIEW, guide.update)
end

function guide.sample(stage)
    if xiv.setting("guide") ~= "ffxiv" then
        return nil
    end
    local panel = guide.panel
    if not panel then
        panel = newView(stage)
        panel.root:SetPoint("CENTER", stage, "CENTER")
        guide.panel = panel
    end
    guide.fill("play")
    local width, height = draw(panel)
    guide.dirty = true

    local P = guide.SIDE
    local unit = frame:GetEffectiveScale() / stage:GetEffectiveScale()
    local room = math.min((stage:GetWidth() - 2 * P.pad) / (width * unit), (stage:GetHeight() - 2 * P.pad) / (height * unit))
    local zoom = room
    if room >= 1 then
        zoom = math.min(P.zoom, math.floor(room))
    end
    panel.root:SetScale(zoom * unit)
    return panel.root, zoom
end

local function remeasure()
    guide.dirty = true
end

driver:SetScript("OnUpdate", function(_, elapsed)
    guide.clock = guide.clock + elapsed
    if guide.clock < guide.TICK then
        return
    end
    guide.clock = 0
    if guide.remeasure and frame:IsShown() then
        local _, _, measured = arrange(guide.live)
        guide.remeasure = not measured
        guide.layout()
    end
    guide.update()
end)

xiv.Layout.add("guide", frame)
xiv.Crossbar.onChange(guide.update)
A.watch(remeasure)
xiv.watchFonts(remeasure)

xiv.on("PLAYER_LOGIN", function()
    GamepadMode.RegisterTargetModifierVisualStateChanged(guide.update, guide)
    guide.changed()
end)

xiv.on("GAME_PAD_ACTIVE_CHANGED", remeasure)
xiv.on("GAME_PAD_CONNECTED", remeasure)
xiv.on("DISPLAY_SIZE_CHANGED", remeasure)
xiv.on("UI_SCALE_CHANGED", remeasure)
