local ParentParent = script.Parent.Parent
local StateDependent = script.Parent:WaitForChild("StateDependent")
local Blocker = StateDependent:WaitForChild("Blocker")
local FX = StateDependent:WaitForChild("FX")
local AdPortal = ParentParent:WaitForChild("BasePortal"):WaitForChild("Door"):WaitForChild("AdPortal")

local function configureBlockerEffect(part, p1: boolean)
    if part:IsA("Part") then
        part.Transparency = if p1 then 1 else 0
        part.CanCollide = not p1
    end
end

local function configureVisualEffect(part, p2: boolean)
    if part:IsA("ParticleEmitter") or part:IsA("Light") or part:IsA("Beam") then
        part.Enabled = p2
    elseif part:IsA("UnionOperation") then
        part.Transparency = if p2 then 0 else 1

        if part.Name ~= "Arrow" then
            part.CanCollide = p2
        end
    elseif part:IsA("Sound") then
        if p2 then
            part:Play()
        else
            part:Stop()
        end
    end
end

local function onAdStatusChange()
    local v1 = AdPortal.Status == Enum.AdUnitStatus.Active

    for _, descendant in pairs(Blocker:GetDescendants()) do
        if descendant:IsA("Part") then
            descendant.Transparency = if v1 then 1 else 0
            descendant.CanCollide = not v1
        end
    end

    for _, descendant in pairs(FX:GetDescendants()) do
        configureVisualEffect(descendant, v1)
    end
end

AdPortal:GetPropertyChangedSignal("Status"):Connect(onAdStatusChange)
Blocker.DescendantAdded:Connect(function(descendant)
    local v2 = AdPortal.Status == Enum.AdUnitStatus.Active

    if descendant:IsA("Part") then
        descendant.Transparency = if v2 then 1 else 0
        descendant.CanCollide = not v2
    end
end)
FX.DescendantAdded:Connect(function(descendant)
    configureVisualEffect(descendant, AdPortal.Status == Enum.AdUnitStatus.Active)
end)
onAdStatusChange()
