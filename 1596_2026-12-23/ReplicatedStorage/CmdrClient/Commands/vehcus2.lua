game:GetService("Players")
game:GetService("ReplicatedStorage")

return {
    Name = "vehcus2",
    Description = "Vehicle Customize, but v2!",
    Group = "DefaultAdmin",
    AutoExec = {
        "alias \"scaleVehicle|Scales a vehicle with vehcus2.\" vehcus2 $1{players|players|The players car to scale.} A:ScaleTo $2{number|Number|Vehicle scale.}",
        "alias \"removeVehicle|Despawns a vehicle with vehcus2.\" vehcus2 $1{players|players|The players car to despawn.} A:RemoveVehicleASAP true",
        "alias \"vehcus|Vehicle Customize!\" vehcus2 . $1{string?|key|Packet key} $2{string?|value|Packet value}"
    },
    Args = {
        {
            Type = "players",
            Name = "player",
            Description = "Players to vehcus"
        },
        {
            Type = "string",
            Name = "key",
            Description = "Packet key",
            Optional = true
        },
        {
            Type = "string",
            Name = "value",
            Description = "Packet value",
            Optional = true
        }
    }
}
