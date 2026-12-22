local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HudVisibility = require(ReplicatedStorage.App.HudVisibility)
local InventoryItemSystem = require(ReplicatedStorage.Inventory.InventoryItemSystem)
local HotbarItemRes = require(script.Parent.HotbarItemRes)
local HotbarSystem = {}
local Enabled
local n1 = 0

local function apply()
    local gui = HotbarItemRes.gui

    if not gui then
        return
    end

    if HotbarSystem.isHidden() then
        if Enabled == nil then
            Enabled = gui.Enabled
        end

        gui.Enabled = false
        task.spawn(InventoryItemSystem.unequipAll)
    elseif Enabled ~= nil then
        gui.Enabled = Enabled
    end
end

function HotbarSystem.isHidden()
    return n1 > 0 or HudVisibility.isHidden()
end

function HotbarSystem.init()
    require(script.Parent.HotbarItemSystem).init()
    HudVisibility.changed:Connect(apply)

    local gui = HotbarItemRes.gui

    if gui then
        if HotbarSystem.isHidden() then
            if Enabled == nil then
                Enabled = gui.Enabled
            end

            gui.Enabled = false
            task.spawn(InventoryItemSystem.unequipAll)
        elseif Enabled ~= nil then
            gui.Enabled = Enabled
        end
    end

    InventoryItemSystem.addEquipCondition(function()
        return not HotbarSystem.isHidden()
    end)
end

function HotbarSystem.setColor(color)
    local gui = HotbarItemRes.gui

    for _, child in ipairs(gui.Container:GetChildren()) do
        if child:IsA(HotbarItemRes.presetFrame.ClassName) then
            child.Button.UIStroke.Color = color
            child.Button.Index.TextColor3 = color
        end
    end
end

function HotbarSystem.show()
    Enabled = true

    local gui = HotbarItemRes.gui

    if not gui then
        return
    end

    if HotbarSystem.isHidden() then
        if Enabled == nil then
            Enabled = gui.Enabled
        end

        gui.Enabled = false
        task.spawn(InventoryItemSystem.unequipAll)
    elseif Enabled ~= nil then
        gui.Enabled = Enabled
    end
end

function HotbarSystem.hide()
    Enabled = false

    local gui = HotbarItemRes.gui

    if not gui then
        return
    end

    if HotbarSystem.isHidden() then
        if Enabled == nil then
            Enabled = gui.Enabled
        end

        gui.Enabled = false
        task.spawn(InventoryItemSystem.unequipAll)
    elseif Enabled ~= nil then
        gui.Enabled = Enabled
    end
end

function HotbarSystem.pushHide()
    n1 += 1

    local gui = HotbarItemRes.gui

    if gui then
        if HotbarSystem.isHidden() then
            if Enabled == nil then
                Enabled = gui.Enabled
            end

            gui.Enabled = false
            task.spawn(InventoryItemSystem.unequipAll)
        elseif Enabled ~= nil then
            gui.Enabled = Enabled
        end
    end

    local v1 = false

    return function()
        if v1 then
            return
        end

        v1 = true
        n1 -= 1

        local gui = HotbarItemRes.gui

        if not gui then
            return
        end

        if HotbarSystem.isHidden() then
            if Enabled == nil then
                Enabled = gui.Enabled
            end

            gui.Enabled = false
            task.spawn(InventoryItemSystem.unequipAll)
        elseif Enabled ~= nil then
            gui.Enabled = Enabled
        end
    end
end

return HotbarSystem
