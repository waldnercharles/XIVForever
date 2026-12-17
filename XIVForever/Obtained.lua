local _, xiv = ...

local obtained = {}
xiv.Obtained = obtained

obtained.SCREEN = 1080
obtained.GATHER = 0.3
obtained.LINES = 6
obtained.BLOCKS = 4
obtained.SPEED = 80
obtained.LIFE = 2.5
obtained.FADE_IN = 0.1
obtained.FADE_OUT = 0.5
obtained.GAP = 6
obtained.LINE = 24
obtained.ICON = 21
obtained.CROP = xiv.ICON_CROP
obtained.FRAME_SCALE = 1.2
obtained.FRAME_X = -0.1
obtained.FRAME_Y = 0.075
obtained.ICON_GAP = 6
obtained.COUNT_GAP = 5
obtained.ITEM_SIZE = 17
obtained.NAME_MAX = 420
obtained.XP_LINE = 30
obtained.XP_SIZE = 24
obtained.XP_LABEL_SIZE = 11
obtained.XP_LABEL_GAP = 5
obtained.XP_LABEL_LIFT = 3
obtained.BONUS_LINE = 18
obtained.BONUS_SIZE = 14
obtained.EDGE = {
    color = { 0, 0, 0 },
    ring = {
        { 0.06, 0, 0.12 }, { -0.06, 0, 0.12 }, { 0, 0.06, 0.12 }, { 0, -0.06, 0.12 },
        { 0.042, 0.042, 0.12 }, { -0.042, 0.042, 0.12 }, { 0.042, -0.042, 0.12 }, { -0.042, -0.042, 0.12 },
    },
}
obtained.GLOW = {
    color = { 0, 0.59, 0.95 },
    ring = {
        { 0.0875, 0, 0.225 }, { -0.0875, 0, 0.225 }, { 0, 0.0875, 0.225 }, { 0, -0.0875, 0.225 },
        { 0.1225, 0.1225, 0.11 }, { -0.1225, 0.1225, 0.11 }, { 0.1225, -0.1225, 0.11 }, { -0.1225, -0.1225, 0.11 },
    },
}
obtained.DEFAULT_QUALITY = 1
obtained.FONT = xiv.wordFont("AxisMedium.ttf")
obtained.LABEL_FONT = xiv.MEDIA .. "Fonts\\MiedingerMedium.ttf"
obtained.FRAME = xiv.MEDIA .. "Textures\\Crossbar\\Frame"
obtained.FRAME_COORDS = { 0, 0.1875, 0, 0.1875 }
obtained.MASK = xiv.MEDIA .. "Textures\\IconMask"
obtained.XP_FONTS = { "XIV Jupiter Figures", "XIV Jupiter", "XIV Cinzel" }
obtained.XP_FALLBACK = xiv.MEDIA .. "Fonts\\Cinzel-Regular.ttf"
obtained.LABEL = "EXP"
obtained.UNKNOWN_ICON = "Interface\\Icons\\INV_Misc_QuestionMark"
obtained.COIN_ICON = "Interface\\Icons\\INV_Misc_Coin_01"
obtained.INLINE_TEXTURE = "|T[^:|]+"
obtained.SPACER = "|TInterface\\Common\\spacer"
obtained.DAYLIGHT = "lootFeed"
obtained.DAYLIGHT_ITEMS = "lootFeedItems"
obtained.DAYLIGHT_MONEY = "lootFeedMoney"
obtained.MAGIC = "[%^%$%(%)%.%[%]%*%+%-%?]"
obtained.SPEC = "%%(%d*)%$?([sd%%])"
obtained.ITEM_LINK = "|Hitem:"
obtained.ITEM_NAME = "|h%[(.-)%]|h"
obtained.LINK_QUALITY = "|cnIQ(%d+):"
obtained.ITEM_STRINGS = {
    "LOOT_ITEM_SELF_MULTIPLE", "LOOT_ITEM_SELF",
    "LOOT_ITEM_PUSHED_SELF_MULTIPLE", "LOOT_ITEM_PUSHED_SELF",
    "LOOT_ITEM_CREATED_SELF_MULTIPLE", "LOOT_ITEM_CREATED_SELF",
}
obtained.MONEY_STRINGS = { "YOU_LOOT_MONEY_GUILD", "YOU_LOOT_MONEY", "LOOT_MONEY_SPLIT_GUILD", "LOOT_MONEY_SPLIT" }
obtained.COINS = { { "GOLD_AMOUNT", 10000 }, { "SILVER_AMOUNT", 100 }, { "COPPER_AMOUNT", 1 } }
obtained.XP_STRINGS = {
    { "COMBATLOG_XPGAIN_FIRSTPERSON", 2 },
    { "COMBATLOG_XPGAIN_EXHAUSTION1", 2, 3 },
    { "COMBATLOG_XPGAIN_EXHAUSTION2", 2, 3 },
    { "COMBATLOG_XPGAIN_EXHAUSTION3", 2, 3 },
    { "COMBATLOG_XPGAIN_EXHAUSTION4", 2 },
    { "COMBATLOG_XPGAIN_EXHAUSTION5", 2 },
    { "COMBATLOG_XPGAIN_FIRSTPERSON_UNNAMED", 1 },
    { "COMBATLOG_XPGAIN_QUEST", 1, 2 },
}
obtained.XP_TAILS = { "", "_GROUP", "_RAID" }
obtained.SAMPLE_ITEMS = {
    { "Broken Fang", 2, "Interface\\Icons\\INV_Misc_Bone_08", 0 },
    { "Linen Cloth", 6, "Interface\\Icons\\INV_Fabric_Linen_01", 1 },
    { "Lesser Magic Essence", 1, "Interface\\Icons\\INV_Enchant_EssenceMagicSmall", 2 },
    { "Large Glowing Shard", 1, "Interface\\Icons\\INV_Enchant_ShardGlowingLarge", 3 },
    { "Nexus Crystal", 1, "Interface\\Icons\\INV_Enchant_ShardNexusLarge", 4 },
}
obtained.SAMPLE_MONEY = 12345
obtained.SAMPLE_XP = 1234
obtained.SAMPLE_BONUS = 406
obtained.PANEL = { pad = 16, zoom = 2 }

obtained.xpSeen = nil
obtained.xpMax = nil
obtained.gilCoords = nil
obtained.xpFont = obtained.XP_FALLBACK
obtained.ring = 1
obtained.blocks = {}
obtained.glowSets = {}
obtained.panel = nil
obtained.pending = {
    open = false,
    at = 0,
    xp = 0,
    xpLost = false,
    lineXP = 0,
    bonus = 0,
    bonusOf = 0,
    money = 0,
    items = 0,
    keys = {},
    names = {},
    counts = {},
    icons = {},
}

local function pattern(fmt)
    local parts, slots = {}, {}
    local at, captures = 1, 0
    while true do
        local s, e, position, kind = string.find(fmt, obtained.SPEC, at)
        if not s then
            break
        end
        parts[#parts + 1] = string.gsub(string.sub(fmt, at, s - 1), obtained.MAGIC, "%%%0")
        if kind == "%" then
            parts[#parts + 1] = "%%"
        else
            captures = captures + 1
            slots[tonumber(position) or captures] = captures
            parts[#parts + 1] = kind == "d" and "(%d+)" or "(.-)"
        end
        at = e + 1
    end
    parts[#parts + 1] = string.gsub(string.sub(fmt, at), obtained.MAGIC, "%%%0")
    return table.concat(parts), slots
end

obtained.pattern = pattern

local function compile(key, anchor)
    local fmt = rawget(_G, key)
    if type(fmt) ~= "string" then
        return nil
    end
    local p, slots = pattern(fmt)
    if anchor then
        p = "^" .. p .. "$"
    end
    return { pattern = p, slots = slots, length = #fmt }
end

local function compileAll(keys)
    local lines = {}
    for _, key in ipairs(keys) do
        lines[#lines + 1] = compile(key, true)
    end
    return lines
end

local function compileCoins()
    local coins = {}
    for _, coin in ipairs(obtained.COINS) do
        local line = compile(coin[1], false)
        if line then
            line.copper = coin[2]
            coins[#coins + 1] = line
        end
    end
    return coins
end

local function compileXP()
    local lines = {}
    for _, entry in ipairs(obtained.XP_STRINGS) do
        for _, tail in ipairs(obtained.XP_TAILS) do
            local line = compile(entry[1] .. tail, true)
            if line then
                line.amount = entry[2]
                line.bonus = entry[3]
                lines[#lines + 1] = line
            end
        end
    end
    table.sort(lines, function(a, b) return a.length > b.length end)
    return lines
end

obtained.itemLines = compileAll(obtained.ITEM_STRINGS)
obtained.moneyLines = compileAll(obtained.MONEY_STRINGS)
obtained.coins = compileCoins()
obtained.xpLines = compileXP()

function obtained.parseItem(msg)
    for _, line in ipairs(obtained.itemLines) do
        local a, b = string.match(msg, line.pattern)
        if a then
            local link = select(line.slots[1], a, b)
            if string.find(link, obtained.ITEM_LINK, 1, true) then
                local count = 1
                if line.slots[2] then
                    count = tonumber((select(line.slots[2], a, b)))
                end
                return link, count
            end
        end
    end
    return nil, 0
end

function obtained.parseMoney(msg)
    for _, line in ipairs(obtained.moneyLines) do
        local a, b = string.match(msg, line.pattern)
        if a then
            local text = select(line.slots[1], a, b)
            local copper = 0
            for _, coin in ipairs(obtained.coins) do
                local n = string.match(text, coin.pattern)
                if n then
                    copper = copper + tonumber(n) * coin.copper
                end
            end
            return copper
        end
    end
    return 0
end

function obtained.parseXP(msg)
    for _, line in ipairs(obtained.xpLines) do
        local a, b, c, d, e = string.match(msg, line.pattern)
        if a then
            local amount = tonumber((select(line.slots[line.amount], a, b, c, d, e)))
            local bonus = 0
            if line.bonus then
                local text = select(line.slots[line.bonus], a, b, c, d, e)
                bonus = tonumber((string.gsub(text, "%D", ""))) or 0
            end
            return amount, bonus
        end
    end
    return 0, 0
end

local holder = CreateFrame("Frame", "XIVForeverObtained", UIParent)
holder:SetAllPoints(UIParent)
holder:SetFrameStrata("LOW")
holder:EnableMouse(false)
holder:Hide()
obtained.holder = holder

local function paintGlows(glows, style)
    local color = style.color
    for i, o in ipairs(style.ring) do
        glows[i]:SetTextColor(color[1], color[2], color[3], xiv.Appearance.glowAlpha(o[3]))
    end
end

local function newText(parent, style)
    local glows = {}
    for i = 1, #style.ring do
        glows[i] = parent:CreateFontString(nil, "ARTWORK")
    end
    paintGlows(glows, style)
    obtained.glowSets[#obtained.glowSets + 1] = { glows = glows, style = style }

    local text = parent:CreateFontString(nil, "OVERLAY")
    text:SetTextColor(1, 1, 1, 1)
    return text, glows
end

local function newRow(block)
    local frame = CreateFrame("Frame", nil, block)
    frame:SetSize(1, 1)
    frame:Hide()

    local icon = frame:CreateTexture(nil, "ARTWORK")
    icon:SetPoint("LEFT", frame, "LEFT")

    local iconFrame = frame:CreateTexture(nil, "ARTWORK", nil, 1)
    iconFrame:SetTexture(obtained.FRAME)
    iconFrame:SetTexCoord(unpack(obtained.FRAME_COORDS))
    iconFrame:SetSnapToPixelGrid(false)
    iconFrame:SetTexelSnappingBias(0)

    local mask = frame:CreateMaskTexture()
    mask:SetTexture(obtained.MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetAllPoints(iconFrame)
    icon:AddMaskTexture(mask)

    local count, countGlows = newText(frame, obtained.GLOW)

    local name, nameGlows = newText(frame, obtained.EDGE)
    name:SetJustifyH("LEFT")
    name:SetWordWrap(false)
    for _, glow in ipairs(nameGlows) do
        glow:SetJustifyH("LEFT")
        glow:SetWordWrap(false)
    end

    return {
        frame = frame, icon = icon, iconFrame = iconFrame,
        count = count, countGlows = countGlows, name = name, nameGlows = nameGlows, u = 0,
    }
end

local function setFont(text, glows, ring, font, size, role)
    local A = xiv.Appearance
    local drawn = A.scaled(size)
    A.face(text, font, size, role)
    for i, glow in ipairs(glows) do
        local o = ring[i]
        A.face(glow, font, size, role)
        glow:SetPoint("CENTER", text, "CENTER", o[1] * drawn, o[2] * drawn)
    end
end

local function setText(text, glows, value)
    text:SetText(value)
    for _, glow in ipairs(glows) do
        glow:SetText(value)
    end
end

local function newXP(block)
    local frame = CreateFrame("Frame", nil, block)
    frame:SetSize(1, 1)
    frame:SetPoint("TOPLEFT", block, "TOPLEFT")
    frame:Hide()

    local number, numberGlows = newText(frame, obtained.EDGE)
    number:SetPoint("TOPLEFT", frame, "TOPLEFT")

    local label, labelGlows = newText(frame, obtained.EDGE)
    setFont(label, labelGlows, obtained.EDGE.ring, obtained.LABEL_FONT, obtained.XP_LABEL_SIZE, xiv.Appearance.TEXT)
    setText(label, labelGlows, obtained.LABEL)

    local bonus, bonusGlows = newText(frame, obtained.EDGE)
    bonus:SetPoint("TOPLEFT", label, "BOTTOMLEFT")

    return {
        frame = frame, number = number, numberGlows = numberGlows, label = label, labelGlows = labelGlows,
        bonus = bonus, bonusGlows = bonusGlows, u = 0, font = nil,
    }
end

local function newBlock(parent)
    local frame = CreateFrame("Frame", nil, parent)
    frame:SetSize(1, 1)
    frame:Hide()

    local rows = {}
    for r = 1, obtained.LINES do
        rows[r] = newRow(frame)
    end

    return { frame = frame, xp = newXP(frame), rows = rows, live = false, startAt = 0, shift = 0, height = 0 }
end

for i = 1, obtained.BLOCKS do
    obtained.blocks[i] = newBlock(holder)
end

local function feedShows(path)
    if xiv.daylightHeld("QoL", obtained.DAYLIGHT) then
        return false
    end
    return xiv.daylightSetting("QoL", obtained.DAYLIGHT) == true and xiv.daylightSetting("QoL", path) ~= false
end

function obtained.showsItems()
    return xiv.setting("obtained") == "ffxiv" and xiv.setting("obtainedItems") and not feedShows(obtained.DAYLIGHT_ITEMS)
end

function obtained.showsMoney()
    return xiv.setting("obtained") == "ffxiv" and xiv.setting("obtainedMoney") and not feedShows(obtained.DAYLIGHT_MONEY)
end

function obtained.showsXP()
    return xiv.setting("obtained") == "ffxiv" and xiv.setting("obtainedXP")
end

function obtained.note()
    if xiv.setting("obtained") ~= "ffxiv" then
        return nil
    end
    if feedShows(obtained.DAYLIGHT_ITEMS) or feedShows(obtained.DAYLIGHT_MONEY) then
        return "DaylightUI's loot feed shows your loot, so what it shows (items, money) steps aside here; experience still shows. Change a setting here to take over again, or turn off DaylightUI > QoL > Loot feed."
    end
    if xiv.daylightHeld("QoL", obtained.DAYLIGHT) then
        return "DaylightUI's loot feed is off while this shows your items. Your DaylightUI settings stay as they are."
    end
    return nil
end

local function xpFont()
    local lsm = xiv.sharedMedia()
    if lsm then
        for _, name in ipairs(obtained.XP_FONTS) do
            local path = lsm:Fetch("font", name, true)
            if path then
                return path
            end
        end
    end
    return obtained.XP_FALLBACK
end

local function lineCount(p)
    return p.items + (p.money > 0 and 1 or 0)
end

local function setShown(text, glows, shown)
    text:SetShown(shown)
    for _, glow in ipairs(glows) do
        glow:SetShown(shown)
    end
end

local function fitXP(row, u)
    row.u, row.font = u, obtained.xpFont
    local ring = obtained.EDGE.ring
    setFont(row.number, row.numberGlows, ring, obtained.xpFont, obtained.XP_SIZE * u, xiv.Appearance.NUMBER)
    setFont(row.label, row.labelGlows, ring, obtained.LABEL_FONT, obtained.XP_LABEL_SIZE * u, xiv.Appearance.TEXT)
    row.label:SetPoint("BOTTOMLEFT", row.number, "BOTTOMRIGHT", obtained.XP_LABEL_GAP * u, obtained.XP_LABEL_LIFT * u)
    setFont(row.bonus, row.bonusGlows, ring, obtained.FONT, obtained.BONUS_SIZE * u, xiv.Appearance.NUMBER)
end

local function fillXP(row, p, xp, u)
    if row.u ~= u or row.font ~= obtained.xpFont then
        fitXP(row, u)
    end

    setText(row.number, row.numberGlows, string.format("%d", xp))

    if p.bonus > 0 and p.bonusOf > p.bonus then
        local percent = math.floor(p.bonus * 100 / (p.bonusOf - p.bonus) + 0.5)
        setText(row.bonus, row.bonusGlows, string.format("(+%d%%)", percent))
        setShown(row.bonus, row.bonusGlows, true)
        return obtained.XP_LINE + obtained.BONUS_LINE
    end
    setShown(row.bonus, row.bonusGlows, false)
    return obtained.XP_LINE
end

local function fitRow(row, u)
    row.u = u

    local size = obtained.ICON * u
    row.icon:SetSize(size, size)
    row.iconFrame:SetSize(size * obtained.FRAME_SCALE, size * obtained.FRAME_SCALE)
    row.iconFrame:SetPoint("TOPLEFT", row.icon, "TOPLEFT", size * obtained.FRAME_X, size * obtained.FRAME_Y)

    local text = obtained.ITEM_SIZE * u
    setFont(row.count, row.countGlows, obtained.GLOW.ring, obtained.FONT, text, xiv.Appearance.NUMBER)
    row.count:SetPoint("LEFT", row.icon, "RIGHT", obtained.ICON_GAP * u, 0)

    local width = obtained.NAME_MAX * u
    setFont(row.name, row.nameGlows, obtained.EDGE.ring, obtained.FONT, text, xiv.Appearance.TEXT)
    row.name:SetWidth(width)
    for _, glow in ipairs(row.nameGlows) do
        glow:SetWidth(width)
    end
end

local function fillRow(row, icon, count, name, shape, u, coords)
    if row.u ~= u then
        fitRow(row, u)
    end

    row.icon:SetTexture(icon)
    if coords then
        row.icon:SetTexCoord(coords[1], coords[2], coords[3], coords[4])
    else
        row.icon:SetTexCoord(obtained.CROP, 1 - obtained.CROP, obtained.CROP, 1 - obtained.CROP)
    end

    row.name:SetText(name)
    for _, glow in ipairs(row.nameGlows) do
        glow:SetText(shape)
    end

    if count > 1 then
        setText(row.count, row.countGlows, string.format("%d", count))
        setShown(row.count, row.countGlows, true)
        row.name:SetPoint("LEFT", row.count, "RIGHT", obtained.COUNT_GAP * u, 0)
        return
    end
    setShown(row.count, row.countGlows, false)
    row.name:SetPoint("LEFT", row.icon, "RIGHT", obtained.ICON_GAP * u, 0)
end

local function gilCoords()
    if not obtained.gilCoords then
        local J = xiv.Journal
        local rect = J.PARTS.gil
        obtained.gilCoords = { rect[1] / J.ATLAS_W, rect[2] / J.ATLAS_W, rect[3] / J.ATLAS_H, rect[4] / J.ATLAS_H }
    end
    return obtained.gilCoords
end

local function fill(b, p, xp)
    local s = xiv.setting("obtainedSize") / 100
    local u = s * UIParent:GetHeight() / obtained.SCREEN

    local top = 0
    if xp > 0 then
        top = fillXP(b.xp, p, xp, u)
        b.xp.frame:Show()
    else
        b.xp.frame:Hide()
    end

    for i = 1, p.items do
        local row = b.rows[i]
        row.frame:SetPoint("TOPLEFT", b.frame, "TOPLEFT", 0, -(top + obtained.LINE * (i - 0.5)) * u)
        fillRow(row, p.icons[i], p.counts[i], p.names[i], p.names[i], u)
        row.frame:Show()
    end

    local rows = lineCount(p)
    if p.money > 0 then
        local row = b.rows[rows]
        row.frame:SetPoint("TOPLEFT", b.frame, "TOPLEFT", 0, -(top + obtained.LINE * (rows - 0.5)) * u)
        local money = xiv.Money.text(p.money)
        local shape = string.gsub(money, obtained.INLINE_TEXTURE, obtained.SPACER)
        if xiv.setting("money") == "gil" then
            fillRow(row, xiv.Journal.ART, 1, money, shape, u, gilCoords())
        else
            fillRow(row, xiv.ask(C_CurrencyInfo.GetCoinIcon, p.money) or obtained.COIN_ICON, 1, money, shape, u)
        end
        row.frame:Show()
    end

    for i = rows + 1, obtained.LINES do
        b.rows[i].frame:Hide()
    end

    b.height = (top + obtained.LINE * rows) * s
end

local function take(now)
    local b = obtained.blocks[obtained.ring]
    obtained.ring = obtained.ring % obtained.BLOCKS + 1
    b.live = true
    b.startAt = now
    b.shift = 0
    return b
end

local function push(index, now)
    local blocks = obtained.blocks
    local limit = blocks[index].height + obtained.GAP
    for back = 1, obtained.BLOCKS - 1 do
        local b = blocks[(index - back - 1) % obtained.BLOCKS + 1]
        if not b.live then
            return
        end
        local y = (now - b.startAt) * obtained.SPEED + b.shift
        if y < limit then
            b.shift = b.shift + limit - y
            y = limit
        end
        limit = y + b.height + obtained.GAP
    end
end

local function clearPending(p)
    p.open = false
    p.xp = 0
    p.xpLost = false
    p.lineXP = 0
    p.bonus = 0
    p.bonusOf = 0
    p.money = 0
    p.items = 0
end

local function flush(now)
    local p = obtained.pending
    local xp = p.xp
    if p.xpLost and p.lineXP > xp then
        xp = p.lineXP
    end

    if xp > 0 or lineCount(p) > 0 then
        local index = obtained.ring
        local b = take(now)
        fill(b, p, xp)
        push(index, now)
        b.frame:SetAlpha(0)
        b.frame:Show()
    end

    clearPending(p)
end

local function step()
    local now = GetTime()
    local p = obtained.pending
    if p.open and now - p.at >= obtained.GATHER then
        flush(now)
    end

    local k = UIParent:GetHeight() / obtained.SCREEN
    local x = xiv.setting("obtainedX") * k
    local top = xiv.setting("obtainedY")

    local live = p.open
    for _, b in ipairs(obtained.blocks) do
        if b.live then
            local age = now - b.startAt
            if age >= obtained.LIFE then
                b.live = false
                b.frame:Hide()
            else
                live = true
                b.frame:SetPoint("TOPLEFT", UIParent, "CENTER", x, (top - age * obtained.SPEED - b.shift) * k)
                b.frame:SetAlpha(math.min(1, age / obtained.FADE_IN, (obtained.LIFE - age) / obtained.FADE_OUT))
            end
        end
    end

    if not live then
        holder:SetScript("OnUpdate", nil)
        holder:Hide()
    end
end

local function gather(now)
    local p = obtained.pending
    if p.open then
        return
    end
    p.open = true
    p.at = now
    holder:Show()
    holder:SetScript("OnUpdate", step)
end

local function clear()
    for _, b in ipairs(obtained.blocks) do
        b.live = false
        b.frame:Hide()
    end
    clearPending(obtained.pending)
    holder:SetScript("OnUpdate", nil)
    holder:Hide()
end

local function addItem(key, name, count, icon, now)
    local p = obtained.pending
    for i = 1, p.items do
        if p.keys[i] == key then
            p.counts[i] = p.counts[i] + count
            return
        end
    end
    if lineCount(p) == obtained.LINES then
        flush(now)
    end
    gather(now)

    local i = p.items + 1
    p.items = i
    p.keys[i] = key
    p.names[i] = name
    p.counts[i] = count
    p.icons[i] = icon
end

local function addMoney(copper, now)
    local p = obtained.pending
    if p.money == 0 and lineCount(p) == obtained.LINES then
        flush(now)
    end
    gather(now)
    p.money = p.money + copper
end

local function itemQuality(link)
    local ok, _, _, quality = pcall(C_Item.GetItemInfo, link)
    if ok and not xiv.isSecret(quality) and type(quality) == "number" then
        return quality
    end
    return tonumber(string.match(link, obtained.LINK_QUALITY)) or obtained.DEFAULT_QUALITY
end

local function itemIcon(link)
    local ok, _, _, _, _, icon = pcall(C_Item.GetItemInfoInstant, link)
    if ok and icon and not xiv.isSecret(icon) then
        return icon
    end
    return obtained.UNKNOWN_ICON
end

local function onLoot(_, msg)
    if not obtained.showsItems() or xiv.isSecret(msg) then
        return
    end
    local link, count = obtained.parseItem(msg)
    if not link then
        return
    end
    if itemQuality(link) < xiv.setting("obtainedQuality") then
        return
    end
    addItem(link, string.match(link, obtained.ITEM_NAME) or link, count, itemIcon(link), GetTime())
end

local function onMoney(_, msg)
    if not obtained.showsMoney() or xiv.isSecret(msg) then
        return
    end
    local copper = obtained.parseMoney(msg)
    if copper > 0 then
        addMoney(copper, GetTime())
    end
end

local function onQuestTurnedIn(_, _, _, money)
    if not obtained.showsMoney() or xiv.isSecret(money) or type(money) ~= "number" or money <= 0 then
        return
    end
    addMoney(money, GetTime())
end

local function readXP()
    local xp = xiv.ask(UnitXP, "player")
    local max = xiv.ask(UnitXPMax, "player")
    if type(xp) ~= "number" or type(max) ~= "number" then
        return nil, nil
    end
    return xp, max
end

local function onXP()
    local xp, max = readXP()
    local seen, seenMax = obtained.xpSeen, obtained.xpMax
    obtained.xpSeen, obtained.xpMax = xp, max
    if xiv.quiet() or not obtained.showsXP() then
        return
    end

    local now = GetTime()
    if not xp then
        gather(now)
        obtained.pending.xpLost = true
        return
    end
    if not seen then
        return
    end

    local gain = xp - seen
    if gain < 0 then
        gain = seenMax - seen + xp
    end
    if gain > 0 then
        gather(now)
        obtained.pending.xp = obtained.pending.xp + gain
    end
end

local function onXPLine(_, msg)
    if not obtained.showsXP() or xiv.isSecret(msg) then
        return
    end
    local amount, bonus = obtained.parseXP(msg)
    if amount == 0 then
        return
    end

    gather(GetTime())
    local p = obtained.pending
    p.lineXP = p.lineXP + amount
    if bonus > 0 then
        p.bonus = p.bonus + bonus
        p.bonusOf = p.bonusOf + amount
    end
end

function obtained.refresh()
    local on = xiv.setting("obtained") == "ffxiv"
    xiv.holdDaylight("QoL", obtained.DAYLIGHT, false, on and xiv.setting("obtainedItems"))
    obtained.xpFont = xpFont()
    if not on then
        clear()
    end
end

function obtained.changed()
    xiv.forgetYield("QoL", obtained.DAYLIGHT)
    obtained.refresh()
end

function obtained.preview()
    local now = GetTime()
    local p = obtained.pending
    if p.open then
        flush(now)
    end

    gather(now)
    if xiv.setting("obtainedXP") then
        p.xp = obtained.SAMPLE_XP
        p.bonus = obtained.SAMPLE_BONUS
        p.bonusOf = obtained.SAMPLE_XP
    end
    if xiv.setting("obtainedItems") then
        local lowest = xiv.setting("obtainedQuality")
        for _, item in ipairs(obtained.SAMPLE_ITEMS) do
            if item[4] >= lowest then
                addItem(item[1], item[1], item[2], item[3], now)
            end
        end
    end
    if xiv.setting("obtainedMoney") then
        addMoney(obtained.SAMPLE_MONEY, now)
    end
    flush(now)
end

local function newPanel(stage)
    local block = newBlock(stage)
    local p = {
        items = 0, money = 0, bonus = obtained.SAMPLE_BONUS, bonusOf = obtained.SAMPLE_XP,
        names = {}, counts = {}, icons = {},
    }
    return { root = block.frame, block = block, p = p }
end

local function pickSample(p)
    p.items = 0
    if obtained.showsItems() then
        local lowest = xiv.setting("obtainedQuality")
        for _, item in ipairs(obtained.SAMPLE_ITEMS) do
            if item[4] >= lowest then
                local i = p.items + 1
                p.items = i
                p.names[i], p.counts[i], p.icons[i] = item[1], item[2], item[3]
            end
        end
    end

    p.money = obtained.showsMoney() and obtained.SAMPLE_MONEY or 0
    return obtained.showsXP() and obtained.SAMPLE_XP or 0
end

local function blockWidth(b, p, xp, u)
    local width = 0
    if xp > 0 then
        local row = b.xp
        width = row.number:GetStringWidth() + obtained.XP_LABEL_GAP * u
            + math.max(row.label:GetStringWidth(), row.bonus:GetStringWidth())
    end

    for i = 1, lineCount(p) do
        local row = b.rows[i]
        local reach = (obtained.ICON + obtained.ICON_GAP) * u + row.name:GetStringWidth()
        if row.count:IsShown() then
            reach = reach + row.count:GetStringWidth() + obtained.COUNT_GAP * u
        end
        width = math.max(width, reach)
    end
    return width
end

function obtained.sample(stage)
    local panel = obtained.panel
    if not panel then
        panel = newPanel(stage)
        obtained.panel = panel
    end

    local p, b = panel.p, panel.block
    local xp = pickSample(p)
    if xp == 0 and lineCount(p) == 0 then
        return nil
    end

    fill(b, p, xp)

    local P = obtained.PANEL
    local k = UIParent:GetHeight() / obtained.SCREEN
    local unit = holder:GetEffectiveScale() / stage:GetEffectiveScale()
    local width = blockWidth(b, p, xp, xiv.setting("obtainedSize") / 100 * k)
    local room = math.min((stage:GetWidth() - 2 * P.pad) / (width * unit),
        (stage:GetHeight() - 2 * P.pad) / (b.height * k * unit))
    local zoom = room
    if room >= 1 then
        zoom = math.min(P.zoom, math.floor(room))
    end

    local scale = zoom * unit
    local root = panel.root
    root:SetScale(scale)
    root:ClearAllPoints()
    root:SetPoint("TOPLEFT", stage, "TOPLEFT", P.pad / scale, -P.pad / scale)
    return root, zoom
end

local function unfit(b)
    b.xp.u = 0
    for _, row in ipairs(b.rows) do
        row.u = 0
    end
end

xiv.onLoad(obtained.refresh)
xiv.Appearance.watch(function()
    for _, set in ipairs(obtained.glowSets) do
        paintGlows(set.glows, set.style)
    end
    for _, b in ipairs(obtained.blocks) do
        unfit(b)
    end
    if obtained.panel then
        unfit(obtained.panel.block)
    end
end)

xiv.on("PLAYER_ENTERING_WORLD", function()
    obtained.xpSeen, obtained.xpMax = readXP()
end)

xiv.on("PLAYER_XP_UPDATE", onXP)
xiv.on("CHAT_MSG_COMBAT_XP_GAIN", onXPLine)
xiv.on("CHAT_MSG_LOOT", onLoot)
xiv.on("CHAT_MSG_MONEY", onMoney)
xiv.on("QUEST_TURNED_IN", onQuestTurnedIn)
