return {
    Name = "vehicleBan",
    Description = "Ban or unban the usage of a particular vehicle make",
    Group = "Op",
    Args = {
        {
            Type = "vehicleMakes",
            Name = "makes",
            Description = "The vehicle makes to ban or unban"
        },
        {
            Type = "boolean",
            Name = "enabled",
            Description = "true (ban) / false (unban)"
        }
    }
}
