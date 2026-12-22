local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")
local Roact = require(ReplicatedStorage.Roact)
local Maid = require(ReplicatedStorage.Std.Maid)
local TaskConsts = require(ReplicatedStorage.Task.TaskConsts)
local createElement = Roact.createElement
local t1 = {}

t1.__index = t1

function t1.new(p1: number)
    return (setmetatable({
        start = 0,
        duration = 0,
        value = p1,
        from = p1,
        to = p1,
        style = Enum.EasingStyle.Linear,
        direction = Enum.EasingDirection.Out
    }, t1))
end

function t1.play(self: table, now: number, to: number, p3: number, style, direction, p4: number?)
    if self.to == to then
        return
    end

    self.from = self.value
    self.to = to
    self.start = now + (p4 or 0)
    self.duration = p3 * math.abs(to - self.value)
    self.style = style
    self.direction = direction
end

function t1.update(self: table, now: number)
    local v1 = if self.duration > 0 then math.clamp((now - self.start) / self.duration, 0, 1) else 1

    if now < self.start then
        v1 = 0
    end

    self.value = self.from + (self.to - self.from) * TweenService:GetValue(v1, self.style, self.direction)

    return self.value
end

function t1.isDone(self: table, now: number)
    return self.start + self.duration <= now
end

local function getDisplayText(p7: string?)
    return TaskConsts.TEXT_PREFIX .. (p7 or "")
end

local function getTextPixelSize(p8: number)
    return (math.max(math.round(TaskConsts.TEXT_SIZE * p8), 1))
end

local TaskBanner = Roact.PureComponent:extend("TaskBanner")

TaskBanner.defaultProps = {
    hidden = false,
    scale = 1,
    maxWidth = (1/0),
    flash = false,
    position = UDim2.new(0.5, 0, 0, TaskConsts.TOP_OFFSET)
}

function TaskBanner.init(self)
    self.maid = Maid.new()
    self.drop = t1.new(0)
    self.expand = t1.new(0)
    self.dropBinding, self.setDrop = Roact.createBinding(0)
    self.expandBinding, self.setExpand = Roact.createBinding(0)
    self.flashBinding, self.setFlash = Roact.createBinding(0)
    self.flashStart = nil
    self.flashEnd = 0
    self.shownId = nil
    self.shownText = nil
    self.announcedId = nil
    self.pendingAnnounce = nil
    self.textWidths = {}
    self.measuring = {}
    self.state = {
        shownText = nil,
        widestText = nil,
        textWidth = 0,
        measured = 0
    }
end

function TaskBanner._getTextWidth(self: table, p11: string, p12: number)
    local v2 = TaskConsts.TEXT_PREFIX .. (p11 or "")
    local v3 = p12 .. " " .. v2
    local textWidth = self.textWidths[v3]

    if textWidth or self.measuring[v3] then
        return textWidth
    end

    self.measuring[v3] = true
    task.defer(function()
        local GetTextBoundsParams = Instance.new("GetTextBoundsParams")

        GetTextBoundsParams.Text = v2
        GetTextBoundsParams.Font = TaskConsts.FONT
        GetTextBoundsParams.Size = p12

        local GetTextBoundsAsync = TextService.GetTextBoundsAsync
        local TextSize, success

        success, TextSize = pcall(GetTextBoundsAsync, TextService, GetTextBoundsParams)

        if not success then
            warn("[TaskBanner] couldn't measure the task text:", TextSize)
            TextSize = TextService:GetTextSize(v2, p12, Enum.Font.Oswald, Vector2.new(100000, 100000))
        end

        self.textWidths[v3] = math.ceil(TextSize.X) + 2
        self.measuring[v3] = nil

        if self.mounted then
            self:setState({
                measured = self.state.measured + 1
            })
        end
    end)

    return nil
end

function TaskBanner._getScale(self: table, textWidth: number)
    return (math.min(
        self.props.scale,
        self.props.maxWidth / (TaskConsts.ICON_SIZE + TaskConsts.GAP + textWidth + TaskConsts.TEXT_PADDING * 2)
    ))
end

function TaskBanner._isMeasured(self: table, text: string)
    local textWidth = self:_getTextWidth(text, TaskConsts.TEXT_SIZE)
    local v4 = false

    if textWidth ~= nil then
        local scale = self:_getScale(textWidth)

        v4 = if self:_getTextWidth(text, (math.max(math.round(TaskConsts.TEXT_SIZE * scale), 1))) == nil then false else true
    end

    return v4
end

function TaskBanner._setShown(self: table, shownId: string?, text: string?)
    local v5 = shownId == self.shownId

    self.shownId = shownId
    self.shownText = text

    if text == nil then
        self:setState({
            shownText = Roact.None
        })

        return
    end

    local textWidth = self:_getTextWidth(text, TaskConsts.TEXT_SIZE)

    if v5 and textWidth <= self.state.textWidth then
        self:setState({
            shownText = text
        })
    else
        self:setState({
            shownText = text,
            widestText = text,
            textWidth = textWidth
        })
    end
end

function TaskBanner._stepFlash(self: table, now: number)
    if self.props.flash then
        self.flashStart = self.flashStart or now
    elseif self.flashStart and self.flashEnd <= now then
        self.flashStart = nil
    end

    if not self.flashStart then
        self.setFlash(0)
    else
        local v6 = (now - self.flashStart) / TaskConsts.FLASH_PERIOD

        if self.props.flash then
            self.flashEnd = self.flashStart + math.ceil(v6) * TaskConsts.FLASH_PERIOD
        end

        self.setFlash(math.sin(3.141592653589793 * v6) ^ 2)
    end
end

function TaskBanner._step(self)
    local now = os.clock()

    self.setDrop(self.drop:update(now))
    self.setExpand(self.expand:update(now))
    self:_stepFlash(now)

    if self.pendingAnnounce and self.expand.start <= now then
        self.pendingAnnounce = nil

        if self.props.onTaskShown then
            task.spawn(self.props.onTaskShown, self.shownText)
        end
    end

    local text = self.props.text

    if text == nil then
        self.announcedId = nil
    end

    local shownId = if self.props.hidden or text == nil then nil else self.props.taskId or text

    if self.shownId ~= shownId then
        self.expand:play(now, 0, TaskConsts.COLLAPSE_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

        if self.pendingAnnounce and self.pendingAnnounce ~= shownId then
            self.announcedId = nil
            self.pendingAnnounce = nil
        end

        if not self.expand:isDone(now) then
            return
        end

        if shownId == nil then
            self.drop:play(now, 0, TaskConsts.LEAVE_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

            if self.drop:isDone(now) then
                self:_setShown(nil, nil)
            end
        elseif self:_isMeasured(text) then
            self:_setShown(shownId, text)
        end

        return
    end

    if shownId == nil then
        return
    end

    if self.shownText ~= text and self:_isMeasured(text) then
        self:_setShown(shownId, text)
    end

    self.drop:play(now, 1, TaskConsts.ENTER_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

    if self.drop:isDone(now) and self.expand.to ~= 1 then
        local v7 = self.drop.start + self.drop.duration + TaskConsts.ENTER_HOLD - now

        self.expand:play(
            now,
            1,
            TaskConsts.EXPAND_TIME,
            TaskConsts.EXPAND_EASING,
            Enum.EasingDirection.Out,
            (math.max(v7, 0))
        )

        if shownId ~= self.announcedId then
            self.announcedId = shownId
            self.pendingAnnounce = shownId
        end
    end
end

function TaskBanner.didMount(self)
    self.mounted = true
    self.maid:GiveTask(RunService.Heartbeat:Connect(function()
        self:_step()
    end))
end

function TaskBanner.willUnmount(self)
    self.mounted = false
    self.maid:DoCleaning()
end

function TaskBanner.render(self)
    local props = self.props
    local scale = self:_getScale(self.state.textWidth)

    local function toPixels(p21: number, p22: number?)
        return (math.max(math.round(p21 * scale), p22 or (-1/0)))
    end

    local v8 = math.max(math.round(TaskConsts.ICON_SIZE * scale), 1)
    local v9 = math.max(math.round(TaskConsts.ICON_BORDER * scale), 1)
    local yOffset = math.max(math.round(TaskConsts.BAR_HEIGHT * scale), 1)
    local v10 = math.max(v8, yOffset)
    local v11 = math.max(math.round(TaskConsts.GAP * scale), 0)
    local v12 = math.max(math.round(TaskConsts.TEXT_PADDING * scale), 0)
    local textSize = math.max(math.round(TaskConsts.TEXT_SIZE * scale), 1)
    local widestText = self.state.widestText and self:_getTextWidth(self.state.widestText, textSize)
        or math.ceil(self.state.textWidth * textSize / TaskConsts.TEXT_SIZE)
    local v13 = widestText + v12 * 2
    local xOffset = v8 + v11 + v13
    local v14 = TaskConsts.DROP_DISTANCE * scale
    local v15 = math.max(math.round(TaskConsts.ICON_CORNER * scale), 0)
    local v16 = (xOffset - v8) / 2

    local function getIconLeft(p23: number)
        return v16 * (1 - p23)
    end

    local function getBarLeft(p24: number)
        local Value = TweenService:GetValue(
            math.clamp((p24 - TaskConsts.GAP_OPEN_AT) / (1 - TaskConsts.GAP_OPEN_AT), 0, 1),
            Enum.EasingStyle.Sine,
            Enum.EasingDirection.InOut
        )

        return v16 * (1 - p24) + v8 / 2 + (v8 / 2 + v11) * Value
    end

    local function getBarRight(p25: number)
        return xOffset / 2 * (p25 + 1)
    end

    local v17 = v8 + v11 + v12

    local function offset(p26: number, p27: number)
        return UDim2.fromOffset(math.round(p26), (math.round(p27)))
    end

    local dropBinding = self.dropBinding
    local expandBinding = self.expandBinding
    local v18 = dropBinding:map(function(p28)
        return 1 - p28
    end)
    local flashBinding = self.flashBinding
    local v19 = v8 - v9 * 2
    local props2 = {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0.5, 0),
        Position = props.position,
        Size = UDim2.fromOffset(xOffset, v10),
        Visible = dropBinding:map(function(p29)
            return p29 > 0.001
        end)
    }
    local children = {}
    local taskBarProps = {
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 1,
        BackgroundColor3 = TaskConsts.RED,
        Position = expandBinding:map(function(p30)
            return offset(getBarLeft(p30), (v10 - yOffset) // 2)
        end),
        Size = expandBinding:map(function(p31)
            local v20 = math.round((getBarLeft(p31)))

            return UDim2.fromOffset(math.max(math.round(xOffset / 2 * (p31 + 1)) - v20, 0), yOffset)
        end),
        Visible = expandBinding:map(function(p32)
            return p32 > 0.001
        end)
    }
    local taskBarChildren = {
        TaskBarCorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, (math.max(math.round(TaskConsts.BAR_CORNER * scale), 0)))
        })
    }
    local taskTextProps = {
        BackgroundTransparency = 1,
        FontFace = TaskConsts.FONT
    }
    local shownText = self.state.shownText

    taskTextProps.Text = TaskConsts.TEXT_PREFIX .. (shownText or "")
    taskTextProps.TextSize = textSize
    taskTextProps.TextColor3 = TaskConsts.WHITE
    taskTextProps.TextXAlignment = Enum.TextXAlignment.Left
    taskTextProps.Position = expandBinding:map(function(p33)
        return offset(
            v17 - math.round((getBarLeft(p33))),
            (math.max(math.round(TaskConsts.TEXT_OFFSET_Y * scale), (-1/0)))
        )
    end)
    taskTextProps.Size = UDim2.fromOffset(widestText, yOffset)
    taskBarChildren.TaskText = createElement("TextLabel", taskTextProps)
    children.TaskBar = createElement("Frame", taskBarProps, taskBarChildren)
    children.TaskIcon = createElement("Frame", {
        BorderSizePixel = 0,
        ZIndex = 2,
        BackgroundColor3 = TaskConsts.RED,
        BackgroundTransparency = v18,
        Position = Roact.joinBindings({
            drop = dropBinding,
            expand = expandBinding
        }):map(function(p34)
            local v21 = (v10 - v8) // 2 - v14 * (1 - p34.drop)

            return offset(v16 * (1 - p34.expand), v21)
        end),
        Size = UDim2.fromOffset(v8, v8)
    }, {
        TaskIconCorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, v15)
        }),
        TaskIconInner = createElement("Frame", {
            BorderSizePixel = 0,
            BackgroundColor3 = flashBinding:map(function(alpha)
                return TaskConsts.WHITE:Lerp(TaskConsts.RED, alpha)
            end),
            BackgroundTransparency = v18,
            Position = UDim2.fromOffset(v9, v9),
            Size = UDim2.fromOffset(v19, v19)
        }, {
            TaskIconInnerCorner = createElement("UICorner", {
                CornerRadius = UDim.new(0, (math.max(v15 - v9, 0)))
            }),
            TaskIconMark = createElement("TextLabel", {
                BackgroundTransparency = 1,
                Text = "!",
                FontFace = TaskConsts.ICON_FONT,
                TextSize = math.max(math.round(TaskConsts.ICON_TEXT_SIZE * scale), 1),
                TextColor3 = flashBinding:map(function(alpha)
                    return TaskConsts.RED:Lerp(TaskConsts.WHITE, alpha)
                end),
                TextTransparency = v18,
                Position = UDim2.fromOffset(
                    math.max(math.round(TaskConsts.ICON_TEXT_OFFSET.X * scale), (-1/0)),
                    (math.max(math.round(TaskConsts.ICON_TEXT_OFFSET.Y * scale), (-1/0)))
                ),
                Size = UDim2.fromScale(1, 1)
            })
        })
    })

    return createElement("Frame", props2, children)
end

return TaskBanner
