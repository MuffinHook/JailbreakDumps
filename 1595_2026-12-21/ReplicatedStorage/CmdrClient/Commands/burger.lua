return {
    Name = "burger",
    Description = "Gives a player the burger minigame.",
    Group = "DefaultAdmin",
    Args = {
        function(context)
            return {
                Name = "Minigame",
                Description = "Chose a minigame",
                Type = context.Cmdr.Util.MakeEnumType("Action", { "Burger", "BurgerOld" })
            }
        end,
        {
            Type = "player",
            Name = "Player",
            Description = "Player to give minigame ui to."
        },
        {
            Type = "number",
            Name = "Burger Level",
            Description = "Level to start the minigame on.",
            Optional = true
        },
        {
            Type = "string",
            Name = "Burger Title",
            Description = "Title for the minigame window.",
            Optional = true
        }
    }
}
