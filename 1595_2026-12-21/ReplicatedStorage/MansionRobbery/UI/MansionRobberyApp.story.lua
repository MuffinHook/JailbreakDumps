local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local RoactRodux = require(ReplicatedStorage.RoactRodux)

return function(parent)
    local App = Roact.Component:extend("App")
    local MansionRobberyApp = require(script.Parent.MansionRobberyApp)
    local mansionRobberyStore = require(ReplicatedStorage.MansionRobbery.mansionRobberyStore)

    function App.init(self)
        mansionRobberyStore:dispatch({
            type = "setDialogueText",
            text = "hello, world!"
        })
        self.pctClosed, self.updatePctClosed = Roact.createBinding(0.4)
    end

    function App.render(self)
        return Roact.createElement(RoactRodux.StoreProvider, {
            store = mansionRobberyStore
        }, {
            Roact.createElement(MansionRobberyApp, {
                pctClosed = self.pctClosed
            })
        })
    end

    local handle = Roact.mount(Roact.createElement(App), parent)

    return function()
        Roact.unmount(handle)
    end
end
