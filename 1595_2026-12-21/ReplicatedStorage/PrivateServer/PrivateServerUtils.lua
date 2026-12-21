local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PrivateServerConsts = require(ReplicatedStorage.PrivateServer.PrivateServerConsts)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local PrivateServerUtils = {}

function PrivateServerUtils.promiseGetPrivateServerType()
    return RxInstanceUtils.waitForAttribute(ReplicatedStorage, PrivateServerConsts.SERVER_TYPE_ATTR_NAME):timeout(10)
end

function PrivateServerUtils.promiseGetIsBattleServer()
    return PrivateServerUtils.promiseGetPrivateServerType():andThen(function(p1)
        return p1 == PrivateServerConsts.BATTLE_SERVER_SERVER_TYPE
    end)
end

function PrivateServerUtils.getPrivateServerType()
    local v1, v2 = PrivateServerUtils.promiseGetPrivateServerType():await()

    if not v1 then
        error(v2)
    end

    return v2
end

function PrivateServerUtils.getIsBattleServer()
    local v3, v4 = PrivateServerUtils.promiseGetIsBattleServer():await()

    if not v3 then
        error(v4)
    end

    return v4
end

return PrivateServerUtils
