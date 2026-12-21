return {
    Name = "giveAllItems",
    Description = "Give a set of players all items in the game",
    Group = "DefaultAdmin",
    Args = {
        {
            Type = "player",
            Name = "player",
            Description = "A player in the game"
        },
        {
            Type = "boolean",
            Name = "Are you sure?",
            Description = "Are you sure?"
        }
    }
}
