local ReplicatedStorage = game:GetService("ReplicatedStorage")
local store = require(ReplicatedStorage.App.store)
local SaleShared = require(script.Parent.SaleShared)
local SaleService = {}

function SaleService.init()
    SaleShared.onSaleRefresh:Connect(function()
        local state = store:getState()

        store:dispatch({
            type = "setPage",
            pageName = state.garagePage,
            categoryName = state.garageCategory,
            sortId = state.garageSort
        })
    end)
end

return SaleService
