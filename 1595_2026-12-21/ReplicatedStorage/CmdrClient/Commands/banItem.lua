return {
    Name = "banItem",
    Description = "Ban/unban an item",
    Group = "Op",
    Args = {
        {
            Type = "tools",
            Name = "item",
            Description = "The item(s) to ban/unban"
        },
        {
            Type = "boolean",
            Name = "isBanned",
            Description = "True to ban the item, false to unban"
        }
    }
}
