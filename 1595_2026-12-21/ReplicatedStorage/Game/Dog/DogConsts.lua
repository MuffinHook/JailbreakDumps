local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Game.PlaceConsts)
local Enumer = require(ReplicatedStorage.Std.Enumer)
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local Settings = require(ReplicatedStorage.Resource.Settings)
local state = Enumer({ "FOLLOW", "ATTACK", "REST", "PET" })
local animState = Enumer({ "IDLE", "IDLE_PLAY", "WALK", "SPRINT", "BARK", "REST", "PET", "POINT" })
local listBreed = { "GERMAN", "BULLDOG" }
local enumBreed = Enumer(listBreed)
local animId = {
    [enumBreed.GERMAN] = {
        [animState.IDLE] = 6252140847,
        [animState.IDLE_PLAY] = 6279995452,
        [animState.WALK] = 6252143393,
        [animState.SPRINT] = 6257288839,
        [animState.BARK] = 6293871070,
        [animState.REST] = 6293999630,
        [animState.POINT] = 6318248236,
        [animState.PET] = 6318247355
    },
    [enumBreed.BULLDOG] = {
        [animState.IDLE] = 6318234238,
        [animState.IDLE_PLAY] = 6318235063,
        [animState.WALK] = 6318231969,
        [animState.SPRINT] = 6318232952,
        [animState.BARK] = 6293871070,
        [animState.REST] = 6318236534,
        [animState.POINT] = 6318237482,
        [animState.PET] = 6318238515
    }
}
local requireValidIndexAndFreeze = TableUtils.requireValidIndexAndFreeze
local DogConsts = {}

DogConsts.TAG_NAME = "Dog"
DogConsts.BREED_ID_VALUE_NAME = "BreedId"
DogConsts.OWNER_ID_VALUE_NAME = "OwnerId"
DogConsts.TARGET_ID_VALUE_NAME = "TargetId"
DogConsts.BODY_VELOCITY_NAME = "Move"
DogConsts.BODY_GYRO_NAME = "Rotate"
DogConsts.DAMAGE_REMOTE_NAME = "Bite"
DogConsts.BARK_REMOTE_NAME = "Bark"
DogConsts.ANIM_REMOTE_NAME = "Anim"
DogConsts.GIVE_UP_REMOTE_NAME = "GiveUp"
DogConsts.SEAT_WELD_NAME = "DogSeatWeld"
DogConsts.IS_MOUNTED_NAME = "IsMounted"
DogConsts.ATTACK_LEAD_TIME = 0.25
DogConsts.BARK_OPP_RADIUS = 192
DogConsts.BARK_CONFUSION_RADIUS = 32
DogConsts.GIVE_UP_AFTER_DIST = 256
DogConsts.GIVE_UP_AFTER_STUCK_FOR = 10
DogConsts.TELEPORT_AFTER_STUCK_FOR = 10
DogConsts.TELEPORT_AFTER_DIST = 200
DogConsts.STATE = state
DogConsts.ATTACK_STATE = Enumer({ "TO", "AWAY" })
DogConsts.ANIM_STATE = animState
DogConsts.ANIM_SPS = {
    [enumBreed.GERMAN] = {
        [animState.WALK] = 5.3,
        [animState.SPRINT] = 20
    },
    [enumBreed.BULLDOG] = {
        [animState.WALK] = 3.5,
        [animState.SPRINT] = 15
    }
}
DogConsts.LIST_BREED = listBreed
DogConsts.ENUM_BREED = enumBreed
DogConsts.PRICE = {
    [enumBreed.GERMAN] = 50000,
    [enumBreed.BULLDOG] = 80000
}
DogConsts.TITLE = {
    [enumBreed.GERMAN] = "German Shepherd",
    [enumBreed.BULLDOG] = "Bulldog"
}
DogConsts.IMAGE_ID = {
    [enumBreed.GERMAN] = 6347878911,
    [enumBreed.BULLDOG] = 6347879072
}
DogConsts.BARK_SOUND_ID = {
    [enumBreed.GERMAN] = 6293873737,
    [enumBreed.BULLDOG] = 6338502764
}
DogConsts.TOP_SPEED = {
    [enumBreed.GERMAN] = 50,
    [enumBreed.BULLDOG] = 40
}
DogConsts.OPT_TEAM = {
    [enumBreed.GERMAN] = Settings.EnumTeam.Police,
    [enumBreed.BULLDOG] = Settings.EnumTeam.Criminal
}
DogConsts.ANIM_ID = animId
DogConsts.BODY_VELOCITY_MAX_FORCE = Vector3.new(5000, 0, 5000)
DogConsts.BODY_GYRO_MAX_TORQUE = Vector3.new(100000, 100000, 100000)

return requireValidIndexAndFreeze(DogConsts)
