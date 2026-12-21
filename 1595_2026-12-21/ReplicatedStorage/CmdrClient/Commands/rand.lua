local random = Random.new()

return {
    Name = "rand",
    Description = "Returns a random number between min and max",
    Group = "DefaultUtil",
    Aliases = {},
    Args = {
        {
            Type = "integer",
            Name = "First number",
            Description = "If second number is nil, random number is between 1 and this value. If second number is provided, number is between this number and the second number."
        },
        {
            Type = "integer",
            Name = "Second number",
            Description = "The upper bound.",
            Optional = true
        }
    },
    ClientRun = function(_, p2, max)
        return (tostring(if max then random:NextInteger(p2, max) else random:NextInteger(1, p2)))
    end
}
