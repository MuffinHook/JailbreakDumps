local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rodux = require(ReplicatedStorage.Rodux)

local function addLabel(list, p1)
    assert(p1.title, "minimap label missing unique title")
    table.insert(list, {
        title = p1.title,
        imageId = p1.imageId,
        position = p1.position,
        updatePosition = p1.updatePosition,
        adornee = p1.adornee,
        markerColor = p1.markerColor,
        updateMarkerColor = p1.updateMarkerColor,
        scale = p1.scale
    })
end

return Rodux.createReducer({}, {
    addMinimapLabel = function(state, action)
        assert(action.title, "minimap label missing unique title")

        local list = {}

        for _, value in ipairs(state) do
            if value.title ~= action.title then
                table.insert(list, value)
            end
        end

        addLabel(list, action)

        return list
    end,
    addMinimapLabels = function(state, action)
        assert(action.labels, "missing labels")

        local list = table.clone(state)

        for _, label in ipairs(action.labels) do
            addLabel(list, label)
        end

        return list
    end,
    removeMinimapLabel = function(state, action)
        assert(action.title, "minimap label missing unique title")

        local t1 = {}

        for _, value in ipairs(state) do
            if value.title ~= action.title then
                table.insert(t1, value)
            end
        end

        return t1
    end
})
