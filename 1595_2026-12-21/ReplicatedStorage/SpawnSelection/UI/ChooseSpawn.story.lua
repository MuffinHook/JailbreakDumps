local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local RoactRodux = require(ReplicatedStorage.RoactRodux)

return function(parent)
    local App = Roact.Component:extend("App")
    local store = require(ReplicatedStorage.App.store)
    local ChooseSpawn = require(script.Parent.ChooseSpawn)

    function App.init(_)
    end

    store:dispatch({
        type = "setSpawnSelectionOfferVisible",
        visible = true
    })
    store:dispatch({
        type = "setLastDiedAt",
        lastDiedAt = workspace:GetServerTimeNow()
    })

    function App.render(_)
        return Roact.createElement(RoactRodux.StoreProvider, {
            store = store
        }, { Roact.createElement(ChooseSpawn, {}) })
    end

    function App.willUnmount(_)
    end

    local handle = Roact.mount(Roact.createElement(App), parent)

    return function()
        Roact.unmount(handle)
    end
end
