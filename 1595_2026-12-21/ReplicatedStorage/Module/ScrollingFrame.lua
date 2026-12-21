game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")
local MakeMaid = require(script.ScrollingFrameMaid).MakeMaid
local SpringPhysics = require(script.SpringPhysics)
local Signal = require(script.Signal)
local Scroller = {}

Scroller.ClassName = "Scroller"
Scroller.__index = Scroller
Scroller._Position = 0
Scroller._Min = 0
Scroller._Max = 100
Scroller._ViewSize = 50

function Scroller.new()
    local self = setmetatable({}, Scroller)

    self.Spring = SpringPhysics.Spring.New(0)
    self.Spring.Speed = 20

    return self
end

function Scroller:GetTimesOverBounds(p2)
    return self:GetDisplacementPastBounds(p2) / self.BackBounceInputRange
end

function Scroller:GetDisplacementPastBounds(p4)
    if self.ContentMax < p4 then
        return p4 - self.ContentMax
    end

    if p4 < self.ContentMin then
        return p4
    end

    return 0
end

function Scroller.GetScale(self, p6)
    return 1 - 0.5 ^ math.abs(p6)
end

function Scroller:__index(key)
    if key == "TotalContentLength" then
        return self._Max - self._Min
    end

    if key == "ViewSize" then
        return self._ViewSize
    end

    if key == "Max" then
        return self._Max
    end

    if key == "ContentMax" then
        if self._Max <= self.ContentMin + self._ViewSize then
            return self.ContentMin
        end

        return self._Max - self._ViewSize
    end

    if key == "Min" or key == "ContentMin" then
        return self._Min
    end

    if key == "Position" then
        return self.Spring.Position
    end

    if key == "BackBounceInputRange" or key == "BackBounceRenderRange" then
        return self._ViewSize
    end

    if key == "ContentScrollPercentSize" then
        if self.TotalContentLength == 0 then
            return 0
        end

        return self._ViewSize / self.TotalContentLength
    end

    if key == "RenderedContentScrollPercentSize" then
        local Position = self.Position

        return self.ContentScrollPercentSize * (1 - self:GetScale(self:GetTimesOverBounds(Position)))
    end

    if key == "ContentScrollPercent" then
        return (self.Position - self._Min) / (self.TotalContentLength - self._ViewSize)
    end

    if key == "RenderedContentScrollPercent" then
        local ContentScrollPercent = self.ContentScrollPercent

        if ContentScrollPercent < 0 then
            return 0
        end

        if ContentScrollPercent > 1 then
            return 1
        end

        return ContentScrollPercent
    end

    if key == "BoundedRenderPosition" then
        local Position = self.Position
        local TimesOverBounds = self:GetTimesOverBounds(Position)
        local Scale = self:GetScale(TimesOverBounds)

        if TimesOverBounds > 0 then
            return -self.ContentMax - Scale * self.BackBounceRenderRange
        end

        if TimesOverBounds < 0 then
            return self.ContentMin + Scale * self.BackBounceRenderRange
        end

        return -Position
    end

    if key == "Velocity" then
        return self.Spring.Velocity
    end

    if key == "Target" then
        return self.Spring.Target
    end

    if key == "AtRest" then
        return math.abs(self.Spring.Target - self.Spring.Position) < 1e-5 and math.abs(self.Spring.Velocity) < 1e-5
    end

    if Scroller[key] then
        return Scroller[key]
    end

    error(("[Scroller] - '%s' is not a valid member"):format((tostring(key))))
end

function Scroller:__newindex(key, value)
    if Scroller[key] or key == "Spring" then
        rawset(self, key, value)
    elseif key == "Min" or key == "ContentMin" then
        self._Min = value
    elseif key == "Max" then
        self._Max = value
        self.Target = self.Target
    elseif key == "TotalContentLength" then
        self.Max = self._Min + value
    elseif key == "ViewSize" then
        self._ViewSize = value
    elseif key == "Position" then
        self.Spring.Position = value
    elseif key == "TargetContentScrollPercent" then
        self.Target = self._Min + value * (self.TotalContentLength - self._ViewSize)
    elseif key == "ContentScrollPercent" then
        self.Position = self._Min + value * (self.TotalContentLength - self._ViewSize)
    elseif key == "Target" then
        if self.ContentMax < value then
            value = self.ContentMax
        elseif value < self.ContentMin then
            value = self.ContentMin
        end

        self.Spring.Target = value
    elseif key == "Velocity" then
        self.Spring.Velocity = value
    else
        error(("[Scroller] - '%s' is not a valid member"):format((tostring(key))))
    end
end

local Base = {}

Base.ClassName = "Base"
Base.__index = Base

function Base.new(p9)
    local self = setmetatable({}, Base)

    self.Maid = MakeMaid()
    self.Gui = p9 or error("No Gui")
    self.Container = self.Gui.Parent or error("No container")

    return self
end

function Base:Destroy()
    self.Maid:DoCleaning()
    self.Maid = nil
    setmetatable(self, nil)
end

local Scrollbar = setmetatable({}, Base)

Scrollbar.ClassName = "Scrollbar"
Scrollbar.__index = Scrollbar

function Scrollbar.new(p11, p12)
    local self = setmetatable(Base.new(p11), Scrollbar)

    self.ScrollingFrame = p12 or error("No ScrollingFrame")
    self.ParentScroller = self.ScrollingFrame:GetScroller()
    self:UpdateRender()
    self.DraggingBegan = Signal.new()
    self.Maid.InputBeganGui = self.Gui.InputBegan:connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            self:InputBegan(input)
        end
    end)
    self.Maid.InputBeganContainer = self.Container.InputBegan:connect(function(lastContainerInputObject)
        if lastContainerInputObject.UserInputType == Enum.UserInputType.MouseButton1 then
            self.LastContainerInputObject = lastContainerInputObject
        end
    end)
    self.Maid.InputEndedContainer = self.Container.InputEnded:connect(function(input)
        if input == self.LastContainerInputObject then
            local v1 = self.Container.AbsoluteSize.Y * self.ParentScroller.ContentScrollPercentSize

            self.ParentScroller.TargetContentScrollPercent = (input.Position.Y - self.Container.AbsolutePosition.Y - v1 / 2) / (self.Container.AbsoluteSize.Y * (1 - self.ParentScroller.ContentScrollPercentSize))
            self.ParentScroller.Velocity = 0
            self.ScrollingFrame:FreeScroll()
        end
    end)

    return self
end

function Scrollbar:StopDrag()
    self.ScrollingFrame:StopDrag()
end

function Scrollbar:InputBegan(input)
    local maid = MakeMaid()
    local Position = input.Position
    local ContentScrollPercent = self.ParentScroller.ContentScrollPercent
    local VelocityTracker = self.ScrollingFrame:GetVelocityTracker(0.25)

    maid.InputChanged = UserInputService.InputChanged:connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            self.ParentScroller.ContentScrollPercent = ContentScrollPercent + (input.Position - Position).y / (self.Container.AbsoluteSize.Y * (1 - self.ParentScroller.ContentScrollPercentSize))
            self.ParentScroller.TargetContentScrollPercent = self.ParentScroller.ContentScrollPercent
            self.ScrollingFrame:UpdateRender()
            VelocityTracker()
        end
    end)
    maid.InputEnded = UserInputService.InputEnded:connect(function(input2)
        if input2 == input then
            self:StopDrag()
        end
    end)
    self.Maid.UpdateMaid = maid
    self.ScrollingFrame.Maid.UpdateMaid = maid
end

function Scrollbar:UpdateRender()
    if self.ParentScroller.TotalContentLength > self.ParentScroller.ViewSize then
        local RenderedContentScrollPercentSize = self.ParentScroller.RenderedContentScrollPercentSize

        self.Gui.Size = UDim2.new(UDim.new(RenderedContentScrollPercentSize, 0), self.Gui.Size.Y)
        self.Gui.Position = UDim2.new(
            UDim.new((1 - RenderedContentScrollPercentSize) * self.ParentScroller.RenderedContentScrollPercent, 0),
            self.Gui.Position.Y
        )
        self.Gui.Visible = true
    else
        self.Gui.Visible = false
    end
end

local ScrollingFrame = setmetatable({}, Base)

ScrollingFrame.ClassName = "ScrollingFrame"
ScrollingFrame.__index = ScrollingFrame

function ScrollingFrame.new(p16, horizontal)
    local self = setmetatable(Base.new(p16), ScrollingFrame)

    self.Scrollbars = {}
    self.Scroller = Scroller.new()
    self.Horizontal = horizontal
    self.Maid:GiveTask(self:BindInput(self.Container))
    self.Maid.ContainerChanged = self.Container.Changed:connect(function(property)
        if property == "AbsoluteSize" then
            self:UpdateScroller()
            self:FreeScroll()
        end
    end)
    self.Maid.GuiChanged = self.Gui.Changed:connect(function(property)
        if property == "AbsoluteSize" then
            self:UpdateScroller()
            self:FreeScroll()
        end
    end)
    self:UpdateScroller()
    self:UpdateRender()

    return self
end

function ScrollingFrame:GetScroller()
    return self.Scroller
end

function ScrollingFrame:AddScrollbar(imageButton)
    local scrollbar = Scrollbar.new(imageButton, self)

    table.insert(self.Scrollbars, scrollbar)
    self.Maid[imageButton] = scrollbar
end

function ScrollingFrame:AddScrollbarFromContainer(parent)
    local ImageButton = Instance.new("ImageButton")

    ImageButton.Size = UDim2.new(1, 0, 0, 100)
    ImageButton.Name = "ScrollBar"
    ImageButton.BackgroundColor3 = Color3.new(0.8, 0.8, 0.8)
    ImageButton.BorderSizePixel = 0
    ImageButton.Image = ""
    ImageButton.Parent = parent
    ImageButton.AutoButtonColor = false
    ImageButton.ZIndex = parent.ZIndex
    ImageButton.Parent = parent

    return self:AddScrollbar(ImageButton)
end

function ScrollingFrame:UpdateScroller()
    if self.Horizontal then
        self.Scroller.TotalContentLength = self.Gui.AbsoluteSize.x
        self.Scroller.ViewSize = self.Container.AbsoluteSize.x
    else
        self.Scroller.TotalContentLength = self.Gui.AbsoluteSize.y
        self.Scroller.ViewSize = self.Container.AbsoluteSize.y
    end
end

function ScrollingFrame:UpdateRender()
    if self.Horizontal then
        self.Gui.Position = UDim2.new(UDim.new(0, self.Scroller.BoundedRenderPosition), self.Gui.Position.Y)
    else
        self.Gui.Position = UDim2.new(self.Gui.Position.X, UDim.new(0, self.Scroller.BoundedRenderPosition))
    end

    for _, scrollbar in pairs(self.Scrollbars) do
        scrollbar:UpdateRender()
    end
end

function ScrollingFrame:StopUpdate()
    self.Maid.UpdateMaid = nil
end

function ScrollingFrame:StopDrag()
    if self.Scroller:GetDisplacementPastBounds(self.Scroller.Position) == 0 then
        if self.Scroller.Velocity > 0 then
            self.Scroller.Target = math.max(self.Scroller.Target, self.Scroller.Position + self.Scroller.Velocity * 0.5)
        else
            self.Scroller.Target = math.min(self.Scroller.Target, self.Scroller.Position + self.Scroller.Velocity * 0.5)
        end
    end

    self:FreeScroll()
end

function ScrollingFrame:FreeScroll()
    local maid = MakeMaid()

    self:UpdateRender()
    maid.RenderStepped = RunService.RenderStepped:connect(function()
        self:UpdateRender()

        if self.Scroller.AtRest then
            self:StopUpdate()
        end
    end)
    self.Maid.UpdateMaid = maid
end

function ScrollingFrame:GetVelocityTracker(p26)
    p26 = p26 or 1
    self.Scroller.Velocity = 0

    local lastTime = tick()
    local ScrollerPosition = self.Scroller.Position

    return function()
        local ScrollerPosition2 = self.Scroller.Position
        local elapsed = tick() - lastTime

        lastTime = tick()

        local v2 = ScrollerPosition - ScrollerPosition2

        ScrollerPosition = ScrollerPosition2
        self.Scroller.Velocity -= v2 / (0.0001 + elapsed) * p26
    end
end

function ScrollingFrame:GetProcessInput(input)
    local ScrollerPosition = self.Scroller.Position
    local VelocityTracker = self:GetVelocityTracker(0.25)
    local Position = input.Position

    return function(p28)
        local v3 = if self.Horizontal then (p28.Position - Position).x else (p28.Position - Position).y
        local v4 = ScrollerPosition - v3

        self.Scroller.Position = v4
        self.Scroller.Target = v4
        self:UpdateRender()
        VelocityTracker()

        return v3
    end
end

function ScrollingFrame:ScrollTo(target, p30)
    self.Scroller.Target = target

    if p30 then
        self.Scroller.Position = self.Scroller.Target
        self.Scroller.Velocity = 0
    end
end

function ScrollingFrame:ScrollToTop(p32)
    self:ScrollTo(self.Scroller.Min, p32)
end

function ScrollingFrame:ScrollToBottom(p34)
    self:ScrollTo(self.Scroller.Max, p34)
end

function ScrollingFrame.BindInput(self, container, p36)
    local maid = MakeMaid()
    local lastTime = 0

    maid.GuiInputBegan = container.InputBegan:connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            local SelectedObject = GuiService.SelectedObject

            if SelectedObject then
                local now = tick()

                if now - lastTime > 0.1 then
                    lastTime = now

                    if self.Horizontal then
                        self.Scroller.Target = SelectedObject.AbsolutePosition.X - self.Gui.AbsolutePosition.X - 100
                    end

                    self:FreeScroll()
                end
            end
        end

        self:InputBegan(input, p36)
    end)
    maid.GuiInputChanged = container.InputChanged:connect(function(input)
        if container.Active and input.UserInputType == Enum.UserInputType.MouseWheel then
            self.Scroller.Target += -input.Position.z * 80
            self:FreeScroll()
        end
    end)
    maid.AllInputBegan = UserInputService.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Gamepad1 then
            local SelectedObject = GuiService.SelectedObject

            if SelectedObject and SelectedObject:IsDescendantOf(container) then
                self:InputBegan(input, p36)
            end
        end
    end)

    local lastTime2 = tick()

    maid.AllInputChanged = UserInputService.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Gamepad1 then
            if tick() - lastTime2 < 0.01 then
                return false
            end

            lastTime2 = tick()

            local SelectedObject = GuiService.SelectedObject

            if SelectedObject and SelectedObject:IsDescendantOf(container) then
                if self.Horizontal then
                    self.Scroller.Target = SelectedObject.AbsolutePosition.X - self.Gui.AbsolutePosition.X - 200
                end

                self:FreeScroll()
            end
        end
    end)

    return maid
end

function ScrollingFrame:InputBegan(input, p38)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.ButtonA then
        local maid = MakeMaid()
        local startTime = tick()
        local n1 = 0
        local ProcessInput = self:GetProcessInput(input)

        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            maid.InputChanged = UserInputService.InputChanged:connect(function(input, _)
                if input.UserInputType == Enum.UserInputType.MouseMovement then
                    n1 += math.abs((ProcessInput(input)))
                end
            end)
        elseif input.UserInputType == Enum.UserInputType.Touch then
            local function Update(input, _)
                if input.UserInputType == Enum.UserInputType.Touch then
                    n1 += math.abs((ProcessInput(input)))
                end
            end

            maid.InputChanged = UserInputService.InputChanged:connect(Update)
        end

        maid.Cleanup = function()
            self:UpdateRender()

            if p38 and p38.OnClick and (tick() - startTime <= 0.1 or n1 < 1) then
                p38.OnClick(input)
            end
        end
        maid.InputEnded = UserInputService.InputEnded:connect(function(input2, _)
            if input2 == input then
                self:StopDrag()
            end
        end)
        maid.WindowFocusReleased = UserInputService.WindowFocusReleased:connect(function()
            self:StopDrag()
        end)
        self.Maid.UpdateMaid = maid
    end
end

return ScrollingFrame
