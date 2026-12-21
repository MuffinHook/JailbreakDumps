local t1 = {
    startsWith = function(p1, p2)
        if p1:sub(1, #p2) == p2 then
            return p1:sub(#p2 + 1)
        end
    end
}

return {
    Name = "runif",
    Description = "Runs a given command string if a certain condition is met.",
    Group = "DefaultUtil",
    Aliases = {},
    Args = {
        {
            Type = "conditionFunction",
            Name = "Condition",
            Description = "The condition function"
        },
        {
            Type = "string",
            Name = "Argument",
            Description = "The argument to the condition function"
        },
        {
            Type = "string",
            Name = "Test against",
            Description = "The text to test against."
        },
        {
            Type = "string",
            Name = "Command",
            Description = "The command string to run if requirements are met. If omitted, return value from condition function is used.",
            Optional = true
        }
    },
    ClientRun = function(context, p3, p4, p5, p6)
        local v1 = t1[p3]

        if not v1 then
            return ("Condition %q is not valid."):format(p3)
        end

        local v2 = v1(p5, p4)

        if v2 then
            return context.Dispatcher:EvaluateAndRun(context.Cmdr.Util.RunEmbeddedCommands(context.Dispatcher, p6 or v2))
        end

        return ""
    end
}
