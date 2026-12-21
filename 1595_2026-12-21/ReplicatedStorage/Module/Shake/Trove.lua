local proxy = newproxy()
local proxy2 = newproxy()
local RunService = game:GetService("RunService")

local function GetObjectCleanupFunction(p1, p2)
    local v1 = typeof(p1)

    if v1 == "function" then
        return proxy
    end

    if v1 == "thread" then
        return proxy2
    end

    if p2 then
        return p2
    end

    if v1 == "Instance" then
        return "Destroy"
    end

    if v1 == "RBXScriptConnection" then
        return "Disconnect"
    end

    if v1 == "table" then
        if typeof(p1.Destroy) == "function" then
            return "Destroy"
        end

        if typeof(p1.Disconnect) == "function" then
            return "Disconnect"
        end
    end

    error("Failed to get cleanup function for object " .. v1 .. ": " .. tostring(p1))
end

local Trove = {}

Trove.__index = Trove

function Trove.new()
    local self = setmetatable({}, Trove)

    self._objects = {}

    return self
end

function Trove:Extend()
    return self:Construct(Trove)
end

function Trove:Clone(p5)
    return self:Add(p5:Clone())
end

function Trove:Construct(p7, ...)
    local v2 = type(p7)
    local v3 = if v2 == "table" then p7.new(...) elseif v2 == "function" then p7(...) else nil

    return self:Add(v3)
end

function Trove:Connect(p9, callback)
    return self:Add(p9:Connect(callback))
end

function Trove:BindToRenderStep(name: string, priority: number, p11: (...any) -> ...any)
    RunService:BindToRenderStep(name, priority, p11)
    self:Add(function()
        RunService:UnbindFromRenderStep(name)
    end)
end

function Trove:Add(p13, p14: string?)
    local ObjectCleanupFunction = GetObjectCleanupFunction(p13, p14)

    table.insert(self._objects, { p13, ObjectCleanupFunction })

    return p13
end

function Trove:Remove(p16)
    local _objects = self._objects

    for i, object in ipairs(_objects) do
        if object[1] == p16 then
            local numObjects = #_objects

            _objects[i] = _objects[numObjects]
            _objects[numObjects] = nil
            self:_cleanupObject(object[1], object[2])

            return true
        end
    end

    return false
end

function Trove:Clean()
    for _, object in ipairs(self._objects) do
        self:_cleanupObject(object[1], object[2])
    end

    local _objects = self._objects

    table.clear(_objects)
end

function Trove._cleanupObject(self, p19, p20)
    if p20 == proxy then
        p19()
    elseif p20 == proxy2 then
        coroutine.close(p19)
    else
        p19[p20](p19)
    end
end

function Trove:AttachToInstance(instance)
    assert(instance:IsDescendantOf(game), "Instance is not a descendant of the game hierarchy")

    return self:Connect(instance.AncestryChanged, function(_, p23)
        if not p23 then
            self:Destroy()
        end
    end)
end

function Trove:Destroy()
    self:Clean()
end

return Trove
