return {
    Name = "anticheat",
    Description = "Turn anticheat on/off",
    Group = "DefaultAdmin",
    Args = {
        {
            Type = "boolean",
            Name = "enabled",
            Description = "On/off"
        },
        {
            Type = "players",
            Name = "player",
            Description = "The players to toggle",
            Optional = true
        }
    }
}
