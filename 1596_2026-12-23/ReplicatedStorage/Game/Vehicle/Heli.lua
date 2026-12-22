local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("StarterPlayer")
local UserInputService = game:GetService("UserInputService")
local UI = require(ReplicatedStorage.Module.UI)
local CollectionService = game:GetService("CollectionService")
require(ReplicatedStorage.Game.LoadingBar)
require(ReplicatedStorage.Module.AlexWM)
local Time = require(ReplicatedStorage.Module.Time)
local CrossHair = require(ReplicatedStorage.Game.CrossHair)
require(ReplicatedStorage.Std.Maid)
local Spring = require(ReplicatedStorage.Std.Spring)
local Binder = require(ReplicatedStorage.Std.Binder)
require(ReplicatedStorage.Std.GeomUtils)
local RunUtils = require(ReplicatedStorage.App.RunUtils)
local Missile = require(ReplicatedStorage.Game.Missile)
local VehicleWeaponConsts = require(ReplicatedStorage.Game.Vehicle.VehicleWeaponConsts)
local VehicleWeaponUtils = require(ReplicatedStorage.Game.Vehicle.VehicleWeaponUtils)

Missile.Init()

local Bomb = require(script.Bomb)
local Players = game:GetService("Players")
local C4Consts = require(ReplicatedStorage.Game.C4.C4Consts)
local LocalPlayer = Players.LocalPlayer
local CurrentCamera = workspace.CurrentCamera
local Raycast = require(ReplicatedStorage.Std.Raycast)
local RayCast = require(ReplicatedStorage.Module.RayCast)
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local InputUtils = require(ReplicatedStorage.Std.InputUtils)
local new = CFrame.new
local new2 = Vector3.new
local Angles = CFrame.Angles
local cframe = new(0, 0, 0)
local abs = math.abs
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)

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

local Event
local HeliSpotlight = Binder.new("HeliSpotlight", require(ReplicatedStorage.Game.Vehicle.Heli.Spotlight))
local t1 = { 0, 0, 0, 0, 0, 0 }
local Heli = {}

local function SpinProp(vehicle, dt)
    local PropAlpha = vehicle.PropAlpha

    vehicle.TopRotorMotor.C1 *= Angles(0, 31.4 * dt * PropAlpha, 0)
    vehicle.TailRotorMotor.C1 *= Angles(0, 31.4 * dt * PropAlpha, 0)

    if vehicle._lastPropAlpha ~= PropAlpha then
        vehicle._lastPropAlpha = PropAlpha
        vehicle.Model.Model.TailDisc.Transparency = 1 - PropAlpha * 0.15
        vehicle.Model.Model.TopDisc.Transparency = 1 - PropAlpha * 0.15
    end
end

local function FadeInProp(vehicle)
    local n1 = 0
    local connection
    local OverrideSpinPropi = vehicle.OverrideSpinPropi and vehicle.OverrideSpinPropi + 1 or 0

    vehicle.OverrideSpinPropi = OverrideSpinPropi

    local function Heartbeat(dt)
        if not vehicle.Model.Parent then
            connection:disconnect()

            return
        end

        n1 += dt * 1 / 3

        if n1 >= 1 then
            n1 = 1
        end

        vehicle.PropAlpha = n1
        SpinProp(vehicle, dt)

        if n1 >= 1 then
            vehicle.OverrideSpinPropi = nil
            connection:disconnect()
        end

        if vehicle.OverrideSpinPropi ~= OverrideSpinPropi then
            connection:disconnect()
        end
    end

    connection = RunService.Heartbeat:connect(Heartbeat)
end

local function FadeOutProp(vehicle)
    local n2 = 0
    local connection
    local OverrideSpinPropi = vehicle.OverrideSpinPropi and vehicle.OverrideSpinPropi + 1 or 0

    vehicle.OverrideSpinPropi = OverrideSpinPropi

    local function Heartbeat(dt)
        if not vehicle.Model.Parent then
            connection:disconnect()

            return
        end

        n2 += dt * 1 / 1

        if n2 >= 1 then
            n2 = 1
        end

        vehicle.PropAlpha = 1 - n2
        SpinProp(vehicle, dt)

        if n2 >= 1 then
            vehicle.OverrideSpinPropi = nil
            connection:disconnect()
        end

        if vehicle.OverrideSpinPropi ~= OverrideSpinPropi then
            connection:disconnect()
        end
    end

    connection = RunService.Heartbeat:connect(Heartbeat)
end

local function FadeOutSpringSpin(vehicle)
    local n3 = 0
    local connection
    local overrideSpringFadePropi = (vehicle.OverrideSpringFadePropi or 0) + 1

    vehicle.OverrideSpringFadePropi = overrideSpringFadePropi

    local function Heartbeat(dt)
        if not vehicle.Model.Parent then
            connection:disconnect()

            return
        end

        n3 += dt * 1 / 1

        if n3 >= 1 then
            n3 = 1
        end

        local v1 = 1 - n3

        if vehicle.IsUFO then
            Heli.SpinUFO(vehicle, dt, v1)
        elseif vehicle.IsDrone then
            Heli.SpinDrone(vehicle, dt, v1)
        elseif vehicle.IsCrewCapsule then
            Heli.SpinCrewCapsule(vehicle, dt, v1)
        end

        if n3 >= 1 then
            vehicle.OverrideSpringFadePropi = nil
            connection:disconnect()
        end

        if vehicle.OverrideSpringFadePropi ~= overrideSpringFadePropi then
            connection:disconnect()
        end
    end

    connection = RunService.Heartbeat:connect(Heartbeat)
end

local function SetBladeEffectsVisible(model, enabled)
    local parent = model.Model:FindFirstChild("Effects") or model.Model:FindFirstChild("Vents")

    if parent then
        for _, child in ipairs(parent:GetChildren()) do
            if child:IsA("BasePart") or child:IsA("Attachment") then
                child.Smoke.Enabled = enabled
            end
        end
    end
end

Heli.SpinProp = SpinProp

function Heli.SpinUFO(vehicle, dt, p1)
    local v2 = p1

    if v2 == nil then
        v2 = vehicle.SpringSpinAlpha and vehicle.SpringSpinAlpha:Update() or 1
    end

    vehicle.MotorUFOBody.C1 *= CFrame.Angles(0, dt * 2 * v2, 0)
end

function Heli.SpinCrewCapsule(vehicle, dt, p2)
    local v3 = p2

    if v3 == nil then
        v3 = vehicle.SpringSpinAlpha and vehicle.SpringSpinAlpha:Update() or 1
    end

    vehicle.MotorBody.C1 *= CFrame.Angles(0, dt * 2 * v3, 0)
end

function Heli.SpinDrone(vehicle, dt, p3)
    local v4 = p3

    if v4 == nil then
        v4 = vehicle.SpringSpinAlpha and vehicle.SpringSpinAlpha:Update() or 1
    end

    for _, bladeMotor in ipairs(vehicle.ListBladeMotor) do
        local v5 = bladeMotor.C0:Inverse()

        bladeMotor.C1 = bladeMotor.C1 * v5 * CFrame.Angles(0, dt * 20 * v4, 0) * bladeMotor.C0
    end
end

local function GetMouseLocation()
    if InputUtils.isTouch() then
        local ViewportSize = CurrentCamera.ViewportSize

        return (Vector3.new(ViewportSize.X * 0.5, ViewportSize.Y * 0.375, 0))
    end

    return (UserInputService:GetMouseLocation())
end

local function projectCircleToSquare(p4, p5)
    local magnitude = math.sqrt(p4 * p4 + p5 * p5)
    local v6 = if magnitude <= 0.001 then 0 else p4 / math.max(math.abs(p4), (math.abs(p5))) * magnitude

    if magnitude <= 0.001 then
        return v6, 0
    end

    return v6, p5 / math.max(math.abs(p4), (math.abs(p5))) * magnitude
end

function Heli.Update(vehicle, dt)
    local now = tick()
    local v7 = t1[1] - t1[3]
    local v8 = t1[2] - t1[4]
    local v9 = t1[6] - t1[5]

    if InputUtils.isTouch() then
        local MoveVector = GetMoveVector()
        local n7 = 0
        local n8 = 0

        if MoveVector.Magnitude > 0.001 then
            MoveVector = MoveVector.Unit

            local X = MoveVector.X
            local Z = MoveVector.Z
            local magnitude = math.sqrt(X * X + Z * Z)
            local v16 = if magnitude <= 0.001 then 0 else X / math.max(math.abs(X), (math.abs(Z))) * magnitude
            local v17 = if magnitude <= 0.001 then 0 else Z / math.max(math.abs(X), (math.abs(Z))) * magnitude

            n7 = v16
            n8 = v17
        end

        v7 = -n8 * abs(n8)
        v8 = -n7 * abs(n7)
    end

    if vehicle.LockMovement then
        v8 = 0
        v7 = 0
        v9 = 0
    end

    if vehicle.IsFalling then
        v8 *= 0.1
        v7 *= 0.1
        v9 *= 0.1
    end

    local n4 = 0
    local n5 = 30
    local n6 = 0

    if vehicle.IsHeli then
        n6 = 0.01
        n4 = 140
    elseif vehicle.IsLittleBird then
        n6 = 0.01
        n4 = 150
    elseif vehicle.IsEscapeBot then
        n6 = 0.01
        n4 = 140
    elseif vehicle.IsBlackHawk then
        n6 = 0.01
        n4 = 180
    elseif vehicle.IsUFO then
        n6 = 0.02
        n4 = 162
    elseif vehicle.IsDrone then
        n6 = 0.01
        n4 = 190
    elseif vehicle.IsBlade or vehicle.IsLia then
        n6 = 0.01
        n4 = 220
    elseif vehicle.IsBionic then
        n6 = 0.01
        n4 = 210
    elseif vehicle.IsCrewCapsule then
        n6 = 0.02
        n4 = 120
    elseif vehicle.IsCelsior then
        n6 = 0.01
        n4 = 155
        n5 = 45
    end

    if vehicle.SpeedMult then
        n4 *= vehicle.SpeedMult
    end

    if vehicle.ForwardMult then
        n6 *= vehicle.ForwardMult
    end

    if vehicle.UpMult then
        n5 *= vehicle.UpMult
    end

    if vehicle.IsBionic and v9 == 0 and os.clock() - vehicle._enteredAt < 0.2 then
        v9 = 0.6
    end

    local Model = vehicle.Model
    local Engine = Model.Engine
    local Gyro = vehicle.Gyro
    local Velocity = vehicle.Velocity
    local Rotate = vehicle.Rotate
    local v10 = Engine.Position.Y > vehicle.MaxHeight

    if vehicle.IsBlade
        or vehicle.IsLia
        or vehicle.IsDrone
        or vehicle.IsCrewCapsule
        or vehicle.IsCelsior
        or vehicle.IsBionic then
        local Body = Model.Model:FindFirstChild("Body")
        local Ground = Body and Body:FindFirstChild("Ground") or nil

        if not vehicle._bladeRaycastParams then
            vehicle._bladeRaycastParams = RaycastParams.new()
            vehicle._bladeRaycastParams.FilterType = Enum.RaycastFilterType.Exclude
            vehicle._bladeRaycastParamsLastUpdate = 0
        end

        local bladeRaycastParamsLastUpdate = os.clock()

        if bladeRaycastParamsLastUpdate - vehicle._bladeRaycastParamsLastUpdate > 2 then
            vehicle._bladeRaycastParamsLastUpdate = bladeRaycastParamsLastUpdate

            local filterDescendantsInstances = { workspace.Vehicles }

            TableUtils.concatInPlace(filterDescendantsInstances, CollectionService:GetTagged(C4Consts.TAG_NAME))
            vehicle._bladeRaycastParams.FilterDescendantsInstances = filterDescendantsInstances
        end

        local _bladeRaycastParams = vehicle._bladeRaycastParams
        local hit = Raycast.collidable(Engine.Position, Vector3.new(0, -1, 0), 1000, _bladeRaycastParams)
        local Position = if hit then hit.Position else Engine.Position + Vector3.new(0, -1000, 0)
        local distance = (Position - Engine.Position).Magnitude
        local v18 = vehicle.IsCrewCapsule and 22 or vehicle.IsCelsior and 18 or 40

        if distance < v18 then
            v10 = false

            if Ground then
                Ground.WorldPosition = Position
            end
        else
            v10 = true
        end

        if v18 - 10 < distance then
            local v19 = math.max(0, (v18 - distance) / 10)

            if v9 > 0 then
                v9 = v9 * v19 * v19 * v19
            end
        end

        if v10 then
            if Ground and Ground.Smoke.Enabled ~= false then
                Ground.Smoke.Enabled = false
            end

            v9 = -1
        elseif Ground and Ground.Smoke.Enabled ~= true then
            Ground.Smoke.Enabled = true
        end
    end

    if vehicle.CrossHair then
        local CrossHair = vehicle.CrossHair
        local isTouch = InputUtils.isTouch()
        local MouseLocation

        if isTouch then
            local ViewportSize = CurrentCamera.ViewportSize

            MouseLocation = Vector3.new(ViewportSize.X * 0.5, ViewportSize.Y * 0.375, 0)
        else
            MouseLocation = UserInputService:GetMouseLocation()
        end

        CrossHair:Update(MouseLocation)
    end

    local RopePull = Model.Preset:FindFirstChild("RopePull")

    if RopePull ~= nil and RopePull:FindFirstChild("IsHoldingObj") then
        n4 *= 0.65
    end

    if vehicle.IsCelsior and v7 < 0 then
        v7 *= 0.6666666666666666
    end

    local vForward = vehicle.vForward
    local v11 = vForward + v7 * dt * 60 - vForward * (if v7 == 0 then 0.02 else n6) * dt * 60

    vehicle.vForward = v11
    v11 *= n6

    local vUp = vehicle.vUp
    local v12 = vUp + v9 * dt * 60 - vUp * (if v9 == 0 then 0.05 else 0.05) * dt * 60

    vehicle.vUp = v12
    v12 *= 0.05

    local vHeading = vehicle.vHeading
    local v13 = vHeading + v8 * dt * 60 - vHeading * (if v8 == 0 then 0.05 else 0.05) * dt * 60

    vehicle.vHeading = v13
    v13 *= 0.05

    if Engine.Velocity.Magnitude < 4 then
        v11 += math.sin(now * 1.6) * 0.005
        v12 += math.cos(now * 2.3) * 0.02
        v13 += math.cos(now * 1.3) * 0.01
    end

    local BoundsDisabled = vehicle.BoundsDisabled
        or (Engine.Position - vehicle.MapCenter).Magnitude <= vehicle.BoundRadius
    local direction = new2(Engine.CFrame.lookVector.X, 0, Engine.CFrame.lookVector.Z).unit
    local v14 = direction * n4 * v11
    local v15 = Vector3.new(0, 1, 0) * n5 * v12

    if v10 and v15.Y > 0 then
        v15 = Vector3.new(0, 0, 0)
    end

    if vehicle.IsFalling then
        v15 = Vector3.new(0, -5, 0)

        if Time.GetNowSync() - vehicle.FellAt > vehicle.DisableDuration then
            Heli.FallOutOfSkyEnd(vehicle)
        end
    end

    local velocity = v14 + v15

    if not BoundsDisabled then
        velocity *= 0.1
    end

    Velocity.Velocity = velocity

    if vehicle.IsHeli or vehicle.IsBlackHawk or vehicle.IsLittleBird or vehicle.IsEscapeBot then
        Rotate.AngularVelocity = Engine.CFrame:vectorToWorldSpace((new2(0, v13 * 1.5, 0)))
        Gyro.CFrame = new(Vector3.new(0, 0, 0), direction) * Angles(-v11 * 0.24, 0, v13 * 0.4)
    elseif vehicle.IsUFO then
        Rotate.AngularVelocity = Engine.CFrame:vectorToWorldSpace((new2(0, v13 * 3, 0)))
        Gyro.CFrame = new(Vector3.new(0, 0, 0), direction) * Angles(-v11 * 0.24, 0, v13 * 0.2)
    elseif vehicle.IsBlade or vehicle.IsLia or vehicle.IsDrone or vehicle.IsCrewCapsule or vehicle.IsBionic then
        Rotate.AngularVelocity = Engine.CFrame:vectorToWorldSpace((new2(0, v13 * 1.5, 0)))
        Gyro.CFrame = new(Vector3.new(0, 0, 0), direction) * Angles(-v11 * 0.1, 0, v13 * 0.4)
    elseif vehicle.IsCelsior then
        Rotate.AngularVelocity = Engine.CFrame:vectorToWorldSpace((new2(0, v13 * 2, 0)))
        Gyro.CFrame = new(Vector3.new(0, 0, 0), direction) * Angles(-v11 * 0.15, 0, v13 * 0.5)
    end

    if (vehicle.IsHeli or vehicle.IsBlackHawk or vehicle.IsLittleBird) and not vehicle.OverrideSpinPropi then
        SpinProp(vehicle, dt)
    end

    if vehicle.IsDrone then
        Heli.SpinDrone(vehicle, dt)
    end

    if vehicle.IsUFO then
        Heli.SpinUFO(vehicle, dt)
    end

    if vehicle.IsCrewCapsule then
        Heli.SpinCrewCapsule(vehicle, dt)
    end

    if RopePull then
        local Winch = Model.Winch
        local v20 = Winch.Attachment.WorldPosition + Vector3.new(0, -Winch.RopeConstraint.Length, 0)
        local WorldPosition = RopePull.Attachment.WorldPosition

        RopePull.VectorForce.Force = -RopePull.Velocity * 15 + (v20 - WorldPosition) * 50
    end

    if vehicle.IsBlade
        or vehicle.IsLia
        or vehicle.IsDrone
        or vehicle.IsCrewCapsule
        or vehicle.IsCelsior
        or vehicle.IsEscapeBot
        or vehicle.IsBionic then
        local v21 = Engine.Velocity.Magnitude / n4
        local playbackSpeed = (1 - v21) * 0.8 + v21 * 1.2

        if math.abs(vehicle.RotorSound.PlaybackSpeed - playbackSpeed) > 0.001 then
            vehicle.RotorSound.PlaybackSpeed = playbackSpeed
        end

        if vehicle.BionicBendBeams then
            local v22 = 2 + v21 * 13

            if math.abs((vehicle._lastBionicTextureSpeed or 0) - v22) > 0.01 then
                vehicle._lastBionicTextureSpeed = v22

                for _, bionicBendBeam in vehicle.BionicBendBeams do
                    bionicBendBeam.TextureSpeed = v22
                end
            end
        end
    end

    local flagBrakelightsEnabled = v7 < 1e-6

    if vehicle._flagBrakelightsEnabled ~= flagBrakelightsEnabled then
        vehicle._flagBrakelightsEnabled = flagBrakelightsEnabled
        VehicleUtils.setBrakelightsEnabled(Model, flagBrakelightsEnabled)
    end
end

function Heli.FallOutOfSkyEnd(vehicle)
    vehicle.IsFalling = nil
    vehicle.FellAt = nil
    vehicle.Velocity.MaxForce = Vector3.new(100000000, 100000000, 100000000)
end

function Heli.FallOutOfSky(vehicle)
    print("falling out of sky now")
    vehicle.FellAt = Time.GetNowSync()
    vehicle.IsFalling = true
    vehicle.Velocity.MaxForce = Vector3.new(100000000, 0, 100000000)
end

local t2 = {
    [Enum.KeyCode.W] = 1,
    [Enum.KeyCode.A] = 2,
    [Enum.KeyCode.S] = 3,
    [Enum.KeyCode.D] = 4,
    [Enum.KeyCode.Q] = 5,
    [Enum.KeyCode.E] = 6,
    [Enum.KeyCode.ButtonR2] = 6,
    [Enum.KeyCode.ButtonL2] = 5
}

function Heli.InputBegan(input)
    if input.UserInputType == Enum.UserInputType.Keyboard then
        local KeyCode = input.KeyCode

        if t2[KeyCode] then
            t1[t2[KeyCode]] = 1
        end
    end
end

function Heli.InputEnded(input)
    if input.UserInputType == Enum.UserInputType.Keyboard then
        local KeyCode = input.KeyCode

        if t2[KeyCode] then
            t1[t2[KeyCode]] = 0
        end
    end
end

function Heli.InputChanged(input)
    if input.UserInputType == Enum.UserInputType.Gamepad1 then
        local KeyCode = input.KeyCode

        if KeyCode == Enum.KeyCode.Thumbstick1 then
            local Position = input.Position
            local X = Position.X
            local Y = Position.Y

            t1[1] = Y > 0.22 and Y or 0
            t1[3] = Y < -0.22 and -Y or 0
            t1[2] = X < -0.22 and -X or 0
            t1[4] = X > 0.22 and X or 0
        elseif KeyCode == Enum.KeyCode.ButtonR2 or KeyCode == Enum.KeyCode.ButtonL2 then
            local Z = input.Position.Z

            t1[t2[KeyCode]] = Z > 0.1 and Z ^ 0.5 or 0
        end
    end
end

return function(p6)
    local em = p6.em

    Event = p6.Event
    Bomb.Init({
        Event = Event
    })
    HeliSpotlight:Start()

    function Heli.VehicleEnter(vehicle)
        local Passenger = vehicle.Passenger
        local Make = vehicle.Make

        if vehicle.CarSitTrack ~= nil then
            vehicle.CarSitTrack:Stop()
            vehicle.CarSitTrack:Destroy()
            vehicle.CarSitTrack = nil
        end

        if vehicle.Seat:FindFirstChild("SitAnim") then
            local CarSitAnimation = ReplicatedStorage.Resource.CarSitAnimation
            local track = LocalPlayer.Character.Humanoid:LoadAnimation(CarSitAnimation)

            track:AdjustSpeed(0)
            track:Play()
            vehicle.CarSitTrack = track
        end

        if Passenger then
            return
        end

        if vehicle.IsBlade or vehicle.IsLia or vehicle.IsDrone or vehicle.IsBionic then
            SetBladeEffectsVisible(vehicle.Model, true)
        end

        vehicle._enteredAt = os.clock()
        vehicle._flagBrakelightsEnabled = false
        t1 = { 0, 0, 0, 0, 0, 0 }
        vehicle.vForward = 0
        vehicle.vUp = 0
        vehicle.vHeading = 0

        if vehicle.IsHeli or vehicle.IsBlackHawk or vehicle.IsLittleBird then
            vehicle.PropAlpha = 0

            local n9 = 0
            local connection
            local OverrideSpinPropi = vehicle.OverrideSpinPropi and vehicle.OverrideSpinPropi + 1 or 0

            vehicle.OverrideSpinPropi = OverrideSpinPropi

            local function Heartbeat(dt)
                if not vehicle.Model.Parent then
                    connection:disconnect()

                    return
                end

                n9 += dt * 1 / 3

                if n9 >= 1 then
                    n9 = 1
                end

                vehicle.PropAlpha = n9
                SpinProp(vehicle, dt)

                if n9 >= 1 then
                    vehicle.OverrideSpinPropi = nil
                    connection:disconnect()
                end

                if vehicle.OverrideSpinPropi ~= OverrideSpinPropi then
                    connection:disconnect()
                end
            end

            connection = RunService.Heartbeat:connect(Heartbeat)
        end

        if vehicle.IsUFO or vehicle.IsDrone or vehicle.IsCrewCapsule then
            vehicle.OverrideSpringFadePropi = (vehicle.OverrideSpringFadePropi or 0) + 1
            vehicle.SpringSpinAlpha = Spring.new(0, 0, 1, 2)
            vehicle.SpringSpinAlpha:SetTarget(1)
        end

        if InputUtils.isTouch() and Make == "BlackHawk" then
            vehicle.CrossHair = CrossHair.Make()
            vehicle.CrossHair.Gui.Parent = Players.LocalPlayer.PlayerGui
            vehicle.seatMaid:GiveTask(function()
                vehicle.CrossHair:Destroy()
                vehicle.CrossHair = nil
            end)
        end

        if vehicle.FellAt ~= nil and Time.GetNowSync() - vehicle.FellAt < vehicle.DisableDuration then
            local FellAt = vehicle.FellAt

            Heli.FallOutOfSky(vehicle)
            vehicle.FellAt = FellAt
        end
    end

    function Heli.VehicleLeave(vehicle)
        if vehicle.CarSitTrack ~= nil then
            vehicle.CarSitTrack:Stop()
            vehicle.CarSitTrack:Destroy()
            vehicle.CarSitTrack = nil
        end

        if vehicle.Passenger then
            return
        end

        if vehicle.IsHeli or vehicle.IsBlackHawk or vehicle.IsLittleBird then
            local n10 = 0
            local connection
            local OverrideSpinPropi = vehicle.OverrideSpinPropi and vehicle.OverrideSpinPropi + 1 or 0

            vehicle.OverrideSpinPropi = OverrideSpinPropi

            local function Heartbeat(dt)
                if not vehicle.Model.Parent then
                    connection:disconnect()

                    return
                end

                n10 += dt * 1 / 1

                if n10 >= 1 then
                    n10 = 1
                end

                vehicle.PropAlpha = 1 - n10
                SpinProp(vehicle, dt)

                if n10 >= 1 then
                    vehicle.OverrideSpinPropi = nil
                    connection:disconnect()
                end

                if vehicle.OverrideSpinPropi ~= OverrideSpinPropi then
                    connection:disconnect()
                end
            end

            connection = RunService.Heartbeat:connect(Heartbeat)
        end

        if vehicle.IsUFO or vehicle.IsDrone or vehicle.IsCrewCapsule then
            local n11 = 0
            local connection
            local overrideSpringFadePropi = (vehicle.OverrideSpringFadePropi or 0) + 1

            vehicle.OverrideSpringFadePropi = overrideSpringFadePropi

            local function Heartbeat(dt)
                if not vehicle.Model.Parent then
                    connection:disconnect()

                    return
                end

                n11 += dt * 1 / 1

                if n11 >= 1 then
                    n11 = 1
                end

                local v1 = 1 - n11

                if vehicle.IsUFO then
                    Heli.SpinUFO(vehicle, dt, v1)
                elseif vehicle.IsDrone then
                    Heli.SpinDrone(vehicle, dt, v1)
                elseif vehicle.IsCrewCapsule then
                    Heli.SpinCrewCapsule(vehicle, dt, v1)
                end

                if n11 >= 1 then
                    vehicle.OverrideSpringFadePropi = nil
                    connection:disconnect()
                end

                if vehicle.OverrideSpringFadePropi ~= overrideSpringFadePropi then
                    connection:disconnect()
                end
            end

            connection = RunService.Heartbeat:connect(Heartbeat)
        end

        if vehicle.IsBlade or vehicle.IsLia or vehicle.IsDrone or vehicle.IsBionic then
            SetBladeEffectsVisible(vehicle.Model, false)
        end

        if vehicle.SpotlightMotor ~= nil then
            HeliSpotlight:Get(vehicle.SpotlightMotor):UnhookLocal()
        end

        vehicle.Rotate.AngularVelocity = Vector3.new(0, 0, 0)

        local RopePull = vehicle.Model.Preset:FindFirstChild("RopePull")

        if RopePull then
            RopePull.VectorForce.Force = Vector3.new(0, 0, 0)
        end

        if vehicle.RopePickupPacket ~= nil then
            vehicle.RopePickupPacket.Maid:Destroy()
            vehicle.RopePickupPacket = nil
        end

        VehicleUtils.setBrakelightsEnabled(vehicle.Model, false)
    end

    local CharacterAnim = require(ReplicatedStorage.Game.CharacterAnim)

    Heli.Roped = false

    function Heli.AttemptRopeDetach()
        assert(Heli.Roped)
        -- decoded: "hakjehki"
        Event:FireServer("h" .. ("bejkajq"):sub(2, 5):reverse():reverse():reverse() .. "" .. "" .. ("z0hc1"):sub(3, 3):reverse():reverse():reverse() .. "" .. "ki")
    end

    function em.ijd8fmsv(roped)
        Heli.Roped = roped

        for _, playingAnimationTrack in ipairs(LocalPlayer.Character.Humanoid:GetPlayingAnimationTracks()) do
            playingAnimationTrack:Stop()
        end

        local ropeGrabTrack = CharacterAnim.getRopeGrabTrack()

        if roped then
            ropeGrabTrack:Play()
        else
            ropeGrabTrack:Stop()
        end
    end

    local function AttemptDropRope()
        Event:FireServer("oy4x999r")
    end

    local CircleAction = UI.CircleAction

    local function Action(p7, p8)
        if p8 then
            -- decoded: "av23nt92"
            Event:FireServer(
                "a" .. ("w88zvf99"):sub(5, 5):reverse():reverse():reverse() .. "" .. "" .. ("iccj32d"):sub(5, 6):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("e9c3nzgs1"):sub(5, 5):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("wpitufda"):sub(4, 4):reverse() .. "" .. "92",
                p7.Part
            )

            return true
        end
    end

    local function AddedFun(part)
        local t3 = {
            Name = "Rope",
            Timed = true,
            Duration = 0.5,
            Dist = 15,
            Part = part,
            Callback = Action
        }

        CircleAction.Add(t3, part)
    end

    local function RemovedFun(ropePull)
        CircleAction.Remove(ropePull)
    end

    if not RunUtils.isTradeWorld() then
        for _, ropePull in next, CollectionService:GetTagged("RopePull") do
            local t4 = {
                Name = "Rope",
                Timed = true,
                Duration = 0.5,
                Dist = 15,
                Part = ropePull,
                Callback = Action
            }

            CircleAction.Add(t4, ropePull)
        end

        CollectionService:GetInstanceAddedSignal("RopePull"):Connect(AddedFun)
        CollectionService:GetInstanceRemovedSignal("RopePull"):Connect(RemovedFun)
    end

    local function ClampUnitVectorCone(cframe, localVector, p9)
        localVector = cframe:VectorToObjectSpace(localVector)

        local angle = math.acos(localVector.Z)
        local angle2 = math.atan2(localVector.Y, localVector.X)
        local clampedAngle = math.clamp(angle, 3.141592653589793 - p9, 3.141592653589793 + p9)

        return cframe:VectorToWorldSpace((Vector3.new(
            math.sin(clampedAngle) * math.cos(angle2),
            math.sin(clampedAngle) * math.sin(angle2),
            (math.cos(clampedAngle))
        )))
    end

    local function AttemptFireMissile()
        if RunUtils.isTradeWorld() then
            return false
        end

        local VehiclePacket = p6.GetVehiclePacket()

        if not VehiclePacket.IsBlackHawk then
            return false
        end

        local Missiles = VehiclePacket.Missiles

        if not Missiles then
            return false
        end

        local missileCooldown = VehicleWeaponUtils.getMissileCooldown(VehiclePacket.Make)
        local ServerTimeNow = workspace:GetServerTimeNow()

        if Missiles.LastMissile and ServerTimeNow - Missiles.LastMissile < missileCooldown then
            return false
        end

        Missiles.LastMissile = ServerTimeNow
        VehicleWeaponUtils.startLocalCooldown(VehiclePacket.Model, missileCooldown)

        local part = Missiles.Parts[Missiles.i]

        part.Transparency = 1
        task.delay(missileCooldown, function()
            part.Transparency = 0
        end)

        local v23 = part.CFrame * CFrame.Angles(0, 3.141592653589793, 0)
        local Velocity = part.Velocity
        local isTouch = InputUtils.isTouch()
        local MouseLocation

        if isTouch then
            local ViewportSize = CurrentCamera.ViewportSize

            MouseLocation = Vector3.new(ViewportSize.X * 0.5, ViewportSize.Y * 0.375, 0)
        else
            MouseLocation = UserInputService:GetMouseLocation()
        end

        local v24 = MouseLocation
        local X = v24.X
        local Y = v24.Y
        local ray = CurrentCamera:ViewportPointToRay(X, Y)
        local ignoreList = { VehiclePacket.Model, LocalPlayer.Character }
        local _, position = RayCast.RayIgnoreNonCollideWithIgnoreList(ray.Origin, ray.Direction, 999, ignoreList)
        local _CFrame = VehiclePacket.Model.Engine.CFrame
        local v25 = ClampUnitVectorCone(_CFrame, (position - v23.p).Unit, 1.0471975511965976)
        local _, position2 = RayCast.RayIgnoreNonCollideWithIgnoreList(v23.p, v25, 999, {
            VehiclePacket.Model,
            LocalPlayer.Character
        })
        local NowSync = Time.GetNowSync()

        -- decoded: "sd01naah"
        Event:FireServer(
            "s" .. "" .. ("erdgl3z"):sub(3, 3):reverse():reverse():reverse() .. "" .. "" .. ("tobwan10e"):sub(5, 8):reverse():reverse():reverse():reverse():reverse() .. "" .. "ah",
            v23,
            Velocity,
            position2,
            NowSync
        )
        Missile.LaunchMissile(v23, Velocity, position2, NowSync)
        Missiles.i = Missiles.i % #Missiles.Parts + 1
    end

    function em.sd01naah(p10, p11, p12, p13, p14, p15, p16)
        Missile.LaunchMissile(p10, p11, p12, p13, p14, p15, p16)
    end

    local function AttemptDropBomb()
        if RunUtils.isTradeWorld() then
            return false
        end

        local VehiclePacket = p6.GetVehiclePacket()
        local Missiles = VehiclePacket.Missiles

        if not Missiles then
            return false
        end

        local ServerTimeNow = workspace:GetServerTimeNow()

        if Missiles.LastBomb and ServerTimeNow - Missiles.LastBomb < VehicleWeaponConsts.BOMB_COOLDOWN then
            return false
        end

        local NowSync = Time.GetNowSync()
        local Model = VehiclePacket.Model
        local BoundingBox = Model.BoundingBox
        local v26 = BoundingBox.CFrame * CFrame.new(0, -BoundingBox.Size.Y * 0.5 + 4, -BoundingBox.Size.Z * 0.5 + 10)
        local Velocity = BoundingBox.Velocity

        if RayCast.RayIgnoreNonCollideWithIgnoreList(v26.p, Vector3.new(0, -1, 0), 10, { Model, LocalPlayer.Character }) then
            em.cacmb4z9({
                Text = "You need to be higher to drop a bomb."
            })

            return false
        end

        Missiles.LastBomb = ServerTimeNow
        VehicleWeaponUtils.startLocalCooldown(Model, VehicleWeaponConsts.BOMB_COOLDOWN)
        Bomb.DropBomb(v26, Velocity, NowSync, LocalPlayer)
        -- decoded: "p5y4g9b2"
        Event:FireServer("p" .. "" .. ("e9g4y5w5cf"):sub(2, 6):reverse() .. "" .. "b2", v26, Velocity, NowSync)
    end

    function em.p5y4g9b2(p17, p18, p19, p20)
        Bomb.DropBomb(p17, p18, p19, p20)
    end

    function Heli.attemptDropRope()
        AttemptDropRope()
    end

    function Heli.attemptFireMissile()
        AttemptFireMissile()
    end

    function Heli.attemptDropBomb()
        AttemptDropBomb()
    end

    function Heli.toggleHeadlights(vehicle)
        if vehicle.SpotlightMotor then
            local heliSpotlight = HeliSpotlight:Get(vehicle.SpotlightMotor)

            if heliSpotlight then
                heliSpotlight:RequestToggle()
            end
        else
            -- decoded: "jf0zgtjm"
            Event:FireServer(
                "j" .. "" .. ("jo6afn1"):sub(5, 5):reverse() .. "" .. "" .. ("mw0kj5u"):sub(3, 3):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("e3zi8s"):sub(3, 3):reverse() .. "" .. "" .. ("vgz3"):sub(2, 2):reverse() .. "" .. "tjm",
                "Lights"
            )
        end
    end

    function Heli.setUp(up)
        t1[6] = if up then 1 else 0
    end

    function Heli.setDown(down)
        t1[5] = if down then 1 else 0
    end

    Heli.SpotlightBinder = HeliSpotlight

    return Heli
end
