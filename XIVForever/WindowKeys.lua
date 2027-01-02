local _, xiv = ...

local keys = {}
xiv.WindowKeys = keys

keys.PREFIX = "XIVForever"

local G = xiv.GameWindow

local function dressShoulders(set, skin, S)
    for index, key in ipairs({ "PADLSHOULDER", "PADRSHOULDER" }) do
        local shoulder = G.newShoulder(skin.face, key)
        shoulder.frame:SetFrameLevel(skin.frame:GetFrameLevel() + G.SHOULDER.level)
        G.placeShoulder(shoulder, "TOPLEFT", S[index], S.y)
        set.shoulders[index] = shoulder
    end
end

function keys.new(name, skin, S, opened)
    local prefix, claim = keys.PREFIX .. name, string.lower(name)
    local set = { pickClaim = claim .. "-pick", tabsClaim = claim .. "-tabs", pick = G.newSecure(prefix .. "Pick"), press = {}, shoulders = {},
        previous = G.newSecure(prefix .. "Previous", "click"), following = G.newSecure(prefix .. "Next", "click"),
        tabs = { PADLSHOULDER = prefix .. "Previous", PADRSHOULDER = prefix .. "Next" } }
    set.pick:SetAttribute("type2", "click")

    local press = G.newSecure(prefix .. "Press", "macro")
    press:SetAttribute("macrotext", "/click " .. prefix .. "Pick RightButton 1")
    press:SetScript("PostClick", opened)
    for _, variant in ipairs(xiv.Pad.allVariants(GAMEPAD_FACE_BOTTOM)) do
        set.press[variant] = prefix .. "Press"
    end
    dressShoulders(set, skin, S)
    return set
end

function keys.aim(set, button)
    if InputUtil.IsGamepadUIEnabled() and not InCombatLockdown() then
        set.pick:SetAttribute("clickbutton", button)
        xiv.Binds.claim(set.pickClaim, set.press, false, true, false, true)
    end
end

function keys.drop(set)
    xiv.Binds.release(set.pickClaim)
end

function keys.link(set, before, after)
    if not InCombatLockdown() then
        set.previous:SetAttribute("clickbutton", before)
        set.following:SetAttribute("clickbutton", after)
    end
end

function keys.holdTabs(set)
    xiv.Binds.claim(set.tabsClaim, set.tabs, false, true, false, true)
end

function keys.dropTabs(set)
    xiv.Binds.release(set.tabsClaim)
end

function keys.showShoulders(set)
    for _, shoulder in ipairs(set.shoulders) do
        shoulder.frame:SetShown(InputUtil.IsGamepadUIEnabled())
    end
end

function keys.close(set)
    keys.drop(set)
    keys.dropTabs(set)
end
