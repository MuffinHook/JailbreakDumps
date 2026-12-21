local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Math = require(ReplicatedStorage.Module.Math)
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local RayCast = require(ReplicatedStorage.Module.RayCast)
local Time = require(ReplicatedStorage.Module.Time)
local Audio = require(ReplicatedStorage.Std.Audio)
local R15IKv2 = require(ReplicatedStorage.Module.R15IKv2)
local C4Binder = require(ReplicatedStorage.Game.C4.C4Binder)
local ChassisShared = require(ReplicatedStorage.Module.ChassisShared)
local StableForceUtils = require(ReplicatedStorage.Vehicle.StableForceUtils)
local CurrentCamera = workspace.CurrentCamera
local event
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local RunConsts = require(ReplicatedStorage.App.RunConsts)
local RunUtils = require(ReplicatedStorage.App.RunUtils)
local LocalPlayer = Players.LocalPlayer
local EnvironmentConsts = require(ReplicatedStorage.Environment.EnvironmentConsts)
local EnvironmentUtils = require(ReplicatedStorage.Environment.EnvironmentUtils)
local AccelTween = require(ReplicatedStorage.Std.AccelTween)
require(ReplicatedStorage.Std.Debug.Draw3D)
local InputUtils = require(ReplicatedStorage.Std.InputUtils)
local Interval = require(ReplicatedStorage.Std.Interval)
require(ReplicatedStorage.Std.Maid)
local new = CFrame.new
local new2 = Vector3.new
local Angles = CFrame.Angles
local cframe = new()
local vector = new2()
local vectorToObjectSpace = cframe.vectorToObjectSpace
local _ = {
    tire_pop = 4534995816,
    tire_leak = 4534995685
}

local function rotateAxisAngle(p1: vector, p2: vector, p3: number)
    local v1 = math.sin(p3)
    local v2 = math.cos(p3)
    local cross = p1:Cross(p2)
    local dot = p1:Dot(p2)

    return dot * p1 + v2 * (p1 - dot * p2) + v1 * cross
end

local function getMotoSteerAxis(vehicle)
    local wheel

    for _, wheel2 in next, vehicle.Wheels do
        if wheel2.Front then
            wheel = wheel2
            break
        end
    end

    if not wheel then
        return nil
    end

    if wheel.ForkAxisLocal then
        return wheel.Part.CFrame:VectorToWorldSpace(wheel.ForkAxisLocal), wheel
    end

    local v3 = vehicle.Model.HandlebarRoot.Position - wheel.VisualModelRoot.Position

    if v3.Magnitude < 0.0001 then
        return nil, wheel
    end

    return v3.Unit, wheel
end

local function suspensionAlongAxis(p4, p5)
    local Y = p4.Y

    if math.abs(Y) < 0.1 then
        return (new2(0, p5, 0))
    end

    return p4 * (p5 / Y)
end

local function GetMoveVector()
    return (Vector3.new())
end

local ControlModule = LocalPlayer.PlayerScripts:WaitForChild("PlayerModule", 5).ControlModule

if ControlModule then
    ControlModule = require(ControlModule)

    function GetMoveVector()
        return ControlModule:GetMoveVector()
    end
end

local function SetHumanoidEnabled(p6, enabled: boolean)
    local Humanoid = p6:FindFirstChildOfClass("Humanoid")

    for _, enumItem in Enum.HumanoidStateType:GetEnumItems() do
        if enumItem ~= Enum.HumanoidStateType.Dead
            and enumItem ~= Enum.HumanoidStateType.None
            and enumItem ~= Enum.HumanoidStateType.Jumping then
            Humanoid:SetStateEnabled(enumItem, enabled)
        end
    end

    Humanoid:ChangeState(Enum.HumanoidStateType.Seated)
end

local Animation = Instance.new("Animation")
local Animation2 = Instance.new("Animation")
local Animation3 = Instance.new("Animation")
local Animation4 = Instance.new("Animation")

if RunUtils.getEnv() == RunConsts.QA_NAME then
    print("Using QA bike animations")
    Animation.AnimationId = "rbxassetid://15294902930"
    Animation2.AnimationId = "rbxassetid://15294915556"
    Animation3.AnimationId = "rbxassetid://15294919049"
    Animation4.AnimationId = "rbxassetid://15294921314"
else
    Animation.AnimationId = "rbxassetid://15280711198"
    Animation2.AnimationId = "rbxassetid://15280801186"
    Animation3.AnimationId = "rbxassetid://15280806101"
    Animation4.AnimationId = "rbxassetid://15280808439"
end

local function hookAnimations(engine, seatMaid, p7)
    local Animator = p7:FindFirstChildOfClass("Humanoid"):WaitForChild("Animator", 10)
    local track = Animator:LoadAnimation(Animation)
    local track2 = Animator:LoadAnimation(Animation2)
    local track3 = Animator:LoadAnimation(Animation3)
    local track4 = Animator:LoadAnimation(Animation4)
    local t5 = {
        {
            track = track
        },
        {
            track = track2
        },
        {
            track = track3
        },
        {
            track = track4
        }
    }

    seatMaid:GiveTask(Interval.every(0.1):Connect(function()
        local localVelocity = engine.CFrame:VectorToObjectSpace(engine.Velocity)
        local localRotVelocity = engine.CFrame:VectorToObjectSpace(engine.RotVelocity)
        local v4 = math.abs(localVelocity.Z)
        local v5 = math.clamp(localRotVelocity.Y / 0.5, 0, 1)
        local v6 = math.clamp(-localRotVelocity.Y / 0.5, 0, 1)
        local v7 = math.clamp(v4 / 20, 0, 1) * math.clamp(1 - math.max(v5, v6) * 2, 0, 1)
        local weight = 1 - math.max(v7, v5, v6)

        t5[1].weight = weight
        t5[2].weight = v7
        t5[3].weight = v5
        t5[4].weight = v6

        local t6 = {}

        for i, value in ipairs(t5) do
            if value.weight > 0.1 then
                table.insert(t6, i)
            else
                value.track:Stop(0.5)
            end
        end

        for _, value in ipairs(t6) do
            local v8 = t5[value]

            if not v8.track.IsPlaying then
                v8.track:Play(0.25)
            end

            v8.track:AdjustWeight(v8.weight, 0.25)
        end
    end))
    seatMaid:GiveTask(function()
        track:Stop()
        track:Destroy()
        track2:Stop()
        track2:Destroy()
        track3:Stop()
        track3:Destroy()
        track4:Stop()
        track4:Destroy()
    end)
end

local t1 = {}

t1.Dirtbike = {}

function t1.Dirtbike.VehicleEnter(p8, p9)
    SetHumanoidEnabled(p9, false)

    local seatMaid = p8.seatMaid

    hookAnimations(p8.Model:FindFirstChild("Engine"), seatMaid, p9)
end

function t1.Dirtbike.UpdateWheel(p10, p11)
    local vh = p11.vh

    if p11.Front then
        local ForkAxisLocal = p11.ForkAxisLocal or Vector3.new(0, 1, 1).unit
        local cframe = CFrame.fromAxisAngle(ForkAxisLocal, -p10.VisualTurnAngle)
        local RestHeight = p11.RestHeight or p10.Config.Height
        local Position = p11.VisualRestC1 and p11.VisualRestC1.Position
            or new2(0, -RestHeight + p11.VisualHalfHeight, 0)
        local v9 = p11.VisualHalfHeight - vh - Position.Y
        local Y = ForkAxisLocal.Y
        local v10 = if math.abs(Y) < 0.1 then new2(0, v9, 0) else ForkAxisLocal * (v9 / Y)

        if p11.HoldJoint and p11.HoldLocal then
            p11.HoldJoint.C1 = new(Position + v10) * cframe * p11.HoldLocal
        end

        p11.VisualJoint.C1 = new(Position + v10) * cframe * Angles(p10.WheelRotation, 0, 0)
    elseif p11.Back then
        if p11.HoldJoint then
            p11.HoldJoint.C1 = new(0, -vh, 0) * new(0, p11.HoldSize.Y * 1.5, -p11.HoldSize.Z * 0.5 + 0.05) * Angles(0, 0, 3.141592653589793)
        end

        p11.VisualJoint.C1 = new(0, -vh + p11.VisualHalfHeight, 0) * Angles(p10.WheelRotation, 0, 0)
    end
end

function t1.Dirtbike.UpdateHQ(p12, _)
    local Engine = p12.Model.Engine
    local VisualLeanAngle = p12.VisualLeanAngle
    local v11 = CFrame.fromAxisAngle(Engine.CFrame.LookVector, VisualLeanAngle * 0.4) * Vector3.new(0, 1, 0)
    local cross = Engine.CFrame.LookVector:Cross(v11)

    for _, value in next, p12.Stable do
        value.Align.Enabled = true
        value.Align.PrimaryAxis = cross
        value.Torque.Enabled = true

        local localRotVelocity = Engine.CFrame:VectorToObjectSpace(Engine.RotVelocity)

        value.Torque.Torque = Engine.AssemblyMass * new2(
            -Engine.CFrame.LookVector:Dot(v11) * 70 - localRotVelocity.X * 8,
            0,
            0
        )
    end
end

function t1.Dirtbike.UpdateLQ(_, _)
end

function t1.Dirtbike.IKP(vehicle, _)
    local VisualTurnAngle = vehicle.VisualTurnAngle

    if not VisualTurnAngle then
        return
    end

    local IKP = vehicle.IKP

    IKP.RightArm = vehicle.Model.Handlebar.RightHand.Position
    IKP.LeftArm = vehicle.Model.Handlebar.LeftHand.Position
    IKP.RightAngle = -0.95 + VisualTurnAngle
    IKP.LeftAngle = 0.95 + VisualTurnAngle
    R15IKv2.Arms(IKP)

    local vector, v12 = getMotoSteerAxis(vehicle)

    if vector then
        local localVector = vehicle.Model.HandlebarRoot.CFrame:VectorToObjectSpace(vector)
        local n1 = 0

        if v12 then
            local RestHeight = v12.RestHeight or vehicle.Config.Height

            n1 = (RestHeight - (v12.vh or RestHeight)) * 0.2
        end

        vehicle.HandlebarJoint.C1 = new(localVector * n1) * CFrame.fromAxisAngle(localVector, -VisualTurnAngle)
    else
        vehicle.HandlebarJoint.C1 = Angles(0, -VisualTurnAngle, 0)
    end
end

t1.Patrol = {}
t1.Patrol.VehicleEnter = t1.Dirtbike.VehicleEnter
t1.Patrol.UpdateWheel = t1.Dirtbike.UpdateWheel
t1.Patrol.UpdateHQ = t1.Dirtbike.UpdateHQ
t1.Patrol.UpdateLQ = t1.Dirtbike.UpdateLQ
t1.Patrol.IKP = t1.Dirtbike.IKP
t1.FalconS = {}
t1.FalconS.VehicleEnter = t1.Dirtbike.VehicleEnter
t1.FalconS.UpdateWheel = t1.Dirtbike.UpdateWheel
t1.FalconS.UpdateHQ = t1.Dirtbike.UpdateHQ
t1.FalconS.UpdateLQ = t1.Dirtbike.UpdateLQ
t1.FalconS.IKP = t1.Dirtbike.IKP
t1.Reaper = {}
t1.Reaper.VehicleEnter = t1.Dirtbike.VehicleEnter
t1.Reaper.UpdateWheel = t1.Dirtbike.UpdateWheel
t1.Reaper.UpdateHQ = t1.Dirtbike.UpdateHQ
t1.Reaper.UpdateLQ = t1.Dirtbike.UpdateLQ
t1.Reaper.IKP = t1.Dirtbike.IKP
t1.DuneBuggy = {}

function t1.DuneBuggy.VehicleEnter(_, p18)
    SetHumanoidEnabled(p18, false)
end

function t1.DuneBuggy.UpdateWheel(p19, p20)
    local Pivot = p20.Pivot
    local VisualModelRoot = p20.VisualModelRoot
    local vh = p20.vh

    if p20.Front then
        local cframe = CFrame.fromAxisAngle(Vector3.new(0, 1, 0.5).unit, -p19.VisualTurnAngle)

        p20.VisualJoint.C1 = new(0, -vh + p20.VisualHalfHeight, 0) * cframe * Angles(p19.WheelRotation, 0, 0)
    elseif p20.Back then
        p20.VisualJoint.C1 = new(0, -vh + p20.VisualHalfHeight, 0) * Angles(p19.WheelRotation, 0, 0)
    end

    p20.PivotJoint.C1 = Pivot.CFrame:toObjectSpace(new(Pivot.Position, VisualModelRoot.Position)) * new(0, 0, -2)
end

function t1.DuneBuggy.UpdateHQ(p21, _)
end

function t1.DuneBuggy.UpdateLQ(_, _)
end

function t1.DuneBuggy.IKP(player, _)
    local Character = player.Character

    if not Character or not Character:IsDescendantOf(workspace) then
        return
    end

    local v13 = Character.PrimaryPart.CFrame * new(0, 0, -1.5)
    local VisualTurnAngle = player.VisualTurnAngle

    if not VisualTurnAngle then
        return
    end

    local IKP = player.IKP

    IKP.RightArm = v13 * new2(math.cos(VisualTurnAngle) * 0.8, math.sin(VisualTurnAngle) * -0.8, 0)
    IKP.LeftArm = v13 * new2(math.cos(VisualTurnAngle) * -0.8, math.sin(VisualTurnAngle) * 0.8, 0)
    IKP.RightAngle = -0.6 + VisualTurnAngle
    IKP.LeftAngle = 0.6 + VisualTurnAngle
    R15IKv2.Arms(IKP)
end

local t2 = { 0, 0, 0, 0 }

local function updateFOV(vehicle)
    local LastFakeGear = vehicle.LastFakeGear or 1
    local speed = vehicle.Model.Engine.AssemblyLinearVelocity.Magnitude
    local v14 = LastFakeGear ^ 0.5 * (speed / 120)

    if v14 ~= v14 then
        v14 = 0
    end

    local v15 = math.clamp(v14, 0, 3)
    local v16 = v15 < 0.825155 and v15 * v15 * v15 or 1 - math.exp(-v15)
    local FOVMult = vehicle.Config.FOVMult or 1
    local v17 = v16 * 30 * FOVMult + 70
    local FieldOfView = CurrentCamera.FieldOfView

    CurrentCamera.FieldOfView = FieldOfView + (v17 - FieldOfView) * 0.7
end

local function VehicleEnter(vehicle)
    local Character = LocalPlayer.Character

    if not Character then
        return
    end

    vehicle.IKP = R15IKv2.BuildPacketArms(Character)
    t1[vehicle.Make].VehicleEnter(vehicle, Character)
    vehicle.seatMaid:GiveTask(RunService.Heartbeat:Connect(function()
        updateFOV(vehicle)
    end))
    vehicle.seatMaid:GiveTask(function()
        CurrentCamera.FieldOfView = 70
    end)
    vehicle.setForward = function(p26)
        t2[1] = if p26 then 1 else 0
    end
    vehicle.setBackward = function(p27)
        t2[2] = if p27 then 1 else 0
    end

    if not vehicle.Passenger then
        vehicle.Model.Engine:FindFirstChild("NoGravForce").Enabled = true
    end
end

local function VehicleLeave(vehicle)
    local Character = LocalPlayer.Character

    if not Character then
        return
    end

    SetHumanoidEnabled(Character, true)
    CurrentCamera.FieldOfView = 70
    vehicle.IKP = nil

    if vehicle.Passenger then
        return
    end

    local Model = vehicle.Model

    if Model then
        local Engine = Model:FindFirstChild("Engine")

        if Engine then
            local NoGravForce = Engine:FindFirstChild("NoGravForce")

            if NoGravForce then
                NoGravForce.Enabled = false
            end
        end
    end

    for _, sound in pairs(vehicle.Sounds) do
        sound.Volume = 0
    end

    for _, wheel in next, vehicle.Wheels do
        wheel.VectorForce.Force = vector
    end

    for _, value in next, vehicle.Stable do
        value.Torque.Torque = vector
    end
end

local function UpdateWheels(vehicle, p28, p29)
    local ignoreList = {}

    for key in pairs(C4Binder:GetAllSet()) do
        ignoreList[#ignoreList + 1] = key._obj
    end

    ignoreList[#ignoreList + 1] = vehicle.Model
    ignoreList[#ignoreList + 1] = LocalPlayer.Character

    local Wheels = vehicle.Wheels
    local UpdateWheel = t1[vehicle.Make].UpdateWheel
    local allOnGround = true

    for _, wheel in next, Wheels do
        wheel.IgnoreModel = ignoreList

        local restHeight = (vehicle.Config.Height or 1) + (vehicle.Model:GetAttribute("GarageSuspensionHeight") or 0)
        local Part = wheel.Part
        local hit, position = RayCast.RayIgnoreNonCollideWithIgnoreList(
            Part.Position,
            -Part.CFrame.UpVector,
            restHeight + 1,
            ignoreList
        )

        wheel.Hit = hit
        wheel.vh = math.clamp((Part.Position - position).Magnitude, restHeight * 0.1, restHeight * 1.1)
        wheel.RestHeight = restHeight
        UpdateWheel(vehicle, wheel)

        local Spring = wheel.Spring

        if p29 then
            local n2 = 0

            if hit then
                local v21 = position + new2(0, restHeight, 0) - Part.Position
                local localVelocity = Part.CFrame:VectorToObjectSpace(Part.Velocity)
                local NoGravForce = vehicle.Model.Engine:FindFirstChild("NoGravForce")
                local Gravity = workspace.Gravity

                if NoGravForce and NoGravForce.Enabled then
                    Gravity -= NoGravForce.Force.Y / Part.AssemblyMass
                end

                n2 = StableForceUtils.solveSpringDamper(
                    Spring.k * v21.Y,
                    Spring.k,
                    Spring.B,
                    -localVelocity.Y,
                    1,
                    Gravity * Part.CFrame.UpVector.Y,
                    StableForceUtils.getExtraHoldTime(p28)
                )
            end

            if n2 < 0 then
                n2 = 0
            end

            local v18 = 5 / math.min(p28, 0.016666666666666666) + 200

            if v18 < n2 then
                n2 = v18
            end

            local v19 = Part.AssemblyMass * wheel.MassProp * new2(0, n2, 0)
            local ForceDrive = wheel.ForceDrive
            local force = Vector3.new(0, 0, 0) + wheel.ForceFriction

            if hit then
                force = force + ForceDrive + v19
            end

            local v20 = v19

            if v20.Magnitude > 1 then
                v20 = v20.Unit
            end

            wheel.IsOnGround = not not hit

            if not wheel.IsOnGround then
                allOnGround = false
            end

            wheel.VectorForce.Force = force
        end
    end

    vehicle.AllOnGround = allOnGround
end

local function Blend(p30, p31, p32)
    return (math.exp(-(p30 - p31) ^ 2 / (2 * p32 * p32)))
end

local function UpdateSounds(vehicle, rpmSlow)
    local n3 = 0.5
    local n4 = 0.9
    local n5 = 0.3
    local n6 = 1

    if vehicle.Make == "Reaper" then
        n3 = 0.2
        n4 = 0.72
        n5 = 0.22
        n6 = 0.65
    end

    local v22 = math.exp(-(rpmSlow - 0) ^ 2 / 0.18)
    local v23 = 0.86 * math.exp(-(rpmSlow - 1) ^ 2 / 0.72) + 0.4 * math.exp(-(rpmSlow - 0.3) ^ 2 / 0.32000000000000006)

    vehicle.Sounds.Idle.Volume = n3 * v22 * 0.7
    vehicle.Sounds.High.Volume = n3 * v23
    vehicle.Sounds.Idle.Pitch = n4 + (rpmSlow - 0.4) * n5
    vehicle.Sounds.High.Pitch = n4 + (rpmSlow - 0.4) * n6
end

local function UpdateHQ(vehicle, p33)
    local now = tick()
    local Model = vehicle.Model
    local _cachedEngine = vehicle._cachedEngine

    if not _cachedEngine or _cachedEngine.Parent ~= Model then
        _cachedEngine = Model:FindFirstChild("Engine")
        vehicle._cachedEngine = _cachedEngine
    end

    if not _cachedEngine then
        return
    end

    local Wheels = vehicle.Wheels
    local Gears = vehicle.Config.Gears
    local v24 = t2[1] - t2[2]
    local v25 = t2[3] - t2[4]

    if InputUtils.isTouch() then
        local Character = LocalPlayer.Character

        if Character and Character:FindFirstChild("Humanoid") then
            local v35 = math.clamp(GetMoveVector().X, -1, 1)

            v25 = v35 * math.abs(v35)
        end
    end

    if vehicle.LockMovement then
        v24 = 0
        v25 = 0
    end

    local Config = vehicle.Config
    local u = Config.u
    local v = Config.v
    local v26 = Config.b * (1 + vehicle.GarageBrakes)
    local DisableDuration = vehicle.DisableDuration
    local VehicleTiresLastPop = Model:GetAttribute("VehicleTiresLastPop") or 0
    local areTiresPopped = math.min((Time.GetNowSync() - VehicleTiresLastPop) / DisableDuration, 1) < 0.999

    if areTiresPopped then
        v24 = 0
        v26 *= 10
        u = 1
    end

    if vehicle.AreTiresPopped ~= areTiresPopped then
        if areTiresPopped then
            local t7 = {
                Volume = 1
            }

            Audio.ObjectLocal(_cachedEngine, 4534995816, t7)
            Audio.ObjectLocal(_cachedEngine, 4534995685, t7)
        end

        vehicle.AreTiresPopped = areTiresPopped
    end

    local localVelocity = vectorToObjectSpace(_cachedEngine.CFrame, _cachedEngine.Velocity)
    local magnitude = localVelocity.magnitude
    local Gear = vehicle.Gear or 1
    local LastGear = vehicle.LastGear or 1
    local LastGearSwitch = vehicle.LastGearSwitch or 0
    local alpha = vehicle.t3 or 0

    vehicle.LastFakeGear = LastGear * (1 - alpha) + Gear * alpha

    local v27

    if LastGear ~= Gear then
        v27 = Gears[2 + LastGear] * (1 - alpha * alpha) + Gears[2 + Gear] * alpha * alpha
        alpha += p33 * 1 / 0.23
        vehicle.t3 = alpha

        if alpha >= 1 then
            vehicle.LastGear = Gear
            vehicle.t3 = 0
        end
    else
        v27 = Gears[2 + Gear]
    end

    local HandBrake = ChassisShared.HandBrake and v25 ~= 0
    local n7 = 0
    local DriftSqueal = vehicle.Sounds.DriftSqueal
    local Volume = DriftSqueal.Volume

    if magnitude > 30 and HandBrake then
        Volume += (0.3 - Volume) * 0.06
    else
        Volume += (n7 - Volume) * 0.1
    end

    if math.abs(DriftSqueal.Volume - Volume) > 0.001 then
        DriftSqueal.Volume = Volume
    end

    if HandBrake ~= Model:GetAttribute("VehicleIsDrifting") then
        Model:SetAttribute("VehicleIsDrifting", HandBrake)
        Model:FindFirstChild("RelayDriftingRemote"):FireServer(HandBrake)
    end

    local Preset = Model:FindFirstChild("Preset")

    if Preset and HandBrake then
        for _, child in Preset:GetChildren() do
            if child.Name == "Drift" then
                local ParticleEmitter = child:FindFirstChildOfClass("ParticleEmitter")

                if ParticleEmitter then
                    ParticleEmitter:Emit(1)
                end
            end
        end
    end

    local Throttle = vehicle.Throttle or 0

    Throttle += (v24 - Throttle) * 0.1
    vehicle.Throttle = Throttle

    local v28 = math.abs(localVelocity.Z) / Wheels[1].VisualHalfHeight
    local v29 = v28 * Gears[1] * Gears[2 + Gear] * 30 / 3.141592653589793
    local RPMSlow2 = vehicle.RPMSlow2 or 0

    RPMSlow2 += (v29 - RPMSlow2) * 0.2
    vehicle.RPMSlow2 = RPMSlow2

    if now - LastGearSwitch > 0.3 then
        if v24 > 0 and vehicle.Config.RPMTopLine < RPMSlow2 and Gear < 5 then
            Gear += 1
            vehicle.LastGearSwitch = now
        elseif RPMSlow2 < vehicle.Config.RPMTopLine / 4 + 1000 and Gear > 1 then
            Gear -= 1
            vehicle.LastGearSwitch = now
        end
    end

    vehicle.Gear = Gear

    local Nitro = vehicle.Nitro
    local v30 = Config.f + vehicle.GarageEngineSpeed * 1.1 + 1.2
    local TurnSpeed = Config.TurnSpeed
    local TurnCurveCoeff = Config.TurnCurveCoeff or 1
    local v31 = TurnSpeed * v25
    local v32 = math.clamp(
        1 - TurnCurveCoeff * math.sqrt((math.clamp((math.abs(localVelocity.Z) - 20) / 180, 0, 1))),
        0.05,
        1
    ) * 0.65

    if not vehicle._turnAngleTween then
        vehicle._turnAngleTween = AccelTween.new(Config.TurnTweenMaxAccel or 15)
    end

    if vehicle._turnAngleTween.t ~= v31 then
        vehicle._turnAngleTween.t = v31
    end

    local p = vehicle._turnAngleTween.p

    vehicle.VisualLeanAngle = p
    vehicle.VisualTurnAngle = p * v32
    vehicle.Angle = v31 * v32

    for _, wheel in next, Wheels do
        local Part = wheel.Part
        local _CFrame = Part.CFrame

        if wheel.Front and wheel.IsOnGround then
            _CFrame *= CFrame.Angles(0, -vehicle.Angle, 0)
        end

        local localVelocity2 = vectorToObjectSpace(_CFrame, Part.Velocity)
        local v36 = (-u * new2(0, 0, localVelocity2.Z) + -v * new2(0, 0, localVelocity2.Z) * math.abs(localVelocity2.Z)) * _cachedEngine.AssemblyMass
        local v37 = 0.2 / math.min(p33, 0.016666666666666666) * _cachedEngine.AssemblyMass

        if wheel.Front then
            if EnvironmentUtils.getPrecipitation() == EnvironmentConsts.PRECIPITATION_ENUM.Rain then
                v37 *= 0.85
            end
        elseif wheel.Back and ChassisShared.HandBrake then
            v37 *= Config.DriftFrictionMult
        end

        v37 *= StableForceUtils.getDamperScale(
            v37,
            _cachedEngine.AssemblyMass * wheel.MassProp,
            StableForceUtils.getExtraHoldTime(p33)
        )

        local v38 = v36 + -new2(v37 * math.clamp(localVelocity2.X, -30, 30), 0, 0)

        wheel.ForceFriction = Math.Clampv3(v38, -1000000, 1000000)

        local v39 = if wheel.Back then true else false
        local forceDrive

        if v39 then
            forceDrive = -v30 * _cachedEngine.AssemblyMass * Vector3.new(0, 0, 1) * Gears[1] * (v24 > 0
                and Gears[2 + Gear] or Gears[2]) * Throttle

            if -localVelocity.Z > 0 and v24 < 0 then
                forceDrive -= math.sign(v24) * v26 * Vector3.new(0, 0, 1) * _cachedEngine.AssemblyMass
            end
        else
            forceDrive = vector
        end

        if Nitro and wheel.Back then
            forceDrive += (Nitro and 33 * _cachedEngine.AssemblyMass or 0) / 2 * Vector3.new(0, -0.1, -1)
        end

        wheel.ForceDrive = forceDrive
    end

    if v24 == 0 and not (math.abs(localVelocity.Z) < 1) then
    end

    _cachedEngine.NoGravForce.Force = Vector3.new(0, 1, 0) * _cachedEngine.AssemblyMass * workspace.Gravity * (1 - (if Nitro then 30 else 100) / 196.20000000000002)

    local v33 = localVelocity.Z * p33

    vehicle.WheelRotation = (vehicle.WheelRotation + v33 / Wheels[1].VisualHalfHeight) % 6.283185307179586
    UpdateWheels(vehicle, p33, true)
    t1[vehicle.Make].UpdateHQ(vehicle, p33)

    local v34 = math.clamp(v28 * Gears[1] * v27 * 30 / 3.141592653589793 / vehicle.Config.RPMTopLine, 0, 1)
    local RPMSlow = vehicle.RPMSlow or 0

    RPMSlow += (v34 - RPMSlow) * 0.5
    vehicle.RPMSlow = RPMSlow
    UpdateSounds(vehicle, RPMSlow)

    local lastBrakelightsEnabled = v24 <= 0

    if vehicle._lastBrakelightsEnabled ~= lastBrakelightsEnabled then
        vehicle._lastBrakelightsEnabled = lastBrakelightsEnabled
        VehicleUtils.setBrakelightsEnabled(Model, lastBrakelightsEnabled)
    end
end

local function UpdateStepped(vehicle)
    local IKP = vehicle.IKP

    if IKP then
        local IKP2 = t1[vehicle.Make].IKP

        if IKP2 then
            IKP2(vehicle, IKP)
        end
    end
end

local function UpdateLQ(vehicle, p34)
    local Model = vehicle.Model
    local _cachedEngine = vehicle._cachedEngine

    if not _cachedEngine or _cachedEngine.Parent ~= Model then
        _cachedEngine = Model:FindFirstChild("Engine")
        vehicle._cachedEngine = _cachedEngine
    end

    if not _cachedEngine then
        return
    end

    local Gears = vehicle.Config.Gears
    local localVelocity = vectorToObjectSpace(_cachedEngine.CFrame, _cachedEngine.Velocity)

    vehicle.VisualTurnAngle = -_cachedEngine.RotVelocity.Y * 0.3

    local Wheels = vehicle.Wheels
    local v40 = localVelocity.Z * p34

    vehicle.WheelRotation = (vehicle.WheelRotation + v40 / Wheels[1].VisualHalfHeight) % 6.283185307179586
    UpdateWheels(vehicle, p34, false)

    local v41 = math.clamp(
        math.abs(localVelocity.Z) * 60 * p34 / Wheels[1].VisualHalfHeight * Gears[1] * Gears[3] * 60 / 6.283185307179586 / vehicle.Config.RPMTopLine,
        0,
        1
    )
    local RPMSlow = vehicle.RPMSlow or 0

    RPMSlow += (v41 - RPMSlow) * 0.1
    vehicle.RPMSlow = RPMSlow
    UpdateSounds(vehicle, RPMSlow)
end

local function SetEvent(event2)
    event = event2
end

local t4 = {
    [Enum.KeyCode.A] = 4,
    [Enum.KeyCode.D] = 3,
    [Enum.KeyCode.ButtonR2] = 1,
    [Enum.KeyCode.ButtonL2] = 2,
    [Enum.KeyCode.Left] = 4,
    [Enum.KeyCode.Right] = 3
}

local function InputBegan(input, gameProcessed)
    if gameProcessed then
        return
    end

    if input.UserInputType == Enum.UserInputType.Keyboard then
        local KeyCode = input.KeyCode

        if t4[KeyCode] then
            t2[t4[KeyCode]] = 1
        end
    end
end

local function InputEnded(input, gameProcessed)
    if gameProcessed then
        return
    end

    if input.UserInputType == Enum.UserInputType.Keyboard then
        local KeyCode = input.KeyCode

        if t4[KeyCode] then
            t2[t4[KeyCode]] = 0
        end
    elseif input.UserInputType == Enum.UserInputType.Gamepad1 then
        local KeyCode = input.KeyCode

        if KeyCode == Enum.KeyCode.ButtonR2 or KeyCode == Enum.KeyCode.ButtonL2 then
            t2[t4[KeyCode]] = 0
        end
    end
end

local function InputChanged(input)
    if input.UserInputType == Enum.UserInputType.Gamepad1 then
        local KeyCode = input.KeyCode

        if KeyCode == Enum.KeyCode.Thumbstick1 then
            local Position = input.Position
            local X = Position.X

            t2[4] = X < -0.24 and (-X) ^ 2 or 0
            t2[3] = X > 0.24 and X ^ 2 or 0
        elseif KeyCode == Enum.KeyCode.ButtonR2 or KeyCode == Enum.KeyCode.ButtonL2 then
            local Z = input.Position.Z

            t2[t4[KeyCode]] = Z > 0.05 and Z ^ 0.5 or 0
        end
    end
end

UserInputService.InputBegan:connect(InputBegan)
UserInputService.InputEnded:connect(InputEnded)
UserInputService.InputChanged:connect(InputChanged)

return {
    VehicleEnter = VehicleEnter,
    VehicleLeave = VehicleLeave,
    UpdateHQ = UpdateHQ,
    UpdateLQ = UpdateLQ,
    UpdateStepped = UpdateStepped,
    SetEvent = SetEvent
}
