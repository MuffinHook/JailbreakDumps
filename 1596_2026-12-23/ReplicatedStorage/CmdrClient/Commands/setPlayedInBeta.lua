return {
    Name = "setPlayedInBeta",
    Description = "Set your PlayedInBeta status!",
    Group = "DefaultAdmin",
    Args = {
        {
            Type = "players",
            Name = "player",
            Description = "The players to set"
        },
        {
            Type = "boolean",
            Name = "Is Beta Player",
            Description = "Is a player in beta"
        }
    }
}
