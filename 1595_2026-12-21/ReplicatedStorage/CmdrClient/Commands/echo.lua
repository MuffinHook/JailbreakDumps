return {
    Name = "echo",
    Description = "Echoes your text back to you.",
    Group = "DefaultUtil",
    Aliases = { "=" },
    Args = {
        {
            Type = "string",
            Name = "Text",
            Description = "The text."
        }
    },
    ClientRun = function(_, p2)
        return p2
    end
}
