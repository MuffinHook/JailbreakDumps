local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DealershipRobberyConsts = require(ReplicatedStorage.DealershipRobbery.DealershipRobberyConsts)
local DealershipTaskRules = require(ReplicatedStorage.DealershipRobbery.DealershipTaskRules)
local Roact = require(ReplicatedStorage.Roact)
local TaskBanner = require(ReplicatedStorage.Task.UI.TaskBanner)
local createElement = Roact.createElement
local t1 = { "FindKeys", "SolvePuzzle", "WalkToVault", "Deliver", "ReturnCar", "GatesClosing" }
local t2 = { 1, 0.84, 0.7, 0.55 }

local function button(name: string, text: string, layoutOrder: number, p1: (...any) -> ...any)
    return createElement("TextButton", {
        Name = name,
        AutoButtonColor = true,
        BackgroundColor3 = Color3.fromRGB(40, 40, 40),
        BorderSizePixel = 0,
        FontFace = Font.fromName("Oswald", Enum.FontWeight.Medium),
        LayoutOrder = layoutOrder,
        Size = UDim2.fromOffset(120, 32),
        Text = text,
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 16,
        [Roact.Event.Activated] = p1
    }, {
        Corner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 4)
        })
    })
end

local TaskBannerStory = Roact.Component:extend("TaskBannerStory")

function TaskBannerStory.init(self)
    self.countdown = nil
    self.state = {
        taskKey = "FindKeys",
        hidden = false,
        width = 800,
        scaleIndex = 1,
        text = DealershipRobberyConsts.TASKS.FindKeys
    }
end

function TaskBannerStory._setTask(self: table, text: string?)
    if self.countdown then
        task.cancel(self.countdown)
        self.countdown = nil
    end

    if text ~= "GatesClosing" then
        self:setState({
            taskKey = text or Roact.None,
            text = if text then DealershipRobberyConsts.TASKS[text] else Roact.None
        })
    else
        self.countdown = task.spawn(function()
            for i = DealershipRobberyConsts.GATES_CLOSING_WARNING_TIME, 1, -1 do
                self:setState({
                    taskKey = text,
                    text = DealershipTaskRules.getTaskText(text, i)
                })
                task.wait(1)
            end

            self.countdown = nil
            self:_setTask(nil)
        end)
    end
end

function TaskBannerStory.willUnmount(self)
    if self.countdown then
        task.cancel(self.countdown)
    end
end

function TaskBannerStory.render(self)
    local taskStoryButtonsChildren = {
        Layout = createElement("UIListLayout", {
            Wraps = true,
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            Padding = UDim.new(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder
        })
    }

    for layoutOrder, text in t1 do
        taskStoryButtonsChildren["TaskStoryBtn_" .. text] = button("TaskStoryBtn_" .. text, text, layoutOrder, function()
            print("[TaskStory] set " .. text)
            self:_setTask(text)
        end)
    end

    taskStoryButtonsChildren.TaskStoryBtn_Clear = button("TaskStoryBtn_Clear", "Clear", 100, function()
        print("[TaskStory] clear")
        self:_setTask(nil)
    end)
    taskStoryButtonsChildren.TaskStoryBtn_Hide = button("TaskStoryBtn_Hide", if self.state.hidden then "Show HUD" else "Hide HUD", 101, function()
        print("[TaskStory] hidden = " .. tostring(not self.state.hidden))
        self:setState({
            hidden = not self.state.hidden
        })
    end)
    taskStoryButtonsChildren.TaskStoryBtn_Scale = button("TaskStoryBtn_Scale", "Scale " .. t2[self.state.scaleIndex], 102, function()
        local scaleIndex = self.state.scaleIndex % #t2 + 1

        print("[TaskStory] scale = " .. t2[scaleIndex])
        self:setState({
            scaleIndex = scaleIndex
        })
    end)

    return createElement("Frame", {
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        [Roact.Change.AbsoluteSize] = function(gui)
            if gui.AbsoluteSize.X ~= self.state.width then
                self:setState({
                    width = gui.AbsoluteSize.X
                })
            end
        end
    }, {
        TaskStoryBanner = createElement(TaskBanner, {
            text = self.state.text,
            taskId = self.state.taskKey,
            flash = self.state.taskKey == "GatesClosing",
            hidden = self.state.hidden,
            scale = t2[self.state.scaleIndex],
            maxWidth = self.state.width * 0.9,
            position = UDim2.new(0.5, 0, 0, 40),
            onTaskShown = function(p6)
                print("[TaskStory] task shown: " .. p6)
            end
        }),
        TaskStoryButtons = createElement("Frame", {
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0.5, 1),
            Position = UDim2.new(0.5, 0, 1, -20),
            Size = UDim2.new(1, -40, 0, 70)
        }, taskStoryButtonsChildren)
    })
end

return function(parent)
    local TaskBannerStory2 = Roact.mount(createElement(TaskBannerStory), parent, "TaskBannerStory")

    return function()
        Roact.unmount(TaskBannerStory2)
    end
end
