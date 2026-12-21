local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local RoactRodux = require(ReplicatedStorage.RoactRodux)

return function(parent)
    local App = Roact.Component:extend("App")
    local JoinOrCreate = require(script.Parent.JoinOrCreate)
    local persistentCrewStore = require(ReplicatedStorage.PersistentCrew.persistentCrewStore)

    function App.init(_)
    end

    function App.render(_)
        return Roact.createElement(RoactRodux.StoreProvider, {
            store = persistentCrewStore
        }, {
            Roact.createElement(JoinOrCreate, {
                aspectRatio = 1.7777777777777777,
                verticalPaddingRatio = 128
            }, {
                AspectRatioConstraint = Roact.createElement("UIAspectRatioConstraint", {
                    AspectRatio = 1.7777777777777777
                })
            })
        })
    end

    local handle = Roact.mount(Roact.createElement(App), parent)

    return function()
        Roact.unmount(handle)
    end
end
