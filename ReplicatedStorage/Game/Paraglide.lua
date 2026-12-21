local RunService = game:GetService("RunService")
game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local Audio = require(ReplicatedStorage.Std.Audio)
local Signal = require(ReplicatedStorage.Std.Signal)
local C4Consts = require(ReplicatedStorage.Game.C4.C4Consts)
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local LocalPlayer = game:GetService("Players").LocalPlayer
local CurrentCamera = workspace.CurrentCamera
local Event, em
local new = Vector3.new
local FindPartOnRayWithIgnoreList = workspace.FindPartOnRayWithIgnoreList

local function fpor2(p1, p2, ...)
    local magnitude = p2.magnitude

    p2 = p2.unit

    local origin = p1
    local magnitude2 = 0
    local args = { ... }

    TableUtils.concatInPlace(args, CollectionService:GetTagged(C4Consts.TAG_NAME))

    if workspace:FindFirstChild("NetworkFixPart1") then
        table.insert(args, workspace.NetworkFixPart1)
    end

    local n1 = 0
    local position, new2, hit

    repeat
        n1 += 1

        local ray = Ray.new(origin, p2 * (magnitude - magnitude2))

        hit, position, new2 = FindPartOnRayWithIgnoreList(workspace, ray, args, false, true)

        local v2 = hit and hit.CanCollide

        if not v2 then
            table.insert(args, hit)
        end

        magnitude2 = (p1 - position).magnitude
        origin = position
    until v2 or magnitude - magnitude2 <= 0.001 or n1 > 4

    if not hit then
        position = p1 + p2 * magnitude
        new2 = new
    end

    return hit, position, new2
end

local ParachuteStop, GliderStop
local signal = Signal.new()
local signal2 = Signal.new()
local v1

local function IsFlying()
    return v1 ~= nil
end

local function UpdateParachute()
    local HumanoidRootPart = v1.HumanoidRootPart
    local cframe = CurrentCamera.CFrame * CFrame.Angles(0.2, 0, 0)
    local v3 = math.clamp(HumanoidRootPart.RotVelocity.y, -4, 4)
    local y = math.abs((cframe.LookVector:Dot(Vector3.new(0, 1, 0))))
    local vector = Vector3.new(cframe.LookVector.X, 0, cframe.lookVector.Z)

    v1.Velocity.Velocity = vector * 60 * math.max(0.5, y) + Vector3.new(0, y, 0) * -40
    v1.Gyro.CFrame = CFrame.new(Vector3.new(), cframe.lookVector) * CFrame.new(0, 0, v3 * 0.125)

    local v4 = fpor2(HumanoidRootPart.Position, Vector3.new(0, -4, 0), HumanoidRootPart.Parent)

    if v4 and not v4:IsDescendantOf(workspace.Vehicles) then
        ParachuteStop()
    end
end

local function RawParachute()
    if v1 then
        print("Already has parachute")

        return false
    end

    local Character = LocalPlayer.Character

    if not Character then
        return false
    end

    local Humanoid = Character:FindFirstChild("Humanoid")

    if not Humanoid then
        return false
    end

    local PrimaryPart = Character.PrimaryPart

    if not PrimaryPart or Humanoid.PlatformStand or Humanoid.Sit then
        return false
    end

    Humanoid.PlatformStand = true
    Humanoid:ChangeState(Enum.HumanoidStateType.PlatformStanding)
    v1 = {}
    v1.Type = "Parachute"

    local BodyGyro = Instance.new("BodyGyro")

    BodyGyro.MaxTorque = Vector3.new(10000, 10000, 10000)
    BodyGyro.CFrame = CurrentCamera.CFrame * CFrame.Angles(0.2, 0, 0)
    BodyGyro.Parent = PrimaryPart

    local BodyVelocity = Instance.new("BodyVelocity")

    BodyVelocity.MaxForce = Vector3.new(1000000, 1000000, 1000000)
    BodyVelocity.Velocity = Vector3.new(0, -1, 0)
    BodyVelocity.Parent = PrimaryPart
    v1.Gyro = BodyGyro
    v1.Velocity = BodyVelocity
    v1.HumanoidRootPart = PrimaryPart
    v1.Humanoid = Humanoid
    Audio.ObjectLocal(Humanoid.RootPart, 4482070135)
    v1.Loop = RunService.Heartbeat:Connect(UpdateParachute)

    return true
end

local function RawParachuteStop()
    if not v1 or v1.Type ~= "Parachute" then
        return false
    end

    v1.Gyro:Destroy()
    v1.Velocity:Destroy()
    v1.Loop:Disconnect()
    v1.Humanoid.PlatformStand = false
    v1 = nil
    signal:Fire()

    return true
end

local function Parachute()
    if not RawParachute() then
        return false
    end

    -- decoded: "b4zesv56"
    Event:FireServer("b" .. ("d6sgez4kmav"):sub(5, 7):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("msqp3"):sub(2, 2):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("q0fn5vbi5"):sub(5, 6):reverse():reverse():reverse() .. "" .. "6")
end

function ParachuteStop()
    local v5

    if not v1 or v1.Type ~= "Parachute" then
        v5 = false
    else
        v1.Gyro:Destroy()
        v1.Velocity:Destroy()
        v1.Loop:Disconnect()
        v1.Humanoid.PlatformStand = false
        v1 = nil
        signal:Fire()
        v5 = true
    end

    if not v5 then
        return false
    end

    -- decoded: "jyvqy6bi"
    Event:FireServer("j" .. "" .. ("n925qvysrp"):sub(5, 7):reverse():reverse():reverse() .. "" .. "" .. ("y6ym3j"):sub(2, 3):reverse():reverse():reverse() .. "" .. "bi")
end

local function UpdateGlider()
    local HumanoidRootPart = v1.HumanoidRootPart
    local cframe = CurrentCamera.CFrame * CFrame.Angles(0.2, 0, 0)
    local y = math.abs((math.clamp(cframe.lookVector:Dot(Vector3.new(0, 1, 0)), -1, -0.06)))
    local vector = Vector3.new(cframe.lookVector.X, 0, cframe.lookVector.Z)

    v1.Velocity.Velocity = vector * 60 * math.max(0.9, y) + Vector3.new(0, y, 0) * -90
    v1.Gyro.CFrame = CFrame.new(Vector3.new(), cframe.lookVector * 1) * CFrame.Angles(-1.8849555921538759, 0, 0)

    local v6 = fpor2(HumanoidRootPart.Position, Vector3.new(0, -3, 0), HumanoidRootPart.Parent)

    if v6 and not v6:IsDescendantOf(workspace.Vehicles) and tick() - v1.Started > 1 then
        GliderStop()
    end
end

local function RawGlider()
    if v1 then
        print("Already has glider")

        return false
    end

    local Character = LocalPlayer.Character

    if not Character then
        return false
    end

    local Humanoid = Character:FindFirstChild("Humanoid")

    if not Humanoid then
        return false
    end

    local PrimaryPart = Character.PrimaryPart

    if not PrimaryPart or Humanoid.PlatformStand or Humanoid.Sit then
        return false
    end

    Humanoid.PlatformStand = true
    Humanoid:ChangeState(Enum.HumanoidStateType.PlatformStanding)
    v1 = {}
    v1.Type = "Glider"

    local BodyGyro = Instance.new("BodyGyro")

    BodyGyro.MaxTorque = Vector3.new((1/0), (1/0), (1/0))
    BodyGyro.CFrame = CurrentCamera.CFrame * CFrame.Angles(-1.5707963267948966, 0, 0)
    BodyGyro.Parent = PrimaryPart

    local BodyVelocity = Instance.new("BodyVelocity")

    BodyVelocity.MaxForce = Vector3.new(1000000, 1000000, 1000000)
    BodyVelocity.Velocity = Vector3.new(0, -1, 0)
    BodyVelocity.Parent = PrimaryPart
    v1.Gyro = BodyGyro
    v1.Velocity = BodyVelocity
    v1.HumanoidRootPart = PrimaryPart
    v1.Humanoid = Humanoid
    v1.Started = tick()
    v1.Loop = RunService.Heartbeat:Connect(UpdateGlider)

    return true
end

local function RawGliderStop()
    if not v1 or v1.Type ~= "Glider" then
        return false
    end

    v1.Gyro:Destroy()
    v1.Velocity:Destroy()
    v1.Loop:Disconnect()
    v1.Humanoid.PlatformStand = false
    v1.Humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
    v1 = nil
    signal2:Fire()

    return true
end

local function Glider()
    if not RawGlider() then
        return false
    end

    -- decoded: "wwkal6q4"
    Event:FireServer("w" .. ("bk86lakwcnws"):sub(4, 8):reverse():reverse():reverse():reverse():reverse() .. "" .. "q4")
end

function GliderStop()
    if not RawGliderStop() then
        return false
    end

    -- decoded: "gbwzm30s"
    Event:FireServer("g" .. ("i43mzwbhi9i"):sub(3, 7):reverse() .. "" .. "0s")
end

return {
    Init = function(p3)
        local Event2 = p3.Event
        local em2 = p3.em

        Event = Event2
        em = em2

        function em.b4zesv56()
            if not RawParachute() then
                Event:FireServer("jyvqy6bi")
            end
        end

        function em.jyvqy6bi()
            if not v1 or v1.Type ~= "Parachute" then
                return
            end

            v1.Gyro:Destroy()
            v1.Velocity:Destroy()
            v1.Loop:Disconnect()
            v1.Humanoid.PlatformStand = false
            v1 = nil
            signal:Fire()
        end

        function em.wwkal6q4()
            if not RawGlider() then
                -- decoded: "gbwzm30s"
                Event:FireServer("g" .. ("yzbny"):sub(3, 3):reverse() .. "" .. "" .. ("bxzwme"):sub(3, 4):reverse() .. "" .. "m30s")
            end
        end

        function em.gbwzm30s()
            RawGliderStop()
        end

        require(script.Parent.DefaultActions).onJumpPressed:Connect(function()
            if v1 and v1.Type == "Glider" then
                GliderStop()
            end
        end)
    end,
    Parachute = Parachute,
    ParachuteStop = ParachuteStop,
    Glider = Glider,
    GliderStop = GliderStop,
    IsFlying = IsFlying,
    OnParachuteStopped = signal,
    OnGliderStopped = signal2
}
