return {
    Name = "forward",
    Description = "Teleport forward",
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
