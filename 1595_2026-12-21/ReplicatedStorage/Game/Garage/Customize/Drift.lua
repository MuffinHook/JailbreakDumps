local ReplicatedStorage = game:GetService("ReplicatedStorage")

return function(t1, p1, _, p3)
    if not t1 then
        warn("Drift Item not found, using default")
        t1 = {
            Name = "Classic"
        }
    end

    local Model = p1.Model
    local Children = ReplicatedStorage.Resource:FindFirstChild("DriftParticles"):FindFirstChild(t1.Name):GetChildren()
    local children = {}

    for _, child in Model:FindFirstChild("Preset"):GetChildren() do
        if child.Name == "Drift" then
            table.insert(children, child)
        end
    end

    for _, parent in children do
        for _, child in parent:GetChildren() do
            if child:IsA("ParticleEmitter") then
                child:Destroy()
            end
        end

        for _, child in Children do
            if child:IsA("ParticleEmitter") then
                local clone = child:Clone()

                clone.Name = "ParticleEmitter"
                clone.Enabled = false

                if t1.Name == "Extinction Event" and child.Name == "Bones" then
                    clone.EmissionDirection = Enum.NormalId.Top
                else
                    clone.EmissionDirection = Enum.NormalId.Back
                end

                if p3 and p3.IsEditing then
                    clone.Rate = 36
                    clone.Speed = NumberRange.new(15)
                    clone.Enabled = true
                end

                clone.Parent = parent
            end
        end
    end
end
