local FloorMaterial = {}

function FloorMaterial.getInstance(p1)
    local Part = Instance.new("Part")

    Part.Shape = Enum.PartType.Ball
    Part.Size = Vector3.new(4, 4, 4)
    Part.TopSurface = 0
    Part.BottomSurface = 0
    Part.Color = Color3.new(1, 1, 1)

    if p1.Material then
        Part.Material = p1.Material
    else
        Part.Material = Enum.Material.SmoothPlastic
    end

    if p1.MaterialVariant then
        Part.MaterialVariant = p1.MaterialVariant
    else
        Part.MaterialVariant = ""
    end

    Part.Anchored = true
    Part.CFrame = CFrame.new()

    return Part
end

function FloorMaterial.updateCamera(camera, _)
    local v1 = os.clock() / 2
    local v2 = v1 % 6.283185307179586

    camera.CFrame = CFrame.Angles(0, v2, 0) * CFrame.Angles(math.sin(v1) * 0.25 - 0.3, 0, 0) * CFrame.new(0, 0, 8)
end

local t1 = {
    {
        Name = "Smooth",
        None = true,
        Price = 0
    },
    {
        Name = "Stone",
        Price = 25000,
        Material = Enum.Material.Cobblestone
    },
    {
        Name = "Raw Planks",
        Price = 25000,
        Material = Enum.Material.WoodPlanks
    },
    {
        Name = "Oak Planks",
        MaterialVariant = "Interior_OakPlank",
        Price = 50000,
        Material = Enum.Material.WoodPlanks
    },
    {
        Name = "Modern Carpet",
        MaterialVariant = "Interior_ModernCarpet",
        Price = 50000,
        Material = Enum.Material.Fabric
    },
    {
        Name = "Heavy Tile",
        MaterialVariant = "Interior_IndustrialTile",
        Price = 50000,
        Material = Enum.Material.SmoothPlastic
    },
    {
        Name = "Concrete",
        Price = 30000,
        Material = Enum.Material.Concrete
    }
}

function FloorMaterial.getItems()
    return t1
end

function FloorMaterial.apply(p3, instance)
    local FlooringMaterial = instance:FindFirstChild("FlooringMaterial")

    if not FlooringMaterial then
        warn("Missing subModel")
    else
        local n1 = 0

        for _, child in FlooringMaterial:GetChildren() do
            if child:IsA("BasePart") then
                n1 += 1

                local material = p3 and p3.Material

                if material then
                    child.Material = material
                else
                    child.Material = child:GetAttribute("OriginalMaterial") or Enum.Material.SmoothPlastic
                end

                if p3 and p3.MaterialVariant then
                    assert(material, "MaterialVariant requires Material")
                    child.MaterialVariant = p3.MaterialVariant
                else
                    child.MaterialVariant = child:GetAttribute("OriginalMaterialVariant") or ""
                end
            end
        end

        assert(n1 > 0, "No parts to apply to")
    end
end

return FloorMaterial
