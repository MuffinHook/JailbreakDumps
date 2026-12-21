return {
    Name = "refreshContracts",
    Description = "Refresh players contracts",
    Group = "DefaultAdmin",
    Args = {
        {
            Type = "players",
            Name = "player",
            Description = "The players to refresh",
            Optional = true
        },
        {
            Type = "contract",
            Name = "forceContract",
            Description = "Force a specific contract in the refresh.",
            Optional = true
        }
    }
}
