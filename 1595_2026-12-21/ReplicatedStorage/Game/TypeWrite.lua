local RunService = game:GetService("RunService")

return function(p1, callback, p2)
    p2 = p2 or 25

    local startTime = tick()
    local v1 = utf8.len(p1)
    local duration = v1 / p2

    callback("")

    local connection

    connection = RunService.Heartbeat:Connect(function()
        local alpha = (tick() - startTime) / duration

        if alpha > 1 then
            alpha = 1
            connection:Disconnect()
        end

        callback(utf8.char(utf8.codepoint(p1, 1, alpha * v1)))
    end)

    return connection
end
