return {
    Name = "level",
    Description = "Set a players level",
    Group = "DefaultAdmin",
    Args = {
        {
            Type = "players",
            Name = "player",
            Description = "The players to set level of"
        },
        {
            Type = "integer",
            Name = "level",
            Description = "The level value"
        }
    }
}
