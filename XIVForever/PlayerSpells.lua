local _, xiv = ...

local shell = {}
xiv.PlayerSpells = shell

shell.ADDON = "Blizzard_PlayerSpells"
shell.LOAD_AFTER = 1
shell.HINTS = { search = "PADBACK", settings = "PADFORWARD" }

local G = xiv.GameWindow
local PAGES = { xiv.Spellbook, xiv.TalentPage }
local frame = nil
local skins, prompts = {}, {}
local outer = {}
local cross = nil

local function wanted(page)
    return xiv.setting(page.PREFIX) == "ffxiv"
end

local function anyWanted()
    for _, page in ipairs(PAGES) do
        if wanted(page) then
            return true
        end
    end
    return false
end

local function shownPage()
    for _, page in ipairs(PAGES) do
        if skins[page] and page.view():IsShown() then
            return page
        end
    end
    return nil
end

function shell.withHints(entries)
    local list, H = {}, shell.HINTS
    for _, entry in ipairs(entries) do
        if entry.text == FRAME_ACTION_BACK or entry.text == FRAME_ACTION_CLOSE then
            list[#list + 1] = { keys = { H.search }, text = SEARCH, dim = false }
            list[#list + 1] = { keys = { H.settings }, text = SETTINGS, dim = false }
            entry.text = FRAME_ACTION_CLOSE
        end
        if entry.text ~= FRAME_ACTION_NAVIGATE then
            list[#list + 1] = entry
        end
    end
    return list
end

local function dressPrompts(page)
    if not prompts[page] and frame[page.FOOTER] then
        prompts[page] = G.dressPrompts(skins[page], frame[page.FOOTER].inputLegend, page.revise)
        G.dressOverPrompts(skins[page], frame[page.SEARCH_FOOTER])
    end
end

function shell.refreshPrompts(page)
    if prompts[page] then
        prompts[page]()
    end
end

local function keepPlace()
    local page = shownPage()
    if page and G.free(frame) then
        SetUIPanelAttribute(frame, "area", "left")
        SetUIPanelAttribute(frame, "width", skins[page].face:GetWidth())
    end
end

local function showGameFrame(shown)
    for part, alpha in pairs(outer) do
        part:SetAlpha(shown and alpha or 0)
    end
    if G.free(frame) then
        frame:EnableMouse(shown)
    end
    if shown then
        frame.CloseButton:SetSize(cross.width, cross.height)
        frame.CloseButton:ClearAllPoints()
        frame.CloseButton:SetPoint(unpack(cross.point))
        frame.CloseButton:SetShown(not InputUtil.IsGamepadUIEnabled())
    end
end

local function arrange()
    local page = shownPage()
    showGameFrame(page == nil)
    if page then
        G.skins[frame] = skins[page]
        frame.CloseButton:SetSize(xiv.Window.CLOSE, xiv.Window.CLOSE)
        page.arrange()
        G.rescale(frame, page.PREFIX)
        keepPlace()
        dressPrompts(page)
    elseif G.free(frame) then
        frame:SetScale(1)
        SetUIPanelAttribute(frame, "width", frame:GetWidth())
    end
end

local function dress()
    frame = PlayerSpellsFrame
    local button, parts = frame.CloseButton, G.frameArt(frame)
    cross = { point = { button:GetPoint() }, width = button:GetWidth(), height = button:GetHeight() }
    for _, texture in ipairs({ button:GetNormalTexture(), button:GetPushedTexture(), button:GetHighlightTexture() }) do
        parts[#parts + 1] = texture
    end
    for _, part in ipairs(parts) do
        outer[part] = part:GetAlpha()
    end
    for _, page in ipairs(PAGES) do
        if wanted(page) then
            skins[page] = page.dress(frame)
        end
    end

    hooksecurefunc(frame, "UpdateSize", arrange)
    hooksecurefunc(frame, "UpdateFrameTitle", arrange)
    hooksecurefunc(frame, "SetTabMinimized", keepPlace)
    xiv.on("PLAYER_LEVEL_CHANGED", arrange)
    xiv.on("PLAYER_REGEN_ENABLED", arrange)
end

local function dressWhenFree()
    if frame or InCombatLockdown() or PlayerSpellsFrame:IsShown() then
        return
    end
    dress()
end

local function onLoaded()
    dressWhenFree()
    if not frame then
        xiv.on("PLAYER_REGEN_ENABLED", dressWhenFree)
        PlayerSpellsFrame:HookScript("OnHide", dressWhenFree)
    end
end

local function loadEarly()
    if not InCombatLockdown() then
        C_AddOns.LoadAddOn(shell.ADDON)
    end
end

function shell.apply()
    if frame then
        arrange()
    end
end

function shell.setup()
    if anyWanted() then
        EventUtil.ContinueOnAddOnLoaded(shell.ADDON, onLoaded)
        C_Timer.After(shell.LOAD_AFTER, loadEarly)
    end
end

xiv.on("PLAYER_LOGIN", shell.setup)
