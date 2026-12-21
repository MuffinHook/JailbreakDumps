local LocalPlayer = game:GetService("Players").LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Joint = require(ReplicatedStorage.Std.Joint)
local Default = require(script.Parent.Default)
local CollectionService = game:GetService("CollectionService")
local RunUtils = require(ReplicatedStorage.App.RunUtils)

local function MakeSound(parent, p1)
    local Sound = Instance.new("Sound")

    Sound.SoundId = "rbxassetid://" .. tostring(p1)
    Sound.Volume = 0.25
    Sound.RollOffMaxDistance = 768
    Sound.RollOffMinDistance = 16
    Sound.RollOffMode = Enum.RollOffMode.InverseTapered
    Sound.Parent = parent

    return Sound
end

local function MakeCar(p2, remote)
    local Model = p2.Model

    CollectionService:AddTag(Model.Model.TrainPassenger, "RobberyMarker")

    local Base = p2.Base
    local wheels = {}

    for _, child in next, Model.SteamWheels:GetChildren() do
        local wheel = Joint.CustomMotor(child, Base, CFrame.new(), Base.CFrame:toObjectSpace(child.CFrame))

        child.Anchored = false
        table.insert(wheels, wheel)
    end

    p2.Wheels = wheels

    local WheelLink = Model.WheelLink
    local wheelLinkMotor = Joint.Motor(WheelLink, Base, WheelLink.CFrame:ToObjectSpace(Base.CFrame))

    WheelLink.Anchored = false
    p2.WheelLinkMotor = wheelLinkMotor

    local Part = Instance.new("Part")

    Part.Anchored = true
    Part.CanCollide = false
    Part.Transparency = 1
    Part.Parent = workspace

    local Bell = Model.Model.Bell
    local Sound = Instance.new("Sound")

    Sound.SoundId = "rbxassetid://" .. tostring(988440047)
    Sound.Volume = 0.25
    Sound.RollOffMaxDistance = 768
    Sound.RollOffMinDistance = 16
    Sound.RollOffMode = Enum.RollOffMode.InverseTapered
    Sound.Parent = Bell
    Sound.EmitterSize = 50
    Sound.Volume = 0.4

    local Bell2 = Model.Model.Bell
    local Sound2 = Instance.new("Sound")

    Sound2.SoundId = "rbxassetid://" .. tostring(2801432206)
    Sound2.Volume = 0.25
    Sound2.RollOffMaxDistance = 768
    Sound2.RollOffMinDistance = 16
    Sound2.RollOffMode = Enum.RollOffMode.InverseTapered
    Sound2.Parent = Bell2
    Sound2.EmitterSize = 250
    Sound2.Volume = 0.5

    local BackBogey = Model.BackBogey
    local Sound3 = Instance.new("Sound")

    Sound3.SoundId = "rbxassetid://" .. tostring(10574713204)
    Sound3.Volume = 0.25
    Sound3.RollOffMaxDistance = 768
    Sound3.RollOffMinDistance = 16
    Sound3.RollOffMode = Enum.RollOffMode.InverseTapered
    Sound3.Parent = BackBogey
    Sound3.PlaybackSpeed = 1
    Sound3.Volume = 0.15
    Sound3.EmitterSize = 10
    Sound3.Looped = true
    Sound3:Play()
    p2.SoundChugga = Sound3

    local Sound4 = Instance.new("Sound")

    Sound4.SoundId = "rbxassetid://" .. tostring(10563992041)
    Sound4.Volume = 0.25
    Sound4.RollOffMaxDistance = 768
    Sound4.RollOffMinDistance = 16
    Sound4.RollOffMode = Enum.RollOffMode.InverseTapered
    Sound4.Parent = Part
    Sound4.Looped = true
    Sound4.Volume = 0.25
    Sound4:Play()
    p2.SoundPart = Part
    p2.SoundBell = Sound
    p2.SoundWhistle = Sound2

    local lastTime = tick()

    Model.Model.Front.Touched:connect(function(hit)
        if RunUtils.isStudio() then
            return
        end

        local now = tick()

        if now - lastTime < 0.1 then
            return
        end

        local Vehicles = workspace:FindFirstChild("Vehicles")

        if Vehicles and hit:IsDescendantOf(Vehicles) then
            local current = hit

            repeat
                current = current.Parent
            until current.Parent == Vehicles or current == Vehicles

            if current.Parent == Vehicles then
                ReplicatedStorage:FindFirstChild("HitByTrainRemote"):FireServer()
            end
        end

        local Parent = hit.Parent

        if Parent == LocalPlayer.Character then
            local Humanoid = Parent:FindFirstChild("Humanoid")

            if Humanoid and Humanoid.Health > 1 then
                -- decoded: "ko2maboo"
                remote:FireServer(
                    "k" .. ("j8r92oxlo"):sub(5, 6):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("kyfmnwk"):sub(4, 4):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("snagq"):sub(3, 3):reverse():reverse():reverse() .. "" .. "" .. ("ilobw"):sub(3, 4):reverse() .. "" .. "o",
                    100,
                    "Train"
                )
                lastTime = now
            end
        end
    end)
    p2.LastHorn = 0
    p2.HornWait = 0
    p2.LastBell = 0
    p2.LastBellSpeed = 0

    return Default.MakeCar(p2)
end

local function UpdateSound(p3, p4)
    local Character = LocalPlayer.Character

    if not Character then
        return false
    end

    local Humanoid = Character:FindFirstChild("Humanoid")

    if not Humanoid then
        return false
    end

    local RootPart = Humanoid.RootPart

    if not RootPart then
        return false
    end

    local RootPartPosition = RootPart.Position
    local now = tick()

    if now - p3.LastBell > 5 and math.abs(p4.Speed - p3.LastBellSpeed) > 30 then
        p3.LastBell = now
        p3.LastBellSpeed = p4.Speed
        p3.SoundBell:Play()
    end

    if now - p3.LastHorn > p3.HornWait then
        p3.LastHorn = now
        p3.HornWait = math.random() > 0.9 and 4 + math.random() * 2 or math.random() * 20 + 40
        p3.SoundWhistle:Play()
    end

    local n1 = 500
    local Position2
    local current = n1
    local v1

    for i = 1, #p4.Cars do
        local car = p4.Cars[i]

        if car.Loaded then
            local BasePosition = car.Model.Base.Position
            local distance = (RootPartPosition - BasePosition).Magnitude

            if distance < n1 then
                current = n1
                v1 = Position2
                n1 = distance
                Position2 = BasePosition
            elseif distance < current then
                current = distance
                v1 = BasePosition
            end
        end
    end

    local SoundPart = p3.SoundPart

    if not (v1 and Position2) then
        if SoundPart.Parent == workspace then
            SoundPart.Parent = nil
        end

        return false
    end

    if SoundPart.Parent ~= workspace then
        SoundPart.Parent = workspace
    end

    local v2 = (Position2 + v1) / 2
    local alpha = if (v2 - SoundPart.Position).Magnitude > 200 then 0.2 else 0.05

    SoundPart.CFrame = SoundPart.CFrame:Lerp(CFrame.new(v2), alpha)
end

local function MoveCar(p5, p6, p7, p8)
    local v3 = p6.Speed * p7
    local RightVector = p5.Base.CFrame.RightVector

    for _, wheel in next, p5.Wheels do
        local v7 = math.sign((wheel.Part0.CFrame.RightVector:Dot(RightVector)))

        wheel.C0 *= CFrame.Angles(v7 * v3 / 3.368, 0, 0)
    end

    local v4 = v3 / 2

    p5._wheelLinkAngle = (p5._wheelLinkAngle or 0) + v4

    local v5 = math.cos(p5._wheelLinkAngle) * 2
    local v6 = math.sin(p5._wheelLinkAngle) * 2

    p5.WheelLinkMotor.C1 = CFrame.new(0, v6, v5)
    UpdateSound(p5, p6)

    return Default.MoveCar(p5, p6, p7, p8)
end

return {
    MakeCar = MakeCar,
    MoveCar = MoveCar,
    DestroyCar = function(p9)
        p9.SoundPart:Destroy()
        p9.SoundBell:Destroy()
        p9.SoundWhistle:Destroy()
        p9.SoundChugga:Destroy()

        return Default.DestroyCar(p9)
    end
}
