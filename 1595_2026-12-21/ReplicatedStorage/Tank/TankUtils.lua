local Players = game:GetService("Players")
local TankUtils = {}

function TankUtils.getGunner(parent)
    local t1 = {}

    for _, child in parent:GetChildren() do
        if child.Name == "Seat" or child.Name == "Passenger" then
            local ControlGunPriority = child:FindFirstChild("ControlGunPriority")

            if ControlGunPriority and ControlGunPriority:IsA("IntValue") then
                local Value = ControlGunPriority.Value
                local PlayerName = child:FindFirstChild("PlayerName")

                if PlayerName then
                    local child = Players:FindFirstChild(PlayerName.Value)

                    if child then
                        table.insert(t1, {
                            player = child,
                            priority = Value
                        })
                    end
                end
            end
        end
    end

    table.sort(t1, function(a, b)
        return a.priority > b.priority
    end)

    if #t1 > 0 then
        return t1[1].player
    end

    return TankUtils.getDriver(parent)
end

function TankUtils.getDriver(parent)
    for _, child in parent:GetChildren() do
        if child.Name == "Seat" then
            local PlayerName = child:FindFirstChild("PlayerName")

            if PlayerName then
                local child = Players:FindFirstChild(PlayerName.Value)

                if child then
                    return child
                end
            end
        end
    end

    return nil
end

return TankUtils
