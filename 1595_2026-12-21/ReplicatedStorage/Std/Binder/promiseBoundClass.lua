local Promise = require(script.Parent.Parent.Promise)
local Maid = require(script.Parent.Parent.Maid)

return function(binder, instance)
    local traceback = debug.traceback()
    local v1 = binder:Get(instance)

    if v1 then
        return Promise.resolve(v1)
    end

    local maid = Maid.new()
    local promise = Promise.defer(function(resolve)
        local v2 = binder:Get(instance)

        if v2 then
            resolve(v2)
        else
            maid:GiveTask(binder:ObserveInstance(instance, function(p1)
                resolve(p1)
            end))
        end
    end)

    promise:finally(function()
        maid:Destroy()
    end)
    task.delay(5, function()
        if promise:getStatus() == Promise.Status.Started then
            warn(("[promiseBoundClass] - Infinite yield possible on %q for binder %q\n"):format(instance:GetFullName(), binder:GetTag()))
            warn(traceback)
        end
    end)

    return promise
end
