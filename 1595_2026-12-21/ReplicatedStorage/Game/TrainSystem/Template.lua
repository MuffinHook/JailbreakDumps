game:GetService("ReplicatedStorage")
local Default = require(script.Parent.Default)

return {
    MakeCar = function(p1)
        return Default.MakeCar(p1)
    end,
    MoveCar = function(p2, p3, p4, p5)
        return Default.MoveCar(p2, p3, p4, p5)
    end,
    DestroyCar = function(p6)
        return Default.DestroyCar(p6)
    end
}
