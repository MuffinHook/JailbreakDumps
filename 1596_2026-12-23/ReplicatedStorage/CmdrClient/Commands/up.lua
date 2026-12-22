return {
    Name = "up",
    Description = "Teleport up",
    Group = "DefaultAdmin",
    Args = {
        {
            Type = "integer",
            Name = "studs",
            Description = "How many studs to move"
        },
        {
            Type = "players",
            Name = "player",
            Description = "Players to move",
            Optional = true
        }
    }
}
