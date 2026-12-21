local RunService = game:GetService("RunService")

return function(text: string, p1, p2: number?, p3: ((...any) -> ...any)?)
    p2 = p2 or 25
    p1.Text = text
    p1.MaxVisibleGraphemes = 0

    local startTime = os.clock()
    local v1 = utf8.len(text)
    local duration = v1 / p2
    local connection

    connection = RunService.Heartbeat:Connect(function()
        local alpha = (os.clock() - startTime) / duration

        if alpha > 1 then
            alpha = 1
            connection:Disconnect()
        end

        local maxVisibleGraphemes = alpha * v1

        p1.MaxVisibleGraphemes = maxVisibleGraphemes

        if p3 then
            p3(maxVisibleGraphemes)
        end
    end)

    return connection
end
