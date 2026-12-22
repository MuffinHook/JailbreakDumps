game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")
local Interval = require(ReplicatedStorage.Std.Interval)
local Maid = require(ReplicatedStorage.Std.Maid)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local TopExpBoard = {}

TopExpBoard.__index = TopExpBoard

function TopExpBoard.new(p1)
    local self = {}

    setmetatable(self, TopExpBoard)
    self._maid = Maid.new()
    self._maid:GiveTask(RxInstanceUtils.observeOneChildNamed(p1, "BoardGui", function(boardGui, maid)
        local Container = boardGui:WaitForChild("Container")
        local UIListLayout = Container:WaitForChild("UIListLayout")

        local function resize()
            Container.Size = UDim2.new(1, 0, 0, UIListLayout.AbsoluteContentSize.Y)
        end

        Container.Size = UDim2.new(1, 0, 0, UIListLayout.AbsoluteContentSize.Y)
        maid:GiveTask(UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(resize))

        local function scrollY(p2)
            Container.Position = UDim2.new(0, 0, 0, -p2)
        end

        local n1 = 0

        Interval.every(5):Connect(function()
            local Y = boardGui.AbsoluteSize.Y
            local Y2 = Container.AbsoluteSize.Y
            local v1 = Y2 / (#Container:GetChildren() - 1)
            local v2 = math.ceil(Y2 / Y)
            local v3 = math.floor(n1 * Y / v1) * v1
            local v4 = math.min(v3, Y2 - Y)

            Container.Position = UDim2.new(0, 0, 0, -v4)
            n1 = (n1 + 1) % v2
        end)
    end))

    return self
end

function TopExpBoard.Destroy(self)
    self._maid:Destroy()
    setmetatable(self, nil)
end

return TopExpBoard
