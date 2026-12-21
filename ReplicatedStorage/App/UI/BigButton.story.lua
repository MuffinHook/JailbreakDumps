local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)

return function(parent)
    local App = Roact.Component:extend("App")
    local BigButton = require(script.Parent.BigButton)

    function App.init(_)
    end

    function App.render(_)
        return Roact.createElement(BigButton, {
            count = 3,
            imageId = 4912231216
        })
    end

    function App.willUnmount(_)
    end

    local handle = Roact.mount(Roact.createElement(App), parent)

    return function()
        Roact.unmount(handle)
    end
end
