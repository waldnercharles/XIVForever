local _, xiv = ...

local tr = xiv.text

local crafting = {}
xiv.Crafting = crafting

crafting.PREFIX = "professions"
crafting.CLAIM = "crafting"
crafting.KEYS = { all = "XIVForeverCraftAll", menu = "XIVForeverCraftMenu", search = "XIVForeverCraftSearch", amount = "XIVForeverCraftAmount",
    other = "XIVForeverCraftOther" }
crafting.EVENTS = { "TRADE_SKILL_SHOW", "TRADE_SKILL_LIST_UPDATE", "TRADE_SKILL_DATA_SOURCE_CHANGED", "TRADE_SKILL_FAVORITES_CHANGED", "SKILL_LINES_CHANGED",
    "NEW_RECIPE_LEARNED" }
crafting.STOCK = { "BAG_UPDATE_DELAYED", "GET_ITEM_INFO_RECEIVED", "UPDATE_TRADESKILL_CAST_STOPPED", "PLAYER_REGEN_ENABLED" }
crafting.CASTS = { "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_FAILED", "UNIT_SPELLCAST_INTERRUPTED" }
crafting.BOX = { width = 900, height = 650, cover = 420 }
crafting.LINE = { x = 10, y = 76, width = 882 }
crafting.WALLS = { 178, 512, y = 79, height = 552 }
crafting.TABS = { x = 14, pad = 42, y = 40, size = 32, pitch = 34, glyph = { x = 2, y = 4, size = 28 }, list = { inset = 6, size = 20 }, lit = 0.35,
    key = { left = 21, right = 19, y = 57 } }
crafting.NAME = 858
crafting.RANK = { box = { x = 508, y = 36, width = 380, height = 38, cap = 7 }, name = { x = 520, y = 47, size = 12 }, value = { x = 876, y = 47, size = 13.4 },
    bar = { x = 518, y = 58, width = 360, height = 12 } }
crafting.MENU = { x = 60, y = -30 }
crafting.WATCH = 0.75

crafting.frame = nil
crafting.face = nil
crafting.page = nil
crafting.cover = nil

local W, G, L, D, recipes, book = xiv.Window, xiv.GameWindow, xiv.RecipeList, xiv.RecipeDetails, xiv.Recipes, xiv.ProfessionBook
local frame, skin = nil, nil
local tabs = {}
local rank = nil
local reprompts = {}
local queued, stale, stocked = false, false, false
local opened = nil
local kind, part = nil, nil
local met = ""
local wanted = nil

local function onBook()
    return frame.BookPage:IsShown()
end

local function crafts()
    return frame:IsShown() and not onBook() and recipes.craft ~= nil
end

function crafting.reprompt()
    for _, relay in ipairs(reprompts) do
        relay()
    end
end

function crafting.focus(what, about)
    if kind ~= what or part ~= about then
        kind, part = what, about
        crafting.reprompt()
    end
end

function crafting.needs(entry)
    return C_TradeSkillUI.GetRecipeRequirements(entry.id)
end

function crafting.fits(entry)
    for _, need in ipairs(crafting.needs(entry)) do
        if not need.met then
            return false
        end
    end
    return true
end

function crafting.busy()
    return UnitCastingInfo("player") ~= nil or C_TradeSkillUI.IsRecipeRepeating()
end

function crafting.show(entry)
    D.show(entry)
    crafting.reprompt()
end

crafting.craft = D.craft

function crafting.beyond()
    return D.first()
end

function crafting.refill()
    if L.refresh() and InputUtil.IsGamepadUIEnabled() then
        SmartNavigation:RefreshButtonGroups(frame)
    end
end

function crafting.started(entry, count)
    if count > 1 then
        xiv.QuickSynthesis.open(crafting, entry, count)
    end
end

local function paintTabs()
    local T, K, shown = crafting.TABS, crafting.TABS.key, frame.TabIndicators:IsShown()
    local x = shown and T.pad or T.x
    for _, tab in ipairs(tabs) do
        if tab.button:IsShown() then
            W.put(tab.button, skin.face, x, T.y, T.size, T.size)
            if tab.glyph and tab.button.skillLine then
                xiv.JobIcons.paint(tab.glyph, xiv.CraftIcons.of(tab.button.skillLine, tab.button.Icon:GetTexture()))
            end
            tab.ring:SetShown(tab.button.SelectedTexture:IsShown())
            x = x + T.pitch
        end
    end
    for side, shoulder in pairs(skin.shoulders) do
        shoulder.frame:SetShown(shown)
        if shown then
            local middle = side == "LEFT" and T.pad - K.left or x - T.pitch + T.size + K.right
            G.placeShoulder(shoulder, "TOPLEFT", middle, K.y)
        end
    end
end

local function paintHead()
    local craft = recipes.craft
    rank.panel:SetShown(not onBook())
    if onBook() then
        xiv.ClassBadge.letters(skin.badge.name, xiv.ClassBadge.NAME.size, TRADE_SKILLS)
        skin.badge.name:SetPoint("RIGHT", skin.badge.host, "TOPLEFT", crafting.NAME, -xiv.ClassBadge.NAME.y)
        xiv.JobIcons.show(skin.badge.icon, false)
        return
    end

    local title, value = book.rank(craft.rank, craft.most, craft.bonus)
    xiv.ClassBadge.write(skin.badge, crafting.NAME, { name = craft.name, icon = xiv.CraftIcons.of(craft.line, C_TradeSkillUI.GetTradeSkillTexture(craft.line)) })
    rank.name:SetText(craft.owner or title)
    rank.value:SetText(value)
    G.fillGauge(rank.gauge, craft.most > 0 and craft.rank / craft.most or 0)
end

local function claim()
    local K = crafting.KEYS
    if crafts() and InputUtil.IsGamepadUIEnabled() then
        xiv.Binds.claim(crafting.CLAIM, { PAD1 = G.PRESS, PAD3 = K.all, PAD4 = K.menu, PADBACK = K.search, PADRSTICK = K.amount,
            PADFORWARD = K.other }, false, true, false, true)
    else
        xiv.Binds.release(crafting.CLAIM)
    end
end

local function modal()
    return xiv.EnchantTargets.shown() or xiv.RowMenu.shown() or xiv.QuickSynthesis.shown() or xiv.Synthesis.shown()
end

local function keepAway(nav, button)
    if button and (xiv.QuickSynthesis.shown() or xiv.Synthesis.shown()) and nav:GetActiveFrame() == frame then
        nav:HideCursor()
    end
end

local function size()
    local B, face = crafting.BOX, skin.face
    G.layoutPanel(skin, B.width, B.height)
    G.rescale(frame, crafting.PREFIX)
    face:SetSize(B.width, onBook() and B.cover or B.height)
    W.layoutFrame(skin.window, face, 0, 0, face:GetWidth(), face:GetHeight(), 1, xiv.Layout.pixels(face))
end

local function aim()
    if crafts() and not modal() then
        L.aim()
    end
end

local function arrive()
    local now = onBook() and "book" or recipes.craft.line
    if opened ~= now then
        opened = now
        L.search:SetText(recipes.word)
        size()
        claim()
        C_Timer.After(0, aim)
    end
end

local function refresh()
    queued = false
    if not frame:IsShown() then
        return
    end

    if stale and recipes.ready() then
        recipes.gather()
        stale = false
    elseif stocked and recipes.craft then
        recipes.recount()
    end
    stocked = false

    crafting.cover:SetShown(onBook())
    crafting.page:SetShown(crafts())
    if onBook() then
        arrive()
        book.refresh()
    elseif recipes.craft then
        arrive()
        crafting.refill()
        if wanted and recipes.byID[wanted] then
            L.find(recipes.byID[wanted])
            wanted = nil
        end
    else
        return
    end
    paintHead()
    paintTabs()
    crafting.reprompt()
end

function crafting.queue()
    if not queued and frame:IsShown() then
        queued = true
        C_Timer.After(0, refresh)
    end
end

local function relist()
    stale = true
    crafting.queue()
end

local function restock()
    stocked = true
    crafting.queue()
end

local function watch()
    if not crafts() or not L.chosen() then
        return
    end
    local now = ""
    for _, need in ipairs(crafting.needs(L.chosen())) do
        now = now .. (need.met and "1" or "0")
    end
    if now ~= met then
        met = now
        L.paintNeeds()
        D.paint()
        crafting.reprompt()
    end
end

local function link(entry)
    if not ChatFrameUtil.InsertLink(entry.link) then
        ChatFrameUtil.OpenChat(entry.link)
    end
end

function crafting.favor(entry)
    C_TradeSkillUI.SetRecipeFavorite(entry.id, not entry.favorite)
    relist()
end

local function openMenu()
    local M, entry = crafting.MENU, L.chosen()
    if modal() or not entry then
        return
    end
    local button = L.target()
    local rows = { { text = SOCIAL_SHARE_TEXT, run = function()
        link(entry)
    end } }
    if entry.learned and recipes.craft.mine then
        table.insert(rows, 1, { text = entry.favorite and REMOVE_FAVORITE_STATUS or ADD_FAVORITE_STATUS, run = function()
            crafting.favor(entry)
        end })
    end
    xiv.Sounds.accept()
    xiv.RowMenu.open({ owner = frame, host = skin.face, beside = button, back = button, x = M.x, y = M.y, watch = crafting.reprompt, rows = rows })
end

local function search()
    if modal() then
        return
    elseif L.search:HasFocus() then
        L.search:ClearFocus()
    else
        L.search:SetFocus()
    end
end

local function mainPrompt(entry)
    if kind == "group" then
        return { keys = { "PAD1" }, text = ACTION_LABEL_SELECT }
    elseif kind == "part" then
        return { keys = { "PAD1" }, text = tr("Show Recipe"), dim = not D.maker(part) }
    elseif kind == "target" then
        return { keys = { "PAD1" }, text = PROFESSIONS_ADD_ENCHANT }
    end
    return { keys = { "PAD1" }, text = entry and entry.enchant and CREATE_PROFESSION_ENCHANT or tr("Synthesize"), dim = not D.ready(entry) }
end

local function revise(entries)
    if xiv.QuickSynthesis.shown() then
        return xiv.QuickSynthesis.prompts()
    elseif xiv.Synthesis.shown() then
        return xiv.Synthesis.prompts()
    elseif modal() then
        return xiv.Ask.prompts()
    elseif onBook() or not recipes.craft then
        return entries
    end

    local entry = L.chosen()
    local shown, counted = { mainPrompt(entry) }, entry ~= nil and not entry.enchant
    if counted then
        shown[#shown + 1] = { keys = { "PAD3" }, text = tr("Synthesize All"), dim = not D.canAll() }
        shown[#shown + 1] = { keys = { "PADRSTICK" }, text = tr("Amount"), dim = not D.canAll() }
    end
    shown[#shown + 1] = { keys = { "PADFORWARD" }, text = D.otherName(), dim = not D.ready(entry) }
    shown[#shown + 1] = { keys = { "PAD4" }, text = tr("More"), dim = entry == nil }
    shown[#shown + 1] = { keys = { "PADBACK" }, text = SEARCH }
    for _, known in ipairs(entries) do
        if known.keys[1] == "PAD2" then
            shown[#shown + 1] = known
        end
    end
    return shown
end

local function dressTab(button)
    local T = crafting.TABS
    for _, region in ipairs({ button:GetRegions() }) do
        region:SetAlpha(0)
    end
    local tab = { button = button, glyph = nil, ring = W.figure(button, "OVERLAY", "chosen") }
    local back, lit = W.figure(button, "BACKGROUND", "badge"), W.figure(button, "HIGHLIGHT", "badge")
    lit:SetBlendMode("ADD")
    lit:SetAlpha(T.lit)
    for _, art in ipairs({ back, lit, tab.ring }) do
        art:SetAllPoints(button)
    end
    if button == frame.ProfessionsOverviewTab then
        W.put(W.craft(button, "ARTWORK", "list"), button, T.list.inset, T.list.inset, T.list.size, T.list.size)
    else
        tab.glyph = xiv.JobIcons.new(button, "ARTWORK", T.glyph.size)
        tab.glyph:SetPoint("TOPLEFT", button, "TOPLEFT", T.glyph.x, -T.glyph.y)
    end
    hooksecurefunc(button, "SetChecked", crafting.queue)
    return tab
end

local function newRank()
    local R, B = crafting.RANK, crafting.RANK.box
    local panel = CreateFrame("Frame", nil, skin.face)
    W.put(panel, skin.face, 0, 0, crafting.BOX.width, B.y + B.height)
    W.layoutInset(W.figureNine(panel, "BORDER", "panel", B.cap), panel, B.x, B.y, B.width, B.height, 1)
    rank = { panel = panel, name = W.text(panel, "LEFT", R.name.size, L.CREAM), value = W.text(panel, "RIGHT", R.value.size, L.WHITE, D.DIGITS),
        gauge = G.newGauge(panel, R.bar) }
    rank.name:SetPoint("LEFT", panel, "TOPLEFT", R.name.x, -R.name.y)
    rank.value:SetPoint("RIGHT", panel, "TOPLEFT", R.value.x, -R.value.y)
end

local function newPages()
    local A, V = crafting.LINE, crafting.WALLS
    for _, name in ipairs({ "page", "cover" }) do
        local sheet = CreateFrame("Frame", nil, skin.face)
        sheet:SetAllPoints(frame)
        sheet:Hide()
        crafting[name] = sheet
    end
    W.layoutLine(W.line(skin.face, "ARTWORK"), skin.face, A.x, A.y, A.width, 1)
    for _, x in ipairs(V) do
        W.wall(crafting.page, "ARTWORK", x, V.y, V.height)
    end
end

local function dress()
    skin = G.dress(frame, G.frameArt(frame))
    G.loosen(skin)
    G.dressClose(skin, frame.CloseButton)
    crafting.face = skin.face
    xiv.park(frame.CraftingPage, xiv.hiddenParent)
    tDeleteItem(frame.Pages, frame.CraftingPage)

    newPages()
    newRank()
    skin.badge = xiv.ClassBadge.new(skin.face)
    skin.badge.level:Hide()
    G.dressShoulders(skin, crafting.queue)
    tabs[1] = dressTab(frame.ProfessionsOverviewTab)
    for _, button in ipairs(frame.rightProfessionTabs) do
        tabs[#tabs + 1] = dressTab(button)
    end
    L.build(crafting)
    D.build(crafting)
    book.build(crafting)
    G.layout(skin, crafting.BOX.width, crafting.BOX.height, tr("Crafting Log"))
end

local function newKeys()
    local K = crafting.KEYS
    G.newPresser(frame, K.all, function()
        if not modal() then
            D.all()
        end
    end)
    G.newPresser(frame, K.other, function()
        if not modal() then
            D.other()
        end
    end)
    G.newPresser(frame, K.menu, openMenu)
    G.newPresser(frame, K.search, search)
    G.newPresser(frame, K.amount, function()
        if not modal() then
            D.aimAmount()
        end
    end)
end

local function open()
    opened, stale, stocked, kind = nil, true, true, nil
    if InputUtil.IsGamepadUIEnabled() and #reprompts == 0 then
        reprompts[1] = G.dressPrompts(skin, frame.craftingPageFooter.inputLegend, revise)
        reprompts[2] = G.dressPrompts({ face = skin.face }, frame.bookPageFooter.inputLegend, revise)
    end
    crafting.queue()
end

local function close()
    xiv.Binds.release(crafting.CLAIM)
    recipes.forget()
    L.search:ClearFocus()
end

function crafting.apply()
    if skin and frame:IsShown() then
        size()
        crafting.queue()
    end
end

function crafting.needsOn()
    if xiv.setting("professions") ~= "ffxiv" then
        return tr("Change %1 from Default to use this setting.", tr("Professions"))
    end
    return nil
end

local function start()
    dress()
    newKeys()
    for _, event in ipairs(crafting.EVENTS) do
        xiv.on(event, relist)
    end
    for _, event in ipairs(crafting.STOCK) do
        xiv.on(event, restock)
    end
    for _, event in ipairs(crafting.CASTS) do
        xiv.on(event, function(_, unit)
            if unit == "player" then
                crafting.queue()
            end
        end)
    end
    xiv.on("OPEN_RECIPE_RESPONSE", function(_, id)
        wanted = id
        relist()
    end)
    C_Timer.NewTicker(crafting.WATCH, watch)
    frame.BookPage:HookScript("OnShow", crafting.queue)
    frame.BookPage:HookScript("OnHide", crafting.queue)
    hooksecurefunc(SmartNavigation, "SelectButton", keepAway)
    frame:HookScript("OnShow", open)
    frame:HookScript("OnHide", close)
    if frame:IsShown() then
        open()
    end
end

local function setup()
    if crafting.needsOn() then
        return
    end

    frame = ProfessionsFrame
    crafting.frame = frame
    if not InCombatLockdown() then
        start()
        return
    end
    local started = false
    xiv.on("PLAYER_REGEN_ENABLED", function()
        if not started then
            started = true
            start()
        end
    end)
end

EventUtil.ContinueOnAddOnLoaded("Blizzard_Professions", setup)
