local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement

return function(parent)
    local App = Roact.Component:extend("App")
    local Tooltip = require(script.Parent.Tooltip)

    function App.init(self)
        self:setState({
            visible = true
        })
    end

    function App.render(_)
        return createElement(Tooltip, {
            text = "noice"
        })
    end

    function App.willUnmount(_)
    end

    local handle = Roact.mount(Roact.createElement(App), parent)

    return function()
        Roact.unmount(handle)
    end
end
