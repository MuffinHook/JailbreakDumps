local Component = require(script.Parent.Component)
local PureComponent = Component:extend("PureComponent")

PureComponent.extend = Component.extend

function PureComponent.shouldUpdate(self, props, state)
    if state ~= self.state then
        return true
    end

    if props == self.props then
        return false
    end

    for key, prop in pairs(props) do
        if self.props[key] ~= prop then
            return true
        end
    end

    for key, prop in pairs(self.props) do
        if props[key] ~= prop then
            return true
        end
    end

    return false
end

return PureComponent
