return {
    Name = "dailyExp",
    Description = "Add to players daily exp",
    Group = "DefaultAdmin",
    Args = {
        {
            Type = "players",
            Name = "player",
            Description = "The players to give exp to"
        },
        {
            Type = "integer",
            Name = "amount",
            Description = "The amount of exp to award."
        }
    }
}
