local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StreamingHelperUtils = require(ReplicatedStorage.App.StreamingHelperUtils)
local Binder = require(ReplicatedStorage.Std.Binder)
local BaseObject = require(ReplicatedStorage.Std.BaseObject)
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local VehicleState = {}

VehicleState.__index = VehicleState
setmetatable(VehicleState, BaseObject)

function VehicleState.new(p1)
    local self = BaseObject.new(p1)

    setmetatable(self, VehicleState)

    local n1 = 0
    local v1

    local function update()
        local v3 = n1 + 1

        n1 = v3

        if v1 then
            task.cancel(v1)
            v1 = nil
        end

        v1 = task.delay(0.1, function()
            if v3 ~= n1 then
                return
            end

            StreamingHelperUtils.yieldForAllValuesPopulated(p1)

            if v3 == n1 then
                self.packet = TableUtils.createTableFromObjectValues(p1)
            end
        end)
    end

    self.maid:GiveTask(p1.DescendantAdded:Connect(function(descendant)
        if descendant:IsA("ValueBase") then
            local v4 = n1 + 1

            n1 = v4

            if v1 then
                task.cancel(v1)
                v1 = nil
            end

            v1 = task.delay(0.1, function()
                if v4 ~= n1 then
                    return
                end

                StreamingHelperUtils.yieldForAllValuesPopulated(p1)

                if v4 == n1 then
                    self.packet = TableUtils.createTableFromObjectValues(p1)
                end
            end)
        end
    end))

    local v2 = n1 + 1

    n1 = v2

    if v1 then
        task.cancel(v1)
        v1 = nil
    end

    v1 = task.delay(0.1, function()
        if v2 ~= n1 then
            return
        end

        StreamingHelperUtils.yieldForAllValuesPopulated(p1)

        if v2 == n1 then
            self.packet = TableUtils.createTableFromObjectValues(p1)
        end
    end)

    return self
end

return Binder.new("VehicleState", VehicleState)
