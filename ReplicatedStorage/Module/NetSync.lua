local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Std.Signal)
local CollectionService = game:GetService("CollectionService")
local v1

local function GetById(id)
    for i = #v1, 1, -1 do
        if v1[i].Id == id then
            return i
        end
    end

    return false
end

local signals = {}

signals.InstAddedSignal = Signal.new()
signals.InstRemovedSignal = Signal.new()
signals.AddedSignal = Signal.new()
signals.RemovedSignal = Signal.new()
signals.UpdatedSignal = Signal.new()

local Event, em

local function NetSyncReplicateSingle(p1)
    local v2 = p1
    local Id = v2.Id
    local v3 = v1
    local v4 = false

    for i = #v3, 1, -1 do
        if v1[i].Id == Id then
            v4 = i
            break
        end
    end

    if v4 then
        v2 = v1[v4]

        for key, value in next, p1 do
            if key ~= "Id" and key ~= "Inst" and key ~= "Tagged" then
                v2[key] = value
            end
        end

        signals.UpdatedSignal:Fire(v2)
    else
        v2.Inst = nil
        table.insert(v1, v2)
        signals.AddedSignal:Fire(v2)
    end

    if v2.Tagged then
        local tag = ("NetSync_%d"):format(v2.Id)

        if not v2.InstanceAddedSignal then
            v2.InstanceAddedSignal = CollectionService:GetInstanceAddedSignal(tag)

            local function InstanceAdded(inst)
                v2.Inst = inst
                signals.InstAddedSignal:Fire(v2)
            end

            v2.InstanceAddedSignal:Connect(InstanceAdded)

            for _, inst in next, CollectionService:GetTagged(tag) do
                v2.Inst = inst
                signals.InstAddedSignal:Fire(v2)
            end
        end

        if not v2.InstanceRemovedSignal then
            v2.InstanceRemovedSignal = CollectionService:GetInstanceRemovedSignal(tag)
            v2.InstanceRemovedSignal:Connect(function()
                signals.InstRemovedSignal:Fire(v2)
            end)
        end
    end
end

local function NetSyncReplicateDestroy(p2)
    assert(v1)

    local v5 = v1
    local v6 = false

    for i = #v5, 1, -1 do
        if v1[i].Id == p2 then
            v6 = i
            break
        end
    end

    local v7 = assert(v6)
    local v8 = table.remove(v1, v7)

    signals.RemovedSignal:Fire(v8)

    return false
end

local function NetSyncReplicateAll(list)
    for i = 1, #list do
        NetSyncReplicateSingle(list[i])
    end
end

return {
    Init = function(p3)
        v1 = {}

        local Event2 = p3.Event
        local em2 = p3.em

        Event = Event2
        em = em2
        em.cp0mop4s = NetSyncReplicateSingle
        em.k3ta6b1v = NetSyncReplicateDestroy
        em.v3v3v2df = NetSyncReplicateAll
    end,
    Signals = signals
}
