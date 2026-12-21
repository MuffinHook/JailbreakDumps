local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)

return function(parent)
    local App = Roact.Component:extend("App")
    local Grid = require(script.Parent.Grid)

    function App.init(self)
        self:setState({
            countInner = 3,
            countOuter = 4
        })
    end

    function App.render(self)
        return Roact.createElement(Grid, {
            position = UDim2.new(1, 0, 1, 0),
            anchorPoint = Vector2.new(1, 1),
            size = UDim2.new(0.2, 0, 0.5, 0),
            countInner = self.state.countInner,
            countOuter = self.state.countOuter
        })
    end

    function App.willUnmount(_)
    end

    local handle = Roact.mount(Roact.createElement(App), parent)

    return function()
        Roact.unmount(handle)
    end
end
