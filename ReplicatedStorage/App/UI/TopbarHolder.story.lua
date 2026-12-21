local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local RoactRodux = require(ReplicatedStorage.RoactRodux)

return function(parent)
    local store = require(ReplicatedStorage.App.store)
    local App = Roact.Component:extend("App")
    local TopbarHolder = require(script.Parent.TopbarHolder)

    function App.init(_)
    end

    function App.render(_)
        local buttons = {
            {
                name = "TeamSwitch",
                imageId = 4912231691
            },
            {
                name = "Contracts",
                imageId = 6132976621,
                count = 3,
                onClick = function(p3)
                    print("clicked contracts", p3)
                end
            },
            {
                name = "Garage",
                imageId = 4912231022
            },
            {
                name = "Season",
                imageId = 6132976621
            }
        }

        return Roact.createElement(RoactRodux.StoreProvider, {
            store = store
        }, {
            Roact.createElement(TopbarHolder, {
                buttons = buttons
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
