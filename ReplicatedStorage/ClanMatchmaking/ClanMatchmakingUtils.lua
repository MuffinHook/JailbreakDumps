local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ClanMatchmakingConsts = require(ReplicatedStorage.ClanMatchmaking.ClanMatchmakingConsts)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local ClanMatchmakingUtils = {}

function ClanMatchmakingUtils.setIsClanReadiedUp(clanId, isClanReadiedUp)
    assert(typeof(clanId) == "string", "Invalid clanId passed")

    local clanIsReadiedUpModel = ReplicatedStorage:FindFirstChild(ClanMatchmakingConsts.CLAN_IS_READIED_UP_MODEL_NAME)
    local child = clanIsReadiedUpModel:FindFirstChild(clanId)

    if isClanReadiedUp then
        if not child then
            local BoolValue = Instance.new("BoolValue")

            BoolValue.Name = clanId
            BoolValue.Parent = clanIsReadiedUpModel
        end
    elseif child then
        child:Destroy()
    end
end

function ClanMatchmakingUtils.getIsClanReadiedUp(clanId)
    assert(typeof(clanId) == "string", "Invalid clanId passed")

    local child = ReplicatedStorage:FindFirstChild(ClanMatchmakingConsts.CLAN_IS_READIED_UP_MODEL_NAME):FindFirstChild(clanId)

    if not child then
        return false
    end

    return child ~= nil
end

function ClanMatchmakingUtils.observeIsClanReadiedUp(p1, p2)
    local clanIsReadiedUpModel = ReplicatedStorage:FindFirstChild(ClanMatchmakingConsts.CLAN_IS_READIED_UP_MODEL_NAME)

    return RxInstanceUtils.observeChildrenNamed(clanIsReadiedUpModel, p1, p2)
end

return ClanMatchmakingUtils
