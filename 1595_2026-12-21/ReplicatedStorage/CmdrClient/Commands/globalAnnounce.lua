return {
    Name = "globalAnnouncement",
    Description = "Makes a game-wide announcement.",
    Group = "DefaultAdmin",
    Aliases = {},
    Args = {
        {
            Type = "string",
            Name = "text",
            Description = "The announcement text."
        },
        {
            Type = "string",
            Name = "Target",
            Description = "Player Username or 'ALL'"
        },
        {
            Type = "integer",
            Name = "duration",
            Description = "Seconds after completing before hiding. 5 is default",
            Optional = true
        }
    }
}
