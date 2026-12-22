local LocalPlayer = game:GetService("Players").LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunUtils = require(ReplicatedStorage.App.RunUtils)
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local Default = require(script.Parent.Default)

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
    local Part = Instance.new("Part")

    Part.Anchored = true
    Part.CanCollide = false
    Part.Transparency = 1

    local Front = Model.Model.Front
    local Sound = Instance.new("Sound")

    Sound.SoundId = "rbxassetid://" .. tostring(690528575)
    Sound.Volume = 0.25
    Sound.RollOffMaxDistance = 768
    Sound.RollOffMinDistance = 16
    Sound.RollOffMode = Enum.RollOffMode.InverseTapered
    Sound.Parent = Front
    Sound.EmitterSize = 50
    Sound.Volume = 0.45

    local BackBogey = Model.BackBogey
    local Sound2 = Instance.new("Sound")

    Sound2.SoundId = "rbxassetid://" .. tostring(10563947644)
    Sound2.Volume = 0.25
    Sound2.RollOffMaxDistance = 768
    Sound2.RollOffMinDistance = 16
    Sound2.RollOffMode = Enum.RollOffMode.InverseTapered
    Sound2.Parent = BackBogey
    Sound2.Looped = true
    Sound2:Play()

    local Sound3 = Instance.new("Sound")

    Sound3.SoundId = "rbxassetid://" .. tostring(10563992041)
    Sound3.Volume = 0.25
    Sound3.RollOffMaxDistance = 768
    Sound3.RollOffMinDistance = 16
    Sound3.RollOffMode = Enum.RollOffMode.InverseTapered
    Sound3.Parent = Part
    Sound3.Looped = true
    Sound3:Play()
    p2.SoundPart = Part
    p2.SoundHorn = Sound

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
                if VehicleUtils.GetLocalVehicleModel() ~= current.Parent then
                    return
                end

                ReplicatedStorage:FindFirstChild("HitByTrainRemote"):FireServer()
            end
        end

        local Parent = hit.Parent

        if Parent == LocalPlayer.Character then
            local Humanoid = Parent:FindFirstChild("Humanoid")

            if Humanoid and Humanoid.Health > 1 then
                -- decoded: "l5as3lze"
                remote:FireServer(
                    "l" .. ("cp1a5rs"):sub(4, 5):reverse():reverse():reverse() .. "" .. "" .. ("e0yal3smyd5"):sub(5, 7):reverse():reverse():reverse() .. "" .. "ze",
                    100,
                    "Train"
                )
                lastTime = now
            end
        end
    end)
    p2.LastHorn = 0
    p2.HornWait = 0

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

    if now - p3.LastHorn > p3.HornWait then
        p3.LastHorn = now
        p3.HornWait = math.random() > 0.9 and 4 + math.random() * 2 or math.random() * 20 + 40
        p3.SoundHorn:Play()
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
    UpdateSound(p5, p6)

    return Default.MoveCar(p5, p6, p7, p8)
end

return {
    MakeCar = MakeCar,
    MoveCar = MoveCar,
    DestroyCar = function(p9)
        p9.SoundPart:Destroy()
        p9.SoundHorn:Destroy()

        return Default.DestroyCar(p9)
    end
}
