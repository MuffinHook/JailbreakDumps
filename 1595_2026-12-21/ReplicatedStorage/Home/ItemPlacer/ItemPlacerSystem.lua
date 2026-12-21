game:GetService("GuiService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StreamingHelperUtils = require(ReplicatedStorage.App.StreamingHelperUtils)
local Notification = require(ReplicatedStorage.Game.Notification)
local HomeConsts = require(ReplicatedStorage.Home.HomeConsts)
local Maid = require(ReplicatedStorage.Std.Maid)
local Spring = require(ReplicatedStorage.Std.Spring)
local Signal = require(ReplicatedStorage.Std.Signal)
local HomeItemBinder = require(ReplicatedStorage.Home.HomeItem.HomeItemBinder)
local BinderUtils = require(ReplicatedStorage.Std.Binder.BinderUtils)
local ItemPlacerUtils = require(script.Parent.ItemPlacerUtils)
local HomeSystem = require(script.Parent.Parent.HomeSystem)
local HomeItemSystem = require(ReplicatedStorage.Home.HomeItem.HomeItemSystem)
local PlacerApp = require(ReplicatedStorage.Home.UI.PlacerApp)
local homeStore = require(ReplicatedStorage.Home.homeStore)
local Roact = require(ReplicatedStorage.Roact)
local InputUtils = require(ReplicatedStorage.Std.InputUtils)
local createElement = Roact.createElement

local function getClosestVecDual(p1, p2)
    local closestVecDual = p1[1]
    local n1 = (-1/0)

    for _, value in p1 do
        local dot = value:Dot(p2)
        local v1 = math.abs(dot)

        if n1 < v1 then
            n1 = v1
            closestVecDual = value * (if dot > 0 then 1 else -1)
        end
    end

    return closestVecDual
end

local function rotBtwnUnit(p3: vector, p4: vector)
    local cross = p3:Cross(p4)
    local dot = p3:Dot(p4)

    if dot < -0.999 then
        return CFrame.Angles(3.141592653589793, 0, 0)
    end

    return CFrame.new(0, 0, 0, cross.x, cross.y, cross.z, dot + 1)
end

local function roundN(p5, p6)
    return math.floor(p5 / p6 + 0.5) * p6
end

local ItemPlacerSystem = {}

ItemPlacerSystem._maid = nil
ItemPlacerSystem._lastDragStart = 0
ItemPlacerSystem._lastDragEnd = 0
ItemPlacerSystem._currentHomeItem = nil
ItemPlacerSystem.onDragStarted = Signal.new()
ItemPlacerSystem.onDragEnded = Signal.new()

function ItemPlacerSystem.init()
    local maid = Maid.new()

    ItemPlacerSystem._maid = maid

    local t1 = {}

    HomeItemSystem.onCustomizeStarted:Connect(function()
        local function inputBegan(input, gameProcessed)
            local v2 = input.UserInputType == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.ButtonA

            if gameProcessed and not v2
                or input.UserInputType ~= Enum.UserInputType.MouseButton1
                    and input.UserInputType ~= Enum.UserInputType.Touch
                    and not v2
                or ItemPlacerSystem.isDragging()
                or ItemPlacerSystem.getTimeSinceLastDragEnd() < 0.1
                or not HomeSystem.queryCurrentStandingHome() then
                return
            end

            local raycastResult = ItemPlacerUtils.raycastMouse(t1, true)

            if raycastResult then
                local Instance = raycastResult.Instance

                for _, currentHomeItem in ipairs(HomeItemBinder:GetAll()) do
                    if Instance:IsDescendantOf(currentHomeItem:GetObj()) then
                        ItemPlacerSystem.startDrag(currentHomeItem)

                        return
                    end
                end
            end
        end

        maid._listenForCustomizeTouch = UserInputService.TouchTap:Connect(inputBegan)
        maid._listenForCustomizeClick = UserInputService.InputBegan:Connect(inputBegan)
    end)
    HomeItemSystem.onCustomizeEnded:Connect(function()
        maid._listenForCustomizeClick = nil
        maid._listenForCustomizeTouch = nil

        if ItemPlacerSystem.isDragging() then
            ItemPlacerSystem.stopDrag()
        end
    end)
    HomeSystem.onExited:Connect(function()
        maid._listenForCustomizeClick = nil
        maid._listenForCustomizeTouch = nil

        if ItemPlacerSystem.isDragging() then
            ItemPlacerSystem.stopDrag()
        end
    end)
    HomeItemSystem.onAttemptPlaceItem:Connect(function(p7)
        ItemPlacerSystem.createAndDrag(p7.name)
    end)
    HomeItemSystem.onAttemptDeleteItem:Connect(function()
        ItemPlacerSystem.attemptDeleteCurrentHomeItem()
    end)
end

function ItemPlacerSystem.getTargetPosition(p8)
    local raycastResult = ItemPlacerUtils.raycastMouse(p8)

    if raycastResult then
        local Instance = raycastResult.Instance
        local localPoint = Instance.CFrame:PointToObjectSpace(raycastResult.Position)
        local point = Vector3.new(
            math.floor(localPoint.x / 0.1 + 0.5) * 0.1,
            localPoint.y,
            math.floor(localPoint.z / 0.1 + 0.5) * 0.1
        )

        return Instance.CFrame:PointToWorldSpace(point), raycastResult.Normal, Instance.CFrame
    end
end

function ItemPlacerSystem.startDrag(currentHomeItem)
    ItemPlacerSystem._lastDragStart = os.clock()

    local PrimaryPart = currentHomeItem:GetObj().PrimaryPart
    local v3 = currentHomeItem:UntranslateCf(PrimaryPart.CFrame)
    local maid = Maid.new()

    ItemPlacerSystem._maid.placeMaid = maid
    ItemPlacerSystem._currentHomeItem = currentHomeItem
    maid:GiveTask(function()
        ItemPlacerSystem._currentHomeItem = nil
    end)
    currentHomeItem:SetBeingDragged(true)
    maid:GiveTask(function()
        currentHomeItem:SetBeingDragged(false)
    end)
    homeStore:dispatch({
        type = "setVisible",
        value = false
    })
    maid:GiveTask(function()
        homeStore:dispatch({
            type = "setVisible",
            value = true
        })
    end)

    local v4 = false

    maid:GiveTask(function()
        if not v4 then
            if currentHomeItem._obj then
                currentHomeItem._obj:SetPrimaryPartCFrame(currentHomeItem:TranslateCf(v3))
            end

            if not currentHomeItem:IsPlaced() then
                currentHomeItem:AttemptDelete()
            end
        end
    end)
    currentHomeItem:CacheSurfaces()
    maid:GiveTask(function()
        currentHomeItem:ClearCacheSurfaces()
    end)

    local descendants = {}

    for _, descendant in ipairs(currentHomeItem:GetObj():GetDescendants()) do
        if descendant:IsA("BasePart") and descendant.CanCollide then
            table.insert(descendants, descendant)
            descendant.CanCollide = false
        end
    end

    maid:GiveTask(function()
        for _, descendant in ipairs(descendants) do
            descendant.CanCollide = true
        end
    end)

    local Humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")

    maid:GiveTask(Humanoid.Changed:connect(function()
        Humanoid.Jump = false
    end))

    if Humanoid.SeatPart then
        Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end

    Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
    maid:GiveTask(function()
        Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
    end)

    local Part = Instance.new("Part")

    Part.Color = Color3.new(1, 0, 0)
    Part.Anchored = true
    Part.CanCollide = false
    Part.TopSurface = 0
    Part.BottomSurface = 0
    Part.Size = PrimaryPart.Size + Vector3.new(0.1, 0.1, 0.1)
    Part.CFrame = PrimaryPart.CFrame
    Part.Transparency = 1
    Part.Parent = currentHomeItem:GetObj()
    maid:GiveTask(Part)

    local t2 = { currentHomeItem:GetObj(), LocalPlayer.Character }
    local v5 = v3

    v5 -= v5.p

    local _, v6, v7 = ItemPlacerSystem.getTargetPosition(t2)
    local UpVector = v5.UpVector

    if v6:Dot(UpVector) < 0.99 then
        v5 = rotBtwnUnit(UpVector, v6) * v5
        UpVector = v6
    end

    local cframe = ItemPlacerSystem._alignMat(v6, v7, v5)
    local _, ry = (cframe:Inverse() * v3):ToOrientation()
    local p = v3.p
    local spring = Spring.new(p, Vector3.new(), 0.8, 50)
    local spring2 = Spring.new(p, Vector3.new(), 0.7, 30)
    local spring3 = Spring.new(cframe.RightVector, Vector3.new(), 0.8, 50)
    local spring4 = Spring.new(cframe.UpVector, Vector3.new(), 0.8, 50)
    local spring5 = Spring.new(ry, 0, 0.8, 30)
    local lastTime = 0

    local function doRotate(p9, p10, startTime)
        local now = os.clock()
        local elapsed = now - startTime
        local v8 = if elapsed > 0.1 then math.min(12, elapsed / 0.1 + 1) else 1

        if now - lastTime < 0.1 then
            return
        end

        lastTime = now

        if p9 then
            ry += 0.08726646259971647 * v8
        elseif p10 then
            ry -= 0.08726646259971647 * v8
        end

        ry = math.floor(ry / 0.08726646259971647 + 0.5) * 0.08726646259971647
        spring5:SetTarget(ry)
    end

    local function attemptPlaceCurrentHomeItem()
        ItemPlacerSystem._maid.listenForFeedback = currentHomeItem._placeRemote.OnClientEvent:Connect(function(p11)
            ItemPlacerSystem._maid.listenForFeedback = nil

            if not p11 and currentHomeItem._obj then
                currentHomeItem._obj:SetPrimaryPartCFrame(currentHomeItem:TranslateCf(v3))
            end
        end)

        local v9, v10, cframe = ItemPlacerSystem.getTargetPosition(t2)
        local serverCFrame = currentHomeItem:TranslateCf(ItemPlacerSystem._alignMat(v10, cframe, v5) * CFrame.Angles(0, ry, 0) + v9)

        currentHomeItem:SetServerCFrame(serverCFrame)
        v4 = true
        ItemPlacerSystem.stopDrag()
    end

    local ItemPlacerGui = Roact.mount(
        createElement("ScreenGui", {
            ResetOnSpawn = false,
            IgnoreGuiInset = true,
            DisplayOrder = 1,
            ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        }, {
            PlacerContainer = createElement("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(0.5, 0.08),
                Position = UDim2.fromScale(0.5, 0.85),
                AnchorPoint = Vector2.new(0.5, 1)
            }, {
                UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
                    AspectRatio = 7
                }),
                PlacerApp = createElement(PlacerApp, {
                    aspectRatio = 7,
                    verticalPaddingRatio = 18.285714285714285,
                    onClickDelete = function()
                        ItemPlacerSystem.attemptDeleteCurrentHomeItem()
                    end,
                    onClickPlace = function()
                        attemptPlaceCurrentHomeItem()
                    end,
                    onDownRight = function()
                        local startTime = os.clock()

                        maid.rotateHeartbeat = RunService.Heartbeat:Connect(function()
                            local now = os.clock()
                            local elapsed = now - startTime
                            local v11 = if elapsed > 0.1 then math.min(12, elapsed / 0.1 + 1) else 1

                            if now - lastTime < 0.1 then
                                return
                            end

                            lastTime = now
                            ry -= 0.08726646259971647 * v11
                            ry = math.floor(ry / 0.08726646259971647 + 0.5) * 0.08726646259971647
                            spring5:SetTarget(ry)
                        end)
                    end,
                    onUpRight = function()
                        maid.rotateHeartbeat = nil
                    end,
                    onDownLeft = function()
                        local startTime = os.clock()

                        maid.rotateHeartbeat = RunService.Heartbeat:Connect(function()
                            local now = os.clock()
                            local elapsed = now - startTime
                            local v12 = if elapsed > 0.1 then math.min(12, elapsed / 0.1 + 1) else 1

                            if now - lastTime < 0.1 then
                                return
                            end

                            lastTime = now
                            ry += 0.08726646259971647 * v12
                            ry = math.floor(ry / 0.08726646259971647 + 0.5) * 0.08726646259971647
                            spring5:SetTarget(ry)
                        end)
                    end,
                    onUpLeft = function()
                        maid.rotateHeartbeat = nil
                    end,
                    showPlace = InputUtils.isTouch()
                })
            })
        }),
        Players.LocalPlayer.PlayerGui,
        "ItemPlacerGui"
    )

    maid:GiveTask(function()
        Roact.unmount(ItemPlacerGui)
    end)
    maid:GiveTask(UserInputService.InputEnded:Connect(function(input, gameProcessed)
        if gameProcessed then
            return
        end

        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            maid.rotateHeartbeat = nil
        end
    end))
    maid:GiveTask(UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then
            return
        end

        if input.UserInputType == Enum.UserInputType.Keyboard or input.UserInputType == Enum.UserInputType.Gamepad1 then
            local v13 = input.KeyCode == Enum.KeyCode.Q or input.KeyCode == Enum.KeyCode.ButtonL2
            local v14 = input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.ButtonR2

            if v14 or v13 then
                local startTime = os.clock()

                maid.waitForEnd = input:GetPropertyChangedSignal("UserInputState"):Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        maid.waitForEnd = nil
                        maid.rotateHeartbeat = nil
                    end
                end)
                maid.rotateHeartbeat = RunService.Heartbeat:Connect(function()
                    doRotate(v13, v14, startTime)
                end)
            end
        end
    end))
    maid:GiveTask(RunService.Heartbeat:Connect(function()
        local target, v15, v16 = ItemPlacerSystem.getTargetPosition(t2)

        if target then
            local v17 = spring:SetTarget(target)
            local _, v18 = spring2:SetTarget(target)
            local v19 = spring5:Update()

            if v15:Dot(UpVector) < 0.99 then
                v5 = rotBtwnUnit(UpVector, v15) * v5
                UpVector = v15
            end

            local cframe = ItemPlacerSystem._alignMat(v15, v16, v5)
            local cframe2 = CFrame.fromMatrix(
                Vector3.new(0, 0, 0),
                spring3:SetTarget(cframe.RightVector).Unit,
                spring4:SetTarget(cframe.UpVector).Unit
            )
            local v20 = currentHomeItem:TranslateCf(cframe * CFrame.Angles(0, ry, 0) + target)
            local dot = v20.UpVector:Dot(Vector3.new(0, 1, 0))
            local v21 = currentHomeItem:IsValidUpDot(dot)

            Part.Transparency = if currentHomeItem:IsWithinBoundsCached(v20) and v21 then 1 else 0.5
            currentHomeItem:SetCFrame((currentHomeItem:TranslateCf(cframe2 * CFrame.Angles(-v18.z * 0.0015, 0, v18.x * 0.0015) * CFrame.Angles(0, v19, 0) + v17)))
        end
    end))

    local function inputBegan(input, gameProcessed)
        local v22 = input.UserInputType == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.ButtonA

        if gameProcessed and not v22 then
            return
        end

        if input.UserInputType == Enum.UserInputType.MouseButton1 or v22 then
            attemptPlaceCurrentHomeItem()
        end
    end

    maid:GiveTask(UserInputService.InputBegan:Connect(inputBegan))
    ItemPlacerSystem.onDragStarted:Fire()
end

function ItemPlacerSystem._alignMat(p12, cframe, cframe_2)
    local t3 = { cframe.LookVector, cframe.RightVector, cframe.UpVector }
    local closestVecDual = getClosestVecDual(t3, p12)

    if table.find(t3, closestVecDual) then
        table.remove(t3, table.find(t3, closestVecDual))
    end

    if table.find(t3, -closestVecDual) then
        table.remove(t3, table.find(t3, -closestVecDual))
    end

    cframe_2 *= rotBtwnUnit(
        Vector3.new(1, 0, 0),
        cframe_2:VectorToObjectSpace((getClosestVecDual(t3, cframe_2:VectorToWorldSpace(Vector3.new(1, 0, 0)))))
    )

    return cframe_2
end

function ItemPlacerSystem.stopDrag()
    ItemPlacerSystem._maid.placeMaid = nil
    ItemPlacerSystem._lastDragEnd = os.clock()
    ItemPlacerSystem.onDragEnded:Fire()
end

function ItemPlacerSystem.isDragging()
    return ItemPlacerSystem._maid and ItemPlacerSystem._maid.placeMaid ~= nil
end

function ItemPlacerSystem.attemptDeleteCurrentHomeItem()
    assert(ItemPlacerSystem.isDragging())

    local _currentHomeItem = ItemPlacerSystem._currentHomeItem

    assert(_currentHomeItem ~= nil)
    ItemPlacerSystem.stopDrag()
    _currentHomeItem:AttemptDelete()
end

function ItemPlacerSystem.getTimeSinceLastDragStart()
    return os.clock() - ItemPlacerSystem._lastDragStart
end

function ItemPlacerSystem.getTimeSinceLastDragEnd()
    return os.clock() - ItemPlacerSystem._lastDragEnd
end

function ItemPlacerSystem.createAndDrag(name)
    homeStore:dispatch({
        type = "setVisible",
        value = false
    })

    local function reopenUI()
        homeStore:dispatch({
            type = "setVisible",
            value = true
        })
    end

    local v23 = HomeSystem.queryCurrentStandingHome()

    assert(v23 ~= nil)
    HomeItemSystem._maid._listenNewItem = v23._homeItemNewRemote.OnClientEvent:Connect(function(p13)
        HomeItemSystem._maid._listenNewItem = nil

        if p13.id == HomeConsts.ENUM_HOME_ITEM_NEW_RESULT.SUCCESS then
            StreamingHelperUtils.yieldForObjValuePopulated(p13.modelPtr)

            local Value = p13.modelPtr.Value

            BinderUtils.promiseBoundClass(HomeItemBinder, Value):andThen(function(currentHomeItem)
                ItemPlacerSystem.startDrag(currentHomeItem)
                ItemPlacerSystem._maid.placeMaid:GiveTask(function()
                    homeStore:dispatch({
                        type = "setVisible",
                        value = true
                    })
                end)
            end):catch(warn)
        elseif p13.id == HomeConsts.ENUM_HOME_ITEM_NEW_RESULT.TOO_MANY then
            Notification.new({
                Text = "Too many items placed... try deleting some."
            })
            homeStore:dispatch({
                type = "setVisible",
                value = true
            })
        elseif p13.id == HomeConsts.ENUM_HOME_ITEM_NEW_RESULT.ALL_OWNED_PLACED then
            Notification.new({
                Text = "You placed all of these that you own..."
            })
            homeStore:dispatch({
                type = "setVisible",
                value = true
            })
        elseif p13.id == HomeConsts.ENUM_HOME_ITEM_NEW_RESULT.MAX_PLACED then
            Notification.new({
                Text = "You reached the placement limit for this item..."
            })
            homeStore:dispatch({
                type = "setVisible",
                value = true
            })
        else
            error(("Unhandled result id: %d"):format(p13.id))
        end
    end)
    v23:AttemptCreateHomeItem(name)
end

return ItemPlacerSystem
