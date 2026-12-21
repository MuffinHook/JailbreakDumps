local BoxCar = require(script.Parent.BoxCar)

return {
    MakeCar = function(p1)
        return BoxCar.MakeCar(p1)
    end,
    MoveCar = function(p2, p3, p4, p5)
        return BoxCar.MoveCar(p2, p3, p4, p5)
    end,
    DestroyCar = function(p6)
        return BoxCar.DestroyCar(p6)
    end
}
