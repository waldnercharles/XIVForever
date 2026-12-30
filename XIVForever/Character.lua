local _, xiv = ...

local tr = xiv.text

local character = {}
xiv.Character = character

character.PREFIX = "character"
character.GOLD = { 216 / 255, 187 / 255, 125 / 255 }
character.BOX = { width = 736, height = 622 }
character.LEFT = { x = 16, y = 72, width = 370, height = 530 }
character.RIGHT = { x = 392, y = 72, width = 332, height = 530 }
character.NAME = { x = 700, y = 22, size = 16 }
character.TABS = { left = 16, right = 721, overlap = 5 }
character.NAMES = { STAT_CATEGORY_ATTRIBUTES, CHARACTER_FRAME_TAB_REPUTATION, CHARACTER_FRAME_TAB_SKILLS, CHARACTER_FRAME_TAB_PVP,
    CHARACTER_FRAME_TAB_CURRENCY, CHARACTER_FRAME_TAB_STATISTICS }

local W, G = xiv.Window, xiv.GameWindow
local gear, stats, sides, lists, steer = xiv.CharacterGear, xiv.CharacterStats, xiv.CharacterSides, xiv.CharacterLists, xiv.CharacterCursor
local frame = nil
local skin = nil
local tabs = nil
local prompted = {}

local function placeHost(host, spec)
    host:ClearAllPoints()
    host:SetPoint("TOPLEFT", frame, "TOPLEFT", spec.x, -spec.y)
    host:SetSize(spec.width, spec.height)
end

local function blank(host)
    for _, region in ipairs({ host:GetRegions() }) do
        region:SetAlpha(0)
    end
    for _, child in ipairs({ host:GetChildren() }) do
        child:SetAlpha(0)
    end
end

local function layoutTabs()
    if not skin then
        return
    end
    local shown = {}
    for index, tab in ipairs(tabs) do
        if tab.parent:IsShown() then
            shown[#shown + 1] = tab
        end
        G.paintTab(tab, index == frame.selectedTab, true)
    end
    G.layoutTabs(skin.face, shown, character.TABS)
end

local function writeName()
    local N, name = character.NAME, UnitPVPName("player")
    W.font(skin.name, N.size, xiv.labelFont("Cinzel-Regular.ttf", name))
    skin.name:SetText(name)
end

local function showShoulders()
    G.showShoulders(skin, frame.TabIndicators:IsShown())
end

local function same(entries)
    return entries
end

local function dressPrompts()
    for _, footer in ipairs({ frame.leftFooter or false, frame.rightFooter or false, PaperDollFrame.CharacterViewerFooter or false,
        EquipmentFlyoutFrame.gamepadFooter or false }) do
        if footer and not prompted[footer] then
            prompted[footer] = true
            G.dressPrompts({ face = skin.face }, footer.inputLegend, same)
        end
    end
end

local function arrange()
    if not frame:IsShown() then
        return
    end

    G.layout(skin, character.BOX.width, character.BOX.height, CHARACTER)
    G.rescale(frame, character.PREFIX)
    frame.RightPaneToggleButton:SetShown(frame:IsRightPaneCollapsed())
    writeName()
    layoutTabs()
    showShoulders()
    dressPrompts()
    if PaperDollFrame:IsShown() then
        gear.arrange()
        sides.arrange()
        steer.arrange()
    end
end

local function dress()
    skin = G.dress(frame, G.frameArt(frame))
    G.addTitleLine(skin)
    skin.name = W.text(skin.face, "RIGHT", character.NAME.size, character.GOLD)
    skin.name:SetPoint("RIGHT", skin.face, "TOPLEFT", character.NAME.x, -character.NAME.y)
    tabs = {}
    for index, tab in ipairs(frame.ModeTabs.Tabs) do
        tabs[index] = G.dressTab(tab, character.NAMES[index], layoutTabs)
    end
    G.dressShoulders(skin, showShoulders)
    G.watchScrollHint()

    blank(frame.LeftPaneHost)
    blank(frame.RightPaneHost)
    placeHost(frame.LeftPaneHost, character.LEFT)
    placeHost(frame.RightPaneHost, character.RIGHT)
    G.layoutPanel(skin, character.BOX.width, character.BOX.height)
    gear.dress(frame.RightPaneHost)
    stats.dress(CharacterStatsPaneScrollBox, "player", frame.LeftPaneHost, steer.rows)
    stats.dress(CharacterStatsPanePetScrollBox, "pet", frame.LeftPaneHost, steer.rows)
    stats.watch()
    sides.dress(gear.face())
    lists.dress(frame.LeftPaneHost, steer.rows, steer.away)
    xiv.CharacterPicker.dress()
    xiv.CharacterPages.dress(frame.LeftPaneHost, frame.RightPaneHost)
    steer.watch()
end

function character.apply()
    if skin then
        arrange()
    end
end

function character.needs()
    if xiv.setting("character") ~= "ffxiv" then
        return tr("Off while %1 is set to Default.", tr("Character"))
    end
    return nil
end

function character.setup()
    if character.needs() then
        return
    end
    frame = CharacterFrame
    dress()

    hooksecurefunc(frame, "RefreshDisplay", arrange)
    hooksecurefunc(frame, "UpdateTitle", writeName)
    hooksecurefunc(frame, "UpdateTabLayout", layoutTabs)
    xiv.on("PLAYER_AVG_ITEM_LEVEL_UPDATE", character.apply)
    xiv.on("PLAYER_LEVEL_CHANGED", character.apply)
end

xiv.on("PLAYER_LOGIN", character.setup)
