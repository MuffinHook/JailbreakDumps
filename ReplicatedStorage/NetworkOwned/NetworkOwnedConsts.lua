local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Std.TableUtils).requireValidIndexAndFreeze({
    NETWORK_OWNER_ID_OBJ_NAME = "NetworkOwnedNetworkOwnerId"
})
