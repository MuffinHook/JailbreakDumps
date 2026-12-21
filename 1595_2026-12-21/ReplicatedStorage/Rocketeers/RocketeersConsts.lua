local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Std.TableUtils).requireValidIndexAndFreeze({
    PORTAL_TAG_NAME = "RocketeersPortal",
    PROD_PLACE_ID = 12779982281
})
