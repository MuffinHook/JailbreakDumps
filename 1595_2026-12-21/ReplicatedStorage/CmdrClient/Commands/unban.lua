return {
    Name = "unban",
    Description = "Unbans player from this server (or blank to view all banned)",
    Group = "Op",
    Args = {
        {
            Type = "strings",
            Name = "player name",
            Description = "The player names to unban.",
            Optional = true
        }
    }
}
