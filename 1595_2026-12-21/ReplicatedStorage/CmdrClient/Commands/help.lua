local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CmdrPermission = require(ReplicatedStorage.CmdrExt.CmdrPermission)

return {
    Name = "help",
    Description = "Displays a list of all commands, or inspects one command.",
    Group = "Help",
    Args = {
        {
            Type = "command",
            Name = "Command",
            Description = "The command to view information on",
            Optional = true
        }
    },
    ClientRun = function(context, p1)
        if p1 then
            local Command = context.Cmdr.Registry:GetCommand(p1)

            context:Reply(("Command: %s"):format(Command.Name), Color3.fromRGB(230, 126, 34))

            if Command.Aliases and #Command.Aliases > 0 then
                context:Reply(
                    ("Aliases: %s"):format(table.concat(Command.Aliases, ", ")),
                    Color3.fromRGB(230, 230, 230)
                )
            end

            context:Reply(Command.Description, Color3.fromRGB(230, 230, 230))

            for i, arg in ipairs(Command.Args) do
                context:Reply(("#%d %s%s: %s - %s"):format(
                    i,
                    arg.Name,
                    if arg.Optional == true then "?" else "",
                    arg.Type,
                    arg.Description
                ))
            end
        else
            context:Reply("Argument Shorthands\n-------------------\t\t\t\n.   Me/Self\n*   All/Everyone \n**  Others \n?   Random\n?N  List of N random values")

            local Commands = context.Cmdr.Registry:GetCommands()

            table.sort(Commands, function(a, b)
                return a.Group < b.Group
            end)

            local Group

            for _, command in ipairs(Commands) do
                if CmdrPermission.groupAllowed(context.Executor, command.Group) then
                    if Group ~= command.Group then
                        context:Reply("\n")
                        context:Reply(("%s"):format(command.Group))
                        context:Reply("-------------------")
                        Group = command.Group
                    end

                    context:Reply(("%s - %s"):format(command.Name, command.Description))
                end
            end
        end

        return ""
    end
}
