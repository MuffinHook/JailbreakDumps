local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Rodux).createReducer({}, {
    addMinimapPoint = function(state, action)
        assert(action.point.name ~= nil, "minimap point missing unique name")

        local t1 = {}

        for _, value in ipairs(state) do
            if value.name ~= action.point.name then
                table.insert(t1, value)
            end
        end

        table.insert(t1, action.point)

        return t1
    end,
    removeMinimapPoint = function(state, action)
        assert(action.name ~= nil, "minimap point missing unique name")

        local t2 = {}

        for _, value in ipairs(state) do
            if value.name ~= action.name then
                table.insert(t2, value)
            end
        end

        return t2
    end
})
