local Teams = game:GetService("Teams")
local Util = require(script.Parent.Parent.Shared.Util)
local t1 = {
    Transform = function(p1)
        return Util.MakeFuzzyFinder(Teams:GetTeams())(p1)
    end,
    Validate = function(p2)
        return #p2 > 0, "No team with that name could be found."
    end,
    Autocomplete = function(p3)
        return Util.GetNames(p3)
    end,
    Parse = function(p4)
        return p4[1]
    end
}
local t2 = {
    Listable = true,
    Transform = t1.Transform,
    Validate = t1.Validate,
    Autocomplete = t1.Autocomplete,
    Parse = function(p5)
        return p5[1]:GetPlayers()
    end
}
local t3 = {
    Transform = t1.Transform,
    Validate = t1.Validate,
    Autocomplete = t1.Autocomplete,
    Parse = function(p6)
        return p6[1].TeamColor
    end
}

return function(registry)
    registry:RegisterType("team", t1)
    registry:RegisterType("teams", Util.MakeListableType(t1))
    registry:RegisterType("teamPlayers", t2)
    registry:RegisterType("teamColor", t3)
    registry:RegisterType("teamColors", Util.MakeListableType(t3))
end
