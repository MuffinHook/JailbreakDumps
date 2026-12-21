local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local _ = {
    year = 2026,
    month = 10,
    day = 12,
    hour = 24
}
local UnixTimestamp = DateTime.fromUniversalTime(2026, 10, 12, 29).UnixTimestamp
local seasonXpMultStartUnix = UnixTimestamp - 432000
local prizeBuyTier = {
    [2] = 1,
    [4] = 1,
    [6] = 2,
    [8] = 2,
    [10] = 3
}
local prizeTierProductId = { 1175277983, 1175278017, 1175278044 }
local prizeProductIdTier = {}

for i = 1, #prizeTierProductId do
    prizeProductIdTier[prizeTierProductId[i]] = i
end

return TableUtils.requireValidIndexAndFreeze({
    SEASON_NUM = 33,
    SEASON_TITLE = "JURASSIC",
    AUTOMATE_SEASON_XP_MULT = true,
    SEASON_XP_MULT = 2,
    SEASON_BONUS_ENABLED = true,
    NUM_BONUS_AWARDS = 1,
    CONTRACT_SEASON_EXPORT_KEY = "ContractSeasonNum",
    HAS_SEASON_PASS_VALUE_NAME = "HasSeasonPass",
    HAS_SEEN_REWARDS_VALUE_NAME = "HasSeenRewards",
    OPENED_SEASON_REMOTE_NAME = "OpenedSeason",
    REDEEM_REMOTE_NAME = "SeasonRedeemAward",
    LEVELS_AWARDED_VALUE_NAME = "LevelsAwarded",
    PRIZE_PURCHASE_REMOTE_NAME = "PrizePurchase",
    SEASON_SUBTITLE = "Level up to win exclusive prizes!",
    BUY_SUBTITLE = "Season end: you may purchase the remaining items.",
    POST_SUBTITLE = "Thanks for playing! The next season is coming soon.",
    MAX_REWARD_LEVEL = 10,
    MAX_ADDITIONAL_PRIZE_LEVEL = 15,
    SEASON_PASS_GIFT_DATASTORE_KEY = "SeasonPassGiftData",
    SEASON_PASS_GIFT_ATTEMPT_REMOTE_NAME = "AttemptingSeasonPassGift",
    PLAYER_SEASON_PASS_GIFT_VALUES_FOLDER_NAME = "SeasonPassGiftValues",
    PLAYER_ALLOWED_TO_ATTEMPT_SEASON_PASS_GIFT_FLAG_NAME = "AllowedToAttemptSeasonPassGift",
    PLAYER_SEASON_PASS_GIFT_ATTEMPT_RECEIVER_USER_ID_VALUE_NAME = "SeasonPassGiftReceiverUserId",
    SEASONS_ENABLED = false,
    SEASON_END_UNIX = UnixTimestamp,
    BUY_END_UNIX = UnixTimestamp,
    SEASON_XP_MULT_START_UNIX = seasonXpMultStartUnix,
    PRIZE_BUY_TIER = prizeBuyTier,
    PRIZE_PRODUCT_ID_TIER = prizeProductIdTier,
    PRIZE_TIER_PRODUCT_ID = TableUtils.requireValidIndexAndFreeze(prizeTierProductId)
})
