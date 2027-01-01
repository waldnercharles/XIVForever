local _, xiv = ...

local tr = xiv.text

local talk = {}
xiv.Talk = talk

talk.ART = xiv.MEDIA .. "Textures\\Talk"
talk.ATLAS = 2048
talk.TEXEL = 0.6307
talk.FONT = xiv.wordFont("AxisRegular.ttf")
talk.SIZE = 14
talk.NAME_SIZE = 18
talk.ASCENT = 0.88
talk.PITCH = 20
talk.LINES = 4
talk.TEXT_X = 55
talk.BASELINE = 40.5
talk.TEXT_W = 553
talk.NAME_BASELINE = 11.2
talk.OPEN = 0.1
talk.OPEN_SCALE = 0.94
talk.VEIL = 0.3
talk.PREVIEW = 3
talk.SAMPLE = { name = tr("Innkeeper"), style = "normal",
    text = tr("Welcome, traveler! Rest your feet by the fire. Tell me, what brings you to our little town?") }
talk.SPEEDS = { instant = 100000, xiv = 700, fast = 90, normal = 45, slow = 25 }
talk.FADES = { none = 0, xiv = 30 / 700, soft = 0.3 }
talk.WAITS = { fast = 0.03, normal = 0.05, slow = 0.08 }
talk.WAIT_BASE = 1
talk.VOICE_CPS = 15
talk.SHOW_ALL = 4096
talk.MARK_PAD = 0.5
talk.EM = 0.47
talk.INK = { 0.16, 0.15, 0.13 }
talk.PALE = { 0.94, 0.93, 0.9 }
talk.MARK = { 0.612, 0.102, 0.102 }
talk.MARK_PALE = { 1, 0.82, 0 }
talk.NAME = { 0.93, 0.93, 0.93 }
talk.SMUDGE = { rect = { 1096, 1666, 0, 72 }, x = 33, cy = 4.4, w = 299, h = 30.7, pad = 25.6 }
talk.GEM = { rect = { 1096, 1128, 80, 128 }, x = 617.7, y = 100.1, bob = 2.2, period = 0.85 }
talk.AUTO = { rect = { 1136, 1176, 80, 124 } }
talk.SPEAKER = { 1096, 1148, 270, 323 }
talk.MUTED = { 1152, 1204, 270, 323 }
talk.REPLAY = { 1208, 1260, 270, 323 }
talk.SPEAKER_X = 587.8
talk.REPLAY_X = 622.5
talk.BUTTON_Y = 11.7
talk.BUTTON_GLOW = 0.3
talk.HAND = 24
talk.HAND_GAP = 3
talk.STYLES = {
    normal = { rect = { 0, 1056, 0, 231 }, x = 0, y = 0 },
    aetheric = { rect = { 0, 1088, 233, 464 }, x = -15.5, y = -0.5 },
    omicron = { rect = { 0, 1004, 466, 686 }, x = 25.5, y = -6, pale = true },
    shout = { rect = { 0, 1080, 688, 968 }, x = -10, y = -36.5 },
    parchment = { rect = { 0, 1048, 970, 1227 }, x = -0.5, y = -12 },
    unknown = { rect = { 0, 1034, 1229, 1500 }, x = 13.5, y = -19 },
    ghostly = { rect = { 0, 1077, 1502, 1771 }, x = -12.5, y = -16.5 },
    dark = { rect = { 0, 1070, 1773, 1997 }, x = -7, y = -7.5, pale = true, nameless = true },
}
talk.W = 1056 * talk.TEXEL
talk.H = 231 * talk.TEXEL

talk.frame = nil
talk.spots = {}
talk.speech = nil
talk.previewUntil = 0

function talk.clean(text)
    text = string.gsub(text, "\r", "")
    text = string.gsub(text, "[ \t]+\n", "\n")
    text = string.gsub(text, "\n[ \t]+", "\n")
    text = string.gsub(text, "\n\n+", "\n\n")
    text = string.gsub(text, "^%s+", "")
    text = string.gsub(text, "%s+$", "")
    return text
end

local function paragraphs(text)
    local out = {}
    local at = 1
    while at <= #text do
        local s, e = string.find(text, "\n\n", at, true)
        if not s then
            out[#out + 1] = { at, #text }
            break
        end
        out[#out + 1] = { at, s - 1 }
        at = e + 1
    end
    return out
end

local function sentences(text, first, last, out)
    local para = string.sub(text, first, last)
    local at = 1
    while true do
        local _, _, stop, nextAt = string.find(para, "[%.!%?]+[\"'%)%]]*()%s+()", at)
        if not stop then
            break
        end
        out[#out + 1] = { first + at - 1, first + stop - 2 }
        at = nextAt
    end
    out[#out + 1] = { first + at - 1, last }
end

local function words(text, first, last, out, sentence)
    local at = first
    while at <= last do
        local s, e = string.find(text, "%S+", at)
        if not s or s > last then
            break
        end
        out[#out + 1] = { first = s, last = math.min(e, last) }
        at = e + 1
    end
    out[#out].sentence = sentence
end

function talk.paginate(text, fits)
    local pages = {}
    local sentence = 0
    for _, para in ipairs(paragraphs(text)) do
        local list = {}
        sentences(text, para[1], para[2], list)
        local pieces = {}
        for _, unit in ipairs(list) do
            sentence = sentence + 1
            if fits(string.sub(text, unit[1], unit[2])) then
                pieces[#pieces + 1] = { first = unit[1], last = unit[2], sentence = sentence }
            else
                words(text, unit[1], unit[2], pieces, sentence)
            end
        end

        local start = 1
        while start <= #pieces do
            local stop = start
            while stop < #pieces and fits(string.sub(text, pieces[start].first, pieces[stop + 1].last)) do
                stop = stop + 1
            end
            pages[#pages + 1] = { first = pieces[start].first, last = pieces[stop].last, sentence = pieces[stop].sentence }
            start = stop + 1
        end
    end
    return pages
end

local function estimate(text)
    local perLine = math.floor(talk.TEXT_W / (talk.SIZE * talk.EM))
    local lines = 0
    for line in string.gmatch(text .. "\n", "(.-)\n") do
        lines = lines + math.max(1, math.ceil(#line / perLine))
    end
    return lines
end

local function fits(chunk)
    local ruler = talk.frame.ruler
    ruler:SetText(chunk)
    local lines = ruler:GetNumLines()
    if lines == 0 then
        lines = estimate(chunk)
    end
    return lines <= talk.LINES
end

local function atlas(texture, rect)
    local size = talk.ATLAS
    texture:SetTexCoord(rect[1] / size, rect[2] / size, rect[3] / size, rect[4] / size)
    texture:SetSize((rect[2] - rect[1]) * talk.TEXEL, (rect[4] - rect[3]) * talk.TEXEL)
end

local function art(frame, layer, rect, sublevel)
    local texture = frame:CreateTexture(nil, layer, nil, sublevel or 0)
    texture:SetTexture(talk.ART)
    texture:SetSnapToPixelGrid(false)
    texture:SetTexelSnappingBias(0)
    atlas(texture, rect)
    return texture
end

local function body(parent, layer)
    local label = parent:CreateFontString(nil, layer)
    label:SetFont(talk.FONT, talk.SIZE, "")
    label:SetJustifyH("LEFT")
    label:SetJustifyV("TOP")
    label:SetWordWrap(true)
    label:SetNonSpaceWrap(true)
    label:SetSpacing(talk.PITCH - talk.SIZE)
    label:SetWidth(talk.TEXT_W)
    return label
end

local function textTop()
    return talk.BASELINE - talk.ASCENT * talk.SIZE
end

local function page(frame, parent)
    local label = body(parent, "ARTWORK")
    label:SetPoint("TOPLEFT", frame, "TOPLEFT", talk.TEXT_X, -textTop())
    return label
end

local function openAnimation(frame)
    local group = frame:CreateAnimationGroup()
    local fade = group:CreateAnimation("Alpha")
    fade:SetFromAlpha(0)
    fade:SetToAlpha(1)
    fade:SetDuration(talk.OPEN)
    local grow = group:CreateAnimation("Scale")
    grow:SetScaleFrom(talk.OPEN_SCALE, talk.OPEN_SCALE)
    grow:SetScaleTo(1, 1)
    grow:SetOrigin("CENTER", 0, 0)
    grow:SetDuration(talk.OPEN)
    return group
end

local function placeGem(frame, now)
    local G = talk.GEM
    local drop = G.bob * 0.5 * (1 - math.cos(2 * math.pi * (now % G.period) / G.period))
    frame.gem:ClearAllPoints()
    frame.gem:SetPoint("CENTER", frame, "TOPLEFT", G.x, -(G.y + drop))
end

local function marker(frame)
    local speech = talk.speech
    local typed = speech.typed
    local last = speech.page == #speech.pages
    frame.gem:SetShown(typed and not speech.auto)
    frame.auto:SetShown(typed and speech.auto and not last)
end

local function write(label, text)
    label:SetText(text)
    label:GetNumLines()
end

local function idle(speech, wait)
    speech.idleAt = GetTime()
    speech.wait = wait
end

local function paint(frame, alpha, start, length)
    frame.text:SetAlpha(alpha)
    frame.text:SetAlphaGradient(start, length)
    frame.lit.text:SetAlpha(alpha)
    frame.lit.text:SetAlphaGradient(start, length)
end

local function typed(frame, speech)
    speech.typed = true
    paint(frame, 1, talk.SHOW_ALL, 1)
    local per = talk.WAITS[xiv.setting("talkAuto")]
    idle(speech, per and talk.WAIT_BASE + per * #talk.pageText(speech, speech.page))
    marker(frame)
end

local function reveal(frame, reach, fade, count)
    if reach >= count + fade or fade > talk.SHOW_ALL and reach >= fade then
        return false
    end
    if fade > talk.SHOW_ALL then
        paint(frame, reach / fade, talk.SHOW_ALL, 1)
    elseif reach < fade then
        paint(frame, reach / fade, 0, math.max(1, reach))
    else
        paint(frame, 1, reach - fade, fade)
    end
    return true
end

local function typing(frame, speech, now)
    local reach, fade
    if speech.edge then
        local start = speech.edge
        fade = math.max(1, talk.VOICE_CPS * speech.fade)
        if speech.cap then
            start = math.min(start, speech.cap - 1)
            fade = math.max(1, math.min(fade, speech.cap - start))
        end
        reach = start + fade
    else
        fade = math.max(1, speech.rate * speech.fade)
        reach = speech.reach + (now - speech.lastAt) * speech.rate
    end
    speech.reach, speech.lastAt = reach, now
    if speech.fade == 0 then
        reach = math.floor(reach)
    end
    if not reveal(frame, reach, fade, speech.count) then
        typed(frame, speech)
    end
end

local function proceed(speech, now)
    if speech.wait and not speech.auto and now >= speech.idleAt + speech.wait then
        speech.wait = nil
        speech.proceed()
    end
end

local function fadeVeil(frame, now)
    local t = math.min(1, (now - frame.veilAt) / talk.VEIL)
    frame:SetAlpha(frame.veilFrom + (frame.veilTo - frame.veilFrom) * t)
    if t == 1 then
        frame.veilAt = nil
    end
end

local function pointHand(frame, now)
    local width = xiv.Window.handWidth(talk.HAND)
    local gap = talk.HAND_GAP + xiv.MenuView.POKE.reach * width * (1 - xiv.MenuView.poke(now))
    local half = frame.speaker:GetWidth() / 2
    frame.hand:ClearAllPoints()
    frame.hand:SetPoint("RIGHT", frame, "TOPLEFT", talk.SPEAKER_X - half - gap, -talk.BUTTON_Y)
end

local function onUpdate(frame)
    local speech = talk.speech
    local now = GetTime()
    if frame.veilAt then
        fadeVeil(frame, now)
    end
    if not speech.typed and not speech.held then
        typing(frame, speech, now)
    elseif speech.typed and speech.proceed and not speech.stilled then
        proceed(speech, now)
    end
    placeGem(frame, now)
    if frame.hand:IsShown() then
        pointHand(frame, now)
    end
end

local function roundButton(frame, rect, x, click)
    local button = CreateFrame("Button", nil, frame)
    button:SetFrameLevel(frame:GetFrameLevel() + 3)
    button:SetSize((rect[2] - rect[1]) * talk.TEXEL, (rect[4] - rect[3]) * talk.TEXEL)
    button:SetPoint("CENTER", frame, "TOPLEFT", x, -talk.BUTTON_Y)
    button.art = art(button, "ARTWORK", rect)
    button.art:SetAllPoints()
    button.glow = art(button, "HIGHLIGHT", rect)
    button.glow:SetAllPoints()
    button.glow:SetBlendMode("ADD")
    button.glow:SetAlpha(talk.BUTTON_GLOW)
    button:RegisterForClicks("LeftButtonUp")
    button:SetScript("OnClick", click)
    button:Hide()
    return button
end

local function build()
    local frame = CreateFrame("Button", "XIVForeverTalk", UIParent)
    frame:SetFrameStrata("DIALOG")
    frame:SetSize(talk.W, talk.H)
    frame:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    frame:SetScript("OnClick", function(_, mouse)
        local speech = talk.speech
        if speech and speech.click then
            speech.click(mouse)
        end
    end)
    frame:SetScript("OnUpdate", onUpdate)

    local box = CreateFrame("Frame", nil, frame)
    box:SetAllPoints()
    frame.bubble = box:CreateTexture(nil, "BACKGROUND")
    frame.bubble:SetTexture(talk.ART)
    frame.bubble:SetSnapToPixelGrid(false)
    frame.bubble:SetTexelSnappingBias(0)

    frame.smudge = art(box, "BORDER", talk.SMUDGE.rect)
    frame.name = box:CreateFontString(nil, "OVERLAY")
    frame.name:SetFont(talk.FONT, talk.NAME_SIZE, "")
    frame.name:SetTextColor(talk.NAME[1], talk.NAME[2], talk.NAME[3])
    frame.name:SetShadowColor(0, 0, 0, 0.9)
    frame.name:SetShadowOffset(1, -1)
    frame.name:SetWordWrap(false)
    frame.name:SetPoint("TOPLEFT", frame, "TOPLEFT", talk.TEXT_X, -(talk.NAME_BASELINE - talk.ASCENT * talk.NAME_SIZE))

    local words = CreateFrame("Frame", nil, frame)
    words:SetAllPoints()
    words:SetFrameLevel(box:GetFrameLevel() + 1)
    frame.text = page(frame, words)
    frame.lit = CreateFrame("Frame", nil, words)
    frame.lit:SetClipsChildren(true)
    local copy = CreateFrame("Frame", nil, frame.lit)
    copy:SetAllPoints(frame)
    frame.lit.text = page(frame, copy)
    frame.lit:Hide()

    frame.gem = art(box, "OVERLAY", talk.GEM.rect)
    frame.auto = art(box, "OVERLAY", talk.AUTO.rect)
    frame.auto:SetPoint("CENTER", frame, "TOPLEFT", talk.GEM.x, -talk.GEM.y)

    frame.speaker = roundButton(frame, talk.SPEAKER, talk.SPEAKER_X, function()
        xiv.Narrator.pauseVoice()
    end)
    frame.again = roundButton(frame, talk.REPLAY, talk.REPLAY_X, function()
        xiv.Narrator.replayVoice()
    end)
    frame.hand = xiv.Window.hand(frame.speaker, talk.HAND)
    frame.hand:Hide()

    local shelf = CreateFrame("Frame", nil, UIParent)
    shelf:SetSize(1, 1)
    shelf:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -talk.TEXT_W * 2, 0)
    frame.ruler = body(shelf, "BACKGROUND")
    frame.ruler:SetPoint("TOPLEFT")
    frame.ruler:SetTextColor(0, 0, 0, 0)
    frame.shelf = shelf

    frame.open = openAnimation(box)
    frame.veilTo = 1
    frame:Hide()
    talk.frame = frame
    xiv.loadFont(talk.FONT)
    for _, prefix in ipairs({ "talk", "yell" }) do
        local spot = CreateFrame("Frame", nil, UIParent)
        spot:SetFrameStrata("DIALOG")
        spot:SetFrameLevel(frame:GetFrameLevel())
        spot:SetSize(talk.W, talk.H)
        talk.spots[prefix] = spot
        xiv.Layout.add(prefix, spot)
    end
    return frame
end

function talk.layout(speech)
    local frame = talk.frame or build()
    for prefix, spot in pairs(talk.spots) do
        xiv.Layout.place(spot, prefix)
    end
    local k = xiv.Layout.place(frame, speech and speech.apart and "yell" or "talk")
    frame.shelf:SetScale(k)
end

local function dress(frame, speech)
    local style = talk.STYLES[speech.style]
    assert(style, speech.style)
    frame.bubble:ClearAllPoints()
    frame.bubble:SetPoint("TOPLEFT", frame, "TOPLEFT", style.x * talk.TEXEL, -style.y * talk.TEXEL)
    atlas(frame.bubble, style.rect)

    local ink = style.pale and talk.PALE or talk.INK
    frame.text:SetTextColor(ink[1], ink[2], ink[3])
    local mark = style.pale and talk.MARK_PALE or talk.MARK
    frame.lit.text:SetTextColor(mark[1], mark[2], mark[3])

    local named = not style.nameless and (xiv.isSecret(speech.name) or speech.name ~= nil and speech.name ~= "")
    frame.name:SetShown(named)
    frame.smudge:SetShown(named)
    if named then
        frame.name:SetText(speech.name)
        local width = xiv.ask(frame.name.GetStringWidth, frame.name) or 0

        local S = talk.SMUDGE
        frame.smudge:SetSize(math.max(S.w, width + talk.TEXT_X - S.x + S.pad), S.h)
        frame.smudge:ClearAllPoints()
        frame.smudge:SetPoint("LEFT", frame, "TOPLEFT", S.x, -S.cy)
    end
end

function talk.pageText(speech, index)
    local page = speech.pages[index]
    return string.sub(speech.text, page.first, page.last)
end

function talk.letters(text)
    local plain = string.gsub(string.gsub(text, "|c........", ""), "|r", "")
    local _, count = string.gsub(plain, "[^\128-\191]", "")
    return count
end

function talk.tally(text)
    local tally = {}
    local count, at = 0, 1
    while at <= #text do
        local byte, after = string.byte(text, at, at + 1)
        local skip = 1
        if byte == 124 and after == 99 then
            skip = 10
        elseif byte == 124 and after == 114 then
            skip = 2
        elseif byte < 128 or byte > 191 then
            count = count + 1
        end
        for b = at, at + skip - 1 do
            tally[b] = count
        end
        at = at + skip
    end
    return tally, count
end

function talk.show(index)
    local frame = talk.frame
    local speech = talk.speech
    speech.page = index
    speech.typed = false
    speech.edge = nil
    speech.cap = nil
    speech.wait = nil
    speech.reach = 0
    speech.lastAt = GetTime()
    speech.rate = talk.SPEEDS[xiv.setting("talkSpeed")]
    speech.fade = talk.FADES[xiv.setting("talkFade")]
    local text = talk.pageText(speech, index)
    speech.count = talk.letters(text)
    write(frame.text, text)
    write(frame.lit.text, text)
    frame.lines = nil
    frame.litAt = nil
    frame.lit:Hide()
    paint(frame, 0, 0, 1)
    if speech.pageFn then
        speech.pageFn(index)
    end
    marker(frame)
end

local function measureLines(ruler, text)
    write(ruler, "A")
    local high = ruler:GetStringHeight()
    write(ruler, "A\nA")
    local pitch = ruler:GetStringHeight() - high
    if high <= 0 or pitch <= 0 then
        return false
    end

    local starts = { 1 }
    for first, after in string.gmatch(text, "()%S+()") do
        write(ruler, string.sub(text, 1, after - 1))
        local count = ruler:GetNumLines()
        if count == #starts + 1 then
            starts[count] = first
        elseif count ~= #starts then
            return false
        end
    end
    return { starts = starts, high = high, pitch = pitch }
end

function talk.light(first, last)
    local frame = talk.frame
    local lit = frame.lit
    if first == frame.litAt then
        return
    end
    frame.litAt = first
    if not first then
        lit:Hide()
        return
    end
    local text = talk.pageText(talk.speech, talk.speech.page)
    if frame.lines == nil then
        frame.lines = measureLines(frame.ruler, text)
    end
    local lines = frame.lines
    if not lines then
        lit:Hide()
        return
    end

    local line = #lines.starts
    while lines.starts[line] > first do
        line = line - 1
    end
    local start = lines.starts[line]
    write(frame.ruler, string.sub(text, start, first - 1))
    local left = frame.ruler:GetStringWidth()
    write(frame.ruler, string.sub(text, start, last))
    local right = frame.ruler:GetStringWidth()

    local top = textTop() + (line - 1) * lines.pitch - (lines.pitch - lines.high) / 2
    lit:ClearAllPoints()
    lit:SetPoint("TOPLEFT", frame, "TOPLEFT", talk.TEXT_X + left - talk.MARK_PAD, -top)
    lit:SetSize(right - left + 2 * talk.MARK_PAD, lines.pitch)
    lit:Show()
end

function talk.hold()
    local speech = talk.speech
    speech.held = true
    talk.frame.text:SetAlpha(0)
    marker(talk.frame)
end

function talk.release()
    local speech = talk.speech
    if not speech.held then
        return
    end
    speech.held = false
    speech.lastAt = GetTime()
end

function talk.typeTo(edge, cap)
    local speech = talk.speech
    if edge == nil and speech.edge ~= nil then
        speech.reach = speech.edge + math.max(1, speech.rate * speech.fade)
    end
    speech.edge = edge
    speech.cap = cap
end

function talk.paginateSpeech(speech)
    talk.layout(speech)
    speech.text = talk.clean(speech.text or "")
    speech.pages = talk.paginate(speech.text, fits)
    return #speech.pages
end

function talk.voice(state)
    local frame = talk.frame
    if frame.voiceState == state then
        return
    end
    frame.voiceState = state
    frame.speaker:SetShown(state ~= nil)
    frame.again:SetShown(state ~= nil)
    local rect = state == "paused" and talk.MUTED or talk.SPEAKER
    atlas(frame.speaker.art, rect)
    atlas(frame.speaker.glow, rect)
end

local function unveil(frame)
    frame.veilAt = nil
    frame.veilTo = 1
    frame:SetAlpha(1)
end

function talk.open(speech)
    talk.layout(speech)
    local frame = talk.frame
    if not speech.pages then
        talk.paginateSpeech(speech)
    end
    assert(#speech.pages > 0)
    local wasShown = frame:IsShown()
    talk.speech = speech
    unveil(frame)
    talk.voice(nil)
    dress(frame, speech)
    frame:EnableMouse(speech.click ~= nil)
    talk.show(1)
    if not wasShown then
        frame:Show()
        frame.open:Play()
    end
end

function talk.isOpen()
    return talk.frame ~= nil and talk.frame:IsShown()
end

function talk.veil(hidden, fade)
    local frame = talk.frame
    frame.veilTo = hidden and 0 or 1
    if fade then
        frame.veilFrom = frame:GetAlpha()
        frame.veilAt = GetTime()
        return
    end
    frame.veilAt = nil
    frame:SetAlpha(frame.veilTo)
end

function talk.veiled()
    return talk.isOpen() and talk.frame.veilTo == 0
end

function talk.focus(on)
    talk.frame.hand:SetShown(on)
end

function talk.voicing()
    if not talk.isOpen() then
        return nil
    end
    return talk.frame.voiceState
end

function talk.still(speech, on)
    speech.stilled = on
    speech.wait = nil
end

function talk.setAuto(auto)
    local speech = talk.speech
    if speech.auto == auto then
        return
    end
    local spoke = speech.auto
    speech.auto = auto
    if spoke and speech.typed and xiv.setting("talkAuto") ~= "off" then
        idle(speech, talk.WAIT_BASE)
    end
    marker(talk.frame)
end

function talk.finishTyping()
    local speech = talk.speech
    if speech.typed then
        return false
    end
    speech.held = false
    speech.edge = nil
    speech.cap = nil
    typed(talk.frame, speech)
    return true
end

function talk.advance()
    local speech = talk.speech
    if talk.finishTyping() then
        return "typed"
    end
    if speech.page < #speech.pages then
        talk.show(speech.page + 1)
        return "page"
    end
    return "end"
end

function talk.close()
    if not talk.frame then
        return
    end
    talk.frame.open:Stop()
    talk.frame:Hide()
    unveil(talk.frame)
    talk.speech = nil
end

local function endPreview()
    local speech = talk.speech
    if speech and speech.sample and GetTime() >= talk.previewUntil then
        talk.close()
    end
end

function talk.preview(apart)
    local speech = talk.speech
    talk.layout(speech)
    if speech and not speech.sample then
        return
    end
    talk.previewUntil = GetTime() + talk.PREVIEW
    if speech == nil or speech.apart ~= apart then
        local S = talk.SAMPLE
        talk.open({ sample = true, apart = apart, name = S.name, style = apart and "shout" or S.style, text = S.text })
    end
    C_Timer.After(talk.PREVIEW, endPreview)
end

xiv.on("PLAYER_LOGIN", function()
    talk.layout(nil)
end)
