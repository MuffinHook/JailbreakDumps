local RoundedBackingBuilder = {}

RoundedBackingBuilder.__index = RoundedBackingBuilder
RoundedBackingBuilder.ClassName = "RoundedBackingBuilder"

function RoundedBackingBuilder.new()
    return (setmetatable({}, RoundedBackingBuilder))
end

function RoundedBackingBuilder.CreateBacking(self, parent)
    local ImageLabel = Instance.new("ImageLabel")

    ImageLabel.Name = "Backing"
    ImageLabel.Size = UDim2.new(1, 0, 1, 0)
    ImageLabel.Image = "rbxassetid://735637144"
    ImageLabel.SliceCenter = Rect.new(4, 4, 16, 16)
    ImageLabel.ImageColor3 = parent.BackgroundColor3
    ImageLabel.ScaleType = Enum.ScaleType.Slice
    ImageLabel.BackgroundTransparency = 1
    ImageLabel.ZIndex = parent.ZIndex - 1
    ImageLabel.Parent = parent
    parent.BackgroundTransparency = 1

    return ImageLabel
end

function RoundedBackingBuilder.CreateTopBacking(self, parent)
    local Backing = self:CreateBacking(parent)

    Backing.ImageRectSize = Vector2.new(20, 16)
    Backing.SliceCenter = Rect.new(4, 4, 16, 16)

    return Backing
end

function RoundedBackingBuilder.CreateShadow(self, backing)
    local ImageLabel = Instance.new("ImageLabel")

    ImageLabel.Name = "Shadow"
    ImageLabel.Size = UDim2.new(1, 6, 1, 6)
    ImageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
    ImageLabel.Position = UDim2.new(0.5, 0, 0.5, 1)
    ImageLabel.Image = "rbxassetid://735644155"
    ImageLabel.SliceCenter = Rect.new(16, 16, 64, 64)
    ImageLabel.ImageColor3 = Color3.new(0, 0, 0)
    ImageLabel.ScaleType = Enum.ScaleType.Slice
    ImageLabel.BackgroundTransparency = 1
    ImageLabel.ImageTransparency = 0.7
    ImageLabel.ZIndex = backing.ZIndex - 1
    ImageLabel.Parent = backing.Parent

    return ImageLabel
end

function RoundedBackingBuilder.Create(p4, parent)
    local Backing = p4:CreateBacking(parent)
    p4:CreateShadow(Backing)

    return Backing
end

return RoundedBackingBuilder
