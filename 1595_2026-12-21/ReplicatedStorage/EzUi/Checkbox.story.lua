local EzUi = script:FindFirstAncestor("EzUi")
local Roact = require(EzUi.Parent.Roact)

return function(parent)
    local App = Roact.Component:extend("App")
    local Checkbox = require(script.Parent.Checkbox)

    function App.init(self)
        self:setState({
            checked = false
        })
    end

    function App.render(self)
        return Roact.createElement(Checkbox, {
            size = UDim2.new(0, 30, 0, 30),
            position = UDim2.new(0.25, 0, 0.5, 0),
            value = self.state.checked,
            onChecked = function(checked)
                self:setState({
                    checked = checked
                })
            end
        })
    end

    local handle = Roact.mount(Roact.createElement(App), parent)

    return function()
        Roact.unmount(handle)
    end
end
