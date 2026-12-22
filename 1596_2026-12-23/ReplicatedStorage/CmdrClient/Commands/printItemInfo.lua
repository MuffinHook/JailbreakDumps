local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.App.ItemUtils)
require(ReplicatedStorage.Ownership.OwnershipConsts)
require(ReplicatedStorage.PlayerData.PlayerDataConsts)

return {
    Name = "printItemInfo",
    Description = "Outputs an items data.",
    Group = "DefaultAdmin",
    Args = {
        {
            Type = "player",
            Name = "player",
            Description = "A single player in the game"
        },
        {
            Type = "string",
            Name = "Item Id",
            Description = "The ID for the item."
        }
    }
}
