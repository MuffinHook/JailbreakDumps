return {
    Name = "spawn",
    Description = "Spawn vehicle out of thin air",
    Group = "DefaultAdmin",
    Args = {
        {
            Type = "vehicleMake",
            Name = "make",
            Description = "The make of the vehicle to spawn."
        },
        {
            Type = "players",
            Name = "For",
            Description = "The players to spawn vehicle at, and seat (or yourself)",
            Optional = true
        },
        {
            Type = "boolean",
            Name = "Force Enter",
            Description = "Forces player into car, even if they don't own it.",
            Optional = true
        },
        {
            Type = "string",
            Name = "Engine Sound",
            Description = "Check pinned for list",
            Optional = true
        }
    }
}
