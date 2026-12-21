game:GetService("GuiService")
local Players = game:GetService("Players")
local CurrentCamera = workspace.CurrentCamera
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TankUtils = require(script.Parent.TankUtils)
local Maid = require(ReplicatedStorage.Std.Maid)
local Audio = require(ReplicatedStorage.Std.Audio)
local Signal = require(ReplicatedStorage.Std.Signal)
local Enumer = require(ReplicatedStorage.Std.Enumer)
local Spring = require(ReplicatedStorage.Std.Spring)
local Raycast = require(ReplicatedStorage.Std.Raycast)
local AccelTween = require(ReplicatedStorage.Std.AccelTween)
local CharacterUtils = require(ReplicatedStorage.Std.CharacterUtils)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local DrivingControls = require(ReplicatedStorage.DrivingControls.DrivingControls)
local ManifestBinder = require(ReplicatedStorage.ManifestBinder)
local MilitaryTurretUtils = require(ReplicatedStorage.Game.MilitaryTurret.MilitaryTurretUtils)
local ActionButtonService = require(ReplicatedStorage.ActionButton.ActionButtonService)
local WheelWorld = require(ReplicatedStorage.Module.Wheel.WheelWorld)
local Wheel = require(ReplicatedStorage.Module.Wheel.Wheel)
local Missile = require(ReplicatedStorage.Game.Missile)
local Time = require(ReplicatedStorage.Module.Time)
local InputUtils = require(ReplicatedStorage.Std.InputUtils)
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local v1 = Enumer({ "Wheel", "Front", "Gear" })
local Tank = {}

Tank.__index = Tank

function Tank.new(obj, manifest)
    local self = {}

    setmetatable(self, Tank)
    self.obj = obj
    self.manifest = manifest
    self._maid = Maid.new()
    self._onGunnerSeatLeft = Signal.new()
    self._gunnerMaid = Maid.new()
    self._maid:GiveTask(self._gunnerMaid)
    self._lastShoot = 0
    self.mobileInputObject = nil
    self._flagBrakelightsEnabled = false
    self:_handleIdleUpdate()
    self:_listenSeats("Seat")
    self:_listenSeats("Passenger")
    self:_listenNetwork()

    return self
end

function Tank._listenSeats(self, p3)
    self._maid:GiveTask(RxInstanceUtils.observeChildrenNamed(self.obj, p3, function(p4, maid)
        maid:GiveTask(RxInstanceUtils.observeOneChildNamed(p4, "PlayerName", function(playerName, maid)
            self:_handlePlayerNameChanged(p4, playerName, maid)
            maid:GiveTask(playerName.Changed:Connect(function()
                self:_handlePlayerNameChanged(p4, playerName, maid)
            end))
        end))
    end))
end

function Tank._handlePlayerNameChanged(self, p6, playerName, p7)
    local Value = playerName.Value
    local child = Players:FindFirstChild(Value)

    if child then
        local maid = Maid.new()

        p7.seatMaid = maid
        self:_handleSeated(child, maid, p6)
    else
        p7.seatMaid = nil
    end
end

function Tank._getMouseLocation(self)
    if InputUtils.isTouch() then
        local ViewportSize = CurrentCamera.ViewportSize

        return (Vector2.new(ViewportSize.X * 0.5, ViewportSize.Y * 0.5))
    end

    return (UserInputService:GetMouseLocation())
end

function Tank._transformLocalMousePosition(self, position)
    return position
end

function Tank._getIgnoreList(self)
    return { self.obj }
end

function Tank._projectMouseLocationToWorld(self, p12)
    local ray = CurrentCamera:ViewportPointToRay(p12.x, p12.y)

    self.raycastParams.FilterDescendantsInstances = self:_getIgnoreList()

    local hit = Raycast.collidable(ray.Origin, ray.Direction, 999, self.raycastParams)
    local Position = hit and hit.Position or ray.Origin + ray.Direction * 999

    return self:_transformLocalMousePosition(Position), ray.Direction
end

function Tank._getMouseWorldPosition(self)
    return self:_projectMouseLocationToWorld(self:_getMouseLocation())
end

function Tank._flip(self)
    local PrimaryPart = self.obj.PrimaryPart
    local LookVector = PrimaryPart.CFrame.LookVector
    local direction = LookVector:Cross(Vector3.new(0, 1, 0)).Unit

    self.obj:SetPrimaryPartCFrame(CFrame.fromMatrix(PrimaryPart.Position, direction, Vector3.new(0, 1, 0), -LookVector))
end

function Tank._handleSeated(self, child, maid, p16)
    if p16.Name == "Seat" then
        self:_handleSeatedDriver(child, maid)
    end

    maid:GiveTask(self._onGunnerSeatLeft:Connect(function(_)
        self:_checkIfThisPlayerIsGunner(child, maid)
    end))
    self:_checkIfThisPlayerIsGunner(child, maid)
end

function Tank._checkIfThisPlayerIsGunner(self, child, maid)
    local gunner = TankUtils.getGunner(self.obj)

    if gunner ~= child then
        return
    end

    if gunner and gunner ~= self._currentGunner then
        self._currentGunner = gunner
        self:_handleSeatedGunner(gunner, maid)
    end
end

function Tank._handleSeatedGunner(self, player, p20)
    local isLocalPlayer = player == Players.LocalPlayer
    local maid = Maid.new()

    self._maid.gunnerMaid = maid
    p20:GiveTask(function()
        if self._maid.gunnerMaid ~= maid then
            return
        end

        self._currentGunner = nil
        self._maid.gunnerMaid = nil
        self._onGunnerSeatLeft:Fire(nil)
    end)

    local sound = Audio.ObjectLocal(self.obj.PrimaryPart, 8206012878, {
        Volume = 0,
        Pitch = 1,
        Looped = true
    })

    maid:GiveTask(function()
        Audio.promiseFadeTo(sound, 0, 0.5):andThen(function()
            sound:Destroy()
        end)
    end)

    local raycastParams = RaycastParams.new()

    raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
    raycastParams.FilterDescendantsInstances = self:_getIgnoreList()
    raycastParams.IgnoreWater = true
    self.raycastParams = raycastParams

    local topMotor = self.manifest.topMotor
    local gunMotor = self.manifest.gunMotor

    if not self._lastPitch then
        self._lastPitch = 0
    end

    if not self._lastYaw then
        self._lastYaw = 0
    end

    if not self._pitchAccel then
        self._pitchAccel = AccelTween.new(20)
    end

    if not self._yawAccel then
        self._yawAccel = AccelTween.new(15)
    end

    if not self._kickSpring then
        self._kickSpring = Spring.new(0, 0, 0.5, 15)
    end

    local lastTime = os.clock()
    local v2 = false

    maid:GiveTask(RunService.Heartbeat:Connect(function()
        if isLocalPlayer then
            if v2 then
                local cframe = topMotor.Part1.CFrame * topMotor.C0:Inverse()
                local mouseWorldPosition = self:_getMouseWorldPosition()
                local localPoint = cframe:PointToObjectSpace(mouseWorldPosition)
                local angle = math.atan2(-localPoint.x, -localPoint.z)
                local localPoint2 = (cframe * CFrame.Angles(0, angle, 0) * gunMotor.C0:Inverse()):PointToObjectSpace(mouseWorldPosition)
                local angle2 = math.atan2(localPoint2.y, -localPoint2.z)

                self._lastYaw = self._lastYaw + MilitaryTurretUtils.shortAngleDist(self._lastYaw, angle)
                self._lastPitch = math.clamp(angle2, -0.2617993877991494, 0.5235987755982988)
            end

            local now = os.clock()

            if now - lastTime > 0.06666666666666667 then
                lastTime = now
                self.manifest.replicateRingRemote:FireServer(self._lastYaw, self._lastPitch)
            end
        end

        if self._yawAccel.t ~= self._lastYaw then
            self._yawAccel.t = self._lastYaw
        end

        if self._pitchAccel.t ~= self._lastPitch then
            self._pitchAccel.t = self._lastPitch
        end

        sound.Volume = (math.clamp(math.abs(self._yawAccel.v) / 4, 0, 1) * 0.9 + 0.1) * 0.8

        local p = self._yawAccel.p
        local p2 = self._pitchAccel.p
        local kick = self._kickSpring:Update()

        topMotor.C1 = topMotor.C0:Inverse() * CFrame.Angles(0, p, 0) * topMotor.C0
        gunMotor.C1 = gunMotor.C0:Inverse() * CFrame.Angles(p2, 0, 0) * CFrame.new(0, 0, kick) * gunMotor.C0
    end))

    if isLocalPlayer then
        local function shoot()
            if self.obj:GetAttribute("TankDisabled") == true then
                return
            end

            if Players.LocalPlayer:GetAttribute("MissileCount") <= 0
                and not Players.LocalPlayer.Character:GetAttribute("TankRoyaleAlive") then
                VehicleUtils.promptMissileBuy()

                return false
            end

            local now = os.clock()

            if now - self._lastShoot < 1 / self.obj:GetAttribute("MissileLaunchHz") then
                return
            end

            self._lastShoot = now

            local Part0 = gunMotor.Part0
            local _CFrame = Part0.CFrame
            local hit = Raycast.collidable(_CFrame.p, _CFrame.LookVector, 999, self.raycastParams)
            local Position = hit and hit.Position or _CFrame.p + _CFrame.LookVector * 999
            local cframe = _CFrame * CFrame.new(0, 0, -14)
            local Velocity = Part0.Velocity
            local NowSync = Time.GetNowSync()

            self:_launchMissile(cframe, Velocity, Position, NowSync)

            local p = self._yawAccel.p
            local p2 = self._pitchAccel.p

            self.manifest.shootRemote:FireServer(p, p2, Position, NowSync)
        end

        maid:GiveTask(ActionButtonService.add({
            name = "missile",
            priority = 350,
            image = "rbxassetid://4939740665",
            keyCodes = { Enum.KeyCode.F, Enum.KeyCode.ButtonX },
            onPressed = function()
                shoot()
            end
        }))
        maid:GiveTask(UserInputService.InputBegan:Connect(function(mobileInputObject, gameProcessed)
            if gameProcessed then
                return
            end

            if mobileInputObject.UserInputType == Enum.UserInputType.MouseButton1 then
                v2 = true
            elseif mobileInputObject.UserInputType == Enum.UserInputType.Touch then
                self._mobileInputObject = mobileInputObject
            end
        end))
        maid:GiveTask(UserInputService.InputEnded:Connect(function(input, gameProcessed)
            if gameProcessed then
                return
            end

            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                v2 = false
            elseif input.UserInputType == Enum.UserInputType.Touch and self._mobileInputObject ~= input then
            end
        end))
        maid:GiveTask(ActionButtonService.add({
            name = "scope",
            priority = 975,
            image = "rbxassetid://4939736720",
            touchIsToggle = true,
            keyCodes = { Enum.KeyCode.Q, Enum.KeyCode.ButtonL1 },
            onPressed = function()
                self._mobileInputObject = nil
                v2 = true
            end,
            onReleased = function()
                v2 = false
            end
        }))
    end
end

function Tank._updateTreads(self, wheelWorld, dt)
    local t1 = {}
    local t2 = {}
    local t3 = {}
    local n1 = 0
    local n2 = 0
    local n3 = 0
    local n4 = 0

    for _, wheel in ipairs(wheelWorld.Wheels) do
        local _isRight = wheel._isRight
        local v3, v4, v5 = wheel:Update(dt, 0)

        wheel.wheelMotor.C1 = CFrame.new(0, v3, 0) * CFrame.Angles(v4, 0, 0)
        t1[wheel.PartNode] = v3
        t2[wheel.PartNode] = wheel.treadType
        t3[wheel.PartNode] = wheel.fakeTreadMotor

        if wheel.fakeTreadMotor then
            wheel.fakeTreadMotor.C1 = CFrame.new(0, v3, 0)
        end

        if _isRight then
            n3 += v5
            n4 += 1
        else
            n1 += v5
            n2 += 1
        end
    end

    n3 /= n4
    n1 /= n2

    for _, wheel in ipairs(wheelWorld.Wheels) do
        local PartNode = wheel.PartNode
        local treadToTarget = wheel.treadToTarget
        local v6 = t1[PartNode]
        local v7 = t1[treadToTarget]
        local position = if t2[PartNode] == v1.Wheel then PartNode.CFrame * Vector3.new(0, v6 - wheel.RadiusVisual + 0.1, 0)
            elseif t2[PartNode] == v1.Gear then t3[PartNode].Part0.Bottom.WorldPosition
            elseif t2[PartNode] == v1.Front then t3[PartNode].Part0.Top.WorldPosition
            else nil
        local target = if t2[treadToTarget] == v1.Wheel then treadToTarget.CFrame * Vector3.new(0, v7 - wheel.RadiusVisual + 0.1, 0)
            elseif t2[treadToTarget] == v1.Gear then t3[treadToTarget].Part0.Top.WorldPosition
            elseif t2[treadToTarget] == v1.Front then t3[treadToTarget].Part0.Bottom.WorldPosition
            else nil
        local distance = (position - target).Magnitude
        local cframe = CFrame.lookAt(position, target, self.obj.PrimaryPart.CFrame.UpVector) * CFrame.new(0, 0, -distance * 0.5)

        wheel.treadMotor.C1 = PartNode.CFrame:ToObjectSpace(cframe)

        local Part0 = wheel.treadMotor.Part0

        Part0.Size = Vector3.new(Part0.Size.X, Part0.Size.Y, distance)

        local v8 = wheel._isRight and n3 or n1
        local offsetStudsV = wheel.treadTex[1].OffsetStudsV - v8

        for _, value in ipairs(wheel.treadTex) do
            value.OffsetStudsV = offsetStudsV
        end
    end

    return n1, n3
end

local function getUpdateRate(value, min, max)
    if value < min then
        return 0
    end

    return (value - min) / (max - min)
end

function Tank._handleIdleUpdate(self)
    local maid = Maid.new()

    self._maid.lqMaid = maid

    local wheelWorld = self:_buildWheelWorld(maid, false)
    local lastTime = os.clock()

    maid:GiveTask(RunService.Heartbeat:Connect(function()
        local now = os.clock()
        local dt = now - lastTime
        local rootPart = CharacterUtils.getRootPart(Players.LocalPlayer.Character)

        if not rootPart then
            return
        end

        local distance = (rootPart.Position - self.obj.PrimaryPart.Position).Magnitude

        if dt < (if distance < 0 then 0 else (distance - 0) / 256) then
            return
        end

        lastTime = now
        self:_updateTreads(wheelWorld, dt)
    end))
end

function Tank._handleSeatedDriver(self, player, maid)
    self._maid.lqMaid = nil
    maid:GiveTask(function()
        self:_handleIdleUpdate()
    end)

    local isLocalPlayer = player == Players.LocalPlayer
    local drivingControls

    if isLocalPlayer then
        drivingControls = DrivingControls.new()
        maid:GiveTask(drivingControls)

        local obj = self.obj

        maid:GiveTask(function()
            VehicleUtils.setBrakelightsEnabled(obj, false)
        end)
    end

    local wheelWorld = self:_buildWheelWorld(maid, isLocalPlayer)
    local EffWheelCount = wheelWorld:GetEffWheelCount()
    local accelTween = AccelTween.new(500)
    local accelTween2 = AccelTween.new(2000)
    local sound = Audio.ObjectLocal(self.obj.PrimaryPart, 9058406725, {
        Volume = 0,
        Pitch = 1,
        Looped = true
    })

    maid:GiveTask(function()
        Audio.promiseFadeTo(sound, 0, 0.5):andThen(function()
            sound:Destroy()
        end)
    end)

    local sound2 = Audio.ObjectLocal(self.obj.PrimaryPart, 8206014264, {
        Volume = 0,
        Pitch = 1,
        Looped = true
    })

    maid:GiveTask(function()
        Audio.promiseFadeTo(sound2, 0, 0.5):andThen(function()
            sound2:Destroy()
        end)
    end)

    local n5 = 0

    maid:GiveTask(RunService.Heartbeat:Connect(function(dt)
        local n6 = 60

        if drivingControls then
            local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()
            local v9 = self.obj:GetAttribute("TankDisabled") == true or LocalVehiclePacket.LockMovement
            local ForwardBackward = drivingControls:GetForwardBackward()

            if v9 then
                ForwardBackward = 0
            end

            if accelTween.t ~= ForwardBackward then
                accelTween.t = ForwardBackward
                accelTween.v = 0
            end

            local LeftRight = drivingControls:GetLeftRight()

            if v9 then
                LeftRight = 0
            end

            if accelTween2.t ~= LeftRight then
                accelTween2.t = LeftRight
                accelTween2.v = 0
            end

            if accelTween.p < 0 then
                n6 *= 0.5
            end

            if math.abs(accelTween.p) < 0.1 then
                n5 += math.sign(0 - n5) * 75 * dt
            else
                n5 += math.sign(n6 - n5) * 30 * dt
            end

            n5 = math.max(n5, 0)

            local flagBrakelightsEnabled = ForwardBackward < 1e-6

            if self._flagBrakelightsEnabled ~= flagBrakelightsEnabled then
                self._flagBrakelightsEnabled = flagBrakelightsEnabled
                VehicleUtils.setBrakelightsEnabled(self.obj, flagBrakelightsEnabled)
            end
        end

        for _, wheel in ipairs(wheelWorld.Wheels) do
            local _isRight = wheel._isRight

            if drivingControls then
                local p = accelTween.p
                local p2 = accelTween2.p
                local externalGroundAccel = Vector3.new()

                if math.abs(p) >= 0.001 then
                    externalGroundAccel += Vector3.new(0, 0, -n5 * p) / EffWheelCount
                end

                if math.abs(p2) >= 0.001 then
                    externalGroundAccel += Vector3.new(0, 0, -10 * p2 * (if _isRight then 1 else -1)) / EffWheelCount
                end

                wheel:SetExternalGroundAccel(externalGroundAccel)
            end
        end
    end))
    maid:GiveTask(RunService.Heartbeat:Connect(function(dt)
        local v10, v12 = self:_updateTreads(wheelWorld, dt)

        sound2.Volume = (math.clamp((math.abs(v10) + math.abs(v12)) * 0.5 / dt / 10, 0, 1) * 0.9 + 0.1) * 0.8

        local v11 = math.abs((self.obj.PrimaryPart.Velocity:Dot(self.obj.PrimaryPart.CFrame.LookVector)))

        sound.Volume = (math.clamp(v11 / 90, 0, 1) * 0.6 + 0.4) * 1
        sound.PlaybackSpeed = math.clamp(v11 / 100, 0, 1) * 0.4 + 0.8
    end))

    if isLocalPlayer then
        local lastTime = os.clock()

        maid:GiveTask(ActionButtonService.add({
            name = "flip",
            priority = 850,
            image = "rbxassetid://4939737424",
            keyCodes = { Enum.KeyCode.V, Enum.KeyCode.ButtonR1 },
            onPressed = function()
                local now = os.clock()

                if now - lastTime < 1 then
                    return
                end

                lastTime = now
                self:_flip()
            end
        }))
    end
end

function Tank._listenNetwork(self)
    self._maid:GiveTask(self.manifest.replicateRingRemote.OnClientEvent:Connect(function(lastYaw, lastPitch)
        self._lastYaw = lastYaw
        self._lastPitch = lastPitch
    end))
    self._maid:GiveTask(self.manifest.shootRemote.OnClientEvent:Connect(function(lastYaw, lastPitch, p25, p26)
        local topMotor = self.manifest.topMotor
        local gunMotor = self.manifest.gunMotor

        self._lastYaw = lastYaw
        self._lastPitch = lastPitch

        local Part0 = gunMotor.Part0
        local cframe = topMotor.Part1.CFrame * topMotor.C0:Inverse() * CFrame.Angles(0, lastYaw, 0) * gunMotor.C0:Inverse() * CFrame.Angles(lastPitch, 0, 0) * CFrame.new(0, 0, -14) * CFrame.new(0, 0, -14)
        local Velocity = Part0.Velocity

        self:_launchMissile(cframe, Velocity, p25, p26)
    end))
end

function Tank._launchMissile(self, cframe, velocity, p28, p29)
    Missile.LaunchMissile(cframe, velocity, p28, p29, "TankMissile", 0, self:_getIgnoreList())
    self.obj.PrimaryPart:ApplyImpulseAtPosition(-cframe.LookVector * self.obj.PrimaryPart.AssemblyMass * 30, cframe.p)
    self._kickSpring:Accelerate(80)
    Audio.ObjectLocal(self.obj.PrimaryPart, 8206015084, {
        Volume = 0.6
    })

    local ParticlePart = self.obj:FindFirstChild("Top"):FindFirstChild("Gun"):FindFirstChild("ParticlePart")

    for _, child in ipairs(ParticlePart:GetChildren()) do
        if child:IsA("ParticleEmitter") then
            child:Emit(10)
        end
    end
end

function Tank._buildWheelWorld(self, maid, isLocalPlayer)
    local wheelWorld = WheelWorld.new()

    wheelWorld:SetModel(self.obj)
    maid:GiveTask(wheelWorld)

    for _, child in ipairs(self.obj:FindFirstChild("Wheels"):GetChildren()) do
        local v13 = self.obj.PrimaryPart.CFrame:ToObjectSpace(child.CFrame)
        local isRight = v13.x > 0

        if not (v13.z < 0) then
        end

        local wheel = Wheel.new(child, not isLocalPlayer)
        local Wheel2 = v1.Wheel

        if child.Name == "Front" then
            Wheel2 = v1.Front
        elseif child.Name == "Gear" then
            Wheel2 = v1.Gear
        end

        wheel.treadType = Wheel2
        wheel._isRight = isRight
        wheel:SetSpringConstants(2, 6)
        wheel:SetHorizontalFriction(6)
        wheel:SetForwardFriction(2)
        wheel:SetForwardFriction2(0.01)
        wheel:SetVisualRadius(1.6384999999999998)

        if Wheel2 == v1.Wheel then
            wheel:SetSuspensionHeight(5.3)
        else
            wheel:SetSuspensionHeight(3.3)
        end

        wheel:SetVersion(2)

        if isLocalPlayer then
            wheel:SetApplyForces(Wheel2 == v1.Wheel)
        end

        wheelWorld:AddWheel(wheel)
        wheel.wheelMotor = child:FindFirstChild("WheelMotor")
        wheel.fakeTreadMotor = child:FindFirstChild("FakeTreadMotor")
        wheel.treadMotor = child:FindFirstChild("TreadMotor")
        wheel.treadToTarget = child:FindFirstChild("_TrackToWheel").Value
        wheel.treadTex = {
            wheel.treadMotor.Part0:FindFirstChild("TreadTex0"),
            wheel.treadMotor.Part0:FindFirstChild("TreadTex1")
        }

        if wheel.fakeTreadMotor then
            for _, child in ipairs(wheel.fakeTreadMotor.Part0.Parent:GetChildren()) do
                if child.Name == "Tread" then
                    for _, child in ipairs(child:GetChildren()) do
                        if child:IsA("Texture") then
                            table.insert(wheel.treadTex, child)
                        end
                    end
                end
            end
        end
    end

    return wheelWorld
end

function Tank.Destroy(self)
    self._maid:Destroy()
    setmetatable(self, nil)
end

return (ManifestBinder.new("Tank", {
    topMotor = "BoundingBox/TopMotor",
    gunMotor = "BoundingBox/GunMotor",
    shootRemote = "ShootRemote",
    replicateRingRemote = "ReplicateRingRemote"
}, Tank))
