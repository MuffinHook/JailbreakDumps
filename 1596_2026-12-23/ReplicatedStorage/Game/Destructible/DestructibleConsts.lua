local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Std.TableUtils).requireValidIndexAndFreeze({
    WORLD_TAG_NAME = "Destructible",
    PREFAB_FOLDER_NAME = "DestructiblePrefab",
    SPAWN_FOLDER_NAME = "DestructibleSpawn",
    SPAWN_TAG_NAME = "DestructibleSpawn",
    BROADCAST_COLLIDE_REMOTE_NAME = "DestructibleCollisionBroadcast",
    INSTANCE_VALUE_NAME = "DestructibleInstance",
    DESTRUCTIBLE_COLLISION_GROUP_NAME = "DestructibleCollisionGroup",
    DURATION = 8,
    HIT_SPEED_SCALE = 1.2,
    HIT_MIN_SPEED = 60,
    HIT_MAX_SPEED = 150,
    HIT_LIFT_SCALE = 0.3,
    HIT_SECONDARY_SCALE_MIN = 0.55,
    HIT_SECONDARY_SCALE_MAX = 0.8,
    HIT_MAX_SPIN = 8,
    MAX_DIST_TO_LOAD = 1280,
    MAX_DIST_TO_LOAD_ATTR_NAME = "MaxDistToLoad"
})
