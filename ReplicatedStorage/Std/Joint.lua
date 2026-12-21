local cframe = CFrame.new(0, 0, 0)
local toObjectSpace = cframe.toObjectSpace

local function Custom(p1: string, part0, part1, c0: CFrame, c1: CFrame)
    local joint = Instance.new(p1)

    joint.Part0 = part0
    joint.Part1 = part1
    joint.C0 = c0
    joint.C1 = c1
    joint.Parent = part0

    return joint
end

local function CustomWeld(part0, part1, c0: CFrame, c1: CFrame)
    local Weld = Instance.new("Weld")

    Weld.Part0 = part0
    Weld.Part1 = part1
    Weld.C0 = c0
    Weld.C1 = c1
    Weld.Parent = part0

    return Weld
end

local function CustomMotor(part0, part1, c0: CFrame, c1: CFrame)
    local Motor = Instance.new("Motor")

    Motor.Part0 = part0
    Motor.Part1 = part1
    Motor.C0 = c0
    Motor.C1 = c1
    Motor.Parent = part0

    return Motor
end

local function CustomMotor6D(part0, part1, c0: CFrame, c1: CFrame)
    local Motor6D = Instance.new("Motor6D")

    Motor6D.Part0 = part0
    Motor6D.Part1 = part1
    Motor6D.C0 = c0
    Motor6D.C1 = c1
    Motor6D.Parent = part0

    return Motor6D
end

local function BlankWeld(part0, part1)
    local Weld = Instance.new("Weld")

    Weld.Part0 = part0
    Weld.Part1 = part1
    Weld.C0 = cframe
    Weld.C1 = cframe
    Weld.Parent = part0

    return Weld
end

local function BlankMotor(part0, part1)
    local Motor = Instance.new("Motor")

    Motor.Part0 = part0
    Motor.Part1 = part1
    Motor.C0 = cframe
    Motor.C1 = cframe
    Motor.Parent = part0

    return Motor
end

local function BlankMotor6D(part0, part1)
    local Motor6D = Instance.new("Motor6D")

    Motor6D.Part0 = part0
    Motor6D.Part1 = part1
    Motor6D.C0 = cframe
    Motor6D.C1 = cframe
    Motor6D.Parent = part0

    return Motor6D
end

local function Weld(part0, part1)
    local c0 = toObjectSpace(part0.CFrame, part1.CFrame)
    local Weld = Instance.new("Weld")

    Weld.Part0 = part0
    Weld.Part1 = part1
    Weld.C0 = c0
    Weld.C1 = cframe
    Weld.Parent = part0

    return Weld
end

local function Motor(part0, part1)
    local c0 = toObjectSpace(part0.CFrame, part1.CFrame)
    local Motor = Instance.new("Motor")

    Motor.Part0 = part0
    Motor.Part1 = part1
    Motor.C0 = c0
    Motor.C1 = cframe
    Motor.Parent = part0

    return Motor
end

local function Motor6D(part0, part1)
    local c0 = toObjectSpace(part0.CFrame, part1.CFrame)
    local Motor6D = Instance.new("Motor6D")

    Motor6D.Part0 = part0
    Motor6D.Part1 = part1
    Motor6D.C0 = c0
    Motor6D.C1 = cframe
    Motor6D.Parent = part0

    return Motor6D
end

local function WeldAllTo(parent, part1, p2: boolean?)
    local t1 = {}

    for _, child in next, parent:GetChildren() do
        if not p2 then
            for _, value in next, WeldAllTo(child, part1, p2) do
                table.insert(t1, value)
            end
        end

        if child:IsA("BasePart") and child ~= part1 then
            local c0 = toObjectSpace(child.CFrame, part1.CFrame)
            local Weld = Instance.new("Weld")

            Weld.Part0 = child
            Weld.Part1 = part1
            Weld.C0 = c0
            Weld.C1 = cframe
            Weld.Parent = child
            table.insert(t1, Weld)
            child.Anchored = false
        end
    end

    part1.Anchored = false

    return t1
end

return {
    CustomWeld = CustomWeld,
    CustomMotor = CustomMotor,
    CustomMotor6D = CustomMotor6D,
    BlankWeld = BlankWeld,
    BlankMotor = BlankMotor,
    BlankMotor6D = BlankMotor6D,
    Weld = Weld,
    Motor = Motor,
    Motor6D = Motor6D,
    WeldAllTo = WeldAllTo
}
