local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ActionButtonService = require(script.Parent.Parent.ActionButtonService)
local CircularProgressBar = require(script.Parent.CircularProgressBar)
local ControllerImage = require(ReplicatedStorage.ControllerImage)
local InputUtils = require(script.Parent.InputUtils)
local InputUtils2 = require(ReplicatedStorage.Std.InputUtils)
local Roact = require(ReplicatedStorage.Roact)
local ColorUtils = require(ReplicatedStorage.Std.ColorUtils)
local createElement = Roact.createElement

return function(p1, p2, p3, zIndex, size, position)
    local v1: string = ("%s_%d_%s"):format(p2, p3, "pressed")
    local v2 = ("%s_%d_%s"):format(p2, p3, "onReleased")
    local v3 = ("%s_%d_%s"):format(p2, p3, "onPressed")
    local v4 = ("%s_%d_%s"):format(p2, p3, "image")
    local v5 = ("%s_%d_%s"):format(p2, p3, "keyCode")
    local v6 = p1[("%s_%d_%s"):format(p2, p3, "button")]
    local v7 = p1[v5]
    local v8: string = v6 and v6.primary
    local textColor3 = Color3.fromRGB(177, 195, 216)

    if v6 and v6.saturateTo then
        textColor3 = ColorUtils.saturateTo(textColor3, v6.saturateTo)
    end

    local v9 = ColorUtils.brightenBy(textColor3, -0.3)
    local imageLabelProps = {
        BackgroundTransparency = 1,
        Active = false,
        Size = UDim2.new(1, 0, 0.8, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Image = p1[v4],
        ImageColor3 = p1[v1] and v9 or textColor3
    }
    local children = {}

    if v6 and v6.title then
        imageLabelProps.Position = UDim2.new(0.5, 0, 0.4, 0)
        imageLabelProps.Size = UDim2.new(1, 0, 0.8, 0)
        children.Label = createElement("TextLabel", {
            BackgroundTransparency = 1,
            TextScaled = true,
            Size = UDim2.new(0.8, 0, 0.2, 0),
            AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0.6, 0),
            TextColor3 = p1[v1] and v9 or textColor3,
            Text = v6.title,
            Font = Enum.Font.LuckiestGuy
        })
    end

    children.ImageLabel = createElement("ImageLabel", imageLabelProps, {
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = 1
        })
    })

    local v10 = if p1[v1] then 0.5 else 1

    if v7 then
        if InputUtils.isGamepadKeyCode(v7) then
            children.Input = ControllerImage:GetRoactImageLabel(v7, "Dark", {
                ZIndex = 4,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Size = UDim2.new(0.7 * v10, 0, 0.7 * v10, 0),
                Position = UDim2.new(0.8, 0, 0.8, 0)
            })
        else
            children.Input = createElement("TextLabel", {
                BackgroundTransparency = 1,
                TextStrokeTransparency = 0,
                TextScaled = true,
                ZIndex = 4,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Size = UDim2.new(0.5 * v10, 0, 0.5 * v10, 0),
                Position = UDim2.new(0.9, 0, 0.9, 0),
                TextColor3 = textColor3,
                TextStrokeColor3 = Color3.new(0, 0, 0),
                FontFace = Font.fromName("Oswald", Enum.FontWeight.Bold),
                Text = InputUtils2.formatKeyCodeLabel(v7)
            })
        end
    end

    if v6 and v6.progressBinding then
        children.Progress = createElement(CircularProgressBar, {
            zIndex = 3,
            progressBinding = v6.progressBinding,
            size = UDim2.fromScale(0.94, 0.94),
            color = p1[v1] and v9 or textColor3
        })
    end

    local backgroundTransparency = if v8 then 0.5 else 0.6

    if p1[v1] then
        backgroundTransparency -= 0.2
    end

    if v8 then
        children.UIStroke = createElement("UIStroke", {
            Thickness = 0.03,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            BorderStrokePosition = Enum.BorderStrokePosition.Inner,
            Color = Color3.new(1, 1, 1),
            StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
            BorderOffset = UDim.new(0.003, 0)
        })
    end

    children.UICorner = createElement("UICorner", {
        CornerRadius = UDim.new(1, 0)
    })

    return createElement("TextButton", {
        Text = "",
        ZIndex = zIndex,
        BackgroundTransparency = backgroundTransparency,
        BackgroundColor3 = Color3.new(0, 0, 0),
        Size = size,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = position,
        Active = v6 and not v6.noSink,
        [Roact.Ref] = function(instance)
            if instance and v6 and v6.name then
                instance:SetAttribute("ActionButtonName", v6.name)
            elseif instance then
                instance:SetAttribute("ActionButtonName", nil)
            end
        end,
        [Roact.Event.InputBegan] = function(_, noSinkTouchInput)
            if noSinkTouchInput.UserInputType == Enum.UserInputType.Touch
                or noSinkTouchInput.UserInputType == Enum.UserInputType.MouseButton1 then
                local allowTouchSlide = v6.allowTouchSlide
                    and noSinkTouchInput.UserInputState == Enum.UserInputState.Change

                if noSinkTouchInput.UserInputState == Enum.UserInputState.Begin or allowTouchSlide then
                    v6._inputTypePressed = noSinkTouchInput.UserInputType

                    local noSink = v6.noSink and noSinkTouchInput.UserInputType == Enum.UserInputType.Touch

                    if noSink then
                        v6._noSinkTouchInput = noSinkTouchInput
                        ActionButtonService.registerNoSinkTouch(noSinkTouchInput)
                    end

                    if p1[v3] then
                        p1[v3](noSinkTouchInput.UserInputType)
                    end

                    local v11 = p1[v2]

                    v6._enteredViaSlide = allowTouchSlide
                    v6._maid.waitForEnd = noSinkTouchInput:GetPropertyChangedSignal("UserInputState"):Connect(function()
                        if noSinkTouchInput.UserInputState == Enum.UserInputState.End then
                            v6._maid.waitForEnd = nil

                            if noSink then
                                v6._noSinkTouchInput = nil
                                ActionButtonService.unregisterNoSinkTouch(noSinkTouchInput)
                            end

                            if v11 then
                                v11(noSinkTouchInput.UserInputType)
                            end
                        end
                    end)
                end
            end
        end,
        [Roact.Event.MouseLeave] = function()
            if v6 and v6._enteredViaSlide then
                v6._maid.waitForEnd = nil

                local _noSinkTouchInput = v6._noSinkTouchInput

                if _noSinkTouchInput then
                    v6._noSinkTouchInput = nil
                    ActionButtonService.unregisterNoSinkTouch(_noSinkTouchInput)
                end

                local v12 = p1[v2]

                if v12 then
                    v12()
                end
            end
        end
    }, children)
end
