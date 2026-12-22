local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VehicleWeaponConsts = require(ReplicatedStorage.Game.Vehicle.VehicleWeaponConsts)
local VehicleWeaponUtils = {}

function VehicleWeaponUtils.getMissileCooldown(p1: string?)
    if p1 == "TheAgent" then
        return VehicleWeaponConsts.AGENT_MISSILE_COOLDOWN
    end

    return VehicleWeaponConsts.MISSILE_COOLDOWN
end

function VehicleWeaponUtils.startLocalCooldown(vehicleWeapon, p2: number)
    local now = os.clock()

    vehicleWeapon:SetAttribute(VehicleWeaponConsts.COOLDOWN_START_ATTR_NAME, now)
    vehicleWeapon:SetAttribute(VehicleWeaponConsts.COOLDOWN_END_ATTR_NAME, now + p2)
end

return VehicleWeaponUtils
