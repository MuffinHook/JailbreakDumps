local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Rodux).createReducer({}, {
    addMinimapCircle = function(state, action)
        assert(action.circle.name ~= nil, "minimap circle missing unique name")

        local t1 = {}

        for _, value in ipairs(state) do
            if value.name ~= action.circle.name then
                table.insert(t1, value)
            end
        end

        table.insert(t1, action.circle)

        return t1
    end,
    removeMinimapCircle = function(state, action)
        assert(action.name ~= nil, "minimap circle missing unique name")

        local t2 = {}

        for _, value in ipairs(state) do
            if value.name ~= action.name then
                table.insert(t2, value)
            end
        end

        return t2
    end
})
