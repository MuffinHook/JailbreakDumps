local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)

return function(parent)
    local App = Roact.Component:extend("App")
    local ReportCrew = require(script.Parent.ReportCrew)

    function App.init(_)
    end

    function App.render(_)
        return Roact.createElement(ReportCrew, {
            onSubmit = function(p3, p4)
                print(p3)
                print(p4)
            end,
            onClose = function()
                print("wants to close")
            end
        })
    end

    function App.willUnmount(_)
    end

    local handle = Roact.mount(Roact.createElement(App), parent)

    return function()
        Roact.unmount(handle)
    end
end
