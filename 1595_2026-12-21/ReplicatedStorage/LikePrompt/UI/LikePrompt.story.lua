local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement

return function(parent)
    local App = Roact.Component:extend("App")
    local LikePrompt = require(script.Parent.LikePrompt)

    function App.init(self)
        self:setState({
            visible = true
        })
    end

    function App.render(self)
        return createElement(LikePrompt, {
            visible = self.state.visible,
            countdownTil = workspace:GetServerTimeNow() + 20,
            onClickDone = function()
                print("clicked done..")
                self:setState({
                    visible = false
                })
            end,
            onExpired = function()
                print("expired..")
                self:setState({
                    visible = false
                })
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
