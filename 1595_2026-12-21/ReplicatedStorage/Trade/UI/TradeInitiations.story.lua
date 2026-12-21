local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local RoactRodux = require(ReplicatedStorage.RoactRodux)

return function(parent)
    local App = Roact.Component:extend("App")
    local TradeInitiations = require(script.Parent.TradeInitiations)
    local store = require(ReplicatedStorage.App.store)

    function App.init(_)
        store:dispatch({
            type = "tradeInitiationsSet",
            list = {
                {
                    name = "badcc",
                    userId = 1
                },
                {
                    name = "asimo3089",
                    userId = 2
                },
                {
                    name = "TWENTYMOREMINUTES",
                    userId = 3
                }
            }
        })
    end

    function App.render(_)
        return Roact.createElement(RoactRodux.StoreProvider, {
            store = store
        }, {
            Roact.createElement(TradeInitiations, {
                onAccept = function(p3)
                    print("accept", p3)
                end,
                onDecline = function(p4)
                    print("decline", p4)
                end
            })
        })
    end

    function App.willUnmount(_)
    end

    local handle = Roact.mount(Roact.createElement(App), parent)

    return function()
        Roact.unmount(handle)
    end
end
