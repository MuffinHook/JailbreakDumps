local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local Maid = require(script.Parent.Maid)
local Signal = require(script.Parent.Signal)
local promiseBoundClass = require(script.promiseBoundClass)
local Binder = {}

Binder.__index = Binder
Binder.ClassName = "Binder"

function Binder.new(p1: string, p2, ...)
    local self = setmetatable({}, Binder)

    self._maid = Maid.new()
    self._tagName = p1 or error("Bad argument 'tagName', expected string")
    self._constructor = p2 or error("Bad argument 'constructor', expected table or function")
    self._instToClass = {}
    self._allClassSet = {}
    self._pendingInstSet = {}
    self._listeners = {}
    self._args = { ... }
    delay(5, function()
        if not self._loaded then
            warn(("Binder %q is not loaded. Call :Start() on it!"):format(self._tagName))
        end
    end)

    return self
end

function Binder.isBinder(self)
    return type(self) == "table" and self.ClassName == "Binder"
end

local function setModelStreamingMode(instance)
    if not RunService:IsClient()
        and instance:IsA("Model")
        and instance.ModelStreamingMode == Enum.ModelStreamingMode.Default then
        instance.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
    end
end

function Binder:Start()
    if self._loaded then
        return
    end

    self._loaded = true

    for _, value in pairs(CollectionService:GetTagged(self._tagName)) do
        if not RunService:IsClient()
            and value:IsA("Model")
            and value.ModelStreamingMode == Enum.ModelStreamingMode.Default then
            value.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
        end

        task.spawn(self._add, self, value)
    end

    self._maid:GiveTask(CollectionService:GetInstanceAddedSignal(self._tagName):Connect(function(inst)
        if not RunService:IsClient()
            and inst:IsA("Model")
            and inst.ModelStreamingMode == Enum.ModelStreamingMode.Default then
            inst.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
        end

        self:_add(inst)
    end))
    self._maid:GiveTask(CollectionService:GetInstanceRemovedSignal(self._tagName):Connect(function(inst)
        self:_remove(inst)
    end))
end

function Binder:GetTag()
    return self._tagName
end

function Binder:GetConstructor()
    return self._constructor
end

function Binder:ObserveInstance(inst, p8)
    self._listeners[inst] = self._listeners[inst] or {}
    self._listeners[inst][p8] = true

    return function()
        if not self._listeners[inst] then
            return
        end

        self._listeners[inst][p8] = nil

        if not next(self._listeners[inst]) then
            self._listeners[inst] = nil
        end
    end
end

function Binder:GetClassAddedSignal()
    if self._classAddedSignal then
        return self._classAddedSignal
    end

    self._classAddedSignal = Signal.new()
    self._maid:GiveTask(self._classAddedSignal)

    return self._classAddedSignal
end

function Binder:GetClassRemovingSignal()
    if self._classRemovingSignal then
        return self._classRemovingSignal
    end

    self._classRemovingSignal = Signal.new()
    self._maid:GiveTask(self._classRemovingSignal)

    return self._classRemovingSignal
end

function Binder:GetAll()
    local all = {}

    for key, _ in pairs(self._allClassSet) do
        all[#all + 1] = key
    end

    return all
end

function Binder:GetAllSet()
    return self._allClassSet
end

function Binder:Bind(inst)
    if RunService:IsClient() then
        warn(("[Binder.Bind] - Bindings '%s' done on the client! Will be disrupted upon server replication! %s"):format(self._tagName, debug.traceback()))
    end

    CollectionService:AddTag(inst, self._tagName)

    return self:Get(inst)
end

function Binder:Unbind(p15)
    assert(typeof(p15) == "Instance", "Bad inst'")

    if RunService:IsClient() then
        warn(("[Binder.Bind] - Unbinding '%s' done on the client! Might be disrupted upon server replication! %s"):format(self._tagName, debug.traceback()))
    end

    CollectionService:RemoveTag(p15, self._tagName)
end

function Binder:BindClient(inst)
    if not RunService:IsClient() then
        warn(("[Binder.BindClient] - Bindings '%s' done on the server! Will be replicated!"):format(self._tagName))
    end

    CollectionService:AddTag(inst, self._tagName)

    return self:Get(inst)
end

function Binder:UnbindClient(inst)
    assert(typeof(inst) == "Instance", "Bad inst")
    CollectionService:RemoveTag(inst, self._tagName)
end

function Binder:Get(inst)
    assert(typeof(inst) == "Instance", "Argument 'inst' is not an Instance")

    return self._instToClass[inst]
end

function Binder.Promise(p19, inst)
    assert(typeof(inst) == "Instance", "Argument 'inst' is not an Instance")

    return promiseBoundClass(p19, inst)
end

function Binder:_add(inst)
    assert(typeof(inst) == "Instance", "Argument 'inst' is not an Instance")

    if self._instToClass[inst] then
        return
    end

    if self._pendingInstSet[inst] == true then
        warn("[Binder._add] - Reentered add. Still loading, probably caused by error in constructor.")

        return
    end

    self._pendingInstSet[inst] = true

    local class = if type(self._constructor) == "function" then self._constructor(inst, unpack(self._args)) elseif self._constructor.Create then self._constructor:Create(inst, unpack(self._args)) else self._constructor.new(inst, unpack(self._args))

    if self._pendingInstSet[inst] ~= true then
        local FullName = inst:GetFullName()
        local v1 = type(self._constructor) == "table" and self._constructor.ClassName or self._constructor

        warn(("[Binder._add] - Failed to load instance %q of %q, removed while loading!"):format(FullName, (tostring(v1))))

        return
    end

    self._pendingInstSet[inst] = nil

    if type(class) ~= "table" or type(class.Destroy) ~= "function" then
        warn(("[Binder._add] - Bad class constructed for tag %q"):format(self._tagName))

        return
    end

    assert(self._instToClass[inst] == nil, "Overwrote")
    self._allClassSet[class] = true
    self._instToClass[inst] = class

    local listener = self._listeners[inst]

    if listener then
        for key, _ in pairs(listener) do
            task.spawn(key, class)
        end
    end

    if self._classAddedSignal then
        self._classAddedSignal:Fire(class, inst)
    end
end

function Binder:_remove(inst)
    self._pendingInstSet[inst] = nil

    local class = self._instToClass[inst]

    if class == nil then
        return
    end

    if self._classRemovingSignal then
        self._classRemovingSignal:Fire(class, inst)
    end

    self._instToClass[inst] = nil
    self._allClassSet[class] = nil

    local listener = self._listeners[inst]

    if listener then
        for key, _ in pairs(listener) do
            task.spawn(key, nil)
        end
    end

    if class.Destroy then
        class:Destroy()
    else
        warn(("[Binder._remove] - Class %q no longer has destroy, something destroyed it!"):format((tostring(self._tagName))))
    end
end

function Binder:Destroy()
    local inst, value = next(self._instToClass)

    while value ~= nil do
        self:_remove(inst)
        assert(self._instToClass[inst] == nil, "Failed to remove")
        inst, value = next(self._instToClass)
    end

    self._maid:DoCleaning()
end

return Binder
