local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ItemUtils = require(ReplicatedStorage.App.ItemUtils)
local OwnershipConsts = require(ReplicatedStorage.Ownership.OwnershipConsts)
local PlayerDataConsts = require(ReplicatedStorage.PlayerData.PlayerDataConsts)
local EnumType

return {
    Name = "giveSpecificItem",
    Description = "Gives a player a specific item in the game.",
    Group = "DefaultAdmin",
    Args = {
        {
            Type = "player",
            Name = "player",
            Description = "A single player in the game"
        },
        function(context)
            if EnumType == nil then
                local t1 = {}

                for key in PlayerDataConsts.ITEM_TYPE_SET do
                    if key == PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE then
                        for name in OwnershipConsts.VEHICLE_CUSTOMIZATION_CATEGORY_NAME_SET do
                            table.insert(t1, {
                                Name = name,
                                ItemType = key
                            })
                        end
                    else
                        table.insert(t1, {
                            Name = key,
                            ItemType = key
                        })
                    end
                end

                EnumType = context.Cmdr.Util.MakeEnumType("ItemType", t1)
            end

            return {
                Name = "Item Type",
                Description = "Chose an item type",
                Type = EnumType
            }
        end,
        function(context)
            local Value = context:GetArgument(2):GetValue()
            local t2 = {}

            if Value then
                for _, itemTable in (ItemUtils.getItemTablesForItemType({
                    ItemType = Value.ItemType,
                    CategoryName = Value.Name
                })) do
                    table.insert(t2, {
                        Name = ItemUtils.getStrippedItemTable(itemTable).name,
                        itemTable = itemTable
                    })
                end
            end

            return {
                Name = "Item Name",
                Description = "Chose an item",
                Type = context.Cmdr.Util.MakeEnumType("itemName", t2)
            }
        end,
        {
            Type = "playerId",
            Name = "Original Owner",
            Description = "Gives item custom original owner. Defaults to receiving player.",
            Optional = true
        }
    }
}
