return {
    Name = "run",
    Description = "Runs a given command string (replacing embedded commands).",
    Group = "DefaultUtil",
    Aliases = { ">" },
    AutoExec = { "alias \"discard|Run a command and discard the output.\" replace ${run $1} .* \\\"\\\"" },
    Args = {
        {
            Type = "string",
            Name = "Command",
            Description = "The command string to run"
        }
    },
    ClientRun = function(context, p1)
        return context.Cmdr.Util.RunCommandString(context.Dispatcher, p1)
    end
}
