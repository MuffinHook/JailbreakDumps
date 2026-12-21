return {
    Name = "time",
    Description = "Set time of world",
    Group = "Op",
    Args = {
        {
            Type = "integer",
            Name = "hour",
            Description = "The hour value (1-24)"
        },
        {
            Type = "boolean",
            Name = "lock time",
            Description = "Locks the current time.",
            Optional = true
        }
    }
}
