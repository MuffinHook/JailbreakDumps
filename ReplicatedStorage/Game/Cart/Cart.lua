local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Std.Signal)
local CharacterUtil = require(ReplicatedStorage.Game.CharacterUtil)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local Maid = require(ReplicatedStorage.Std.Maid)
local Time = require(ReplicatedStorage.Module.Time)
local BinderUtils = require(ReplicatedStorage.Std.Binder.BinderUtils)
local CartConsts = require(script.Parent.CartConsts)
local CartUtils = require(script.Parent.CartUtils)
local GraphUtils = require(script.Parent.GraphUtils)
local OwnedPartBinder = require(ReplicatedStorage.Game.OwnedPart.OwnedPartBinder)
local Cart = {}

Cart.__index = Cart
Cart.__ClassName = "Cart"

function Cart.new(obj)
    local self = {}

    setmetatable(self, Cart)
    RxInstanceUtils.yieldForProperty(obj, "PrimaryPart")
    self._maid = Maid.new()
    self._obj = obj
    self._firstSegmentValue = obj:WaitForChild(CartConsts.FIRST_SEGMENT_VALUE_NAME)
    self._secondSegmentValue = obj:WaitForChild(CartConsts.SECOND_SEGMENT_VALUE_NAME)
    self._graphValue = obj:WaitForChild(CartConsts.GRAPH_VALUE_NAME)
    self._offsetValue = obj:WaitForChild(CartConsts.OFFSET_VALUE_NAME)
    self._updatedAtValue = obj:WaitForChild(CartConsts.UPDATED_AT_VALUE_NAME)
    self._seatOwnedPartValue = obj:WaitForChild(CartConsts.SEAT_OWNED_PART_VALUE_NAME)
    self._yOffset = 1
    self._graph = nil

    local function decodeGraphStr()
        local Value = self._graphValue.Value

        if Value then
            self._graph = HttpService:JSONDecode(Value)
        else
            self._graph = nil
        end
    end

    local Value = self._graphValue.Value

    if Value then
        self._graph = HttpService:JSONDecode(Value)
    else
        self._graph = nil
    end

    self._maid:GiveTask(self._graphValue.Changed:Connect(decodeGraphStr))
    self._maid:GiveTask(self._firstSegmentValue.Changed:Connect(function()
        self:_onSegmentUpdate()
    end))
    self._maid:GiveTask(self._secondSegmentValue.Changed:Connect(function()
        self:_onSegmentUpdate()
    end))
    self:_onSegmentUpdate()
    self._maid._seatMaid = Maid.new()

    local v1

    local function onOwnedPart(value)
        if v1 then
            v1:cancel()
            v1 = nil
        end

        self._ownedPartSeat = nil

        if value then
            self._maid._onSeated = RxInstanceUtils.observeOneChildNamed(value, "SeatWeld", function(seatWeld, maid)
                local Parent

                if seatWeld then
                    local Part0 = seatWeld.Part0

                    assert(Part0:IsA("BasePart"))
                    Parent = Part0.Parent
                    assert(
                        Parent and Parent:IsA("Model"),
                        "SeatWeld.Part0.Parent was a: " .. (Parent and Parent.ClassName or "nil")
                    )
                end

                maid:GiveTask(function()
                    self._maid._seatMaid:DoCleaning()
                    self:_onSeated(nil, self._maid._seatMaid)
                end)
                self._maid._seatMaid:DoCleaning()
                self:_onSeated(Parent, self._maid._seatMaid)
            end)
            v1 = BinderUtils.promiseBoundClass(OwnedPartBinder, value):andThen(function(ownedPartSeat)
                self._ownedPartSeat = ownedPartSeat
            end)
        else
            self._maid._onSeated = nil
        end
    end

    onOwnedPart(self._seatOwnedPartValue.Value)
    self._maid:GiveTask(self._seatOwnedPartValue.Changed:Connect(onOwnedPart))

    return self
end

function Cart.GetOnSeatedSignal(self)
    if not self._onSeatedSignal then
        self._onSeatedSignal = Signal.new()
        self._maid:GiveTask(self._onSeatedSignal)
    end

    return self._onSeatedSignal
end

function Cart._onSeated(self, occupant, maid)
    if occupant then
        local Humanoid = occupant:FindFirstChild("Humanoid")

        CharacterUtil.stopAnims(Humanoid)
        Humanoid.Sit = true

        local CartSitAnimation = ReplicatedStorage.Resource.CartSitAnimation
        local track = Humanoid:FindFirstChildOfClass("Animator"):LoadAnimation(CartSitAnimation)

        CharacterUtil.setHumanoidEnabled(Humanoid, false)
        track:AdjustSpeed(0)
        track:Play()
        maid:GiveTask(function()
            Humanoid.Sit = false
        end)
        maid:GiveTask(function()
            track:Stop()
        end)
        maid:GiveTask(track)
        maid:GiveTask(function()
            CharacterUtil.setHumanoidEnabled(Humanoid, true)
        end)
    end

    self._occupant = occupant

    if self._onSeatedSignal then
        self._onSeatedSignal:Fire(occupant, maid)
    end
end

function Cart.GetOccupant(self)
    return self._occupant
end

function Cart.GetFirstSegment(self)
    return self._firstSegmentValue.Value
end

function Cart.GetSecondSegment(self)
    return self._secondSegmentValue.Value
end

function Cart._startUpdate(self)
    self._maid._updateLoop = RunService.Heartbeat:Connect(function()
        local v2 = Time.GetNowSync() - self:GetUpdatedAt()
        local v3 = GraphUtils.calculateDist(self._graph, v2) + self:GetOffset()
        local v4, v6 = CartUtils.calculateSegment(self._rail, v3 - 1.5)
        local position = CartUtils.calculatePosition(self._rail, v4, v6)
        local v5, v7 = CartUtils.calculateSegment(self._rail, v3 + 1.5)
        local position2 = CartUtils.calculatePosition(self._rail, v5, v7)

        self._obj.PrimaryPart.CFrame = CFrame.lookAt(Vector3.new(), position2 - position) * CFrame.new(0, self._yOffset, 0) + (position + position2) * 0.5

        if self._ownedPartSeat then
            self._ownedPartSeat._obj.CFrame = self._obj:FindFirstChild("Seat").CFrame
            self._ownedPartSeat._obj.AssemblyLinearVelocity = Vector3.new()
        end
    end)
end

function Cart._onSegmentUpdate(self)
    local FirstSegment = self:GetFirstSegment()

    if not FirstSegment then
        return
    end

    local SecondSegment = self:GetSecondSegment()

    if not SecondSegment then
        return
    end

    self._rail = CartUtils.computeRail(FirstSegment, SecondSegment)
    self:_startUpdate()
    self._maid.railUpdateMaid = Maid.new()

    for _, segment in ipairs(self._rail.listSegment) do
        local _front = segment._front
        local _back = segment._back

        self._maid.railUpdateMaid:GiveTask(_front.Changed:Connect(function()
            self:_onSegmentUpdate()
        end))
        self._maid.railUpdateMaid:GiveTask(_back.Changed:Connect(function()
            self:_onSegmentUpdate()
        end))
    end
end

function Cart.GetUpdatedAt(self)
    return self._updatedAtValue.Value
end

function Cart.GetGraph(self)
    return self._graphValue.Value
end

function Cart.GetOffset(self)
    return self._offsetValue.Value
end

function Cart.Destroy(self)
    local _maid = self._maid

    self._maid = nil
    setmetatable(self, nil)
    _maid:Destroy()
end

return Cart
