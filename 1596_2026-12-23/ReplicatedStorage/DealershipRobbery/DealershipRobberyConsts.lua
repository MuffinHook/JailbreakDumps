local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enumer = require(ReplicatedStorage.Std.Enumer)
local requireValidIndexAndFreeze = require(ReplicatedStorage.Std.TableUtils).requireValidIndexAndFreeze
local DealershipRobberyConsts = {}

DealershipRobberyConsts.TAG_NAME = "DealershipRobbery"
DealershipRobberyConsts.ROBBERY_REWARD = 6500
DealershipRobberyConsts.GETAWAY_HANDOFF_REWARD_SCALE = 0.5
DealershipRobberyConsts.GETAWAY_POLICE_RETURN_REWARD = 4000
DealershipRobberyConsts.MIN_TIME_BETWEEN_ROBBERIES = 420
DealershipRobberyConsts.TIMEOUT_PERIOD = 420
DealershipRobberyConsts.LAST_CLOSED_TIME_ATTR_NAME = "LastClosedTime"
DealershipRobberyConsts.LAST_STARTED_TIME_ATTR_NAME = "LastStartedTime"
DealershipRobberyConsts.PROGRESSION_STATE = Enumer({ "None" })
DealershipRobberyConsts.PROGRESSION_STATE_ATTR_NAME = "DealershipRobberyProgressionState"
DealershipRobberyConsts.PLAYERS_IN_ROBBERY_FOLDER_NAME = "PlayersInRobberyFolder"
DealershipRobberyConsts.OUTSIDE_TELEPORT_NAME = "OutsideTeleport"
DealershipRobberyConsts.SECURITY_GATE_NAME = "SecurityGate"
DealershipRobberyConsts.ACTIVE_ROBBERY_REGIONS_NAME = "ActiveRobberyRegions"
DealershipRobberyConsts.INTACT_GLASS_TELEPORT_GRACE = 2
DealershipRobberyConsts.ALARM_ON_ATTR_NAME = "AlarmOn"
DealershipRobberyConsts.CAR_ALARM_SOUND_ID = 104846954018987
DealershipRobberyConsts.CAR_ALARM_VOLUME = 0.2
DealershipRobberyConsts.POLICE_NEARBY_RADIUS = 200
DealershipRobberyConsts.POLICE_NEARBY_RESET_MARGIN = 50
DealershipRobberyConsts.TASKS = {
    FindKeys = "Search the offices for the car keys.",
    SolvePuzzle = "Solve the puzzle at the vault.",
    WalkToVault = "Walk to the vault.",
    Deliver = "Deliver the stolen vehicle before time runs out.",
    ReturnCar = "Return the stolen car to the dealership.",
    GatesClosing = "Gates close in %s."
}
DealershipRobberyConsts.GATES_CLOSING_WARNING_TIME = 30
DealershipRobberyConsts.MUSIC_SOUND_ID = 1837291889
DealershipRobberyConsts.MUSIC_VOLUME = 0.4
DealershipRobberyConsts.MUSIC_ALARM_SOUND_ID = 1837315779
DealershipRobberyConsts.MUSIC_ALARM_VOLUME = 0.5
DealershipRobberyConsts.MUSIC_FADE_IN_TIME = 3
DealershipRobberyConsts.MUSIC_ALARM_RAMP_TIME = 2
DealershipRobberyConsts.MUSIC_FADE_OUT_TIME = 1
DealershipRobberyConsts.MUSIC_CUTSCENE_FADE_OUT_TIME = 2.5
DealershipRobberyConsts.GETAWAY_MUSIC_VOLUME = 0.4
DealershipRobberyConsts.GETAWAY_TRACK_IDS = {
    111774023572311,
    130747147984645,
    139238324127335,
    139421275515323,
    140018651136724,
    1846368080,
    129019824895316,
    137567984065219,
    122265241439949,
    95063717715550
}
DealershipRobberyConsts.MOVING_LASERS_NAME = "MovingLasers"
DealershipRobberyConsts.LASER_BEAM_NAME = "BarbedWireClient"
DealershipRobberyConsts.LASER_HIT_REMOTE_NAME = "LaserHitRemote"
DealershipRobberyConsts.LASER_DAMAGE = 30
DealershipRobberyConsts.LASER_HIT_COOLDOWN = 0.3
DealershipRobberyConsts.OFFICE_DOORS_NAME = "OfficeDoors"
DealershipRobberyConsts.OFFICE_DOOR_HANDLE_NAME = "Handle"
DealershipRobberyConsts.OFFICE_DOOR_PROMPT_NAME = "Prompt"
DealershipRobberyConsts.OFFICE_DOOR_OPEN_REMOTE_NAME = "OfficeDoorOpenRemote"
DealershipRobberyConsts.OFFICE_DOOR_PROMPT_DIST = 10
DealershipRobberyConsts.OFFICE_DOOR_MASH_COUNT = 5
DealershipRobberyConsts.OFFICE_DOOR_MASH_DECAY = 1
DealershipRobberyConsts.OFFICE_DOOR_MASH_DECAY_DELAY = 1
DealershipRobberyConsts.OFFICE_DOOR_JIGGLE_SOUND_ID = 9116176269
DealershipRobberyConsts.OFFICE_DOOR_JIGGLE_SOUND_VOLUME = 0.6
DealershipRobberyConsts.OFFICE_DOOR_JIGGLE_SOUND_MAX_TIME = 0.6
DealershipRobberyConsts.OFFICE_DOOR_JIGGLE_PCT = 0.02
DealershipRobberyConsts.OFFICE_DOOR_JIGGLE_OUT_TIME = 0.04
DealershipRobberyConsts.OFFICE_DOOR_JIGGLE_RETURN_TIME = 0.3
DealershipRobberyConsts.KEY_CABINETS_NAME = "KeyCabinets"
DealershipRobberyConsts.KEY_WEIGHT_ATTR_NAME = "Weight"
DealershipRobberyConsts.DRAWER_NAME = "Drawer"
DealershipRobberyConsts.DRAWER_PROMPT_NAME = "Prompt"
DealershipRobberyConsts.DRAWER_ITEM_ATTACHMENT_NAME = "Item"
DealershipRobberyConsts.DRAWER_ACTIVE_ATTR_NAME = "DealerDrawerActive"
DealershipRobberyConsts.DRAWER_OPEN_PCT = 0.8
DealershipRobberyConsts.DRAWER_OPEN_REMOTE_NAME = "DrawerOpenRemote"
DealershipRobberyConsts.DRAWER_PROMPT_DIST = 8
DealershipRobberyConsts.KEY_ITEM_NAME = "CarKeys"
DealershipRobberyConsts.DRAWER_KEY_NAME = "DrawerCarKeys"
DealershipRobberyConsts.DRAWER_KEY_SCALE = 1.5
DealershipRobberyConsts.DRAWER_CENTER_OFFSET = 0.27
DealershipRobberyConsts.DRAWER_LOOT_MAX_SIZE = Vector3.new(1.5, 0.5, 0.9)
DealershipRobberyConsts.DRAWER_DONUT_SCALE = 1.5
DealershipRobberyConsts.DRAWER_LOOT_NAME = "DrawerLoot"
DealershipRobberyConsts.DRAWER_LOOT_CASH_ATTR_NAME = "DealerDrawerLootCash"
DealershipRobberyConsts.DRAWER_LOOT_ITEM_ATTR_NAME = "DealerDrawerLootItem"
DealershipRobberyConsts.DRAWER_PICKUP_REMOTE_NAME = "DrawerPickupRemote"
DealershipRobberyConsts.DRAWER_PICKUP_DURATION = 1
DealershipRobberyConsts.DRAWER_PICKUP_PROMPT_DIST = 8
DealershipRobberyConsts.DRAWER_PICKUP_PREDICTION_TIMEOUT = 2
DealershipRobberyConsts.GAUGE_DOOR_OPEN_REMOTE_NAME = "GaugeDoorOpenRemote"
DealershipRobberyConsts.GAUGE_PROMPT_DIST = 10
DealershipRobberyConsts.GAUGE_HOLD_REMOTE_NAME = "GaugeHoldRemote"
DealershipRobberyConsts.GAUGE_FILL_TIME_MIN = 1.2
DealershipRobberyConsts.GAUGE_FILL_TIME_MAX = 2
DealershipRobberyConsts.GAUGE_LOCK_CENTER_MIN = 0.4
DealershipRobberyConsts.GAUGE_LOCK_CENTER_MAX = 0.9
DealershipRobberyConsts.GAUGE_RELEASE_TOLERANCE = 0.03
DealershipRobberyConsts.GAUGE_MISS_COOLDOWN = 1
DealershipRobberyConsts.GAUGE_SOLVED_ATTR_NAME = "DealershipGaugePuzzleSolved"
DealershipRobberyConsts.GAUGE_CURRENT_BAR_ATTR_NAME = "GaugeCurrentBar"
DealershipRobberyConsts.GAUGE_HACKER_ID_ATTR_NAME = "GaugeHackerId"
DealershipRobberyConsts.GAUGE_HOLD_STARTED_AT_ATTR_NAME = "GaugeHoldStartedAt"
DealershipRobberyConsts.GAUGE_FILL_TIME_ATTR_NAME = "GaugeFillTime"
DealershipRobberyConsts.GAUGE_LOCKED_FILL_ATTR_NAME = "GaugeLockedFill"
DealershipRobberyConsts.GAUGE_MISSED_AT_ATTR_NAME = "GaugeMissedAt"
DealershipRobberyConsts.GAUGE_FILL_SOUND_ID = 9244750190
DealershipRobberyConsts.GAUGE_LOCK_SOUND_ID = 9244690754
DealershipRobberyConsts.GAUGE_MISS_SOUND_ID = 9244690418
DealershipRobberyConsts.GETAWAY_TAG_NAME = "DealershipGetawayCar"
DealershipRobberyConsts.GETAWAY_VEHICLE_TYPE = "Chassis"
DealershipRobberyConsts.GETAWAY_VEHICLES = {
    {
        make = "Stardust",
        weight = 1
    },
    {
        make = "Torpedo",
        weight = 1
    },
    {
        make = "Power1",
        weight = 1
    }
}
DealershipRobberyConsts.GETAWAY_MAKE_ATTR_NAME = "DealershipGetawayMake"
DealershipRobberyConsts.GETAWAY_TIME_LIMIT = 240
DealershipRobberyConsts.GETAWAY_NO_COLLIDE_TIME = 5
DealershipRobberyConsts.GETAWAY_COLLISION_GROUP_NAME = "DealershipGetaway"
DealershipRobberyConsts.GETAWAY_DISABLED_DESPAWN_TIME = 30
DealershipRobberyConsts.GETAWAY_OWNER_ID_ATTR_NAME = "DealershipGetawayOwnerId"
DealershipRobberyConsts.GETAWAY_EXPIRES_AT_ATTR_NAME = "DealershipGetawayExpiresAt"
DealershipRobberyConsts.GETAWAY_DISABLED_ATTR_NAME = "DealershipGetawayDisabled"
DealershipRobberyConsts.GETAWAY_STARTED_RUN_ATTR_NAME = "DealershipGetawayStartedRun"
DealershipRobberyConsts.GETAWAY_CUTSCENE_REMOTE_NAME = "GetawayCutsceneRemote"
DealershipRobberyConsts.GETAWAY_CUTSCENE_ACTION = Enumer({
    "Play",
    "Enter",
    "Drop",
    "DropAllowed",
    "Done",
    "Abort",
    "TurnIn",
    "TurnInPlaced",
    "TurnInDone",
    "TurnInFinished"
})
DealershipRobberyConsts.GETAWAY_CUTSCENE_ACTIVE_ATTR_NAME = "DealershipGetawayCutscene"
DealershipRobberyConsts.GETAWAY_CUTSCENE_MAX_TIME = 40
DealershipRobberyConsts.GETAWAY_TURN_IN_MAX_TIME = 12
DealershipRobberyConsts.GETAWAY_TURN_IN_FADE_TIME = 0.25
DealershipRobberyConsts.BARRICADE_GROUPS = { "GroupA", "GroupB" }
DealershipRobberyConsts.BARRICADE_GROUP_ATTR_NAME = "DealershipBarricadeGroup"
DealershipRobberyConsts.GLASS_NAME = "DealerGlass"
DealershipRobberyConsts.GLASS_STATE = Enumer({ "Intact", "Cutting", "Cut", "Shattered" })
DealershipRobberyConsts.GLASS_STATE_ATTR_NAME = "DealerGlassState"
DealershipRobberyConsts.GLASS_CUT_STARTED_AT_ATTR_NAME = "DealerGlassCutStartedAt"
DealershipRobberyConsts.GLASS_SHATTER_ORIGIN_ATTR_NAME = "DealerGlassShatterOrigin"
DealershipRobberyConsts.GLASS_SHATTER_VELOCITY_ATTR_NAME = "DealerGlassShatterVelocity"
DealershipRobberyConsts.GLASS_CUT_REMOTE_NAME = "DealerGlassCutRemote"
DealershipRobberyConsts.GLASS_CRASH_REMOTE_NAME = "DealerGlassCrashRemote"
DealershipRobberyConsts.GLASS_HOLE_UNION_NAME = "DealerGlassCut"
DealershipRobberyConsts.GLASS_HOLE_DIAMETER = 7
DealershipRobberyConsts.GLASS_CUT_DURATION = 4
DealershipRobberyConsts.GLASS_CRACK_PAUSE = 0.75
DealershipRobberyConsts.GLASS_CUT_PROMPT_DIST = 10
DealershipRobberyConsts.GLASS_CUT_SOUND = 849939125
DealershipRobberyConsts.GLASS_CRACK_SOUND = 848150421
DealershipRobberyConsts.GLASS_SHATTER_SOUND = 139826391278483
DealershipRobberyConsts.GLASS_SHATTER_VELOCITY_SCALE = 0.7
DealershipRobberyConsts.CRASH_VEHICLE_TYPES = {
    Chassis = true,
    DuneBuggy = true,
    Motorcycle = true,
    Heli = true,
    Custom = true,
    Chassis3 = true
}
DealershipRobberyConsts.CRASH_PLANE_MAKES = {
    Jet = true,
    Stunt = true
}
DealershipRobberyConsts.CRASH_MIN_SPEED = 40
DealershipRobberyConsts.CRASH_ARM_TIME = 0.25
DealershipRobberyConsts.CRASH_ARM_MARGIN = 1
DealershipRobberyConsts.CRASH_DISARM_SPEED_SCALE = 0.8
DealershipRobberyConsts.CRASH_DETECT_RANGE = 120
DealershipRobberyConsts.CRASH_PREDICTION_TIMEOUT = 2
DealershipRobberyConsts.CRASHED_VEHICLE_DESPAWN_TIME = 7.5
DealershipRobberyConsts.INSIDE_VEHICLE_CHECK_PERIOD = 0.1
DealershipRobberyConsts.CRASHED_VEHICLE_PARK_SPEED = 8

return requireValidIndexAndFreeze(DealershipRobberyConsts)
