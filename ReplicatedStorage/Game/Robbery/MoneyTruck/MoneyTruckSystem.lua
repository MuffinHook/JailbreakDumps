local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Std.Signal)
local waitForChild = require(ReplicatedStorage.Std.waitForChild)
local RobberyConsts = require(ReplicatedStorage.Robbery.RobberyConsts)
local Audio = require(ReplicatedStorage.Std.Audio)
local MoneyTruckConsts = require(script.Parent.MoneyTruckConsts)
local MoneyTruckSystem = {}

MoneyTruckSystem.onRunningChanged = Signal.new()
MoneyTruckSystem.onVehicleModelChanged = Signal.new()
MoneyTruckSystem._vehicleModelValue = nil

local function onClientEvent()
    local vehicleModel = MoneyTruckSystem.getVehicleModel()

    if vehicleModel and vehicleModel:FindFirstChild("Model") and vehicleModel.Model:FindFirstChild("Cash") then
        vehicleModel.Model.Cash:Destroy()
    end

    local v1 = vehicleModel and vehicleModel:FindFirstChild(MoneyTruckConsts.ROBBERY_MUSIC_VALUE_NAME)

    if v1 and v1.Value then
        Audio.promiseFadeTo(v1.Value, 0, 2)
    end
end

function MoneyTruckSystem.init()
    waitForChild(workspace, RobberyConsts.FOLDER_NAME, 30):andThen(function(p1)
        return waitForChild(p1, MoneyTruckConsts.ROBBERY_VALUE_NAME, 30)
    end):andThen(MoneyTruckSystem._setup):catch(warn)
end

function MoneyTruckSystem._setup(p2)
    waitForChild(p2, MoneyTruckConsts.RUNNING_VALUE_NAME, 30):andThen(function(p3)
        MoneyTruckSystem.onRunningChanged:Fire(p3.Value)
        p3.Changed:Connect(function(p4)
            MoneyTruckSystem.onRunningChanged:Fire(p4)
        end)
    end):catch(warn)
    waitForChild(p2, MoneyTruckConsts.VEHICLE_MODEL_VALUE_NAME, 30):andThen(function(vehicleModelValue)
        MoneyTruckSystem._vehicleModelValue = vehicleModelValue
        MoneyTruckSystem.onVehicleModelChanged:Fire(vehicleModelValue.Value)
        vehicleModelValue.Changed:Connect(function(value)
            MoneyTruckSystem.onVehicleModelChanged:Fire(value)
        end)
    end):catch(warn)
    waitForChild(p2, MoneyTruckConsts.HIDE_CASH_REMOTE_NAME, 30):andThen(function(remote)
        remote.OnClientEvent:Connect(onClientEvent)
    end):catch(warn)
end

function MoneyTruckSystem.getVehicleModel()
    return MoneyTruckSystem._vehicleModelValue and MoneyTruckSystem._vehicleModelValue.Value
end

return MoneyTruckSystem
