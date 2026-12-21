local CmdrGuiUtils = {}

function CmdrGuiUtils.frame(parent)
    local ScrollingFrame = Instance.new("ScrollingFrame")

    ScrollingFrame.BackgroundColor3 = Color3.fromRGB(17, 17, 17)
    ScrollingFrame.BackgroundTransparency = 1
    ScrollingFrame.BorderSizePixel = 0
    ScrollingFrame.CanvasSize = UDim2.new(0, 0, 0, 100)
    ScrollingFrame.Name = "Frame"
    ScrollingFrame.Position = UDim2.new(0, 0, 0, 0)
    ScrollingFrame.ScrollBarThickness = 6
    ScrollingFrame.ScrollingDirection = Enum.ScrollingDirection.Y
    ScrollingFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    ScrollingFrame.Selectable = false
    ScrollingFrame.Size = UDim2.new(1, 0, 1, 0)
    ScrollingFrame.Visible = false
    ScrollingFrame.Parent = parent

    local UIListLayout = Instance.new("UIListLayout")

    UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
    UIListLayout.Parent = ScrollingFrame

    local TextBox = Instance.new("TextBox")

    TextBox.ClearTextOnFocus = false
    TextBox.PlaceholderText = ""
    TextBox.TextEditable = false
    TextBox.AutoLocalize = false
    TextBox.Selectable = false
    TextBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    TextBox.BackgroundTransparency = 1
    TextBox.Font = Enum.Font.Code
    TextBox.AutomaticSize = Enum.AutomaticSize.Y
    TextBox.Name = "Line"
    TextBox.Size = UDim2.new(1, 0, 0, 20)
    TextBox.TextColor3 = Color3.fromRGB(255, 255, 255)
    TextBox.TextSize = 14
    TextBox.TextWrapped = true
    TextBox.TextXAlignment = Enum.TextXAlignment.Left
    TextBox.Parent = ScrollingFrame

    local UIPadding = Instance.new("UIPadding")

    UIPadding.PaddingBottom = UDim.new(0, 10)
    UIPadding.PaddingLeft = UDim.new(0, 10)
    UIPadding.PaddingRight = UDim.new(0, 10)
    UIPadding.PaddingTop = UDim.new(0, 10)
    UIPadding.Parent = ScrollingFrame

    local Frame = Instance.new("Frame")

    Frame.BackgroundTransparency = 1
    Frame.LayoutOrder = 999999999
    Frame.Name = "Entry"
    Frame.Size = UDim2.new(1, 0, 0, 20)
    Frame.Parent = ScrollingFrame

    local UIListLayout2 = Instance.new("UIListLayout")

    UIListLayout2.FillDirection = Enum.FillDirection.Horizontal
    UIListLayout2.SortOrder = Enum.SortOrder.LayoutOrder
    UIListLayout2.Padding = UDim.new(0, 7)
    UIListLayout2.Parent = Frame

    local TextBox2 = Instance.new("TextBox")

    TextBox2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    TextBox2.BackgroundTransparency = 1
    TextBox2.ClearTextOnFocus = false
    TextBox2.Font = Enum.Font.Code
    TextBox2.LayoutOrder = 999999999
    TextBox2.Position = UDim2.new(0, 140, 0, 0)
    TextBox2.Size = UDim2.new(1, 0, 0, 20)
    TextBox2.Text = "x"
    TextBox2.TextColor3 = Color3.fromRGB(255, 255, 255)
    TextBox2.TextSize = 14
    TextBox2.TextXAlignment = Enum.TextXAlignment.Left
    TextBox2.Selectable = false
    TextBox2.AutoLocalize = false
    TextBox2.Parent = Frame

    local TextLabel = Instance.new("TextLabel")

    TextLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    TextLabel.BackgroundTransparency = 1
    TextLabel.Font = Enum.Font.Code
    TextLabel.Size = UDim2.new(0, 0, 0, 20)
    TextLabel.AutomaticSize = Enum.AutomaticSize.X
    TextLabel.Text = ""
    TextLabel.TextColor3 = Color3.fromRGB(255, 223, 93)
    TextLabel.TextSize = 14
    TextLabel.TextXAlignment = Enum.TextXAlignment.Left
    TextLabel.AutoLocalize = false
    TextLabel.Parent = Frame

    return ScrollingFrame
end

function CmdrGuiUtils.autocomplete(parent)
    local ScrollingFrame = Instance.new("ScrollingFrame")

    ScrollingFrame.CanvasSize = UDim2.new()
    ScrollingFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    ScrollingFrame.BackgroundColor3 = Color3.fromRGB(59, 59, 59)
    ScrollingFrame.BackgroundTransparency = 0.5
    ScrollingFrame.BorderSizePixel = 0
    ScrollingFrame.Name = "Autocomplete"
    ScrollingFrame.Position = UDim2.new(0, 167, 0, 75)
    ScrollingFrame.Size = UDim2.new(0, 200, 0, 200)
    ScrollingFrame.Visible = false
    ScrollingFrame.Parent = parent

    local UIListLayout = Instance.new("UIListLayout")

    UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
    UIListLayout.Parent = ScrollingFrame

    local Frame = Instance.new("Frame")

    Frame.BackgroundColor3 = Color3.fromRGB(59, 59, 59)
    Frame.BackgroundTransparency = 0.2
    Frame.BorderSizePixel = 0
    Frame.LayoutOrder = -2
    Frame.Name = "Title"
    Frame.Size = UDim2.new(1, 0, 0, 40)
    Frame.Parent = ScrollingFrame

    local Frame2 = Instance.new("Frame")

    Frame2.BackgroundColor3 = Color3.fromRGB(59, 59, 59)
    Frame2.BackgroundTransparency = 0.2
    Frame2.BorderSizePixel = 0
    Frame2.LayoutOrder = -1
    Frame2.Name = "Description"
    Frame2.Size = UDim2.new(1, 0, 0, 20)
    Frame2.Parent = ScrollingFrame

    local TextButton = Instance.new("TextButton")

    TextButton.BackgroundColor3 = Color3.fromRGB(59, 59, 59)
    TextButton.BackgroundTransparency = 0.5
    TextButton.BorderSizePixel = 0
    TextButton.Font = Enum.Font.Code
    TextButton.Size = UDim2.new(1, 0, 0, 30)
    TextButton.Text = ""
    TextButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    TextButton.TextSize = 14
    TextButton.TextXAlignment = Enum.TextXAlignment.Left
    TextButton.Parent = ScrollingFrame

    local TextLabel = Instance.new("TextLabel")

    TextLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    TextLabel.BackgroundTransparency = 1
    TextLabel.Font = Enum.Font.SourceSansBold
    TextLabel.Name = "Field"
    TextLabel.Size = UDim2.new(0, 37, 1, 0)
    TextLabel.Text = "from"
    TextLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    TextLabel.TextSize = 20
    TextLabel.TextXAlignment = Enum.TextXAlignment.Left
    TextLabel.Parent = Frame

    local UIPadding = Instance.new("UIPadding")

    UIPadding.PaddingLeft = UDim.new(0, 10)
    UIPadding.Parent = Frame

    local TextLabel2 = Instance.new("TextLabel")

    TextLabel2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    TextLabel2.BackgroundTransparency = 1
    TextLabel2.Font = Enum.Font.SourceSansLight
    TextLabel2.Name = "Label"
    TextLabel2.Size = UDim2.new(1, 0, 1, 0)
    TextLabel2.Text = "The players to teleport. The players to teleport. The players to teleport. The players to teleport. "
    TextLabel2.TextColor3 = Color3.fromRGB(255, 255, 255)
    TextLabel2.TextSize = 16
    TextLabel2.TextWrapped = true
    TextLabel2.TextXAlignment = Enum.TextXAlignment.Left
    TextLabel2.TextYAlignment = Enum.TextYAlignment.Top
    TextLabel2.Parent = Frame2

    local UIPadding2 = Instance.new("UIPadding")

    UIPadding2.PaddingBottom = UDim.new(0, 10)
    UIPadding2.PaddingLeft = UDim.new(0, 10)
    UIPadding2.PaddingRight = UDim.new(0, 10)
    UIPadding2.Parent = Frame2

    local TextLabel3 = Instance.new("TextLabel")

    TextLabel3.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    TextLabel3.BackgroundTransparency = 1
    TextLabel3.Font = Enum.Font.Code
    TextLabel3.Name = "Typed"
    TextLabel3.Size = UDim2.new(1, 0, 1, 0)
    TextLabel3.Text = "Lab"
    TextLabel3.TextColor3 = Color3.fromRGB(131, 222, 255)
    TextLabel3.TextSize = 14
    TextLabel3.TextXAlignment = Enum.TextXAlignment.Left
    TextLabel3.Parent = TextButton

    local UIPadding3 = Instance.new("UIPadding")

    UIPadding3.PaddingLeft = UDim.new(0, 10)
    UIPadding3.Parent = TextButton

    local TextLabel4 = Instance.new("TextLabel")

    TextLabel4.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    TextLabel4.BackgroundTransparency = 1
    TextLabel4.Font = Enum.Font.Code
    TextLabel4.Name = "Suggest"
    TextLabel4.Size = UDim2.new(1, 0, 1, 0)
    TextLabel4.Text = "   el"
    TextLabel4.TextColor3 = Color3.fromRGB(255, 255, 255)
    TextLabel4.TextSize = 14
    TextLabel4.TextXAlignment = Enum.TextXAlignment.Left
    TextLabel4.Parent = TextButton

    local TextLabel5 = Instance.new("TextLabel")

    TextLabel5.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    TextLabel5.BackgroundTransparency = 1
    TextLabel5.BorderColor3 = Color3.fromRGB(255, 153, 153)
    TextLabel5.Font = Enum.Font.SourceSans
    TextLabel5.Name = "Type"
    TextLabel5.Position = UDim2.new(1, 0, 0, 0)
    TextLabel5.Size = UDim2.new(0, 0, 1, 0)
    TextLabel5.Text = ": Players"
    TextLabel5.TextColor3 = Color3.fromRGB(255, 255, 255)
    TextLabel5.TextSize = 15
    TextLabel5.TextXAlignment = Enum.TextXAlignment.Left
    TextLabel5.Parent = TextLabel

    return ScrollingFrame
end

return CmdrGuiUtils
