local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Std.TableUtils).requireValidIndexAndFreeze({
    ROBBERY_VALUE_NAME = "MoneyTruck",
    ARRESTS_COUNT_VALUE_NAME = "ArrestsCount",
    STARTED_AT_VALUE_NAME = "StartedAt",
    MONEY_VALUE_NAME = "Money",
    DELIVERY_REGION_VALUE_NAME = "DeliveryRegion",
    RUNNING_VALUE_NAME = "IsRunning",
    VEHICLE_MODEL_VALUE_NAME = "VehicleModel",
    ROBBERY_MUSIC_VALUE_NAME = "RobberyMusic",
    HIDE_CASH_REMOTE_NAME = "HideCash",
    ROBBERY_MUSIC_ID = 9042159897,
    TIME_ONCE_DELIVERED = 20,
    ARRESTS_NEEDED = 20,
    ROBBERY_AMOUNT = 10000,
    CASH_LOSS_PER_SECOND = 50,
    TIME_BETWEEN_CLOSED = 900,
    PLAYER_ROB_COOLDOWN = 600,
    TRUCK_HEALTH = 0.8,
    PLAYERS_REQUIRED = 1,
    NEARBY_ZONE_DIST = 200,
    CASH_COLLECT_DIST = 100
})
