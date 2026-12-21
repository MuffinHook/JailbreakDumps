local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local Roact = require(ReplicatedStorage.Roact)
local RoactRodux = require(ReplicatedStorage.RoactRodux)
local createElement = Roact.createElement
local LicensePlate = require(ReplicatedStorage.Speedometer.UI.LicensePlate)
local PortalBase = require(script.Parent.PortalBase)
local PortalLicensePlate = Roact.PureComponent:extend("PortalLicensePlate")

local function getPlateText(equipped)
    local LicensePlate = equipped.LicensePlate

    if LicensePlate and LicensePlate ~= "None" then
        return LicensePlate
    end

    local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()

    if LocalVehiclePacket and LocalVehiclePacket.Model then
        local Model = LocalVehiclePacket.Model:FindFirstChild("Model")

        if Model then
            local plate = Model:FindFirstChild("plate")

            if plate then
                local SurfaceGui = plate:FindFirstChild("SurfaceGui")

                if SurfaceGui then
                    return SurfaceGui.Frame.TextLabel.Text
                end
            end
        end
    end

    return "JAILBRK"
end

function PortalLicensePlate.render(self)
    local title

    for _, category in ipairs(self.props.categories) do
        if category.name == "LicensePlate" then
            title = category.title
            break
        end
    end

    return createElement(PortalBase, {
        sortEnabled = false,
        colsPerRow = 1,
        rowsPerPage = 1,
        title = title or "License Plate",
        items = {},
        metadata = {},
        cornerPixel = self.props.cornerPixel,
        portalRatio = self.props.portalRatio,
        paddingRatio = self.props.paddingRatio,
        bodyElement = createElement(LicensePlate, {
            text = getPlateText(self.props.equipped),
            size = UDim2.new(0.85, 0, 0.85, 0),
            position = UDim2.new(0.5, 0, 0.5, 0),
            onClickClose = function()
            end,
            onClickApply = function(p3)
                if #p3 == 0 then
                    return
                end

                if self.props.attemptBuyItem then
                    self.props.attemptBuyItem("LicensePlate", p3)
                end
            end
        })
    })
end

return RoactRodux.connect(function(state)
    return {
        categories = state.garageCategories,
        equipped = state.garageEquipped
    }
end)(PortalLicensePlate)
