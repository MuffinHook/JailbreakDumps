local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Roact = require(ReplicatedStorage.Roact)
local ControllerImage = require(ReplicatedStorage.ControllerImage)
local InputUtils = require(ReplicatedStorage.Std.InputUtils)
local RegionUtils = require(ReplicatedStorage.Std.Region.RegionUtils)
local ActionButtonService = require(ReplicatedStorage.ActionButton.ActionButtonService)
local InputUtils2 = require(ReplicatedStorage.ActionButton.UI.InputUtils)
local DefaultActions = require(ReplicatedStorage.Game.DefaultActions)
local PlayerUtils = require(ReplicatedStorage.Game.PlayerUtils)
local Settings = require(ReplicatedStorage.Resource.Settings)
local RobberyConsts = require(ReplicatedStorage.Robbery.RobberyConsts)
local RobberyUtils = require(ReplicatedStorage.Robbery.RobberyUtils)
local CharacterUtil = require(ReplicatedStorage.Game.CharacterUtil)
local JewelryUtils = require(script.Parent.JewelryUtils)
local LocalPlayer = Players.LocalPlayer
local color = Color3.fromRGB(177, 195, 216)
local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
local JewelryPunchHintSystem = {}
local self = setmetatable({}, {
    __mode = "k"
})
local self2 = setmetatable({}, {
    __mode = "k"
})
local boxes
local proxy = newproxy()
local t1 = {
    name = "JewelryPunchHint",
    studsOffsetWorldSpace = Vector3.new(0, 2.5, 0),
    actionButton = DefaultActions.punchButton
}
local t2 = {
    name = "JewelryCrawlHint",
    studsOffsetWorldSpace = Vector3.new(2, 0, 7),
    actionButton = DefaultActions.crawlButton
}
local t3 = { t1, t2 }

local function getStore(p1)
    local v1 = self[p1]

    if v1 then
        return v1
    end

    local Boxes = p1:FindFirstChild("Boxes")
    local Root = p1:FindFirstChild("Root")

    if not Boxes or not Root then
        return nil
    end

    local store = {
        boxes = {},
        root = Root,
        regions = {},
        windows = {}
    }

    for _, child in Boxes:GetChildren() do
        if child:IsA("BasePart") then
            table.insert(store.boxes, child)
        end
    end

    for _, child in p1:GetChildren() do
        if child:IsA("BasePart") and child.Name == "Region" then
            table.insert(store.regions, child)
        elseif child:IsA("Model") and child.Name == "WindowEntry" then
            local LaserWindowFull = child:FindFirstChild("LaserWindowFull")

            if LaserWindowFull then
                table.insert(store.windows, LaserWindowFull)
            end
        end
    end

    self[p1] = store

    return store
end

local function isGlassBroken(broken)
    for _, window in broken.windows do
        if window.Transparency >= 1 then
            return true
        end
    end

    return false
end

local function isInside(p2, p3)
    for _, region in p2.regions do
        if RegionUtils.isPointInPart(region, p3) then
            return true
        end
    end

    return false
end

local function findBoxes(rootPart)
    local Jewelrys = workspace:FindFirstChild("Jewelrys")

    if not Jewelrys then
        return nil, nil
    end

    local Position = rootPart.Position
    local v2, v3

    for _, child in Jewelrys:GetChildren() do
        if child:IsA("Model") then
            local status = RobberyUtils.getStatus(child)

            if status == RobberyConsts.ENUM_STATUS.OPENED or status == RobberyConsts.ENUM_STATUS.STARTED then
                local store = getStore(child)

                if store then
                    for _, window in store.windows do
                        if window.Transparency >= 1 then
                            v2 = true

                            if v2 and not ((store.root.Position - Position).Magnitude >= JewelryUtils.PUNCH_STORE_RANGE) then
                                for _, region in store.regions do
                                    if RegionUtils.isPointInPart(region, Position) then
                                        v3 = true

                                        if v3 then
                                            local closestBox = JewelryUtils.getClosestBox(store.boxes, rootPart.CFrame)

                                            if closestBox
                                                and (closestBox.Position - Position).Magnitude >= JewelryUtils.PUNCH_PLAYER_RANGE then
                                                closestBox = nil
                                            end

                                            if closestBox then
                                                return closestBox, closestBox
                                            end

                                            local box
                                            local n1 = 20

                                            for _, box2 in store.boxes do
                                                local distance = (box2.Position - Position).Magnitude

                                                if distance < n1 and (box2:GetAttribute("Health") or 0) > 0 then
                                                    box = box2
                                                    n1 = distance
                                                end
                                            end

                                            local v4

                                            return nil, box
                                        end

                                        --[[ unverified: irreducible region — fallback structurer emitted blocks [31] ]]
                                        --[[ end unverified ]]
                                    end
                                end

                                v3 = false

                                if v3 then
                                    local closestBox = JewelryUtils.getClosestBox(store.boxes, rootPart.CFrame)

                                    if closestBox
                                        and (closestBox.Position - Position).Magnitude >= JewelryUtils.PUNCH_PLAYER_RANGE then
                                        closestBox = nil
                                    end

                                    if closestBox then
                                        return closestBox, closestBox
                                    end

                                    box = nil
                                    n1 = 20

                                    for _, box2 in store.boxes do
                                        local distance = (box2.Position - Position).Magnitude

                                        if distance < n1 and (box2:GetAttribute("Health") or 0) > 0 then
                                            box = box2
                                            n1 = distance
                                        end
                                    end

                                    local v4

                                    return nil, box
                                end
                            end

                            --[[ unverified: irreducible region — fallback structurer emitted blocks [31] ]]
                            --[[ end unverified ]]
                        end
                    end

                    v2 = false

                    if v2 and not ((store.root.Position - Position).Magnitude >= JewelryUtils.PUNCH_STORE_RANGE) then
                        for _, region in store.regions do
                            if RegionUtils.isPointInPart(region, Position) then
                                v3 = true

                                if v3 then
                                    local closestBox = JewelryUtils.getClosestBox(store.boxes, rootPart.CFrame)

                                    if closestBox
                                        and (closestBox.Position - Position).Magnitude >= JewelryUtils.PUNCH_PLAYER_RANGE then
                                        closestBox = nil
                                    end

                                    if closestBox then
                                        return closestBox, closestBox
                                    end

                                    box = nil
                                    n1 = 20

                                    for _, box2 in store.boxes do
                                        local distance = (box2.Position - Position).Magnitude

                                        if distance < n1 and (box2:GetAttribute("Health") or 0) > 0 then
                                            box = box2
                                            n1 = distance
                                        end
                                    end

                                    local v4

                                    return nil, box
                                end

                                --[[ unverified: irreducible region — fallback structurer emitted blocks [31] ]]
                                --[[ end unverified ]]
                            end
                        end

                        v3 = false

                        if v3 then
                            local closestBox = JewelryUtils.getClosestBox(store.boxes, rootPart.CFrame)

                            if closestBox
                                and (closestBox.Position - Position).Magnitude >= JewelryUtils.PUNCH_PLAYER_RANGE then
                                closestBox = nil
                            end

                            if closestBox then
                                return closestBox, closestBox
                            end

                            box = nil
                            n1 = 20

                            for _, box2 in store.boxes do
                                local distance = (box2.Position - Position).Magnitude

                                if distance < n1 and (box2:GetAttribute("Health") or 0) > 0 then
                                    box = box2
                                    n1 = distance
                                end
                            end

                            return nil, box
                        end
                    end
                end
            end
        end
    end

    return nil, nil
end

local function findCrawlWindow(rootPart)
    local Jewelrys = workspace:FindFirstChild("Jewelrys")

    if not Jewelrys then
        return nil
    end

    local Position = rootPart.Position
    local crawlWindow
    local n2 = (1/0)
    local v5

    for _, child in Jewelrys:GetChildren() do
        if child:IsA("Model") then
            local status = RobberyUtils.getStatus(child)

            if status == RobberyConsts.ENUM_STATUS.OPENED or status == RobberyConsts.ENUM_STATUS.STARTED then
                local store = getStore(child)

                if store then
                    for _, region in store.regions do
                        if RegionUtils.isPointInPart(region, Position) then
                            v5 = true

                            if not v5 then
                                for _, window in store.windows do
                                    local distance = (window.Position - Position).Magnitude

                                    if window.Transparency >= 1 and distance < n2 then
                                        crawlWindow = window
                                        n2 = distance
                                    end
                                end
                            end

                            --[[ unverified: irreducible region — fallback structurer emitted blocks [18] ]]
                            --[[ end unverified ]]
                        end
                    end

                    v5 = false

                    if not v5 then
                        for _, window in store.windows do
                            local distance = (window.Position - Position).Magnitude

                            if window.Transparency >= 1 and distance < n2 then
                                crawlWindow = window
                                n2 = distance
                            end
                        end
                    end
                end
            end
        end
    end

    return crawlWindow
end

local function canCrawl()
    return ActionButtonService.enabled and not DefaultActions.crawlButton.disabled and not CharacterUtil.IsCrawling
end

local function canPunch()
    if not ActionButtonService.enabled
        or DefaultActions.punchButton.disabled
        or PlayerUtils.getTeamId(LocalPlayer) ~= Settings.EnumTeam.Criminal then
        return false
    end

    return true
end

local function getRootPart()
    local Character = LocalPlayer.Character
    local v6 = Character and Character:FindFirstChildOfClass("Humanoid")

    return if v6 and not (v6.Health <= 0) then v6.RootPart else nil
end

local function updateInputKey(p4)
    if not p4.gui then
        return
    end

    local bestKeyCode = InputUtils2.getBestKeyCode(p4.actionButton.keyCodes, InputUtils.getPlatformSpecificInputType())

    if bestKeyCode == p4.shownKeyCode then
        return
    end

    p4.shownKeyCode = bestKeyCode

    if p4.inputImageHandle then
        Roact.unmount(p4.inputImageHandle)
        p4.inputImageHandle = nil
    end

    p4.inputLabel.Visible = false

    if not bestKeyCode then
        return
    end

    if InputUtils2.isGamepadKeyCode(bestKeyCode) then
        p4.inputImageHandle = Roact.mount(
            ControllerImage:GetRoactImageLabel(bestKeyCode, "Dark", {
                Name = "Input",
                ZIndex = 4,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Size = UDim2.fromScale(0.7, 0.7),
                Position = UDim2.fromScale(0.8, 0.8)
            }),
            p4.inputImageHolder
        )
    else
        p4.inputLabel.Text = InputUtils.formatKeyCodeLabel(bestKeyCode)
        p4.inputLabel.Visible = true
    end
end

local function updateAllInputKeys()
    for _, value in t3 do
        updateInputKey(value)
    end
end

local function createGui(p5)
    local BillboardGui = Instance.new("BillboardGui")

    BillboardGui.Name = p5.name
    BillboardGui.Size = UDim2.fromScale(2, 2)
    BillboardGui.SizeOffset = Vector2.zero
    BillboardGui.StudsOffset = Vector3.new(0, 0, 0)
    BillboardGui.StudsOffsetWorldSpace = p5.studsOffsetWorldSpace
    BillboardGui.ExtentsOffset = Vector3.new(0, 0, 0)
    BillboardGui.ExtentsOffsetWorldSpace = Vector3.new(0, 0, 0)
    BillboardGui.MaxDistance = 30
    BillboardGui.LightInfluence = 0
    BillboardGui.Brightness = 2
    BillboardGui.AlwaysOnTop = false
    BillboardGui.ClipsDescendants = true
    BillboardGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    BillboardGui.ResetOnSpawn = false
    BillboardGui.Active = false
    BillboardGui.Enabled = false

    local Frame = Instance.new("Frame")

    Frame.Name = "outer_1"
    Frame.AnchorPoint = Vector2.new(0.5, 0.5)
    Frame.Position = UDim2.fromScale(0.5, 0.5)
    Frame.Size = UDim2.fromScale(1, 1)
    Frame.BackgroundTransparency = 1
    Frame.Parent = BillboardGui

    local UIAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")

    UIAspectRatioConstraint.AspectRatio = 1
    UIAspectRatioConstraint.Parent = Frame

    local Frame2 = Instance.new("Frame")

    Frame2.Name = "Button"
    Frame2.AnchorPoint = Vector2.new(0.5, 0.5)
    Frame2.Position = UDim2.fromScale(0.5, 0.5)
    Frame2.Size = UDim2.fromScale(0.9, 0.9)
    Frame2.BackgroundColor3 = Color3.new(0, 0, 0)
    Frame2.BackgroundTransparency = 0.4
    Frame2.Parent = Frame

    local UICorner = Instance.new("UICorner")

    UICorner.CornerRadius = UDim.new(1, 0)
    UICorner.Parent = Frame2

    local ImageLabel = Instance.new("ImageLabel")

    ImageLabel.Name = "ImageLabel"
    ImageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
    ImageLabel.Position = UDim2.fromScale(0.5, 0.5)
    ImageLabel.Size = UDim2.fromScale(1, 0.8)
    ImageLabel.BackgroundTransparency = 1
    ImageLabel.Image = p5.actionButton.image
    ImageLabel.ImageColor3 = color
    ImageLabel.Parent = Frame2

    local UIAspectRatioConstraint2 = Instance.new("UIAspectRatioConstraint")

    UIAspectRatioConstraint2.Name = "AspectRatio"
    UIAspectRatioConstraint2.AspectRatio = 1
    UIAspectRatioConstraint2.Parent = ImageLabel

    local TextLabel = Instance.new("TextLabel")

    TextLabel.Name = "Input"
    TextLabel.AnchorPoint = Vector2.new(0.5, 0.5)
    TextLabel.Position = UDim2.fromScale(0.9, 0.9)
    TextLabel.Size = UDim2.fromScale(0.5, 0.5)
    TextLabel.BackgroundTransparency = 1
    TextLabel.TextColor3 = color
    TextLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
    TextLabel.TextStrokeTransparency = 0
    TextLabel.FontFace = Font.fromName("Oswald", Enum.FontWeight.Bold)
    TextLabel.TextScaled = true
    TextLabel.ZIndex = 4
    TextLabel.Visible = false
    TextLabel.Parent = Frame2
    p5.gui = BillboardGui
    p5.inputLabel = TextLabel
    p5.inputImageHolder = Frame2
    p5.inputImageHandle = nil
    p5.shownKeyCode = proxy
    updateInputKey(p5)
    BillboardGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local function setHintAdornee(p6, adornee)
    if adornee and (not p6.gui or not p6.gui.Parent) then
        createGui(p6)
    end

    if p6.gui then
        p6.gui.Adornee = adornee
        p6.gui.Enabled = adornee ~= nil
    end
end

local function getHighlight(adornee)
    local v7 = self2[adornee]

    if v7 and v7.Parent then
        return v7
    end

    local SelectionBox = Instance.new("SelectionBox")

    SelectionBox.Name = "JewelryPunchHighlight"
    SelectionBox.Adornee = adornee
    SelectionBox.Color3 = Color3.new(1, 1, 1)
    SelectionBox.SurfaceColor3 = Color3.new(1, 1, 1)
    SelectionBox.LineThickness = 0.04
    SelectionBox.Transparency = 1
    SelectionBox.SurfaceTransparency = 1
    SelectionBox.Parent = adornee
    self2[adornee] = SelectionBox

    return SelectionBox
end

local function setHighlighted(boxes2)
    if boxes2 == boxes then
        return
    end

    if boxes and self2[boxes] then
        TweenService:Create(self2[boxes], tweenInfo2, {
            Transparency = 1,
            SurfaceTransparency = 1
        }):Play()
    end

    boxes = boxes2

    if boxes2 then
        TweenService:Create(getHighlight(boxes2), tweenInfo, {
            Transparency = 0,
            SurfaceTransparency = 0.85
        }):Play()
    end
end

local function update()
    local boxes, adornee
    local Character = LocalPlayer.Character
    local v8 = Character and Character:FindFirstChildOfClass("Humanoid")
    local RootPart = if not v8 or v8.Health <= 0 then nil else v8.RootPart

    if RootPart
        and ActionButtonService.enabled
        and not DefaultActions.punchButton.disabled
        and PlayerUtils.getTeamId(LocalPlayer) == Settings.EnumTeam.Criminal then
        boxes, adornee = findBoxes(RootPart)
    end

    local crawlWindow = if RootPart and ActionButtonService.enabled and not DefaultActions.crawlButton.disabled and not CharacterUtil.IsCrawling then findCrawlWindow(RootPart) else nil

    setHighlighted(boxes)

    if adornee and (not t1.gui or not t1.gui.Parent) then
        createGui(t1)
    end

    if t1.gui then
        t1.gui.Adornee = adornee
        t1.gui.Enabled = adornee ~= nil
    end

    if crawlWindow and (not t2.gui or not t2.gui.Parent) then
        createGui(t2)
    end

    if t2.gui then
        t2.gui.Adornee = crawlWindow
        t2.gui.Enabled = crawlWindow ~= nil
    end
end

function JewelryPunchHintSystem.init()
    InputUtils.onInputTypeChanged:Connect(updateAllInputKeys)
    ActionButtonService.triggerUpdate:Connect(updateAllInputKeys)
    RunService.Heartbeat:Connect(update)
end

return JewelryPunchHintSystem
