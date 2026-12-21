local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)

return function(parent)
    local App = Roact.Component:extend("App")
    local ClanRating = require(script.Parent.ClanRating)

    function App.init(_)
    end

    function App.render(_)
        return Roact.createElement(ClanRating, {
            aspectRatio = 20,
            paddingRatio = 0.0078125,
            ownerName = "badcc",
            clanName = "Baboyz",
            clanRating = "1565",
            size = UDim2.fromScale(0.8, 0.1)
        })
    end

    function App.willUnmount(_)
    end

    local handle = Roact.mount(Roact.createElement(App), parent)

    return function()
        Roact.unmount(handle)
    end
end
