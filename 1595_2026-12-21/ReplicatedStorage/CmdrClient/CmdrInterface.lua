local LocalPlayer = game:GetService("Players").LocalPlayer

return function(cmdr)
    local Util = cmdr.Util
    local Window = require(script:WaitForChild("Window"))

    Window.Cmdr = cmdr

    local autoComplete = require(script:WaitForChild("AutoComplete"))(cmdr)

    Window.AutoComplete = autoComplete

    function Window.ProcessEntry(entry)
        entry = Util.TrimString(entry)

        if #entry == 0 then
            return
        end

        Window:AddLine(Window:GetLabel() .. " " .. entry, Color3.fromRGB(255, 223, 93))
        Window:AddLine(cmdr.Dispatcher:EvaluateAndRun(entry, LocalPlayer, {
            IsHuman = true
        }))
    end

    function Window.OnTextChanged(text)
        local command = cmdr.Dispatcher:Evaluate(text, LocalPlayer, true)
        local v1 = Util.SplitString(text)
        local str = table.remove(v1, 1)
        local v2 = false

        if command then
            v1 = Util.MashExcessArguments(v1, #command.Object.Args)
            v2 = if #v1 ~= #command.Object.Args then false else true
        end

        local v3 = str and #v1 > 0

        if text:sub(#text, #text):match("%s") and not v2 then
            v3 = true
            v1[#v1 + 1] = ""
        end

        if command and v3 then
            local v4, v5

            v5, v4 = command:Validate()
            Window:SetIsValidInput(v5, ("Validation errors: %s"):format(v4 or ""))

            local t1 = {}
            local Argument = command:GetArgument(#v1)

            if Argument then
                local TextSegmentInProgress = Argument.TextSegmentInProgress
                local isPartial = false

                if Argument.RawSegmentsAreAutocomplete then
                    for i, rawSegment in ipairs(Argument.RawSegments) do
                        t1[i] = { rawSegment, rawSegment }
                    end
                else
                    local Autocomplete, Autocomplete2 = Argument:GetAutocomplete()

                    isPartial = (Autocomplete2 or {}).IsPartial or false

                    for key, value in pairs(Autocomplete) do
                        t1[key] = { TextSegmentInProgress, value }
                    end
                end

                local v6 = true

                if #TextSegmentInProgress > 0 then
                    v6, v4 = Argument:Validate()
                end

                if not v2 and v6 then
                    Window:HideInvalidState()
                end

                return autoComplete:Show(t1, {
                    at = v2 and #text - #TextSegmentInProgress + (if text:sub(#text, #text):match("%s") then -1 else 0),
                    prefix = #Argument.RawSegments == 1 and Argument.Prefix or "",
                    isLast = #command.Arguments == #command.ArgumentDefinitions and #TextSegmentInProgress > 0,
                    numArgs = #v1,
                    command = command,
                    arg = Argument,
                    name = Argument.Name .. (if Argument.Required then "" else "?"),
                    type = Argument.Type.DisplayName,
                    description = v6 == false and v4 or Argument.Object.Description,
                    invalid = not v6,
                    isPartial = isPartial
                })
            end
        elseif str and #v1 == 0 then
            Window:SetIsValidInput(true)

            local Command = cmdr.Registry:GetCommand(str)
            local t2

            if Command then
                t2 = {
                    Command.Name,
                    Command.Name,
                    options = {
                        name = Command.Name,
                        description = Command.Description
                    }
                }

                local Args = Command.Args and Command.Args[1]

                if type(Args) == "function" then
                    Args = Args(command)
                end

                if Args and not Args.Optional and Args.Default == nil then
                    Window:SetIsValidInput(false, "This command has required arguments.")
                    Window:HideInvalidState()
                end
            else
                Window:SetIsValidInput(
                    false,
                    ("%q is not a valid command name. Use the help command to see all available commands."):format(str)
                )
            end

            local t3 = { t2 }

            for _, commandName in pairs(cmdr.Registry:GetCommandNames()) do
                if str:lower() == commandName:lower():sub(1, #str) and (t2 == nil or t2[1] ~= str) then
                    local Command = cmdr.Registry:GetCommand(commandName)

                    t3[#t3 + 1] = {
                        str,
                        commandName,
                        options = {
                            name = Command.Name,
                            description = Command.Description
                        }
                    }
                end
            end

            return autoComplete:Show(t3)
        end

        Window:SetIsValidInput(false, "Use the help command to see all available commands.")
        autoComplete:Hide()
    end

    Window:UpdateLabel()
    Window:UpdateWindowHeight()

    return {
        Window = Window,
        AutoComplete = autoComplete
    }
end
