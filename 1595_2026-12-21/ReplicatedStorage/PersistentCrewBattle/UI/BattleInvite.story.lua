local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)

return function(parent)
    local App = Roact.Component:extend("App")
    local BattleInvite = require(script.Parent.BattleInvite)

    function App.init(_)
    end

    function App.render(_)
        return Roact.createElement(BattleInvite, {
            battleNumPlayersPerTeam = 3,
            ranked = true
        })
    end

    function App.willUnmount(_)
    end

    local handle = Roact.mount(Roact.createElement(App), parent)

    return function()
        Roact.unmount(handle)
    end
end
