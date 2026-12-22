return function(registry)
    registry:RegisterType(
        "mathOperator",
        registry.Cmdr.Util.MakeEnumType("Math Operator", {
            {
                Name = "+",
                Perform = function(p1, p2)
                    return p1 + p2
                end
            },
            {
                Name = "-",
                Perform = function(p3, p4)
                    return p3 - p4
                end
            },
            {
                Name = "*",
                Perform = function(p5, p6)
                    return p5 * p6
                end
            },
            {
                Name = "/",
                Perform = function(p7, p8)
                    return p7 / p8
                end
            },
            {
                Name = "**",
                Perform = function(p9, p10)
                    return p9 ^ p10
                end
            },
            {
                Name = "%",
                Perform = function(p11, p12)
                    return p11 % p12
                end
            }
        })
    )
end
