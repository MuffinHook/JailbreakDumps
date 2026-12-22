local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local ItemCamera = require(ReplicatedStorage.Game.ItemSystem.ItemCamera)
local GameSettingsService = require(ReplicatedStorage.GameSettings.GameSettingsService)
local CurrentCamera = workspace.CurrentCamera
local UserInputService = game:GetService("UserInputService")
local InputUtils = require(ReplicatedStorage.Std.InputUtils)
local Raycast = require(ReplicatedStorage.Std.Raycast)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local random = Random.new()
local raycastParams = RaycastParams.new()

raycastParams.RespectCanCollide = true

local function customCollideFunc(part)
    if part:GetAttribute("InvisibleToBullets") == true then
        return false
    end

    return part.CanCollide
end

local Item = {}

Item.__ClassName = "Item"
Item.__index = Item

function Item.new(player, p2)
    assert(player)

    local Character = player.Character

    assert(Character)

    local Humanoid = Character:FindFirstChild("Humanoid")

    assert(Humanoid)

    local UpperTorso = Character:FindFirstChild("UpperTorso")

    assert(UpperTorso)
    RxInstanceUtils.yieldForProperty(Character, "PrimaryPart")

    local PrimaryPart = Character.PrimaryPart

    assert(PrimaryPart)

    local Neck = Character:FindFirstChild("Head"):FindFirstChild("Neck")

    assert(Neck)

    local Waist = UpperTorso:FindFirstChild("Waist")

    assert(Waist)

    local Root = Character:FindFirstChild("LowerTorso"):FindFirstChild("Root")

    assert(Root)

    local self = {}

    setmetatable(self, Item)
    self.Maid = Maid.new()
    self.maid = self.Maid
    self.Player = player
    self.Character = Character
    self.Humanoid = Humanoid
    self.RootPart = PrimaryPart
    self.UpperTorso = UpperTorso
    self.JointNeck = Neck
    self.JointWaist = Waist
    self.JointRoot = Root
    self.Locked = false
    self._customCollideFunc = customCollideFunc
    self.Local = player == LocalPlayer

    if self.Local then
        self.Maid:GiveTask(task.defer(function()
            ItemCamera.OnItemEquipped(p2 ~= nil, self.DoNotHide)
        end))
        self.Maid:GiveTask(function()
            ItemCamera.OnItemUnequipped()
        end)
    end

    if self.Local then
        local v1 = random:NextInteger(1, 1000000000)
        local name = "GunCamera" .. tostring(v1)

        RunService:BindToRenderStep(name, Enum.RenderPriority.Camera.Value + 1, function()
            self:UpdateCamera()
        end)
        self.Maid:GiveTask(function()
            RunService:UnbindFromRenderStep(name)
        end)
    end

    return self
end

function Item.TransformLocalMousePosition(self, position)
    return position
end

function Item.ProjectMouseLocationToWorld(self, p5)
    local ray = CurrentCamera:ViewportPointToRay(p5.x, p5.y)

    raycastParams.FilterDescendantsInstances = self.IgnoreList

    local hit = Raycast.collidable(ray.Origin, ray.Direction, 999, raycastParams, customCollideFunc)
    local Position = if hit then hit.Position else ray.Origin + ray.Direction * 999

    return (self:TransformLocalMousePosition(Position))
end

function Item.GetMouseLocation(_)
    if InputUtils.isTouch() then
        local ViewportSize = workspace.CurrentCamera.ViewportSize

        return (Vector3.new(ViewportSize.X * 0.5, ViewportSize.Y * 0.5, 0))
    end

    if InputUtils.isGamepad() then
        local ViewportSize = workspace.CurrentCamera.ViewportSize

        return (Vector3.new(ViewportSize.X * 0.5, ViewportSize.Y * 0.5, 0))
    end

    return (UserInputService:GetMouseLocation())
end

local t1 = {}

t1.__index = t1

function t1.new()
    local self = {}

    setmetatable(self, t1)
    self.maid = Maid.new()

    local function createProgressBarGradient(parent, p7)
        local Frame = Instance.new("Frame")

        Frame.Size = UDim2.fromScale(0.5, 1)

        local xScale = if p7 then 0 else 0.5

        Frame.Position = UDim2.fromScale(xScale, 0)
        Frame.BackgroundTransparency = 1
        Frame.ClipsDescendants = true
        Frame.Parent = parent

        local ImageLabel = Instance.new("ImageLabel")

        ImageLabel.BackgroundTransparency = 1
        ImageLabel.Size = UDim2.fromScale(2, 1)

        local v2 = if p7 then 0 else -1

        ImageLabel.Position = UDim2.fromScale(v2, 0)
        ImageLabel.Image = "rbxasset://textures/ui/Controls/RadialFill.png"
        ImageLabel.Parent = Frame

        local UIGradient = Instance.new("UIGradient")

        UIGradient.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(0.4999, 0),
            NumberSequenceKeypoint.new(0.5, 1),
            NumberSequenceKeypoint.new(1, 1)
        })
        UIGradient.Rotation = if p7 then 180 else 0
        UIGradient.Parent = ImageLabel

        return UIGradient
    end

    local Frame = Instance.new("Frame")

    Frame.Name = "CircularProgressBar"
    Frame.Size = UDim2.fromOffset(58, 58)
    Frame.AnchorPoint = Vector2.new(0.5, 0.5)
    Frame.Position = UDim2.fromScale(0.5, 0.5)
    Frame.BackgroundTransparency = 1
    Frame.Visible = true

    local progressBarGradient = createProgressBarGradient(Frame, true)
    local progressBarGradient2 = createProgressBarGradient(Frame, false)
    local NumberValue = Instance.new("NumberValue")

    NumberValue.Name = "Progress"
    NumberValue.Parent = Frame
    self.progressBar = Frame
    self.gradient1 = progressBarGradient
    self.gradient2 = progressBarGradient2

    return self
end

function t1.UpdatePosition(self, p9)
    self.progressBar.Position = UDim2.new(0, p9.X, 0, p9.Y)
end

function t1.UpdateProgress(self, alpha)
    local rotation = math.clamp(alpha * 360, 0, 360)

    self.gradient1.Rotation = math.clamp(rotation, 180, 360)
    self.gradient2.Rotation = math.clamp(rotation, 0, 180)
end

function t1.Destroy(self)
    self.maid:Destroy()
    setmetatable(self, nil)
end

function Item.StartReloadProgressCircle(self: table, duration: number?, p13: number?)
    local ScreenGui = Instance.new("ScreenGui")

    ScreenGui.Name = "GunReload"
    ScreenGui.Enabled = false
    ScreenGui.Parent = Players.LocalPlayer.PlayerGui

    local circularProgressBar = t1.new()

    ScreenGui.IgnoreGuiInset = true

    local maid = Maid.new()

    maid.gunReloadScreenGui = ScreenGui
    maid.circularProgressBar = circularProgressBar
    p13 = p13 or os.clock()

    if not duration then
        duration = self.Config.ReloadTime
    end

    maid.progressBarUpdater = RunService.Heartbeat:Connect(function()
        local alpha = (os.clock() - p13) / duration

        if alpha >= 1 then
            self.Maid.guiMaid = nil
        else
            circularProgressBar:UpdateProgress(alpha)
            circularProgressBar:UpdatePosition(self:GetMouseLocation())
        end
    end)
    self.Maid.guiMaid = maid
    circularProgressBar.progressBar.Parent = ScreenGui
    ScreenGui.Enabled = true
end

function Item.DefaultDisableCamLock(self)
    if self.Local then
        self.CamLockDisabled = true

        local Locked = ItemCamera.Locked

        if ItemCamera.Locked == true then
            ItemCamera.Locked = false
            self:UpdateCameraLocked()
        end

        if Locked then
            self.Maid:GiveTask(function()
                ItemCamera.Locked = Locked
            end)
        end
    end
end

function Item.UpdateCamera(_)
    ItemCamera.Update()
end

function Item.UpdateCameraLocked(self)
    if ItemCamera.Locked then
        ItemCamera.OnItemEquipped(true, self.DoNotHide)
    else
        ItemCamera.OnItemUnequipped()
    end
end

function Item.InputBegan(self, input, p18)
    if p18 then
        return
    end

    if (input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == Enum.KeyCode.V
        or input.UserInputType == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.ButtonB) and not self.CamLockDisabled then
        ItemCamera.setLocked(not ItemCamera.Locked)
        GameSettingsService.setValue(ItemCamera.UISetting, ItemCamera.Locked)
    end
end

function Item.InputEnded(_, ...)
    error("TODO: Implement")
end

function Item.Destroy(self)
    self.Maid:Destroy()
    self.Maid = nil
    self.Destroyed = true
    setmetatable(self, nil)
end

return Item
