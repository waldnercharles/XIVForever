local _, xiv = ...

local tr = xiv.text

local appearance = {}
xiv.Appearance = appearance

appearance.XIV = "xiv"
appearance.TEXT = "text"
appearance.NUMBER = "number"
appearance.FONT_KEYS = { text = "textFont", number = "numberFont" }
appearance.EDGE_FLAGS = { outline = "OUTLINE", thick = "THICKOUTLINE", none = "" }
appearance.GAME_FONTS = {
    { name = "Friz Quadrata", path = "Fonts\\FRIZQT__.TTF" },
    { name = "Arial Narrow", path = "Fonts\\ARIALN.TTF" },
    { name = "Morpheus", path = "Fonts\\MORPHEUS.TTF" },
    { name = "Skurri", path = "Fonts\\SKURRI.TTF" },
}
appearance.GRAY = { 0.299, 0.587, 0.114 }
appearance.CLASS_CORE = 0.55
appearance.CLASS_EDGE = 0.4
appearance.PALETTE = {
    { tr("White"), "ffffff" }, { tr("Silver"), "c7c7cc" }, { tr("Grey"), "99999e" }, { tr("Slate"), "666670" },
    { tr("Red"), "e64545" }, { tr("Crimson"), "b3243a" }, { tr("Coral"), "ff7f66" }, { tr("Orange"), "ff9933" },
    { tr("Amber"), "ffb833" }, { tr("Gold"), "ffcc33" }, { tr("Yellow"), "f2e64d" }, { tr("Lime"), "a6e64d" },
    { tr("Green"), "66e673" }, { tr("Jade"), "33b380" }, { tr("Teal"), "4cc7eb" }, { tr("Sky"), "66b3ff" },
    { tr("Blue"), "3366e6" }, { tr("Indigo"), "6659e6" }, { tr("Violet"), "9959e6" }, { tr("Purple"), "b34dcc" },
    { tr("Magenta"), "e64db3" }, { tr("Pink"), "ff8cbf" }, { tr("Tan"), "d9b380" }, { tr("Brown"), "a6734d" },
}
appearance.texts = setmetatable({}, { __mode = "k" })
appearance.loading = {}
appearance.watchers = {}
appearance.pending = false

function appearance.namePath()
    local chosen = xiv.setting(appearance.FONT_KEYS.text)
    if chosen == appearance.XIV then
        return xiv.TargetBar.NAME_FONT
    end
    return chosen
end

function appearance.scaled(size)
    return size * xiv.setting("textScale") / 100
end

local function sized(spec, size)
    if spec.steady then
        return size
    end
    return appearance.scaled(size)
end

local function chosenPath(spec)
    local chosen = xiv.setting(appearance.FONT_KEYS[spec.role])
    if chosen == appearance.XIV then
        return spec.path
    end
    return chosen
end

local function setFont(fs, spec, path)
    local edge = spec.edge or xiv.setting("textEdge")
    local flags = edge == appearance.XIV and spec.flags or appearance.EDGE_FLAGS[edge]
    return fs:SetFont(path, sized(spec, spec.size), flags) ~= false
end

local function applyFont(fs, spec)
    local path = chosenPath(spec)
    if xiv.loadFont(path) then
        appearance.loading[fs] = nil
        setFont(fs, spec, path)
        return
    end

    if not setFont(fs, spec, spec.path) then
        setFont(fs, spec, STANDARD_TEXT_FONT)
    end
    appearance.loading[fs] = path
end

local function fontLoaded(path)
    for fs, wanted in pairs(appearance.loading) do
        if wanted == path then
            appearance.loading[fs] = nil
            setFont(fs, appearance.texts[fs], path)
        end
    end
end

local function applyPlace(fs, spec)
    local at = spec.at
    fs:ClearAllPoints()
    local rise = at.cap * (sized(spec, spec.size) - sized(spec, at.against))
    fs:SetPoint(at.point, at.relative, at.relativePoint, at.x, at.y + rise)
end

function appearance.face(fs, path, size, role, flags, steady, edge)
    local spec = appearance.texts[fs]
    local at = spec and spec.at
    spec = { path = path, size = size, role = role or appearance.TEXT, flags = flags or "", at = at, steady = steady,
        edge = edge }
    appearance.texts[fs] = spec
    applyFont(fs, spec)
    if at then
        applyPlace(fs, spec)
    end
end

function appearance.place(fs, point, relative, relativePoint, x, y, cap, against)
    local spec = appearance.texts[fs]
    assert(spec, "place a text after giving it a face")
    spec.at = { point = point, relative = relative, relativePoint = relativePoint, x = x, y = y, cap = cap,
        against = against or 0 }
    applyPlace(fs, spec)
end

function appearance.glowAlpha(alpha)
    if xiv.setting("textEdge") == appearance.XIV then
        return alpha
    end
    return 0
end

function appearance.soften(color)
    local amount = xiv.setting("colorSoftness") / 100
    local bright = xiv.setting("colorBrightness") / 100
    local G = appearance.GRAY
    local gray = color[1] * G[1] + color[2] * G[2] + color[3] * G[3]
    return (color[1] + (gray - color[1]) * amount) * bright, (color[2] + (gray - color[2]) * amount) * bright,
        (color[3] + (gray - color[3]) * amount) * bright
end

function appearance.classTints(class)
    local color = RAID_CLASS_COLORS[class]
    local r, g, b = appearance.soften({ color.r, color.g, color.b })
    local w, e = appearance.CLASS_CORE, appearance.CLASS_EDGE
    return { r + (1 - r) * w, g + (1 - g) * w, b + (1 - b) * w }, { r * e, g * e, b * e }, { r, g, b }
end

function appearance.color(hex)
    local channel = function(at)
        return tonumber(hex:sub(at, at + 1), 16) / 255
    end
    return { channel(1), channel(3), channel(5) }
end

local function paletteValues()
    local values = {}
    for i, pair in ipairs(appearance.PALETTE) do
        values[i] = { value = pair[2], label = pair[1], swatch = appearance.color(pair[2]) }
    end
    return values
end

appearance.palette = paletteValues()

function appearance.colors()
    return appearance.palette
end

function appearance.watch(fn)
    appearance.watchers[#appearance.watchers + 1] = fn
end

function appearance.refresh()
    if InCombatLockdown() then
        appearance.pending = true
        return
    end
    appearance.pending = false
    for fs, spec in pairs(appearance.texts) do
        applyFont(fs, spec)
        if spec.at then
            applyPlace(fs, spec)
        end
    end
    for _, fn in ipairs(appearance.watchers) do
        fn()
    end
end

local function buildFonts(lsm)
    local values = { { value = appearance.XIV, label = tr("XIV"), text = tr("Each element keeps its own font.") } }
    local seen = { [appearance.XIV] = true }
    local function add(path, label)
        if seen[path] then
            return
        end
        seen[path] = true
        values[#values + 1] = { value = path, label = label }
    end
    for _, font in ipairs(xiv.FONTS) do
        add(xiv.fontPath(font), font.name)
    end
    for _, font in ipairs(appearance.GAME_FONTS) do
        add(font.path, font.name)
    end
    if lsm then
        for _, name in ipairs(lsm:List("font")) do
            add(lsm:Fetch("font", name), name)
        end
    end
    return values
end

function appearance.fonts()
    local lsm = xiv.sharedMedia()
    local count = lsm and #lsm:List("font") or 0
    if appearance.fontList == nil or appearance.fontCount ~= count then
        appearance.fontList = buildFonts(lsm)
        appearance.fontCount = count
    end
    return appearance.fontList
end

xiv.watchFonts(fontLoaded)

xiv.on("PLAYER_REGEN_ENABLED", function()
    if appearance.pending then
        appearance.refresh()
    end
end)
