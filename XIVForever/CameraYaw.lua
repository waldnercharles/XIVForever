local _, xiv = ...

local camera = {}
xiv.CameraYaw = camera

camera.STICK_RATE = math.pi
camera.PUSH = 0.1
camera.STEADY = math.rad(30)
camera.EASE = 12
camera.COAST = 0.5
camera.STRAIGHT = math.rad(5)
camera.ALWAYS = "2"

camera.yaw = nil
camera.facing = nil
camera.flip = 0
camera.turn = 0
camera.turnedAt = 0
camera.speed = 1
camera.moveX = 0
camera.moveY = 0
camera.movedAt = 0
camera.pushedAt = 0
camera.strafe = 0
camera.turns = "0"
camera.swung = false

local function wrap(angle)
    return (angle + math.pi) % (2 * math.pi) - math.pi
end

local function readMovement()
    camera.turns = GetCVar("GamePadTurnWithCamera")
    camera.strafe = math.rad(tonumber(GetCVar("GamePadFaceMovementMaxAngle")))
    if (IsMounted() and GetCVarBool("GamePadFaceMovementMount")) or (IsSwimming() and GetCVarBool("GamePadFaceMovementSwimming")) then
        camera.strafe = 0
    end
end

local function readCamera()
    camera.turns = GetCVar("GamePadTurnWithCamera")
    camera.speed = tonumber(GetCVar("GamePadCameraYawSpeed")) * camera.STICK_RATE
    if GetCVarBool("gamepadInvertYaw") then
        camera.speed = -camera.speed
    end
end

local function behind(facing)
    if camera.moveX == 0 and camera.moveY == 0 then
        return GetTime() - camera.pushedAt > camera.COAST and facing or nil
    end

    local angle = math.atan2(-camera.moveX, camera.moveY)
    if math.abs(angle) >= camera.strafe then
        return facing - angle
    end
    return math.abs(angle) < camera.STRAIGHT and facing or nil
end

local function update(_, elapsed)
    local facing = GetPlayerFacing()
    if facing == nil or camera.yaw == nil or not xiv.GameSettings.gamepad() then
        camera.yaw, camera.facing = facing, facing
        return
    end

    local swing = wrap(facing - camera.facing)
    camera.facing = facing
    if UnitOnTaxi("player") then
        camera.yaw = camera.yaw + swing
    elseif swing ~= 0 and IsMouselooking() and not IsGamePadFreelookEnabled() then
        camera.yaw = facing
    end

    local now = GetTime()
    if camera.turnedAt ~= now then
        camera.turn = 0
    end
    if camera.movedAt ~= now then
        camera.moveX, camera.moveY = 0, 0
    end
    if camera.turn ~= 0 and IsGamePadFreelookEnabled() then
        camera.yaw = camera.yaw - camera.turn * camera.speed * elapsed
        camera.swung = camera.turns == camera.ALWAYS
    end

    local moving = IsPlayerMoving() and not UnitOnTaxi("player")
    if not moving and not camera.swung then
        return
    end
    local seen = behind(facing)
    if seen and math.abs(swing) < camera.STEADY * elapsed then
        camera.yaw = camera.yaw + wrap(seen - camera.yaw) * math.min(1, elapsed * camera.EASE)
    end
end

function camera.angle(facing)
    return (camera.yaw or facing) + camera.flip
end

local function stickMoved(_, stick, x, y)
    if stick == "Camera" then
        if camera.turn == 0 then
            readCamera()
        end
        camera.turn, camera.turnedAt = x, GetTime()
    elseif stick == "Movement" then
        if camera.moveX == 0 and camera.moveY == 0 then
            readMovement()
            camera.swung = false
        end
        if x * x + y * y < camera.PUSH * camera.PUSH then
            x, y = 0, 0
        else
            camera.pushedAt = GetTime()
        end
        camera.moveX, camera.moveY, camera.movedAt = x, y, GetTime()
    end
end

local listener = CreateFrame("Frame", nil, UIParent)
listener:SetFrameStrata("BACKGROUND")
listener:SetFrameLevel(0)
listener:SetPropagateKeyboardInput(true)
camera.listener = listener

hooksecurefunc("FlipCameraYaw", function(degrees)
    camera.flip = camera.flip + math.rad(degrees)
end)

xiv.on("PLAYER_LOGIN", function()
    readMovement()
    readCamera()
    listener:SetScript("OnGamePadStick", stickMoved)
    listener:SetScript("OnUpdate", update)
    listener:EnableGamePadStick(true)
end)

xiv.on("PLAYER_ENTERING_WORLD", function()
    camera.yaw = nil
end)
