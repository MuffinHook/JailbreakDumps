return {
    Name = "nitro",
    Description = "Give nitro",
    Group = "DefaultAdmin",
    Args = {
        {
            Type = "players",
            Name = "player",
            Description = "The players to give to"
        },
        {
            Type = "integer",
            Name = "amount",
            Description = "The amount to give"
        }
    }
}
