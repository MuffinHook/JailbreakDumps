local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunConsts = require(ReplicatedStorage.App.RunConsts)
local RunUtils = require(ReplicatedStorage.App.RunUtils)
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local TradeConsts = {}

TradeConsts.OTHER_TRADE_SERVER_LIST_REGION_TAG_NAME = "OtherTradeServerList"
TradeConsts.MAX_TRADE_SERVER_SIZE = Players.MaxPlayers
TradeConsts.TRADE_SERVER_DATA_UPDATE_INTERVAL = 30
TradeConsts.MAX_OTHER_TRADE_SERVER_GET_RANGE_REQUESTS = 10
TradeConsts.OTHER_TRADE_SERVER_GET_RANGE_REQUEST_SIZE = 10
TradeConsts.OTHER_TRADE_SERVER_DATA_UPDATE_INTERVAL = 30
TradeConsts.JOIN_OTHER_TRADE_SERVER_REMOTE_NAME = "TradeJoinOtherTradeServer"
TradeConsts.OTHER_TRADE_SERVER_DATA_REMOTE_NAME = "OtherTradeServerData"
TradeConsts.POPULAR_TRADE_ITEM_DATA_UPDATE_INTERVAL = 60
TradeConsts.POPULAR_TRADE_ITEM_DATA_REMOTE_NAME = "TradePopularTradeItemData"
TradeConsts.UPDATE_OWNED_REMOTE_NAME = "TradeUpdateOwned"
TradeConsts.UPDATE_INVENTORY_PLAYER_REMOTE_NAME = "TradeInventoryUpdatePlayer"
TradeConsts.UPDATE_OFFERING_REMOTE_NAME = "TradeUpdateOffering"
TradeConsts.UPDATE_OFFERING_INFO_REMOTE_NAME = "TradeUpdateOfferingInfo"
TradeConsts.ACCEPT_OFFERING_REMOTE_NAME = "TradeAcceptOffering"
TradeConsts.DECLINE_OFFERING_REMOTE_NAME = "TradeDeclineOffering"
TradeConsts.OFFERING_RESPONSE_COOLDOWN = 5
TradeConsts.TRADE_EXECUTE_COOLDOWN = 60
TradeConsts.WASH_TRADE_COOLDOWN = if RunUtils.getEnv() == RunConsts.PROD_NAME then 1800 else 10
TradeConsts.EXIT_OFFERING_REMOTE_NAME = "TradeExitOffering"
TradeConsts.SEND_TRADE_INITIATION_REMOTE_NAME = "TradeSendInitiation"
TradeConsts.ACCEPT_TRADE_INITIATION_REMOTE_NAME = "TradeAcceptInitiation"
TradeConsts.DECLINE_TRADE_INITIATION_REMOTE_NAME = "TradeDeclineInitiation"
TradeConsts.OFFERING_RESULT_REMOTE_NAME = "TradeOfferingResult"
TradeConsts.TRADE_BLOCKS_REMOTE_NAME = "TradeBlocks"
TradeConsts.TRADE_BLOCK_CODE_WASH_COOLDOWN = "WashCooldown"
TradeConsts.TRADE_BLOCK_CODE_ON_SALE = "OnSale"
TradeConsts.TRADE_TELEPORT_REQUIREMENTS_FAILED_REMOTE_NAME = "TradeTeleportRequirementsFailed"
TradeConsts.ACTIVE_TRADE_OBJ_NAME = "ActiveTrade"
TradeConsts.IS_READY_ATTR_NAME = "TraderIsReady"
TradeConsts.IS_ACCEPTED_ATTR_NAME = "TraderIsAccepted"
TradeConsts.WITH_USER_ID_ATTR_NAME = "TradeWithUserId"
TradeConsts.ARE_TRADE_REQUESTS_ENABLED_ATTR_NAME = "TradingEnabled"
TradeConsts.ARE_TRADE_REQUESTS_ENABLED_REMOTE_NAME = "TradingEnabledRemote"
TradeConsts.INITIATIONS_FOLDER_NAME = "TradeInitiations"
TradeConsts.INITIATION_CREATED_AT_ATTR_NAME = "InitiationCreatedAt"
TradeConsts.MAX_OFFER_ITEMS = 8
TradeConsts.INITIATION_TIMEOUT = 60
TradeConsts.VIP_INITIATION_TIMEOUT = 90
TradeConsts.VIP_INITIATION_COLOR = Color3.fromRGB(255, 215, 0)
TradeConsts.TRADE_WARNING_MESSAGE = "WARNING: You can lose valuable items in trading, make sure you double check trades are balanced before readying up."
TradeConsts.MIN_PROBABILITY_OF_LOSER_WINNING = 0.13
TradeConsts.STD_DEVIATION_NOISE_MULTIPLIER = 0.3
TradeConsts.MIN_VALUE_PER_SIDE_TO_DISABLE_TRADE_BALANCING = 2000000
TradeConsts.TRADING_VIP_ATTRIBUTE_NAME = "IsTradingVIP"
TradeConsts.MAP_CATEGORY_IGNORE = {
    Engine = true,
    Brakes = true,
    WindowTint = true,
    SuspensionHeight = true,
    Safe = true,
    Bodykit = true
}

local function toUnix(p1)
    return DateTime.fromUniversalTime(p1.year, p1.month, p1.day, p1.hour - -4).UnixTimestamp
end

local t1 = {
    year = 2022,
    month = 6,
    day = 10,
    hour = 20
}

TradeConsts.TRADE_UPDATE_UNIX_TIMESTAMP = DateTime.fromUniversalTime(t1.year, t1.month, t1.day, t1.hour - -4).UnixTimestamp

return TableUtils.requireValidIndexAndFreeze(TradeConsts)
