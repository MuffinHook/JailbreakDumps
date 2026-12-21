return {
    Name = "resolve",
    Description = "Resolves Argument Value Operators into lists. E.g., resolve players * gives you a list of all players.",
    Group = "DefaultUtil",
    Aliases = {},
    AutoExec = { "alias \"me|Displays your username\" resolve players ." },
    Args = {
        {
            Type = "type",
            Name = "Type",
            Description = "The type for which to resolve"
        },
        function(context)
            if context:GetArgument(1):Validate() == false then
                return
            end

            return {
                Name = "Argument Value Operator",
                Description = "The value operator to resolve. One of: * ** . ? ?N",
                Optional = true,
                Type = context:GetArgument(1):GetValue()
            }
        end
    },
    ClientRun = function(context)
        return table.concat(context:GetArgument(2).RawSegments, ",")
    end
}
