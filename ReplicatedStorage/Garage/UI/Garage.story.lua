local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local Maid = require(ReplicatedStorage.Std.Maid)
local RoactRodux = require(ReplicatedStorage.RoactRodux)

return function(parent)
    local App = Roact.Component:extend("App")
    local store = require(ReplicatedStorage.App.store)

    store:dispatch({
        type = "setLocalVehiclePacket",
        packet = {
            Make = "Chiron",
            Type = "Chassis",
            Model = ReplicatedStorage.Resource.Vehicles.Chiron:Clone()
        }
    })
    store:dispatch({
        type = "setSort",
        id = 3
    })
    store:dispatch({
        type = "setPage",
        pageName = "Customize",
        categoryName = "Texture",
        sortId = store:getState().garageSort
    })
    store:dispatch({
        type = "setInVehicle",
        inVehicle = true
    })
    store:dispatch({
        type = "setInPhysical",
        inPhysical = true
    })

    for i = 1, 11 do
        store:dispatch({
            type = "addReceiptItem",
            name = "name" .. tostring(i),
            title = "title" .. tostring(i),
            category = "category" .. tostring(i),
            categoryTitle = "categoryTitle" .. tostring(i)
        })
    end

    function App.init(self)
        self.maid = Maid.new()
    end

    local startTime = os.clock()

    function App.render(_)
        return Roact.createElement(RoactRodux.StoreProvider, {
            store = store
        }, {
            Roact.createElement(require(script.Parent.Garage), {
                disabled = false,
                colsPerRow = 7,
                rowsPerPage = 2.5,
                attemptBuyItem = function(category, name)
                    store:dispatch({
                        type = "setCategoryItemOwned",
                        category = category,
                        name = name
                    })
                end,
                getRemainingDebounce = function()
                    return 10 - (os.clock() - startTime)
                end
            })
        })
    end

    function App.willUnmount(self)
        self.maid:Destroy()
    end

    local handle = Roact.mount(Roact.createElement(App), parent)

    return function()
        Roact.unmount(handle)
    end
end
