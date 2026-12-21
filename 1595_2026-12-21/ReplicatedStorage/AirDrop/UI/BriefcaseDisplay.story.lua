local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local EnumRarity = require(ReplicatedStorage.RewardSpinner.EnumRarity)

return function(parent)
    local App = Roact.Component:extend("App")
    local BriefcaseDisplay = require(script.Parent.BriefcaseDisplay)

    function App.render(_)
        return Roact.createElement(BriefcaseDisplay, {
            probs = {
                [EnumRarity.Common] = 75,
                [EnumRarity.Rare] = 20,
                [EnumRarity.UltraRare] = 5,
                [EnumRarity.Epic] = 0,
                [EnumRarity.Legendary] = 0
            }
        })
    end

    function App.willUnmount(_)
    end

    local handle = Roact.mount(Roact.createElement(App), parent)

    return function()
        Roact.unmount(handle)
    end
end
