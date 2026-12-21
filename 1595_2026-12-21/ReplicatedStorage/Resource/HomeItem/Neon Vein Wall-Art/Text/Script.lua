local Parent = script.Parent
local Color = script.Parent.Color
local color = Color3.fromRGB(50, 0, 0)

while task.wait(0.5) do
    Parent.Color = color
    task.wait(0.5)
    Parent.Color = Color
end
