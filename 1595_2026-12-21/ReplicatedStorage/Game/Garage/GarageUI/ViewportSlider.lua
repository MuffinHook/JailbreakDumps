local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Std.Signal)
local Maid = require(ReplicatedStorage.Std.Maid)
local ScrollingFrame = require(ReplicatedStorage.Module.ScrollingFrame)
local ViewportSlider = {}

ViewportSlider.__index = ViewportSlider

function ViewportSlider.new(listItem, callback, p1, viewportUpdate)
    local self = setmetatable({}, ViewportSlider)

    self.Alpha = 0
    self.Maid = Maid.new()
    self.ListItem = listItem
    self.ViewportUpdate = viewportUpdate
    self.OnMouseEnter = Signal.new()
    self.Maid:GiveTask(self.OnMouseEnter)
    self.OnMouseLeave = Signal.new()
    self.Maid:GiveTask(self.OnMouseLeave)
    self.OnMouseClick = Signal.new()
    self.Maid:GiveTask(self.OnMouseClick)

    local ImageLabel = Instance.new("ImageLabel")

    ImageLabel.Size = UDim2.new(0.6, 0, 1, 0)
    ImageLabel.LayoutOrder = 1
    ImageLabel.Image = "rbxassetid://5925879669"
    ImageLabel.ScaleType = Enum.ScaleType.Slice
    ImageLabel.SliceCenter = Rect.new(30, 30, 100, 100)
    ImageLabel.BackgroundTransparency = 1
    ImageLabel.BackgroundColor3 = Color3.new(1, 1, 1)
    self.Container = ImageLabel

    local UIAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")

    UIAspectRatioConstraint.AspectRatio = 3.825
    UIAspectRatioConstraint.AspectType = Enum.AspectType.ScaleWithParentSize
    UIAspectRatioConstraint.DominantAxis = Enum.DominantAxis.Width
    UIAspectRatioConstraint.Parent = ImageLabel

    local Frame = Instance.new("Frame")

    Frame.BackgroundTransparency = 1
    Frame.Size = UDim2.new(1, 0, 0.85, 0)
    Frame.Active = true
    Frame.ClipsDescendants = true
    Frame.Parent = ImageLabel

    local Frame2 = Instance.new("Frame")

    Frame2.BackgroundTransparency = 1
    Frame2.Size = UDim2.new(1, 0, 0.15, 0)
    Frame2.Position = UDim2.new(0, 0, 0.85, 0)
    Frame2.ClipsDescendants = false
    Frame2.Parent = ImageLabel
    self._containerBottom = Frame2

    local Frame3 = Instance.new("Frame")

    Frame3.Size = UDim2.new(1, 0, 1, 0)
    Frame3.BackgroundTransparency = 1
    Frame3.Parent = Frame

    local UIListLayout = Instance.new("UIListLayout")

    UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
    UIListLayout.FillDirection = Enum.FillDirection.Horizontal
    UIListLayout.Parent = Frame3
    self.UIListLayout = UIListLayout

    local scrollingFrame = ScrollingFrame.new(Frame3, true)

    self.mScrollingFrame = scrollingFrame

    local viewports = {}

    for i = 1, #listItem do
        local item = listItem[i]
        local Frame = Instance.new("Frame")

        Frame.LayoutOrder = i
        Frame.Size = UDim2.new(1, 0, 1, 0)
        Frame.BackgroundTransparency = 1
        Frame.Parent = Frame3

        local UIAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")

        UIAspectRatioConstraint.AspectRatio = 0.75
        UIAspectRatioConstraint.AspectType = Enum.AspectType.ScaleWithParentSize
        UIAspectRatioConstraint.DominantAxis = Enum.DominantAxis.Width
        UIAspectRatioConstraint.Parent = Frame

        local ImageLabel = Instance.new("ImageLabel")

        ImageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
        ImageLabel.Size = UDim2.new(self.Alpha, 0, self.Alpha)
        ImageLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
        ImageLabel.BackgroundTransparency = 1
        ImageLabel.Image = "rbxassetid://5834299976"
        ImageLabel.Selectable = true
        ImageLabel.Parent = Frame

        local ViewportFrame = Instance.new("ViewportFrame")

        ViewportFrame.LightDirection = Vector3.new(1, -1, 1)
        ViewportFrame.LightColor = Color3.new(1, 1, 1)
        ViewportFrame.Ambient = Color3.new(1, 1, 1)
        ViewportFrame.BackgroundTransparency = 1
        ViewportFrame.BorderSizePixel = 0
        ViewportFrame.Position = UDim2.new(0.05, 0, 0.037500000000000006, 0)
        ViewportFrame.Size = UDim2.new(0.9, 0, 0.925, 0)
        ViewportFrame.Parent = ImageLabel

        local Camera = Instance.new("Camera")

        Camera.Parent = ViewportFrame
        ViewportFrame.CurrentCamera = Camera

        local inst = p1(item)

        assert(inst)
        inst.Parent = ViewportFrame

        local viewport = {}

        viewport.Frame = ImageLabel
        viewport.Inst = inst
        viewport.Camera = Camera
        callback(item, viewport)
        table.insert(viewports, viewport)
        viewportUpdate(Camera, inst)

        local function OnMouseEnter()
            self.OnMouseEnter:Fire(item, viewport)
        end

        self.Maid:GiveTask(Frame.MouseEnter:Connect(OnMouseEnter))

        local function OnMouseLeave()
            self.OnMouseLeave:Fire(item, viewport)
        end

        self.Maid:GiveTask(Frame.MouseLeave:Connect(OnMouseLeave))

        local function OnMouseClick()
            self.OnMouseClick:Fire(item, viewport)
        end

        self.Maid:GiveTask(scrollingFrame:BindInput(Frame, {
            OnClick = OnMouseClick
        }))
    end

    self.Viewports = viewports

    return self
end

local function Ease_OutQuad(p2)
    return -(p2 - 2) * p2
end

function ViewportSlider:GetContainerBottom()
    return self._containerBottom
end

function ViewportSlider:SetParent(parent)
    self.Container.Parent = parent

    local AbsoluteContentSize = self.UIListLayout.AbsoluteContentSize

    self.UIListLayout.Parent.Size = UDim2.new(0, AbsoluteContentSize.X, 1, 0)
end

function ViewportSlider:AddBackButton()
    local ImageButton = Instance.new("ImageButton")

    ImageButton.BackgroundTransparency = 1
    ImageButton.Image = "rbxassetid://4933143781"
    ImageButton.Size = UDim2.new(0, 20, 0, 20)
    ImageButton.Position = UDim2.new(0, -6, 0, -6)
    ImageButton.Parent = self.Container
    self.OnMouseClickBack = ImageButton.MouseButton1Down
end

function ViewportSlider:Update()
    local now = tick()
    local dt = now - (self.LastUpdate or now)

    self.LastUpdate = now

    local Viewports = self.Viewports

    if self.Alpha < 1 then
        self.Alpha += dt * (1 / (#Viewports * 0.1))
    else
        self.Alpha = 1
    end

    local v1 = 1 / #Viewports
    local X = self.Container.AbsolutePosition.X
    local v2 = X + self.Container.AbsoluteSize.X

    for i = 1, #Viewports do
        local viewport = Viewports[i]
        local v3 = self.Alpha - (i - 1) / (#Viewports * (v1 + 1))
        local v4 = v3 > 0 and math.min(v3 / v1, 1) or 0

        viewport.Frame.Size = UDim2.new(0.9 * v4, 0, 0.9 * v4, 0)

        local X2 = viewport.Frame.AbsolutePosition.X

        if X < X2 + viewport.Frame.AbsoluteSize.X and X2 < v2 then
            self.ViewportUpdate(viewport.Camera, viewport.Inst)
        end
    end
end

function ViewportSlider:Destroy()
    local Viewports = self.Viewports

    for i = 1, #Viewports do
        Viewports[i].Frame:Destroy()
    end

    self.mScrollingFrame:Destroy()
    self.Container:Destroy()
    self.Maid:Destroy()
    self.Maid = nil
end

return ViewportSlider
