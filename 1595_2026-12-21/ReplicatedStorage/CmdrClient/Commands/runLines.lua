return {
    Name = "run-lines",
    Description = "Splits input by newlines and runs each line as its own command. This is used by the init-run command.",
    Group = "DefaultUtil",
    Aliases = {},
    Args = {
        {
            Type = "string",
            Name = "Script",
            Description = "The script to parse.",
            Default = ""
        }
    },
    ClientRun = function(context, str)
        if #str == 0 then
            return ""
        end

        local v1 = context.Dispatcher:Run("var", "INIT_PRINT_OUTPUT") ~= ""
        local v2 = str:gsub("\n+", "\n"):split("\n")

        for _, value in ipairs(v2) do
            if value:sub(1, 1) ~= "#" then
                local v3 = context.Dispatcher:EvaluateAndRun(value)

                if v1 then
                    context:Reply(v3)
                end
            end
        end

        return ""
    end
}
