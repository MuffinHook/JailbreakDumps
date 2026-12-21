local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local StreamingHelperUtils = {}

function StreamingHelperUtils.yieldForAllValuesPopulated(allValuesPopulated)
    local thread = coroutine.running()

    for _, descendant in allValuesPopulated:GetDescendants() do
        if descendant:IsA("ValueBase") and descendant.Value == nil then
            local connection
            local v1 = task.delay(5, function()
                connection:Disconnect()
                connection = nil
                warn("[StreamingHelperUtils] Timed out waiting for value to populate: ", descendant:GetFullName())
                task.spawn(thread)
            end)

            connection = descendant.Changed:Connect(function()
                if descendant.Value ~= nil then
                    connection:Disconnect()
                    connection = nil
                    task.cancel(v1)
                    v1 = nil
                    task.spawn(thread)
                end
            end)
            coroutine.yield()
        end
    end
end

function StreamingHelperUtils.yieldForObjValuePopulated(child)
    local thread = coroutine.running()

    if child.Value == nil then
        local connection

        connection = child.Changed:Connect(function()
            if child.Value ~= nil then
                connection:Disconnect()
                connection = nil
                task.spawn(thread)
            end
        end)
        coroutine.yield()
    end
end

function StreamingHelperUtils.createTableFromObjectValuesAndListen(objectValues, t1)
    assert(typeof(objectValues) == "Instance" and objectValues:IsA("Folder"), "Invalid objectValues passed")

    if not t1 then
        t1 = {}
    end

    local maid = Maid.new()

    local function recursiveHelper(parent, p2)
        local function processObject(child)
            local Name = child.Name
            local num = Name

            if child:GetAttribute("_TypeOfName") == "number" then
                num = tonumber(Name)
            end

            if child:IsA("Folder") then
                local t2 = p2[num]

                if not t2 then
                    t2 = {}
                    p2[num] = t2
                end

                recursiveHelper(child, t2)
            else
                p2[num] = child.Value
                maid:GiveTask(child.Changed:Connect(function()
                    p2[num] = child.Value
                end))
            end
        end

        for _, child in parent:GetChildren() do
            processObject(child)
        end

        maid:GiveTask(parent.ChildAdded:Connect(function(child)
            processObject(child)
        end))
    end

    recursiveHelper(objectValues, t1)

    return t1, maid
end

return StreamingHelperUtils
