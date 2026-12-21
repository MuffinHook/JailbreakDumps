local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Rodux).createReducer({}, {
    addWaypoint = function(state, action)
        assert(action.position ~= nil or action.part ~= nil, "missing position or part")
        assert(action.priority ~= nil, "missing priority")
        assert(action.name ~= nil, "missing name")

        local newState = table.clone(state)

        for i = #newState, 1, -1 do
            if newState[i].name == action.name then
                table.remove(newState, i)
                break
            end
        end

        state = nil

        local v1 = #newState + 1

        for i = 1, #newState do
            if newState[i].priority > action.priority then
                v1 = i
                break
            end
        end

        table.insert(newState, v1, {
            position = action.position,
            part = action.part,
            priority = action.priority,
            name = action.name,
            minDist = action.minDist or 48,
            message = action.message,
            noMarkerModel = action.noMarkerModel
        })

        return newState
    end,
    removeWaypointByName = function(state, action)
        assert(action.name ~= nil, "missing name")

        local newState = table.clone(state)

        for i = #newState, 1, -1 do
            if newState[i].name == action.name then
                table.remove(newState, i)

                return newState
            end
        end

        return newState
    end,
    removeWaypointCurrent = function(state)
        local newState = table.clone(state)

        if #newState > 0 then
            table.remove(newState, #newState)
        end

        return newState
    end
})
