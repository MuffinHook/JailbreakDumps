local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Signal = require(ReplicatedStorage.Std.Signal)
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local RadioConsts = require(ReplicatedStorage.Radio.RadioConsts)
local RadioRig = require(ReplicatedStorage.Radio.RadioRig)
local RadioStation = require(ReplicatedStorage.Radio.RadioStation)
local LocalPlayer = Players.LocalPlayer
local RadioSourceBinder = {}

RadioSourceBinder.FirstPersonChanged = Signal.new()

local t1 = {}
local t2 = {}
local v1

local function decode(instance)
    local Attribute = instance:GetAttribute(RadioConsts.STATE_ATTR)

    if typeof(Attribute) ~= "string" or #Attribute > 4000 then
        return nil
    end

    local JSONDecode = HttpService.JSONDecode
    local ok, result = pcall(JSONDecode, HttpService, Attribute)

    return if ok then result else nil
end

local function emitterPart(model)
    if model:IsA("BasePart") then
        return model
    end

    if model:IsA("Model") then
        return model:FindFirstChild("Engine") or model:FindFirstChild("BoundingBox") or model.PrimaryPart
    end

    return nil
end

local function otherRadiosLevel()
    local OtherRadios = SoundService:FindFirstChild("OtherRadios")
    local v2 = if OtherRadios then if OtherRadios:IsA("SoundGroup") then OtherRadios.Volume else 1 else 1

    return (math.clamp(v2, 0, 1))
end

local function hearingFor(model, position, vehiclePacket)
    if model == v1.getOwnSource()
        or model:GetAttribute(RadioConsts.CONTROLLER_ATTR) == LocalPlayer.UserId
        or typeof(model:GetAttribute(RadioConsts.STATE_ATTR)) ~= "string" then
        return nil
    end

    local v3 = t2[model]

    if v3 then
        return v3()
    end

    if vehiclePacket and vehiclePacket.Model == model then
        return if vehiclePacket.Passenger then "first" else nil
    end

    local v4 = if model:IsA("BasePart") then model elseif model:IsA("Model") then model:FindFirstChild("Engine") or model:FindFirstChild("BoundingBox") or model.PrimaryPart else nil

    if not v4 then
        return nil
    end

    local distance = (v4.Position - position).Magnitude

    if RadioConsts.HEAR_RANGE < distance then
        return nil
    end

    return "third", distance
end

local function stopHearing(p1)
    local v5 = t1[p1]

    if not v5 then
        return
    end

    t1[p1] = nil
    v5.conn:Disconnect()
    v5.station:Destroy()
    v5.rig:stop(RadioConsts.PAUSE_FADE)
    task.delay(RadioConsts.PAUSE_FADE + 0.2, function()
        v5.rig:Destroy()
    end)

    if v5.mode == "first" then
        RadioSourceBinder.FirstPersonChanged:Fire()
    end
end

local function applyVolume(p2)
    local v6 = if p2.mode == "first" then v1.getOwnVolume() else RadioConsts.DEFAULT_VOLUME
    local rig = p2.rig
    local OtherRadios = SoundService:FindFirstChild("OtherRadios")
    local v7 = if OtherRadios then if OtherRadios:IsA("SoundGroup") then OtherRadios.Volume else 1 else 1

    rig:setVolume(v6 * math.clamp(v7, 0, 1))
end

local function setMode(model, p3, mode)
    if p3.mode == mode then
        return
    end

    p3.mode = mode
    p3.rig:setOutput(if mode == "third" then if model:IsA("BasePart") then model elseif model:IsA("Model") then model:FindFirstChild("Engine") or model:FindFirstChild("BoundingBox") or model.PrimaryPart else nil else nil)

    local v8 = if p3.mode == "first" then v1.getOwnVolume() else RadioConsts.DEFAULT_VOLUME
    local rig = p3.rig
    local OtherRadios = SoundService:FindFirstChild("OtherRadios")
    local v9 = if OtherRadios then if OtherRadios:IsA("SoundGroup") then OtherRadios.Volume else 1 else 1

    rig:setVolume(v8 * math.clamp(v9, 0, 1))
    RadioSourceBinder.FirstPersonChanged:Fire()
end

local function startHearing(model, mode)
    local radioRig = RadioRig.new({
        name = "HeardRadio",
        parent = SoundService
    })
    local radioStation = RadioStation.new(radioRig)
    local modelTbl44 = {
        mode = nil,
        rig = radioRig,
        station = radioStation
    }

    modelTbl44.conn = model:GetAttributeChangedSignal(RadioConsts.STATE_ATTR):Connect(function()
        local Attribute = model:GetAttribute(RadioConsts.STATE_ATTR)
        local attributeType = typeof(Attribute)
        local result

        if attributeType ~= "string" or #Attribute > 4000 then
            result = nil
        else
            local JSONDecode = HttpService.JSONDecode
            local ok, result2 = pcall(JSONDecode, HttpService, Attribute)

            result = if ok then result2 else nil
        end

        radioStation:apply(result)

        if modelTbl44.mode == "first" then
            RadioSourceBinder.FirstPersonChanged:Fire()
        end
    end)
    t1[model] = modelTbl44

    if modelTbl44.mode ~= mode then
        modelTbl44.mode = mode
        modelTbl44.rig:setOutput(if mode == "third" then if model:IsA("BasePart") then model elseif model:IsA("Model") then model:FindFirstChild("Engine") or model:FindFirstChild("BoundingBox") or model.PrimaryPart else nil else nil)

        local v10 = if modelTbl44.mode == "first" then v1.getOwnVolume() else RadioConsts.DEFAULT_VOLUME
        local rig = modelTbl44.rig
        local OtherRadios = SoundService:FindFirstChild("OtherRadios")
        local v11 = if OtherRadios and OtherRadios:IsA("SoundGroup") then OtherRadios.Volume else 1

        rig:setVolume(v10 * math.clamp(v11, 0, 1))
        RadioSourceBinder.FirstPersonChanged:Fire()
    end

    local Attribute = model:GetAttribute(RadioConsts.STATE_ATTR)
    local attributeType = typeof(Attribute)
    local result

    if attributeType ~= "string" or #Attribute > 4000 then
        result = nil
    else
        local JSONDecode = HttpService.JSONDecode
        local ok, result2 = pcall(JSONDecode, HttpService, Attribute)

        result = if ok then result2 else nil
    end

    radioStation:apply(result)

    if mode == "first" then
        RadioSourceBinder.FirstPersonChanged:Fire()
    end
end

local function update()
    local CurrentCamera = workspace.CurrentCamera

    if not CurrentCamera then
        return
    end

    local CFramePosition = CurrentCamera.CFrame.Position
    local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()
    local t3 = {}

    for _, source in CollectionService:GetTagged(RadioConsts.SOURCE_TAG) do
        local mode, v12 = hearingFor(source, CFramePosition, LocalVehiclePacket)

        if mode then
            table.insert(t3, {
                source = source,
                mode = mode,
                order = if mode == "first" then -1 else v12
            })
        end
    end

    table.sort(t3, function(a, b)
        return a.order < b.order
    end)

    local t4 = {}

    for i = 1, math.min(#t3, RadioConsts.MAX_HEARD) do
        t4[t3[i].source] = t3[i].mode
    end

    for key in t1 do
        if not t4[key] then
            stopHearing(key)
        end
    end

    for model, mode in t4 do
        local v13 = t1[model]

        if v13 then
            if v13.mode ~= mode then
                v13.mode = mode
                v13.rig:setOutput(if mode == "third" then if model:IsA("BasePart") then model elseif model:IsA("Model") then model:FindFirstChild("Engine") or model:FindFirstChild("BoundingBox") or model.PrimaryPart else nil else nil)

                local v14 = if v13.mode == "first" then v1.getOwnVolume() else RadioConsts.DEFAULT_VOLUME
                local rig = v13.rig
                local OtherRadios = SoundService:FindFirstChild("OtherRadios")
                local v15 = if OtherRadios and OtherRadios:IsA("SoundGroup") then OtherRadios.Volume else 1

                rig:setVolume(v14 * math.clamp(v15, 0, 1))
                RadioSourceBinder.FirstPersonChanged:Fire()
            end
        else
            startHearing(model, mode)
        end
    end
end

function RadioSourceBinder.setHearing(p4, hearing)
    t2[p4] = hearing

    return function()
        if t2[p4] == hearing then
            t2[p4] = nil
        end
    end
end

function RadioSourceBinder.getRig(p5)
    local v16 = t1[p5]

    return v16 and v16.rig
end

function RadioSourceBinder.getFirstPersonStation()
    local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()

    if LocalVehiclePacket and LocalVehiclePacket.Passenger then
        local v17 = t1[LocalVehiclePacket.Model]

        return v17 and v17.mode == "first" and v17.station or nil
    end

    for _, value in t1 do
        if value.mode == "first" then
            return value.station
        end
    end

    return nil
end

function RadioSourceBinder.getDebugInfo()
    local CurrentCamera = workspace.CurrentCamera
    local debugInfo = {}

    for source, value in t1 do
        local v18 = if source:IsA("BasePart") then source elseif source:IsA("Model") then source:FindFirstChild("Engine") or source:FindFirstChild("BoundingBox") or source.PrimaryPart else nil

        table.insert(debugInfo, {
            source = source,
            mode = value.mode,
            distance = if v18 and CurrentCamera then (v18.Position - CurrentCamera.CFrame.Position).Magnitude else nil,
            station = value.station,
            rig = value.rig
        })
    end

    return debugInfo
end

function RadioSourceBinder.updateVolumes()
    for _, value in t1 do
        local v19 = if value.mode == "first" then v1.getOwnVolume() else RadioConsts.DEFAULT_VOLUME
        local rig = value.rig
        local OtherRadios = SoundService:FindFirstChild("OtherRadios")
        local v20 = if OtherRadios then if OtherRadios:IsA("SoundGroup") then OtherRadios.Volume else 1 else 1

        rig:setVolume(v19 * math.clamp(v20, 0, 1))
    end
end

function RadioSourceBinder.init(p6)
    v1 = p6
    CollectionService:GetInstanceRemovedSignal(RadioConsts.SOURCE_TAG):Connect(stopHearing)

    local OtherRadios = SoundService:FindFirstChild("OtherRadios")

    if OtherRadios then
        OtherRadios:GetPropertyChangedSignal("Volume"):Connect(RadioSourceBinder.updateVolumes)
    end

    task.spawn(function()
        while true do
            local ok, result = pcall(update)

            if not ok then
                warn("[Radio] RadioSourceBinder: " .. tostring(result))
            end

            task.wait(RadioConsts.BINDER_INTERVAL)
        end
    end)
end

return RadioSourceBinder
