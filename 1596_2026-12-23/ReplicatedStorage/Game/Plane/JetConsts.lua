local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Std.TableUtils).requireValidIndexAndFreeze({
    MISSILE_COUNT_MAX = 10,
    RESTOCK_REGION_TAG_NAME = "JetRestockRegion",
    RESTOCK_CHECK_PERIOD = 0.5,
    SEEKING_LOCK_MIN_DURATION = 1.5,
    SEEKING_LOCK_UNTAGGED_GRACE_DURATION = 2,
    SEEKING_LOCK_TAG_NAME = "JetSeekingLock"
})
