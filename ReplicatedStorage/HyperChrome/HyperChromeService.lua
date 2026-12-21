local CurrentCamera = workspace.CurrentCamera
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HyperChromeConsts = require(ReplicatedStorage.HyperChrome.HyperChromeConsts)
local HyperChromeUtils = require(ReplicatedStorage.HyperChrome.HyperChromeUtils)
local Maid = require(ReplicatedStorage.Std.Maid)
local RunService = game:GetService("RunService")
local Binder = require(ReplicatedStorage.Std.Binder)
local ManifestBinder = require(ReplicatedStorage.ManifestBinder)
local HyperChromeService = {}

function HyperChromeService.init()
    local Vehicle = ManifestBinder.new("Vehicle", {
        body = "Model/Body"
    }, function(instance, p1)
        local maid = Maid.new()

        local function clearMaxLevelAura()
            maid.maxLevelAuraAttachment = nil
        end

        local function clearNumberParticleEmitter()
            maid.numberParticleEmitter = nil
        end

        local function clearHyperShiftAuraParticle()
            maid.hyperShiftAuraParticle = nil
            maid.hyperShiftParticleRainbowHeartbeat = nil
        end

        maid:GiveTask(instance:GetAttributeChangedSignal(HyperChromeConsts.HYPERCHROME_NAME_ATTRIBUTE_NAME):Connect(function()
            maid.maxLevelAuraAttachment = nil
            maid.numberParticleEmitter = nil
            maid.hyperShiftAuraParticle = nil
            maid.hyperShiftParticleRainbowHeartbeat = nil

            local hyperchromeName = instance:GetAttribute(HyperChromeConsts.HYPERCHROME_NAME_ATTRIBUTE_NAME)

            if not hyperchromeName then
                return
            end

            if hyperchromeName == HyperChromeConsts.COLOR_SHIFT_NAME then
                local Attachment = Instance.new("Attachment")

                Attachment.Parent = p1.body

                local clone = ReplicatedStorage.Resource:FindFirstChild(HyperChromeConsts.HYPERSHIFT_PARTICLE_RESOURCE_NAME):Clone()

                clone.Parent = Attachment
                maid.hyperShiftAuraParticle = Attachment
                maid.hyperShiftParticleRainbowHeartbeat = RunService.Heartbeat:Connect(function()
                    local h = os.clock() % HyperChromeConsts.RAINBOW_ANIMATION_CYCLE_TIME / HyperChromeConsts.RAINBOW_ANIMATION_CYCLE_TIME
                    local color = ColorSequence.new(Color3.fromHSV(h, 1, 0.65))

                    clone.Color = color

                    for _, child in instance.Model:GetChildren() do
                        if child.Name == "Trail" then
                            local Trail = child:FindFirstChildOfClass("Trail")

                            if Trail then
                                Trail.Color = color
                            end
                        elseif instance.Name == "UFO"
                            and (child.Name == "Lights" or child.Name == "Beam" or child.Name == "Windows") then
                            child.Color = color.Keypoints[1].Value
                        end
                    end
                end)
            else
                local level = HyperChromeUtils.getLevelFromName(hyperchromeName)
                local color = HyperChromeConsts.COLOR_TO_INFO_MAP[HyperChromeUtils.getColorFromName(hyperchromeName)].LevelToColor[level]

                if level ~= HyperChromeConsts.MAX_LEVEL then
                    local hyperchromeNumberParticleResource = ReplicatedStorage.Resource:FindFirstChild(HyperChromeConsts.HYPERCHROME_NUMBER_PARTICLE_RESOURCE_NAME)

                    assert(hyperchromeNumberParticleResource, "No number hyperchrome emitter resource")

                    local clone2 = hyperchromeNumberParticleResource:Clone()

                    clone2.Texture = HyperChromeConsts.LEVEL_TO_INFO_MAP[level].NumberImageId
                    clone2.Color = ColorSequence.new(color)
                    clone2.Parent = p1.body
                    maid.numberParticleEmitter = clone2
                else
                    local maxLevelHyperchromeParticleResource = ReplicatedStorage.Resource:FindFirstChild(HyperChromeConsts.MAX_LEVEL_HYPERCHROME_PARTICLE_RESOURCE_NAME)

                    assert(maxLevelHyperchromeParticleResource, "No max level hyperchrome emitter resource")

                    local clone2 = maxLevelHyperchromeParticleResource:Clone()
                    local Attachment = Instance.new("Attachment")

                    clone2.Color = ColorSequence.new(color)
                    clone2.Parent = Attachment
                    Attachment.Parent = p1.body
                    maid.maxLevelAuraAttachment = Attachment
                end
            end
        end))
        maid:GiveTask(instance.Destroying:Connect(function()
            task.defer(maid.Destroy, maid)
        end))

        return maid
    end)
    local VehicleColorPart = Binder.new("VehicleColorPart", function(instance)
        local maid = Maid.new()

        local function updateHyperChrome()
            local hyperchromeName = instance:GetAttribute(HyperChromeConsts.HYPERCHROME_NAME_ATTRIBUTE_NAME)

            if hyperchromeName ~= nil then
                instance.Color = Color3.new(0, 0, 0)

                local color = HyperChromeUtils.getColorFromName(hyperchromeName)
                local level = HyperChromeUtils.getLevelFromName(hyperchromeName)
                local v1 = HyperChromeConsts.COLOR_TO_INFO_MAP[color]
                local t1 = {}

                for _, enumItem in Enum.NormalId:GetEnumItems() do
                    if enumItem ~= Enum.NormalId.Bottom then
                        local name = "HyperChrome" .. enumItem.Name
                        local child = instance:FindFirstChild(name)

                        if not child then
                            child = Instance.new("Texture")
                            child.Name = name
                            child.StudsPerTileU = 55
                            child.StudsPerTileV = 105
                            child.Face = enumItem
                            child.Texture = "rbxassetid://11372133369"
                            child.Parent = instance
                        end

                        if v1 then
                            child.Color3 = v1.LevelToColor[level]
                        end

                        t1[enumItem] = child
                    end
                end

                local v2 = hyperchromeName == HyperChromeConsts.COLOR_SHIFT_NAME

                maid.angleShifter = RunService.Heartbeat:Connect(function()
                    local CFrame = CurrentCamera.CFrame
                    local LookVector = CFrame.LookVector
                    local Position = instance.Position

                    if (CFrame.Position - Position).Magnitude > 256 then
                        return
                    end

                    local v3 = math.rad(CurrentCamera.FieldOfView) * 0.95
                    local v4 = LookVector:Angle((Position - CFrame.Position).Unit)

                    if v3 < v4 then
                        return
                    end

                    local v5 = LookVector:Angle(Vector3.new(1, 1, 1)) + v4
                    local v6 = Position.X % 8096 / 8096 + Position.Y % 8096 / 8096 + Position.Z % 8096 / 8096
                    local offsetStudsU = (v5 + v6 * 55) * 10
                    local offsetStudsV = (v5 + v6 * 105) * 10

                    for _, value in t1 do
                        value.OffsetStudsU = offsetStudsU
                        value.OffsetStudsV = offsetStudsV

                        if v2 then
                            local h = os.clock() % HyperChromeConsts.RAINBOW_ANIMATION_CYCLE_TIME / HyperChromeConsts.RAINBOW_ANIMATION_CYCLE_TIME

                            value.Color3 = Color3.fromHSV(h, 0.94, 1.35)
                        end
                    end

                    if instance.Color.R ~= 0 or instance.Color.G ~= 0 or instance.Color.B ~= 0 then
                        instance.Color = Color3.new(0, 0, 0)
                    end
                end)
            else
                maid.angleShifter = nil

                for _, enumItem in Enum.NormalId:GetEnumItems() do
                    local name = "HyperChrome" .. enumItem.Name
                    local child = instance:FindFirstChild(name)

                    if child then
                        child:Destroy()
                    end
                end
            end
        end

        updateHyperChrome()
        maid:GiveTask(instance:GetAttributeChangedSignal(HyperChromeConsts.HYPERCHROME_NAME_ATTRIBUTE_NAME):Connect(updateHyperChrome))

        return maid
    end)

    Vehicle:Start()
    VehicleColorPart:Start()
end

return HyperChromeService
