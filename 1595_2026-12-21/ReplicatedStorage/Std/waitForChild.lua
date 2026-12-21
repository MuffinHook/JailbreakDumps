local Promise = require(script.Parent.Promise)
local Maid = require(script.Parent.Maid)

local function waitForChild(instance, name, duration)
    local child = instance:FindFirstChild(name)

    if child then
        return Promise.resolve(child)
    end

    local maid = Maid.new()
    local promise = Promise.new(function(resolve, reject)
        maid:GiveTask(instance.ChildAdded:Connect(function(child)
            if child.Name == tostring(name) then
                resolve(child)
            end
        end))

        if duration then
            maid:GivePromise(Promise.delay(duration):andThen(function()
                reject(("[waitForChild] Timeout: no child of `%s` with name `%s`"):format(instance.Name, name))
            end))
        end
    end)

    promise:finally(function()
        maid:Destroy()
    end)

    return promise
end

return waitForChild
