local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local Eyelids = Roact.PureComponent:extend("Eyelids")

function Eyelids.init(self)
    self.maid = Maid.new()
end

function Eyelids.render(self)
    local size = self.props.pctClosed:map(function(p3)
        return UDim2.new(1, 0, p3 / 2, 0)
    end)

    return createElement("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0)
    }, {
        Top = createElement("Frame", {
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.new(0, 0, 0),
            AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0, 0),
            Size = size
        }),
        Bottom = createElement("Frame", {
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.new(0, 0, 0),
            AnchorPoint = Vector2.new(0.5, 1),
            Position = UDim2.new(0.5, 0, 1, 0),
            Size = size
        })
    })
end

function Eyelids.didMount(_)
end

function Eyelids.willUnmount(self)
    self.maid:DoCleaning()
end

return Eyelids
