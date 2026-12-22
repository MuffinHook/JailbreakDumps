local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("RunService")
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local RobberyConsts = require(ReplicatedStorage.Robbery.RobberyConsts)
local RunUtils = require(ReplicatedStorage.App.RunUtils)
local RunConsts = require(ReplicatedStorage.App.RunConsts)
require(ReplicatedStorage.Clan.ClanConsts)
local PlayerDataConsts = require(ReplicatedStorage.PlayerData.PlayerDataConsts)
local Enumer = require(ReplicatedStorage.Std.Enumer)
local n1 = 60

if RunUtils.getEnv() == RunConsts.QA_NAME then
    n1 = 10
elseif RunUtils.getEnv() == RunConsts.DEV_NAME or RunUtils.getEnv() == RunConsts.STUDIO_NAME then
    n1 = 1
end

local requireValidIndexAndFreeze = TableUtils.requireValidIndexAndFreeze
local PersistentCrewBattleConsts = {}

PersistentCrewBattleConsts.CURR_CREW_BATTLE_SEASON = 20
PersistentCrewBattleConsts.CREW_BATTLE_SEASON_EXPORT_KEY = "CrewBattleSeasonNum"
PersistentCrewBattleConsts.ROUND_ROBBERIES_DONE_ATTR_NAME = "RoundRobberiesDone"
PersistentCrewBattleConsts.ROUND_START_COUNTDOWN_TIME = if RunUtils.getEnv() == RunConsts.PROD_NAME then 10 else 1
PersistentCrewBattleConsts.BATTLE_END_COUNTDOWN_LENGTH = 10
PersistentCrewBattleConsts.ROUND_STARTS_AT_ATTR_NAME = "RoundStartsAt"
PersistentCrewBattleConsts.ROUND_MAX_TIME = 600
PersistentCrewBattleConsts.MAX_PLAYERS_PER_TEAM = 5
PersistentCrewBattleConsts.RANKED_BATTLE_TEAM_SIZE = if RunUtils.getEnv() == RunConsts.PROD_NAME then 3 else 1
PersistentCrewBattleConsts.INVITE_TIMEOUT_DURATION = 60
PersistentCrewBattleConsts.MATCHMAKING_TIMEOUT_DURATION = 60
PersistentCrewBattleConsts.RESPONSE_REMOTE_NAME = "BattleResponseRemote"
PersistentCrewBattleConsts.ANNOUNCE_WIN_REMOTE_NAME = "AnnounceWinRemote"
PersistentCrewBattleConsts.ANNOUNCE_PENALTY_REMOTE_NAME = "AnnouncePenaltyRemote"
PersistentCrewBattleConsts.CUSTOM_BATTLE_INVITE_REMOTE_NAME = "CustomBattleInviteRemote"
PersistentCrewBattleConsts.INVITES_FOLDER_NAME = "CrewBattleInvitesFolder"
PersistentCrewBattleConsts.INVITE_CREATED_AT_ATTR_NAME = "InviteCreatedAt"
PersistentCrewBattleConsts.INVITE_OPPOSING_CLAN_NAME_ATTR_NAME = "InviteOpposingClanName"
PersistentCrewBattleConsts.INVITE_NUM_PLAYERS_PER_TEAM_ATTR_NAME = "InviteNumPlayersPerTeam"
PersistentCrewBattleConsts.INVITE_CLAN_DISPLAY_RATING_ATTR_NAME = "InviteBattleDisplayClanRating"
PersistentCrewBattleConsts.INVITE_INTIATOR_USER_ID_ATTR_NAME = "InitiatorUserId"
PersistentCrewBattleConsts.INVITE_RANKED_ATTR_NAME = "InviteRanked"
PersistentCrewBattleConsts.INVITE_OPPOSING_CLAN_OWNER_NAME_ATTR_NAME = "InviteOpposingClanOwnerName"
PersistentCrewBattleConsts.MESSAGING_SERVICE_TOPIC = "CrewBattleInfo"
PersistentCrewBattleConsts.INVITE_MESSAGE_TYPE = "Invite"
PersistentCrewBattleConsts.TELEPORT_MESSAGE_TYPE = "Teleport"
PersistentCrewBattleConsts.BATTLE_REJECTED_MESSAGE_TYPE = "BattleRejected"
PersistentCrewBattleConsts.NUM_PROVISIONAL_RATING_BATTLES = if RunUtils.getEnv() == RunConsts.PROD_NAME then 10 else 1
PersistentCrewBattleConsts.UNACCEPT_BATTLE_INVITE_REMOTE_NAME = "UnacceptBattleInviteRemote"
PersistentCrewBattleConsts.BATTLE_INVITE_COOLDOWN_TIME = n1
PersistentCrewBattleConsts.NUM_ROBBERIES_AVAILABLE = 5
PersistentCrewBattleConsts.NUM_ROBBERIES_TO_FINISH_ROUND = 3
PersistentCrewBattleConsts.CREW_BATTLE_END_REASON_ENUM = Enumer({ "BattleComplete", "WinByDefault" })
PersistentCrewBattleConsts.ALL_CREW_BATTLE_DATA_OBJ_NAME = "AllCrewBattleData"
PersistentCrewBattleConsts.ROUND_START_ATTR_NAME = "RoundStartTime"
PersistentCrewBattleConsts.ROUND_PENALTY_DURATION_ATTR_NAME = "RoundPenaltyDuration"
PersistentCrewBattleConsts.ROUND_TIME_TOOK_ATTR_NAME = "RoundTimeTook"
PersistentCrewBattleConsts.CLAN_NAME_ATTR_NAME = "CrewBattleClanName"
PersistentCrewBattleConsts.PENALTY_FOR_RESET = 60
PersistentCrewBattleConsts.PENALTY_FOR_DEATH = 20
PersistentCrewBattleConsts.PENALTY_FOR_ARREST = 40
PersistentCrewBattleConsts.PENALTY_COOLDOWN = 10
PersistentCrewBattleConsts.ATTACKING_CLAN_ID = "AttackingClanId"
PersistentCrewBattleConsts.REPORT_CLAN_REMOTE_NAME = "ReportClanRemote"
PersistentCrewBattleConsts.CLAN_REPORT_OPTIONS = {
    {
        name = "negativeAttitude",
        title = "Negative Attitude"
    },
    {
        name = "toxicity",
        title = "Toxicity"
    },
    {
        name = "hacking",
        title = "Hacking"
    },
    {
        name = "offensiveName",
        title = "Offensive Name"
    }
}
PersistentCrewBattleConsts.MAX_NUM_ROUNDS = 2
PersistentCrewBattleConsts.MAX_TIME_BEFORE_ROUND_START = 30
PersistentCrewBattleConsts.BATTLE_SERVER_INIT_TIME_ATTR_NAME = "BattleServerInitTime"
PersistentCrewBattleConsts.DISALLOWED_ROBBERY_TO_MIN_NUM_PLAYERS_NEEDED_MAP = {
    [RobberyConsts.ENUM_ROBBERY.STORE_GAS] = (1/0),
    [RobberyConsts.ENUM_ROBBERY.STORE_DONUT] = (1/0),
    [RobberyConsts.ENUM_ROBBERY.STORE_GROCERY] = (1/0),
    [RobberyConsts.ENUM_ROBBERY.HOME_VAULT] = (1/0),
    [RobberyConsts.ENUM_ROBBERY.TRAIN_PASSENGER] = (1/0),
    [RobberyConsts.ENUM_ROBBERY.MONEY_TRUCK] = (1/0),
    [RobberyConsts.ENUM_ROBBERY.MANSION] = (1/0),
    [RobberyConsts.ENUM_ROBBERY.MUSEUM] = 2,
    [RobberyConsts.ENUM_ROBBERY.TOMB] = 2
}
PersistentCrewBattleConsts.RATING_PERIOD_LENGTH = 86400
PersistentCrewBattleConsts.LEADERBOARD_INFO_REMOTE_NAME = "LeaderboardInfoRemote"
PersistentCrewBattleConsts.ROBBERIES_COMPLETED_REMOTE_NAME = "PersistentCrewBattleChosenRobberyTypesRemote"
PersistentCrewBattleConsts.UPDATE_BATTLE_RESPONSES_REMOTE_NAME = "BattleInviteOthersAcceptedRemote"
PersistentCrewBattleConsts.CREWS_IN_SERVER_DISPLAY_INFO_REMOTE_NAME = "CrewsInServerDisplayInfoRemote"
PersistentCrewBattleConsts.BATTLE_TELEPORTATION_CHECK_FREQUENCY = 5
PersistentCrewBattleConsts.BATTLE_ACCEPTANCE_CHECK_FREQUENCY = 2.5
PersistentCrewBattleConsts.BATTLE_WIN_CASH_PRIZE = 10000
PersistentCrewBattleConsts.MAX_RATING_DIFF_BEFORE_MATCHMAKING_TAKING_ANYONE = 100
PersistentCrewBattleConsts.MAX_RATING_DIFF_INITIALLY_ALLOWED = 50
PersistentCrewBattleConsts.MATCHMAKING_MAX_TIME_BEFORE_TAKING_ANYONE = 30
PersistentCrewBattleConsts.CREWS_IN_SERVER_DISPLAY_INFO_UPDATE_FREQUENCY = if RunUtils.isStudio() then 30 else 60
PersistentCrewBattleConsts.LEADERBOARD_UPDATE_FREQUENCY = if RunUtils.isStudio() then 5 else 60
PersistentCrewBattleConsts.LEADERBOARD_MAX_NO_BATTLE_TIME_BEFORE_HIDING = 259200
PersistentCrewBattleConsts.LEADERBOARD_DISPLAY_TYPE_ENUM = Enumer({ "Leaderboard", "CrewsInServer" })
PersistentCrewBattleConsts.CREWS_IN_SERVER_DISPLAY_TAG_NAME = "CrewsInServerDisplay"
PersistentCrewBattleConsts.CREW_LEADERBOARD_TAG_NAME = "CrewLeaderboard"
PersistentCrewBattleConsts.UNRENDER_LEADERBOARD_DISPLAY_DISTANCE = 300
PersistentCrewBattleConsts.DEFAULT_RATING = 1500
PersistentCrewBattleConsts.DEFAULT_RATING_DEVIATION = 150
PersistentCrewBattleConsts.DEFAULT_SIGMA_GRINDSET = 0.06
PersistentCrewBattleConsts.NUM_LEADERBOARD_ENTRIES = 100
PersistentCrewBattleConsts.ON_JOIN_KEY_PATTERN_TO_REWARD_MAP = {
    ["Season%d+CrewBattleTop1Touch"] = {
        Type = "UniqueItem",
        CategoryName = "Drift",
        ItemName = "BlueFire",
        ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
    },
    ["Season%d+EndCrewBattleTop50"] = {
        Type = "UniqueItem",
        CategoryName = "Drift",
        ItemName = "GradientPixel",
        ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
    }
}

return requireValidIndexAndFreeze(PersistentCrewBattleConsts)
