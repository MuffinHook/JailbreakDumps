local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GarageConsts = require(ReplicatedStorage.Garage.GarageConsts)
local OwnershipConsts = require(ReplicatedStorage.Ownership.OwnershipConsts)
local store = require(ReplicatedStorage.App.store)

ReplicatedStorage:WaitForChild(GarageConsts.UPDATE_OWNED_REMOTE_NAME).OnClientEvent:Connect(function(p1)
    local owned = {}

    for key, value in pairs(p1) do
        if key ~= "CustomizationSlots" then
            owned[key] = value
        end
    end

    for key in pairs(OwnershipConsts.COLOR_CATEGORY_TYPES) do
        owned[key] = owned.Color
    end

    owned.Color = nil

    for key in pairs(OwnershipConsts.TEXTURE_CATEGORY_TYPES) do
        owned[key] = owned.Texture
    end

    store:dispatch({
        type = "setOwnedRaw",
        owned = owned
    })
    store:dispatch({
        type = "setSavesRaw",
        saves = p1.CustomizationSlots
    })
end)
ReplicatedStorage:WaitForChild(GarageConsts.UPDATE_EQUIPPED_REMOTE_NAME).OnClientEvent:Connect(function(equipped)
    store:dispatch({
        type = "setEquippedRaw",
        equipped = equipped
    })
end)
ReplicatedStorage:WaitForChild(GarageConsts.UPDATE_FAVORITED_REMOTE_NAME).OnClientEvent:Connect(function(favorited)
    store:dispatch({
        type = "setFavoritedRaw",
        favorited = favorited
    })
end)
ReplicatedStorage:WaitForChild(GarageConsts.SET_IN_PHYSICAL_REMOTE_NAME).OnClientEvent:Connect(function(inPhysical)
    store:dispatch({
        type = "setInPhysical",
        inPhysical = inPhysical
    })
end)

local PopularSort = require(ReplicatedStorage.Garage.PopularSort)

ReplicatedStorage:WaitForChild(GarageConsts.FILL_POPULAR_SORT_REMOTE_NAME).OnClientEvent:Connect(function(p2)
    PopularSort.setRaw(p2)
end)
