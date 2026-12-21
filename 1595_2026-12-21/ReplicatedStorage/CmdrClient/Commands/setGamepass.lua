return {
    Name = "setGamepass",
    Description = "Set your gamepass ownership!",
    Group = "DefaultAdmin",
    Args = {
        {
            Type = "gamepass",
            Name = "gamepass",
            Description = "Gamepass to give"
        },
        {
            Type = "boolean",
            Name = "shouldGive",
            Description = "True if give, false if remove"
        }
    }
}
