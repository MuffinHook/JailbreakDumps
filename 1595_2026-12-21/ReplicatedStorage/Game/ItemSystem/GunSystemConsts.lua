local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Std.TableUtils).requireValidIndexAndFreeze({
    SHOOT_REMOTE_NAME = "Shoot",
    RELOAD_REMOTE_NAME = "Reload",
    DAMAGE_REMOTE_NAME = "Damage",
    WALLBANG_DAMAGE_MULTIPLIER = 0.5,
    HEADSHOT_DAMAGE_MULTIPLIER = 2,
    CUSTOM_SERVER_EQUIP_TIME_OBJ_NAME = "CustomServerEquipTime",
    NEXT_SHOT_POSSIBLE_ATTR_NAME = "NextShotPossibleTime",
    LAST_SHOT_ATTR_NAME = "LastShotTime",
    LAST_SHOT_SERVER_TIME_ATTR_NAME = "LastShotServerTime",
    LAST_SHOT_SERVER_GUN_NAME_ATTR_NAME = "LastShotServerGunName",
    GUN_EQUIP_TIME = 0.2,
    GUN_EQUIP_TIME_COOLDOWN_SINCE_LAST_SHOT = 3,
    HEADSHOT_DAMAGE_DISPLAY_COLOR = Color3.fromRGB(255, 223, 0),
    WALLBANG_DAMAGE_DISPLAY_COLOR = Color3.fromRGB(139, 0, 0),
    DEFAULT_DAMAGE_DISPLAY_COLOR = Color3.fromRGB(255, 255, 255),
    VEHICLE_DAMAGE_DISPLAY_COLOR = Color3.fromRGB(195, 195, 195),
    VEHICLE_TIRE_POP_DAMAGE_DISPLAY_COLOR = Color3.fromRGB(255, 150, 94)
})
