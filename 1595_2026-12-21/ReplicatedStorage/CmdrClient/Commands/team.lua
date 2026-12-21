return {
    Name = "team",
    Description = "Switch a players team",
    Group = "DefaultAdmin",
    Args = {
        {
            Type = "players",
            Name = "player",
            Description = "A player in the game"
        },
        {
            Type = "team",
            Name = "team",
            Description = "The team to give players"
        }
    }
}
