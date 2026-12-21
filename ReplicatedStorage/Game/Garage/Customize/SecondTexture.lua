local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SpecialTextureData = require(ReplicatedStorage.Game.Garage.SpecialTextureData)
local TextureData = require(ReplicatedStorage.Game.Garage.TextureData)

return function(p1, vehicle)
    local Make = vehicle.Make
    local Model = vehicle.Model
    local descendants = {}

    for _, descendant in Model:GetDescendants() do
        if descendant:IsA("BasePart")
            and descendant.Name == "SecondBody"
            and (Make ~= "Expeditioner" or not descendant:IsDescendantOf(Model.Preset.Doors.Back)) then
            table.insert(descendants, descendant)
        end
    end

    if p1 and not p1.None then
        local Name = p1.Name
        local assetId = if TextureData[Name] ~= nil then TextureData[Name][Make] elseif SpecialTextureData[Name] then SpecialTextureData[Name] else nil

        if assetId == nil then
            for _, descendant in ipairs(descendants) do
                if descendant:IsA("MeshPart") then
                    descendant.TextureID = ""
                end
            end
        else
            for _, value in ipairs(descendants) do
                if value:IsA("MeshPart") then
                    value.TextureID = ("rbxassetid://%d"):format(assetId)
                end
            end
        end
    else
        for _, value in ipairs(descendants) do
            if value:IsA("MeshPart") then
                value.TextureID = ""
            end
        end
    end
end
