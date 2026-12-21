local Util = require(script.Parent.Parent.Shared.Util)
local Players = game:GetService("Players")
local t1 = {}

local function getUserId(name)
    if t1[name] then
        return t1[name]
    end

    if Players:FindFirstChild(name) then
        t1[name] = Players[name].UserId

        return Players[name].UserId
    end

    local GetUserIdFromNameAsync = Players.GetUserIdFromNameAsync
    local ok, result = pcall(GetUserIdFromNameAsync, Players, name)

    if not ok then
        return nil
    end

    t1[name] = result

    return result
end

local t2 = {
    DisplayName = "Full Player Name",
    Prefixes = "# positiveInteger",
    Transform = function(p1)
        return p1, Util.MakeFuzzyFinder(Players:GetPlayers())(p1)
    end,
    ValidateOnce = function(name)
        local v1 = t1[name]
        local UserId

        if v1 then
            UserId = t1[name]
        elseif Players:FindFirstChild(name) then
            t1[name] = Players[name].UserId
            UserId = Players[name].UserId
        else
            local GetUserIdFromNameAsync = Players.GetUserIdFromNameAsync
            local ok, result = pcall(GetUserIdFromNameAsync, Players, name)

            if not ok then
                UserId = nil
            else
                t1[name] = result
                UserId = result
            end
        end

        return UserId ~= nil, "No player with that name could be found."
    end,
    Autocomplete = function(_, p3)
        return Util.GetNames(p3)
    end,
    Parse = function(name)
        if t1[name] then
            return t1[name]
        end

        if Players:FindFirstChild(name) then
            t1[name] = Players[name].UserId

            return Players[name].UserId
        end

        local GetUserIdFromNameAsync = Players.GetUserIdFromNameAsync
        local ok, result = pcall(GetUserIdFromNameAsync, Players, name)

        if not ok then
            return nil
        end

        t1[name] = result

        return result
    end,
    Default = function(p4)
        return p4.Name
    end,
    ArgumentOperatorAliases = {
        me = ".",
        all = "*",
        others = "**",
        random = "?"
    }
}

return function(registry)
    registry:RegisterType("playerId", t2)
    registry:RegisterType(
        "playerIds",
        Util.MakeListableType(t2, {
            Prefixes = "# positiveIntegers"
        })
    )
end
