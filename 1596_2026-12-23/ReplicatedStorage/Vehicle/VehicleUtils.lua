local CollectionService = game:GetService("CollectionService")
local CurrentCamera = workspace.CurrentCamera
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")
local RunService = game:GetService("RunService")
local ServerLoggingUtils

if RunService:IsServer() then
    local ServerStorage = game:GetService("ServerStorage")

    ServerLoggingUtils = require(ServerStorage.Logging.ServerLoggingUtils)
end

local RunUtils = require(ReplicatedStorage.App.RunUtils)
local CharacterUtil = require(ReplicatedStorage.Game.CharacterUtil)
local VehicleCombatData = require(ReplicatedStorage.Game.Garage.VehicleCombatData)
local VehicleData = require(ReplicatedStorage.Game.Garage.VehicleData)
local Roact = require(ReplicatedStorage.Roact)
local Signal = require(ReplicatedStorage.Std.Signal)
local Confirmation = require(ReplicatedStorage.Module.Confirmation)
local VehicleConsts = require(ReplicatedStorage.Vehicle.VehicleConsts)
local VehicleKickflip = require(ReplicatedStorage.Vehicle.VehicleKickflip)
local VehicleSeatPose = require(ReplicatedStorage.Vehicle.VehicleSeatPose)
local Audio = require(ReplicatedStorage.Std.Audio)
local Shockwave = require(ReplicatedStorage.Game.Shockwave)
local v1
local VehicleUtils = {}

VehicleUtils.OnVehicleEntered = Signal.new()
VehicleUtils.OnVehicleExited = Signal.new()
VehicleUtils.OnVehicleJumpExited = Signal.new()
VehicleUtils.LastMPHClient = 0

function VehicleUtils.GetLocalVehiclePacket()
    if RunService:IsStudio() and RunService:IsServer() and RunService:IsClient() then
        return {
            Type = "Chassis",
            Make = "Camaro",
            Model = ReplicatedStorage.Resource.Vehicles:FindFirstChild("Camaro")
        }
    end

    return nil
end

function VehicleUtils.GetLocalVehiclePacketForCustomize()
    local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()

    if not LocalVehiclePacket or RunUtils.isTradeWorld() then
        return {
            Type = "Chassis",
            Make = "Camaro"
        }
    end

    return LocalVehiclePacket
end

function VehicleUtils.Init(p1)
    v1 = require(Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")):GetCameras()
    VehicleSeatPose.startClientApply()
    VehicleUtils.LastVehicleExit = 0
    VehicleUtils.LastVehicleEject = 0
    VehicleUtils.GetLocalVehiclePacket = p1.GetVehiclePacket
    VehicleUtils.Classes = {}
    VehicleUtils.spdBarRatio, VehicleUtils.updateSpdBarRatio = Roact.createBinding(0)
    VehicleUtils._forceUpdateNitroBar = false
    VehicleUtils.nitroState = p1.nitroState

    local em = p1.em
    local Event = p1.Event

    function em.r20c2nyd(lastVehicleEject)
        VehicleUtils.LastVehicleEject = lastVehicleEject
    end

    function VehicleUtils.canLocalLock()
        local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()

        if LocalVehiclePacket
            and not LocalVehiclePacket.Passenger
            and LocalVehiclePacket.Model
            and not LocalVehiclePacket.Model:GetAttribute("DisableLocking") then
            return true
        end

        return false
    end

    function VehicleUtils.toggleLocalLocked()
        local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()

        -- decoded: "kscjv8nq"
        Event:FireServer(
            "k" .. ("z6sn2t"):sub(3, 3):reverse():reverse():reverse() .. "" .. "" .. ("vohjcl"):sub(4, 5):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("s5dsvktr"):sub(5, 5):reverse() .. "" .. "8nq",
            LocalVehiclePacket.Model:GetAttribute("Locked") ~= true
        )
    end

    function VehicleUtils.canLocalEject()
        local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()

        if LocalVehiclePacket
            and not LocalVehiclePacket.Passenger
            and LocalVehiclePacket.Model
            and not LocalVehiclePacket.Model:GetAttribute("DisableEjecting") then
            return true
        end

        return false
    end

    function VehicleUtils.attemptPassengerEject(p2)
        -- decoded: "que50q10"
        Event:FireServer(
            "q" .. ("lyun5z"):sub(3, 3):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("ys4eznp"):sub(4, 4):reverse() .. "" .. "" .. ("zwvq05bqou"):sub(4, 6):reverse() .. "" .. "" .. ("q1u5y"):sub(2, 2):reverse():reverse():reverse():reverse():reverse() .. "" .. "0",
            p2
        )
    end

    function VehicleUtils.attemptBuyMissiles()
        -- decoded: "cibsmyp1"
        Event:FireServer("c" .. "" .. ("j8kobil"):sub(5, 6):reverse():reverse():reverse() .. "" .. "" .. ("agc4msw"):sub(5, 6):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("g3apyh02"):sub(5, 5):reverse():reverse():reverse() .. "" .. "p1")
    end

    local v2 = false

    function VehicleUtils.promptMissileBuy()
        if v2 then
            return
        end

        v2 = true

        local confirmation = Confirmation.new("Buy 10 Explosives for $5,000?")

        confirmation.Maid:GiveTask(confirmation.OnYes:Connect(function()
            VehicleUtils.attemptBuyMissiles()
        end))
        confirmation.Maid:GiveTask(function()
            v2 = false
        end)
    end

    function em.zmxkkjb4(...)
        VehicleUtils.vehicleEffect(...)
    end
end

function VehicleUtils.GetLocalVehicleModel()
    local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()

    if LocalVehiclePacket == nil then
        return false
    end

    return LocalVehiclePacket.Model
end

function VehicleUtils.CleanVehicleModel(instance)
    local Descendants = instance:GetDescendants()

    for i = 1, #Descendants do
        local descendant = Descendants[i]

        if not descendant:IsA("BasePart") and not descendant:IsA("Model") and not descendant:IsA("ValueBase") then
            descendant:Destroy()
        end
    end
end

function VehicleUtils.getHeadlights(p3)
    local headlights = {}
    local Body = p3.Model.Body

    for _, child in ipairs(Body:GetChildren()) do
        if child.Name == "Headlight" then
            table.insert(headlights, (child:FindFirstChildWhichIsA("Light")))
        end
    end

    return headlights
end

function VehicleUtils.setHeadlightsEnabled(instance, enabled)
    local Model = instance:FindFirstChild("Model")

    if not Model then
        return
    end

    local Body = Model:FindFirstChild("Body")

    if not Body then
        return
    end

    for _, child in ipairs(Body:GetChildren()) do
        if child.Name == "Headlight" then
            local Light = child:FindFirstChildWhichIsA("Light")

            if Light.Enabled ~= enabled then
                Light.Enabled = enabled
            end
        end
    end

    local function scanModelForName(instance, name)
        for _, descendant in ipairs(instance:GetDescendants()) do
            if descendant.Name == name then
                local material = enabled and Enum.Material.Neon or Enum.Material.Glass

                if descendant.Material ~= material then
                    descendant.Material = material
                end

                descendant.Reflectance = 0.1

                for _, descendant in descendant:GetDescendants() do
                    if descendant:IsA("Beam") then
                        descendant.Enabled = enabled
                    end
                end
            end
        end
    end

    scanModelForName(Model, "Headlights")

    local Preset = instance:FindFirstChild("Preset")

    if Preset then
        scanModelForName(Preset, "Headlights")
    end
end

function VehicleUtils.setBrakelightsEnabled(vehicle, brakelightsEnabled)
    local Model = vehicle:FindFirstChild("Model")

    if not Model then
        return
    end

    local Body = Model:FindFirstChild("Body")

    if not Body then
        return
    end

    for _, child in ipairs(Body:GetChildren()) do
        if child.Name == "Brakelight" then
            local Light = child:FindFirstChildWhichIsA("Light")

            if Light.Enabled ~= brakelightsEnabled then
                Light.Enabled = brakelightsEnabled
            end
        end
    end

    local Children = Model:GetChildren()

    if vehicle:FindFirstChild("Preset")
        and vehicle.Preset:FindFirstChild("Door")
        and vehicle.Preset.Door:FindFirstChild("Brakelights") then
        table.insert(Children, vehicle.Preset.Door.Brakelights)
    end

    for _, child in ipairs(Children) do
        if child.Name == "Brakelights" then
            local material = brakelightsEnabled and Enum.Material.Neon or Enum.Material.Glass

            if child.Material ~= material then
                child.Material = material
            end

            if math.abs(child.Reflectance - 0.1) > 0.001 then
                child.Reflectance = 0.1
            end

            for _, child in child:GetChildren() do
                if child:IsA("Trail") and child.Enabled ~= brakelightsEnabled then
                    child.Enabled = brakelightsEnabled
                end
            end
        end
    end

    vehicle:SetAttribute("BrakeLightEnabled", brakelightsEnabled)
end

function VehicleUtils.getBrakelightsEnabled(vehicle)
    return vehicle:GetAttribute("BrakeLightEnabled") == true
end

function VehicleUtils.getTireHealth(vehicle)
    return vehicle:GetAttribute(VehicleConsts.TIRE_HEALTH_ATTR_NAME)
end

function VehicleUtils.setTireHealth(vehicle, tireHealth)
    vehicle:SetAttribute(VehicleConsts.TIRE_HEALTH_ATTR_NAME, tireHealth)
end

function VehicleUtils.getTireHealthChangedSignal(vehicle)
    return vehicle:GetAttributeChangedSignal(VehicleConsts.TIRE_HEALTH_ATTR_NAME)
end

function VehicleUtils.setTireMaxHealth(vehicle, tireMaxHealth)
    vehicle:SetAttribute(VehicleConsts.TIRE_MAX_HEALTH_ATTR_NAME, tireMaxHealth)
end

function VehicleUtils.getTireMaxHealth(vehicle)
    return vehicle:GetAttribute(VehicleConsts.TIRE_MAX_HEALTH_ATTR_NAME)
end

function VehicleUtils.getTireMaxHealthChangedSignal(vehicle)
    return vehicle:GetAttributeChangedSignal(VehicleConsts.TIRE_MAX_HEALTH_ATTR_NAME)
end

function VehicleUtils.getVehicleCombatConfig(make)
    assert(type(make) == "string", "Invalid make")

    local Default = VehicleCombatData[make]

    if not Default then
        if RunService:IsServer() then
            ServerLoggingUtils.sendGameAnalyticsError(nil, "Missing combat config data for Make " .. make, "critical")
        end

        Default = VehicleCombatData.Default
    end

    return Default
end

function VehicleUtils.getSeats(parent)
    local seats = {}

    for _, child in ipairs(parent:GetChildren()) do
        if child.Name == "Seat" or child.Name == "Passenger" then
            local Player = child:FindFirstChild("Player")
            local PlayerName = child:FindFirstChild("PlayerName")

            if Player and Player.Value and PlayerName then
                table.insert(seats, {
                    Part = child,
                    Player = Players:FindFirstChild(PlayerName.Value)
                })
            end
        end
    end

    table.sort(seats, function(a, b)
        return a.Player.DisplayName < b.Player.DisplayName
    end)

    return seats
end

function VehicleUtils.prepareCameraSubject(p4, p5, p6)
    local instance

    if p4.Seat and not p4.Seat:FindFirstChild("NoCameraSubject") then
        if p4.Passenger then
            instance = p4.Model:FindFirstChild("CameraPassenger", true)
        end

        if p4.Seat:FindFirstChild("Turret") then
            instance = p4.Model:FindFirstChild("TurretCamera", true)
        end

        if not instance then
            instance = p4.Model:FindFirstChild("Camera", true)
        end
    end

    if instance then
        instance:SetAttribute("VehicleSeatCam", p5 == true)
    end

    local BoundingBox = p4.Model:FindFirstChild("BoundingBox")
    local activeCameraController = v1.activeCameraController

    if activeCameraController and instance and not p6 then
        local Magnitude = BoundingBox.Size.Magnitude

        activeCameraController:SetCameraToSubjectDistance(Magnitude)
        CurrentCamera.CFrame = instance.CFrame * CFrame.Angles(-0.3141592653589793, 0, 0) * CFrame.new(0, 0, Magnitude)
    elseif p6 then
        local Magnitude = BoundingBox.Size.Magnitude

        return instance, (CFrame.Angles(-0.3141592653589793, 0, 0) * CFrame.new(0, 0, Magnitude)).Position, Magnitude
    end

    return instance
end

function VehicleUtils.getParentModel(current)
    while not CollectionService:HasTag(current, "Vehicle") do
        current = current.Parent

        if not current then
            return
        end
    end

    return current
end

function VehicleUtils.getVehicleMakeFromModel(model)
    assert(CollectionService:HasTag(model, "Vehicle"), "Model is not a vehicle")

    return model.Name
end

function VehicleUtils.getVehicleDataForMake(make)
    for _, value in ipairs(VehicleData) do
        if value.Make == make then
            return value
        end
    end

    error("Invalid make: " .. make)
end

function VehicleUtils.fixNetworkingCharacters()
    local Falling = require(ReplicatedStorage.Game.Falling)
    local Paraglide = require(ReplicatedStorage.Game.Paraglide)

    task.delay(2, function()
        local Character = Players.LocalPlayer.Character

        if Character
            and (Falling.IsSkydiving()
                or Paraglide.IsFlying()
                or Character.Humanoid:GetState() == Enum.HumanoidStateType.Freefall) then
            local y = Character.Humanoid.HipHeight + Character.HumanoidRootPart.Size.Y / 2
            local Velocity = Character.HumanoidRootPart.Velocity

            Character.Humanoid.JumpPower = 0

            local Part = Instance.new("Part")

            Part.Name = "NetworkFixPart1"
            Part.Transparency = 1
            Part.Size = Vector3.new(3, 0.1, 3)
            Part.Anchored = true
            Part.CFrame = Character.HumanoidRootPart.CFrame - Vector3.new(0, y, 0)
            Part.Parent = workspace
            Character.Humanoid:ChangeState(Enum.HumanoidStateType.Running)
            task.delay(0.01, function()
                Part:Destroy()
                Character.HumanoidRootPart.Velocity = Velocity

                if Paraglide.IsFlying() then
                    Character.Humanoid.PlatformStand = true
                    Character.Humanoid:ChangeState(Enum.HumanoidStateType.PlatformStanding)
                end

                task.wait(0.1)
                Character.Humanoid.JumpPower = StarterPlayer.CharacterJumpPower
            end)
        end
    end)
end

function VehicleUtils.vehicleEffect(p7, model, ...)
    if p7 == "Kickflip" and model and model.Parent then
        VehicleUtils.vehicleEffect("Jump", model)
        VehicleKickflip.observe(model, ...)
    elseif p7 == "Jump" and model and model.Parent then
        local JumpEffect = model:FindFirstChild("JumpEffect", true)
        local BlastEffect = model:FindFirstChild("BlastEffect", true)
        local Engine = model:FindFirstChild("Engine")

        if BlastEffect then
            BlastEffect:Emit(5)
        end

        if JumpEffect then
            JumpEffect.Enabled = true
            task.delay(1, function()
                JumpEffect.Enabled = false
            end)
        end

        if Engine then
            Audio.ObjectLocal(Engine, 130019374714708, {
                Volume = 0.5
            })
        end
    elseif p7 == "Nuke" and model and model.Parent and model.PrimaryPart then
        local t1 = {
            Duration = 12,
            MaxRadius = 6400,
            Power = 80
        }

        Shockwave.new(model.PrimaryPart.Position, t1).OnPastLocalPlayer:Connect(function()
            local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()

            if LocalVehiclePacket ~= nil then
                if LocalVehiclePacket.Make == "AdminNuke" and not LocalVehiclePacket.Passenger then
                    VehicleUtils.Classes.Chassis.runAction(true)
                else
                    CharacterUtil.OnJump()
                    task.wait(0.1)
                end
            end
        end)
    end
end

return VehicleUtils
