local _, xiv = ...

local tr = xiv.text

local finder = {}
xiv.GroupFinder = finder

finder.ADDON = "Blizzard_GroupFinder_VanillaStyle"
finder.PREFIX = "groupFinder"
finder.BOX = { width = 662, height = 548 }
finder.TABS = { x = 46, y = 38, width = 570, shoulder = { 29, 633, y = 53 } }
finder.FOOT = { x = 13, y = 490, width = 636 }
finder.MENU = 200

local W, G, K, A = xiv.Window, xiv.GameWindow, xiv.WindowKeys, xiv.ActivityFilter
local frame, skin = nil, nil
local pages, sheets = {}, {}
local pills, buttons, steps = nil, nil, {}
local keys, prompts = nil, nil
local picked, onRow = nil, false

local function padStyle()
    return InputUtil.IsGamepadUIEnabled()
end

local function signal()
    if not frame:IsShown() then
        return
    end
    if not padStyle() then
        prompts.row:Hide()
        return
    end
    if A.shown() then
        K.dropTabs(keys)
        G.showPrompts(prompts, A.prompts())
        return
    end
    K.holdTabs(keys)
    G.showPrompts(prompts, { { keys = { "PAD1" }, text = onRow and tr("Options") or ACTION_LABEL_SELECT }, { keys = { "PAD2" }, text = CLOSE } })
end

local function enterRow(row)
    onRow, picked = true, row
    K.aim(keys, row.card)
    signal()
end

local function leaveRow()
    onRow = false
    K.drop(keys)
    signal()
end

local function seatMenu()
    xiv.CardList.seatMenu(picked.face, finder.MENU)
end

local function names()
    return { C_LFGList.HasActiveEntryInfo() and LFG_LIST_EDIT or tr("List Yourself"), tr("Find a Group"), tr("Player Search") }
end

local function paintTabs()
    local T, chosen = finder.TABS, frame.selectedTab
    local width = T.width / #buttons
    for index, text in ipairs(names()) do
        pills.parts[index].label:SetText(text)
        xiv.Segments.light(pills.parts[index], index == chosen)
    end
    xiv.Segments.layout(pills, T.x, T.y, { width, width, width })
    xiv.Segments.ring(pills, chosen)
    K.link(keys, steps[chosen - 1], steps[chosen + 1])
end

local function aim()
    if not frame:IsShown() or not padStyle() or InCombatLockdown() or A.shown() then
        return
    end
    local page = ({ xiv.GroupListing, xiv.GroupSearch, xiv.PlayerSearch })[frame.selectedTab]
    SmartNavigation:SetTargetButtonForFrame(frame, page.button())
end

local function firstSearch(_, _, inside)
    if inside ~= false and frame.selectedTab == 2 then
        xiv.GroupSearch.first()
    end
end

local function newSteps()
    for index, show in ipairs({ LFGParentFrameTab1_OnClick, LFGParentFrameTab2_OnClick, LFGParentFrameTab3_OnClick }) do
        steps[index] = CreateFrame("Button")
        steps[index]:SetScript("OnClick", function()
            show()
            firstSearch()
        end)
    end
end

local function dressTabs()
    buttons = { frame.ListingTab, frame.BrowsingTab, frame.WhoListingTab }
    for _, button in ipairs(buttons) do
        for _, region in ipairs({ button:GetRegions() }) do
            xiv.park(region, xiv.hiddenParent)
        end
        button:HookScript("OnEnter", function()
            GameTooltip:Hide()
        end)
        G.keepFromCursor(button)
    end
    pills = xiv.Segments.dress(skin.face, buttons)
    frame.BrowsingTab:HookScript("OnMouseUp", firstSearch)
    newSteps()
    hooksecurefunc(frame, "UpdateTabs", paintTabs)
end

local function newSheet(content)
    local X, sheet = finder.FOOT, CreateFrame("Frame", nil, content)
    sheet:SetAllPoints(skin.face)
    W.layoutLine(W.line(sheet, "ARTWORK"), sheet, X.x, X.y, X.width, 1)
    sheets[#sheets + 1] = sheet
    return sheet
end

local function dress()
    local B = finder.BOX
    pages = { LFGListingFrame, LFGBrowseFrame, LFGWhoListFrame }
    for _, page in ipairs(pages) do
        for _, part in ipairs(G.frameArt(page)) do
            part:SetAlpha(0)
        end
    end
    xiv.park(LFGParentFramePortrait, xiv.hiddenParent)
    skin = G.dressPanel(frame, frame, G.frameArt(frame))
    skin.title = W.label(skin.face)
    G.dressClose(skin, LFGParentFrameCloseButton)
    G.keepFromCursor(skin.close)
    frame:SetSize(B.width, B.height)
    frame:SetHitRectInsets(0, 0, 0, 0)

    keys = K.new("Finder", skin, finder.TABS.shoulder, seatMenu)
    prompts = G.newPrompts(skin, skin.face)
    dressTabs()
    local calls = { owner = frame, face = skin.face, signal = signal, enter = enterRow, leave = leaveRow }
    xiv.GroupListing.dress(pages[1], newSheet(pages[1]))
    xiv.GroupSearch.dress(pages[2], newSheet(pages[2]), calls)
    xiv.PlayerSearch.dress(pages[3], newSheet(pages[3]), calls)
end

function finder.apply()
    if skin then
        G.rescale(frame, finder.PREFIX)
    end
end

local function open()
    G.layout(skin, finder.BOX.width, finder.BOX.height, tr("Group Finder"))
    finder.apply()
    paintTabs()
    K.showShoulders(keys)
    onRow = false
    signal()
end

local function close()
    A.close()
    K.close(keys)
end

function finder.needs()
    if xiv.setting("groupFinder") ~= "ffxiv" then
        return tr("Change %1 from Default to use this setting.", tr("Group Finder"))
    end
    return nil
end

local function start()
    frame = LFGParentFrame
    dress()
    finder.apply()
    frame:HookScript("OnShow", open)
    frame:HookScript("OnHide", close)
    for _, page in ipairs(pages) do
        page:HookScript("OnShow", function()
            C_Timer.After(0, aim)
        end)
    end
    EventRegistry:RegisterCallback("TextSizeManager.OnTextScaleUpdated", xiv.PlayerSearch.place, finder)
end

local function setup()
    if finder.needs() then
        return
    elseif not InCombatLockdown() then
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

xiv.on("PLAYER_LOGIN", function()
    EventUtil.ContinueOnAddOnLoaded(finder.ADDON, setup)
end)
