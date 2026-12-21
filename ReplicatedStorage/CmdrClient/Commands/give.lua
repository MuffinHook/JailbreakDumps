return {
    Name = "give",
    Description = "Give a set of players an item (if they own it)",
    Group = "Op",
    Args = {
        {
            Type = "players",
            Name = "player",
            Description = "A player in the game"
        },
        {
            Type = "tools",
            Name = "items",
            Description = "The item(s) to give player(s)"
        }
    }
}
