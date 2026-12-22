local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HudVisibility = require(ReplicatedStorage.App.HudVisibility)
local EzUtils = require(ReplicatedStorage.EzUi.EzUtils)
local Roact = require(ReplicatedStorage.Roact)
local Audio = require(ReplicatedStorage.Std.Audio)
local Maid = require(ReplicatedStorage.Std.Maid)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local Signal = require(ReplicatedStorage.Std.Signal)
local TaskConsts = require(ReplicatedStorage.Task.TaskConsts)
local TaskBanner = require(ReplicatedStorage.Task.UI.TaskBanner)
local createElement = Roact.createElement
local TaskService = {}

TaskService.changed = Signal.new()

local t1 = {}
local n1 = 0
local v1

local function updateCurrent()
    local v2

    for _, v3 in t1 do
        if not v2 or v3.priority > v2.priority or v3.priority == v2.priority and v3.order > v2.order then
            v2 = v3
        end
    end

    if v2 == v1 then
        return
    end

    v1 = v2
    TaskService.changed:Fire()
end

function TaskService.set(p1: string, p2: table?)
    if not p2 then
        TaskService.clear(p1)

        return
    end

    local priority = p2.priority or TaskConsts.PRIORITY.DEFAULT
    local id = if p2.id then p1 .. "." .. p2.id else p2.text
    local flash = p2.flash == true
    local v4 = t1[p1]

    if v4 and v4.text == p2.text and v4.priority == priority and v4.id == id and v4.flash == flash then
        return
    end

    local order = v4 and v4.order

    if not v4 or v4.id ~= id then
        n1 += 1
        order = n1
    end

    t1[p1] = {
        text = p2.text,
        priority = priority,
        id = id,
        flash = flash,
        order = order
    }
    updateCurrent()
end

function TaskService.clear(p3: string)
    if t1[p3] then
        t1[p3] = nil
        updateCurrent()
    end
end

function TaskService.getText()
    return v1 and v1.text
end

local function playNewTaskSound()
    Audio.ObjectLocal(Players.LocalPlayer, TaskConsts.NEW_TASK_SOUND_ID, {
        Volume = TaskConsts.NEW_TASK_SOUND_VOLUME
    })
end

local TaskApp = Roact.Component:extend("TaskApp")

function TaskApp.init(self)
    self.maid = Maid.new()

    local CurrentCamera = workspace.CurrentCamera

    self.state = {
        task = v1,
        hidden = HudVisibility.isHidden(),
        viewportSize = if CurrentCamera then CurrentCamera.ViewportSize else Vector2.new(1280, 720)
    }
end

function TaskApp.didMount(self)
    self.maid:GiveTask(TaskService.changed:Connect(function()
        self:setState({
            task = v1 or Roact.None
        })
    end))
    self.maid:GiveTask(HudVisibility.changed:Connect(function(hidden)
        self:setState({
            hidden = hidden
        })
    end))
    self.maid:GiveTask(RxInstanceUtils.observeProperty(workspace, "CurrentCamera", function(p6, maid)
        if p6 then
            maid:GiveTask(RxInstanceUtils.observeProperty(p6, "ViewportSize", function(viewportSize)
                self:setState({
                    viewportSize = viewportSize
                })
            end))
        end
    end))
end

function TaskApp.willUnmount(self)
    self.maid:DoCleaning()
end

function TaskApp.render(self)
    local viewportSize = self.state.viewportSize
    local task = self.state.task
    local yOffset = if EzUtils.isSmallScreen() then TaskConsts.SMALL_SCREEN_TOP_OFFSET else TaskConsts.TOP_OFFSET

    return createElement(TaskBanner, {
        position = UDim2.new(0.5, 0, 0, yOffset),
        text = task and task.text,
        taskId = task and task.id,
        flash = task ~= nil and task.flash,
        hidden = self.state.hidden,
        scale = math.clamp(
            viewportSize.Y / TaskConsts.REFERENCE_SCREEN_HEIGHT,
            TaskConsts.MIN_SCALE,
            TaskConsts.MAX_SCALE
        ),
        maxWidth = viewportSize.X * TaskConsts.MAX_SCREEN_WIDTH,
        onTaskShown = playNewTaskSound
    })
end

function TaskService.init()
    local element = createElement("ScreenGui", {
        ResetOnSpawn = false,
        IgnoreGuiInset = false,
        DisplayOrder = 8,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    }, {
        TaskApp = createElement(TaskApp)
    })

    Roact.mount(element, Players.LocalPlayer:WaitForChild("PlayerGui"), "TaskUI")
end

return TaskService
