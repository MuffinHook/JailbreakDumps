local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local RoactRodux = require(ReplicatedStorage.RoactRodux)

return function(parent)
    local App = Roact.Component:extend("App")
    local store = require(ReplicatedStorage.App.store)
    local TradeResult = require(script.Parent.TradeResult)

    function App.init(_)
        store:dispatch({
            type = "setTradeResult",
            value = {
                success = true,
                title = "Hello",
                body = "World"
            }
        })
    end

    function App.render(_)
        return Roact.createElement(RoactRodux.StoreProvider, {
            store = store
        }, { Roact.createElement(TradeResult, {}) })
    end

    function App.willUnmount(_)
    end

    local handle = Roact.mount(Roact.createElement(App), parent)

    return function()
        Roact.unmount(handle)
    end
end
