local Promise = require(script.Parent.Promise)
local Maid = require(script.Parent.Maid)
local waitForChild = require(script.Parent.waitForChild)
local RxInstanceUtils = {}

RxInstanceUtils.waitForChild = waitForChild

local function v1()
    return true
end

function RxInstanceUtils.waitForProperty(instance, property: string, p2: ((...any) -> ...any)?)
    if p2 == nil then
        p2 = v1
    end

    local v2 = p2

    return Promise.new(function(resolve, _, onCancel)
        if instance[property] and v2(instance[property]) then
            resolve(instance[property])
        else
            local connection

            connection = instance:GetPropertyChangedSignal(property):Connect(function()
                if instance[property] and v2(instance[property]) then
                    connection:Disconnect()
                    connection = nil
                    resolve(instance[property])
                end
            end)
            onCancel(function()
                connection:Disconnect()
                connection = nil
            end)
        end
    end)
end

function RxInstanceUtils.observeProperty(instance, property, callback)
    local maid = Maid.new()

    maid._property = Maid.new()
    callback(instance[property], maid._property)
    maid:GiveTask(instance:GetPropertyChangedSignal(property):Connect(function()
        maid._property:DoCleaning()
        callback(instance[property], maid._property)
    end))

    return maid
end

function RxInstanceUtils.observeAttribute(instance, attribute, callback)
    local maid = Maid.new()

    maid._property = Maid.new()
    callback(instance:GetAttribute(attribute), maid._property)
    maid:GiveTask(instance:GetAttributeChangedSignal(attribute):Connect(function()
        maid._property:DoCleaning()
        callback(instance:GetAttribute(attribute), maid._property)
    end))

    return maid
end

function RxInstanceUtils.observeChildren(parent, callback: (...any) -> ...any)
    local maid = Maid.new()

    local function handleChildAdded(child)
        assert(maid[child] == nil)

        local childMaid = Maid.new()

        maid[child] = childMaid
        callback(child, childMaid)
    end

    for _, child in ipairs(parent:GetChildren()) do
        assert(maid[child] == nil)

        local childMaid = Maid.new()

        maid[child] = childMaid
        callback(child, childMaid)
    end

    maid:GiveTask(parent.ChildAdded:Connect(handleChildAdded))
    maid:GiveTask(parent.ChildRemoved:Connect(function(child)
        maid[child] = nil
    end))

    return maid
end

function RxInstanceUtils.observeChildrenNamed(parent, name: string, callback: (...any) -> ...any)
    local maid = Maid.new()

    local function handleChildAdded(child)
        if child.Name ~= name then
            return
        end

        assert(maid[child] == nil)

        local childMaid = Maid.new()

        maid[child] = childMaid
        callback(child, childMaid)
    end

    for _, child in ipairs(parent:GetChildren()) do
        if child.Name == name then
            assert(maid[child] == nil)

            local childMaid = Maid.new()

            maid[child] = childMaid
            callback(child, childMaid)
        end
    end

    maid:GiveTask(parent.ChildAdded:Connect(handleChildAdded))
    maid:GiveTask(parent.ChildRemoved:Connect(function(child)
        maid[child] = nil
    end))

    return maid
end

function RxInstanceUtils.observeOneChildNamed(instance, name: string, callback: (...any) -> ...any)
    local maid = Maid.new()

    local function handleChildAdded(child)
        assert(maid[child] == nil)

        local childMaid = Maid.new()

        maid[child] = childMaid
        callback(child, childMaid)
    end

    local hookAdded, hookRemoved

    local function check()
        local child = instance:FindFirstChild(name)

        if child then
            assert(maid[child] == nil)

            local childMaid = Maid.new()

            maid[child] = childMaid
            callback(child, childMaid)
            hookRemoved()
        else
            hookAdded()
        end
    end

    function hookAdded()
        maid.childAdded = instance.ChildAdded:Connect(function(p4)
            if p4.Name == name then
                maid.childAdded = nil

                local child = instance:FindFirstChild(name)

                if child then
                    assert(maid[child] == nil)

                    local childMaid = Maid.new()

                    maid[child] = childMaid
                    callback(child, childMaid)
                    hookRemoved()
                else
                    hookAdded()
                end
            end
        end)
    end

    function hookRemoved()
        maid.childRemoved = instance.ChildRemoved:Connect(function(p5)
            if maid[p5] then
                maid[p5] = nil
                maid.childRemoved = nil

                local child = instance:FindFirstChild(name)

                if child then
                    assert(maid[child] == nil)

                    local childMaid = Maid.new()

                    maid[child] = childMaid
                    callback(child, childMaid)
                    hookRemoved()
                else
                    hookAdded()
                end
            end
        end)
    end

    local child = instance:FindFirstChild(name)

    if child then
        assert(maid[child] == nil)

        local childMaid = Maid.new()

        maid[child] = childMaid
        callback(child, childMaid)
        hookRemoved()
    else
        hookAdded()
    end

    return maid
end

function RxInstanceUtils.observeDescendants(instance, callback: (...any) -> ...any)
    local maid = Maid.new()

    local function handleDescendantAdded(descendant)
        assert(maid[descendant] == nil)

        local descendantMaid = Maid.new()

        maid[descendant] = descendantMaid
        callback(descendant, descendantMaid)
    end

    for _, descendant in ipairs(instance:GetDescendants()) do
        assert(maid[descendant] == nil)

        local descendantMaid = Maid.new()

        maid[descendant] = descendantMaid
        callback(descendant, descendantMaid)
    end

    maid:GiveTask(instance.DescendantAdded:Connect(handleDescendantAdded))
    maid:GiveTask(instance.DescendantRemoving:Connect(function(descendant)
        if maid[descendant] then
            maid[descendant] = nil
        end
    end))

    return maid
end

function RxInstanceUtils.waitForAttribute(instance, attribute: string)
    return Promise.new(function(resolve, _, onCancel)
        local Attribute = instance:GetAttribute(attribute)

        if Attribute ~= nil then
            resolve(Attribute)
        else
            local connection

            if not onCancel(function()
                if connection then
                    connection:Disconnect()
                    connection = nil
                end
            end) then
                connection = instance:GetAttributeChangedSignal(attribute):Connect(function()
                    Attribute = instance:GetAttribute(attribute)

                    if Attribute ~= nil then
                        resolve(Attribute)
                    end
                end)
            end
        end
    end)
end

function RxInstanceUtils.yieldForProperty(instance, property: string)
    if instance[property] then
        return
    end

    local thread = coroutine.running()
    local maid = Maid.new()

    maid:GiveTask(instance:GetPropertyChangedSignal(property):Connect(function()
        if instance[property] then
            maid:DoCleaning()
            task.spawn(thread)
        end
    end))

    local traceback = debug.traceback("[yieldForProperty] Timeout on " .. instance:GetFullName() .. "." .. property, 2)

    maid:GiveTask(task.delay(5, function()
        warn(traceback)
        task.defer(maid.DoCleaning, maid)
    end))
    coroutine.yield()
end

return RxInstanceUtils
