local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Roact = require(ReplicatedStorage.Roact)
local RadioTheme = require(ReplicatedStorage.Radio.UI.RadioTheme)
local RadioIcons = require(ReplicatedStorage.Radio.UI.RadioIcons)
local createElement = Roact.createElement
local RadioPlaylist = Roact.PureComponent:extend("RadioPlaylist")

RadioPlaylist.defaultProps = {
    width = 190,
    height = 256,
    hintText = "Add or remove music by clicking a box above."
}

function RadioPlaylist.init(self)
    self.rowRefs = {}
    self.removeRefs = {}
    self:setState({
        hoveredIndex = nil,
        focusedIndex = nil
    })
end

local function refAt(p2, p3)
    local ref = p2[p3]

    if not ref then
        ref = Roact.createRef()
        p2[p3] = ref
    end

    return ref
end

function RadioPlaylist._findFocusedIndex(self)
    local SelectedObject = GuiService.SelectedObject

    if not SelectedObject then
        return nil
    end

    for key, rowRef in self.rowRefs do
        local value = rowRef:getValue()

        if value then
            if SelectedObject == value or SelectedObject:IsDescendantOf(value) then
                return key
            end
        end
    end

    return nil
end

function RadioPlaylist.didMount(self)
    if RunService:IsRunning() then
        self.selectionConn = GuiService:GetPropertyChangedSignal("SelectedObject"):Connect(function()
            local focusedIndex = self:_findFocusedIndex()

            if focusedIndex ~= self.state.focusedIndex then
                self:setState({
                    focusedIndex = focusedIndex or Roact.None
                })
            end
        end)
    end
end

function RadioPlaylist.willUnmount(self)
    if self.selectionConn then
        self.selectionConn:Disconnect()
    end
end

function RadioPlaylist.didUpdate(self, prevProps)
    if prevProps.tracks == self.props.tracks and prevProps.editable == self.props.editable then
        return
    end

    if self.state.hoveredIndex ~= nil then
        self:setState({
            hoveredIndex = Roact.None
        })
    end

    local refocusIndex = self.refocusIndex

    if refocusIndex and prevProps.tracks ~= self.props.tracks then
        self.refocusIndex = nil

        for i = math.min(refocusIndex, #self.props.tracks + 1), 1, -1 do
            local selectedObject = self.rowRefs[i] and self.rowRefs[i]:getValue()

            if selectedObject and selectedObject.Parent then
                GuiService.SelectedObject = selectedObject

                return
            end
        end
    end
end

function RadioPlaylist._setHovered(self, hoveredIndex, p9)
    if p9 then
        self:setState({
            hoveredIndex = hoveredIndex
        })
    elseif self.state.hoveredIndex == hoveredIndex then
        self:setState({
            hoveredIndex = Roact.None
        })
    end
end

function RadioPlaylist._renderRow(self, forceHoverIndex, text, p11)
    local props = self.props
    local locked = props.locked
    local isCurrent = p11.isCurrent
    local v1 = self.state.hoveredIndex == forceHoverIndex
        or self.state.focusedIndex == forceHoverIndex
        or props.forceHoverIndex == forceHoverIndex
    local removable = p11.removable and v1 and not locked
    local textColor3 = if locked then RadioTheme.LOCKED_TEXT else p11.textColor or RadioTheme.WHITE
    local props2 = {}

    props2.Text = ""
    props2.AutoButtonColor = false
    props2.BorderSizePixel = 0
    props2.BackgroundColor3 = if locked then RadioTheme.LOCKED_ROW else RadioTheme.BLUE_ROW
    props2.BackgroundTransparency = isCurrent and 0 or v1 and not locked and 0.75 or 1
    props2.Position = UDim2.fromOffset(8, 3 + (forceHoverIndex - 1) * 29)
    props2.Size = UDim2.new(1, -16, 0, 26)
    props2.Selectable = not locked

    local Ref = Roact.Ref
    local rowRefs = self.rowRefs
    local ref = rowRefs[forceHoverIndex]

    if not ref then
        ref = Roact.createRef()
        rowRefs[forceHoverIndex] = ref
    end

    props2[Ref] = ref
    props2[Roact.Event.Activated] = function()
        if not locked and p11.onActivated then
            p11.onActivated()
        end
    end
    props2[Roact.Event.MouseEnter] = function()
        self:_setHovered(forceHoverIndex, true)
    end
    props2[Roact.Event.MouseLeave] = function()
        self:_setHovered(forceHoverIndex, false)
    end

    local children = {
        Corner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 3)
        })
    }
    local labelProps = {
        BackgroundTransparency = 1,
        TextSize = 24,
        Position = UDim2.fromOffset(3, 0)
    }
    local xOffset = if removable then -28 else -6

    labelProps.Size = UDim2.new(1, xOffset, 1, 0)
    labelProps.FontFace = RadioTheme.FONT_MEDIUM
    labelProps.Text = text
    labelProps.TextColor3 = textColor3
    labelProps.TextXAlignment = Enum.TextXAlignment.Left
    labelProps.TextTruncate = Enum.TextTruncate.AtEnd
    children.Label = createElement("TextLabel", labelProps)

    local element = removable

    if element then
        local props2 = {}

        props2.Text = ""
        props2.BackgroundTransparency = 1
        props2.AnchorPoint = Vector2.new(1, 0.5)
        props2.Position = UDim2.new(1, -2, 0.5, 0)
        props2.Size = UDim2.fromOffset(22, 22)
        props2.ZIndex = 2
        props2.Selectable = true

        local Ref = Roact.Ref
        local removeRefs = self.removeRefs
        local ref = removeRefs[forceHoverIndex]

        if not ref then
            ref = Roact.createRef()
            removeRefs[forceHoverIndex] = ref
        end

        props2[Ref] = ref
        props2[Roact.Event.Activated] = function(p12)
            if GuiService.SelectedObject == p12 then
                self.refocusIndex = forceHoverIndex
            end

            if props.onTrackRemoved then
                props.onTrackRemoved(forceHoverIndex)
            end
        end
        element = createElement("TextButton", props2, {
            Icon = RadioIcons.remove({
                size = UDim2.fromOffset(18, 18),
                position = UDim2.fromScale(0.5, 0.5),
                anchorPoint = Vector2.new(0.5, 0.5)
            })
        })
    end

    children.Remove = element

    return createElement("TextButton", props2, children)
end

function RadioPlaylist.render(self)
    local props = self.props
    local locked = props.locked
    local children = {
        Corner = createElement("UICorner", {
            CornerRadius = RadioTheme.PANEL_CORNER
        })
    }
    local listChildren = {}
    local tracks = props.tracks or {}

    for currentTrackIndex, track in tracks do
        listChildren["Track" .. currentTrackIndex] = self:_renderRow(
            currentTrackIndex,
            ("%d. %s"):format(currentTrackIndex, track.title or tostring(track.assetId)),
            {
                isCurrent = currentTrackIndex == props.currentTrackIndex,
                removable = props.editable,
                onActivated = function()
                    if props.onTrackSelected then
                        props.onTrackSelected(currentTrackIndex)
                    end
                end
            }
        )
    end

    if props.editable then
        local forceHoverIndex = #tracks + 1

        listChildren.AddSong = self:_renderRow(forceHoverIndex, ("%d. Add song"):format(forceHoverIndex), {
            textColor = RadioTheme.ADD_SONG,
            onActivated = props.onAddSong
        })
    end

    local v2 = #tracks + (if props.editable then 1 else 0)
    local listProps = {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        Selectable = false
    }
    local yOffset = if props.editable then -56 else -6

    listProps.Size = UDim2.new(1, 0, 1, yOffset)
    listProps.CanvasSize = UDim2.fromOffset(0, v2 * 29 + 3)
    listProps.ScrollingDirection = Enum.ScrollingDirection.Y
    listProps.ScrollBarImageColor3 = if locked then RadioTheme.LOCKED_TEXT else RadioTheme.BLUE
    listProps.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
    listProps.ElasticBehavior = Enum.ElasticBehavior.Never
    children.List = createElement("ScrollingFrame", listProps, listChildren)
    children.Hint = props.editable and createElement("Frame", {
        BorderSizePixel = 0,
        BackgroundColor3 = if locked then RadioTheme.LOCKED_HINT_BG else RadioTheme.BLUE_HINT_BG,
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 1, -6),
        Size = UDim2.new(1, -16, 0, 46)
    }, {
        Corner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 3)
        }),
        Label = createElement("TextLabel", {
            BackgroundTransparency = 1,
            TextSize = 22,
            TextWrapped = true,
            LineHeight = 1,
            Position = UDim2.fromOffset(4, 0),
            Size = UDim2.new(1, -8, 1, 0),
            FontFace = RadioTheme.FONT_REGULAR,
            Text = props.hintText,
            TextColor3 = if locked then RadioTheme.LOCKED_HINT_TEXT else RadioTheme.BLUE
        })
    })

    return createElement("Frame", {
        BorderSizePixel = 0,
        BackgroundColor3 = RadioTheme.BLACK,
        BackgroundTransparency = RadioTheme.PANEL_TRANSPARENCY,
        Position = props.position,
        Size = UDim2.fromOffset(props.width, props.height)
    }, children)
end

return RadioPlaylist
