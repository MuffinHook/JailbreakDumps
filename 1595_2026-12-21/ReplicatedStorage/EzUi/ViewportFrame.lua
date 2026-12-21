local RunService = game:GetService("RunService")
local EzUi = script:FindFirstAncestor("EzUi")
local Dictionary = require(EzUi.Dictionary)
local Maid = require(EzUi.Parent.Std.Maid)
local Roact = require(EzUi.Parent.Roact)
local createElement = Roact.createElement
local ViewportFrame = Roact.PureComponent:extend("ViewportFrame")

ViewportFrame.defaultProps = {
    fieldOfView = 70,
    size = UDim2.new(1, 0, 1, 0),
    position = UDim2.new(0, 0, 0, 0)
}

function ViewportFrame.init(self)
    self.maid = Maid.new()

    if self.props.cameraRef then
        self.cameraRef = self.props.cameraRef
    else
        self.cameraRef = Roact.createRef()
    end

    if self.props.viewportRef then
        self.viewportRef = self.props.viewportRef
    else
        self.viewportRef = Roact.createRef()
    end
end

function ViewportFrame.render(self)
    return createElement(
        "ViewportFrame",
        {
            BackgroundColor3 = self.props.backgroundColor,
            BackgroundTransparency = self.props.backgroundTransparency,
            BorderSizePixel = 0,
            Position = self.props.position,
            Size = self.props.size,
            AnchorPoint = self.props.anchorPoint,
            ZIndex = self.props.zIndex,
            Ambient = Color3.new(1, 1, 1),
            LightColor = Color3.new(1, 1, 1),
            CurrentCamera = self.cameraRef,
            [Roact.Ref] = self.viewportRef
        },
        Dictionary.merge({
            Camera = createElement("Camera", {
                FieldOfView = self.props.fieldOfView,
                [Roact.Ref] = self.cameraRef
            })
        }, self.props[Roact.Children])
    )
end

function ViewportFrame._updateViewport(self)
    local value = self.cameraRef:getValue()
    local inst = self.maid.inst

    if inst and inst.Parent ~= nil then
        self.props.updateCamera(value, inst)
    end
end

function ViewportFrame._reparent(self)
    local value = self.viewportRef:getValue()

    self.maid.inst = nil

    if self.props.getInst then
        local v1 = task.delay(math.random() * 0.1, function()
            local inst = self.props.getInst()

            self.maid.inst = inst
            inst.Parent = value
        end)

        function self.maid.cancelDelayThread()
            task.cancel(v1)
        end
    end

    self:_updateViewport()
end

function ViewportFrame.didMount(self)
    self:_reparent()
    self.maid.updateCamera = RunService.Heartbeat:Connect(function()
        self:_updateViewport()
    end)
end

function ViewportFrame.didUpdate(self, prevProps)
    if self.props.getInstCompare and self.props.getInstCompare ~= prevProps.getInstCompare
        or not self.props.getInstCompare and self.props.getInst ~= prevProps.getInst then
        self:_reparent()
    end
end

function ViewportFrame.willUnmount(self)
    self.maid:DoCleaning()
end

return ViewportFrame
