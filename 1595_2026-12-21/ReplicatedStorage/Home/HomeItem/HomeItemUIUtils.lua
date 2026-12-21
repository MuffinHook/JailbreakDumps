local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HomeItemUIUtils = {}

function HomeItemUIUtils.getUpdateCamera()
    local model, BoundingBox
    local cframe = CFrame.Angles(0, 0, 0)

    return function(camera, model2)
        if not model2 then
            return
        end

        if model2 ~= model then
            local BoundingBox2, BoundingBox3 = model2:GetBoundingBox()

            _ = BoundingBox2
            BoundingBox = BoundingBox3
            model = model2

            local UpDot = model:FindFirstChild("UpDot")

            if UpDot and UpDot.Value ~= 1 then
                cframe = if UpDot.Value == 0 then CFrame.Angles(1.5707963267948966, 0, 1.5707963267948966) else CFrame.Angles(0, 0, 3.141592653589793)
            end
        end

        local now = os.clock()

        camera.CFrame = CFrame.new(0, 0, 0) * cframe * CFrame.Angles(0, now % 6.283185307179586, 0) * CFrame.Angles(math.sin(now * 0.5) * 0.3 - 0.4, 0, 0) * CFrame.new(0, 0, BoundingBox.Magnitude * 0.8)
    end
end

function HomeItemUIUtils.getModel(name)
    local child = ReplicatedStorage.Resource.HomeItem:FindFirstChild(name)

    if not child then
        error("No HomeItem exists by name: " .. name)
    end

    local clone = child:Clone()

    for _, descendant in clone:GetDescendants() do
        if descendant:IsA("LuaSourceContainer") then
            descendant:Destroy()
        end
    end

    local BoundingBox = clone:GetBoundingBox()

    clone:SetPrimaryPartCFrame(clone.PrimaryPart.CFrame:ToObjectSpace(BoundingBox):Inverse())

    return clone
end

return HomeItemUIUtils
