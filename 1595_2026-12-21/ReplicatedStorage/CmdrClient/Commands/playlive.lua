return {
    Name = "playlive",
    Description = "Play a live event",
    Group = "DefaultAdmin",
    Args = {
        function(context)
            return {
                Name = "Event",
                Description = "Name of the live event",
                Type = context.Cmdr.Util.MakeEnumType("Event", { "2020", "2022", "2024", "2026" })
            }
        end
    }
}
