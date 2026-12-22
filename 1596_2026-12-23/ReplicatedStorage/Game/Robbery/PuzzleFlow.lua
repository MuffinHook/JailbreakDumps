local GuiService = game:GetService("GuiService")
local LocalPlayer = game:GetService("Players").LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("RunService")
local Maid = require(ReplicatedStorage.Std.Maid)
local UserInputService = game:GetService("UserInputService")
local ChatUtils = require(ReplicatedStorage.Chat.ChatUtils)
local random = Random.new()
local t1 = {
    Index = 1,
    BaseColors = {
        Color3.new(1, 0, 0),
        Color3.fromRGB(0, 120, 255),
        Color3.fromRGB(189, 0, 255),
        Color3.fromRGB(255, 154, 0),
        Color3.fromRGB(1, 255, 31),
        Color3.fromRGB(227, 255, 0)
    },
    Reset = function(self)
        self.Index = 1
    end
}

function t1.NextColor(self)
    if self.Index >= #self.BaseColors then
        return Color3.fromHSV(random:NextNumber(), 1, 1)
    end

    local Index = self.Index

    self.Index += 1

    return self.BaseColors[Index]
end

local function MakeTable(count, p3)
    local table = {}

    for i = 1, p3 do
        table[i] = {}

        for j = 1, count do
            table[i][j] = 0
        end
    end

    return table
end

local t2 = { 0, 1, 0, -1 }
local t3 = { -1, 0, 1, 0 }

local function IsInside(p4, p5, p6)
    local v1 = #p4
    local v2 = #p4[1]

    return p5 >= 1 and p5 <= v2 and p6 >= 1 and p6 <= v1
end

local function IsFilled(p7)
    local count = #p7
    local v3 = #p7[1]

    for i = 1, count do
        for j = 1, v3 do
            if p7[i][j] < 0 then
                return false
            end
        end
    end

    return true
end

local function IsNextTo(p8, p9, p10, p11)
    return p8 == p10 + 1 and p9 == p11
        or p8 == p10 - 1 and p9 == p11
        or p8 == p10 and p9 == p11 + 1
        or p8 == p10 and p9 == p11 - 1
end

local FlowGui = ReplicatedStorage.Resource.FlowGui
local t4 = {}

t4.IsOpen = false
t4.Maid = nil
t4.OnFilled = nil

function t4.SetGrid(p12, flowId, grid)
    p12.FlowId = flowId
    p12.Grid = grid

    local count = #grid
    local v4 = #grid[1]

    p12.GridClean = MakeTable(v4, count)

    for i = 1, count do
        for j = 1, v4 do
            p12.GridClean[i][j] = p12.Grid[i][j]
        end
    end

    t1:Reset()
    p12.Colors = {}
end

function t4.ResetAlpha(p13, coord)
    assert(coord)

    local count = #p13.Grid
    local v5 = #p13.Grid[1]

    for i = 1, count do
        for j = 1, v5 do
            if p13.Grid[i][j] == coord then
                p13.Grid[i][j] = p13.GridClean[i][j]
            end
        end
    end
end

function t4.Reset(p14)
    if p14.Grid == nil then
        return false
    end

    local count = #p14.Grid
    local v6 = #p14.Grid[1]

    for i = 1, count do
        for j = 1, v6 do
            p14.Grid[i][j] = p14.GridClean[i][j]
        end
    end
end

t4.Colors = {}

function t4.Draw(p15)
    local count = #p15.Grid
    local v7 = #p15.Grid[1]

    for i = 1, count do
        for j = 1, v7 do
            local name = ("%d.%d"):format(j, i)
            local child = FlowGui.Board.Inner:FindFirstChild(name)

            if child == nil then
                child = Instance.new("TextLabel")
                child.Name = name
                child.BorderSizePixel = 0
                child.BackgroundTransparency = 0
                child.TextSize = 20
                child.TextColor3 = Color3.new(0.1, 0.1, 0.1)
                child.Size = UDim2.new(1 / v7 * 0.5, 0, 1 / count * 0.5, 0)
                child.AnchorPoint = Vector2.new(0.5, 0.5)
                child.Position = UDim2.new((j - 1 + 0.5) / v7, 0, (i - 1 + 0.5) / count, 0)
                child.Parent = FlowGui.Board.Inner
            end

            local v8 = p15.Grid[i][j]

            if v8 >= 0 then
                local color = p15.Colors[v8]

                if color == nil then
                    color = t1:NextColor()
                    p15.Colors[v8] = color
                end

                child.BackgroundColor3 = color
            else
                child.BackgroundColor3 = Color3.new(0.1, 0.1, 0.1)
            end

            local text = p15.Grid[i][j]

            if text >= 0 then
                child.Text = text
            else
                child.Text = ""
            end
        end
    end
end

function t4.GetCoordFromMouse(p16, p17)
    local Inner = FlowGui.Board.Inner
    local AbsolutePosition = Inner.AbsolutePosition
    local AbsoluteSize = Inner.AbsoluteSize
    local X = p17.X
    local Y = p17.Y
    local v9 = X - AbsolutePosition.X
    local v10 = Y - AbsolutePosition.Y
    local X2 = AbsoluteSize.X
    local Y2 = AbsoluteSize.Y
    local v11 = #p16.Grid
    local v12 = #p16.Grid[1]
    local v13 = math.clamp(math.floor(v12 * v9 / X2) + 1, 1, v12)
    local v14 = math.clamp(math.floor(v11 * v10 / Y2) + 1, 1, v11)

    return v13, v14, p16.Grid[v14][v13]
end

function t4.Show(p18)
    if p18.IsOpen then
        warn("Board was already.. attempting to remedy..")
        t4:Reset()
        t4:Hide()
    end

    assert(p18.IsOpen == false)
    p18.IsOpen = true
    FlowGui.Parent = LocalPlayer.PlayerGui
    p18.Maid = Maid.new()

    if UserInputService.GamepadEnabled then
        ChatUtils.setEnabled(false)
    end

    p18.Maid:GiveTask(function()
        if UserInputService.GamepadEnabled then
            ChatUtils.setEnabled(true)
        end
    end)

    local Coord, Coord_2_2, Coord2, Coord3, Coord4
    local started = false

    local function TouchStart(p19)
        local Coord5, Coord6, Coord7 = p18:GetCoordFromMouse(p19)
        local Grid = p18.Grid
        local v15 = #Grid
        local v16 = #Grid[1]

        if (Coord5 >= 1 and Coord5 <= v16 and Coord6 >= 1 and Coord6 <= v15) == false or Coord7 < 0 then
            return false
        end

        Coord2 = Coord5
        Coord3 = Coord6
        Coord4 = Coord7
        Coord = Coord2
        Coord_2_2 = Coord3
        p18:ResetAlpha(Coord4)
        p18:Draw()
        started = true
    end

    local function TouchStop(_)
        if started == false then
            return false
        end

        started = false

        if Coord2 == Coord and Coord3 == Coord_2_2 then
            p18:ResetAlpha(Coord4)
        else
            local v17 = false

            for i = 1, 4 do
                local v18 = Coord2 + t2[i]
                local v19 = Coord3 + t3[i]
                local Grid = p18.Grid
                local v20 = #Grid
                local v21 = #Grid[1]

                if v18 >= 1
                    and v18 <= v21
                    and v19 >= 1
                    and v19 <= v20
                    and p18.GridClean[v19][v18] == Coord4
                    and (v18 ~= Coord or v19 ~= Coord_2_2) then
                    v17 = true
                end
            end

            if v17 == false then
                p18:ResetAlpha(Coord4)
            else
                if p18.OnConnection == nil then
                    error("No OnConnection function set!")
                end

                p18.OnConnection()
            end
        end

        p18:Draw()
    end

    local function TouchMove(p21)
        if started then
            local Coord7, Coord5, Coord6 = p18:GetCoordFromMouse(p21)
            local v22 = Coord2
            local v23 = Coord3

            if (Coord7 == v22 + 1 and Coord5 == v23
                or Coord7 == v22 - 1 and Coord5 == v23
                or Coord7 == v22 and Coord5 == v23 + 1 or Coord7 == v22 and Coord5 == v23 - 1) == false then
                return false
            end

            if (Coord7 ~= Coord2 or Coord5 ~= Coord3) and Coord6 < 0 then
                p18.Grid[Coord5][Coord7] = Coord4
                Coord2 = Coord7
                Coord3 = Coord5
                p18:Draw()
            end
        end
    end

    local function connectBoardInput()
        p18.Maid:GiveTask(FlowGui.Board.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                TouchStart(input.Position)
            end
        end))
        p18.Maid:GiveTask(FlowGui.Board.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                TouchStop(input.Position)
            end
        end))
        p18.Maid:GiveTask(FlowGui.Board.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch then
                TouchMove(input.Position)
            end
        end))
    end

    task.defer(function()
        if p18.IsOpen and p18.Maid then
            connectBoardInput()
        end
    end)
    p18.Maid:GiveTask(FlowGui.Board.Reset.MouseButton1Down:Connect(function()
        p18:Reset()
        p18:Draw()
    end))
    p18.Maid:GiveTask(FlowGui.Board.Cancel.MouseButton1Down:Connect(function()
        p18:Hide()
    end))
    t4:Draw()

    if not GuiService.AutoSelectGuiEnabled and UserInputService:GetLastInputType() == Enum.UserInputType.Gamepad1 then
        local Humanoid = LocalPlayer.Character:WaitForChild("Humanoid")

        p18.Maid:GiveTask(Humanoid.Changed:connect(function()
            Humanoid.Jump = false
        end))

        local n1 = 1
        local n2 = 1
        local child

        local function UpdateGamepadSelection()
            local v24 = #p18.Grid
            local v25 = #p18.Grid[1]

            if n1 < 1 then
                n1 = 1
            end

            if v25 < n1 then
                n1 = v25
            end

            if n2 < 1 then
                n2 = 1
            end

            if v24 < n2 then
                n2 = v24
            end

            if child then
                child.Size = UDim2.new(1 / v25 * 0.5, 0, 1 / v24 * 0.5, 0)
            end

            local name = ("%d.%d"):format(n1, n2)
            local child2 = FlowGui.Board.Inner:FindFirstChild(name)

            assert(child2)
            child2.Size = UDim2.new(1 / v25 * 0.75, 0, 1 / v24 * 0.75, 0)
            child = child2
            TouchMove(child2.AbsolutePosition + child2.AbsoluteSize * 0.5)
        end

        p18.Maid:GiveTask(UserInputService.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Gamepad1 then
                if input.KeyCode == Enum.KeyCode.DPadUp then
                    n2 -= 1
                    UpdateGamepadSelection()
                elseif input.KeyCode == Enum.KeyCode.DPadDown then
                    n2 += 1
                    UpdateGamepadSelection()
                elseif input.KeyCode == Enum.KeyCode.DPadLeft then
                    n1 -= 1
                    UpdateGamepadSelection()
                elseif input.KeyCode == Enum.KeyCode.DPadRight then
                    n1 += 1
                    UpdateGamepadSelection()
                elseif input.KeyCode == Enum.KeyCode.ButtonA then
                    local name = ("%d.%d"):format(n1, n2)
                    local child = FlowGui.Board.Inner:FindFirstChild(name)

                    TouchStart(child.AbsolutePosition + child.AbsoluteSize * 0.5)
                end
            end
        end))
        p18.Maid:GiveTask(UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.ButtonA then
                local name = ("%d.%d"):format(n1, n2)
                local child = FlowGui.Board.Inner:FindFirstChild(name)

                TouchStop(child.AbsolutePosition + child.AbsoluteSize * 0.5)
            end
        end))
        UpdateGamepadSelection()
    end
end

function t4.Hide(p22)
    assert(p22.IsOpen == true)
    FlowGui.Parent = script
    FlowGui.Board.Inner:ClearAllChildren()
    assert(p22.Maid)
    p22.Maid:Destroy()
    p22.Maid = nil
    p22.IsOpen = false
end

local Event, em

return {
    Init = function(p23)
        local Event2 = p23.Event
        local em2 = p23.em

        Event = Event2
        em = em2

        function t4.OnConnection()
            -- decoded: "wydtov5e"
            Event:FireServer(
                "w" .. ("p92votdyig5d"):sub(4, 8):reverse():reverse():reverse() .. "" .. "5e",
                t4.FlowId,
                t4.Grid
            )
        end

        function em.trxtxpt3(flowId, grid)
            t4:SetGrid(flowId, grid)
            t4:Show()
        end

        function em.kmxng4k6(p24)
            if t4.IsOpen and (p24 == nil or t4.FlowId == p24) then
                t4:Reset()
                t4:Hide()
            end
        end
    end
}
