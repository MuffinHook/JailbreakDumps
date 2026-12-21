local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local RoactRodux = require(ReplicatedStorage.RoactRodux)

return function(parent)
    local App = Roact.Component:extend("App")
    local PlacerApp = require(ReplicatedStorage.Home.UI.PlacerApp)
    local homeStore = require(ReplicatedStorage.Home.homeStore)

    function App.init(_)
    end

    function App.render(_)
        return Roact.createElement(RoactRodux.StoreProvider, {
            store = homeStore
        }, {
            Roact.createElement(PlacerApp, {
                aspectRatio = 5,
                verticalPaddingRatio = 25.6,
                showPlace = true
            })
        })
    end

    local handle = Roact.mount(Roact.createElement(App), parent)

    return function()
        Roact.unmount(handle)
    end
end
