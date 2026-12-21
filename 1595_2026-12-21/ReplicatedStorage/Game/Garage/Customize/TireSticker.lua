local ReplicatedStorage = game:GetService("ReplicatedStorage")

return function(p1, vehicle)
    local Type = vehicle.Type
    local Model = vehicle.Model

    local function UpdateWheel(wheelModel)
        assert(wheelModel ~= nil, "WheelModel is nil")

        if wheelModel:FindFirstChild("Wheel") then
            warn("Missing TireMesh, still using old Wheel format: " .. vehicle.Make)

            return
        end

        local TireMesh = wheelModel:FindFirstChild("TireMesh")

        if p1 and p1.TextureId then
            local Decal = TireMesh:QueryDescendants("Decal")

            if #Decal > 0 then
                for _, value in Decal do
                    value.Texture = ("rbxassetid://%d"):format(p1.TextureId)
                    value.Color3 = p1.DecalColor or Color3.new(1, 1, 1)
                end
            else
                local Decal = Instance.new("Decal")

                Decal.Color3 = p1.DecalColor or Color3.new(1, 1, 1)
                Decal.Face = Enum.NormalId.Left
                Decal.Texture = ("rbxassetid://%d"):format(p1.TextureId)
                Decal.Parent = TireMesh:FindFirstChild("Dual1") or TireMesh

                local clone = Decal:Clone()

                clone.Face = Enum.NormalId.Right
                clone.Parent = TireMesh:FindFirstChild("Dual2") or TireMesh
            end
        else
            for _, decal in TireMesh:QueryDescendants("Decal") do
                decal:Destroy()
            end
        end

        if p1 and p1.ParticleEmitterName then
            local ParticleEmitterName = p1.ParticleEmitterName

            if not TireMesh:FindFirstChild(ParticleEmitterName) then
                local child = ReplicatedStorage.Resource.TireStickerParticles:FindFirstChild(ParticleEmitterName)

                if child then
                    child:Clone().Parent = TireMesh
                end
            end
        else
            for _, child in TireMesh:GetChildren() do
                if child:IsA("ParticleEmitter") then
                    child:Destroy()
                end
            end
        end
    end

    if Type == "Chassis" then
        for _, descendant in Model:GetDescendants() do
            if descendant:IsA("Model") and descendant.Name:sub(1, 5) == "Wheel" and descendant.Name ~= "Wheels" then
                UpdateWheel(descendant)
            end
        end
    elseif Type == "DuneBuggy" then
        local t1 = { "FrontLeft", "FrontRight", "BackLeft", "BackRight" }

        for _, name in next, t1 do
            UpdateWheel((Model.WheelModels:FindFirstChild(name)))
        end
    elseif Type == "Motorcycle" then
        local t2 = { "Back", "Front" }

        for _, name in next, t2 do
            UpdateWheel((Model.WheelModels:FindFirstChild(name)))
        end
    end
end
