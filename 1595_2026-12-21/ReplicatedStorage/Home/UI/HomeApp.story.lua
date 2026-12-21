local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local RoactRodux = require(ReplicatedStorage.RoactRodux)

return function(parent)
    local App = Roact.Component:extend("App")
    local HomeApp = require(ReplicatedStorage.Home.UI.HomeApp)
    local homeStore = require(ReplicatedStorage.Home.homeStore)

    function App.init(_)
        homeStore:dispatch({
            type = "setVisible",
            value = true
        })
    end

    function App.render(_)
        return Roact.createElement(RoactRodux.StoreProvider, {
            store = homeStore
        }, {
            Roact.createElement(HomeApp, {
                aspectRatio = 3,
                verticalPaddingRatio = 128,
                attemptPlaceItem = function(...)
                    print("attemptPlaceItem", ...)
                end,
                attemptPurchaseItem = function(...)
                    print("attemptPurchaseItem", ...)
                end
            })
        })
    end

    local handle = Roact.mount(Roact.createElement(App), parent)

    return function()
        Roact.unmount(handle)
    end
end
