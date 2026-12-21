local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local OtherTradeServerUIData = require(ReplicatedStorage.Trade.Test.OtherTradeServerUIData)

return function(parent)
    local App = Roact.Component:extend("App")
    local OtherTradeServerItem = require(script.Parent.OtherTradeServerItem)

    function App.init(_)
    end

    function App.render(_)
        local props = OtherTradeServerUIData.otherTradeServerInfo[1]

        props.size = UDim2.fromScale(0.8, 0.1)
        props.verticalPaddingRatio = 128
        props.aspectRatio = 1.7777777777777777

        return Roact.createElement(OtherTradeServerItem, props, {
            Aspect = Roact.createElement("UIAspectRatioConstraint", {
                AspectRatio = 8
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
