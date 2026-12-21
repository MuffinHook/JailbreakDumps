local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Std.Audio)
local R15IKv2 = require(ReplicatedStorage.Module.R15IKv2)
local Spring = require(ReplicatedStorage.Std.Spring)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
require(ReplicatedStorage.Inventory.InventoryItemUtils)
local CurrentCamera = workspace.CurrentCamera
local Gun = require(script.Parent.Gun)

local function RandomVector()
    return Vector3.new(math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 2 - 1).Unit
end

local Turret = {}

Turret.__ClassName = "Turret"
Turret.__index = Turret
setmetatable(Turret, Gun)

function Turret.new(p1, p2, _)
    local self = Gun.new(p1, p2)

    setmetatable(self, Turret)
    self.Maid:GiveTask(RxInstanceUtils.observeOneChildNamed(p2, "TurretValue", function(turretValue, maid)
        maid:GiveTask(RxInstanceUtils.observeProperty(turretValue, "Value", function(model, maid)
            self.Model = model
            maid:GiveTask(RxInstanceUtils.observeOneChildNamed(model, "BarrelMotor", function(barrelMotor)
                self.BarrelMotor = barrelMotor
            end))
            maid:GiveTask(RxInstanceUtils.observeOneChildNamed(model, "VerticalMotor", function(verticalMotor)
                self.VerticalMotor = verticalMotor
            end))
            maid:GiveTask(RxInstanceUtils.observeOneChildNamed(model, "HorizontalMotor", function(horizontalMotor)
                self.HorizontalMotor = horizontalMotor
            end))
            maid:GiveTask(RxInstanceUtils.observeOneChildNamed(model, "Flare", function(flare, maid)
                maid:GiveTask(RxInstanceUtils.observeOneChildNamed(flare, "ParticleEmitter", function(flareEmitter)
                    self.FlareEmitter = flareEmitter
                end))
            end))
            maid:GiveTask(RxInstanceUtils.observeOneChildNamed(model, "Tips", function(tips, maid)
                maid:GiveTask(RxInstanceUtils.observeChildren(tips, function()
                    self.Tips = tips:GetChildren()
                end))
            end))

            if self.Local then
                self.Maid:GiveTask(RxInstanceUtils.observeOneChildNamed(model, "UpdateHeatRemote", function(updateHeatRemote)
                    self._updateHeatRemote = updateHeatRemote
                end))
            end
        end))
    end))
    self:Setup()
    self:DefaultDisableCamLock()

    return self
end

function Turret.Setup(self)
    self.IgnoreList = { self.Character, self.Model, workspace.Items }
    self.LastShoot = 0
    self.LastPlayerImpact = 0
    self.SpringThirdMousePosition = Spring.new(Vector3.new(), Vector3.new(), 0.9, 30)

    if self.Local then
        self.SpringCamera = Spring.new(Vector3.new(), Vector3.new(), 0.6, 75)
    end

    self.SpringSpin = Spring.new(0, 0, 0.6, 7)
    self.SpinTotal = 0
    self.MouseDown = false

    if not self.Tips then
        self.Tips = {}
    end

    self.TipIndex = 1
    self:SetupBulletEmitter()

    if self.Local then
        self:SetupCrossHair()
    end

    self:SetupShoot()
    self.IK = R15IKv2.BuildPacketArms(self.Character)
    self:UpdateMousePosition()
    self.Maid:GiveTask(RunService.RenderStepped:Connect(function(dt)
        self:RenderStepped(dt)
    end))
    self.Maid:GiveTask(RunService.Stepped:Connect(function()
        self:Stepped()
    end))
end

Turret.ApplySkin = false
Turret.Reload = false
Turret.ScopeBegin = false
Turret.ScopeEnd = false

function Turret.BulletEmitterOnLocalHitPlayer(self, ...)
    local now = tick()

    if now - self.LastPlayerImpact > 0.1 then
        self.LastPlayerImpact = now
        Gun.BulletEmitterOnLocalHitPlayer(self, ...)
    end
end

function Turret.TransformLocalMousePosition(self, target)
    return self.SpringThirdMousePosition:SetTarget(target)
end

function Turret.UpdateArmJoints(self)
    local IK = self.IK
    local Model = self.Model

    IK.RightArm = Model.RightArm.Position
    IK.LeftArm = Model.LeftArm.Position
    R15IKv2.Arms(IK)
end

function Turret.UpdateCamera(self)
    local now = os.clock()
    local dt = now - (self._lastCameraUpdate or now)

    self._lastCameraUpdate = now

    local camera = self.SpringCamera:Update()

    CurrentCamera.CFrame *= CFrame.Angles(0, camera.X * dt * 60, 0) * CFrame.Angles(camera.Y * dt * 60, 0, 0)
end

function Turret.RenderStepped(self: table, _: number)
    self:UpdateMousePosition()

    if self.Local then
        self:UpdateCrossHair()
        self:UpdateCamera()
    end
end

function Turret.Shoot(self)
    local tip = self.Tips[self.TipIndex]

    self.Tip = tip
    self.BulletEmitter:Emit(tip.Position, tip.CFrame.lookVector, self.Config.BulletSpeed)
    self.TipIndex = self.TipIndex % #self.Tips + 1

    if self.Local then
        self.CrossHair.Spring:Accelerate(200)

        local v1 = math.clamp(20 / (self.Model.Back.Position - CurrentCamera.CFrame.p).Magnitude, 0.1, 1)

        self.SpringCamera:Accelerate(Vector3.new(math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 2 - 1).Unit * v1 * 0.15 * 15)
    end
end

function Turret.ShootCheckConditions(_)
    return true
end

function Turret.AnimateBarrel(self, dt, spin)
    if not self.Model then
        return
    end

    local now = tick()

    if self.Sound then
        self.Sound.Volume = spin * 0.5
    end

    local MaxHeat = self.Config.MaxHeat
    local Heat = self.Model:GetAttribute("Heat")

    if spin >= 0.6 and Heat < MaxHeat then
        if not self.FlareEmitter.Enabled then
            self.FlareEmitter.Enabled = true
        end

        if now - self.LastShoot > 1 / (10 + 30 * spin) then
            Heat += dt

            if MaxHeat <= Heat then
                Heat += 3
                self:InputEnded({
                    UserInputType = Enum.UserInputType.MouseButton1
                })
            end

            self.LastShoot = now

            if self.Local then
                self:_attemptShoot()
            end
        end
    else
        if self.FlareEmitter.Enabled then
            self.FlareEmitter.Enabled = false
        end

        if Heat > 0 then
            Heat -= dt
        end

        if Heat < 0 then
            Heat = 0
        end
    end

    local alpha = math.clamp(Heat, 0, MaxHeat) / MaxHeat

    self.Model.Barrel.Color = self.Config.ColorNormal:Lerp(self.Config.ColorHeat, alpha)
    self.Model:SetAttribute("Heat", Heat)
end

function Turret.Stepped(self)
    if not self.Model or not self.HorizontalMotor or not self.BarrelMotor or not self.VerticalMotor then
        return
    end

    local now = tick()
    local dt = now - (self.LastUpdate or now)

    self.LastUpdate = now

    local MousePosition = self.MousePosition
    local localPoint = self.Model.Root.CFrame:PointToObjectSpace(MousePosition)
    local x = localPoint.x
    local y = localPoint.y
    local z = localPoint.z
    local v2 = z < 0 and math.atan(x / z) or 3.141592653589793 - math.atan(-x / z)
    local v3 = math.cos(v2)
    local v4 = math.sin(v2)
    local _ = x * v3 - z * v4
    local v5 = z * v3 + x * v4
    local v6 = y - self.Model.AxisV.Position.Y + self.Model.Root.Position.Y
    local v7 = v5 < 0 and math.atan(-v6 / v5) or math.atan(v6 / v5)
    local v8 = (v2 + 3.141592653589793) % 6.283185307179586 - 3.141592653589793
    local v9 = math.clamp(v7, -0.47123889803846897, 0.6283185307179586)
    local v10 = math.clamp(v9, -0.25132741228718347, 0.3141592653589793)

    self.JointWaist.Transform = CFrame.Angles(-v10 * 0.1, 0, 0)
    self.JointNeck.Transform = CFrame.Angles(v10, 0, 0)

    local spin = self.SpringSpin:Update()
    local spinTotal = self.SpinTotal + dt * spin

    if spinTotal > 6.283185307179586 then
        spinTotal -= 6.283185307179586
    end

    self.SpinTotal = spinTotal
    self.BarrelMotor.C1 = CFrame.Angles(0, 0, -16 * spinTotal)
    self.VerticalMotor.C1 = CFrame.Angles(v9, 0, 0)
    self.HorizontalMotor.C1 = CFrame.Angles(0, v8, 0)
    self:UpdateArmJoints()
    self:AnimateBarrel(dt, spin)
end

function Turret.Heartbeat(_)
end

function Turret.InputBegan(self, input, _)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.ButtonR2 then
        if self.Model:GetAttribute("Heat") < self.Config.MaxHeat then
            self.SpringSpin:SetTarget(1)
            self.MouseDown = true

            if not self.Sound then
                local Sound = Instance.new("Sound")

                Sound.SoundId = "rbxassetid://2198390391"
                Sound.Volume = 0
                Sound.Looped = true
                Sound.Parent = self.Model.Barrel
                Sound:Play()
                self.Sound = Sound
            end
        end

        if self.Local then
            self:BroadcastInputBegan(input)
        end
    end
end

function Turret.InputEnded(self, input, _)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.ButtonR2 then
        self.SpringSpin:SetTarget(0)
        self.MouseDown = false
        delay(0.5, function()
            if self.Sound and not self.MouseDown then
                self.Sound:Destroy()
                self.Sound = nil
            end
        end)

        if self.Local then
            self:BroadcastInputEnded(input)
        end
    end
end

function Turret.Unequip(self)
    if self.FlareEmitter then
        self.FlareEmitter.Enabled = false
    end

    if self.Model and self.Model:FindFirstChild("Barrel") then
        self.Model.Barrel.Color = self.Config.ColorNormal
    end

    if self.HorizontalMotor then
        self.HorizontalMotor.C1 = CFrame.new()
    end

    if self.VerticalMotor then
        self.VerticalMotor.C1 = CFrame.new()
    end

    if self.BarrelMotor then
        self.BarrelMotor.C1 = CFrame.new()
    end

    self.SpinTotal = 0

    if self.Local and self._updateHeatRemote then
        self._updateHeatRemote:FireServer(self.Model:GetAttribute("Heat"))
    end

    if self.Sound then
        self.Sound:Destroy()
        self.Sound = nil
    end
end

return Turret
