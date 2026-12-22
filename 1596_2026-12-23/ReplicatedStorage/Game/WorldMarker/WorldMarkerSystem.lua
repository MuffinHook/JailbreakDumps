local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HudVisibility = require(ReplicatedStorage.App.HudVisibility)
local LocalPlayer = Players.LocalPlayer
local WorldMarkerGroup = require(script.Parent.WorldMarkerGroup)
local WorldMarkerSystem = {}

WorldMarkerSystem.Gui = nil
WorldMarkerSystem._listGroup = {}

local n1 = 0

local function apply()
    if WorldMarkerSystem.gui then
        WorldMarkerSystem.gui.Enabled = n1 == 0 and not HudVisibility.isHidden()
    end
end

function WorldMarkerSystem.pushHide()
    n1 += 1

    if WorldMarkerSystem.gui then
        WorldMarkerSystem.gui.Enabled = n1 == 0 and not HudVisibility.isHidden()
    end

    local v1 = false

    return function()
        if v1 then
            return
        end

        v1 = true
        n1 -= 1

        if WorldMarkerSystem.gui then
            WorldMarkerSystem.gui.Enabled = n1 == 0 and not HudVisibility.isHidden()
        end
    end
end

function WorldMarkerSystem.addGroup(group)
    assert(group.__ClassName == WorldMarkerGroup.__ClassName)
    table.insert(WorldMarkerSystem._listGroup, group)
end

function WorldMarkerSystem.init()
    local ScreenGui = Instance.new("ScreenGui")

    ScreenGui.Name = "WorldMarkersGui"
    ScreenGui.Parent = LocalPlayer.PlayerGui
    ScreenGui.IgnoreGuiInset = true
    WorldMarkerSystem.gui = ScreenGui

    if WorldMarkerSystem.gui then
        WorldMarkerSystem.gui.Enabled = n1 == 0 and not HudVisibility.isHidden()
    end

    HudVisibility.changed:Connect(apply)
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
