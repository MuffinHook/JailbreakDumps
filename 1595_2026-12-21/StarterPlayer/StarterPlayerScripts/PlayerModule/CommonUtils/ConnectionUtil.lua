local ConnectionUtil = {}

ConnectionUtil.__index = ConnectionUtil

function ConnectionUtil.new()
    local self = setmetatable({}, ConnectionUtil)

    self._connections = {}

    return self
end

function ConnectionUtil:connect(p2, p3, callback)
    if self._connections[p2] then
        self._connections[p2]()
    end

    local connection = p3:Connect(callback)

    self._connections[p2] = function()
        connection:Disconnect()
    end
end

function ConnectionUtil:connectManual(p5, connection)
    if self._connections[p5] then
        self._connections[p5]()
    end

    self._connections[p5] = connection
end

function ConnectionUtil:disconnect(p7)
    if self._connections[p7] then
        self._connections[p7]()
        self._connections[p7] = nil
    end
end

function ConnectionUtil:disconnectAll()
    for _, connection in pairs(self._connections) do
        connection()
    end

    self._connections = {}
end

return ConnectionUtil
