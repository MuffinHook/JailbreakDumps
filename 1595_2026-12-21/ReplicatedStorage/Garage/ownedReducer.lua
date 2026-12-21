local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Rodux).createReducer({}, {
    setCategoryItemOwned = function(state, action)
        assert(action.category ~= nil, "missing category")
        assert(action.name ~= nil, "missing name")

        local t1 = {}

        for key, value in pairs(state) do
            t1[key] = value
        end

        if not t1[action.category] then
            t1[action.category] = {}
        end

        t1[action.category][action.name] = true

        return t1
    end,
    setOwnedRaw = function(_, action)
        assert(action.owned ~= nil, "missing owned table")

        return action.owned
    end
})
