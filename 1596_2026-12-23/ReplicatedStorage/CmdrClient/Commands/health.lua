return {
    Name = "health",
    Description = "Give health",
    Group = "DefaultAdmin",
    AutoExec = {
        "alias \"kill|Kills a player or set of players.\" health $1{players|victims|The players to kill.} 0",
        "alias \"god|Gives a player crazy health\" health $1{players|victims|The players to god.} 10000"
    },
    Args = {
        {
            Type = "players",
            Name = "player",
            Description = "The players to give to"
        },
        {
            Type = "integer",
            Name = "amount",
            Description = "The amount to give"
        }
    }
}
