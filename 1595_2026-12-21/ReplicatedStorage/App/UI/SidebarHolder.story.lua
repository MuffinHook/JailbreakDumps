local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)

return function(parent)
    local App = Roact.Component:extend("App")
    local SidebarHolder = require(script.Parent.SidebarHolder)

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

        return Roact.createElement(SidebarHolder, {
            buttons = buttons,
            size = UDim2.new(0.2, 0, 1, 0),
            anchorPoint = Vector2.new(0, 1),
            position = UDim2.new(0, 0, 0.5, 0)
        })
    end

    function App.willUnmount(_)
    end

    local handle = Roact.mount(Roact.createElement(App), parent)

    return function()
        Roact.unmount(handle)
    end
end
