local dir = arg[1]
local failed = false

local function check(name, ok)
    print((ok and "ok   " or "FAIL ") .. name)
    if not ok then
        failed = true
    end
end

local now, facing, moving, taxi, mouse, freelook, gamepad = 100, 0, false, false, false, false, true
local cvars = { GamePadTurnWithCamera = "0", GamePadFaceMovementMaxAngle = "0", GamePadCameraYawSpeed = "1", gamepadInvertYaw = "0",
    GamePadFaceMovementMount = "1", GamePadFaceMovementSwimming = "1" }
local flip
local listener

UIParent = {}
GetTime = function() return now end
GetPlayerFacing = function() return facing end
IsPlayerMoving = function() return moving end
UnitOnTaxi = function() return taxi end
IsMouselooking = function() return mouse or freelook end
IsGamePadFreelookEnabled = function() return freelook end
IsMounted = function() return false end
IsSwimming = function() return false end
GetCVar = function(name) return cvars[name] end
GetCVarBool = function(name) return cvars[name] == "1" end
hooksecurefunc = function(_, fn) flip = fn end
CreateFrame = function()
    listener = { scripts = {}, propagates = false, sticks = false }
    function listener:SetFrameStrata() end
    function listener:SetFrameLevel() end
    function listener:SetPropagateKeyboardInput(on) self.propagates = on end
    function listener:EnableGamePadStick(on) self.sticks = on end
    function listener:SetScript(name, fn) self.scripts[name] = fn end
    return listener
end

local events = {}
local ns = { GameSettings = { gamepad = function() return gamepad end } }
function ns.on(event, fn)
    events[event] = fn
end
assert(loadfile(dir .. "/CameraYaw.lua"))("XIVForever", ns)
local camera = ns.CameraYaw

local function degrees(angle)
    return math.deg(angle) % 360
end

local function near(a, b)
    return math.abs((a - b + 180) % 360 - 180) < 0.5
end

local function frames(seconds, stick, x, y)
    for _ = 1, math.floor(seconds * 50 + 0.5) do
        now = now + 0.02
        if stick then
            listener.scripts.OnGamePadStick(listener, stick, x, y)
        end
        listener.scripts.OnUpdate(listener, 0.02)
    end
end

check("the sticks go on to the game", listener.propagates and not listener.sticks)
events.PLAYER_LOGIN()
check("and are only heard from login on", listener.sticks)
check("before anything is known, the camera looks where you do", camera.angle(1.5) == 1.5)

facing = math.rad(90)
frames(0.1)
check("it starts behind you", near(degrees(camera.angle(0)), 90))

freelook = true
frames(0.5, "Camera", 1, 0)
check("the right stick turns it, half a turn a second at speed 1", near(degrees(camera.angle(0)), 0))
frames(0.5)
check("and it stays there while you stand", near(degrees(camera.angle(0)), 0))
freelook = false
frames(0.5, "Camera", 1, 0)
check("a stick that a menu has taken doesn't", near(degrees(camera.angle(0)), 0))

moving, facing = true, math.rad(270)
frames(0.6, "Movement", 1, 0)
check("running sideways turns you, not the camera", near(degrees(camera.angle(0)), 0))
facing = math.rad(300)
frames(1, "Movement", 1, 0)
check("where you run tells where it looks, so a wrong guess corrects itself", near(degrees(camera.angle(0)), 30))
frames(0.3)
check("letting go of the stick doesn't", near(degrees(camera.angle(0)), 30))
frames(1)
check("running on without the stick does", near(degrees(camera.angle(0)), 300))

cvars.GamePadFaceMovementMaxAngle = "105"
frames(0.1)
facing = math.rad(286)
frames(1, "Movement", -0.5, 0.8)
check("the lean of a strafe is left alone", near(degrees(camera.angle(0)), 300))
facing = math.rad(300)
frames(0.04, "Movement", 0, 1)

moving = false
flip(180)
check("looking behind flips it", near(degrees(camera.angle(0)), 120))
flip(-180)
check("and back", near(degrees(camera.angle(0)), 300))

mouse, freelook = true, true
frames(0.2, "Camera", -1, 0)
freelook = false
frames(0.5)
check("an addon that keeps mouse look on doesn't turn it back", near(degrees(camera.angle(0)), 336))
facing = math.rad(45)
frames(0.02)
check("the right mouse button turns both", near(degrees(camera.angle(0)), 45))
mouse = false

taxi, moving = true, true
facing = math.rad(60)
frames(0.02)
check("on a flight it turns with the bird", near(degrees(camera.angle(0)), 60))
taxi, moving = false, false

facing = nil
frames(0.02)
check("where the game hides your facing there's nothing to add", camera.angle(0) == 0)
facing = math.rad(10)
events.PLAYER_ENTERING_WORLD()
frames(0.02)
check("a loading screen starts it over", near(degrees(camera.angle(0)), 10))

print(failed and "SOME FAILED" or "ALL PASSED")
os.exit(failed and 1 or 0)
