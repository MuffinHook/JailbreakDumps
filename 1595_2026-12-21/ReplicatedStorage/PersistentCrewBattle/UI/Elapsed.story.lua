local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)

return function(parent)
    local App = Roact.Component:extend("App")
    local Elapsed = require(script.Parent.Elapsed)

    function App.init(_)
    end

    function App.render(_)
        return Roact.createElement(Elapsed, {
            alwaysShowMinutes = false,
            countDown = true,
            createdAt = workspace:GetServerTimeNow() + 20
        })
    end

    function App.willUnmount(_)
    end

    local handle = Roact.mount(Roact.createElement(App), parent)

    return function()
        Roact.unmount(handle)
    end
end
