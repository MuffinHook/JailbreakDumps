local WorldMarkerGroup = {}

WorldMarkerGroup.__index = WorldMarkerGroup
WorldMarkerGroup.__ClassName = "WorldMarkerGroup"

function WorldMarkerGroup.new()
    local self = {}

    setmetatable(self, WorldMarkerGroup)
    self._listWorldMarker = {}
    self._enabled = true

    return self
end

function WorldMarkerGroup.Add(self, worldMarker)
    worldMarker:SetEnabled(self._enabled)
    table.insert(self._listWorldMarker, worldMarker)
end

function WorldMarkerGroup.Remove(self, worldMarker)
    local index = table.find(self._listWorldMarker, worldMarker)

    assert(index, "Removing worldMarker that doesn't exist in _listWorldMarker")
    table.remove(self._listWorldMarker, index)
end

function WorldMarkerGroup.Update(self)
    if self._enabled then
        for i = #self._listWorldMarker, 1, -1 do
            local worldMarker = self._listWorldMarker[i]

            assert(worldMarker.Update, "destroyed/nil worldMarker is being Updated")
            worldMarker:Update()
        end
    end
end

function WorldMarkerGroup.SetEnabled(self, enabled)
    self._enabled = enabled

    for _, worldMarker in ipairs(self._listWorldMarker) do
        worldMarker:SetEnabled(enabled)
    end
end

function WorldMarkerGroup.GetAll(self)
    return self._listWorldMarker
end

return WorldMarkerGroup
