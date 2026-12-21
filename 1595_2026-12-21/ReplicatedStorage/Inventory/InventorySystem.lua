local ReplicatedStorage = game:GetService("ReplicatedStorage")
local InventoryItemSystem = require(script.Parent.InventoryItemSystem)
local waitForChild = require(ReplicatedStorage.Std.waitForChild)
local Promise = require(ReplicatedStorage.Std.Promise)
local Maid = require(ReplicatedStorage.Std.Maid)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local BinderUtils = require(ReplicatedStorage.Std.Binder.BinderUtils)
local InventoryConsts = require(script.Parent.InventoryConsts)
local InventoryBinder = require(script.Parent.InventoryBinder)
local InventorySystem = {}

function InventorySystem.init()
    InventoryBinder:Start()
    InventoryItemSystem.init()
end

function InventorySystem.getFor(instance)
    local currentInventoryValue = instance:FindFirstChild(InventoryConsts.CURRENT_INVENTORY_VALUE_NAME)

    if currentInventoryValue and currentInventoryValue.Value then
        return InventoryBinder:Get(currentInventoryValue.Value)
    end
end

function InventorySystem.promiseFor(p1)
    return waitForChild(p1, InventoryConsts.CURRENT_INVENTORY_VALUE_NAME):andThen(function(p2)
        local maid = Maid.new()
        local promise = Promise.new(function(resolve, reject)
            maid:GiveTask(RxInstanceUtils.observeProperty(p2, "Value", function(p3)
                if p3 then
                    resolve(BinderUtils.promiseBoundClass(InventoryBinder, p3))
                else
                    reject()
                end
            end))
        end)

        promise:finally(function()
            maid:Destroy()
        end)

        return promise
    end)
end

return InventorySystem
