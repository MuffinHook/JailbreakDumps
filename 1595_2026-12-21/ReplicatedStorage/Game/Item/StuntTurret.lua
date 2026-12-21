local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Std.Audio)
require(ReplicatedStorage.Module.R15IKv2)
local Spring = require(ReplicatedStorage.Std.Spring)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
require(ReplicatedStorage.Inventory.InventoryItemUtils)
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local CurrentCamera = workspace.CurrentCamera
local Gun = require(script.Parent.Gun)

local function RandomVector()
    return Vector3.new(math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 2 - 1).Unit
end

local StuntTurret = {}

StuntTurret.__ClassName = "StuntTurret"
StuntTurret.__index = StuntTurret
setmetatable(StuntTurret, Gun)

function StuntTurret.new(p1, p2, _)
    local self = Gun.new(p1, p2)

    setmetatable(self, StuntTurret)
    self.Maid:GiveTask(RxInstanceUtils.observeOneChildNamed(p2, "PlaneModel", function(planeModel, maid)
        if planeModel then
            maid:GiveTask(RxInstanceUtils.observeProperty(planeModel, "Value", function(model, maid)
                self.Model = model

                if not model then
                    return
                end

                self:_getTips()

                if self.Local then
                    maid:GiveTask(RxInstanceUtils.observeOneChildNamed(model, "UpdateHeatRemote", function(updateHeatRemote)
                        self._updateHeatRemote = updateHeatRemote
                    end))
                end
            end))
        end
    end))
    self.ShootActionButtonConfig = {
        name = "minigun",
        primary = false,
        saturateTo = 0,
        priority = 500
    }
    self:Setup()
    self:DefaultDisableCamLock()

    return self
end

function StuntTurret._getTips(self)
    if not self.Model then
        return
    end

    local Model = self.Model:FindFirstChild("Model")

    if not Model then
        return
    end

    local BlackChrome = Model:FindFirstChild("BlackChrome")

    if BlackChrome then
        self.Tips = TableUtils.filter(BlackChrome:GetChildren(), function(p5)
            return p5.Name == "MachineGun"
        end)
    end
end

function StuntTurret._updateIgnoreList(self)
    self.IgnoreList = { self.Character, self.Model, workspace.Items }

    if self.BulletEmitter then
        self.BulletEmitter.IgnoreList = self.IgnoreList
    end
end

function StuntTurret.Setup(self)
    self:_updateIgnoreList()
    self.LastShoot = 0
    self.LastPlayerImpact = 0
    self.SpringThirdMousePosition = Spring.new(Vector3.new(), Vector3.new(), 0.9, 30)

    if self.Local then
        self.SpringCamera = Spring.new(Vector3.new(), Vector3.new(), 0.6, 300)
    end

    self.SpringSpin = Spring.new(0, 0, 0.6, 7)
    self.SpinTotal = 0
    self.MouseDown = false

    if not self.Tips then
        self.Tips = {}
    end

    self.TipIndex = 1
    self:SetupBulletEmitter()
    self:SetupShoot()
    self:UpdateMousePosition()
    self.Maid:GiveTask(RunService.RenderStepped:Connect(function()
        self:RenderStepped()
    end))
    self.Maid:GiveTask(RunService.Stepped:Connect(function()
        self:Stepped()
    end))
end

function StuntTurret.BulletEmitterOnLocalHitPlayer(self, ...)
    local now = tick()

    if now - self.LastPlayerImpact > 0.1 then
        self.LastPlayerImpact = now
        Gun.BulletEmitterOnLocalHitPlayer(self, ...)
    end
end

StuntTurret.Reload = false

function StuntTurret.TransformLocalMousePosition(self, target)
    return self.SpringThirdMousePosition:SetTarget(target)
end

function StuntTurret.UpdateArmJoints(_)
end

function StuntTurret.UpdateCamera(self)
    local camera = self.SpringCamera:Update()

    CurrentCamera.CFrame *= CFrame.new(camera.x * 1, camera.y * 1, 0)
end

function StuntTurret.RenderStepped(self)
    self:UpdateMousePosition()

    if self.Local then
        self:UpdateCamera()
    end
end

function StuntTurret.Shoot(self)
    self:_updateIgnoreList()

    local tip = self.Tips[self.TipIndex]

    if not tip then
        self:_getTips()
    else
        self.Tip = tip
        self.BulletEmitter:Emit(tip.WorldPosition, tip.WorldCFrame.LookVector, self.Config.BulletSpeed)
        self.TipIndex = self.TipIndex % #self.Tips + 1

        if self.Local then
            local v1 = math.clamp(20 / (self.Model.PrimaryPart.Position - CurrentCamera.CFrame.p).Magnitude, 0.1, 1)

            self.SpringCamera:Accelerate(Vector3.new(
                math.random() * 2 - 1,
                math.random() * 2 - 1,
                math.random() * 2 - 1
            ).Unit * v1 * 5)
        end
    end
end

function StuntTurret.ShootCheckConditions(_)
    return true
end

function StuntTurret.AnimateBarrel(self, dt, spin)
    if not self.Model then
        return
    end

    local now = tick()

    if self.Sound then
        self.Sound.Volume = spin * 0.25
    end

    local MaxHeat = self.Config.MaxHeat
    local Heat = self.Model:GetAttribute("Heat")

    if spin >= 0.6 and Heat < MaxHeat then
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
        if Heat > 0 then
            Heat -= dt
        end

        if Heat < 0 then
            Heat = 0
        end
    end

    local _ = math.clamp(Heat, 0, MaxHeat) / MaxHeat

    self.Model:SetAttribute("Heat", Heat)
end

function StuntTurret.Stepped(self)
    if not self.Model then
        return
    end

    local now = tick()
    local dt = now - (self.LastUpdate or now)

    self.LastUpdate = now

    local spin = self.SpringSpin:Update()
    local spinTotal = self.SpinTotal + dt * spin

    if spinTotal > 6.283185307179586 then
        spinTotal -= 6.283185307179586
    end

    self.SpinTotal = spinTotal
    self:AnimateBarrel(dt, spin)
end

StuntTurret.ApplySkin = false
StuntTurret.ScopeBegin = false

function StuntTurret.Heartbeat(_)
end

function StuntTurret.InputBegan(self, input, p19)
    if p19 then
        return false
    end

    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.ButtonX then
        if self.Model:GetAttribute("Heat") < self.Config.MaxHeat then
            self.SpringSpin:SetTarget(1)
            self.MouseDown = true

            if not self.Sound then
                local Sound = Instance.new("Sound")

                Sound.SoundId = "rbxassetid://2198390391"
                Sound.Volume = 0
                Sound.Looped = true
                Sound.Parent = self.Model.PrimaryPart
                Sound:Play()
                self.Sound = Sound
            end
        end

        if self.Local then
            self:BroadcastInputBegan(input)
        end
    end
end

function StuntTurret.InputEnded(self, input, p21)
    if p21 then
        return false
    end

    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.ButtonX then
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

function StuntTurret.Unequip(self)
    if self.Local and self._updateHeatRemote then
        self._updateHeatRemote:FireServer(self.Model:GetAttribute("Heat"))
    end

    if self.Sound then
        self.Sound:Destroy()
        self.Sound = nil
    end
end

return StuntTurret
