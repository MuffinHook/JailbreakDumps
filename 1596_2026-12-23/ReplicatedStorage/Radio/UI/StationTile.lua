local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local RadioTheme = require(ReplicatedStorage.Radio.UI.RadioTheme)
local RadioIcons = require(ReplicatedStorage.Radio.UI.RadioIcons)
local createElement = Roact.createElement
local t1 = { 1, 1, 0.62, 0.34, 0.15 }

local function brightnessAt(p1)
    if p1 < 0 then
        return (math.clamp(1 + p1 * 0.66, 0.15, 1))
    end

    local v1 = math.floor(p1)
    local v2 = t1[v1 + 1] or t1[#t1]

    return v2 + ((t1[v1 + 2] or t1[#t1]) - v2) * (p1 - v1)
end

local StationTile = Roact.PureComponent:extend("StationTile")

StationTile.defaultProps = {
    tileSize = 147,
    pitch = 160,
    borderThickness = 4,
    borderOutset = 2
}

function StationTile.init(self)
    self.hovered, self.setHovered = Roact.createBinding(false)
end

function StationTile.render(self)
    local props = self.props
    local station = props.station
    local color = station.color or RadioTheme.BLUE
    local position = props.slot:map(function(p4)
        return UDim2.fromOffset(props.x0 + p4 * props.pitch, props.y0)
    end)

    local function shade(goal)
        return Roact.joinBindings({
            slot = props.slot,
            hovered = self.hovered
        }):map(function(p5)
            local alpha

            if props.selected then
                alpha = 1
            else
                local slot = p5.slot

                if slot < 0 then
                    alpha = math.clamp(1 + slot * 0.66, 0.15, 1)
                else
                    local v3 = math.floor(slot)
                    local v4 = t1[v3 + 1] or t1[#t1]

                    alpha = v4 + ((t1[v3 + 2] or t1[#t1]) - v4) * (slot - v3)
                end
            end

            if p5.hovered and not props.selected then
                alpha = math.min(1, alpha + 0.08)
            end

            return RadioTheme.TILE_DIM:Lerp(goal, alpha)
        end)
    end

    local borderOutset = props.borderOutset
    local borderThickness = props.borderThickness

    return createElement("TextButton", {
        Text = "",
        AutoButtonColor = false,
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        Position = position,
        Size = UDim2.fromOffset(props.tileSize, props.tileSize),
        Selectable = true,
        [Roact.Ref] = props.tileRef,
        [Roact.Event.Activated] = props.onActivated,
        [Roact.Event.InputBegan] = props.onInputBegan,
        [Roact.Event.SelectionGained] = props.onSelectionGained,
        [Roact.Event.MouseEnter] = function()
            self.setHovered(true)
        end,
        [Roact.Event.MouseLeave] = function()
            self.setHovered(false)
        end
    }, {
        Border = props.selected and createElement("Frame", {
            BorderSizePixel = 0,
            BackgroundColor3 = RadioTheme.WHITE,
            Position = UDim2.fromOffset(-borderOutset, -borderOutset),
            Size = UDim2.new(1, borderOutset * 2, 1, borderOutset * 2)
        }, {
            Corner = createElement("UICorner", {
                CornerRadius = UDim.new(0, 6)
            })
        }),
        Fill = createElement("Frame", {
            BorderSizePixel = 0,
            ZIndex = 2,
            BackgroundColor3 = shade(color),
            Position = if props.selected then UDim2.fromOffset(borderThickness - borderOutset, borderThickness - borderOutset) else UDim2.new(),
            Size = if props.selected then UDim2.new(1, -(borderThickness - borderOutset) * 2, 1, -(borderThickness - borderOutset) * 2) else UDim2.fromScale(1, 1)
        }, {
            Corner = createElement("UICorner", {
                CornerRadius = if props.selected then UDim.new(0, 3) else RadioTheme.SMALL_CORNER
            }),
            Image = station.image and createElement("ImageLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Image = station.image,
                ImageColor3 = shade(RadioTheme.WHITE)
            }, {
                Corner = createElement("UICorner", {
                    CornerRadius = RadioTheme.SMALL_CORNER
                })
            }),
            Lock = station.locked and RadioIcons.lock({
                zIndex = 3,
                size = UDim2.fromOffset(62, 78),
                position = UDim2.fromScale(0.5, 0.5),
                anchorPoint = Vector2.new(0.5, 0.5),
                color = shade(RadioTheme.LOCK),
                holeColor = shade(color:Lerp(RadioTheme.BLACK, 0.35))
            })
        })
    })
end

return StationTile
