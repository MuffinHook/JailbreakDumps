game:GetService("Players")
game:GetService("Chat")
local RunService = game:GetService("RunService")
local ServerAdoptionUtils

if RunService:IsServer() then
    local ServerStorage = game:GetService("ServerStorage")

    ServerAdoptionUtils = require(ServerStorage.Game.ServerAdoption.ServerAdoptionUtils)
end

local function GetFilteredLicensePlate(driver, name)
    name = name:upper()
    name = name:gsub("[^%w%s]", "")
    name = name:sub(1, 7)

    if #name == 0 then
        return
    end

    local filteredDogName = ServerAdoptionUtils.getFilteredDogName(driver, name)

    if not filteredDogName or #filteredDogName == 0 then
        return
    end

    return filteredDogName
end

return function(p1, vehicle)
    if RunService:IsClient() then
        warn("LICENSE PLATE CUSTOMIZE SHOULD NOT BE RUN LOCALLY!", debug.traceback())

        return
    end

    local Model = vehicle.Model
    local Driver = vehicle.Driver
    local Model2 = Model:FindFirstChild("Model")

    if Model2 then
        local plate = Model2:FindFirstChild("plate")

        if plate and p1 and Driver then
            if plate.SurfaceGui.Frame.TextLabel.Text == p1.Name then
                return
            end

            local FilteredLicensePlate = GetFilteredLicensePlate(Driver, p1.Name)

            if FilteredLicensePlate then
                plate.SurfaceGui.Frame.TextLabel.Text = FilteredLicensePlate
            end
        end
    end
end
