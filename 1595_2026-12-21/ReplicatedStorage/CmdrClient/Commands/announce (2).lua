return {
    Name = "announce",
    Description = "Makes a server-wide announcement.",
    Group = "Op",
    Aliases = { "m" },
    Args = {
        {
            Type = "string",
            Name = "text",
            Description = "The announcement text."
        }
    }
}
