local EzUi = script:FindFirstAncestor("EzUi")
local Roact = require(EzUi.Parent.Roact)
local createElement = Roact.createElement

return function(parent)
    local PaddedContainer = require(script.Parent.PaddedContainer)
    local handle = Roact.mount(
        createElement("Frame", {
            BackgroundTransparency = 0.9,
            BackgroundColor3 = Color3.new(1, 0, 0),
            Size = UDim2.new(1, 0, 1, 0)
        }, {
            AspectRatio = createElement("UIAspectRatioConstraint", {
                AspectRatio = 2
            }),
            Container1 = createElement(PaddedContainer, {
                aspectRatio = 2,
                verticalPaddingRatio = 32
            }, {
                Frame1 = createElement("Frame", {
                    BorderSizePixel = 0,
                    Size = UDim2.new(0.75, 0, 1, 0)
                }, {
                    Container2 = createElement(PaddedContainer, {
                        paddingRight = 0.5,
                        size = UDim2.new(0.5, 0, 1, 0)
                    }, {
                        Container3 = createElement(PaddedContainer, {}, {})
                    }),
                    Container3 = createElement(PaddedContainer, {
                        paddingLeft = 0.5,
                        paddingRight = 0.5,
                        size = UDim2.new(0.5, 0, 1, 0),
                        position = UDim2.new(0.5, 0, 0, 0)
                    }, {
                        Container3 = createElement(PaddedContainer, {}, {})
                    })
                }),
                Frame2 = createElement("Frame", {
                    BorderSizePixel = 0,
                    BackgroundTransparency = 0.7,
                    ZIndex = 3,
                    BackgroundColor3 = Color3.new(0, 1, 0),
                    Size = UDim2.new(0.25, 0, 1, 0),
                    Position = UDim2.new(0.75, 0, 0, 0)
                }, {
                    Container2 = createElement(PaddedContainer, {
                        paddingLeft = 0.5
                    }, {})
                })
            })
        }),
        parent
    )

    return function()
        Roact.unmount(handle)
    end
end
