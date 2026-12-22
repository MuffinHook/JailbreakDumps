return {
    Name = "setEquipTime",
    Description = "Set equip time on an item",
    Group = "Op",
    Args = {
        {
            Type = "tool",
            Name = "item",
            Description = "The item to set equip time for"
        },
        {
            Type = "number",
            Name = "time",
            Description = "The time to set"
        }
    }
}
