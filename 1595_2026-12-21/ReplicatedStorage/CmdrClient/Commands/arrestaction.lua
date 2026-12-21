return {
    Name = "arrestaction",
    Description = "Run a arrest action",
    Group = "DefaultAdmin",
    AutoExec = {
        "alias \"breakout|Breaks a player out of handcuffs.\" arrestaction Breakout $1{players|players|The players to break out.}"
    },
    Args = {
        function(context)
            return {
                Name = "Action",
                Description = "Chose an action",
                Type = context.Cmdr.Util.MakeEnumType("Action", {
                    "Arrest",
                    "Breakout",
                    "AddImmunity",
                    "RemoveImmunity"
                })
            }
        end,
        {
            Type = "players",
            Name = "Players",
            Description = "players to run action on"
        }
    }
}
