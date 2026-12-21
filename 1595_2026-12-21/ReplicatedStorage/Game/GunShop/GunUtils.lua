local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ItemDataUtils = require(ReplicatedStorage.App.ItemDataUtils)
local GunSystemConsts = require(ReplicatedStorage.Game.ItemSystem.GunSystemConsts)
local GeomUtils = require(ReplicatedStorage.Std.GeomUtils)
local GunUtils = {}

function GunUtils.getShouldAddEquipTime(p1)
    local Player = p1.Player

    return (workspace:GetServerTimeNow() - GunUtils.getLastShotTime(Player) < GunSystemConsts.GUN_EQUIP_TIME_COOLDOWN_SINCE_LAST_SHOT or p1.Config.EquipTimeForced) and p1.Local
end

function GunUtils.getLastShotTime(player)
    return player:GetAttribute(GunSystemConsts.LAST_SHOT_ATTR_NAME) or 0
end

function GunUtils.setLastShotTime(gun, lastShotTime)
    gun:SetAttribute(GunSystemConsts.LAST_SHOT_ATTR_NAME, lastShotTime)
end

function GunUtils.getLastShotServerTime(gun)
    return gun:GetAttribute(GunSystemConsts.LAST_SHOT_SERVER_TIME_ATTR_NAME) or 0
end

function GunUtils.setLastShotServerTime(gun, lastShotServerTime)
    gun:SetAttribute(GunSystemConsts.LAST_SHOT_SERVER_TIME_ATTR_NAME, lastShotServerTime)
end

function GunUtils.getLastShotGunName(gun)
    return gun:GetAttribute(GunSystemConsts.LAST_SHOT_SERVER_GUN_NAME_ATTR_NAME)
end

function GunUtils.setLastShotGunName(gun, lastShotGunName)
    gun:SetAttribute(GunSystemConsts.LAST_SHOT_SERVER_GUN_NAME_ATTR_NAME, lastShotGunName)
end

function GunUtils.getCustomServerEquipTime(attribute)
    local customServerEquipTimeObj = ReplicatedStorage.Game.GunShop:FindFirstChild(GunSystemConsts.CUSTOM_SERVER_EQUIP_TIME_OBJ_NAME)

    if not customServerEquipTimeObj then
        return nil
    end

    return customServerEquipTimeObj:GetAttribute(attribute)
end

function GunUtils.setCustomServerEquipTime(attribute, customServerEquipTime: number)
    assert(customServerEquipTime >= 0, "Equip time must be non-negative")

    local customServerEquipTimeObj = ReplicatedStorage.Game.GunShop:FindFirstChild(GunSystemConsts.CUSTOM_SERVER_EQUIP_TIME_OBJ_NAME)

    if not customServerEquipTimeObj then
        customServerEquipTimeObj = Instance.new("BoolValue")
        customServerEquipTimeObj.Name = GunSystemConsts.CUSTOM_SERVER_EQUIP_TIME_OBJ_NAME
        customServerEquipTimeObj.Parent = ReplicatedStorage.Game.GunShop
    end

    customServerEquipTimeObj:SetAttribute(attribute, customServerEquipTime)
end

function GunUtils.getEquipTime(attribute)
    local config = ItemDataUtils.getConfig(attribute)

    assert(config)

    local EquipTime = config.EquipTime or GunSystemConsts.GUN_EQUIP_TIME

    return GunUtils.getCustomServerEquipTime(attribute) or EquipTime
end

function GunUtils.getNextShotPossible(gun)
    return gun:GetAttribute(GunSystemConsts.NEXT_SHOT_POSSIBLE_ATTR_NAME) or 0
end

function GunUtils.setNextShotPossible(gun, nextShotPossible)
    gun:SetAttribute(GunSystemConsts.NEXT_SHOT_POSSIBLE_ATTR_NAME, nextShotPossible)
end

function GunUtils.getBulletDirection(cframe: CFrame, p2: vector, p3: number)
    local v1 = GeomUtils.randomPointInCircle() * p3

    return (p2 + cframe:VectorToWorldSpace((Vector3.new(v1.X, v1.Y, 0)))).Unit
end

return GunUtils
