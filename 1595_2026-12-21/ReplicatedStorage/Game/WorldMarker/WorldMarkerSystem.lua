local RunService = game:GetService("RunService")
local LocalPlayer = game:GetService("Players").LocalPlayer
local WorldMarkerGroup = require(script.Parent.WorldMarkerGroup)
local WorldMarkerSystem = {}

WorldMarkerSystem.Gui = nil
WorldMarkerSystem._listGroup = {}

function WorldMarkerSystem.addGroup(group)
    assert(group.__ClassName == WorldMarkerGroup.__ClassName)
    table.insert(WorldMarkerSystem._listGroup, group)
end

function WorldMarkerSystem.init()
    local ScreenGui = Instance.new("ScreenGui")

    ScreenGui.Name = "WorldMarkersGui"
    ScreenGui.Parent = LocalPlayer.PlayerGui
    ScreenGui.Enabled = true
    ScreenGui.IgnoreGuiInset = true
    WorldMarkerSystem.gui = ScreenGui
    RunService.RenderStepped:Connect(function()
        debug.profilebegin("WorldMarkerSystem Update")

        for _, group in ipairs(WorldMarkerSystem._listGroup) do
            if group._enabled then
                group:Update()
            end
        end

        debug.profileend()
    end)
end

return WorldMarkerSystem
