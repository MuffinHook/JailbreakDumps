local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local PartUtils = require(ReplicatedStorage.Std.PartUtils)
local RoactRodux = require(ReplicatedStorage.RoactRodux)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local Customize = require(ReplicatedStorage.Game.Garage.Customize)
local StoreData = require(ReplicatedStorage.Game.Garage.StoreData)
local CustomizeResult = Roact.PureComponent:extend("CustomizeResult")

function CustomizeResult.init(self)
    self:setState({
        hover = false
    })
    self.maid = Maid.new()
    self.cameraRef = Roact.createRef()
    self.viewportRef = Roact.createRef()
end

function CustomizeResult.render(self)
    return createElement("ViewportFrame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 0, 0, 0),
        Size = UDim2.new(1, 0, 1, 0),
        Ambient = Color3.new(1, 1, 1),
        LightColor = Color3.new(1, 1, 1),
        CurrentCamera = self.cameraRef,
        [Roact.Ref] = self.viewportRef
    }, {
        Camera = createElement("Camera", {
            FieldOfView = self.props.fieldOfView,
            [Roact.Ref] = self.cameraRef
        })
    })
end

function CustomizeResult._updateCustomize(self)
    if not self.model then
        return
    end

    local vehiclePacket = self.props.vehiclePacket
    local GarageSelection = vehiclePacket.GarageSelection or {}

    for key, value in pairs(self.props.equipped) do
        GarageSelection[key] = value
    end

    for _, value in ipairs(self.props.receipt) do
        GarageSelection[value.category] = value.name
    end

    local Map = StoreData.GetMapFromSelection(GarageSelection)
    local t1 = {
        Model = self.model,
        Make = vehiclePacket.Make,
        Type = vehiclePacket.Type
    }

    Customize.ApplyAll(Map, t1, GarageSelection)
end

function CustomizeResult._removeModel(self)
    if self.model then
        self.model:Destroy()
        self.model = nil
    end
end

function CustomizeResult._updateModel(self)
    self:_removeModel()

    local vehiclePacket = self.props.vehiclePacket

    if not vehiclePacket then
        return
    end

    local Model = vehiclePacket.Model

    if not Model then
        return
    end

    local clone = Model:Clone()

    VehicleUtils.CleanVehicleModel(clone)
    PartUtils.setAnchored(clone, true)
    clone.PrimaryPart = clone:FindFirstChild("BoundingBox")
    clone:SetPrimaryPartCFrame(CFrame.new(0, 0, 0))
    self.model = clone
    clone.Parent = self.viewportRef:getValue()
end

function CustomizeResult.didMount(self)
    self:_updateModel()
    self.maid:GiveTask(function()
        self:_removeModel()
    end)
    self:_updateCustomize()

    local value = self.cameraRef:getValue()

    self.maid.moveCamera = RunService.Heartbeat:Connect(function()
        if not self.model then
            return
        end

        local now = os.clock()
        local ExtentsSize = self.model:GetExtentsSize()
        local Magnitude = ExtentsSize.Magnitude
        local v1 = now / 2
        local v2 = v1 % 6.283185307179586

        value.CFrame = CFrame.Angles(0, v2, 0) * CFrame.Angles(
            -0.18849555921538758 + math.sin(v1 / 2) * 3.141592653589793 * 0.01,
            0,
            0
        ) * CFrame.new(0, 0, Magnitude * 0.66 + (math.cos(v1 * 2) * 0.5 + 0.5) * (ExtentsSize.Z / ExtentsSize.X) * 1.5)
    end)
end

function CustomizeResult.didUpdate(self, prevProps, _)
    if prevProps.vehiclePacket ~= self.props.vehiclePacket then
        self:_updateModel()
        self:_updateCustomize()
    end

    if prevProps.receipt ~= self.props.receipt or prevProps.equipped ~= self.props.equipped then
        self:_updateCustomize()
    end
end

function CustomizeResult.willUnmount(self)
    self.maid:DoCleaning()
end

return RoactRodux.connect(function(state, _)
    return {
        receipt = state.garageReceipt,
        equipped = state.garageEquipped,
        vehiclePacket = state.garageVehiclePacket
    }
end)(CustomizeResult)
