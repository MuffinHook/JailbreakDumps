local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)

return function(parent)
    local App = Roact.Component:extend("App")
    local TradeChat = require(script.Parent.TradeChat)

    function App.init(_)
    end

    function App.render(_)
        return Roact.createElement(TradeChat, {
            size = UDim2.new(1, 0, 1, 0)
        })
    end

    function App.willUnmount(_)
    end

    local handle = Roact.mount(Roact.createElement(App), parent)

    return function()
        Roact.unmount(handle)
    end
end
