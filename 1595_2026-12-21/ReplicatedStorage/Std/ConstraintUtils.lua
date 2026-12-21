local ConstraintUtils = {}

function ConstraintUtils.customWeld(part0, part1, c0: CFrame?, c1: CFrame?)
    local Weld = Instance.new("Weld")

    Weld.Name = ("%s->%s"):format(part0.Name, part1.Name)
    Weld.Part0 = part0
    Weld.Part1 = part1

    if c0 then
        Weld.C0 = c0
    end

    if c1 then
        Weld.C1 = c1
    end

    Weld.Parent = part0

    return Weld
end

function ConstraintUtils.blankWeld(part0, part1)
    return ConstraintUtils.customWeld(part0, part1, nil, nil)
end

function ConstraintUtils.weld(part0, primaryPart)
    return ConstraintUtils.customWeld(part0, primaryPart, part0.CFrame:ToObjectSpace(primaryPart.CFrame), nil)
end

function ConstraintUtils.weldModel(model, p1: boolean?)
    local PrimaryPart = model.PrimaryPart

    if PrimaryPart == nil then
        error("Missing `PrimaryPart` of root model.")
    end

    for _, child in ipairs(model:GetChildren()) do
        if child:IsA("BasePart") then
            if child ~= PrimaryPart then
                ConstraintUtils.weld(child, PrimaryPart)
                child.Anchored = false
            end
        elseif child:IsA("Model") and not p1 then
            if child.PrimaryPart then
                ConstraintUtils.weldModel(child)
                ConstraintUtils.weld(child.PrimaryPart, PrimaryPart)
            else
                warn(("Skipping %s, no primary part"):format(child.Name))
            end
        end
    end

    PrimaryPart.Anchored = false
end

function ConstraintUtils.customMotor(part0, part1, c0: CFrame?, c1: CFrame?)
    local Motor = Instance.new("Motor")

    Motor.Name = ("%s->%s"):format(part0.Name, part1.Name)
    Motor.Part0 = part0
    Motor.Part1 = part1

    if c0 then
        Motor.C0 = c0
    end

    if c1 then
        Motor.C1 = c1
    end

    Motor.Parent = part0

    return Motor
end

function ConstraintUtils.blankMotor(part0, part1)
    return ConstraintUtils.customMotor(part0, part1, nil, nil)
end

function ConstraintUtils.motor(part0, part1)
    return ConstraintUtils.customMotor(part0, part1, part0.CFrame:ToObjectSpace(part1.CFrame), nil)
end

local function setJointOffset(instance, p2, cframe)
    if instance.ClassName == "AnimationConstraint" then
        instance["Attachment" .. p2].CFrame = cframe
    else
        instance["C" .. p2] = cframe
    end
end

function ConstraintUtils.setJointC0(instance, cframe: CFrame)
    return setJointOffset(instance, "0", cframe)
end

function ConstraintUtils.setJointC1(instance, cframe: CFrame)
    return setJointOffset(instance, "1", cframe)
end

return ConstraintUtils
