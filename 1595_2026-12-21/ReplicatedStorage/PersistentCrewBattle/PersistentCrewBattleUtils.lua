local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PersistentCrewBattleConsts = require(ReplicatedStorage.PersistentCrewBattle.PersistentCrewBattleConsts)
local PersistentCrewBattleUtils = {}

function PersistentCrewBattleUtils.getBattleServerInitTime()
    return ReplicatedStorage:GetAttribute(PersistentCrewBattleConsts.BATTLE_SERVER_INIT_TIME_ATTR_NAME)
end

function PersistentCrewBattleUtils.setBattleServerInitTime(battleServerInitTime)
    return ReplicatedStorage:SetAttribute(
        PersistentCrewBattleConsts.BATTLE_SERVER_INIT_TIME_ATTR_NAME,
        battleServerInitTime
    )
end

function PersistentCrewBattleUtils.getRoundStartsAt()
    return ReplicatedStorage:GetAttribute(PersistentCrewBattleConsts.ROUND_STARTS_AT_ATTR_NAME)
end

function PersistentCrewBattleUtils.setRoundStartsAt(roundStartsAt)
    ReplicatedStorage:SetAttribute(PersistentCrewBattleConsts.ROUND_STARTS_AT_ATTR_NAME, roundStartsAt)
end

function PersistentCrewBattleUtils.getRoundStartsAtAttributeChangedSignal()
    return ReplicatedStorage:GetAttributeChangedSignal(PersistentCrewBattleConsts.ROUND_STARTS_AT_ATTR_NAME)
end

function PersistentCrewBattleUtils.getCrewStartTime(persistentCrewBattle)
    return persistentCrewBattle:GetAttribute(PersistentCrewBattleConsts.ROUND_START_ATTR_NAME)
end

function PersistentCrewBattleUtils.setCrewStartTime(persistentCrewBattle, crewStartTime)
    persistentCrewBattle:SetAttribute(PersistentCrewBattleConsts.ROUND_START_ATTR_NAME, crewStartTime)
end

function PersistentCrewBattleUtils.getCrewPenaltyDuration(persistentCrewBattle)
    return persistentCrewBattle:GetAttribute(PersistentCrewBattleConsts.ROUND_PENALTY_DURATION_ATTR_NAME)
end

function PersistentCrewBattleUtils.setCrewPenaltyDuration(persistentCrewBattle, crewPenaltyDuration)
    persistentCrewBattle:SetAttribute(PersistentCrewBattleConsts.ROUND_PENALTY_DURATION_ATTR_NAME, crewPenaltyDuration)
end

function PersistentCrewBattleUtils.getCrewDurationElapsed(instance)
    local crewStartTime = PersistentCrewBattleUtils.getCrewStartTime(instance)

    return workspace:GetServerTimeNow() - crewStartTime
end

function PersistentCrewBattleUtils.getCrewEffectiveDurationElapsed(instance)
    local crewPenaltyDuration = PersistentCrewBattleUtils.getCrewPenaltyDuration(instance)

    return PersistentCrewBattleUtils.getCrewDurationElapsed(instance) + crewPenaltyDuration
end

function PersistentCrewBattleUtils.getCrewTimeTook(persistentCrewBattle)
    return persistentCrewBattle:GetAttribute(PersistentCrewBattleConsts.ROUND_TIME_TOOK_ATTR_NAME)
end

function PersistentCrewBattleUtils.setCrewRoundTimeTook(persistentCrewBattle, crewRoundTimeTook)
    persistentCrewBattle:SetAttribute(PersistentCrewBattleConsts.ROUND_TIME_TOOK_ATTR_NAME, crewRoundTimeTook)
end

function PersistentCrewBattleUtils.getCrewRoundRobberiesDone(persistentCrewBattle)
    return persistentCrewBattle:GetAttribute(PersistentCrewBattleConsts.ROUND_ROBBERIES_DONE_ATTR_NAME)
end

function PersistentCrewBattleUtils.setCrewRoundRobberiesDone(persistentCrewBattle, crewRoundRobberiesDone)
    persistentCrewBattle:SetAttribute(PersistentCrewBattleConsts.ROUND_ROBBERIES_DONE_ATTR_NAME, crewRoundRobberiesDone)
end

function PersistentCrewBattleUtils.getAttackingCrewStartTime()
    return PersistentCrewBattleUtils.getCrewStartTime(PersistentCrewBattleUtils.getAttackingCrewObj())
end

function PersistentCrewBattleUtils.setAttackingCrewStartTime(attackingCrewStartTime)
    PersistentCrewBattleUtils.setCrewStartTime(PersistentCrewBattleUtils.getAttackingCrewObj(), attackingCrewStartTime)
end

function PersistentCrewBattleUtils.getAttackingCrewPenaltyDuration()
    return PersistentCrewBattleUtils.getCrewPenaltyDuration(PersistentCrewBattleUtils.getAttackingCrewObj())
end

function PersistentCrewBattleUtils.setAttackingCrewPenaltyDuration(attackingCrewPenaltyDuration)
    PersistentCrewBattleUtils.setCrewPenaltyDuration(
        PersistentCrewBattleUtils.getAttackingCrewObj(),
        attackingCrewPenaltyDuration
    )
end

function PersistentCrewBattleUtils.getAttackingCrewEffectiveDurationElapsed()
    return PersistentCrewBattleUtils.getCrewEffectiveDurationElapsed(PersistentCrewBattleUtils.getAttackingCrewObj())
end

function PersistentCrewBattleUtils.getAllCrewBattleDataObj()
    return ReplicatedStorage:FindFirstChild(PersistentCrewBattleConsts.ALL_CREW_BATTLE_DATA_OBJ_NAME)
end

function PersistentCrewBattleUtils.getAttackingClanId()
    return PersistentCrewBattleUtils.getAllCrewBattleDataObj():GetAttribute(PersistentCrewBattleConsts.ATTACKING_CLAN_ID)
end

function PersistentCrewBattleUtils.getAttackingClanIdChangedSignal()
    return PersistentCrewBattleUtils.getAllCrewBattleDataObj():GetAttributeChangedSignal(PersistentCrewBattleConsts.ATTACKING_CLAN_ID)
end

function PersistentCrewBattleUtils.setAttackingClanId(attackingClanId)
    PersistentCrewBattleUtils.getAllCrewBattleDataObj():SetAttribute(
        PersistentCrewBattleConsts.ATTACKING_CLAN_ID,
        attackingClanId
    )
end

function PersistentCrewBattleUtils.getCrewObjFromClanId(clanId: string)
    assert(clanId ~= nil, "clanId cannot be nil")

    return PersistentCrewBattleUtils.getAllCrewBattleDataObj():FindFirstChild(clanId)
end

function PersistentCrewBattleUtils.getAttackingCrewObj()
    return PersistentCrewBattleUtils.getCrewObjFromClanId(PersistentCrewBattleUtils.getAttackingClanId())
end

function PersistentCrewBattleUtils.getClanBattleInfoFromClanData(p1, p2: boolean?)
    if not p1 then
        return nil
    end

    local clanBattleInfo

    if p2 then
        return p1.AllTimeClanBattleInfo
    end

    if p1.SeasonClanBattleInfo then
        clanBattleInfo = p1.SeasonClanBattleInfo[tostring(PersistentCrewBattleConsts.CURR_CREW_BATTLE_SEASON)]
    end

    return clanBattleInfo
end

function PersistentCrewBattleUtils.validateClanRatingData(clanRatingData)
    local ok, result = pcall(function()
        if clanRatingData and clanRatingData then
            assert(typeof(clanRatingData.Rating) == "number" and clanRatingData.Rating > 0, "Invalid Rating")
            assert(
                typeof(clanRatingData.RatingDeviation) == "number" and clanRatingData.RatingDeviation > 0,
                "Invalid RatingDeviation"
            )
            assert(typeof(clanRatingData.Sigma) == "number" and clanRatingData.Sigma > 0, "Invalid Sigma")
            assert(
                typeof(clanRatingData.LastBattle) == "number" and clanRatingData.LastBattle > 0,
                "Invalid LastBattle"
            )
        end
    end)

    if not ok then
        warn(result)
    end

    return ok
end

function PersistentCrewBattleUtils.getDefaultRatingData()
    local clanRatingData = {
        Rating = PersistentCrewBattleConsts.DEFAULT_RATING,
        RatingDeviation = PersistentCrewBattleConsts.DEFAULT_RATING_DEVIATION,
        Sigma = PersistentCrewBattleConsts.DEFAULT_SIGMA_GRINDSET,
        LastBattle = workspace:GetServerTimeNow()
    }

    PersistentCrewBattleUtils.validateClanRatingData(clanRatingData)

    return clanRatingData
end

function PersistentCrewBattleUtils.getDisplayRatingFromClanBattleInfo(clanBattleInfo)
    local str = tostring((math.floor((clanBattleInfo and clanBattleInfo.RatingData or PersistentCrewBattleUtils.getDefaultRatingData()).Rating)))

    if not clanBattleInfo
        or not clanBattleInfo.BattlesPlayed
        or clanBattleInfo.BattlesPlayed < PersistentCrewBattleConsts.NUM_PROVISIONAL_RATING_BATTLES then
        str ..= "?"
    end

    return str
end

function PersistentCrewBattleUtils.calculateWLRatio(p3: number?, p4: number?)
    if not p3 or not p4 then
        return nil
    end

    if p4 > 0 then
        if p4 - p3 == 0 then
            return "∞"
        end

        return string.format("%.2f", p3 / (p4 - p3))
    end

    return nil
end

return PersistentCrewBattleUtils
