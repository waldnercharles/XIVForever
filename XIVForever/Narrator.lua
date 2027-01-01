local _, xiv = ...

local tr = xiv.text

local narrator = {}
xiv.Narrator = narrator

narrator.ID = "XIVForever"
narrator.TITLE = tr("XIV Forever")
narrator.DESCRIPTION = tr("Shows each line in XIV Forever's text box at the bottom of the screen. Its pages turn with the voice, and places, books and bosses get boxes of their own.")
narrator.SOURCE_STYLES = { places = "dark", readables = "parchment", bosses = "shout" }
narrator.REMEMBERED = "aetheric"
narrator.CHAT_STYLES = {
    CHAT_MSG_MONSTER_YELL = "shout",
    CHAT_MSG_MONSTER_WHISPER = "aetheric",
    CHAT_MSG_RAID_BOSS_WHISPER = "aetheric",
}
narrator.HOLD = 2
narrator.PER_CHAR = 0.05
narrator.LONGEST = 10
narrator.WAIT_VOICE = 2.5
narrator.WAIT_HELLO = 10
narrator.WAIT_QUEUE = 1
narrator.DIALOGUE_SOURCES = { quests = true, gossip = true }
narrator.READS = {
    GOSSIP_SHOW = "greeting",
    QUEST_GREETING = "greeting",
    QUEST_DETAIL = "quest",
    QUEST_PROGRESS = "quest",
    QUEST_COMPLETE = "quest",
}
narrator.GREETINGS = { always = 1, once = 3, session = 5, never = 4 }
narrator.STOPS = {
    accept = { move = true, accept = true, close = true },
    close = { move = true, close = true },
    never = {},
}

narrator.speech = nil
narrator.own = nil
narrator.line = nil
narrator.serial = 0
narrator.queuedAt = 0
narrator.queued = 0
narrator.halted = false
narrator.driver = CreateFrame("Frame")
narrator.driver:Hide()

local talk = xiv.Talk

local function api()
    local spoken = rawget(_G, "Spoken")
    if spoken and spoken.GetCaption and spoken:IsCompatible(1) then
        return spoken
    end
    return nil
end

local function clipName(clip)
    return clip.source.key .. " " .. tostring(clip.key)
end

local function steppedAside()
    return C_AddOns.IsAddOnLoaded("DialogueUI")
end

local function paragraphs(speech)
    if speech.paragraphs then
        return speech.paragraphs
    end
    local S = api()
    local marks = S:WordMarks()
    local list = {}
    for i = 1, #speech.pages do
        local text = talk.pageText(speech, i)
        list[i] = { index = i, text = text, words = marks.MarkLinks(text, S:SplitCaption(text)) }
    end
    speech.paragraphs = list
    return list
end

local function holds(S, speech, clip)
    if not S.HoldAfter then
        return false
    end
    local sentences = S:GetSentences(clip)
    return sentences ~= nil and #sentences == speech.pages[#speech.pages].sentence
end

local function holdPage(S, speech, index)
    local page = speech.pages[index]
    S:HoldAfter(speech.voice, index < #speech.pages and page.sentence or nil)
end

local function align(S, speech, caption)
    if speech.voice == caption.clip then
        return speech.map
    end
    speech.voice = caption.clip
    speech.map = S:WordMarks().Align(caption.words, paragraphs(speech))
    speech.holds = speech.map ~= nil and speech.click ~= nil and holds(S, speech, caption.clip)
    if speech.holds then
        holdPage(S, speech, speech.page)
    end
    return speech.map
end

local function wordShare(speech, caption, lit, by)
    if lit ~= caption.activeWord then
        return 1
    end
    local spoken = caption.words[lit]
    local into = caption.progress * caption.totalWeight - spoken.start
    local share
    if by == "word" then
        share = into / caption.totalWeight * caption.clip.length / math.max(1e-6, speech.fade)
    else
        share = into / math.max(1e-6, spoken.finish - spoken.start)
    end
    return math.max(0, math.min(1, share))
end

local function voiceEdge(speech, caption, map, lit, para, by)
    if not lit then
        return 0, nil
    end
    local at = map[lit]
    if at.p ~= speech.page then
        return at.p > speech.page and talk.SHOW_ALL or 0, nil
    end
    if not para.tally then
        para.tally, para.count = talk.tally(para.text)
    end
    local word, after = para.words[at.w], para.words[at.w + 1]
    local from = word.first > 1 and para.tally[word.first - 1] or 0
    local to = after and para.tally[after.first - 1] or para.count
    local edge = from + wordShare(speech, caption, lit, by) * (to - from)
    if by == "word" then
        return edge, to
    end
    return edge, nil
end

local function mark(speech, caption, map, lit)
    local para = paragraphs(speech)[speech.page]
    local by = xiv.setting("talkVoiceType")
    if by ~= "off" and speech.paced and not speech.typed then
        talk.typeTo(voiceEdge(speech, caption, map, lit, para, by))
    else
        talk.typeTo(nil)
    end

    local at = lit and map[lit]
    if xiv.setting("talkHighlight") and at and at.p == speech.page then
        local word = para.words[at.w]
        talk.light(word.first, word.last)
    else
        talk.light(nil)
    end
end

local function voiceElsewhere(speech, caption, speaking)
    if not speaking then
        return false
    end
    if speech.clip then
        return caption.clip ~= speech.clip
    end
    return not narrator.DIALOGUE_SOURCES[caption.clip.source.key]
end

local function stillWaiting(speech, caption, speaking)
    local now = GetTime()
    local longest = xiv.setting("spokenGreetingFirst") and narrator.WAIT_HELLO or narrator.WAIT_VOICE
    if now > speech.heldAt + longest or voiceElsewhere(speech, caption, speaking) then
        return false
    end
    return speech.clip ~= nil or narrator.queuedAt >= speech.heldAt or now <= speech.heldAt + narrator.WAIT_QUEUE
end

local function voiceOf(speech)
    return speech.clip or speech.map and speech.voice
end

local function sync()
    local speech = narrator.speech
    if talk.speech ~= speech then
        narrator.detach()
        return
    end
    local S = api()
    local caption = S:GetCaption()
    local halted = S:IsPaused()
    if halted ~= narrator.halted then
        narrator.halted = halted
        xiv.Log.add("voice", halted and "paused" or "playing")
    end
    if speech.stilled and not halted then
        talk.still(speech, false)
        narrator.paused = nil
    end
    local speaking = caption ~= nil and caption.speaking and not halted
    local map = caption and align(S, speech, caption)
    talk.voice(voiceOf(speech) and (halted and "paused" or "playing") or nil)
    if speech.held then
        local voiced = map ~= nil and speaking
        if not voiced and not halted and stillWaiting(speech, caption, speaking) then
            return
        end
        speech.paced = voiced
        talk.release()
        xiv.Log.add("voice", string.format("box shows after %.1f s, %s", GetTime() - speech.heldAt,
            voiced and "with its voice" or halted and "voice paused" or "no voice"))
    end
    if not map then
        talk.setAuto(false)
        talk.typeTo(nil)
        talk.light(nil)
        return
    end

    local lit = S:WordMarks().Pick(map, caption.activeWord)
    if not speech.holds then
        talk.setAuto(speaking)
        local voicePage = lit and map[lit].p
        if speaking and voicePage and voicePage > speech.page and speech.typed then
            talk.show(voicePage)
            speech.paced = true
            return
        end
    end
    if speaking and (xiv.setting("talkHighlight") or xiv.setting("talkVoiceType") ~= "off") then
        mark(speech, caption, map, lit)
        return
    end
    talk.typeTo(nil)
    talk.light(nil)
end

narrator.driver:SetScript("OnUpdate", sync)

local function questReader()
    local ace = rawget(_G, "LibStub")
    local addon = ace and ace("AceAddon-3.0", true)
    return addon and addon:GetAddon("SpokenQuests", true)
end

local function expects(speech)
    local reader = speech.event and questReader()
    if not reader or not reader.ExpectedLine then
        return false
    end
    local ok, text = pcall(reader.ExpectedLine, reader, speech.event, true)
    return ok and text ~= nil
end

local function readNow(event)
    local reader = questReader()
    local kind = narrator.READS[event]
    if kind == "greeting" and reader.DispatchDirectEvent then
        return pcall(reader.DispatchDirectEvent, reader, event, narrator.TITLE)
    end
    if kind == "quest" and reader.InvokeQuestHandler then
        return pcall(reader.InvokeQuestHandler, reader, event, narrator.TITLE, false)
    end
    return false
end

local function drop(clip)
    local S = api()
    if clip.story then
        S:StopStory(clip.story.kind, clip.story.id)
    else
        clip.source:Remove(clip)
    end
    if narrator.paused ~= clip then
        return
    end
    narrator.paused = nil
    if S:IsPaused() then
        S:Resume()
    end
end

local function letGo()
    if narrator.paused then
        xiv.Log.add("voice", "let go of paused " .. clipName(narrator.paused))
        drop(narrator.paused)
    end
end

function narrator.attach(speech)
    letGo()
    narrator.speech = speech
    xiv.DutyNav.box(speech == narrator.own)
    local S = api()
    narrator.driver:SetShown(S ~= nil)
    if not S then
        return
    end
    local waits = speech.clip ~= nil or expects(speech)
    local before = narrator.queued
    if waits and speech.event and not xiv.setting("spokenGreetingFirst") and readNow(speech.event) then
        waits = narrator.queued > before
        xiv.Log.add("voice", "asked Spoken to read " .. speech.event .. (waits and "" or ", nothing queued"))
    end
    if waits then
        speech.heldAt = GetTime()
        talk.hold()
        xiv.Log.add("voice", "box waits for the voice of " .. (speech.event or clipName(speech.clip)))
    end
end

function narrator.detach()
    letGo()
    narrator.speech = nil
    narrator.driver:Hide()
    xiv.DutyNav.box(false)
end

function narrator.hush(why)
    local S = api()
    if not S or not narrator.STOPS[xiv.setting("spokenStop")][why] then
        return
    end
    xiv.Log.add("voice", "stopped on " .. why)
    for key in pairs(narrator.DIALOGUE_SOURCES) do
        local source = S:GetSource(key)
        if source then
            source:StopAll()
        end
    end
end

function narrator.resume()
    local S = api()
    if not S or not S:IsPaused() or narrator.paused then
        return false
    end
    local head = S:GetCurrent()
    if not head or not narrator.DIALOGUE_SOURCES[head.source.key] then
        return false
    end
    xiv.Log.add("voice", "resumed " .. clipName(head))
    S:Resume()
    return true
end

function narrator.pauseVoice()
    local speech = narrator.speech
    local clip = speech and voiceOf(speech)
    if not clip then
        xiv.Sounds.blocked()
        return
    end
    local S = api()
    if S:IsPaused() then
        xiv.Log.add("voice", "player resumed")
        S:Resume()
        talk.still(speech, false)
        narrator.paused = nil
        return
    end
    if S:GetCurrent() ~= clip then
        xiv.Sounds.blocked()
        return
    end
    xiv.Log.add("voice", "player paused " .. clipName(clip))
    S:TogglePause()
    talk.still(speech, true)
    narrator.paused = clip
end

function narrator.replayVoice()
    local speech = narrator.speech
    local clip = speech and voiceOf(speech)
    if not clip then
        xiv.Sounds.blocked()
        return
    end
    local S = api()
    local stopped = S:GetCurrent() == clip and not S:IsPaused()
    if stopped then
        S:TogglePause()
    end
    local head = S:GetCurrent()
    if head == clip then
        S:TogglePause()
    elseif head == nil and S:CanPrevious() then
        S:Previous()
    else
        if stopped then
            S:Resume()
        end
        xiv.Sounds.blocked()
        return
    end
    xiv.Log.add("voice", "player replayed " .. clipName(clip))
    talk.still(speech, false)
    narrator.paused = nil
    if talk.speech == speech and not speech.held then
        talk.show(1)
        speech.paced = true
    end
end

function narrator.page(speech, index)
    speech.paced = false
    if not speech.holds or speech.voice == nil then
        return
    end
    local S = api()
    local caption = S:GetCaption()
    if caption and caption.clip == speech.voice and index > 1 then
        local lit = S:WordMarks().Pick(speech.map, caption.activeWord)
        if S:IsPaused() then
            S:Resume()
        elseif not lit or speech.map[lit].p < index then
            S:PlayFromSentence(speech.voice, speech.pages[index - 1].sentence + 1)
        end
    end
    holdPage(S, speech, index)
end

local function closeOwn()
    local own = narrator.own
    narrator.own = nil
    if own and talk.speech == own then
        talk.close()
    end
    if own and narrator.speech == own then
        narrator.detach()
    end
end

function narrator.stopVoice()
    local clip = narrator.own.clip
    xiv.Log.add("voice", "player stopped " .. clipName(clip))
    drop(clip)
    if narrator.own and narrator.own.clip == clip then
        closeOwn()
    end
end

local function boxStyle(style)
    if xiv.setting("dialogueStyles") then
        return style
    end
    return "normal"
end

local function update(clip)
    if narrator.own and narrator.own.clip ~= clip then
        closeOwn()
    end
    if not clip or narrator.own or xiv.Dialogue.isOpen() or not xiv.setting("dialogue") then
        return
    end
    local style = clip.story and narrator.REMEMBERED or narrator.SOURCE_STYLES[clip.source.key]
    local text = clip.present and clip.present.transcript
    if not style or not text then
        return
    end
    local speech = { name = clip.present.header, style = boxStyle(style), text = text, clip = clip, apart = true }
    speech.pageFn = function(index)
        narrator.page(speech, index)
    end
    if talk.paginateSpeech(speech) == 0 then
        return
    end
    narrator.own = speech
    talk.open(speech)
    if clip.story and InCombatLockdown() and xiv.setting("listenFight") == "hide" then
        talk.veil(true, false)
    end
    narrator.attach(speech)
end

function narrator.lineTime(text)
    return math.min(narrator.LONGEST, narrator.HOLD + #text * narrator.PER_CHAR)
end

local function lineDone(serial)
    if narrator.serial ~= serial then
        return
    end
    local line = narrator.line
    if talk.speech ~= line then
        narrator.line = nil
        return
    end
    if line.page < #line.pages then
        talk.show(line.page + 1)
        C_Timer.After(narrator.lineTime(talk.pageText(line, line.page)), function()
            lineDone(serial)
        end)
        return
    end
    narrator.line = nil
    talk.close()
end

function narrator.say(style, name, text)
    if xiv.Dialogue.isOpen() or narrator.own then
        return
    end
    local speech = { name = name, style = boxStyle(style), text = text, apart = true }
    if talk.paginateSpeech(speech) == 0 then
        return
    end
    narrator.serial = narrator.serial + 1
    local serial = narrator.serial
    narrator.line = speech
    talk.open(speech)
    C_Timer.After(narrator.lineTime(talk.pageText(speech, 1)), function()
        lineDone(serial)
    end)
end

local function heard(event, text, name)
    if not xiv.setting("dialogue") or not xiv.setting("dialogueLines") or steppedAside() or xiv.isSecret(text)
        or xiv.isSecret(name) then
        return
    end
    local said = string.gsub(text, "%%s", function()
        return name or ""
    end)
    narrator.say(narrator.CHAT_STYLES[event], name, said)
end

for event in pairs(narrator.CHAT_STYLES) do
    xiv.on(event, heard)
end

local function queued(clip)
    if narrator.DIALOGUE_SOURCES[clip.source.key] then
        xiv.Log.add("voice", "queued " .. clipName(clip))
        narrator.queuedAt = GetTime()
        narrator.queued = narrator.queued + 1
    end
end

local function started(clip)
    if narrator.DIALOGUE_SOURCES[clip.source.key] then
        xiv.Log.add("voice", "started " .. clipName(clip))
    end
end

local function stopped(clip, finished)
    if narrator.DIALOGUE_SOURCES[clip.source.key] then
        xiv.Log.add("voice", (finished and "finished " or "taken off ") .. clipName(clip))
    end
end

function narrator.lendSpoken()
    local reader = questReader()
    if not reader or not reader.db then
        return
    end
    local audio = reader.db.profile.Audio
    reader.db.RegisterCallback(narrator, "OnDatabaseShutdown", xiv.giveAllBack)
    if not xiv.setting("dialogue") or steppedAside() then
        xiv.giveBack(audio, "GossipFrequency")
        xiv.giveBack(audio, "GreetingFirst")
        xiv.giveBack(audio, "StopAudioOnDisengage")
        return
    end
    xiv.borrow(audio, "GossipFrequency", narrator.GREETINGS[xiv.setting("spokenGreetings")])
    xiv.borrow(audio, "GreetingFirst", xiv.setting("spokenGreetingFirst"))
    xiv.borrow(audio, "StopAudioOnDisengage", false)
end

function narrator.questVoice(id)
    local S = api()
    if not S or not S.HasStory then
        return nil
    end
    if S:IsPlayingStory("quest", id) then
        return "playing"
    end
    if S:HasStory("quest", id) then
        return "ready"
    end
    return nil
end

function narrator.listen(id)
    api():PlayStory("quest", id)
end

function narrator.stopListening(id)
    api():StopStory("quest", id)
end

local function ownStory()
    local own = narrator.own
    if own and own.clip.story and talk.speech == own then
        return own
    end
    return nil
end

local function fightStarted()
    local own = ownStory()
    local how = xiv.setting("listenFight")
    if not own or how == "keep" then
        return
    end
    talk.veil(true, true)
    if how == "stop" then
        C_Timer.After(talk.VEIL, function()
            if narrator.own == own then
                api():StopStory(own.clip.story.kind, own.clip.story.id)
            end
        end)
    end
end

local function fightEnded()
    if ownStory() and talk.veiled() then
        talk.veil(false, true)
    end
end

xiv.on("PLAYER_REGEN_DISABLED", fightStarted)
xiv.on("PLAYER_REGEN_ENABLED", fightEnded)

local function register()
    local S = api()
    if not S or not S.RegisterNarrator or steppedAside() then
        return
    end
    S:RegisterNarrator(narrator.ID, { addon = xiv.NAME, title = narrator.TITLE, description = narrator.DESCRIPTION,
        Update = update })
    S:RegisterCallback("CLIP_QUEUED", queued)
    S:RegisterCallback("CLIP_STARTED", started)
    S:RegisterCallback("CLIP_STOPPED", stopped)
end

register()

xiv.on("PLAYER_LOGIN", function()
    local S = api()
    if S and xiv.setting("dialogue") and not steppedAside() then
        S:SuggestNarrator(narrator.ID)
    end
    narrator.lendSpoken()
end)
