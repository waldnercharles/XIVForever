local _, xiv = ...

local tr = xiv.text

xiv.FONTS = {
    { name = "XIV Axis", file = "AxisRegular.ttf" },
    { name = "XIV Axis Medium", file = "AxisMedium.ttf" },
    { name = "XIV Miedinger", file = "MiedingerMedium.ttf" },
    { name = "XIV Eurostile Extended", file = "EurostileExtended.ttf" },
    { name = "XIV Eurostile Extended Black", file = "EurostileExtendedBlack.ttf" },
    { name = "XIV Eurostile Bold", file = "EurostileBold.ttf" },
    { name = "XIV Eurostile Oblique", file = "EurostileOblique.ttf" },
    { name = "XIV EuroStyle", file = "EuroStyleNormal.ttf" },
    { name = "XIV Maven Pro", file = "MavenPro-Regular.ttf" },
    { name = "XIV Maven Pro Medium", file = "MavenPro-Medium.ttf" },
    { name = "XIV Maven Pro Bold", file = "MavenPro-Bold.ttf" },
    { name = "XIV Maven Pro Black", file = "MavenPro-Black.ttf" },
    { name = "XIV Cinzel", file = "Cinzel-Regular.ttf" },
    { name = "XIV Jupiter", file = "Jupiter Pro Regular.otf" },
    { name = "XIV Jupiter Figures", file = "Jupiter Pro Figures.otf" },
}

xiv.CJK_FONTS = {
    { name = "XIV Noto Sans SC", file = "NotoSansSC-Medium.ttf", locale = "zhCN" },
    { name = "XIV Noto Sans TC", file = "NotoSansTC-Medium.ttf", locale = "zhTW" },
    { name = "XIV Noto Sans KR", file = "NotoSansKR-Medium.ttf", locale = "koKR" },
    { name = "XIV Noto Sans JP", file = "NotoSansJP-Medium.ttf", locale = "western" },
}

xiv.TIMER_FONTS = {
    fixed = xiv.MEDIA .. "Fonts\\AxisTimer.ttf",
    proportional = xiv.MEDIA .. "Fonts\\AxisTimerProportional.ttf",
}

xiv.SOUNDS = {
    { key = "switchTarget", label = tr("Switch Target"), file = "FFXIV_Switch_Target.mp3", pool = "short" },
    { key = "untarget", label = tr("Untarget"), file = "FFXIV_Untarget.mp3", pool = "short" },
    { key = "confirm", label = tr("Confirm"), file = "FFXIV_Confirm.mp3", pool = "short" },
    { key = "cancel", label = tr("Cancel"), file = "FFXIV_Cancel.mp3", pool = "short" },
    { key = "openWindow", label = tr("Open Window"), file = "FFXIV_Open_Window.mp3", pool = "short" },
    { key = "closeWindow", label = tr("Close Window"), file = "FFXIV_Close_Window.mp3", pool = "short" },
    { key = "obtainItem", label = tr("Obtain Item"), file = "FFXIV_Obtain_Item.mp3", pool = "short" },
    { key = "removeItem", label = tr("Remove Item"), file = "FFXIV_Remove_Item.mp3", pool = "short" },
    { key = "changeHotbar", label = tr("Change Hotbar"), file = "FFXIV_Change_Hotbar.mp3", pool = "short" },
    { key = "gearSet", label = tr("Change Gear Set"), file = "FFXIV_Change_Gear_Set.mp3", pool = "short" },
    { key = "screenshot", label = tr("Screenshot"), file = "FFXIV_Screenshot.mp3", pool = "short" },
    { key = "cameraMode", label = tr("Camera Mode"), file = "FFXIV_Camera_Mode.mp3", pool = "short" },
    { key = "enterChat", label = tr("Enter Chat"), file = "FFXIV_Enter_Chat.mp3", pool = "short" },
    { key = "registerDuty", label = tr("Register Duty"), file = "FFXIV_Register_Duty.mp3", pool = "short" },
    { key = "notification", label = tr("Notification"), file = "FFXIV_Notification.mp3", pool = "short" },
    { key = "aggro", label = tr("Aggro"), file = "FFXIV_Aggro.mp3", pool = "short" },
    { key = "error", label = tr("Error"), file = "FFXIV_Error.mp3", pool = "short" },
    { key = "tell1", label = tr("Incoming Tell 1"), file = "FFXIV_Incoming_Tell_1.mp3", pool = "short" },
    { key = "tell2", label = tr("Incoming Tell 2"), file = "FFXIV_Incoming_Tell_2.mp3", pool = "short" },
    { key = "tell3", label = tr("Incoming Tell 3"), file = "FFXIV_Incoming_Tell_3.mp3", pool = "short" },
    { key = "linkshell", label = tr("Linkshell Transmission"), file = "FFXIV_Linkshell_Transmission.mp3", pool = "short" },
    { key = "gaugeFull", label = tr("Gauge Full"), file = "FFXIV_Gauge_Full.ogg", pool = "short" },
    { key = "gaugeChime", label = tr("Gauge Chime"), file = "FFXIV_UI_153.ogg", pool = "short" },
    { key = "moogle", label = tr("Moogle"), file = "FFXIV_Moogle_%d.ogg", takes = 4, pool = "short" },
    { key = "kupo", label = tr("Kupo"), file = "FFXIV_Kupo_Hello.ogg", pool = "short" },
    { key = "kupoBye", label = tr("Kupo, farewell"), file = "FFXIV_Kupo_Goodbye.ogg", pool = "short" },
    { key = "doorOpen", label = tr("Door Opens"), file = "FFXIV_Door_Open.ogg", pool = "short" },
    { key = "doorClose", label = tr("Door Closes"), file = "FFXIV_Door_Close.ogg", pool = "short" },
    { key = "bagOpen", label = tr("Bag Opens"), file = "FFXIV_Bag_Open.ogg", pool = "short" },
    { key = "bagClose", label = tr("Bag Closes"), file = "FFXIV_Bag_Close.ogg", pool = "short" },
    { key = "anvil", label = tr("Anvil"), file = "FFXIV_Anvil_%d.ogg", takes = 5, pool = "short" },
    { key = "lbUnlocked", label = tr("Limit Break Unlocked"), file = "FFXIV_Limit_Break_Unlocked.mp3", pool = "short" },
    { key = "questAccepted", label = tr("Quest Accepted"), file = "FFXIV_Quest_Accepted.ogg", pool = "accept" },
    { key = "questAcceptedHW", label = tr("Quest Accepted (Heavensward)"), file = "FFXIV_Quest_Accepted_HW.ogg", pool = "accept" },
    { key = "questAcceptedSB", label = tr("Quest Accepted (Stormblood)"), file = "FFXIV_Quest_Accepted_SB.ogg", pool = "accept" },
    { key = "questAcceptedShB", label = tr("Quest Accepted (Shadowbringers)"), file = "FFXIV_Quest_Accepted_ShB.ogg", pool = "accept" },
    { key = "questAcceptedEW", label = tr("Quest Accepted (Endwalker)"), file = "FFXIV_Quest_Accepted_EW.ogg", pool = "accept" },
    { key = "questAcceptedDT", label = tr("Quest Accepted (Dawntrail)"), file = "FFXIV_Quest_Accepted_DT.mp3", pool = "accept" },
    { key = "questAcceptedIsland", label = tr("Quest Accepted (Island)"), file = "FFXIV_Quest_Accepted_Island.ogg", pool = "accept" },
    { key = "questAcceptedTribal", label = tr("Quest Accepted (Tribal)"), file = "FFXIV_Quest_Accepted_Tribal.ogg", pool = "accept" },
    { key = "questComplete", label = tr("Quest Complete"), file = "FFXIV_Quest_Complete.ogg", pool = "complete" },
    { key = "questCompleteHW", label = tr("Quest Complete (Heavensward)"), file = "FFXIV_Quest_Complete_HW.ogg", pool = "complete" },
    { key = "questCompleteSB", label = tr("Quest Complete (Stormblood)"), file = "FFXIV_Quest_Complete_SB.ogg", pool = "complete" },
    { key = "questCompleteShB", label = tr("Quest Complete (Shadowbringers)"), file = "FFXIV_Quest_Complete_ShB.ogg", pool = "complete" },
    { key = "questCompleteEW", label = tr("Quest Complete (Endwalker)"), file = "FFXIV_Quest_Complete_EW.ogg", pool = "complete" },
    { key = "questCompleteDT", label = tr("Quest Complete (Dawntrail)"), file = "FFXIV_Quest_Complete_DT.mp3", pool = "complete" },
    { key = "questCompleteIsland", label = tr("Quest Complete (Island)"), file = "FFXIV_Quest_Complete_Island.ogg", pool = "complete" },
    { key = "levelUp", label = tr("Level Up"), file = "FFXIV_Level_Up.mp3", pool = "fanfare" },
    { key = "featureUnlocked", label = tr("Feature Unlocked"), file = "FFXIV_Feature_Unlocked.mp3", pool = "fanfare" },
    { key = "huntingLog", label = tr("Hunting Log Complete"), file = "FFXIV_Hunting_Log_Complete.mp3", pool = "fanfare" },
    { key = "winLot", label = tr("Win Lot"), file = "FFXIV_Win_Lot.mp3", pool = "fanfare" },
    { key = "fullParty", label = tr("Full Party"), file = "FFXIV_Full_Party.mp3", pool = "fanfare" },
    { key = "enterInstance", label = tr("Enter Instance"), file = "FFXIV_Enter_Instance.mp3", pool = "fanfare" },
    { key = "instanceFailed", label = tr("Instance Failed"), file = "FFXIV_Instance_Failed.mp3", pool = "fanfare" },
    { key = "fateStart", label = tr("FATE Start"), file = "FFXIV_FATE01_Start.mp3", pool = "fanfare" },
    { key = "fateComplete", label = tr("FATE Complete"), file = "FFXIV_FATE01_Complete.mp3", pool = "fanfare" },
    { key = "bossFateStart", label = tr("Boss FATE Start"), file = "FFXIV_FATE02_Start.mp3", pool = "fanfare" },
    { key = "bossFateComplete", label = tr("Boss FATE Complete"), file = "FFXIV_FATE02_Complete.mp3", pool = "fanfare" },
    { key = "leveStart", label = tr("Guildleve Commenced"), file = "FFXIV_Guildleve_Commenced.mp3", pool = "fanfare" },
    { key = "leveComplete", label = tr("Guildleve Complete"), file = "FFXIV_Guildleve_Complete.mp3", pool = "fanfare" },
    { key = "lbCharged", label = tr("Limit Break Charged"), file = "FFXIV_Limit_Break_Charged.mp3", pool = "fanfare" },
    { key = "lbActivated", label = tr("Limit Break Activated"), file = "FFXIV_Limit_Break_Activated.mp3", pool = "fanfare" },
    { key = "logOut", label = tr("Log Out"), file = "FFXIV_Log_Out.mp3", pool = "fanfare" },
    { key = "startGame", label = tr("Start Game"), file = "FFXIV_Start_Game.mp3", pool = "fanfare" },
    { key = "enlistMaelstrom", label = tr("Enlist: Maelstrom"), file = "FFXIV_Enlist_Maelstrom.mp3", pool = "fanfare" },
    { key = "enlistTwinAdders", label = tr("Enlist: Twin Adders"), file = "FFXIV_Enlist_Twin_Adders.mp3", pool = "fanfare" },
    { key = "enlistFlames", label = tr("Enlist: Immortal Flames"), file = "FFXIV_Enlist_Immortal_Flames.mp3", pool = "fanfare" },
    { key = "promoMaelstrom", label = tr("Promotion: Maelstrom"), file = "FFXIV_Maelstrom_Promotion.mp3", pool = "fanfare" },
    { key = "promoTwinAdders", label = tr("Promotion: Twin Adders"), file = "FFXIV_Twin_Adders_Promotion.mp3", pool = "fanfare" },
    { key = "promoFlames", label = tr("Promotion: Immortal Flames"), file = "FFXIV_Immortal_Flames_Promotion.mp3", pool = "fanfare" },
    { key = "decide", label = tr("Switch"), file = "FFXIV_UI_103.ogg", pool = "short" },
    { key = "leave", label = tr("Leave"), file = "FFXIV_UI_110.ogg", pool = "short" },
    { key = "cursor074", label = tr("Cursor 1"), file = "FFXIV_UI_074.ogg", pool = "cursor" },
    { key = "cursor122", label = tr("Cursor 2"), file = "FFXIV_UI_122.ogg", pool = "cursor" },
    { key = "cursor101", label = tr("Cursor 3"), file = "FFXIV_UI_101.ogg", pool = "cursor" },
    { key = "tick140", label = tr("Tick 1"), file = "FFXIV_UI_140.ogg", pool = "tick" },
    { key = "tick088", label = tr("Tick 2"), file = "FFXIV_UI_088.ogg", pool = "tick" },
}

xiv.SOUND_BY_KEY = {}
for _, sound in ipairs(xiv.SOUNDS) do
    xiv.SOUND_BY_KEY[sound.key] = sound
end

function xiv.fontPath(font)
    return xiv.MEDIA .. "Fonts\\" .. font.file
end

local function nextTake(sound)
    local take = math.random(sound.takes - 1)
    if take >= (sound.last or sound.takes) then
        take = take + 1
    end
    sound.last = take
    return take
end

function xiv.soundPath(sound, take)
    local file = sound.file
    if sound.takes then
        file = string.format(file, take or nextTake(sound))
    end
    return xiv.MEDIA .. "Sounds\\" .. file
end

function xiv.sharedMedia()
    if type(LibStub) ~= "table" then
        return nil
    end
    return LibStub("LibSharedMedia-3.0", true)
end

function xiv.registerMedia()
    local lsm = xiv.sharedMedia()
    if not lsm then
        return
    end
    for _, font in ipairs(xiv.FONTS) do
        pcall(lsm.Register, lsm, "font", font.name, xiv.fontPath(font))
    end
    for _, font in ipairs(xiv.CJK_FONTS) do
        local mask = bit.bor(lsm["LOCALE_BIT_" .. font.locale], lsm.LOCALE_BIT_western)
        pcall(lsm.Register, lsm, "font", font.name, xiv.fontPath(font), mask)
    end
    for _, sound in ipairs(xiv.SOUNDS) do
        pcall(lsm.Register, lsm, "sound", "XIV " .. sound.label, xiv.soundPath(sound, 1))
    end
end

xiv.registerMedia()

local shelf = CreateFrame("Frame", nil, UIParent)
shelf:SetSize(1, 1)
shelf:SetPoint("TOPLEFT")
shelf:SetAlpha(0)

local shut = CreateFrame("Frame")
shut:Hide()
local probe = shut:CreateFontString(nil, "BACKGROUND")

xiv.FONT_STEP = 0.2
xiv.FONT_TIME = 10
xiv.fontLoads = {}
xiv.fontWaits = {}
xiv.fontWatchers = {}
xiv.fontTicking = false

local function loaded(path)
    return probe:SetFont(path, 12, "") ~= false
end

local function checkFonts()
    xiv.fontTicking = false
    local now = GetTime()
    local done = {}
    for path, deadline in pairs(xiv.fontWaits) do
        if loaded(path) then
            done[#done + 1] = path
        elseif now >= deadline then
            xiv.fontWaits[path] = nil
        end
    end
    for _, path in ipairs(done) do
        xiv.fontWaits[path] = nil
    end
    for _, path in ipairs(done) do
        for _, fn in ipairs(xiv.fontWatchers) do
            fn(path)
        end
    end
    if next(xiv.fontWaits) then
        xiv.fontTicking = true
        C_Timer.After(xiv.FONT_STEP, checkFonts)
    end
end

function xiv.watchFonts(fn)
    xiv.fontWatchers[#xiv.fontWatchers + 1] = fn
end

function xiv.loadFont(path)
    if loaded(path) then
        return true
    end
    if xiv.fontLoads[path] then
        return false
    end

    local holder = shelf:CreateFontString(nil, "BACKGROUND")
    holder:SetPoint("TOPLEFT")
    holder:SetFont(path, 12, "")
    xiv.fontLoads[path] = holder
    xiv.fontWaits[path] = GetTime() + xiv.FONT_TIME
    if not xiv.fontTicking then
        xiv.fontTicking = true
        C_Timer.After(xiv.FONT_STEP, checkFonts)
    end
    return false
end

for _, font in ipairs(xiv.FONTS) do
    xiv.loadFont(xiv.fontPath(font))
end
for _, path in pairs(xiv.TIMER_FONTS) do
    xiv.loadFont(path)
end
if xiv.LOCALE_FONT then
    xiv.loadFont(xiv.LOCALE_FONT)
end
