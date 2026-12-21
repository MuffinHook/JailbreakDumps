local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local Enumer = require(ReplicatedStorage.Std.Enumer)
local RunUtils = require(ReplicatedStorage.App.RunUtils)
local requireValidIndexAndFreeze = TableUtils.requireValidIndexAndFreeze
local MansionRobberyConsts = {}

MansionRobberyConsts.TAG_NAME = "MansionRobbery"
MansionRobberyConsts.ROBBERY_REWARD = 13000
MansionRobberyConsts.ROBBERY_STATUS_ATTR_NAME = "RobberyStatus"
MansionRobberyConsts.MAX_PLAYERS_IN_ELEVATOR = 3
MansionRobberyConsts.NUM_PLAYERS_IN_ELEVATOR_ATTR_NAME = "NumPlayersInElevator"
MansionRobberyConsts.ELEVATOR_COUNTDOWN_INSTANCE_NAME = "ElevatorCountdown"
MansionRobberyConsts.ELEVATOR_COUNTDOWN_TIME = if RunUtils.isStudio() then 7 else 15
MansionRobberyConsts.IS_ELEVATOR_MOVING_ATTR_NAME = "IsElevatorMoving"
MansionRobberyConsts.BOSS_MODELS_FOLDER_NAME = "BossModels"
MansionRobberyConsts.SHIELD_MODELS_FOLDER_NAME = "Shields"
MansionRobberyConsts.MAX_SHIELDS_UP = if RunUtils.isStudio() then 1 else 3
MansionRobberyConsts.MIN_SHIELD_UP_TIME = 0.5
MansionRobberyConsts.MAX_SHIELD_UP_TIME = 6
MansionRobberyConsts.SHIELD_COOLDOWN_TIME = 3
MansionRobberyConsts.SHIELD_LAST_DOWN_TIME_ATTR_NAME = "ShieldLastDown"
MansionRobberyConsts.IN_ROBBERY_FOLDER_NAME = "InRobberyFolder"
MansionRobberyConsts.GUARDS_FOLDER_NAME = "GuardsFolder"
MansionRobberyConsts.PROGRESSION_STATE_ATTR_NAME = "MansionRobberyProgressionState"
MansionRobberyConsts.PROGRESSION_STATE = Enumer({
    "None",
    "WaitForEnter",
    "PlayersEnteredIntroCutscene",
    "WaitForDamage",
    "FirstGuards",
    "BossMovement",
    "RunAwayEndCutscene"
})
MansionRobberyConsts.INTRO_CUTSCENE_BORN_AT_ATTR_NAME = "MansionRobberyIntroCutsceneBornAt"
MansionRobberyConsts.CHAR_PER_SECOND = if RunUtils.isStudio() then 100 else 50
MansionRobberyConsts.DELAY_BEFORE_REMOVING_PLAYER_FROM_INVITE_REFUND = 15
MansionRobberyConsts.DAMAGE_QUEUE_SIZE_FOR_BOSS_TARGETING = 15
MansionRobberyConsts.ON_JOIN_MANSION_INVITE_REFUND_KEY = "MansionInvitesToRefund"
MansionRobberyConsts.EXIT_TELEPORTS_FOLDER_NAME = "MansionRobberyExits"
MansionRobberyConsts.ENTRANCE_ELEVATOR_NAME = "EntranceElevator"
MansionRobberyConsts.ARRIVAL_ELEVATOR_NAME = "ArrivalElevator"
MansionRobberyConsts.BOSS_HEALTH = if RunUtils.isStudio() then 200 else 3400
MansionRobberyConsts.LAST_CLOSED_TIME_ATTR_NAME = "LastClosedTime"
MansionRobberyConsts.MIN_TIME_BETWEEN_ROBBERIES = 300
MansionRobberyConsts.TIMEOUT_PERIOD = 1200
MansionRobberyConsts.TIME_AFTER_BOSS_KILL_BEFORE_TELEPORT = 60
MansionRobberyConsts.NPC_WALK_SPEED_DEBUFF = 0.5
MansionRobberyConsts.NPC_HEALTH_DEBUFF = 0.8
MansionRobberyConsts.BOSS_ATTACK_INTERVAL = 7
MansionRobberyConsts.BOSS_ROOM_PLAYER_SPAWNS_FOLDER_NAME = "BossRoomPlayerSpawns"
MansionRobberyConsts.ATTEMPT_EXIT_ELEVATOR_REMOTE_NAME = "AttemptExitElevator"
MansionRobberyConsts.EXIT_ELEVATOR_PART_NAME = "ExitButton"
MansionRobberyConsts.AUTHORING_CAMERA_RELATIVE_CF = CFrame.new(154.824, 524.029, -172.294)
MansionRobberyConsts.CAMERA_RELATIVE_AUTHORING_ATTR_NAME = "AuthoringCFrame"

return requireValidIndexAndFreeze(MansionRobberyConsts)
