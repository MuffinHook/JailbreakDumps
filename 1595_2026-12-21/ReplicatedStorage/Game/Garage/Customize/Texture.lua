local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SpecialTextureData = require(ReplicatedStorage.Game.Garage.SpecialTextureData)
local TextureData = require(ReplicatedStorage.Game.Garage.TextureData)
local GarageConsts = require(ReplicatedStorage.Garage.GarageConsts)
local SecondTexture = require(script.Parent.SecondTexture)
local SecondTexture2 = require(script.Parent.Parent.Category.SecondTexture)

return function(p1, vehicle, p2)
    local Make = vehicle.Make
    local Model = vehicle.Model

    if Make == "MCL36FREE" then
        Make = "MCL36"
    end

    local t1 = {}

    for _, descendant in ipairs(Model:GetDescendants()) do
        if descendant.Name == "Body" then
            table.insert(t1, descendant)
        end
    end

    local Model2 = Model:FindFirstChild("Model")
    local Body = if Model2 then Model2:FindFirstChild("Body") else nil

    if Make == "Tank" then
        table.insert(t1, Model:FindFirstChild("Top"):FindFirstChild("Gun"):FindFirstChild("Barrel"))
        table.insert(t1, Model:FindFirstChild("Top"):FindFirstChild("Hatch"))
        table.insert(t1, Model:FindFirstChild("Top"):FindFirstChild("Turret"))
    elseif Make == "Jet" then
        table.insert(t1, Model:FindFirstChild("Physics"):FindFirstChild("Left"))
        table.insert(t1, Model:FindFirstChild("Physics"):FindFirstChild("Right"))
        table.insert(t1, Model:FindFirstChild("Physics"):FindFirstChild("Tail"))
    elseif Make == "Stunt" then
        table.insert(t1, Model:FindFirstChild("Physics"):FindFirstChild("TailLeft"))
        table.insert(t1, Model:FindFirstChild("Physics"):FindFirstChild("TailRight"))
        table.insert(t1, Model:FindFirstChild("Physics"):FindFirstChild("Tail"))
        table.insert(t1, Model:FindFirstChild("Physics"):FindFirstChild("WingLeft"))
        table.insert(t1, Model:FindFirstChild("Physics"):FindFirstChild("WingRight"))

        for _, descendant in ipairs(Model:FindFirstChild("Wheels"):GetDescendants()) do
            if descendant.Name == "Arm2" then
                table.insert(t1, descendant)
            end
        end

        for _, descendant in ipairs(Model:FindFirstChild("Physics"):GetDescendants()) do
            if descendant.Name == "RearGearDoor" then
                table.insert(t1, descendant:FindFirstChild("Primary", true))
            end
        end
    end

    if Make == "Wedge" then
        table.insert(t1, Model.Model.BodyBottom)
        table.insert(t1, Model.Model.BodyWing)
    end

    local Preset = Model:FindFirstChild("Preset")

    if Preset then
        local DoorLeft = Preset:FindFirstChild("DoorLeft")

        if DoorLeft then
            local Frame = DoorLeft:FindFirstChild("Frame")

            if Frame then
                table.insert(t1, Frame)
            end
        end

        local DoorRight = Preset:FindFirstChild("DoorRight")

        if DoorRight then
            local Frame = DoorRight:FindFirstChild("Frame")

            if Frame then
                table.insert(t1, Frame)
            end
        end
    end

    if p1 and not p1.None then
        local v1 = Make

        if Make == "TinyToy" then
            v1 = "Camaro"
        end

        local Name = p1.Name
        local assetId = if TextureData[Name] ~= nil then TextureData[Name][v1] elseif SpecialTextureData[Name] then SpecialTextureData[Name] else nil

        if assetId == nil then
            for _, value in ipairs(t1) do
                if value:IsA("MeshPart") then
                    value.TextureID = ""
                end
            end
        else
            for _, value in ipairs(t1) do
                if value:IsA("MeshPart") then
                    value.TextureID = ("rbxassetid://%d"):format(assetId)
                end
            end
        end
    else
        for _, value in ipairs(t1) do
            if value:IsA("MeshPart") then
                value.TextureID = ""
            end
        end
    end

    if p1 and Body then
        local pixelParticleEmitter = Body:FindFirstChild(GarageConsts.PIXEL_PARTICLE_EMITTER_NAME)

        if p1.Name == "Pixel" then
            if not pixelParticleEmitter then
                ReplicatedStorage.Resource:FindFirstChild(GarageConsts.PIXEL_PARTICLE_EMITTER_NAME):Clone().Parent = Body
            end
        elseif pixelParticleEmitter then
            pixelParticleEmitter:Destroy()
        end
    end

    if Make == "MCL36" then
        if (p1 and p1.Name) == "MCL36" then
            Model2:FindFirstChild("FrontWing").TextureID = "rbxassetid://8794555138"
            Model2:FindFirstChild("Wing").TextureID = "rbxassetid://8794550685"
        else
            Model2:FindFirstChild("FrontWing").TextureID = ""
            Model2:FindFirstChild("Wing").TextureID = ""
        end
    end

    if Make == "SWATVan" then
        local v2 = p1 and p1.Name

        for _, child in Model2.Body:GetChildren() do
            if child:IsA("Decal") then
                child.Transparency = if v2 == "SWATGraffiti" then 1 else 0
            end
        end
    end

    if p2 and not p2.SecondTexture and SecondTexture2(vehicle) then
        SecondTexture(p1, vehicle, p2)
    end
end
