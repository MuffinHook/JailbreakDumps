local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Rodux).createReducer({}, {
    setCategoryItemFavorited = function(state, action)
        assert(action.category ~= nil, "missing category")
        assert(action.name ~= nil, "missing name")
        assert(action.favorited ~= nil, "missing favorited")

        local t1 = {}

        for key, value in pairs(state) do
            t1[key] = value
        end

        if not t1[action.category] then
            t1[action.category] = {}
        end

        t1[action.category][action.name] = action.favorited

        return t1
    end,
    setFavoritedRaw = function(_, action)
        assert(action.favorited ~= nil, "missing favorited table")

        return action.favorited
    end
})
