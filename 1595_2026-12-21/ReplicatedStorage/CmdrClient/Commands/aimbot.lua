return {
    Name = "aimbot",
    Description = "Turns on aimbot for player(s)",
    Group = "DefaultAdmin",
    Args = {
        {
            Type = "players",
            Name = "players",
            Description = "The players to enable/disable"
        },
        {
            Type = "boolean",
            Name = "enabled",
            Description = "true / false"
        }
    }
}
