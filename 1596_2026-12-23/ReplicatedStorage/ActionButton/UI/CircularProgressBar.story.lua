local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CircularProgressBar = require(script.Parent.CircularProgressBar)
local Roact = require(ReplicatedStorage.Roact)

return function(parent)
    local App = Roact.Component:extend("App")

    function App.init(self)
        self.progress, self.updateProgress = Roact.createBinding(0.3)
        self.updateProgress(0.1)
    end

    function App.render(self)
        return Roact.createElement(CircularProgressBar, {
            progressBinding = self.progress
        })
    end

    function App.willUnmount(_)
    end

    local handle = Roact.mount(Roact.createElement(App), parent)

    return function()
        Roact.unmount(handle)
    end
end
