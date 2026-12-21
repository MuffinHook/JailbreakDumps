local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local RoactRodux = require(ReplicatedStorage.RoactRodux)

return function(parent)
    local App = Roact.Component:extend("App")
    local BattleInvites = require(script.Parent.BattleInvites)
    local persistentCrewStore = require(ReplicatedStorage.PersistentCrew.persistentCrewStore)

    function App.init(_)
        persistentCrewStore:dispatch({
            type = "battleInvitesSet",
            list = {
                {
                    clanName = "CeilingFanCrew",
                    battleNumPlayersPerTeam = 5,
                    clanRating = 1500,
                    opposingClanOwnerName = "badcc",
                    ranked = false
                },
                {
                    clanName = "BadBoyz",
                    battleNumPlayersPerTeam = 4,
                    clanRating = 2000,
                    opposingClanOwnerName = "badcc",
                    ranked = true
                }
            }
        })
    end

    function App.render(_)
        return Roact.createElement(RoactRodux.StoreProvider, {
            store = persistentCrewStore
        }, {
            Roact.createElement(BattleInvites, {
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
