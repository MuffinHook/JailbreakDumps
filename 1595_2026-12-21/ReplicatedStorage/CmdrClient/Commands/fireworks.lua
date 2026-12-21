return {
    Name = "fireworks",
    Description = "Spawn fireworks on players screen",
    Group = "Op",
    Args = {
        {
            Type = "players",
            Name = "player",
            Description = "Players to firework"
        },
        {
            Type = "integer",
            Name = "amount",
            Description = "How many fireworks"
        }
    }
}
