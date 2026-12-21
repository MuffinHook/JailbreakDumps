local LocalPlayer = game:GetService("Players").LocalPlayer
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local Audio = require(ReplicatedStorage.Std.Audio)
local Spring = require(ReplicatedStorage.Std.Spring)
local Signal = require(ReplicatedStorage.Std.Signal)

local function GetRootPart()
    local Character = LocalPlayer.Character

    if Character == nil then
        return nil
    end

    local Humanoid = Character:FindFirstChild("Humanoid")

    return if Humanoid ~= nil then Humanoid.RootPart else nil
end

local Shockwave = {}

Shockwave.__index = Shockwave

function Shockwave.new(position, p1)
    assert(position ~= nil)
    assert(p1 ~= nil)

    local self = {}

    setmetatable(self, Shockwave)
    self.Maid = Maid.new()
    self.Position = position
    self.Duration = assert(p1.Duration)
    self.MaxRadius = assert(p1.MaxRadius)
    self.FlagPastLocalPlayer = false
    self.FlagFirstPass = false
    self.OnPastLocalPlayer = Signal.new()
    self.Maid:GiveTask(self.OnPastLocalPlayer)
    self.OnDestroyed = Signal.new()
    self.Maid:GiveTask(self.OnDestroyed)
    self.SpringBlur = Spring.new(0, 0, 1, 1)
    self.SpringColor = Spring.new(0, 0, 1, 0.5)
    self.FxDisabled = p1.FxDisabled == true
    self.Color = p1.Color or Color3.fromRGB(234, 117, 90)
    self.TintColor = p1.TintColor or p1.Color or Color3.fromRGB(255, 200, 0)
    self.Power = p1.Power or 10
    self.StartTransparency = p1.StartTransparency
    self.EndTransparency = p1.EndTransparency
    self:CreateFx()
    self:CreatePart()
    self.BornAt = tick()
    self.Maid:GiveTask(RunService.Heartbeat:Connect(function()
        self:Update()
    end))

    return self
end

function Shockwave.Update(self)
    local alpha = (tick() - self.BornAt) / self.Duration

    if alpha >= 1 then
        alpha = 1
    end

    local v1 = alpha * self.MaxRadius
    local flagPastLocalPlayer = false
    local Character = LocalPlayer.Character
    local RootPart

    if Character == nil then
        RootPart = nil
    else
        local Humanoid = Character:FindFirstChild("Humanoid")

        RootPart = if Humanoid == nil then nil else Humanoid.RootPart
    end

    if RootPart ~= nil then
        local RootPartPosition = RootPart.Position

        flagPastLocalPlayer = if not ((self.Position - RootPartPosition).Magnitude < v1) then false else true
    end

    if self.FlagPastLocalPlayer ~= flagPastLocalPlayer then
        self.FlagPastLocalPlayer = flagPastLocalPlayer

        if flagPastLocalPlayer == true and self.FlagFirstPass == false then
            self.FlagFirstPass = true

            if not self.FxDisabled then
                self.SpringBlur:Accelerate(200 * self.Power)
                self.SpringColor:Accelerate(400 * self.Power)
                Audio.ObjectLocal(LocalPlayer, 3217484827)
            end

            self.OnPastLocalPlayer:Fire(self.Position - RootPart.Position)
        end
    end

    local blur = self.SpringBlur:Update()
    local enabled = blur >= 0.01

    if enabled then
        self.Blur.Size = blur

        local transparency = 1 - math.clamp(blur / 10, 0, 1) * 0.2

        if transparency < 0.999 then
            self.OrangeFrame.Visible = true
        else
            self.OrangeFrame.Visible = false
        end

        self.OrangeFrame.Transparency = transparency
    end

    if self.Blur.Enabled ~= enabled then
        self.Blur.Enabled = enabled
    end

    local color = self.SpringColor:Update()
    local v2 = color > 0.01

    if v2 then
        local v3 = math.clamp(color / 10, 0, 1)
        local saturation = v3 * -1
        local r = (1 - self.TintColor.r) * (1 - v3) + self.TintColor.r
        local g = (1 - self.TintColor.g) * (1 - v3) + self.TintColor.g
        local b = (1 - self.TintColor.b) * (1 - v3) + self.TintColor.b

        self.ColorCorrection.Saturation = saturation
        self.ColorCorrection.TintColor = Color3.new(r, g, b)
    end

    if self.ColorCorrection.Enabled ~= v2 then
        self.ColorCorrection.Enabled = v2
    end

    self.Mesh.Scale = Vector3.new(1, 1, 1) * v1 * 2

    if self.StartTransparency and self.EndTransparency then
        self.Part.Transparency = self.StartTransparency + (self.EndTransparency - self.StartTransparency) * alpha
    end

    if alpha == 1 and enabled == false and v2 == false then
        self:Destroy()
    end
end

function Shockwave.CreateFx(self)
    local BlurEffect = Instance.new("BlurEffect")

    BlurEffect.Size = 0
    BlurEffect.Enabled = false
    BlurEffect.Parent = game:GetService("Lighting")
    self.Blur = BlurEffect
    self.Maid:GiveTask(self.Blur)

    local ColorCorrectionEffect = Instance.new("ColorCorrectionEffect")

    ColorCorrectionEffect.Enabled = false
    ColorCorrectionEffect.Parent = game:GetService("Lighting")
    self.ColorCorrection = ColorCorrectionEffect
    self.Maid:GiveTask(self.ColorCorrection)

    local ScreenGui = Instance.new("ScreenGui")

    ScreenGui.IgnoreGuiInset = true
    ScreenGui.Parent = LocalPlayer.PlayerGui
    self.Maid:GiveTask(ScreenGui)

    local Frame = Instance.new("Frame")

    Frame.Size = UDim2.new(1, 0, 1, 0)
    Frame.BackgroundColor3 = self.Color
    Frame.Visible = false
    Frame.Parent = ScreenGui
    self.OrangeFrame = Frame
end

function Shockwave.CreatePart(self)
    local Part = Instance.new("Part")

    Part.Color = self.Color
    Part.Size = Vector3.new(1, 1, 1)
    Part.Material = Enum.Material.Neon
    Part.CastShadow = false
    Part.Anchored = true
    Part.CFrame = CFrame.new(self.Position)
    Part.Parent = workspace
    self.Maid:GiveTask(Part)

    local SpecialMesh = Instance.new("SpecialMesh")

    SpecialMesh.MeshType = Enum.MeshType.Sphere
    SpecialMesh.Scale = Vector3.new(1, 1, 1)
    SpecialMesh.Parent = Part
    self.Mesh = SpecialMesh
    self.Part = Part
end

function Shockwave.Destroy(self)
    self.OnDestroyed:Fire()
    self.Maid:Destroy()
    self.Maid = nil
end

return Shockwave
