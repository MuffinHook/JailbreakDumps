local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local RoactRodux = require(ReplicatedStorage.RoactRodux)

return function(parent)
    local App = Roact.Component:extend("App")
    local store = require(ReplicatedStorage.App.store)
    local Trade = require(script.Parent.Trade)

    function App.init(_)
        store:dispatch({
            type = "updateTraderMe",
            userId = 2025110,
            displayName = "badcc",
            ready = true
        })
        store:dispatch({
            type = "updateTraderThem",
            userId = 2837719,
            displayName = "asimo3089",
            ready = false
        })
        store:dispatch({
            type = "setTradeActive",
            value = true
        })
    end

    function App.render(_)
        return Roact.createElement(RoactRodux.StoreProvider, {
            store = store
        }, { Roact.createElement(Trade, {}) })
    end

    function App.willUnmount(_)
    end

    local handle = Roact.mount(Roact.createElement(App), parent)

    return function()
        Roact.unmount(handle)
    end
end
