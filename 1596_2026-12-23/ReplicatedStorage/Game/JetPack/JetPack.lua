local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local PlayerModule
local CurrentCamera = workspace.CurrentCamera
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local JetPackUtil = require(ReplicatedStorage.Game.JetPack.JetPackUtil)
local Paraglide = require(ReplicatedStorage.Game.Paraglide)
local Audio = require(ReplicatedStorage.Std.Audio)
local Time = require(ReplicatedStorage.Module.Time)
local RayCast = require(ReplicatedStorage.Module.RayCast)
local Spring = require(ReplicatedStorage.Std.Spring)
local Signal = require(ReplicatedStorage.Std.Signal)
local Region = require(ReplicatedStorage.Std.Region)
local RegionUtils = require(ReplicatedStorage.Std.Region.RegionUtils)
local DefaultActions = require(ReplicatedStorage.Game.DefaultActions)
local AccelTween = require(ReplicatedStorage.Std.AccelTween)
local Interval = require(ReplicatedStorage.Std.Interval)
local VehicleUtils2 = require(ReplicatedStorage.Vehicle.VehicleUtils)
local JetPackGui = require(script.Parent.JetPackGui)
local Falling, Event

local function SetHumanoidEnabled(humanoid, enabled)
    for _, enumItem in next, Enum.HumanoidStateType:GetEnumItems() do
        if enumItem ~= Enum.HumanoidStateType.Dead
            and enumItem ~= Enum.HumanoidStateType.None
            and enumItem ~= Enum.HumanoidStateType.Jumping then
            humanoid:SetStateEnabled(enumItem, enabled)
        end
    end
end

local t1 = {}
local v1 = false
local signal = {}

signal.OnEquipped = nil

local abs = math.abs
local t2 = {}

t2.LocalMaxFuel = 15
t2.LocalFuel = 15
t2.LocalFuelType = "Standard"

local packets = {}
local connection, connection2
local v2 = false

local function StopThreads()
    assert(v2 == true)
    connection:Disconnect()
    connection = nil
    connection2:Disconnect()
    connection2 = nil
    v2 = false
end

local function CheckThreads()
    if v2 == false then
        return true
    end

    if #packets ~= 0 then
        return false
    end

    assert(v2 == true)
    connection:Disconnect()
    connection = nil
    connection2:Disconnect()
    connection2 = nil
    v2 = false

    return true
end

local function Stepped(_, dt)
    local v3

    if v2 == false then
        v3 = true
    elseif #packets == 0 then
        assert(v2 == true)
        connection:Disconnect()
        connection = nil
        connection2:Disconnect()
        connection2 = nil
        v2 = false
        v3 = true
    else
        v3 = false
    end

    if v3 then
        return false
    end

    for i = #packets, 1, -1 do
        t2.Stepped(packets[i], dt)
    end
end

local function Heartbeat(dt)
    local v4

    if v2 == false then
        v4 = true
    elseif #packets == 0 then
        assert(v2 == true)
        connection:Disconnect()
        connection = nil
        connection2:Disconnect()
        connection2 = nil
        v2 = false
        v4 = true
    else
        v4 = false
    end

    if v4 then
        return false
    end

    for i = #packets, 1, -1 do
        t2.Heartbeat(packets[i], dt)
    end
end

local function StartThreads()
    assert(v2 == false)
    v2 = true
    connection2 = RunService.Stepped:Connect(Stepped)
    connection = RunService.Heartbeat:Connect(Heartbeat)
end

local function AddPacket(packet)
    table.insert(packets, packet)

    if #packets == 1 then
        assert(v2 == false)
        v2 = true
        connection2 = RunService.Stepped:Connect(Stepped)
        connection = RunService.Heartbeat:Connect(Heartbeat)
    end
end

local function GetPacketByPlayer(player)
    for i = #packets, 1, -1 do
        local packet = packets[i]

        if packet.Player == player then
            return packet, i
        end
    end

    return nil
end

function t2.Equip(player, p2)
    if Paraglide.IsFlying() == true then
        Paraglide.ParachuteStop()
    end

    assert(player, "Player is nil")

    local Character = player.Character

    assert(Character, "Character is nil")

    local Humanoid = Character:FindFirstChild("Humanoid")

    if not Humanoid or Humanoid.Health <= 0 then
        return nil
    end

    local RootPart = Humanoid.RootPart

    if not RootPart then
        return nil
    end

    local packet = {}

    packet.Player = player
    packet.Character = Character
    packet.Humanoid = Humanoid
    packet.RootPart = RootPart
    packet.Model = Character.JetPack
    packet.IsThrusting = false
    packet.EquippedAt = tick()
    packet.SoundThrust = Audio.ObjectLocal(RootPart, 9058734199, {
        Looped = true,
        Volume = 0
    })
    packet.SoundThrustVolumeTarget = 0.3
    Audio.ObjectLocal(RootPart, 1386598740, {
        TimePosition = 0.5,
        Volume = 0.1
    })

    if player == LocalPlayer then
        t2.EquipLocal(packet)
    else
        assert(p2)

        local fuel = JetPackUtil.Fuel[p2]

        assert(fuel)
    end

    table.insert(packets, packet)

    if #packets == 1 then
        assert(v2 == false)
        v2 = true
        connection2 = RunService.Stepped:Connect(Stepped)
        connection = RunService.Heartbeat:Connect(Heartbeat)
    end

    if player == LocalPlayer then
        -- decoded: "iv2igd62"
        Event:FireServer("i" .. ("zb4gi2vmccm"):sub(4, 7):reverse() .. "" .. "" .. ("jr6di1c"):sub(3, 4):reverse() .. "" .. "2")
    end

    return packet
end

function t2.UpdateFuel()
    JetPackGui.UpdateFuel(t2.LocalFuel, t2.LocalMaxFuel)

    for _, child in LocalPlayer.Character:GetChildren() do
        if child:IsA("Model") and child:GetAttribute("IsJetPack") == true then
            local FuelBar = child:FindFirstChild("FuelBar")
            local count = #FuelBar:GetChildren()
            local v5 = math.ceil(count * t2.LocalFuel / t2.LocalMaxFuel - 0.001)

            for i = 1, count do
                if i <= v5 then
                    FuelBar[i].Color = Color3.fromRGB(78, 109, 130)
                    FuelBar[i].Material = Enum.Material.Neon
                else
                    FuelBar[i].Color = Color3.fromRGB(42, 56, 66)
                    FuelBar[i].Material = Enum.Material.SmoothPlastic
                end
            end
        end
    end
end

function t2.EquipLocal(packet)
    local Humanoid = packet.Humanoid
    local Animator = Humanoid:FindFirstChildOfClass("Animator")

    SetHumanoidEnabled(Humanoid, false)
    Humanoid:ChangeState(Enum.HumanoidStateType.Flying)
    task.delay(0.1, function()
        local LocalPlayer = Players.LocalPlayer
        local packet

        for i = #packets, 1, -1 do
            local packet2 = packets[i]

            if packet2.Player == LocalPlayer then
                packet = packet2
                break
            end
        end

        if packet then
            for _, playingAnimationTrack in Animator:GetPlayingAnimationTracks() do
                playingAnimationTrack:Stop(0.1)
            end
        end
    end)

    local RootPart = packet.RootPart

    packet.MovingSpring = Spring.new(0, 0, 0.8, 10)

    local BodyVelocity = Instance.new("BodyVelocity")

    BodyVelocity.MaxForce = Vector3.new(100000, 100000, 100000)
    BodyVelocity.Velocity = RootPart.Velocity
    BodyVelocity.Parent = RootPart
    packet.BodyVelocity = BodyVelocity

    local BodyGyro = Instance.new("BodyGyro")

    BodyGyro.MaxTorque = Vector3.new(1000000, 1000000, 1000000)
    BodyGyro.D = 100
    BodyGyro.P = 500
    BodyGyro.Parent = RootPart
    packet.BodyGyro = BodyGyro

    local clone = ReplicatedStorage.Resource.JetPack.GroundSmoke:Clone()

    clone.Parent = workspace
    packet.GroundSmokeLeft = clone

    local clone2 = ReplicatedStorage.Resource.JetPack.GroundSmoke:Clone()

    clone2.Parent = workspace
    packet.GroundSmokeRight = clone2
    packet.GroundSmokeLastEmit = tick()
    packet.ConnAnimationPlayed = Humanoid.AnimationPlayed:Connect(function(track)
        track:Stop()
    end)

    local v6 = JetPackUtil.Fuel[t2.LocalFuelType]

    assert(v6)
    packet.LeanAngle = v6.LeanAngle
    assert(t2.LocalFuel)
    assert(t2.LocalMaxFuel)
    t2.UpdateFuel()
    signal.OnEquipped:Fire()
end

function t2.Unequip(player)
    local packet, v7

    for i = #packets, 1, -1 do
        local packet2 = packets[i]

        if packet2.Player == player then
            packet = packet2
            v7 = i
            break
        end
    end

    if not packet then
        return nil
    end

    assert(packet)

    if packet.IsThrusting then
        t2.StopThrust(player)
    end

    table.remove(packets, v7)
    packet.SoundThrust:Destroy()
    packet.SoundThrust = nil
    t2.SetThrustVisual(packet, 0)

    if player == LocalPlayer then
        t2.UnequipLocal(packet)
    end

    if player == LocalPlayer then
        -- decoded: "i6xa9ral"
        Event:FireServer("i" .. ("m3ax6ul"):sub(3, 5):reverse() .. "" .. "9ral")
    end

    return nil
end

function t2.UnequipLocal(packet)
    local Humanoid = packet.Humanoid
    local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()

    if not LocalVehiclePacket or LocalVehiclePacket.Make ~= "Volt" then
        SetHumanoidEnabled(Humanoid, true)
    end

    Humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
    packet.BodyGyro:Destroy()
    packet.BodyGyro = nil
    packet.BodyVelocity:Destroy()
    packet.BodyVelocity = nil
    packet.ConnAnimationPlayed:Disconnect()
    packet.ConnAnimationPlayed = nil
end

function t2.UpdateJoints(packet, p3)
    local Character = packet.Character

    if not Character:IsDescendantOf(workspace) then
        t2.Unequip(packet.Player)
    end

    local Neck = Character.Head:FindFirstChild("Neck")

    if not Neck then
        t2.Unequip(packet.Player)

        return false
    end

    local RightShoulder = Character.RightUpperArm.RightShoulder
    local LeftShoulder = Character.LeftUpperArm.LeftShoulder
    local RightElbow = Character.RightLowerArm.RightElbow
    local LeftElbow = Character.LeftLowerArm.LeftElbow
    local RightHip = Character.RightUpperLeg.RightHip
    local LeftHip = Character.LeftUpperLeg.LeftHip
    local RightKnee = Character.RightLowerLeg.RightKnee
    local LeftKnee = Character.LeftLowerLeg.LeftKnee
    local v8 = packet.RootPart.CFrame:ToOrientation()

    Neck.Transform = CFrame.Angles(-v8 * 0.7, 0, 0)
    RightElbow.Transform = CFrame.Angles(1.2566370614359172, 0, -0.37699111843077515)
    LeftElbow.Transform = CFrame.Angles(1.2566370614359172, 0, 0.37699111843077515)
    RightShoulder.Transform = CFrame.Angles(0.3141592653589793, 0, 0)
    LeftShoulder.Transform = CFrame.Angles(0.3141592653589793, 0, 0)
    RightHip.Transform = CFrame.Angles(3.141592653589793 * p3 * 0.15, 0, 0.05 + p3 * 0.1)
    LeftHip.Transform = CFrame.Angles(3.141592653589793 * p3 * 0.15, 0, -0.05 + p3 * -0.1)
    RightKnee.Transform = CFrame.Angles(3.141592653589793 * p3 * -0.3, 0, 0)
    LeftKnee.Transform = CFrame.Angles(3.141592653589793 * p3 * -0.3, 0, 0)
end

function t2.Stepped(packet, dt)
    local Humanoid = packet.Humanoid

    if Humanoid.Health <= 0 or not Humanoid:IsDescendantOf(workspace) then
        t2.Unequip(packet.Player)
    elseif packet.Player == LocalPlayer then
        t2.SteppedLocal(packet, dt)
    else
        local v9 = math.clamp(packet.RootPart.Velocity.Magnitude / 20, 0, 1)

        t2.UpdateJoints(packet, v9)
    end
end

function t2.SteppedLocal(packet, _)
    local v10 = packet.MovingSpring:Update() * 0.5 + 0.5

    t2.UpdateJoints(packet, v10)

    for _, value in ipairs(t1) do
        value.Region:Update({ LocalPlayer })
    end
end

function t2.Heartbeat(packet, dt)
    local Humanoid = packet.Humanoid

    if Humanoid.Health <= 0 or not Humanoid:IsDescendantOf(workspace) then
        t2.Unequip(packet.Player)
    else
        packet.SoundThrust.Volume = packet.SoundThrust.Volume + (packet.SoundThrustVolumeTarget - packet.SoundThrust.Volume) * 0.1

        if packet.Player == LocalPlayer then
            t2.HeartbeatLocal(packet, dt)
        end
    end
end

local accelTween = AccelTween.new(80)

function t2.HeartbeatLocal(packet, dt)
    local now = tick()
    local MoveVector = PlayerModule:GetControls():GetMoveVector()
    local _, _, _, _, r01, r02, _, r11, r12, _, r21, r22 = CurrentCamera.CFrame:GetComponents()
    local cframe = CFrame.new(
        0,
        0,
        0,
        -r21 * r12 + r11 * r22,
        0,
        r02,
        r21 * r02 - r01 * r22,
        1,
        r12,
        -r11 * r02 + r01 * r12,
        0,
        r22
    )
    local Humanoid = packet.Humanoid
    local RootPart = Humanoid.RootPart
    local v11 = MoveVector.Magnitude > 0.001

    if v11 then
        packet.LastCF = cframe * CFrame.new(Vector3.new(), MoveVector)
    end

    packet.MovingSpring:SetTarget(if v11 and packet.IsThrusting then 1 else 0)

    local BodyGyro = packet.BodyGyro

    if packet.LastCF then
        local RootPartPosition = RootPart.Position
        local LastCF = packet.LastCF
        local LeanAngle = v11 and packet.IsThrusting and packet.LeanAngle or 0

        BodyGyro.CFrame = LastCF * CFrame.Angles(LeanAngle, 0, 0) + Vector3.new(
            RootPartPosition.x,
            RootPartPosition.y,
            RootPartPosition.z
        )
    end

    local BodyVelocity = packet.BodyVelocity
    local Velocity = RootPart.Velocity
    local n1 = 100
    local n2 = 1

    if packet.IsThrusting then
        n1 = 200

        if os.clock() - packet.ThrustingBornAt > 1 then
            n1 = 450
        else
            n2 *= 3
        end
    end

    if accelTween.t ~= n1 then
        if accelTween.t < 200 or n1 < accelTween.t then
            accelTween.pt = n1
        else
            accelTween.t = n1
        end
    end

    local vector = Vector3.new(
        n2 * -4 * 0.5 * Velocity.x * abs(Velocity.x),
        -6 * Velocity.y * abs(Velocity.y),
        n2 * -4 * 0.5 * Velocity.z * abs(Velocity.z)
    )
    local v12 = RootPart.CFrame.UpVector * (14 * accelTween.p)

    Velocity += (Vector3.new(0, -2746.8, 0) + vector + v12) / 14 * dt
    BodyVelocity.Velocity = Velocity

    local hit, position = RayCast.RayIgnoreNonCollide(
        RootPart.Position,
        Vector3.new(0, -1, 0),
        20,
        LocalPlayer.Character
    )

    if hit ~= nil and packet.IsThrusting and now - packet.GroundSmokeLastEmit > 0.05 and packet.LastCF then
        packet.GroundSmokeRight.CFrame = CFrame.new(position.x, position.y + 1, position.z) + packet.LastCF * Vector3.new(2, 0, 0)
        packet.GroundSmokeRight.LandingSmoke:Emit(1)
        packet.GroundSmokeLeft.CFrame = CFrame.new(position.x, position.y + 1, position.z) + packet.LastCF * Vector3.new(-2, 0, 0)
        packet.GroundSmokeLeft.LandingSmoke:Emit(1)
        packet.GroundSmokeLastEmit = now
    end

    if now - packet.EquippedAt > 0.1 and not packet.IsThrusting and RayCast.RayIgnoreNonCollide(
        RootPart.Position,
        Vector3.new(0, -1, 0),
        Humanoid.HipHeight + RootPart.Size.Y * 0.5 + 0.5,
        LocalPlayer.Character
    ) then
        t2.Unequip(LocalPlayer)
    end

    t2.LocalFuel -= dt * (if packet.IsThrusting then 1 else 0.3333333333333333)

    if t2.LocalFuel < 0 then
        t2.LocalFuel = 0
        t2.Unequip(packet.Player)
    end

    t2.UpdateFuel()

    if VehicleUtils.GetLocalVehiclePacket() ~= nil then
        t2.Unequip(packet.Player)
    end
end

function t2.SetThrustVisual(packet, thrustVisual)
    local v13 = thrustVisual > 0.001
    local enabled = thrustVisual > 0.5
    local Model = packet.Model

    if Model and Model.Parent then
        for _, descendant in Model.Body:GetDescendants() do
            if descendant:IsA("ParticleEmitter") then
                if descendant.Name == "Flamethrower" then
                    descendant.Enabled = enabled
                else
                    descendant.Enabled = v13
                end
            end
        end
    end
end

function t2.StartThrust(player)
    assert(player)

    local packet

    for i = #packets, 1, -1 do
        local packet2 = packets[i]

        if packet2.Player == player then
            packet = packet2
            break
        end
    end

    if not packet then
        return
    end

    assert(packet.IsThrusting == false)
    packet.IsThrusting = true
    packet.ThrustingBornAt = os.clock()

    local Humanoid = packet.Humanoid
    local RootPart = Humanoid.RootPart
    local HumanoidParent = Humanoid.Parent
    local v14 = Humanoid.HipHeight + RootPart.Size.Y * 0.5
    local raycastParams = RaycastParams.new()

    raycastParams.FilterDescendantsInstances = { HumanoidParent }
    raycastParams.RespectCanCollide = true
    raycastParams.IgnoreWater = true

    if not workspace:Raycast(RootPart.Position, Vector3.new(0, -(v14 + 16), 0), raycastParams) then
        packet.ThrustingBornAt -= 2
    end

    packet.SoundThrustVolumeTarget = 0.3
    t2.SetThrustVisual(packet, 1)

    if player == LocalPlayer then
        -- decoded: "i9j5uaxo"
        Event:FireServer("i" .. ("jj9en"):sub(2, 3):reverse() .. "" .. "" .. ("t8su5q6"):sub(4, 5):reverse() .. "" .. "" .. ("oq5oxak0"):sub(5, 6):reverse():reverse():reverse() .. "" .. "o")
    end
end

function t2.StopThrust(player)
    assert(player)

    local packet

    for i = #packets, 1, -1 do
        local packet2 = packets[i]

        if packet2.Player == player then
            packet = packet2
            break
        end
    end

    if not packet then
        return
    end

    assert(packet.IsThrusting == true)
    packet.IsThrusting = false
    packet.SoundThrustVolumeTarget = 0.05
    t2.SetThrustVisual(packet, 0.3)

    if player ~= LocalPlayer then
    end

    if player == LocalPlayer then
        -- decoded: "epkkg9ae"
        Event:FireServer("e" .. ("rz02pyfqz"):sub(5, 5):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("ekkw6ro"):sub(2, 3):reverse() .. "" .. "" .. ("d0e9gnmlw"):sub(5, 5):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("obi9y"):sub(4, 4):reverse() .. "" .. "ae")
    end
end

local function IsFlying()
    local packet

    for i = #packets, 1, -1 do
        local packet2 = packets[i]

        if packet2.Player == LocalPlayer then
            packet = packet2
            break
        end
    end

    return packet ~= nil
end

local function IsThrusting()
    local packet

    for i = #packets, 1, -1 do
        local packet2 = packets[i]

        if packet2.Player == LocalPlayer then
            packet = packet2
            break
        end
    end

    return packet ~= nil and packet.IsThrusting == true
end

local lastTime = 0

local function OnJump()
    if Falling.IsRagdolling() then
        return
    end

    local now = tick()

    for _, value in ipairs(t1) do
        value.Region:Update({ LocalPlayer })
    end

    local packet

    for i = #packets, 1, -1 do
        local packet2 = packets[i]

        if packet2.Player == LocalPlayer then
            packet = packet2
            break
        end
    end

    if now - lastTime < 0.22 then
        if packet == nil then
            if v1 == false then
                packet = t2.Equip(LocalPlayer)
            end
        else
            packet = t2.Unequip(LocalPlayer)
        end
    end

    if packet ~= nil then
        local NowSync = Time.GetNowSync()

        if v1 == false and NowSync - VehicleUtils.LastVehicleEject > 10 then
            t2.StartThrust(LocalPlayer)
        end
    end

    lastTime = now
end

local function jumpPressed()
    OnJump()
end

local function jumpReleased()
    local packet

    for i = #packets, 1, -1 do
        local packet2 = packets[i]

        if packet2.Player == LocalPlayer then
            packet = packet2
            break
        end
    end

    if packet ~= nil and packet.IsThrusting == true then
        t2.StopThrust(LocalPlayer)
    end
end

local function Stunned()
    local packet

    for i = #packets, 1, -1 do
        local packet2 = packets[i]

        if packet2.Player == LocalPlayer then
            packet = packet2
            break
        end
    end

    if packet == nil then
        return
    end

    t2.LocalFuel = math.max(0, t2.LocalFuel - 5)
    t2.UpdateFuel()
end

return {
    Init = function(p5)
        Falling = require(ReplicatedStorage.Game.Falling)
        PlayerModule = require(LocalPlayer.PlayerScripts:WaitForChild("PlayerModule"))
        signal.OnEquipped = Signal.new()
        JetPackGui.Init()
        Falling.OnRagdolled:Connect(function()
            t2.Unequip(LocalPlayer)
        end)

        local em = p5.em

        Event = p5.Event

        function em.iv2igd62(player, p6)
            assert(player)
            t2.Equip(player, p6)
        end

        function em.i6xa9ral(player)
            assert(player)
            t2.Unequip(player)
        end

        function em.i9j5uaxo(player)
            assert(player)
            t2.StartThrust(player)
        end

        function em.epkkg9ae(player)
            assert(player)
            t2.StopThrust(player)
        end

        local v15 = false
        local connection, connection2

        function em.s6wrzn9b()
            assert(v15 == false)
            connection = DefaultActions.onJumpPressed:Connect(jumpPressed)
            connection2 = DefaultActions.onJumpReleased:Connect(jumpReleased)
            v15 = true
            t2.LocalFuel = t2.LocalMaxFuel
            t2.UpdateFuel()
        end

        function em.jcd6scf8()
            assert(v15 == true)
            connection:Disconnect()
            connection = nil
            connection2:Disconnect()
            connection2 = nil
            v15 = false

            local packet

            for i = #packets, 1, -1 do
                local packet2 = packets[i]

                if packet2.Player == LocalPlayer then
                    packet = packet2
                    break
                end
            end

            if packet == nil then
                return
            end

            t2.LocalFuel = 0
            t2.UpdateFuel()
        end

        function em.gje8kcn9(p7)
            local v16 = p7 / 10

            t2.LocalFuel = math.max(t2.LocalFuel - v16, 0)
            t2.UpdateFuel()
        end

        local function AddedFun(part)
            local t3 = {
                Part = part,
                Region = Region.new(RegionUtils.ConditionPlayer)
            }

            t3.Region:AddPart(t3.Part)
            t3.Region.OnObjAdded:Connect(function(player)
                assert(player == LocalPlayer)
                v1 = true

                local packet

                for i = #packets, 1, -1 do
                    local packet2 = packets[i]

                    if packet2.Player == LocalPlayer then
                        packet = packet2
                        break
                    end
                end

                if packet ~= nil == true then
                    t2.Unequip(LocalPlayer)
                end
            end)
            t3.Region.OnObjRemoved:Connect(function(player)
                assert(player == LocalPlayer)
                v1 = false
            end)
            table.insert(t1, t3)
        end

        local function RemovedFun(part)
            for i = #t1, 1, -1 do
                local v17 = t1[i]

                if v17.Part == part then
                    table.remove(t1, i)
                    v17.Region:Destroy()

                    return
                end
            end
        end

        for _, jetPackNoFly in ipairs(CollectionService:GetTagged("JetPackNoFly")) do
            AddedFun(jetPackNoFly)
        end

        CollectionService:GetInstanceAddedSignal("JetPackNoFly"):Connect(AddedFun)
        CollectionService:GetInstanceRemovedSignal("JetPackNoFly"):Connect(RemovedFun)
        Falling.OnRagdoll:Connect(function()
            local packet

            for i = #packets, 1, -1 do
                local packet2 = packets[i]

                if packet2.Player == LocalPlayer then
                    packet = packet2
                    break
                end
            end

            if packet then
                t2.Unequip(LocalPlayer)
            end
        end)
        Interval.every(0.2):Connect(function()
            if not v15 then
                return
            end

            local character = assert(LocalPlayer.Character)
            local Humanoid = character:FindFirstChild("Humanoid")

            assert(Humanoid)

            local RootPart = Humanoid.RootPart

            assert(RootPart)

            local v18 = Humanoid.HipHeight + RootPart.Size.Y * 0.5

            if RayCast.RayIgnoreNonCollide(RootPart.Position, Vector3.new(0, -1, 0), v18 + 2, character) == nil then
                return
            end

            if t2.LocalFuel < t2.LocalMaxFuel then
                t2.LocalFuel += 0.1

                if t2.LocalFuel > t2.LocalMaxFuel then
                    t2.LocalFuel = t2.LocalMaxFuel
                end

                t2.UpdateFuel()
            end
        end)
        VehicleUtils2.OnVehicleEntered:Connect(function()
            local packet

            for i = #packets, 1, -1 do
                local packet2 = packets[i]

                if packet2.Player == LocalPlayer then
                    packet = packet2
                    break
                end
            end

            if packet then
                t2.Unequip(LocalPlayer)
            end
        end)
    end,
    Stunned = Stunned,
    IsFlying = IsFlying,
    IsThrusting = IsThrusting,
    Signal = signal
}
