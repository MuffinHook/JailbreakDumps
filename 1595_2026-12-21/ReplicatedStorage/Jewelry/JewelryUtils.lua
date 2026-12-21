local JewelryUtils = {}

JewelryUtils.PUNCH_BOX_RANGE = 6
JewelryUtils.PUNCH_MIN_FACING = 0.2
JewelryUtils.PUNCH_PLAYER_RANGE = 10
JewelryUtils.PUNCH_STORE_RANGE = 150

function JewelryUtils.getClosestBox(p1, cframe: CFrame)
    local LookVector = cframe.LookVector
    local instance
    local n1 = (1/0)

    for _, v1 in p1 do
        local v2 = v1.Position - cframe.Position
        local Magnitude = v2.Magnitude

        if Magnitude < JewelryUtils.PUNCH_BOX_RANGE
            and Magnitude < n1
            and LookVector:Dot(v2.Unit) > JewelryUtils.PUNCH_MIN_FACING then
            instance = v1
            n1 = Magnitude
        end
    end

    if instance and (instance:GetAttribute("Health") or 0) > 0 then
        return instance
    end

    return nil
end

return JewelryUtils
