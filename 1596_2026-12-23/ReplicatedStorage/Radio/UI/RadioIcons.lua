local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local RadioTheme = require(ReplicatedStorage.Radio.UI.RadioTheme)
local createElement = Roact.createElement
local RadioIcons = {}

local function container(props, children)
    return createElement("Frame", {
        BackgroundTransparency = 1,
        Size = props.size,
        Position = props.position or UDim2.new(),
        AnchorPoint = props.anchorPoint or Vector2.new(),
        ZIndex = props.zIndex
    }, children)
end

local function corner(p1)
    return createElement("UICorner", {
        CornerRadius = p1 or UDim.new(1, 0)
    })
end

local function imageOr(p2, props, callback)
    local v1 = RadioTheme.ICONS[p2]

    if v1 then
        return createElement("ImageLabel", {
            BackgroundTransparency = 1,
            Size = props.size,
            Position = props.position or UDim2.new(),
            AnchorPoint = props.anchorPoint or Vector2.new(),
            ZIndex = props.zIndex,
            Image = "rbxassetid://" .. tostring(v1),
            ImageColor3 = props.color or RadioTheme.WHITE,
            ScaleType = Enum.ScaleType.Fit
        })
    end

    return callback()
end

local function rows(width, height, callback, backgroundColor3, x, p3)
    local t1 = {}

    p3 = p3 or Vector2.new()

    for i = 0, height - 1 do
        local v2 = (i + 0.5) / height
        local xOffset = math.max(0, (math.floor(callback(v2) * width + 0.5)))

        if xOffset > 0 then
            t1["Row" .. i] = createElement("Frame", {
                BorderSizePixel = 0,
                BackgroundColor3 = backgroundColor3,
                AnchorPoint = Vector2.new(x, 0),
                Position = UDim2.fromOffset(p3.X + x * width, p3.Y + i),
                Size = UDim2.fromOffset(xOffset, 1)
            })
        end
    end

    return t1
end

function RadioIcons.play(props)
    return imageOr("play", props, function()
        local width = props.width or 26
        local height = props.height or 28

        return container(
            props,
            (rows(width, height, function(p4)
                return 1 - math.abs(p4 - 0.5) * 2
            end, props.color or RadioTheme.WHITE, 0))
        )
    end)
end

function RadioIcons.pause(props)
    return imageOr("pause", props, function()
        local color = props.color or RadioTheme.WHITE

        return container(props, {
            Left = createElement("Frame", {
                BorderSizePixel = 0,
                BackgroundColor3 = color,
                Size = UDim2.fromScale(0.36, 1)
            }, {
                Corner = createElement("UICorner", {
                    CornerRadius = UDim.new(0, 2) or UDim.new(1, 0)
                })
            }),
            Right = createElement("Frame", {
                BorderSizePixel = 0,
                BackgroundColor3 = color,
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.fromScale(1, 0),
                Size = UDim2.fromScale(0.36, 1)
            }, {
                Corner = createElement("UICorner", {
                    CornerRadius = UDim.new(0, 2) or UDim.new(1, 0)
                })
            })
        })
    end)
end

function RadioIcons.lock(props)
    return imageOr("lock", props, function()
        local color = props.color or RadioTheme.LOCK
        local holeColor = props.holeColor or RadioTheme.BLUE

        return container(props, {
            Shackle = createElement("Frame", {
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(0.5, 0),
                Position = UDim2.fromScale(0.5, 0.03),
                Size = UDim2.fromScale(0.56, 0.6)
            }, {
                Corner = createElement("UICorner", {
                    CornerRadius = UDim.new(0.5, 0) or UDim.new(1, 0)
                }),
                Stroke = createElement("UIStroke", {
                    Color = color,
                    Thickness = props.shackleThickness or 9,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                })
            }),
            Body = createElement("Frame", {
                BorderSizePixel = 0,
                ZIndex = 2,
                BackgroundColor3 = color,
                AnchorPoint = Vector2.new(0.5, 1),
                Position = UDim2.fromScale(0.5, 1),
                Size = UDim2.fromScale(1, 0.56)
            }, {
                Corner = createElement("UICorner", {
                    CornerRadius = UDim.new(0.14, 0) or UDim.new(1, 0)
                }),
                Hole = createElement("Frame", {
                    BorderSizePixel = 0,
                    BackgroundColor3 = holeColor,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.5, 0.42),
                    Size = UDim2.fromScale(0.17, 0.27)
                }, {
                    Corner = createElement("UICorner", {
                        CornerRadius = UDim.new(1, 0)
                    }),
                    Ratio = createElement("UIAspectRatioConstraint", {
                        AspectRatio = 1
                    })
                }),
                Slot = createElement("Frame", {
                    BorderSizePixel = 0,
                    BackgroundColor3 = holeColor,
                    AnchorPoint = Vector2.new(0.5, 0),
                    Position = UDim2.fromScale(0.5, 0.45),
                    Size = UDim2.fromScale(0.07, 0.28)
                }, {
                    Corner = createElement("UICorner", {
                        CornerRadius = UDim.new(1, 0)
                    })
                })
            })
        })
    end)
end

function RadioIcons.speaker(props)
    return imageOr("speaker", props, function()
        local color = props.color or RadioTheme.WHITE
        local children = rows(10, 26, function(p5)
            local v3 = math.abs(p5 - 0.5) * 2

            if v3 <= 0.46 then
                return 1
            end

            return (1 - v3) / 0.54
        end, color, 1, Vector2.new(6, 0))

        children.Box = createElement("Frame", {
            BorderSizePixel = 0,
            BackgroundColor3 = color,
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.fromOffset(9, 12)
        }, {
            Corner = createElement("UICorner", {
                CornerRadius = UDim.new(0, 2) or UDim.new(1, 0)
            })
        })

        local _ = { 14, 26 }

        for v4, v5 in {} do
            children["Wave" .. v4] = createElement("Frame", {
                BackgroundTransparency = 1,
                ClipsDescendants = true,
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 16, 0.5, 0),
                Size = UDim2.fromOffset(v5 / 2 + 4, v5 + 4)
            }, {
                Ring = createElement("Frame", {
                    BackgroundTransparency = 1,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.new(0, 0, 0.5, 0),
                    Size = UDim2.fromOffset(v5, v5)
                }, {
                    Corner = createElement("UICorner", {
                        CornerRadius = UDim.new(1, 0)
                    }),
                    Stroke = createElement("UIStroke", {
                        Thickness = 3,
                        Color = color
                    })
                })
            })
        end

        return container(props, children)
    end)
end

function RadioIcons.bass(props)
    return imageOr("bass", props, function()
        local color = props.color or RadioTheme.WHITE
        local children = {}
        local heights = props.heights or { 2, 3, 5, 1 }
        local n1 = 0

        for _, height in heights do
            n1 = math.max(n1, height)
        end

        for key, height in heights do
            for i = 1, height do
                children[("Seg%d_%d"):format(key, i)] = createElement("Frame", {
                    BorderSizePixel = 0,
                    BackgroundColor3 = color,
                    AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new(0, (key - 1) * 10, 1, -(i - 1) * 5),
                    Size = UDim2.fromOffset(7, 3)
                })
            end
        end

        return container(props, children)
    end)
end

function RadioIcons.robux(props)
    return imageOr("robux", props, function()
        local color = props.color or RadioTheme.WHITE

        return container(props, {
            Outer = createElement("Frame", {
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.new(1, -4, 1, -4)
            }, {
                Corner = createElement("UICorner", {
                    CornerRadius = UDim.new(0.3, 0) or UDim.new(1, 0)
                }),
                Stroke = createElement("UIStroke", {
                    Thickness = 3,
                    Color = color
                })
            }),
            Inner = createElement("Frame", {
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromScale(0.36, 0.36)
            }, {
                Corner = createElement("UICorner", {
                    CornerRadius = UDim.new(0.2, 0) or UDim.new(1, 0)
                }),
                Stroke = createElement("UIStroke", {
                    Thickness = 3,
                    Color = color
                })
            })
        })
    end)
end

function RadioIcons.remove(props)
    return createElement("Frame", {
        BorderSizePixel = 0,
        BackgroundColor3 = props.color or RadioTheme.RED,
        BackgroundTransparency = props.transparency or 0,
        Size = props.size,
        Position = props.position or UDim2.new(),
        AnchorPoint = props.anchorPoint or Vector2.new(),
        ZIndex = props.zIndex
    }, {
        Corner = createElement("UICorner", {
            CornerRadius = UDim.new(1, 0)
        }),
        Stroke = createElement("UIStroke", {
            Thickness = 1.5,
            Color = props.ringColor or RadioTheme.WHITE,
            Transparency = props.transparency or 0
        }),
        Minus = createElement("Frame", {
            BorderSizePixel = 0,
            BackgroundColor3 = props.ringColor or RadioTheme.WHITE,
            BackgroundTransparency = props.transparency or 0,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromScale(0.56, 0.14)
        })
    })
end

return RadioIcons
