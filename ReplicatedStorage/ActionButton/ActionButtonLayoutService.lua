local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Std.Signal)
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local ActionButtonDefaults = require(script.Parent.ActionButtonDefaults)
local ActionButtonLayoutValidate = require(script.Parent.ActionButtonLayoutValidate)
local ActionButtonLayoutService = {}

ActionButtonLayoutService.onChanged = Signal.new()
ActionButtonLayoutService.onEditModeChanged = Signal.new()
ActionButtonLayoutService._enabled = false
ActionButtonLayoutService._layouts = {}
ActionButtonLayoutService._editing = false
ActionButtonLayoutService._editModeSpawnLayouts = {}
ActionButtonLayoutService._event = nil
ActionButtonLayoutService._persistToken = 0
ActionButtonLayoutService._loaded = false

local Players = game:GetService("Players")

local function cloneLayout(p1)
    return {
        x = p1.x,
        y = p1.y,
        size = p1.size
    }
end

local function guiObjectToNormalizedLayout(descendant)
    local ScreenGui = descendant:FindFirstAncestorOfClass("ScreenGui")
    local zero = Vector2.zero
    local ViewportSize = workspace.CurrentCamera.ViewportSize

    if ScreenGui then
        zero = ScreenGui.AbsolutePosition
        ViewportSize = ScreenGui.AbsoluteSize
    end

    if ViewportSize.X <= 0 or ViewportSize.Y <= 0 then
        return nil
    end

    local v1 = descendant.AbsolutePosition + descendant.AbsoluteSize * 0.5
    local v2 = math.min(ViewportSize.X, ViewportSize.Y)

    return ActionButtonDefaults.clampLayout({
        x = (v1.X - zero.X) / ViewportSize.X,
        y = (v1.Y - zero.Y) / ViewportSize.Y,
        size = math.max(descendant.AbsoluteSize.X, descendant.AbsoluteSize.Y) / v2
    })
end

local function snapshotOnScreenLayouts()
    local t1 = {}
    local LocalPlayer = Players.LocalPlayer

    if not LocalPlayer then
        return t1
    end

    local PlayerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")

    if not PlayerGui then
        return t1
    end

    for _, descendant in PlayerGui:GetDescendants() do
        if descendant:IsA("GuiObject") then
            local ActionButtonName = descendant:GetAttribute("ActionButtonName")

            if typeof(ActionButtonName) == "string"
                and ActionButtonName ~= ""
                and ActionButtonDefaults.isKnownName(ActionButtonName)
                and descendant.AbsoluteSize.X > 0
                and descendant.AbsoluteSize.Y > 0
                and descendant.Visible then
                local v3 = guiObjectToNormalizedLayout(descendant)

                if v3 then
                    t1[ActionButtonName] = v3
                end
            end
        end
    end

    return t1
end

function ActionButtonLayoutService.init(p2)
    ActionButtonLayoutService._event = p2 and p2.Event
end

function ActionButtonLayoutService.isFeatureEnabled()
    return ActionButtonDefaults.CUSTOM_LAYOUT_ENABLED == true
end

function ActionButtonLayoutService.isEnabled()
    return ActionButtonLayoutService.isFeatureEnabled() and ActionButtonLayoutService._enabled
end

function ActionButtonLayoutService.setEnabled(enabled)
    if not ActionButtonLayoutService.isFeatureEnabled() then
        enabled = false
    end

    enabled = not not enabled

    if ActionButtonLayoutService._enabled == enabled then
        return
    end

    ActionButtonLayoutService._enabled = enabled

    if not enabled and ActionButtonLayoutService._editing then
        ActionButtonLayoutService.exitEditMode()
    end

    ActionButtonLayoutService.onChanged:Fire()
end

function ActionButtonLayoutService.isEditing()
    return ActionButtonLayoutService.isFeatureEnabled() and ActionButtonLayoutService._editing
end

function ActionButtonLayoutService.enterEditMode()
    if not ActionButtonLayoutService.isFeatureEnabled() then
        return
    end

    if not ActionButtonLayoutService._enabled then
        ActionButtonLayoutService.setEnabled(true)
    end

    if ActionButtonLayoutService._editing then
        return
    end

    ActionButtonLayoutService._editModeSpawnLayouts = snapshotOnScreenLayouts()
    ActionButtonLayoutService._editing = true
    ActionButtonLayoutService.onEditModeChanged:Fire(true)
    ActionButtonLayoutService.onChanged:Fire()
end

function ActionButtonLayoutService.exitEditMode()
    if not ActionButtonLayoutService._editing then
        return
    end

    ActionButtonLayoutService._editing = false
    ActionButtonLayoutService._editModeSpawnLayouts = {}
    ActionButtonLayoutService.onEditModeChanged:Fire(false)
    ActionButtonLayoutService.onChanged:Fire()
end

function ActionButtonLayoutService.getSpawnLayout(p3)
    local editModeSpawnLayout = ActionButtonLayoutService._editModeSpawnLayouts[p3]

    if editModeSpawnLayout then
        return {
            x = editModeSpawnLayout.x,
            y = editModeSpawnLayout.y,
            size = editModeSpawnLayout.size
        }
    end

    return ActionButtonDefaults.getDefaultLayout(p3)
end

function ActionButtonLayoutService.getLayouts()
    return ActionButtonLayoutService._layouts
end

function ActionButtonLayoutService.getLayout(p4)
    return ActionButtonLayoutService._layouts[p4]
end

function ActionButtonLayoutService.hasLayout(layout)
    return ActionButtonLayoutService._layouts[layout] ~= nil
end

function ActionButtonLayoutService.getEffectiveLayout(p5)
    local layout = ActionButtonLayoutService._layouts[p5]

    if layout then
        return layout
    end

    return ActionButtonDefaults.getDefaultLayout(p5)
end

local function persistLayouts()
    local _event = ActionButtonLayoutService._event

    if not _event then
        return
    end

    ActionButtonLayoutService._persistToken += 1

    local _persistToken = ActionButtonLayoutService._persistToken
    local _layouts = TableUtils.deepCopy(ActionButtonLayoutService._layouts)

    task.delay(0.25, function()
        if _persistToken ~= ActionButtonLayoutService._persistToken then
            return
        end

        local v4 = ActionButtonLayoutValidate.validate(_layouts)

        if not v4 then
            return
        end

        -- decoded: "pcqy10z2"
        _event:FireServer(
            "p" .. ("xthqyqcnu"):sub(5, 7):reverse() .. "" .. "10z2",
            ActionButtonLayoutValidate.SETTING_KEY,
            v4
        )
    end)
end

function ActionButtonLayoutService.setLayout(p6, layout)
    assert(ActionButtonDefaults.isKnownName(p6), "unknown action button name")

    local v5 = ActionButtonDefaults.clampLayout(layout)
    local v6, v7 = ActionButtonLayoutValidate.validate({
        [p6] = v5
    })

    if not v6 then
        error(v7 or "invalid layout")
    end

    ActionButtonLayoutService._layouts[p6] = v6[p6]
    ActionButtonLayoutService.onChanged:Fire()
    persistLayouts()
end

function ActionButtonLayoutService.clearLayout(p7)
    assert(ActionButtonDefaults.isKnownName(p7), "unknown action button name")

    if ActionButtonLayoutService._layouts[p7] == nil then
        ActionButtonLayoutService.onChanged:Fire()
    else
        ActionButtonLayoutService._layouts[p7] = nil
        ActionButtonLayoutService.onChanged:Fire()
        persistLayouts()
    end
end

function ActionButtonLayoutService.clearAll()
    local _layouts = ActionButtonLayoutService._layouts

    table.clear(_layouts)

    if ActionButtonLayoutService._editing then
        ActionButtonLayoutService._editing = false
        ActionButtonLayoutService._editModeSpawnLayouts = {}
        ActionButtonLayoutService.onEditModeChanged:Fire(false)
    end

    ActionButtonLayoutService._enabled = false
    ActionButtonLayoutService.onChanged:Fire()
    persistLayouts()
end

function ActionButtonLayoutService.applyFromSettings(settings)
    if settings == nil then
        ActionButtonLayoutService._layouts = {}
    else
        local layouts = ActionButtonLayoutValidate.validate(settings)

        if not layouts then
            warn("[ActionButtonLayout] Ignoring invalid saved layouts")

            return
        end

        ActionButtonLayoutService._layouts = layouts
    end

    ActionButtonLayoutService._loaded = true
    ActionButtonLayoutService.onChanged:Fire()
end

return ActionButtonLayoutService
