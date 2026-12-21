local Roact = require(script.Parent.Parent.Roact)
local StoreContext = require(script.Parent.StoreContext)
local StoreProvider = Roact.Component:extend("StoreProvider")

function StoreProvider.validateProps(self)
    if self.store == nil then
        return false, "Error initializing StoreProvider. Expected a `store` prop to be a Rodux store."
    end

    return true
end

function StoreProvider.init(self, p3)
    self.store = p3.store
end

function StoreProvider.render(self)
    return Roact.createElement(StoreContext.Provider, {
        value = self.store
    }, Roact.oneChild(self.props[Roact.Children]))
end

return StoreProvider
