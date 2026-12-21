game:GetService("ReplicatedStorage")
local Default = require(script.Parent.Default)

return {
    MakeCar = function(p1)
        return Default.MakeCar(p1)
    end,
    MoveCar = function(p2, p3, p4, p5)
        if p3.Speed <= 5 and not p3.OpenedVault then
            p3.OpenedVault = true

            local VaultDoorMain = p2.Model.Model:FindFirstChild("VaultDoorMain")

            if not VaultDoorMain then
                error("Missing VaultDoorMain model")
            end

            VaultDoorMain:Destroy()
        end

        return Default.MoveCar(p2, p3, p4, p5)
    end,
    DestroyCar = function(p6)
        return Default.DestroyCar(p6)
    end
}
