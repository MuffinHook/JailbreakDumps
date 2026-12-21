return {
    Name = "cash",
    Description = "Add to players cash",
    Group = "DefaultAdmin",
    Args = {
        {
            Type = "players",
            Name = "player",
            Description = "The players to give cash to"
        },
        {
            Type = "integer",
            Name = "amount",
            Description = "The amount of cash to award."
        }
    }
}
