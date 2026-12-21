local HttpService = game:GetService("HttpService")

return {
    Name = "json-array-encode",
    Description = "Encodes a comma-separated list into a JSON array",
    Group = "DefaultUtil",
    Aliases = {},
    Args = {
        {
            Type = "string",
            Name = "CSV",
            Description = "The comma-separated list"
        }
    },
    ClientRun = function(_, p2)
        return HttpService:JSONEncode(p2:split(","))
    end
}
