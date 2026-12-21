return {
    Name = "alias",
    Description = "Creates a new, single command out of a command and given arguments.",
    Group = "DefaultUtil",
    Aliases = {},
    Args = {
        {
            Type = "string",
            Name = "Alias name",
            Description = "The key or input type you'd like to bind the command to."
        },
        {
            Type = "string",
            Name = "Command string",
            Description = "The command text you want to run. Separate multiple commands with \"&&\". Accept arguments with $1, $2, $3, etc."
        }
    },
    ClientRun = function(context, p1, p2)
        context.Cmdr.Registry:RegisterCommandObject(context.Cmdr.Util.MakeAliasCommand(p1, p2), true)

        return ("Created alias %q"):format(p1)
    end
}
