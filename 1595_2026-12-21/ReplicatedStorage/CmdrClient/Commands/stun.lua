return {
    Name = "stun",
    Description = "Stun a player",
    Group = "DefaultAdmin",
    Aliases = { "ragdoll" },
    Args = {
        {
            Type = "players",
            Name = "player",
            Description = "The players to stun"
        },
        {
            Type = "integer",
            Name = "amount",
            Description = "Stun duration 1 - 10 (0 for unstun)"
        }
    }
}
