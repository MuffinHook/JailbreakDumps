require(script.Parent.Parent.Types)

return function(Iris, widgets)
    local t1 = {
        hasState = false,
        hasChildren = false,
        Args = {
            Image = 1,
            Size = 2,
            Rect = 3,
            ScaleType = 4,
            ResampleMode = 5,
            TileSize = 6,
            SliceCenter = 7,
            SliceScale = 8
        },
        Discard = function(thisWidget)
            thisWidget.Instance:Destroy()
        end
    }

    Iris.WidgetConstructor(
        "Image",
        widgets.extend(t1, {
            Events = {
                hovered = widgets.EVENTS.hover(function(thisWidget)
                    return thisWidget.Instance
                end)
            },
            Generate = function(_)
                local ImageLabel = Instance.new("ImageLabel")

                ImageLabel.Name = "Iris_Image"
                ImageLabel.BackgroundTransparency = 1
                ImageLabel.BorderSizePixel = 0
                ImageLabel.ImageColor3 = Iris._config.ImageColor
                ImageLabel.ImageTransparency = Iris._config.ImageTransparency
                widgets.applyFrameStyle(ImageLabel, true)

                return ImageLabel
            end,
            Update = function(thisWidget)
                local Instance = thisWidget.Instance

                Instance.Image = thisWidget.arguments.Image or widgets.ICONS.UNKNOWN_TEXTURE
                Instance.Size = thisWidget.arguments.Size

                if thisWidget.arguments.ScaleType then
                    Instance.ScaleType = thisWidget.arguments.ScaleType

                    if thisWidget.arguments.ScaleType == Enum.ScaleType.Tile and thisWidget.arguments.TileSize then
                        Instance.TileSize = thisWidget.arguments.TileSize
                    elseif thisWidget.arguments.ScaleType == Enum.ScaleType.Slice then
                        if thisWidget.arguments.SliceCenter then
                            Instance.SliceCenter = thisWidget.arguments.SliceCenter
                        end

                        if thisWidget.arguments.SliceScale then
                            Instance.SliceScale = thisWidget.arguments.SliceScale
                        end
                    end
                end

                if thisWidget.arguments.Rect then
                    Instance.ImageRectOffset = thisWidget.arguments.Rect.Min
                    Instance.ImageRectSize = Vector2.new(
                        thisWidget.arguments.Rect.Width,
                        thisWidget.arguments.Rect.Height
                    )
                end

                if thisWidget.arguments.ResampleMode then
                    Instance.ResampleMode = thisWidget.arguments.ResampleMode
                end
            end
        })
    )
    Iris.WidgetConstructor(
        "ImageButton",
        widgets.extend(t1, {
            Events = {
                clicked = widgets.EVENTS.click(function(thisWidget)
                    return thisWidget.Instance
                end),
                rightClicked = widgets.EVENTS.rightClick(function(thisWidget)
                    return thisWidget.Instance
                end),
                doubleClicked = widgets.EVENTS.doubleClick(function(thisWidget)
                    return thisWidget.Instance
                end),
                ctrlClicked = widgets.EVENTS.ctrlClick(function(thisWidget)
                    return thisWidget.Instance
                end),
                hovered = widgets.EVENTS.hover(function(thisWidget)
                    return thisWidget.Instance
                end)
            },
            Generate = function(_)
                local ImageButton = Instance.new("ImageButton")

                ImageButton.Name = "Iris_ImageButton"
                ImageButton.AutomaticSize = Enum.AutomaticSize.XY
                ImageButton.BackgroundColor3 = Iris._config.FrameBgColor
                ImageButton.BackgroundTransparency = Iris._config.FrameBgTransparency
                ImageButton.BorderSizePixel = 0
                ImageButton.Image = ""
                ImageButton.ImageTransparency = 1
                ImageButton.AutoButtonColor = false
                widgets.applyFrameStyle(ImageButton, true)
                widgets.UIPadding(ImageButton, Vector2.new(Iris._config.ImageBorderSize, Iris._config.ImageBorderSize))

                local ImageLabel = Instance.new("ImageLabel")

                ImageLabel.Name = "ImageLabel"
                ImageLabel.BackgroundTransparency = 1
                ImageLabel.BorderSizePixel = 0
                ImageLabel.ImageColor3 = Iris._config.ImageColor
                ImageLabel.ImageTransparency = Iris._config.ImageTransparency
                ImageLabel.Parent = ImageButton
                widgets.applyInteractionHighlights("Background", ImageButton, ImageButton, {
                    Color = Iris._config.FrameBgColor,
                    Transparency = Iris._config.FrameBgTransparency,
                    HoveredColor = Iris._config.FrameBgHoveredColor,
                    HoveredTransparency = Iris._config.FrameBgHoveredTransparency,
                    ActiveColor = Iris._config.FrameBgActiveColor,
                    ActiveTransparency = Iris._config.FrameBgActiveTransparency
                })

                return ImageButton
            end,
            Update = function(thisWidget)
                local ImageLabel = thisWidget.Instance.ImageLabel

                ImageLabel.Image = thisWidget.arguments.Image or widgets.ICONS.UNKNOWN_TEXTURE
                ImageLabel.Size = thisWidget.arguments.Size

                if thisWidget.arguments.ScaleType then
                    ImageLabel.ScaleType = thisWidget.arguments.ScaleType

                    if thisWidget.arguments.ScaleType == Enum.ScaleType.Tile and thisWidget.arguments.TileSize then
                        ImageLabel.TileSize = thisWidget.arguments.TileSize
                    elseif thisWidget.arguments.ScaleType == Enum.ScaleType.Slice then
                        if thisWidget.arguments.SliceCenter then
                            ImageLabel.SliceCenter = thisWidget.arguments.SliceCenter
                        end

                        if thisWidget.arguments.SliceScale then
                            ImageLabel.SliceScale = thisWidget.arguments.SliceScale
                        end
                    end
                end

                if thisWidget.arguments.Rect then
                    ImageLabel.ImageRectOffset = thisWidget.arguments.Rect.Min
                    ImageLabel.ImageRectSize = Vector2.new(
                        thisWidget.arguments.Rect.Width,
                        thisWidget.arguments.Rect.Height
                    )
                end

                if thisWidget.arguments.ResampleMode then
                    ImageLabel.ResampleMode = thisWidget.arguments.ResampleMode
                end
            end
        })
    )
end
