local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Roact = require(ReplicatedStorage.Roact)
local Maid = require(ReplicatedStorage.Std.Maid)
local StationTile = require(ReplicatedStorage.Radio.UI.StationTile)
local createElement = Roact.createElement

local function isPress(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local StationCarousel = Roact.Component:extend("StationCarousel")

StationCarousel.defaultProps = {
    width = 558,
    height = 158,
    tileSize = 147,
    pitch = 160,
    x0 = 7,
    y0 = 5,
    maxScroll = 0
}

function StationCarousel.init(self)
    self.maid = Maid.new()
    self.pressMaid = Maid.new()
    self.maid:GiveTask(self.pressMaid)
    self.frameRef = Roact.createRef()
    self.tileRefs = {}
    self.dragging = false
    self.dragEndedAt = (-1/0)
end

function StationCarousel._tileRef(self, selectedIndex)
    local ref = self.tileRefs[selectedIndex]

    if not ref then
        ref = Roact.createRef()
        self.tileRefs[selectedIndex] = ref
    end

    return ref
end

function StationCarousel._pixelsPerTile(self)
    local value = self.frameRef:getValue()
    local v1 = if value and value.AbsoluteSize.X > 0 then value.AbsoluteSize.X / self.props.width else 1

    return self.props.pitch * v1
end

function StationCarousel._isOver(self, p5)
    local value = self.frameRef:getValue()

    if not value then
        return false
    end

    local AbsolutePosition = value.AbsolutePosition
    local AbsoluteSize = value.AbsoluteSize

    return p5.X >= AbsolutePosition.X
        and p5.X <= AbsolutePosition.X + AbsoluteSize.X
        and p5.Y >= AbsolutePosition.Y
        and p5.Y <= AbsolutePosition.Y + AbsoluteSize.Y
end

function StationCarousel._wheel(self, p7)
    local props = self.props

    props.onScroll((math.clamp(props.getScrollTarget() - p7, 0, props.maxScroll)))
end

function StationCarousel._pressBegan(self, press)
    if press.UserInputType ~= Enum.UserInputType.MouseButton1 and press.UserInputType ~= Enum.UserInputType.Touch
        or self.press == press then
        return
    end

    self.pressMaid:DoCleaning()

    local props = self.props
    local X = press.Position.X
    local value = props.scroll:getValue()
    local v2 = self:_pixelsPerTile()
    local v3 = false
    local t1 = {}

    self.press = press
    self.pressMaid:GiveTask(function()
        self.press = nil

        if self.dragging then
            self.dragging = false
            self.dragEndedAt = os.clock()
        end
    end)

    local function moveTo(p9)
        local v4 = p9 - X

        if not v3 then
            if math.abs(v4) < 8 then
                return
            end

            v3 = true
            self.dragging = true
        end

        local v5 = value - v4 / v2

        if v5 < 0 then
            v5 *= 0.35
        elseif props.maxScroll < v5 then
            v5 = props.maxScroll + (v5 - props.maxScroll) * 0.35
        end

        props.onScroll(v5, true)

        local now = os.clock()

        table.insert(t1, { now, v5 })

        while #t1 > 2 and now - t1[1][1] > 0.08 do
            table.remove(t1, 1)
        end
    end

    local function release()
        if v3 then
            local value = props.scroll:getValue()
            local v6 = t1[1]
            local v7 = t1[#t1]
            local v8 = if v6 and v7 and v7[1] > v6[1] and os.clock() - v7[1] < 0.08 then (v7[2] - v6[2]) / (v7[1] - v6[1]) else 0

            props.onScroll((math.clamp(value + v8 * 0.12, 0, props.maxScroll)))
        end

        self.pressMaid:DoCleaning()
    end

    self.pressMaid:GiveTask(UserInputService.InputChanged:Connect(function(input)
        if press.UserInputType == Enum.UserInputType.Touch and input == press
            or press.UserInputType == Enum.UserInputType.MouseButton1
                and input.UserInputType == Enum.UserInputType.MouseMovement then
            moveTo(input.Position.X)
        end
    end))
    self.pressMaid:GiveTask(UserInputService.InputEnded:Connect(function(input)
        if input == press
            or press.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == press.UserInputType then
            release()
        end
    end))
end

function StationCarousel._linkTiles(self)
    for i = 1, #self.props.stations do
        local v9 = self.tileRefs[i] and self.tileRefs[i]:getValue()

        if v9 then
            local nextSelectionLeft = self.tileRefs[i - 1] and self.tileRefs[i - 1]:getValue()
            local nextSelectionRight = self.tileRefs[i + 1] and self.tileRefs[i + 1]:getValue()

            v9.NextSelectionLeft = nextSelectionLeft
            v9.NextSelectionRight = nextSelectionRight
        end
    end
end

function StationCarousel.didMount(self)
    self:_linkTiles()

    if RunService:IsRunning() then
        self.maid:GiveTask(UserInputService.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseWheel
                and self:_isOver(UserInputService:GetMouseLocation()) then
                self:_wheel(input.Position.Z)
            end
        end))
    end
end

function StationCarousel.didUpdate(self)
    self:_linkTiles()
end

function StationCarousel.willUnmount(self)
    self.maid:DoCleaning()
end

function StationCarousel.render(self)
    local props = self.props
    local children = {}

    local function pressBegan(_, press)
        self:_pressBegan(press)
    end

    for selectedIndex, station in props.stations do
        children["Station" .. selectedIndex] = createElement(StationTile, {
            station = station,
            selected = selectedIndex == props.selectedIndex,
            slot = props.scroll:map(function(p16)
                return selectedIndex - 1 - p16
            end),
            x0 = props.x0,
            y0 = props.y0,
            tileSize = props.tileSize,
            pitch = props.pitch,
            tileRef = self:_tileRef(selectedIndex),
            onInputBegan = pressBegan,
            onSelectionGained = function()
                if props.onTileFocused then
                    props.onTileFocused(selectedIndex)
                end
            end,
            onActivated = function()
                if self.dragging or os.clock() - self.dragEndedAt < 0.25 then
                    return
                end

                if props.onStationSelected then
                    props.onStationSelected(selectedIndex)
                end
            end
        })
    end

    return createElement("Frame", {
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Active = true,
        Position = props.position,
        Size = UDim2.fromOffset(props.width, props.height),
        [Roact.Ref] = self.frameRef,
        [Roact.Event.InputBegan] = pressBegan,
        [Roact.Event.InputChanged] = function(_, input)
            if input.UserInputType == Enum.UserInputType.MouseWheel and not RunService:IsRunning() then
                self:_wheel(input.Position.Z)
            end
        end
    }, children)
end

return StationCarousel
