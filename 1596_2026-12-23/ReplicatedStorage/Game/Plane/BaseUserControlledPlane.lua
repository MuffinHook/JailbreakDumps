local CurrentCamera = workspace.CurrentCamera
local LocalPlayer = game:GetService("Players").LocalPlayer
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local PlayerModule
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local Spring = require(ReplicatedStorage.Std.Spring)
local Audio = require(ReplicatedStorage.Std.Audio)
local WheelWorld = require(ReplicatedStorage.Module.Wheel.WheelWorld)
local Wheel = require(ReplicatedStorage.Module.Wheel.Wheel)
local WheelLQ = require(ReplicatedStorage.Module.Wheel.WheelLQ)
local CharacterAnim = require(ReplicatedStorage.Game.CharacterAnim)
local ActionButtonService = require(ReplicatedStorage.ActionButton.ActionButtonService)
local DoorConsts = require(ReplicatedStorage.Door2.DoorConsts)
local DefaultActions = require(ReplicatedStorage.Game.DefaultActions)
local ActionButtonKeybindService = require(ReplicatedStorage.GameSettings.ActionButtonKeybindService)
local InputUtils = require(ReplicatedStorage.Std.InputUtils)
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local random = Random.new()
local abs = math.abs

local function RandomVector(p1)
    return (Vector3.new(
        p1 * (random:NextNumber() * 2 - 1),
        p1 * (random:NextNumber() * 2 - 1),
        p1 * (random:NextNumber() * 2 - 1)
    ))
end

local function SetHumanoidEnabled(humanoid, enabled)
    for _, enumItem in next, Enum.HumanoidStateType:GetEnumItems() do
        if enumItem ~= Enum.HumanoidStateType.Dead
            and enumItem ~= Enum.HumanoidStateType.None
            and enumItem ~= Enum.HumanoidStateType.Jumping then
            humanoid:SetStateEnabled(enumItem, enabled)
        end
    end
end

local BaseUserControlledPlane = {}

BaseUserControlledPlane.__ClassName = "BaseUserControlledPlane"
BaseUserControlledPlane.__index = BaseUserControlledPlane

function BaseUserControlledPlane.Init()
    PlayerModule = require(LocalPlayer.PlayerScripts:WaitForChild("PlayerModule"))
end

function BaseUserControlledPlane.new(p2, p3)
    local self = setmetatable({}, BaseUserControlledPlane)

    self.Id = p2.Id
    assert(self.Id)
    self.Mass = p2.Mass
    self.Maid = Maid.new()
    self.Model = p2.Model

    local Wing = self.Model.Skeleton.Wing
    local BoundingBox = self.Model.BoundingBox
    local VectorForce = Wing.VectorForce
    local AngularVelocity = Wing.AngularVelocity
    local Thrust = self.Model.Skeleton.Thrust
    local VectorForce2 = Thrust.VectorForce

    self.PartBoundingBox = BoundingBox
    self.PartWing = Wing
    self.WingVectorForce = VectorForce
    self.WingAngularVelocity = AngularVelocity
    self.PartThrust = Thrust
    self.ThrustVectorForce = VectorForce2
    self.AreaWing = Wing.Size.X * Wing.Size.Z
    self.Seats = {}
    self:SetupSeats()
    self.CorrectingRoll = false
    self.CorrectingRollFlag = false
    self.OnTakeoff = nil
    self.OnLanding = nil

    local const = {
        GRAVITY = 196.20000000000002,
        ANGULAR_MAXTORQUE_FLYING = 100000000,
        ANGULAR_MAXTORQUE_LANDING = 1000,
        COEFFICIENT_DRAG = 0.8,
        ROLL_ADJUSTMENT_TIMER = 0.1,
        JOYSTICK_RECENTER_MULTIPLIER = 0.95,
        MAX_THRUST = 700,
        CAMERA_SHAKE_MIN_GS = 1.5,
        CAMERA_SHAKE_COEFF_GS = 1,
        SOUND_RUMBLE_COEFF_GS = 0.3333333333333333,
        SOUND_BREATHING_MIN_GS = 1,
        SOUND_BREATHING_TIMER = 2,
        SOUND_BREATHING_DURATION = 3,
        SUSPENSION_HEIGHT_FRONT = 5,
        SUSPENSION_HEIGHT_BACK = 4,
        WHEEL_VISUAL_RADIUS_FRONT = 0.83,
        WHEEL_VISUAL_RADIUS_BACK = 0.83,
        THROTTLE_WHEEL_TURN_MIN = 0.2,
        THROTTLE_TAKEOFF = 0.4,
        HEIGHT_MAX = 5000,
        CAMERA_OFFSET_CF = CFrame.new(0, 8, 25)
    }

    if p3 then
        for key, value in next, p3 do
            assert(const[key], key)
            const[key] = value
        end
    end

    self.CONST = const
    self.Joystickx = 0
    self.Joysticky = 0
    self.InputYaw = 0
    self.Throttle = 0
    self._controlsEnabled = true

    return self
end

function BaseUserControlledPlane:SetupSeats()
    table.insert(self.Seats, {
        Driver = true,
        Part = self.Model:FindFirstChild("Seat")
    })
end

function BaseUserControlledPlane:SetParticlesEnabled(enabled)
    if not self.Model then
        return
    end

    local Particles = self.Model:FindFirstChild("Particles")

    if Particles then
        for _, child in next, Particles:GetChildren() do
            child:FindFirstChildOfClass("ParticleEmitter").Enabled = enabled
        end
    end
end

local function MountLocalPlayer(self, p7)
    local carSitTrack = CharacterAnim.getCarSitTrack()

    carSitTrack:Play()
    p7.Maid:GiveTask(function()
        carSitTrack:Stop()
    end)

    local Character = LocalPlayer.Character

    if Character then
        local Humanoid = Character:FindFirstChild("Humanoid")

        if Humanoid then
            SetHumanoidEnabled(Humanoid, false)
            Humanoid:ChangeState(Enum.HumanoidStateType.Seated)
        end
    end

    if not p7.Driver then
        return
    end

    local spring = Spring.new(Vector3.new(), Vector3.new(), 0.8, 30)
    local spring2 = Spring.new(Vector3.new(), Vector3.new(), 0.8, 20)
    local spring3 = Spring.new(0, 0, 0.6, 5)
    local spring4 = Spring.new(0, 0, 0.7, 5)
    local spring5 = Spring.new(0, 0, 0.95, 15)

    p7.CameraSpring = spring

    local clone = ReplicatedStorage.Resource.Plane.PlaneGui:Clone()

    clone.Parent = LocalPlayer.PlayerGui
    self.PlaneGui = clone

    local sound = Audio.ObjectLocal(clone, 3378049562, {
        Looped = true,
        Volume = 0,
        Pitch = 1
    })

    self.SoundRumble = sound

    local sound2 = Audio.ObjectLocal(clone, 3378078999, {
        Looped = true,
        Volume = 1.25
    })

    self.SoundWind = sound2

    local sound3 = Audio.ObjectLocal(clone, 9058670257, {
        Looped = true,
        Volume = 0
    })

    self.SoundBreathing = sound3

    local n1 = 0
    local n2 = 0
    local t1 = { 0, 0, 0, 0 }
    local lastTime = tick()
    local v1 = true
    local n3 = 0
    local n4 = 0
    local vector = Vector3.new()
    local n5 = 0

    local function updatePlaneHealth()
        if VehicleUtils.getTireHealth(self.Model) <= 0 then
            n2 = 0
        end
    end

    if VehicleUtils.getTireHealth(self.Model) <= 0 then
        n2 = 0
    end

    p7.Maid:GiveTask(VehicleUtils.getTireHealthChangedSignal(self.Model):Connect(updatePlaneHealth))
    self.IsFlying = false

    local v2 = false
    local v3

    local function RunTakeoff()
        self.IsFlying = true
        self.Model:FindFirstChild("SetIsFlyingRemote"):FireServer(self.IsFlying)

        if self.OnTakeoff then
            self.OnTakeoff()
        end

        Audio.ObjectLocal(clone, 3382610090)

        for _, value in next, self.WheelsConf do
            value.Wheel:Clear()
            value.Motor.C0 = CFrame.new()
        end

        spring3:SetTarget(1)
        self.WingAngularVelocity.MaxTorque = self.CONST.ANGULAR_MAXTORQUE_FLYING
        clone.Controls.Mouse.Visible = true
        clone.Controls.Altitude.Visible = true
        self:SetParticlesEnabled(true)
    end

    local function RunLanding()
        if self.IsFlying then
            Audio.ObjectLocal(clone, 3382610090)
        end

        self.IsFlying = false
        self.Model:FindFirstChild("SetIsFlyingRemote"):FireServer(self.IsFlying)

        if self.OnLanding then
            self.OnLanding()
        end

        spring3:SetTarget(0)
        self.WingAngularVelocity.MaxTorque = self.CONST.ANGULAR_MAXTORQUE_LANDING
        clone.Controls.Mouse.Visible = false
        clone.Controls.Altitude.Visible = false
        self:SetParticlesEnabled(false)
    end

    local function HeartbeatWing(dt)
        local PartWing = self.PartWing
        local CFrame = PartWing.CFrame
        local angle = math.asin(CFrame.LookVector.Y)

        if angle ~= angle then
            angle = 0
        end

        local angle2 = math.asin(CFrame.RightVector.Y)

        if angle2 ~= angle2 then
            angle2 = 0
        end

        self.ObservedPitch = angle
        self.ObservedRoll = angle2

        local COEFFICIENT_DRAG = self.IsFlying and self.CONST.COEFFICIENT_DRAG or 0.1
        local Velocity = PartWing.Velocity
        local dot = Velocity:Dot(Velocity)
        local v5 = COEFFICIENT_DRAG * 0.5 * dot * self.AreaWing
        local v6 = (self.IsFlying and math.cos(angle) * 0.95 or 0.1) * self.CONST.GRAVITY * self.Mass

        self.WingVectorForce.Force = if dot > 0.001 then v5 * -Velocity.Unit + v6 * Vector3.new(0, 1, 0) else Vector3.new(0, 0, 0)

        local v7 = spring5:Update()
        local v8 = 1 + -0.9 * v7
        local v9 = 1 + 2 * v7
        local y = if self.IsFlying then self.InputYaw * 0.5 else 0

        self.WingAngularVelocity.AngularVelocity = Vector3.new(n4 * 3 * v8, y, n3 * 2.5 * v9)
        self.ObservedAcceleration = ((Velocity - vector) / dt).Magnitude
        vector = Velocity
    end

    local n6 = 0

    local function HeartbeatThrust(_)
        local CFrame = self.PartThrust.CFrame
        local v10 = n2 < 0.3333333333333333 and n2 / 3 or n2 * n2
        local now = tick()

        if CFrame.Y > self.CONST.HEIGHT_MAX then
            v10 = 0
            n6 = now
        end

        if now - n6 < 5 then
            v10 = 0
        end

        local v11 = v10 * self.CONST.MAX_THRUST

        self.ThrustVectorForce.Force = CFrame.LookVector * self.Mass * v11
    end

    local function HeartbeatSounds(dt)
        local v12 = self.ObservedAcceleration / self.CONST.GRAVITY

        if self.IsFlying == false then
            v12 = 0
        end

        local v13 = 1 - math.exp(-v12 * self.CONST.SOUND_RUMBLE_COEFF_GS)

        sound.Volume = v13 * 2

        local v14 = spring3:Update()

        sound2.Volume = (1.25 - v13 * 0.2) * (0.2 + 0.8 * v14)

        if self.CONST.SOUND_BREATHING_MIN_GS < v12 then
            n5 += dt
        else
            n5 = 0
        end

        if self.CONST.SOUND_BREATHING_TIMER < n5 then
            n1 = self.CONST.SOUND_BREATHING_DURATION
        end

        n1 -= dt

        if n1 > 0 then
            sound3.Volume = (1 - math.exp(-n1)) * 0.4
        end
    end

    local function HeartbeatWheels(p9)
        if self.IsFlying == false then
            local v15 = spring4:Update()

            for _, value in next, self.WheelsConf do
                local v16 = value.Front and n2 < self.CONST.THROTTLE_WHEEL_TURN_MIN and v15 * 3.141592653589793 * 0.2
                    or 0
                local v17, v18 = value.Wheel:Update(p9, v16)

                if value.DoorModel and value.DoorModel:GetAttribute(DoorConsts.OPEN_ATTR_NAME) == true then
                    v17 = 0
                    v18 = 0
                end

                value.Motor.C0 = CFrame.Angles(-v18, -v16, 0) * CFrame.new(0, -v17, 0)
                value.MotorArm.C1 = CFrame.new(0, v17, 0) * CFrame.Angles(0, v16, 0) * value.ArmOffset
            end
        end
    end

    local v4 = n2
    local lastTime2 = tick()

    local function HeartbeatControls(dt)
        local now = tick()
        local v19 = t1[1] - t1[3]

        if VehicleUtils.getTireHealth(self.Model) <= 0 then
            v19 = 0
        end

        local isTouch = InputUtils.isTouch()
        local inputYaw

        if isTouch then
            local MoveVector = PlayerModule:GetControls():GetMoveVector()

            if MoveVector.Magnitude > 1 then
                MoveVector = MoveVector.Unit
            end

            local v21 = -MoveVector.X
            local v22 = -MoveVector.Z

            n3 = v21
            n4 = v22
            inputYaw = spring4:SetTarget(n3)
        else
            inputYaw = spring4:Update()
        end

        if v19 > 0 then
            n2 += dt * 0.2
            lastTime2 = now
        elseif v19 < 0 then
            n2 -= dt * 0.2
            lastTime2 = now
        end

        if now - lastTime2 > 1 and not (self.CONST.THROTTLE_TAKEOFF < n2) and n2 > 0.15 then
            n2 -= dt * 0.1
        end

        if n2 < -0.06666666666666667 then
            n2 = -0.06666666666666667
        end

        if n2 > 1 then
            n2 = 1
        end

        if v4 < self.CONST.THROTTLE_TAKEOFF and self.CONST.THROTTLE_TAKEOFF <= n2 then
            RunTakeoff()
        elseif self.CONST.THROTTLE_TAKEOFF < v4 and n2 <= self.CONST.THROTTLE_TAKEOFF then
            RunLanding()
        end

        v4 = n2

        local v20 = math.min(dt * 60, 4)
        local elapsed = now - lastTime

        if self.CONST.ROLL_ADJUSTMENT_TIMER < elapsed then
            n3 += -self.ObservedRoll * 0.1 * (1 - math.exp(-(elapsed - self.CONST.ROLL_ADJUSTMENT_TIMER))) * v20
        end

        if v1 then
            local v23 = self.CONST.JOYSTICK_RECENTER_MULTIPLIER ^ v20

            n3 *= v23
            n4 *= v23
        end

        if n3 < -1 then
            n3 = -1
        end

        if n3 > 1 then
            n3 = 1
        end

        if n4 < -1 then
            n4 = -1
        end

        if n4 > 1 then
            n4 = 1
        end

        if inputYaw < -1 then
            inputYaw = -1
        end

        if inputYaw > 1 then
            inputYaw = 1
        end

        self.Joystickx = n3
        self.Joysticky = n4
        self.InputYaw = inputYaw
        self.Throttle = n2
    end

    local function HeartbeatUI(_)
        local v24 = n3
        local v25 = n4
        local v26 = (v24 * v24 + v25 * v25) ^ 0.5

        if v26 > 1 then
            v24 /= v26
            v25 /= v26
        end

        local v27 = v24 * 0.9
        local v28 = v25 * 0.9

        clone.Controls.Mouse.Dot.Position = UDim2.new(-v27 * 0.5 + 0.5, 0, -v28 * 0.5 + 0.5, 0)
        clone.Controls.Altitude.Text = ("%04d"):format(self.PartWing.Position.Y)
        clone.Controls.Throttle.Value.Size = UDim2.new(1, 0, n2, 0)
        clone.Controls.Throttle.Value.Position = UDim2.new(0, 0, 1 - n2, 0)
    end

    local function Heartbeat(dt)
        HeartbeatControls(dt)
        HeartbeatWing(dt)
        HeartbeatThrust(dt)
        HeartbeatSounds(dt)
        HeartbeatWheels(dt)
        HeartbeatUI(dt)
    end

    p7.Maid:GiveTask(RunService.Heartbeat:Connect(Heartbeat))

    local n7 = 70

    local function RenderSteppedCamera(_)
        local alpha = spring3:Update()

        if self.IsFlying then
            if not v2 then
                v2 = true
                v3 = self.PartWing.CFrame:toObjectSpace(CurrentCamera.CFrame)
                CurrentCamera.CameraType = Enum.CameraType.Scriptable
            end
        elseif v2 and alpha < 0.001 then
            v2 = false
            CurrentCamera.CameraType = Enum.CameraType.Custom
            CurrentCamera.CFrame = self.PartWing.CFrame * v3
        end

        local mouseIconEnabled = not self.IsFlying or not self._controlsEnabled

        UserInputService.MouseIconEnabled = mouseIconEnabled

        if mouseIconEnabled then
            if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
                UserInputService.MouseBehavior = Enum.MouseBehavior.Default
            end
        elseif UserInputService.MouseBehavior ~= Enum.MouseBehavior.LockCenter then
            UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
        end

        local n8 = 70

        if v2 then
            n8 = math.clamp((self.PartWing.Velocity:Dot(self.PartWing.CFrame.LookVector) - 50) / 300, 0, 1) * 20 + 70

            local target = Vector3.new(n3 * -2, n4 * 2, 0)
            local v29 = spring:SetTarget(target)
            local v30 = spring2:SetTarget(target)
            local _CFrame = self.PartWing.CFrame
            local start = v3
            local goal = self.CONST.CAMERA_OFFSET_CF * CFrame.new(v29) * CFrame.Angles(-v30.y * 0.02, v30.x * 0.02, 0)

            if not self.Model:GetAttribute("IsCameraLocked") then
                CurrentCamera.CFrame = _CFrame * start:Lerp(goal, alpha)
            end

            local v31 = self.ObservedAcceleration / self.CONST.GRAVITY

            if self.CONST.CAMERA_SHAKE_MIN_GS < v31 then
                local v32 = (1 - math.exp(-(v31 - self.CONST.CAMERA_SHAKE_MIN_GS) * self.CONST.CAMERA_SHAKE_COEFF_GS)) * 15

                spring:Accelerate((Vector3.new(
                    v32 * (random:NextNumber() * 2 - 1),
                    v32 * (random:NextNumber() * 2 - 1),
                    v32 * (random:NextNumber() * 2 - 1)
                )))
            end
        end

        n7 += (n8 - n7) * 0.7
        CurrentCamera.FieldOfView = n7
    end

    local function RenderStepped(dt)
        RenderSteppedCamera(dt)
    end

    p7.Maid:GiveTask(RunService.RenderStepped:Connect(RenderStepped))

    local t2 = {
        [Enum.KeyCode.A] = 2,
        [Enum.KeyCode.D] = 4,
        [Enum.KeyCode.ButtonR2] = 1,
        [Enum.KeyCode.ButtonL2] = 3
    }

    local function InputBegan(input, gameProcessed)
        if gameProcessed then
            return false
        end

        if input.UserInputType == Enum.UserInputType.Keyboard then
            if ActionButtonKeybindService.matchesInput("scope", input.KeyCode) then
                spring5:SetTarget(1)
            elseif ActionButtonKeybindService.matchesInput("handbrake", input.KeyCode) then
                for _, value in next, self.WheelsConf do
                    if not value.Front then
                        value.Wheel:SetForwardFriction(3)
                    end
                end
            end
        end

        if t2[input.KeyCode] then
            t1[t2[input.KeyCode]] = 1

            local target = t1[2] - t1[4]

            spring4:SetTarget(target)
        end
    end

    p7.Maid:GiveTask(UserInputService.InputBegan:Connect(InputBegan))

    local function InputEnded(input, gameProcessed)
        if gameProcessed then
            return false
        end

        if input.UserInputType == Enum.UserInputType.Keyboard then
            if ActionButtonKeybindService.matchesInput("scope", input.KeyCode) then
                spring5:SetTarget(0)
            elseif ActionButtonKeybindService.matchesInput("handbrake", input.KeyCode) then
                for _, value in next, self.WheelsConf do
                    value.Wheel:SetForwardFriction(0.02)
                end
            end
        end

        if t2[input.KeyCode] then
            t1[t2[input.KeyCode]] = 0

            local target = t1[2] - t1[4]

            spring4:SetTarget(target)
        end
    end

    p7.Maid:GiveTask(UserInputService.InputEnded:Connect(InputEnded))

    local spring6 = Spring.new(Vector3.new(), Vector3.new(), 0.8, 20)

    local function InputChanged(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            n3 -= input.Delta.X * 0.015
            n4 -= input.Delta.Y * 0.015
            lastTime = tick()
            v1 = true
        elseif input.UserInputType == Enum.UserInputType.Gamepad1 then
            local KeyCode = input.KeyCode

            if KeyCode == Enum.KeyCode.Thumbstick1 then
                local function isJoyStickActive()
                    local Position = input.Position
                    local v34 = spring6:SetTarget(Position)
                    local X = v34.X
                    local Y = v34.Y

                    return abs(X) > 0.24 or abs(Y) > 0.24, X, Y
                end

                local Position = input.Position
                local v33 = spring6:SetTarget(Position)
                local X2 = v33.X
                local Y2 = v33.Y

                if (abs(X2) > 0.24 or abs(Y2) > 0.24) and not p7.Maid.joystickActiveThread then
                    local function update()
                        local Position = input.Position
                        local v35 = spring6:SetTarget(Position)
                        local X = v35.X
                        local Y = v35.Y
                        local v36 = abs(X) > 0.24 or abs(Y) > 0.24

                        if not v36 then
                            p7.Maid.joystickActiveThread = nil
                        end

                        lastTime = tick()
                        v1 = not v36
                        n3 = if abs(X) > 0.24 then -X * abs(X) else 0
                        n4 = if abs(Y) > 0.24 then Y * abs(Y) else 0
                    end

                    update()
                    p7.Maid.joystickActiveThread = RunService.Heartbeat:Connect(update)
                end
            elseif KeyCode == Enum.KeyCode.Thumbstick2 then
                local function isJoyStick2Active()
                    local X = input.Position.X

                    return abs(X) > 0.24, X
                end

                local X2 = input.Position.X

                if abs(X2) > 0.24 and not p7.Maid.joystickActiveThread then
                    local function update()
                        local X = input.Position.X

                        if not (abs(X) > 0.24) then
                            p7.Maid.joystick2ActiveThread = nil
                        end

                        spring4:SetTarget(if abs(X) > 0.24 then -X * abs(X) else 0)
                    end

                    local X2 = input.Position.X

                    if not (abs(X2) > 0.24) then
                        p7.Maid.joystick2ActiveThread = nil
                    end

                    spring4:SetTarget(if abs(X2) > 0.24 then -X2 * abs(X2) else 0)
                    p7.Maid.joystick2ActiveThread = RunService.Heartbeat:Connect(update)
                end
            elseif KeyCode == Enum.KeyCode.ButtonR2 or KeyCode == Enum.KeyCode.ButtonL2 then
                local Z = input.Position.Z

                t1[t2[KeyCode]] = Z > 0.05 and Z ^ 0.5 or 0
            end
        end
    end

    p7.Maid:GiveTask(UserInputService.InputChanged:Connect(InputChanged))

    local wheelWorld = WheelWorld.new()

    wheelWorld:SetModel(self.Model)

    for _, value in next, self.WheelsConf do
        local front = value.PartNode.CFrame:toObjectSpace(self.PartBoundingBox.CFrame).Z > 0
        local wheel = Wheel.new(value.PartNode)

        wheel:SetSpringConstants(2, 3)
        wheel:SetGravity(workspace.Gravity - 0.1 * self.CONST.GRAVITY)

        if front then
            wheel:SetVisualRadius(self.CONST.WHEEL_VISUAL_RADIUS_FRONT)
            wheel:SetSuspensionHeight(self.CONST.SUSPENSION_HEIGHT_FRONT)
        else
            wheel:SetVisualRadius(self.CONST.WHEEL_VISUAL_RADIUS_BACK)
            wheel:SetSuspensionHeight(self.CONST.SUSPENSION_HEIGHT_BACK)
        end

        value.Front = front
        value.Wheel = wheel
        wheelWorld:AddWheel(wheel)
    end

    p7.Maid:GiveTask(wheelWorld)

    local function ThrottleUpPress()
        t1[1] = 1
    end

    local function ThrottleUpRelease()
        t1[1] = 0
    end

    local function ThrottleDownPress()
        t1[3] = 1
    end

    local function ThrottleDownRelease()
        t1[3] = 0
    end

    p7.Maid:GiveTask(ActionButtonService.add({
        name = "forward",
        primary = true,
        priority = 1000,
        saturateTo = 0,
        image = "rbxassetid://7858765663",
        keyCodes = { Enum.KeyCode.W, Enum.KeyCode.ButtonR2 },
        onPressed = function(userInputType)
            if userInputType ~= Enum.UserInputType.Gamepad1 then
                t1[1] = 1
            end
        end,
        onReleased = function(userInputType)
            if userInputType ~= Enum.UserInputType.Gamepad1 then
                t1[1] = 0
            end
        end
    }))
    p7.Maid:GiveTask(ActionButtonService.add({
        name = "backward",
        primary = true,
        priority = 700,
        saturateTo = 0,
        image = "rbxassetid://7858764373",
        keyCodes = { Enum.KeyCode.S, Enum.KeyCode.ButtonL2 },
        onPressed = function(userInputType)
            if userInputType ~= Enum.UserInputType.Gamepad1 then
                t1[3] = 1
            end
        end,
        onReleased = function(userInputType)
            if userInputType ~= Enum.UserInputType.Gamepad1 then
                t1[3] = 0
            end
        end
    }))
    ActionButtonService.setButtonPrimary(DefaultActions.jumpButton, false)
    p7.Maid:GiveTask(function()
        ActionButtonService.setButtonPrimary(DefaultActions.jumpButton, true)
    end)
    p7.Maid:GiveTask(clone)
    clone.Controls.Visible = true
    clone.Controls.Throttle.Line.Position = UDim2.new(0, -2, 1 - self.CONST.THROTTLE_TAKEOFF, 1)
    RunLanding()
end

local function MountThirdPlayer(self, _, p14)
    if not p14.Driver then
        return
    end

    local function HeartbeatWheels(p15)
        for _, value in next, self.WheelsConf do
            local v37, v38 = value.Wheel:Update(p15)

            value.Motor.C0 = CFrame.Angles(-v38, 0, 0) * CFrame.new(0, -v37, 0)
            value.MotorArm.C1 = CFrame.new(0, v37, 0) * CFrame.Angles(0, 0, 0) * value.ArmOffset
        end
    end

    local function Heartbeat(dt)
        HeartbeatWheels(dt)
    end

    p14.Maid:GiveTask(RunService.Heartbeat:Connect(Heartbeat))

    local wheelWorld = WheelWorld.new()

    wheelWorld:SetModel(self.Model)

    for _, value in next, self.WheelsConf do
        local front = value.PartNode.CFrame:toObjectSpace(self.PartWing.CFrame).Z > 0
        local wheelLQ = WheelLQ.new(value.PartNode)

        if front then
            wheelLQ:SetVisualRadius(self.CONST.WHEEL_VISUAL_RADIUS_FRONT)
            wheelLQ:SetSuspensionHeight(self.CONST.SUSPENSION_HEIGHT_FRONT)
        else
            wheelLQ:SetVisualRadius(self.CONST.WHEEL_VISUAL_RADIUS_BACK)
            wheelLQ:SetSuspensionHeight(self.CONST.SUSPENSION_HEIGHT_BACK)
        end

        value.Front = front
        value.Wheel = wheelLQ
        wheelWorld:AddWheel(wheelLQ)
    end

    p14.Maid:GiveTask(wheelWorld)
end

function BaseUserControlledPlane.MountPlayer(self, player, p17)
    if player == LocalPlayer then
        MountLocalPlayer(self, p17)
    else
        MountThirdPlayer(self, player, p17)
    end

    return true
end

local function UnmountLocalPlayer(self, seat)
    local Character = LocalPlayer.Character

    if Character then
        local Humanoid = Character:FindFirstChild("Humanoid")

        if Humanoid then
            SetHumanoidEnabled(Humanoid, true)
            Humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
    end

    if not seat.Driver then
        return
    end

    self.ThrustVectorForce.Force = Vector3.new()
    self.WingVectorForce.Force = Vector3.new()
    self.WingAngularVelocity.AngularVelocity = Vector3.new()
    self.WingAngularVelocity.MaxTorque = 0
    self.SoundRumble:Destroy()
    self.SoundRumble = nil
    self.SoundWind:Destroy()
    self.SoundWind = nil
    self.SoundBreathing:Destroy()
    self.SoundBreathing = nil
    UserInputService.MouseIconEnabled = true
    UserInputService.MouseBehavior = Enum.MouseBehavior.Default
    self:SetParticlesEnabled(false)
    CurrentCamera.CameraType = Enum.CameraType.Custom
    CurrentCamera.FieldOfView = 70
end

local function UmmountThirdPlayer(_, _, _)
end

function BaseUserControlledPlane.UnmountSeat(self, seat)
    assert(seat)
    assert(seat.Occupied)

    if seat.Player ~= nil then
        if seat.Player == LocalPlayer then
            UnmountLocalPlayer(self, seat)
        else
        end
    end
end

function BaseUserControlledPlane:SetControlsEnabled(controlsEnabled)
    self._controlsEnabled = controlsEnabled
end

function BaseUserControlledPlane:Destroy()
    if self.Maid then
        self.Maid:Destroy()
        self.Maid = nil
    end
end

return BaseUserControlledPlane
