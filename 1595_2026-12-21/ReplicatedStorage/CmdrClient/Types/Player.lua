local Util = require(script.Parent.Parent.Shared.Util)
local Players = game:GetService("Players")
local t1 = {
    Transform = function(p1)
        return Util.MakeFuzzyFinder(Players:GetPlayers())(p1)
    end,
    Validate = function(p2)
        return #p2 > 0, "No player with that name could be found."
    end,
    Autocomplete = function(p3)
        return Util.GetNames(p3)
    end,
    Parse = function(p4)
        return p4[1]
    end,
    Default = function(p5)
        return p5.Name
    end,
    ArgumentOperatorAliases = {
        me = ".",
        all = "*",
        others = "**",
        random = "?"
    }
}

return function(registry)
    registry:RegisterType("player", t1)
    registry:RegisterType(
        "players",
        Util.MakeListableType(t1, {
            Prefixes = "% teamPlayers"
        })
    )
end
