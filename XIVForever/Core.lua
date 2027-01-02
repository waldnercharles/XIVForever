local addonName, xiv = ...
XIVForever = xiv

xiv.NAME = addonName
xiv.MEDIA = "Interface\\AddOns\\XIVForever_Media\\"
xiv.LOCALE_FONTS = { zhCN = "NotoSansSC-Medium.ttf", zhTW = "NotoSansTC-Medium.ttf", koKR = "NotoSansKR-Medium.ttf",
    ruRU = "NotoSans-Medium.ttf" }
local localeFont = xiv.LOCALE_FONTS[GetLocale()]
xiv.LOCALE_FONT = localeFont and xiv.MEDIA .. "Fonts\\" .. localeFont

xiv.CYRILLIC_FONT = "TrumpGothicMedium.ttf"
local cyrillic = GetLocale() == "ruRU"
xiv.CAPS_GROW = cyrillic and 1.15 or localeFont and 1.4 or 1

function xiv.wordFont(file)
    if xiv.LOCALE_FONT and not (cyrillic and file == xiv.CYRILLIC_FONT) then
        return xiv.LOCALE_FONT
    end
    return xiv.MEDIA .. "Fonts\\" .. file
end

function xiv.labelFont(file, label)
    if string.find(label, "[\208-\239]") then
        return xiv.wordFont(file)
    end
    return xiv.MEDIA .. "Fonts\\" .. file
end

xiv.ICON_CROP = 4 / 64
xiv.DEFAULTS = {
    sounds = true,
    arrow = true,
    arrowSize = 72,
    arrowHeight = 4,
    arrowSlide = true,
    arrowColor = "ffxiv",
    arrowAuto = true,
    focusArrow = true,
    softRing = true,
    ringNav = false,
    ringDrop = 30,
    ringScale = 60,
    partyTarget = true,
    classIcons = "xiv",
    partyPortrait = "icon",
    platePortrait = "icon",
    portraitBack = "role",
    crossbar = true,
    xhbActivation = "hold",
    xhbWX = false,
    xhbWX8 = false,
    xhbWXOnce = false,
    xhbWXSeparate = false,
    xhbTapTicks = 2,
    xhbWXL = "8L",
    xhbWXR = "8R",
    xhbLR = true,
    xhbLRBar = "X1",
    xhbRLBar = "X1",
    xhbSetChange = true,
    xhbTargetCycle = true,
    xhbAutoAttack = true,
    soundsMenus = true,
    music = true,
    musicBattle = true,
    musicMount = true,
    musicFade = 2,
    musicNightFrom = 18,
    musicNightUntil = 6,
    soundCursor = "cursor101",
    soundAccept = "confirm",
    soundBack = "cancel",
    soundBlocked = "error",
    soundSwitch = "decide",
    soundLeave = "leave",
    countdownTick = "tick140",
    xhbAttackHold = true,
    xhbRankUp = true,
    xhbAutoPlace = true,
    xhbForms = false,
    xhbShowTop = false,
    xhbLock = false,
    xhbAlways = true,
    xhbHelp = true,
    xhbGuide = true,
    xhbDuty = true,
    xhbFadeIdle = 75,
    xhbFadeActive = 0,
    xhbFadeInactive = 50,
    xhbSizeActive = 110,
    xhbSizeInactive = 85,
    xhbDisplayType = 1,
    xhbEdit = true,
    xhbPlaceEdit = true,
    xhbAutoSwitch = false,
    xhbSheathedCustom = false,
    xhbSheathedSets = "128",
    xhbDrawnCustom = false,
    xhbDrawnSets = "12",
    xhbCooldownText = true,
    xhbRecastPos = "corner",
    xhbRecastFont = "xiv",
    xhbRecastSize = 100,
    xhbCountFont = "xiv",
    xhbCountSize = 100,
    xhbLabelFont = "xiv",
    xhbLabelSize = 100,
    xhbRecastStyle = "ffxiv",
    xhbProcStyle = "ants",
    xhbCombo = false,
    xhbComboBehind = "auto",
    xhbComboMoving = true,
    xhbFlashBlue = true,
    xhbRefusedFlash = false,
    xhbDispel = true,
    xhbMasque = false,
    xhbAt = "BOTTOM",
    xhbX = 0,
    xhbY = 90,
    xhbScale = 100,
    xhbAlpha = 0,
    xhbWXLAt = "BOTTOM",
    xhbWXLX = -280,
    xhbWXLY = 225,
    xhbWXLScale = 100,
    xhbWXLAlpha = 0,
    xhbWXRAt = "BOTTOM",
    xhbWXRX = 280,
    xhbWXRY = 225,
    xhbWXRScale = 100,
    xhbWXRAlpha = 0,
    xhbButton = 40,
    xhbButtonGap = 8,
    xhbDiamondGap = 15,
    xhbSideGap = 21,
    xhbTopSpread = 100,
    xhbTopRise = 7,
    mainMenu = "ffxiv",
    menuEntries = true,
    windowCursor = "ffxiv",
    contextMenus = "ffxiv",
    bags = "ffxiv",
    bagsLayout = "all",
    bagsAt = "BOTTOMRIGHT",
    bagsX = -20,
    bagsY = 90,
    bagsScale = 100,
    bank = "ffxiv",
    bankScale = 100,
    merchant = "ffxiv",
    merchantScale = 100,
    merchantIcons = "wow",
    merchantRepairs = "window",
    repairAsk = "always",
    mail = "ffxiv",
    mailScale = 100,
    mailIcons = "xiv",
    character = "ffxiv",
    characterScale = 100,
    characterScore = "score",
    gearTip = true,
    gearMarks = true,
    spellbook = "ffxiv",
    spellbookColumns = "three",
    spellbookScale = 100,
    spellbookIcons = true,
    spellbookLessons = true,
    talents = "ffxiv",
    talentsScale = 100,
    playerTalents = true,
    trade = "ffxiv",
    tradeScale = 100,
    trainer = "ffxiv",
    trainerScale = 100,
    trainerHeads = true,
    stable = "ffxiv",
    stableScale = 100,
    social = "ffxiv",
    socialScale = 100,
    groupFinder = "ffxiv",
    groupFinderScale = 100,
    guild = "ffxiv",
    guildScale = 100,
    professions = "ffxiv",
    professionsScale = 100,
    synthesisGame = false,
    tradeGil = true,
    loot = "ffxiv",
    lootScale = 100,
    rolls = "ffxiv",
    rollsAt = "TOP",
    rollsX = -300,
    rollsY = -240,
    rollsScale = 100,
    rollsFit = true,
    dialogs = "ffxiv",
    dialogsScale = 100,
    itemQuality = false,
    itemNew = false,
    itemQuest = false,
    itemStacks = false,
    itemCategories = false,
    settingsColumn = "icons",
    banners = true,
    bannerQuestAccept = "ffxiv",
    bannerQuestComplete = "ffxiv",
    bannerLevelUp = "ffxiv",
    bannerZone = "ffxiv",
    bannerArea = "ffxiv",
    bannerDutyStart = "ffxiv",
    bannerDutyComplete = "ffxiv",
    bannerDutyFailed = "ffxiv",
    bannerY = 30,
    bannerSize = 100,
    bannerHold = 3,
    bannerDetail = false,
    bannerZoneY = 20,
    bannerZoneSize = 100,
    bannerZoneHold = 3,
    bannerRegion = true,
    bannerZoneSub = false,
    bannerPvP = false,
    bannerZoneColor = "gold",
    bannerFont = "",
    countdown = "ffxiv",
    countdownY = 48,
    countdownSize = 100,
    countdownMessages = true,
    damageNumbers = "ffxiv",
    damageGroups = "ffxiv",
    damageHideXP = true,
    damageNames = true,
    damageIcon = "type",
    dutyList = "ffxiv",
    dutyCount = 5,
    dutyItems = true,
    dutyAt = "TOPRIGHT",
    dutyX = -24,
    dutyY = -300,
    dutyScale = 100,
    dutyAlpha = 0,
    dutyNameSize = 100,
    dutyStepSize = 100,
    dutyWidth = 331,
    dutyFilter = "tracked",
    dutySort = "game",
    dutyHereFirst = false,
    dutyZones = false,
    dutyDone = "dim",
    dutyReady = "full",
    dutyLevels = false,
    dutyTags = false,
    dutyParty = false,
    dutyNameColor = "xiv",
    dutyStepColor = "xiv",
    dutyInstance = "all",
    dutyDungeon = true,
    dutyDungeonBosses = "all",
    dutyRaidBosses = "progress",
    dutyTimer = false,
    dutyFight = "all",
    dutyTips = true,
    dutyClicks = true,
    dutyPanel = false,
    dutyGuide = true,
    dutyTravel = true,
    dutyNav = true,
    questProgress = true,
    dialogue = true,
    dialogueChoices = "auto",
    dialogueIcons = "wow",
    dialogueLowQuests = true,
    dialogueLockedLevels = 0,
    dialogueLockedChains = false,
    dialogueLockedPrereqs = false,
    dialogueStyles = true,
    dialogueCamera = true,
    dialogueLines = true,
    questBanners = true,
    rewardUpgrades = true,
    rewardGil = "off",
    rewardPick = "glow",
    talkSpeed = "xiv",
    talkFade = "soft",
    talkAuto = "off",
    talkVoiceType = "letter",
    talkHighlight = false,
    spokenGreetingFirst = false,
    spokenGreetings = "always",
    spokenStop = "accept",
    listenFight = "hide",
    journalSpots = false,
    talkAt = "BOTTOM",
    talkX = 0,
    talkY = 27,
    talkScale = 100,
    yellAt = "BOTTOM",
    yellX = 0,
    yellY = 27,
    yellScale = 100,
    balloons = true,
    progressHold = 3.4,
    progressColor = "xiv",
    progressSound = true,
    progressKinds = "all",
    progressStack = "stack",
    progressAt = "CENTER",
    progressX = 0,
    progressY = 89,
    progressScale = 100,
    restedMoon = true,
    mapReplace = true,
    minimapPaper = true,
    minimapZoom = 100,
    minimapScale = 100,
    minimapGame = true,
    minimapQuests = true,
    minimapAreas = "off",
    minimapOffers = true,
    minimapIcons = false,
    mapPlaceSize = 100,
    mapExitSize = 100,
    mapAllNames = false,
    mapTitle = "eorzean",
    mapLog = true,
    mapLogSide = "right",
    mapDetails = "page",
    mapOpen = "you",
    mapHints = "short",
    mapBeyond = "fade",
    mapLand = "full",
    mapRooms = true,
    mapOffers = true,
    mapServices = true,
    mapDungeons = true,
    mapCaves = true,
    mapPartyClass = false,
    minimapPartyDots = false,
    mapRoute = true,
    mapRouteButtons = false,
    mapFly = true,
    mapMoveFade = 50,
    mapFightHide = false,
    mapScale = 100,
    mapX = 0,
    mapY = 0,
    mapIcons = true,
    mapAreas = "picked",
    mapShapes = "spawns",
    mapNames = true,
    mapLock = false,
    mapFlySpeed = 100,
    serverBar = true,
    serverScale = 100,
    serverClock = "local",
    serverClock24 = false,
    serverPing = false,
    restedSize = 100,
    restedAt = "BOTTOM",
    restedX = 250,
    restedY = 28,
    sleepScene = true,
    damageIncoming = true,
    damageSize = 100,
    damageCritSize = 130,
    damageCritMark = true,
    damageColorDealt = "xiv",
    damageColorTaken = "xiv",
    damageColorHealed = "xiv",
    damageSelfX = 40,
    damageSelfY = 476,
    castBar = "ffxiv",
    castBarAt = "BOTTOM",
    castBarX = 0,
    castBarY = 290,
    castBarScale = 100,
    castBarIcon = true,
    castBarName = true,
    castBarTimer = true,
    castBarInterrupt = true,
    castBarLabel = true,
    castBarColor = "xiv",
    castBarLength = 100,
    castBarAlpha = 0,
    jobGauge = true,
    jobGaugeStyle = "class",
    jobGaugeMode = "normal",
    jobGaugeAt = "CENTER",
    jobGaugeX = 500,
    jobGaugeY = 200,
    jobGaugeScale = 100,
    jobGaugeAlpha = 0,
    comboTarget = false,
    comboPlate = false,
    comboParam = "off",
    jobGaugePips = "style",
    comboTargetSize = 60,
    comboPlateSize = 50,
    comboParamSize = 60,
    comboPlateAlign = "center",
    comboTargetLook = "pips",
    comboPlateLook = "pips",
    comboParamLook = "pips",
    comboTargetGap = 3,
    comboPlateGap = 3,
    comboTargetWidth = 100,
    comboPlateWidth = 100,
    comboSound = "style",
    comboPointSound = "none",
    targetBar = "ffxiv",
    statusExpiring = true,
    targetPercent = true,
    targetMine = false,
    targetAt = "TOP",
    targetX = 35,
    targetY = -96,
    targetScale = 100,
    targetAlpha = 0,
    targetColors = "xiv",
    targetMark = true,
    targetCast = true,
    targetTot = true,
    targetDots = true,
    targetStatuses = "all",
    targetStatusSize = 100,
    targetLength = 100,
    targetThickness = 7,
    focusHead = true,
    focusCast = true,
    focusTot = true,
    focusTotSpot = "below",
    focusLength = 100,
    statusInfo = "ffxiv",
    statusSpot = "TOPRIGHT",
    statusAt = "TOPRIGHT",
    statusX = -280,
    statusY = -70,
    statusScale = 100,
    statusAlpha = 0,
    statusSplit = "single",
    statusRowSpot = "top",
    statusRowAt = "TOP",
    statusRowX = 0,
    statusRowY = -42,
    statusRowScale = 100,
    statusRowAlpha = 0,
    statusRowLength = 20,
    statusRowGap = 1,
    statusOtherSpot = "under",
    statusOtherAt = "TOPRIGHT",
    statusOtherX = -280,
    statusOtherY = -120,
    statusOtherScale = 100,
    statusOtherAlpha = 0,
    statusDebuffsSpot = "under",
    statusDebuffsAt = "TOPRIGHT",
    statusDebuffsX = -280,
    statusDebuffsY = -170,
    statusDebuffsScale = 100,
    statusDebuffsAlpha = 0,
    statusEdges = "plus",
    statusPerRow = 30,
    statusGap = 5,
    statusLine = 7,
    statusFill = "right",
    statusSort = "time",
    statusZoom = 0,
    statusTimer = true,
    statusTimerAt = "below",
    statusTimerSize = 100,
    statusCountSize = 100,
    statusCountAt = "corner",
    statusCountEdge = "shadow",
    textFont = "xiv",
    numberFont = "xiv",
    textScale = 100,
    uiSize = 100,
    textEdge = "xiv",
    colorSoftness = 15,
    colorBrightness = 95,
    money = "coins",
    statusGloss = 100,
    statusColorWeapon = "4cc7eb",
    statusColorConsumable = "66e673",
    statusColorWorld = "ffcc33",
    statusColorOther = "99999e",
    statusDigits = "proportional",
    nameplates = "ffxiv",
    plateScale = 100,
    plateY = 0,
    plateMarkSize = 60,
    plateHeals = true,
    plateShields = true,
    plateDots = true,
    platePartyInstance = "hide",
    plateOwnName = "off",
    plateSelfLift = 100,
    focusBar = true,
    focusAt = "TOP",
    focusX = 518,
    focusY = -178,
    focusScale = 100,
    focusAlpha = 0,
    obtained = "ffxiv",
    obtainedItems = true,
    obtainedMoney = true,
    obtainedXP = true,
    obtainedQuality = 1,
    obtainedSize = 100,
    obtainedX = 140,
    obtainedY = 40,

    eventLog = true,
    sellGreys = false,
    autoRepair = false,

    gamePreset = "legacy",
    gameMovement = "auto",
    gameMovementRole = false,
    gameMoveAngle = 0,
    gameMoveAngleCombat = 0,
    gameTurnWithCamera = 0,
    gameFaceMount = true,
    gameRunThreshold = 50,
    gameYawSpeed = 130,
    gamePitchSpeed = 100,
    gameInvertX = false,
    gameInvertY = false,
    gameMaxZoom = 200,
    gamePivotOff = true,
    gamePivotDelay = 25,
    gamePivotSpeed = 100,
    gameCameraAdjust = "moving",
    gameCameraY = false,
    gameFullAuto = true,
    gameAutoTarget = true,
    gameAutoPriority = 1,
    gameTargetType = 1,
    gameSoftEnemy = 1,
    gameSoftFriend = 0,
    gameSoftForce = 0,
    gameCombatLock = 2,
    gameKeepAttack = true,
    gameSelfCast = true,
    gameGroundCursor = 2,

    targetSmart = true,
    interactNew = "attack",

    buttonHints = "auto",
    guide = "ffxiv",
    guideBacking = "blue",
    guideAt = "TOPLEFT",
    guideX = 4,
    guideY = -10,
    guideScale = 100,
    guideAlpha = 0,

    nav = true,
    navDpad = "spec",
    navTargetSelect = false,
    navKeep = true,
    navPets = true,
    navRaid = true,
    filterSheathed = "all",
    filterDrawn = "enemies",
    weaponSheathe = true,
    weaponSheatheDelay = 5,
    weaponDraw = true,

    partyList = "ffxiv",
    partyAt = "TOPLEFT",
    partyX = 24,
    partyY = -300,
    partyScale = 100,
    partyAlpha = 0,
    partySpacing = 40,
    partyGrow = "down",
    partyHideSolo = true,
    partyPets = "mine",
    partyPetIcon = "portrait",
    partyPetPower = true,
    partyPetCasts = true,
    partyPetSkip = false,
    partyColors = "xiv",
    partyHealth = "value",
    partyPower = "all",
    partyCasts = true,
    partyJob = true,
    partyRange = 55,
    partyStatuses = "all",
    partyDispellable = false,
    partyStatusMax = 5,
    partyStatusSize = 100,
    paramBar = "ffxiv",
    paramAt = "BOTTOM",
    paramX = 0,
    paramY = 70,
    paramScale = 100,
    paramAlpha = 0,
    paramLength = 100,
    paramHpColor = "xiv",
    paramPowerColors = "xiv",
    paramHpText = "value",
    paramLabels = true,
    paramFilter = true,
    paramValues = true,
    paramFormMana = true,
    paramFormTP = "keep",
    paramShields = true,
    paramShieldGold = false,
    paramHeals = true,
    paramCost = true,
    paramRegen = true,
    paramGap = 0,
    paramFade = "never",
    paramFaded = 70,
    expBar = "ffxiv",
    expAt = "BOTTOM",
    expX = 0,
    expY = 48.5,
    expScale = 100,
    expAlpha = 0,
    expLength = 100,
    expRested = true,
    expText = true,
    expAtMax = "show",
    expQuests = false,
    expGains = false,
    expRepFlash = false,
}
xiv.SETTINGS_VERSION = 11
xiv.FORMER_DEFAULTS = {
    {
        ringDrop = 50,
        ringScale = 100,
        crossbar = false,
        xhbLR = false,
        xhbLRBar = "8L",
        xhbRLBar = "8R",
        soundCursor = "cursor074",
        xhbForms = true,
        xhbFadeIdle = 0,
        xhbFadeInactive = 0,
        xhbAutoSwitch = true,
        bannerPvP = true,
        damageGroups = "game",
        targetDots = false,
        statusEdges = "xiv",
        statusSort = "default",
        statusCountEdge = "xiv",
        statusDigits = "fixed",
        plateHeals = false,
        plateShields = false,
        plateDots = false,
        obtained = "game",
        gamePivotOff = false,
        gameCombatLock = 0,
        gamePreset = "off",
        navKeep = false,
        partyHideSolo = false,
        paramShields = false,
        paramHeals = false,
        paramCost = false,
        paramRegen = false,
        plateOtherBar = "never",
        plateHostileBar = "hurt",
        plateHostileGuild = false,
        plateNpcBar = "never",
        sound_chat = "enterChat",
        sound_whisper = "tell1",
        sound_invite = "notification",
        sound_ready = "notification",
    },
    {
        soundAccept = "decide",
    },
    {
        plateEnemyBar = "hurt",
    },
    {
        xhbButtonGap = 2,
        progressStack = "replace",
        progressY = 83,
    },
    {
        statusX = -270,
        statusY = -12,
        statusDebuffsX = -270,
        statusDebuffsY = -62,
        statusOtherX = -270,
        statusOtherY = -112,
    },
    {
        partyPets = "none",
    },
    {},
    {},
    {
        sound_mailbox = "moogle",
    },
    {},
    {},
}
xiv.YELL_PLACE_VERSION = 11
xiv.YELL_PLACE = { yellAt = "talkAt", yellX = "talkX", yellY = "talkY", yellScale = "talkScale" }
xiv.STATUS_PLACES_VERSION = 8
xiv.STATUS_OWN_PLACE = "own"
xiv.STATUS_UNDER_BUFFS = "under"
xiv.FORMER_STATUS_PLACES = {
    status = { x = -350, y = -70 },
    statusDebuffs = { x = -350, y = -120 },
    statusOther = { x = -350, y = -170 },
}
xiv.QUIET_AFTER_LOGIN = 3

xiv.handlers = {}
xiv.loaders = {}
xiv.quietUntil = math.huge

function xiv.db()
    if type(XIVForeverDB) ~= "table" then
        XIVForeverDB = {}
    end
    return XIVForeverDB
end

function xiv.charDB()
    if type(XIVForeverCharDB) ~= "table" then
        XIVForeverCharDB = {}
    end
    return XIVForeverCharDB
end

function xiv.setting(key)
    local value = xiv.db()[key]
    if value == nil then
        return xiv.DEFAULTS[key]
    end
    return value
end

function xiv.store(key, value)
    if value == xiv.DEFAULTS[key] then
        value = nil
    end
    xiv.db()[key] = value
end

local function keepStatusPlaces(db)
    for prefix, former in pairs(xiv.FORMER_STATUS_PLACES) do
        local atKey, xKey, yKey = prefix .. "At", prefix .. "X", prefix .. "Y"
        local size = (db[prefix .. "Scale"] or 100) / 100
        local x, y = db[xKey], db[yKey]
        local moved = (db[atKey] or xiv.DEFAULTS[atKey]) ~= xiv.DEFAULTS[atKey]
            or x and x ~= former.x * size or y and y ~= former.y * size
        if moved or db.statusFill == "left" then
            db[xKey], db[yKey] = x or former.x, y or former.y
            db[prefix .. "Spot"] = xiv.STATUS_OWN_PLACE
        else
            db[xKey], db[yKey] = nil, nil
        end
    end
end

function xiv.dropDefaults()
    local db = xiv.db()
    local from = db.settingsVersion or 0
    if from == xiv.SETTINGS_VERSION then
        return
    end
    if db.xhbSuggest == "hekili" then
        db.xhbCombo = true
    end
    db.xhbSuggest, db.hekiliHide = nil, nil
    if db.soundWindow_bags == "none" then
        db.sound_bags, db.sound_bagsClose = "none", "none"
    end
    db.soundWindow_bags = nil
    for version = from + 1, xiv.SETTINGS_VERSION do
        if version == xiv.STATUS_PLACES_VERSION then
            keepStatusPlaces(db)
        elseif version == xiv.YELL_PLACE_VERSION then
            for key, source in pairs(xiv.YELL_PLACE) do
                db[key] = db[source]
            end
        end
        for key, old in pairs(xiv.FORMER_DEFAULTS[version]) do
            if db[key] == old then
                db[key] = nil
            end
        end
    end
    for key, value in pairs(db) do
        if value == xiv.DEFAULTS[key] then
            db[key] = nil
        end
    end
    db.settingsVersion = xiv.SETTINGS_VERSION
end

function xiv.resetSettings()
    local db = xiv.db()
    for key in pairs(db) do
        if xiv.DEFAULTS[key] ~= nil then
            db[key] = nil
        end
    end
end

function xiv.say(text)
    print("|cff9fc6ffXIV Forever|r: " .. text)
end

function xiv.isSecret(value)
    if type(issecretvalue) ~= "function" then
        return false
    end
    local ok, secret = pcall(issecretvalue, value)
    return not ok or secret and true or false
end

xiv.TALENT_ROLE = {
    [257] = "TANK",
    [267] = "TANK",
    [56] = "HEALER",
    [374] = "HEALER",
    [573] = "HEALER",
    [594] = "HEALER",
    [613] = "HEALER",
}

function xiv.talentTrees()
    local configID = C_SpecializationInfo.GetCombatConfigIDForSpecGroup(C_SpecializationInfo.GetActiveSpecGroup())
    local config = configID and C_Traits.GetConfigInfo(configID)
    if not config then
        return {}, nil
    end
    return C_Traits.GetGroupDisplayInfoByTreeID(config.treeIDs[1]), configID
end

function xiv.talentLines()
    local groups = xiv.talentTrees()
    return groups
end

function xiv.talentPoints()
    local groups, configID = xiv.talentTrees()
    if not configID then
        return {}
    end

    local ids, lines, points = {}, {}, {}
    for i, group in ipairs(groups) do
        ids[i] = group.groupID
        lines[group.groupID] = group.skillLineID
    end
    for _, info in ipairs(C_Traits.GetGroupCurrencyInfo(configID, ids)) do
        local currency = info.currencyInfos[1]
        points[#points + 1] = { line = lines[info.traitNodeGroupID], spent = currency and currency.spent or 0 }
    end
    return points
end

function xiv.talentLine()
    local best, most = nil, 0
    for _, tree in ipairs(xiv.talentPoints()) do
        if tree.spent > most then
            best, most = tree.line, tree.spent
        end
    end
    return best
end

function xiv.role()
    return xiv.TALENT_ROLE[xiv.talentLine()] or "DAMAGER"
end

function xiv.ask(fn, ...)
    if type(fn) ~= "function" then
        return nil
    end
    local ok, value = pcall(fn, ...)
    if not ok or xiv.isSecret(value) then
        return nil
    end
    return value
end

function xiv.readCVar(name)
    if C_CVar and C_CVar.GetCVar then
        local ok, value = pcall(C_CVar.GetCVar, name)
        if ok then
            return value
        end
        return nil
    end
    local ok, value = pcall(GetCVar, name)
    if ok then
        return value
    end
    return nil
end

function xiv.writeCVar(name, value)
    if C_CVar and C_CVar.SetCVar then
        pcall(C_CVar.SetCVar, name, value)
        return
    end
    pcall(SetCVar, name, value)
end

function xiv.setTempCVar(name, value)
    if xiv.readCVar(name) ~= nil then
        C_CVar.SetTempCVar(name, value)
    end
end

function xiv.clearTempCVar(name)
    if xiv.readCVar(name) ~= nil then
        C_CVar.RemoveTempCVar(name)
    end
end

function xiv.daylight()
    local dui = rawget(_G, "DaylightUI")
    if type(dui) ~= "table" or type(dui.API) ~= "table" then
        return nil
    end
    return dui.API
end

xiv.daylightHolds = {}
xiv.daylightYielded = {}

local function holdKey(scope, path)
    return scope .. "\1" .. path
end

function xiv.daylightSetting(scope, path)
    local api = xiv.daylight()
    if not api then
        return nil
    end
    return xiv.ask(api.GetSetting, scope, path)
end

function xiv.daylightHeld(scope, path)
    return xiv.daylightHolds[holdKey(scope, path)] ~= nil
end

function xiv.forgetYield(scope, path)
    xiv.daylightYielded[holdKey(scope, path)] = nil
end

function xiv.holdDaylight(scope, path, value, want)
    local api = xiv.daylight()
    if not api or type(api.For) ~= "function" then
        return
    end
    local key = holdKey(scope, path)
    local held = xiv.daylightHolds[key]
    want = want and not xiv.daylightYielded[key]
    if want and not held then
        local handle = xiv.ask(api.For(xiv.NAME).Override, scope, path, value)
        if handle then
            xiv.daylightHolds[key] = { handle = handle, value = value }
        end
    elseif held and not want then
        xiv.daylightHolds[key] = nil
        pcall(api.Off, held.handle)
    end
end

xiv.standIns = {}

function xiv.standIn(what, want)
    local api = xiv.daylight()
    if not api or type(api.For) ~= "function" then
        return
    end
    local held = xiv.standIns[what]
    if want and not held then
        xiv.standIns[what] = xiv.ask(api.For(xiv.NAME).StandIn, what)
    elseif held and not want then
        xiv.standIns[what] = nil
        pcall(api.Off, held)
    end
end

xiv.homes = {}

function xiv.park(frame, parent)
    if not xiv.homes[frame] then
        xiv.homes[frame] = frame:GetParent()
    end
    frame:SetParent(parent)
end

function xiv.unpark(frame)
    local home = xiv.homes[frame]
    if not home then
        return
    end
    xiv.homes[frame] = nil
    frame:SetParent(home)
end

function xiv.watchDaylight()
    local api = xiv.daylight()
    if not api or type(api.On) ~= "function" then
        return
    end
    pcall(api.On, "SettingChanged", function(scope, path, value)
        if type(scope) ~= "string" or type(path) ~= "string" then
            return
        end
        local key = holdKey(scope, path)
        local held = xiv.daylightHolds[key]
        if held and value ~= held.value then
            xiv.daylightHolds[key] = nil
            xiv.daylightYielded[key] = true
        end
    end, xiv.NAME)
end

function xiv.quiet()
    return GetTime() < xiv.quietUntil
end

xiv.loans = {}

local function loanOf(tbl, key)
    for index, loan in ipairs(xiv.loans) do
        if loan.tbl == tbl and loan.key == key then
            return loan, index
        end
    end
    return nil, nil
end

function xiv.borrow(tbl, key, value)
    local loan = loanOf(tbl, key)
    if not loan then
        loan = { tbl = tbl, key = key, was = tbl[key] }
        xiv.loans[#xiv.loans + 1] = loan
    elseif tbl[key] ~= loan.now then
        loan.was = tbl[key]
    end
    loan.now = value
    tbl[key] = value
end

function xiv.giveBack(tbl, key)
    local loan, index = loanOf(tbl, key)
    if not loan then
        return
    end
    table.remove(xiv.loans, index)
    if tbl[key] == loan.now then
        tbl[key] = loan.was
    end
end

function xiv.giveAllBack()
    for _, loan in ipairs(xiv.loans) do
        if loan.tbl[loan.key] == loan.now then
            loan.tbl[loan.key] = loan.was
        end
    end
    xiv.loans = {}
end

local events = CreateFrame("Frame")

xiv.hiddenParent = CreateFrame("Frame", nil, UIParent)
xiv.hiddenParent:Hide()

function xiv.on(event, fn)
    local list = xiv.handlers[event]
    if not list then
        if not pcall(events.RegisterEvent, events, event) then
            return false
        end
        list = {}
        xiv.handlers[event] = list
    end
    list[#list + 1] = fn
    return true
end

function xiv.onLoad(fn)
    xiv.loaders[#xiv.loaders + 1] = fn
end

events:SetScript("OnEvent", function(_, event, ...)
    local list = xiv.handlers[event]
    if not list then
        return
    end
    for _, fn in ipairs(list) do
        securecallfunction(fn, event, ...)
    end
end)

xiv.on("ADDON_LOADED", function(_, name)
    if name ~= addonName then
        return
    end
    xiv.dropDefaults()
    for _, fn in ipairs(xiv.loaders) do
        securecallfunction(fn)
    end
end)

xiv.on("PLAYER_ENTERING_WORLD", function()
    xiv.quietUntil = GetTime() + xiv.QUIET_AFTER_LOGIN
end)

xiv.on("PLAYER_LOGIN", function()
    xiv.watchDaylight()
end)

xiv.on("PLAYER_LOGOUT", xiv.giveAllBack)
