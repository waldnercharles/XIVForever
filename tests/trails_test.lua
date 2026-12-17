local dir = arg[1]
local failed = false
local now = 100
local frames = {}

local secretMeta = { __secret = true }
local function secret(v) return setmetatable({ v = v }, secretMeta) end

local function newObject(kind, parent)
    local o = { kind = kind, parent = parent, shown = true, points = {}, scripts = {}, min = 0, max = 1, value = 0,
        regions = {}, level = parent and parent.level and parent.level + 1 }
    function o:Show() self.shown = true end
    function o:Hide() self.shown = false end
    function o:SetPoint(point, rel, relPoint, x, y) self.points[point] = { rel = rel, relPoint = relPoint, x = x, y = y } end
    function o:SetAllPoints(rel) self.all = rel end
    function o:SetScript(k, fn) self.scripts[k] = fn end
    function o:SetFrameLevel(l) self.level = l end
    function o:GetFrameLevel() return self.level end
    function o:SetClipsChildren(v) self.clips = v end
    function o:SetStatusBarTexture() self.barTexture = newObject("Texture", self) end
    function o:GetStatusBarTexture() return self.barTexture end
    function o:SetStatusBarColor(r, g, b, a) self.barColor = { r, g, b, a } end
    function o:GetStatusBarColor() return unpack(self.barColor) end
    function o:SetReverseFill(v) self.reverse = v end
    function o:SetMinMaxValues(a, b) self.min, self.max = a, b end
    function o:SetValue(v, ease) self.value, self.ease, self.timer = v, ease, nil end
    function o:SetTimerDuration(d, ease, direction)
        self.timer = { start = d.start, length = d.length, ease = ease, direction = direction }
    end
    function o:CreateTexture(_, layer, _, sublevel)
        local t = newObject("Texture", self)
        t.layer, t.sublevel = layer, sublevel
        self.regions[#self.regions + 1] = t
        return t
    end
    function o:SetTexture(t) self.texture = t end
    function o:SetTexCoord(...) self.coords = { ... } end
    function o:SetVertexColor(r, g, b, a) self.vertex = { r, g, b, a } end
    function o:SetBlendMode(mode) self.blend = mode end
    return o
end

CreateFrame = function(kind, _, parent)
    local o = newObject(kind, parent)
    frames[#frames + 1] = o
    return o
end
GetTime = function() return now end
Enum = { StatusBarInterpolation = { Immediate = 0, ExponentialEaseOut = 1 },
    StatusBarTimerDirection = { ElapsedTime = 0, RemainingTime = 1 } }
C_DurationUtil = { CreateDuration = function()
    return { SetTimeFromStart = function(self, start, length) self.start, self.length = start, length end }
end }

local xiv = { MEDIA = "Interface\\AddOns\\XIVForever_Media\\" }
assert(loadfile(dir .. "/Trails.lua"))("XIVForever", xiv)
local trails = xiv.Trails
local driver = frames[1]

local function children(parent)
    local found = {}
    for _, f in ipairs(frames) do
        if f.parent == parent then
            found[#found + 1] = f
        end
    end
    return found
end

local function glowParts(bar)
    local bodyClip, edgeClip = children(bar)[1], children(bar)[2]
    local body, edge = children(bodyClip)[1], children(edgeClip)[1]
    return { bodyClip = bodyClip, edgeClip = edgeClip, body = body, edge = edge, caps = bar.regions,
        bands = body.regions, fades = { edge.regions[1], edge.regions[2], edge.regions[3] } }
end

local function check(label, cond) print((cond and "ok   " or "FAIL ") .. label) if not cond then failed = true end end
local function near(a, b) return math.abs(a - b) < 1e-6 end
local function tick(seconds)
    now = now + seconds
    if driver.shown then
        driver.scripts.OnUpdate(driver, seconds)
    end
end

local holder = CreateFrame("Frame")
local meter = CreateFrame("StatusBar", nil, holder)
meter:SetStatusBarTexture()
meter:SetStatusBarColor(0.96, 0.74, 0.76, 1)
local fillEnd = meter:GetStatusBarTexture()

local hp = trails.new(holder, meter, 5, trails.LOOKS.parameter)
local loss, gain, top, from = hp.loss, hp.gain, hp.top, hp.from
local lossClip, gainClip = loss.parent, gain.parent

check("the old value bars cover the gauge", top.all == meter and from.all == meter)
check("the loss clip runs from the fill's end to the gauge's end, so a backwards span can't show",
    lossClip.clips and lossClip.points.TOPLEFT.rel == fillEnd and lossClip.points.TOPLEFT.relPoint == "TOPRIGHT"
    and lossClip.points.BOTTOMRIGHT.rel == meter and lossClip.level == 5)
check("the loss spans from the fill's end to the old value's end", loss.points.TOPLEFT.rel == fillEnd
    and loss.points.BOTTOMRIGHT.rel == top.barTexture)
check("the gain clip covers the fill only", gainClip.clips and gainClip.points.TOPLEFT.rel == meter
    and gainClip.points.BOTTOMRIGHT.rel == fillEnd and gainClip.points.BOTTOMRIGHT.relPoint == "BOTTOMRIGHT")
check("the gain spans from the old value's end to the fill's end and empties from the left", gain.reverse
    and gain.points.TOPLEFT.rel == from.barTexture and gain.points.BOTTOMRIGHT.rel == fillEnd)
local orange, cyan = loss.regions[1], gain.regions[1]
check("XIV's orange and cyan, stretched over the span", orange.texture:find("Trails") and near(orange.coords[3], 0)
    and near(orange.coords[4], 16 / 128) and near(cyan.coords[3], 16 / 128) and near(cyan.coords[4], 32 / 128)
    and orange.points.BOTTOMRIGHT.rel == loss.barTexture and cyan.points.TOPLEFT.rel == gain.barTexture
    and cyan.points.BOTTOMRIGHT.rel == fillEnd and #loss.regions == 1)
check("nothing shows before the first change", loss.value == 0 and gain.value == 0 and not loss.shown
    and not driver.shown)

trails.reset(hp, 3000)
check("a reset only notes the value", hp.prev == 3000 and loss.value == 0 and gain.value == 0)

trails.move(hp, 4000, 2000)
check("a hit holds the lost part: the old value marks its end", top.value == 3000 and top.max == 4000
    and loss.value == 1 and loss.max == 1 and not loss.timer and loss.shown)
check("the heal side starts too, and its clip hides it on a hit", from.value == 3000 and gain.timer
    and gain.timer.start == 100 and near(gain.timer.length, trails.GROW) and gain.timer.direction == 1)
check("the drain waits for the hold", driver.shown and trails.count == 1 and hp.queued)

tick(0.1)
trails.move(hp, 4000, 1500)
check("a second hit inside the hold keeps the first's top", top.value == 3000 and loss.value == 1 and trails.count == 1)

tick(0.1)
check("still holding at 0.2 s", not loss.timer and driver.shown)
tick(0.06)
check("at 0.25 s the drain starts, timed from the hold's end", loss.timer and loss.timer.start == 100.25
    and near(loss.timer.length, trails.DRAIN) and loss.timer.direction == 1 and loss.timer.ease == 0)
check("the trail stays queued until its drain ends", driver.shown and trails.count == 1 and hp.queued)

tick(0.1)
trails.move(hp, 4000, 1200)
check("a hit mid-drain joins the running drain", loss.timer and loss.timer.start == 100.25 and top.value == 3000
    and trails.count == 1)

tick(0.2)
check("once drained the trail hides, so its glowing end never lingers at the fill", not loss.shown
    and not driver.shown and trails.count == 0 and not hp.queued)
trails.move(hp, 4000, 1000)
check("after the drain a hit starts a fresh hold from the last value", top.value == 1200 and loss.value == 1
    and not loss.timer and loss.shown and driver.shown and hp.drainAt == now + trails.HOLD)

trails.reset(hp, 1000)
check("a reset drops everything at once", loss.value == 0 and not loss.shown and gain.value == 0 and trails.count == 0
    and not hp.queued and hp.drainEnd == 0 and hp.growEnd == 0)
tick(0.5)
check("and no drain starts later", not loss.timer and not driver.shown)

trails.move(hp, 4000, 2500)
check("a heal shows the cyan from the old value", from.value == 1000 and gain.timer.start == now)
tick(0.1)
trails.move(hp, 4000, 3000)
check("a heal inside the grow keeps growing", gain.timer.start == now - 0.1 and from.value == 1000)
tick(0.2)
trails.move(hp, 4000, 3500)
check("a heal after it starts a new one", from.value == 3000 and gain.timer.start == now)

local hidden = secret(2400)
tick(1)
trails.move(hp, secret(4000), hidden)
check("hidden values pass straight through", hp.prev == hidden and getmetatable(top.value) == nil)
trails.move(hp, secret(4000), secret(2000))
check("and the next change uses them", top.value == 3500 and hp.prev ~= hidden)

local other = trails.new(holder, meter, 2, trails.LOOKS.party)
trails.reset(other, 100)
tick(1)
trails.move(other, 200, 50)
trails.move(hp, 4000, 1000)
check("each gauge holds its own trail", trails.count == 2)
trails.reset(other, 50)
check("resetting one leaves the other queued", trails.count == 1 and trails.pending[1] == hp)
tick(0.3)
check("the other drains on time", loss.timer and loss.timer.start == hp.drainAt and trails.count == 1)

local party = glowParts(other.loss)
local core, above, below = party.bands[1], party.bands[2], party.bands[3]
local coreCap, aboveCap, belowCap = party.caps[1], party.caps[2], party.caps[3]
local coreFade = party.fades[1]
local column = (20 + 10) / 512
check("the party's lost part is XIV's glow piece: its solid rows over the span", #party.bands == 3
    and core.texture:find("Trails") and near(core.coords[1], column) and near(core.coords[2], column)
    and near(core.coords[3], (36 + 41) / 128) and near(core.coords[4], (36 + 51) / 128)
    and core.points.TOPLEFT.rel == fillEnd and core.points.BOTTOMRIGHT.rel == other.loss.barTexture)
check("its haze keeps XIV's size, 20.5 above and 18.5 below, whatever the bar's height",
    above.points.BOTTOMLEFT.rel == core and above.points.TOPRIGHT.y == 20.5 and near(above.coords[3], 36 / 128)
    and below.points.TOPLEFT.rel == core and below.points.BOTTOMRIGHT.y == -18.5
    and near(below.coords[4], (36 + 88) / 128))
check("XIV's glow runs 2 past the span's right end", #party.caps == 3 and coreCap.points.TOPLEFT.rel == core
    and coreCap.points.TOPLEFT.relPoint == "TOPRIGHT" and coreCap.points.BOTTOMRIGHT.x == 2
    and near(coreCap.coords[1], 36 / 512) and near(coreCap.coords[2], 40 / 512)
    and aboveCap.points.TOPLEFT.rel == above and belowCap.points.TOPLEFT.rel == below)
check("and fades in over the first 2 of the span, as XIV's does", #party.fades == 3
    and coreFade.points.TOPLEFT.rel == core and coreFade.points.TOPLEFT.relPoint == "TOPLEFT"
    and coreFade.points.BOTTOMRIGHT.rel == core and coreFade.points.BOTTOMRIGHT.relPoint == "BOTTOMLEFT"
    and coreFade.points.BOTTOMRIGHT.x == 2 and near(coreFade.coords[1], 20 / 512)
    and near(coreFade.coords[2], 24 / 512) and party.fades[2].points.TOPLEFT.rel == above
    and party.fades[3].points.TOPLEFT.rel == below)
check("the full glow starts 2 into the span, up to the clip's end", party.bodyClip.clips
    and party.bodyClip.points.TOPLEFT.rel == fillEnd and party.bodyClip.points.TOPLEFT.x == 2
    and party.bodyClip.points.TOPLEFT.y == 20.5 and party.bodyClip.points.BOTTOMRIGHT.rel == other.loss.parent)
check("the fade stays inside the span, so a short one never shows its whole edge", party.edgeClip.clips
    and party.edgeClip.points.TOPLEFT.rel == fillEnd and party.edgeClip.points.TOPLEFT.x == 0
    and party.edgeClip.points.BOTTOMRIGHT.rel == other.loss.barTexture
    and party.edgeClip.points.BOTTOMRIGHT.y == -18.5)
local under = party.edge.regions[4]
check("under the fade the lost part keeps the fill's colour, as XIV's does", other.under == under
    and under.layer == "BACKGROUND" and under.texture == trails.WHITE and under.points.TOPLEFT.rel == core
    and under.points.BOTTOMRIGHT.rel == core and under.points.BOTTOMRIGHT.relPoint == "BOTTOMLEFT"
    and under.points.BOTTOMRIGHT.x == 2 and under.vertex and under.vertex[1] == 0.96 and under.vertex[3] == 0.76)
check("the glow's boxes sit at the trail's own level", party.bodyClip.level == other.loss.level
    and party.body.level == other.loss.level and party.edge.level == other.loss.level)
local added = true
for _, list in ipairs({ party.bands, party.caps, party.fades }) do
    for _, region in ipairs(list) do added = added and region.blend == "ADD" end
end
check("the glow adds light, as XIV's does", added and not orange.blend)
check("the clips make room for the haze and the end", other.loss.parent.points.TOPLEFT.y == 20.5
    and other.loss.parent.points.BOTTOMRIGHT.y == -18.5 and other.loss.parent.points.BOTTOMRIGHT.x == 2
    and other.gain.parent.points.TOPLEFT.y == 20.5 and lossClip.points.BOTTOMRIGHT.x == 0)
local heal = glowParts(other.gain)
check("a heal shows the same glow, fading in from its old value", #heal.bands == 3
    and heal.bands[1].coords[3] == core.coords[3] and not heal.bands[1].vertex
    and heal.edgeClip.points.TOPLEFT.rel == other.gain.barTexture
    and heal.edgeClip.points.BOTTOMRIGHT.rel == fillEnd and heal.bodyClip.points.TOPLEFT.rel == other.gain.barTexture
    and heal.bodyClip.points.BOTTOMRIGHT.rel == other.gain.parent)
check("the heal glow needs none: the fill is already under it", #heal.edge.regions == 3 and not hp.under)

local target = trails.new(holder, meter, 2, trails.LOOKS.target)
check("the target bar has a loss trail only, hidden until a hit", target.loss and not target.gain and not target.from
    and not target.loss.shown)
local own = glowParts(target.loss)
check("in the target's own glow, 15.5 above and 10.5 below", own.bands[2].points.TOPRIGHT.y == 15.5
    and own.bands[3].points.BOTTOMRIGHT.y == -10.5 and near(own.bands[1].coords[1], 8 / 512)
    and near(own.bands[1].coords[3], (36 + 31) / 128) and near(own.caps[1].coords[1], 12 / 512)
    and near(own.fades[1].coords[1], 0) and near(own.fades[1].coords[2], 4 / 512))
trails.reset(target, 100)
tick(1)
trails.move(target, 100, 40)
check("the target's trail and its glowing end show only while it holds or drains", target.loss.shown
    and target.top.value == 100 and target.loss.value == 1 and target.queued)
trails.reset(target, 40)

if failed then
    print("SOME FAILED")
    os.exit(1)
end
print("ALL PASSED")
