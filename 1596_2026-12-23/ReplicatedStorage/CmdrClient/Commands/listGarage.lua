game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("RunService")
local ItemUtils = require(ReplicatedStorage.App.ItemUtils)
local OwnershipConsts = require(ReplicatedStorage.Ownership.OwnershipConsts)
local PlayerDataConsts = require(ReplicatedStorage.PlayerData.PlayerDataConsts)

return {
    Name = "listGarage",
    Description = "List all garage items with their name and category",
    Group = "DefaultAdmin",
    Args = {},
    ClientRun = function(context)
        local t1 = {}

        local function reply()
            context:Reply(table.concat(t1, "\n"))
            table.clear(t1)
        end

        local t2 = {}

        for key in PlayerDataConsts.ITEM_TYPE_SET do
            if key == PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE then
                for name in OwnershipConsts.VEHICLE_CUSTOMIZATION_CATEGORY_NAME_SET do
                    table.insert(t2, {
                        Name = name,
                        ItemType = key
                    })
                end
            else
                table.insert(t2, {
                    Name = key,
                    ItemType = key
                })
            end
        end

        for _, value in t2 do
            table.insert(t1, value.Name .. ":")

            for _, v1 in (ItemUtils.getItemTablesForItemType({
                ItemType = value.ItemType,
                CategoryName = value.Name
            })) do
                table.insert(
                    t1,
                    ItemUtils.getFullNameFromTable(v1) .. ": " .. ItemUtils.getTranslatedTitleFromItemTable(v1)
                )
            end

            table.insert(t1, "")
            context:Reply(table.concat(t1, "\n"))
            table.clear(t1)
        end

        return ""
    end
}
