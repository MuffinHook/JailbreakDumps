return {
    Name = "resetDataHard",
    Description = "Clears data",
    Group = "DefaultAdmin",
    Args = {
        {
            Type = "player",
            Name = "player",
            Description = "A player in the game"
        },
        {
            Type = "string",
            Name = "Are you sure",
            Description = "Type: 'ERASE ALL DATA'"
        }
    }
}
