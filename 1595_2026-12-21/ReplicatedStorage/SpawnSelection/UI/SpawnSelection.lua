local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local Interval = require(ReplicatedStorage.Std.Interval)
local Dictionary = require(ReplicatedStorage.EzUi.Dictionary)
local Roact = require(ReplicatedStorage.Roact)
local RoactRodux = require(ReplicatedStorage.RoactRodux)
local createElement = Roact.createElement
local MinimapUtils = require(ReplicatedStorage.App.UI.MinimapUtils)
local Minimap = require(ReplicatedStorage.App.UI.Minimap)
require(ReplicatedStorage.Std.Debug.table2Lua)
local SpawnSelection = Roact.PureComponent:extend("SpawnSelection")

SpawnSelection.defaultProps = {
    visible = true,
    mapScale = 1,
    showToggleButton = false,
    duration = 10,
    bornAt = workspace:GetServerTimeNow()
}

function SpawnSelection.init(self)
    self.maid = Maid.new()

    if self.props.containerSize then
        local containerSize = self.props.containerSize
        local updateContainerSize = self.props.updateContainerSize

        self.containerSize = containerSize
        self.updateContainerSize = updateContainerSize
    else
        self.containerSize, self.updateContainerSize = Roact.createBinding(Vector2.new(512, 512))
    end

    if self.props.containerRef then
        self.containerRef = self.props.containerRef
    else
        self.containerRef = Roact.createRef()
    end

    self:setState({
        remaining = 0
    })
end

function SpawnSelection.render(self)
    if #self.props.spawns == 0 then
        return
    end

    local spawn_2s = {}

    for _, spawn in self.props.spawns do
        table.insert(spawn_2s, spawn)
    end

    local pointsChildren = {}

    for _, spawn2 in spawn_2s do
        local v1 = ("button_%s"):format(spawn2.title)
        local position

        if typeof(spawn2.position) == "Vector3" then
            local position2 = spawn2.position

            position = MinimapUtils.worldToScale(
                position2.X,
                position2.Z,
                self.props.mapWorldCenterX,
                self.props.mapWorldCenterY,
                self.props.mapWorldWidth,
                self.props.mapWorldHeight
            )
        elseif typeof(spawn2.position) == "table" and spawn2.position.map then
            position = spawn2.position:map(function(p3)
                return MinimapUtils.worldToScale(
                    p3.X,
                    p3.Z,
                    self.props.mapWorldCenterX,
                    self.props.mapWorldCenterY,
                    self.props.mapWorldWidth,
                    self.props.mapWorldHeight
                )
            end)
        end

        local props = {}

        props.BackgroundTransparency = 0
        props.BorderSizePixel = 0
        props.BackgroundColor3 = spawn2.backgroundColor or Color3.new(0.1, 0.1, 0.1)
        props.AnchorPoint = Vector2.new(0.5, 0.5)
        props.Position = position
        props.ZIndex = 1
        props.Selectable = true
        props[Roact.Event.Activated] = function()
            self.props.onSpawnPressed(spawn2)

            if not spawn2.locked then
                self.props.hide()
            end
        end

        local _ = {}
        local textButtonName = "TextButton"

        props.Size = self.containerSize:map(function(p4)
            return UDim2.new(0, p4.X * 0.06, 0, p4.X * 0.06)
        end)
        props.Text = ""

        local children = {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(0.25, 0)
            }),
            Icon = not spawn2.locked and createElement("ImageLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0),
                Image = if spawn2.useParachute then "rbxassetid://11414556860" else "rbxassetid://11414555810",
                ImageColor3 = Color3.new(0.1, 0.1, 0.1)
            }),
            Lock = spawn2.locked == true and createElement("ImageLabel", {
                BorderSizePixel = 0,
                BackgroundTransparency = 1,
                ZIndex = 3,
                Size = UDim2.new(1, 0, 1, 0),
                Image = if spawn2.locked then "rbxassetid://8715708455" else "rbxassetid://8715708824",
                ImageColor3 = Color3.new(0.1, 0.1, 0.1)
            }),
            NumPlayers = spawn2.numEnemies and createElement("TextLabel", {
                BackgroundTransparency = 1,
                TextSize = 14,
                TextStrokeTransparency = 0.5,
                ZIndex = 2,
                Size = UDim2.new(1, 0, 1, 0),
                Position = UDim2.new(0, 0, 1, 0),
                Text = spawn2.numEnemies:map(function(p5)
                    return "Enemies: " .. tostring(p5)
                end),
                Font = Enum.Font.Bangers,
                TextColor3 = Color3.new(1, 1, 1),
                TextStrokeColor3 = Color3.new(0, 0, 0)
            })
        }

        assert(textButtonName, "missing classname for button")
        pointsChildren[v1] = createElement(textButtonName, props, children)
    end

    return createElement(
        Minimap,
        Dictionary.merge(self.props, {
            containerSize = self.containerSize,
            updateContainerSize = self.updateContainerSize,
            containerRef = self.containerRef,
            mapImageColor3 = self.mapImageColor3,
            pointsChildren = pointsChildren,
            onButtonPress = self.props.onButtonPress
        }),
        {
            Buttons = createElement("Frame", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 0.05, 0),
                Position = UDim2.new(0, 0, 1, 4)
            }, {
                Waypoint = createElement("Frame", {
                    LayoutOrder = 1,
                    BackgroundColor3 = self.props.color,
                    Size = UDim2.new(1, 0, 1, 0)
                }, {
                    Title = createElement("TextLabel", {
                        BackgroundTransparency = 1,
                        BorderSizePixel = 0,
                        LineHeight = 0.7,
                        TextScaled = true,
                        ZIndex = 10,
                        Size = UDim2.new(0.9, 0, 0.7, 0),
                        Position = UDim2.new(0.5, 0, 0.5, 0),
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Text = "Auto respawn in " .. tostring(self.state.remaining) .. "...",
                        Font = Enum.Font.LuckiestGuy,
                        TextXAlignment = Enum.TextXAlignment.Center,
                        TextYAlignment = Enum.TextYAlignment.Center,
                        TextColor3 = Color3.fromRGB(255, 255, 255)
                    }),
                    UICorner = createElement("UICorner", {
                        CornerRadius = UDim.new(0, 4)
                    })
                })
            })
        }
    )
end

function SpawnSelection._startTimer(self)
    local function update()
        local elapsed = workspace:GetServerTimeNow() - self.props.bornAt

        if self.props.duration <= elapsed then
            self.maid.countdown = nil
        end

        self:setState({
            remaining = math.max(0, (math.ceil(self.props.duration - elapsed)))
        })
    end

    update()
    self.maid.countdown = Interval.every(1):Connect(update)
end

function SpawnSelection.didUpdate(self, prevProps, _)
    if #self.props.spawns ~= #prevProps.spawns then
        self:_startTimer()
    end
end

function SpawnSelection.didMount(self)
    if #self.props.spawns > 0 then
        self:_startTimer()
    end
end

function SpawnSelection.willUnmount(self)
    self.maid:DoCleaning()
end

return RoactRodux.connect(function(state, _)
    return {
        spawns = state.minimapSpawns,
        bornAt = state.spawnSelectionReceivedAt,
        points = state.minimapPoints,
        circles = state.minimapCircles
    }
end, function(dispatch)
    return {
        hide = function()
            dispatch({
                type = "minimapSetSpawns",
                spawns = {}
            })
        end
    }
end)(SpawnSelection)
