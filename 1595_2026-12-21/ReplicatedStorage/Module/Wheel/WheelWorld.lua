local function GetMass(parent)
    local total = 0

    for _, child in next, parent:GetChildren() do
        if child:IsA("BasePart") then
            total += child:GetMass()
        end

        total += GetMass(child)
    end

    return total
end

local WheelWorld = {}

WheelWorld.__index = WheelWorld

function WheelWorld.new()
    local self = setmetatable({}, WheelWorld)

    self.Model = nil
    self.Wheels = {}

    return self
end

function WheelWorld:SetModel(model)
    self.Model = model
end

function WheelWorld:AddWheel(wheel)
    assert(wheel)
    table.insert(self.Wheels, wheel)
    self:Calculate()
end

function WheelWorld:GetEffWheelCount()
    local total = 0

    for _, wheel in ipairs(self.Wheels) do
        if wheel._applyForces then
            total += 1
        end
    end

    return total
end

function WheelWorld:Calculate()
    local mass = if self.Model ~= nil then GetMass(self.Model) else 0
    local effectiveMass = mass * (1 / self:GetEffWheelCount())

    for i = 1, #self.Wheels do
        self.Wheels[i].EffectiveMass = effectiveMass
        self.Wheels[i].IgnoreModel = self.Model
    end

    self.Mass = mass
end

function WheelWorld:Destroy()
    for i = 1, #self.Wheels do
        self.Wheels[i]:Destroy()
    end

    self.Wheels = {}
end

return WheelWorld
