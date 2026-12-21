return {
    Name = "go",
    Description = "Teleport a player or set of players to a location",
    Group = "DefaultAdmin",
    Args = {
        {
            Type = "gameLocation",
            Name = "Destination",
            Description = "The location to teleport to"
        },
        {
            Type = "players",
            Name = "From",
            Description = "The players to teleport",
            Optional = true
        }
    }
}
