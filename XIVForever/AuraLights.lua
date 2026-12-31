local _, xiv = ...

local lights = {}
xiv.AuraLights = lights

lights.OFFSCREEN = -40
lights.REACH = 20000

local function sheet(parent)
    local reach = lights.REACH
    local cover = CreateFrame("Frame", nil, parent, "SecureFrameTemplate")
    cover:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -reach, reach)
    cover:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", reach, -reach)
end

local function coverAny(button)
    button:EnableMouse(false)
    sheet(button)
end

local function coverStacks(least)
    return function(button)
        button:EnableMouse(false)
        local bar = CreateFrame("StatusBar", nil, button)
        bar:SetSize(1, 1)
        bar:SetPoint("CENTER", button, "CENTER", 0, 0)
        sheet(bar)
        button:SetApplicationBar(bar, { minApplications = least, maxApplications = least })
    end
end

function lights.new(unit, filter, wanted, least)
    local holder = CreateFrame("Frame", nil, UIParent, "SecureFrameTemplate")
    holder:SetSize(1, 1)
    holder:SetPoint("TOPRIGHT", UIParent, "BOTTOMLEFT", lights.OFFSCREEN, lights.OFFSCREEN)

    local container = CreateFrame("AuraContainer", nil, holder, "CustomAuraContainerTemplate, SecureFrameTemplate")
    container:SetSize(1, 1)
    container:SetPoint("CENTER", holder, "CENTER", 0, 0)
    container:SetUnit(unit)
    container:AddAuraSlot("aura", filter, { templateNames = { "SecureFrameTemplate" }, candidateFilters = wanted,
        initializeFrame = least > 1 and coverStacks(least) or coverAny })
    return holder, container
end
