local LocalPlayer = game:GetService("Players").LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Region = require(ReplicatedStorage.Std.Region)
local Promise = require(ReplicatedStorage.Std.Promise)
local RegionUtils = require(ReplicatedStorage.Std.Region.RegionUtils)
local BinderUtils = require(ReplicatedStorage.Std.Binder.BinderUtils)
local DoorBinder = require(ReplicatedStorage.Door2.DoorBinder)
local DoorUtils = require(ReplicatedStorage.Door2.DoorUtils)
local Audio = require(ReplicatedStorage.Std.Audio)
local Interval = require(ReplicatedStorage.Std.Interval)
local TrappedTrapUtils = {}

function TrappedTrapUtils.setup(p1, p2, remote)
    local doorName = p2.doorName or "FakeDoor"
    local spikesName = p2.spikesName or "Spikes"
    local referenceName = p2.referenceName or "Shelving"
    local regionName = p2.regionName or "Region"
    local offsetCf = p2.offsetCf
    local spikeSizeMin = p2.spikeSizeMin
    local spikeSizeMax = p2.spikeSizeMax
    local damageAmount = p2.damageAmount
    local audioId = p2.audioId
    local doorCloseDelay = p2.doorCloseDelay or 1
    local v1
    local child = p1._obj:WaitForChild(doorName)

    v1 = BinderUtils.promiseBoundClass(DoorBinder, child):tap(function(p3)
        local child = p1._obj:FindFirstChild(spikesName)
        local child2 = p1._obj:FindFirstChild(referenceName)

        p3:SetUpdateCallback(function(_, alpha)
            local z = spikeSizeMin * (1 - alpha) + spikeSizeMax * alpha

            child.Size = Vector3.new(child.Size.X, child.Size.Y, z)
            child.CFrame = child2.CFrame * offsetCf * CFrame.new(0, 0, -z * 0.5)
        end)
    end):andThen(function()
        v1 = nil
    end)
    p1._maid:GiveTask(function()
        if v1 then
            v1:cancel()
            v1 = nil
        end
    end)

    local region = Region.new(RegionUtils.ConditionPlayer)
    local child2 = p1._obj:FindFirstChild(regionName)
    local t1 = {}

    local function updatePrism()
        t1.c = child2.CFrame
        t1.s = child2.Size
    end

    t1.c = child2.CFrame
    t1.s = child2.Size
    region:AddPrism(t1)
    p1._maid:GiveTask(region)
    p1._maid:GiveTask(region.OnObjAdded:Connect(function()
        if not DoorUtils.getOpen(child) then
            -- decoded: "l5as3lze"
            remote:FireServer(
                "l" .. ("ib5h"):sub(3, 3):reverse() .. "" .. "" .. ("j3saq8v0"):sub(3, 4):reverse() .. "" .. "" .. ("gn3duo"):sub(3, 3):reverse():reverse():reverse() .. "" .. "" .. ("zxfjlyfb"):sub(5, 5):reverse():reverse():reverse():reverse():reverse() .. "" .. "ze",
                damageAmount,
                "Spikes"
            )
            DoorUtils.setOpen(child, true)
            Promise.delay(doorCloseDelay):andThen(function()
                DoorUtils.setOpen(child, false)
            end)
            Audio.ObjectLocal(child.PrimaryPart, audioId, {
                Volume = 0.5,
                RollOffMaxDistance = 64
            })
        end
    end))
    p1._maid:GiveTask(Interval.every(0.2):Connect(function()
        t1.c = child2.CFrame
        t1.s = child2.Size
        region:Update({ LocalPlayer })
    end))
end

return TrappedTrapUtils
