local Maid = {}

Maid.ClassName = "Maid"

function Maid.new()
    return (setmetatable({
        _tasks = {}
    }, Maid))
end

local function validateTask(p1)
    if typeof(p1) == "RBXScriptSignal" then
        error("Task cannot be a RBXScriptSignal, did you mean RBXScriptConnection?", 2)
    end

    if type(p1) == "table" and not p1.Destroy then
        error("[Maid.GiveTask] - Gave table task without .Destroy\n\n", 2)
    end
end

function Maid._doTask(self, _task)
    if typeof(_task) == "function" then
        _task()
    elseif typeof(_task) == "RBXScriptConnection" then
        _task:Disconnect()
    elseif typeof(_task) == "thread" then
        task.cancel(_task)
    elseif _task.Destroy then
        _task:Destroy()
    else
        warn("[Maid.DoCleaning] - Unable to clean task of type", (typeof(_task)))
    end
end

function Maid.isMaid(self)
    return type(self) == "table" and self.ClassName == "Maid"
end

function Maid.__index(self, key)
    if Maid[key] then
        return Maid[key]
    end

    return self._tasks[key]
end

function Maid.__newindex(self, key, value)
    if Maid[key] ~= nil then
        error(("'%s' is reserved"):format((tostring(key))), 2)
    end

    local _tasks = self._tasks
    local task: string = _tasks[key]

    if value then
        if typeof(value) == "RBXScriptSignal" then
            error("Task cannot be a RBXScriptSignal, did you mean RBXScriptConnection?", 2)
        end

        if type(value) == "table" and not value.Destroy then
            error("[Maid.GiveTask] - Gave table task without .Destroy\n\n", 2)
        end
    end

    _tasks[key] = value

    if task then
        self:_doTask(task)
    end
end

function Maid.GiveTask(self, p7)
    if not p7 then
        error("Task cannot be false or nil", 2)
    end

    if typeof(p7) == "RBXScriptSignal" then
        error("Task cannot be a RBXScriptSignal, did you mean RBXScriptConnection?", 2)
    end

    if type(p7) == "table" and not p7.Destroy then
        error("[Maid.GiveTask] - Gave table task without .Destroy\n\n", 2)
    end

    local v1 = #self._tasks + 1

    self[v1] = p7

    return v1
end

function Maid.GivePromise(self, p9)
    local mt = getmetatable(p9)

    if p9:getStatus() ~= mt.Status.Started then
        return p9
    end

    local v2 = self:GiveTask(function()
        p9:cancel()
    end)

    p9:finally(function()
        self[v2] = nil
    end)

    return p9
end

function Maid.DoCleaning(self)
    local _tasks = self._tasks

    for key, task in pairs(_tasks) do
        if typeof(task) == "RBXScriptConnection" or typeof(task) == "thread" then
            _tasks[key] = nil
            self:_doTask(task)
        end
    end

    local key, value = next(_tasks)

    while value ~= nil do
        _tasks[key] = nil
        self:_doTask(value)
        key, value = next(_tasks)
    end
end

Maid.Destroy = Maid.DoCleaning

return Maid
