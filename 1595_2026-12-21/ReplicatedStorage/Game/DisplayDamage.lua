local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Promise = require(ReplicatedStorage.Std.Promise)
local waitForChild = require(ReplicatedStorage.Std.waitForChild)
local GunSystemConsts = require(ReplicatedStorage.Game.ItemSystem.GunSystemConsts)
local t1 = {}
local DisplayDamage = {}

function DisplayDamage.init()
    waitForChild(ReplicatedStorage, "DisplayDamageDraw"):andThen(function(remote)
        remote.OnClientEvent:Connect(DisplayDamage.draw)
    end)
end

function DisplayDamage.draw(p1, parent, p2, p3)
    p3 = p3 or {}

    local isHeadshot = p3.isHeadshot
    local isWallbang = p3.isWallbang
    local isVehicleDamage = p3.isVehicleDamage
    local didPopVehicleTires = p3.didPopVehicleTires

    if isVehicleDamage then
        assert(isHeadshot == nil and isWallbang == nil, "Vehicle damage cannot be headshot or wallbang")
    else
        assert(didPopVehicleTires == nil, "Non-vehicle damage cannot pop vehicle tires")
    end

    local t2 = t1[p1]
    local v1 = false

    if not t2 then
        local clone = ReplicatedStorage.Resource.ItemSystem.Damage.Arrows:Clone()

        clone.Archivable = false
        clone.Parent = parent

        local clone2 = ReplicatedStorage.Resource.ItemSystem.Damage.DamageBillboard:Clone()

        clone2.Archivable = false
        clone2.Parent = parent
        t2 = {
            promise = nil,
            totalDamageDealt = 0,
            realDamage = 0,
            arrowsGui = clone,
            billboardGui = clone2,
            firstDamageTime = os.clock()
        }
        t1[p1] = t2
        v1 = true
    end

    local function displayDPS()
        t2.realDamage += p2

        local elapsed = os.clock() - t2.firstDamageTime

        print("real damage, time, dps: ", t2.realDamage, elapsed, t2.realDamage / elapsed)
    end

    t2.totalDamageDealt += math.floor(p2 + 0.5)
    t2.arrowsGui:Emit(5)
    t2.billboardGui.TextLabel.Text = tostring(t2.totalDamageDealt)
    t2.billboardGui.TextLabel.TextLabel.Text = t2.billboardGui.TextLabel.Text

    if isVehicleDamage then
        if didPopVehicleTires then
            t2.billboardGui.TextLabel.TextColor3 = GunSystemConsts.VEHICLE_TIRE_POP_DAMAGE_DISPLAY_COLOR
        elseif v1 then
            t2.billboardGui.TextLabel.TextColor3 = GunSystemConsts.VEHICLE_DAMAGE_DISPLAY_COLOR
        end

        t2.billboardGui.TextLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
        t2.billboardGui.TextLabel.TextLabel.TextColor3 = Color3.new(0, 0, 0)
        t2.billboardGui.TextLabel.TextLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
    elseif isHeadshot then
        t2.billboardGui.TextLabel.TextColor3 = GunSystemConsts.HEADSHOT_DAMAGE_DISPLAY_COLOR
    elseif isWallbang then
        t2.billboardGui.TextLabel.TextColor3 = GunSystemConsts.WALLBANG_DAMAGE_DISPLAY_COLOR
    else
        t2.billboardGui.TextLabel.TextColor3 = GunSystemConsts.DEFAULT_DAMAGE_DISPLAY_COLOR
    end

    if t2.promise then
        t2.promise:cancel()
        t2.promise = nil
    end

    t2.promise = Promise.delay(1):andThen(function()
        t2.arrowsGui:Destroy()
        t2.billboardGui:Destroy()
        t1[p1] = nil
    end)
end

return DisplayDamage
