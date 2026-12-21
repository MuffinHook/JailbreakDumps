local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.App.ItemUtils)
require(ReplicatedStorage.Ownership.OwnershipConsts)
require(ReplicatedStorage.PlayerData.PlayerDataConsts)

return {
    Name = "signItem",
    Description = "Signs an item!",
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
        },
        function(context)
            return {
                Name = "Signer",
                Description = "Name of the signer.",
                Type = context.Cmdr.Util.MakeEnumType("Signer", { "epic_tank", "asimo3089", "badcc" })
            }
        end
    }
}
