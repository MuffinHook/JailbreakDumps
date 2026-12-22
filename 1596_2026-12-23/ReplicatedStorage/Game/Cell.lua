local LocalPlayer = game:GetService("Players").LocalPlayer
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BinderUtils = require(ReplicatedStorage.Std.Binder.BinderUtils)
require(ReplicatedStorage.Game.ItemSystem.ItemSystem)
local UI = require(ReplicatedStorage.Module.UI)
local Settings = require(ReplicatedStorage.Resource.Settings)
local InventoryItemBinder = require(ReplicatedStorage.Inventory.InventoryItemBinder)
local InventoryItemSystem = require(ReplicatedStorage.Inventory.InventoryItemSystem)
local Audio = require(ReplicatedStorage.Std.Audio)
local Inventory, Event, em
local CircleAction = UI.CircleAction
local lastTime = 0
local v1
local t1 = {}

local function ShowFun(p1)
    local ValidRoot = p1.ValidRoot

    ValidRoot:SetPrimaryPartCFrame(t1[ValidRoot.Drawer].Opened)
end

local function HideFun(p2)
    local ValidRoot = p2.ValidRoot

    ValidRoot:SetPrimaryPartCFrame(t1[ValidRoot.Drawer].Closed)
end

local function Update(p3)
    local now = tick()

    if now - lastTime < 0.1 then
        return
    end

    lastTime = now

    local v2 = InventoryItemSystem.getEquippedFor(LocalPlayer)[1]
    local ValidRoot = p3.ValidRoot
    local v3 = v1 and v1.Model == ValidRoot.Parent.Parent
    local duration

    if v3 then
        local child = BinderUtils.findFirstChild(InventoryItemBinder, ValidRoot)

        if v2 then
            if child then
                p3.Name = ("Replace %s with %s"):format(child:GetName(), v2:GetName())
            else
                p3.Name = ("Store %s"):format(v2:GetName())
            end
        elseif child then
            p3.Name = ("Take out %s"):format(child:GetName())
        else
            p3.Name = "Inspect Drawer"
        end

        duration = 0.5
    else
        p3.Name = "Inspect Drawer"
        duration = 3
    end

    assert(duration)
    p3.Duration = duration
end

local function Action(p4, p5)
    if p5 then
        local v4 = InventoryItemSystem.getEquippedFor(LocalPlayer)[1]
        local ValidRoot = p4.ValidRoot

        if v1 and v1.Model == ValidRoot.Parent.Parent then
            local child = BinderUtils.findFirstChild(InventoryItemBinder, ValidRoot)

            if v4 then
                -- decoded: "rh2ziplu"
                Event:FireServer(
                    "r" .. ("c1qx2hzoj"):sub(5, 6):reverse() .. "" .. "" .. ("e1olpizehpk"):sub(4, 7):reverse():reverse():reverse() .. "" .. "u",
                    ValidRoot,
                    v4.obj
                )
            elseif child then
                -- decoded: "nr2zv5n1"
                Event:FireServer(
                    "n" .. ("cl8zz2rxtz"):sub(5, 7):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("a85vjc"):sub(3, 4):reverse() .. "" .. "n1",
                    ValidRoot
                )
            end
        else
            -- decoded: "mm9pay1g"
            Event:FireServer(
                "m" .. ("uh5msk"):sub(4, 4):reverse():reverse():reverse():reverse():reverse() .. "" .. "9pay1g",
                ValidRoot
            )
        end

        return true
    end
end

local function AddedFun(stashDrawer)
    local t2 = {
        Name = "Inspect Drawer",
        Timed = true,
        Duration = 1,
        Dist = 5,
        Part = stashDrawer.Parent.Handle,
        WorldPosition = stashDrawer.Parent.Handle.Position,
        ValidRoot = stashDrawer.Parent,
        Callback = Action,
        Update = Update,
        ShowFun = ShowFun,
        HideFun = HideFun
    }

    CircleAction.Add(t2, stashDrawer)
    t1[stashDrawer] = {
        Closed = stashDrawer.CFrame,
        Opened = stashDrawer.CFrame * CFrame.new(0, 0, -1.5)
    }
end

local function RemovedFun(stashDrawer)
    t1[stashDrawer] = nil
    CircleAction.Remove(stashDrawer)
end

return {
    Init = function(p6)
        Inventory = p6.Inventory

        local Event2 = p6.Event
        local em2 = p6.em

        Event = Event2
        em = em2

        local ScreenGui = p6.ScreenGui

        function em.yjlgj8f6(p7)
            assert(p7)
            v1 = p7
        end

        local n2 = 0

        function em.r2abo3kl()
            local v5 = n2 + 1

            n2 = v5

            local Cell = Settings.Time.Cell
            local CellTime = ScreenGui.CellTime

            CellTime.Time.Text = ("%ds"):format(Cell)
            CellTime.Visible = true

            local startTime = tick()

            Audio.ObjectLocal(LocalPlayer, 5036795891, {
                Volume = 0.5
            })

            repeat
                wait(1)

                if v5 ~= n2 then
                    return
                end

                CellTime.Time.Text = ("%ds"):format(Settings.Time.Cell - tick() + startTime)
            until Cell <= tick() - startTime

            if v5 == n2 then
                CellTime.Visible = false
            end
        end

        for _, stashDrawer in next, CollectionService:GetTagged("StashDrawer") do
            AddedFun(stashDrawer)
        end

        CollectionService:GetInstanceAddedSignal("StashDrawer"):Connect(AddedFun)
        CollectionService:GetInstanceRemovedSignal("StashDrawer"):Connect(RemovedFun)
    end
}
