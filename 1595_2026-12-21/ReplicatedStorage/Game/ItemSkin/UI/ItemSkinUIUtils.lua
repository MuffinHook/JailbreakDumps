local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ItemSkinIds = require(ReplicatedStorage.Game.ItemSkin.ItemSkinIds)
local ItemSkinUIUtils = {}

function ItemSkinUIUtils.getUpdateCamera()
    local model, BoundingBox

    return function(camera, model2)
        if not model2 then
            return
        end

        if model2 ~= model then
            local BoundingBox2, BoundingBox3 = model2:GetBoundingBox()

            _ = BoundingBox2
            BoundingBox = BoundingBox3
            model = model2
        end

        local now = os.clock()

        camera.CFrame = CFrame.new(0, 0, 0) * CFrame.Angles(0, now % 6.283185307179586, 0) * CFrame.Angles(math.sin(now * 0.5) * 0.3 - 0.4, 0, 0) * CFrame.new(0, 0, BoundingBox.Magnitude * 0.8)
    end
end

function ItemSkinUIUtils.getModel(p1, name: string?)
    name = name or "RocketLauncher"
    assert(name)

    local clone = ReplicatedStorage.Resource.ItemSystem.Models:FindFirstChild(name):Clone()
    local BoundingBox = clone:GetBoundingBox()

    clone.PrimaryPart = clone:FindFirstChild("Skeleton"):FindFirstChild("BoundingBox")
    clone:SetPrimaryPartCFrame(clone.PrimaryPart.CFrame:ToObjectSpace(BoundingBox):Inverse())

    local assetId

    if p1 ~= "None" then
        local v1 = ItemSkinIds[p1]

        if not v1 then
            error(("No skin by name of %s exists."):format(p1))
        end

        assetId = v1[name]

        if not assetId then
            error(("Skin %s has no image id for item: %s"):format(p1, name))
        end
    end

    for _, descendant in clone:GetDescendants() do
        if descendant:IsA("MeshPart") and descendant:GetAttribute("ApplyGunTexture") == true then
            descendant.TextureID = if assetId then ("rbxassetid://%d"):format(assetId) else ""
        end
    end

    return clone
end

return ItemSkinUIUtils
