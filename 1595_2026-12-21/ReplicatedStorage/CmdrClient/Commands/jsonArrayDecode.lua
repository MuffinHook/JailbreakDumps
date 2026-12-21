return {
    Name = "json-array-decode",
    Description = "Decodes a JSON Array into a comma-separated list",
    Group = "DefaultUtil",
    Aliases = {},
    Args = {
        {
            Type = "json",
            Name = "JSON",
            Description = "The JSON array."
        }
    },
    ClientRun = function(_, t1)
        if type(t1) ~= "table" then
            t1 = { t1 }
        end

        return table.concat(t1, ",")
    end
}
