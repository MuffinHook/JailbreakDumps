return {
    Name = "airDrop",
    Description = "Send airDrops!",
    Group = "DefaultAdmin",
    Args = {
        {
            Type = "airDropDifficulty",
            Name = "difficulty",
            Description = "Difficulty of airdrops to send out.",
            Optional = false
        },
        {
            Type = "integer",
            Name = "amount",
            Description = "Number of airdrops to send out.",
            Optional = true
        }
    }
}
