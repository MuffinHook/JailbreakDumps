local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ProgressBar = require(script.Parent.ProgressBar)
local Roact = require(ReplicatedStorage.Roact)

return function(parent)
    local App = Roact.Component:extend("App")

    function App.init(_)
    end

    function App.render(_)
        return Roact.createElement(ProgressBar, {})
    end

    function App.willUnmount(_)
    end

    local handle = Roact.mount(Roact.createElement(App), parent)

    return function()
        Roact.unmount(handle)
    end
end
