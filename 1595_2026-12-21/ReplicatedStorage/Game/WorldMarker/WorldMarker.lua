local LocalPlayer = game:GetService("Players").LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Anim = require(ReplicatedStorage.Module.Anim)
local Maid = require(ReplicatedStorage.Std.Maid)
local CurrentCamera = workspace.CurrentCamera

local function GetRootPart()
    local Character = LocalPlayer.Character

    if Character == nil then
        return nil
    end

    local Humanoid = Character:FindFirstChild("Humanoid")

    return if Humanoid ~= nil then Humanoid.RootPart else nil
end

local t1 = { 4, { 48, 0 }, { 192, 24 }, { (1/0), 8 } }
local WorldMarker = {}

WorldMarker.__index = WorldMarker

function WorldMarker.new()
    local self = {}

    setmetatable(self, WorldMarker)
    self._maid = Maid.new()
    self.ScreenGui = nil
    self.Position = nil
    self.Radius = 8
    self.AnimRadius = nil
    self.StartRadius = nil
    self.EndRadius = nil
    self.Enabled = false

    local ImageLabel = Instance.new("ImageLabel")

    ImageLabel.BorderSizePixel = 0
    ImageLabel.BackgroundTransparency = 1
    ImageLabel.ImageColor3 = Color3.new(0, 0, 0)
    ImageLabel.Image = "rbxassetid://2819326547"
    ImageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
    ImageLabel.ZIndex = 1
    ImageLabel.Name = "WorldMarker"
    self.Frame = ImageLabel
    self._maid:GiveTask(self.Frame)

    local ImageLabel2 = Instance.new("ImageLabel")

    ImageLabel2.BorderSizePixel = 0
    ImageLabel2.BackgroundTransparency = 1
    ImageLabel2.ImageColor3 = Color3.new(0.1, 0.1, 0.1)
    ImageLabel2.Image = "rbxassetid://2819326547"
    ImageLabel2.Size = UDim2.new(0.85, 0, 0.85, 0)
    ImageLabel2.Position = UDim2.new(0.5, 0, 0.5, 0)
    ImageLabel2.AnchorPoint = Vector2.new(0.5, 0.5)
    ImageLabel2.ZIndex = 2
    ImageLabel2.Parent = ImageLabel
    self.FrameInner = ImageLabel2
    self:SetSizes(t1)
    self:SetRadius(self.Radius)
    self:SetEnabled(true)

    return self
end

function WorldMarker.SetSizes(self, sizes)
    if not sizes then
        sizes = t1
    end

    self._sizes = sizes
end

function WorldMarker.SetEnabled(self, enabled)
    self.Enabled = enabled
    self.Frame.Visible = enabled

    if self.Frame.Name == "ImportantLocationMarker" then
        print("setting enabled", enabled)
    end
end

function WorldMarker.SetScreenGui(self, screenGui)
    self.ScreenGui = screenGui
    self.Frame.Parent = self.ScreenGui
end

function WorldMarker.CreateFrameIcon(self)
    assert(self.FrameIcon == nil)

    local ImageLabel = Instance.new("ImageLabel")

    ImageLabel.BorderSizePixel = 0
    ImageLabel.BackgroundTransparency = 1
    ImageLabel.Size = UDim2.new(1, 0, 1, 0)
    ImageLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
    ImageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
    ImageLabel.ZIndex = 3
    ImageLabel.Parent = self.FrameInner
    self.FrameIcon = ImageLabel
end

function WorldMarker.DestroyFrameIcon(self)
    assert(self.FrameIcon ~= nil)
    self.FrameIcon:Destroy()
    self.FrameIcon = nil
end

function WorldMarker.SetIcon(self, assetId, imageColor3)
    if assetId ~= nil then
        if self.FrameIcon == nil then
            self:CreateFrameIcon()
        end

        self.FrameIcon.Image = ("rbxassetid://%d"):format(assetId)

        if imageColor3 then
            self.FrameIcon.ImageColor3 = imageColor3
        end

        self:SetRadius(self.Radius)
    elseif self.FrameIcon ~= nil then
        self:DestroyFrameIcon()
    end
end

function WorldMarker.SetPosition(self, position)
    self.Position = position
end

function WorldMarker.GetPosition(self)
    return self.Position
end

function WorldMarker.SetRadius(self, radius)
    self.Radius = radius
    self.Frame.Size = UDim2.new(0, 2 * radius, 0, 2 * radius)

    if self.FrameIcon ~= nil then
        if radius < 8 then
            if self.FrameIcon.Visible == true then
                self.FrameIcon.Visible = false
            end
        elseif self.FrameIcon.Visible == false then
            self.FrameIcon.Visible = true
        end
    end
end

function WorldMarker.AnimateRadius(self, endRadius)
    if self.AnimRadius ~= nil then
        self.AnimRadius:Destroy()
        self.AnimRadius = nil
    end

    self.StartRadius = self.Radius
    self.EndRadius = endRadius

    local anim = Anim.new(0.1)

    anim.OnCompleted:Connect(function()
        self.AnimRadius:Destroy()
        self.AnimRadius = nil
        self:SetRadius(self.EndRadius)
    end)
    self.AnimRadius = anim
end

function WorldMarker.SetAdornee(self, adornee)
    self._adornee = adornee
    self.Position = self._adornee.Position
end

function WorldMarker.GetAdornee(self)
    return self._adornee
end

function WorldMarker.Update(self)
    if not self.Enabled then
        return
    end

    local AbsoluteSize = self.ScreenGui.AbsoluteSize
    local X = AbsoluteSize.X
    local Y = AbsoluteSize.Y

    if self._adornee then
        self.Position = self._adornee.Position
    end

    if not self.Position then
        return
    end

    local screenPoint = CurrentCamera:WorldToViewportPoint(self.Position)
    local X2 = screenPoint.X
    local Y2 = screenPoint.Y
    local v1 = screenPoint.Z < 0
    local v2 = self.Radius + 4
    local v3 = self.Radius + 4
    local v4 = false

    if X2 < v2 then
        X2 = v2
        v4 = true
    end

    if X - v2 < X2 then
        X2 = X - v2
        v4 = true
    end

    if Y2 < v3 then
        Y2 = v3
        v4 = true
    end

    if Y - v3 < Y2 then
        Y2 = Y - v3
        v4 = true
    end

    if v1 then
        v4 = true

        local v6 = X2
        local v7 = Y2

        X2 = X - X2
        Y2 = Y - Y2

        if math.min(X2, v6) < math.min(Y2, v7) then
            X2 = if X2 < v6 then v2 else X - v2
        else
            Y2 = if Y2 < v7 then v3 else Y - v3
        end
    end

    self.Frame.Position = UDim2.new(0, X2, 0, Y2)

    local Character = LocalPlayer.Character
    local RootPart

    if Character == nil then
        RootPart = nil
    else
        local Humanoid = Character:FindFirstChild("Humanoid")

        RootPart = if Humanoid == nil then nil else Humanoid.RootPart
    end

    local v5 = if RootPart then (RootPart.Position - self.Position).Magnitude else (1/0)
    local endRadius

    if v4 then
        endRadius = self._sizes[1]
    else
        for i = 2, #self._sizes do
            local v8 = self._sizes[i][1]
            local v9 = self._sizes[i][2]

            if v5 <= v8 then
                endRadius = v9
                break
            end
        end
    end

    assert(endRadius)

    if self.EndRadius ~= endRadius then
        self:AnimateRadius(endRadius)
    end

    if self.AnimRadius ~= nil then
        local v10 = self.AnimRadius:Update()

        self:SetRadius(self.StartRadius * (1 - v10) + self.EndRadius * v10)
    end
end

function WorldMarker.Destroy(self)
    self._maid:Destroy()
    self._maid = nil
    self.ScreenGui = nil
    self.Position = nil
    setmetatable(self, nil)
end

return WorldMarker
