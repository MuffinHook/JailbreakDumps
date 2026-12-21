return {
    Name = "bounty",
    Description = "Add a bounty to a player!",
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
            Description = "The amount to award."
        }
    }
}
