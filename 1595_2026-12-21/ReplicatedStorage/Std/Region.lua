local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Std.Signal)
local RegionUtils = require(script.RegionUtils)
local Region = {}

Region.__index = Region

function Region.new(condition)
    assert(condition)

    local self = setmetatable({}, Region)

    self.Prisms = {}
    self.ListObj = {}
    self.MapObj = {}
    self.Condition = condition
    self.OnObjAdded = Signal.new()
    self.OnObjRemoved = Signal.new()

    return self
end

function Region:AddPrism(prism)
    assert(prism)
    table.insert(self.Prisms, prism)

    return function()
        local index = table.find(self.Prisms, prism)

        return table.remove(self.Prisms, index)
    end
end

function Region:AddPart(part)
    return self:AddPrism(RegionUtils.getPrism(part.CFrame, part.Size))
end

function Region:CastPoint(p4)
    local Prisms = self.Prisms

    for i = 1, #Prisms do
        if RegionUtils.CastPoint(Prisms[i], p4) then
            return true
        end
    end

    return false
end

function Region:GetObjCount()
    return #self.ListObj
end

function Region:HasObj(obj)
    return self.MapObj[obj] == true
end

function Region:GetObjList()
    return self.ListObj
end

function Region:Update(list)
    local ListObj = self.ListObj
    local MapObj = self.MapObj
    local Condition = self.Condition
    local seen = {}

    for i = 1, #list do
        local obj = list[i]

        seen[obj] = true

        local v1 = Condition(self, obj)

        if v1 and MapObj[obj] == nil then
            MapObj[obj] = true
            table.insert(ListObj, obj)
            self.OnObjAdded:Fire(obj)
        elseif not v1 and MapObj[obj] ~= nil then
            MapObj[obj] = nil

            for j = #ListObj, 1, -1 do
                if ListObj[j] == obj then
                    table.remove(ListObj, j)
                end
            end

            self.OnObjRemoved:Fire(obj)
        end
    end

    for i = #ListObj, 1, -1 do
        local obj = ListObj[i]

        if seen[obj] == nil then
            table.remove(ListObj, i)
            MapObj[obj] = nil
            self.OnObjRemoved:Fire(obj)
        end
    end
end

function Region:Destroy()
    local ListObj = self.ListObj

    for i = 1, #ListObj do
        local obj = ListObj[i]

        self.OnObjRemoved:Fire(obj)
    end

    self.ListObj = nil
    self.MapObj = nil
    self.OnObjAdded:Destroy()
    self.OnObjAdded = nil
    self.OnObjRemoved:Destroy()
    self.OnObjRemoved = nil
end

return Region
