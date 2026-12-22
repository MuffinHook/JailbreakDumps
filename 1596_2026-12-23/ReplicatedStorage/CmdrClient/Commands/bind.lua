local UserInputService = game:GetService("UserInputService")
local TextChatService = game:GetService("TextChatService")

return {
    Name = "bind",
    Description = "Binds a command string to a key or mouse input.",
    Group = "DefaultUtil",
    Aliases = {},
    Args = {
        {
            Type = "userInput ! bindableResource @ player",
            Name = "Input",
            Description = "The key or input type you'd like to bind the command to."
        },
        {
            Type = "command",
            Name = "Command",
            Description = "The command you want to run on this input"
        },
        {
            Type = "string",
            Name = "Arguments",
            Description = "The arguments for the command",
            Default = ""
        }
    },
    ClientRun = function(context, p1, p2, p3)
        local CMDR_Binds = context:GetStore("CMDR_Binds")

        p2 ..= " " .. p3

        if CMDR_Binds[p1] then
            CMDR_Binds[p1]:Disconnect()
        end

        local Name = context:GetArgument(1).Type.Name

        if Name == "userInput" then
            CMDR_Binds[p1] = UserInputService.InputBegan:Connect(function(input, gameProcessed)
                if gameProcessed then
                    return
                end

                if input.UserInputType == p1 or input.KeyCode == p1 then
                    context:Reply(context.Dispatcher:EvaluateAndRun(context.Cmdr.Util.RunEmbeddedCommands(context.Dispatcher, p2)))
                end
            end)
        else
            if Name == "bindableResource" then
                return "Unimplemented..."
            end

            if Name == "player" then
                local function RunCommand(message)
                    local t1 = { message }
                    local v1 = context.Cmdr.Util.RunEmbeddedCommands(
                        context.Dispatcher,
                        context.Cmdr.Util.SubstituteArgs(p2, t1)
                    )

                    context:Reply(
                        ("%s $ %s : %s"):format(p1.Name, v1, context.Dispatcher:EvaluateAndRun(v1)),
                        Color3.fromRGB(244, 92, 66)
                    )
                end

                if TextChatService.ChatVersion == Enum.ChatVersion.LegacyChatService then
                    CMDR_Binds[p1] = p1.Chatted:Connect(RunCommand)
                else
                    CMDR_Binds[p1] = TextChatService.SendingMessage:Connect(function(p4)
                        RunCommand(p4.Text)
                    end)
                end
            end
        end

        return "Bound command to input."
    end
}
