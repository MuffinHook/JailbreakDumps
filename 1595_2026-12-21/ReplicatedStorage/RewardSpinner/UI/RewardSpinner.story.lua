local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local RoactRodux = require(ReplicatedStorage.RoactRodux)
local EnumRarity = require(ReplicatedStorage.RewardSpinner.EnumRarity)

return function(parent)
    local App = Roact.Component:extend("App")
    local RewardSpinner = require(script.Parent.RewardSpinner)
    local store = require(ReplicatedStorage.App.store)
    local t1 = {}
    local n1 = 0

    for _ = 1, 80 do
        table.insert(t1, {
            Type = "Cash",
            Amount = if math.random() > 0.5 then 1000 else 0,
            RarityId = EnumRarity.Epic
        })
    end

    function App.init(_)
        store:dispatch({
            type = "setRewardSpinnerConfig",
            duration = 5,
            winIndex = 77,
            items = t1,
            extraText = "Spin num: " .. tostring(n1)
        })
    end

    function App.render(_)
        return Roact.createElement(RoactRodux.StoreProvider, {
            store = store
        }, {
            Roact.createElement(RewardSpinner, {
                onFinished = function()
                    n1 += 1
                    store:dispatch({
                        type = "setRewardSpinnerConfig",
                        duration = 5,
                        winIndex = 77,
                        items = t1,
                        extraText = "Spin num: " .. tostring(n1)
                    })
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
