local EzUi = script:FindFirstAncestor("EzUi")
local Roact = require(EzUi.Parent.Roact)

return function(parent)
    local ref = Roact.createRef()
    local ref2 = Roact.createRef()
    local ref3 = Roact.createRef()
    local App = Roact.PureComponent:extend("App")

    function App.init(self)
        self:setState({
            currentPage = nil
        })
    end

    function App.render(self)
        return Roact.createElement(require(script.Parent), {
            visible = true,
            size = UDim2.new(0.95, 0, 0.95, 0),
            anchorPoint = Vector2.new(0.5, 0.5),
            position = UDim2.new(0.5, 0, 0.5, 0),
            pages = {
                {
                    title = "CONSOLE",
                    layoutOrder = 1,
                    backgroundTransparency = 0.5,
                    [Roact.Ref] = ref
                },
                {
                    title = "SETTINGS",
                    layoutOrder = 2,
                    [Roact.Ref] = ref2
                },
                {
                    title = "GAMEMODES",
                    tabColor = Color3.new(0, 0, 1),
                    layoutOrder = 3,
                    [Roact.Ref] = ref3
                }
            },
            color = Color3.fromRGB(252, 40, 47),
            currentPage = self.state.currentPage,
            updatePage = function(currentPage)
                self:setState({
                    currentPage = currentPage
                })
            end
        })
    end

    local handle = Roact.mount(Roact.createElement(App), parent)

    return function()
        Roact.unmount(handle)
    end
end
