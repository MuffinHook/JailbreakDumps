return {
    Name = "open",
    Description = "Open a robbery",
    Group = "DefaultAdmin",
    AutoExec = { "alias \"close|Close a robbery\" open $1{robberies|robberies|Robberies to close} false" },
    Args = {
        {
            Type = "robberies",
            Name = "robberies",
            Description = "Robberies to open"
        },
        {
            Type = "boolean",
            Name = "isOpen",
            Description = "Open(*)/Close",
            Optional = true
        }
    }
}
