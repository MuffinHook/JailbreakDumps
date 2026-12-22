return {
    Name = "goToWorld",
    Description = "Teleport a player or set of players to a world",
    Group = "DefaultAdmin",
    Aliases = { "world" },
    Args = {
        {
            Type = "world",
            Name = "World",
            Description = "The world to teleport to"
        },
        {
            Type = "players",
            Name = "Players",
            Description = "The players to teleport"
        },
        {
            Type = "boolean",
            Name = "Reserve",
            Description = "Reserve a server"
        }
    }
}
