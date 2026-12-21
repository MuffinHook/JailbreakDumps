return {
    Name = "inventory",
    Description = "Inventory",
    Group = "Moderator",
    Args = {
        {
            Type = "string",
            Name = "Username",
            Description = "Player Username"
        },
        {
            Type = "number",
            Name = "MaxCount",
            Description = "Max items",
            Optional = true
        },
        {
            Type = "number",
            Name = "MinCount",
            Description = "Min items",
            Optional = true
        }
    }
}
