local _, xiv = ...

local poll = {}
xiv.RoleCheck = poll

poll.BOX = { width = 306, height = 122, tall = 158, accept = { y = 116, width = 120 } }
poll.ROLES = { y = 46, x = 53, pitch = 80 }

local W, G = xiv.Window, xiv.GameWindow
local frame, skin, accept = nil, nil, nil
local prompted = false

local function open()
    local B, asks = poll.BOX, frame.acceptButton:IsShown()
    local height = asks and B.tall or B.height
    G.layoutPanel(skin, B.width, height)
    W.write(skin.title, skin.face, W.TITLE, SELECT_YOUR_ROLE, G.TITLE.x, G.TITLE.y)
    G.placeClose(skin)
    skin.cross:SetShown(skin.close:IsShown())
    if frame.footer and not prompted then
        prompted = true
        G.dressPrompts(skin, frame.footer.inputLegend, G.same)
    end
end

local function dress()
    local B, R, hidden = poll.BOX, poll.ROLES, G.frameArt(frame)
    hidden[#hidden + 1] = frame.Border
    skin = G.dressPanel(frame, frame, hidden)
    skin.title = W.label(skin.face)
    G.dressClose(skin, frame.CloseButton)

    for index, role in ipairs({ { RolePollPopupRoleButtonTank, "tank", TANK }, { RolePollPopupRoleButtonHealer, "healer", HEALER },
        { RolePollPopupRoleButtonDPS, "damage", DAMAGER } }) do
        local button, art, text = unpack(role)
        xiv.GroupListing.newRole(button, button.checkButton, art, text)
        button:ClearAllPoints()
        button:SetPoint("TOPLEFT", skin.face, "TOPLEFT", R.x + (index - 1) * R.pitch, -R.y)
    end

    accept = G.dressButton(frame.acceptButton)
    G.layoutButton(accept, B.accept.width)
    accept.button:ClearAllPoints()
    accept.button:SetPoint("TOP", skin.face, "TOP", 0, -B.accept.y)
end

function poll.apply()
    if skin then
        frame:SetScale(xiv.Layout.scale(xiv.GroupFinder.PREFIX))
    end
end

xiv.on("PLAYER_LOGIN", function()
    if not xiv.GroupFinder.needs() then
        frame = RolePollPopup
        dress()
        poll.apply()
        frame:HookScript("OnShow", open)
    end
end)
