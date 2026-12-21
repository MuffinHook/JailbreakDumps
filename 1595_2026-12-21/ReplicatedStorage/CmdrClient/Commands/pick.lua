return {
    Name = "pick",
    Description = "Picks a value out of a comma-separated list.",
    Group = "DefaultUtil",
    Aliases = {},
    Args = {
        {
            Type = "positiveInteger",
            Name = "Index to pick",
            Description = "The index of the item you want to pick"
        },
        {
            Type = "string",
            Name = "CSV",
            Description = "The comma-separated list"
        }
    },
    ClientRun = function(_, p2, p3)
        return p3:split(",")[p2] or ""
    end
}
