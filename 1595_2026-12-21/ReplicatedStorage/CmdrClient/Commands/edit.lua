local Players = game:GetService("Players")
local t1 = {
    BackgroundTransparency = 0.05,
    BorderSizePixel = 20,
    ClearTextOnFocus = false,
    MultiLine = true,
    TextWrapped = true,
    TextSize = 18,
    TextXAlignment = "Left",
    TextYAlignment = "Top",
    AutoLocalize = false,
    PlaceholderText = "Right click to exit",
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = Color3.fromRGB(17, 17, 17),
    BorderColor3 = Color3.fromRGB(17, 17, 17),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    Size = UDim2.new(0.5, 0, 0.4, 0),
    Font = Enum.Font.Code,
    TextColor3 = Color3.fromRGB(241, 241, 241)
}
local v1

return {
    Name = "edit",
    Description = "Edit text in a TextBox",
    Group = "DefaultUtil",
    Aliases = {},
    Args = {
        {
            Type = "string",
            Name = "Input text",
            Description = "The text you wish to edit",
            Default = ""
        },
        {
            Type = "string",
            Name = "Delimiter",
            Description = "The character that separates each line",
            Default = ","
        }
    },
    ClientRun = function(context, str, p1)
        v1 = v1 or context.Cmdr.Util.Mutex()

        local v2 = v1()

        context:Reply("Right-click on the text area to exit.", Color3.fromRGB(158, 158, 158))

        local ScreenGui = Instance.new("ScreenGui")

        ScreenGui.Name = "CmdrEditBox"
        ScreenGui.DisplayOrder = 100
        ScreenGui.ResetOnSpawn = false

        local TextBox = Instance.new("TextBox")

        for key, value in pairs(t1) do
            TextBox[key] = value
        end

        TextBox.Text = str:gsub(p1, "\n")
        TextBox.Parent = ScreenGui
        ScreenGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

        local thread = coroutine.running()

        TextBox.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton2 then
                local str = TextBox.Text:gsub("\r", "")

                coroutine.resume(thread, str:gsub("\n", p1))
                ScreenGui:Destroy()
                v2()
            end
        end)

        return coroutine.yield()
    end
}
