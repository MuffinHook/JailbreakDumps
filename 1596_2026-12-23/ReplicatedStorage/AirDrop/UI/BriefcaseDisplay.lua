local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local ColorUtils = require(ReplicatedStorage.Std.ColorUtils)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local RewardSpinnerConsts = require(ReplicatedStorage.RewardSpinner.RewardSpinnerConsts)
local BriefcaseDisplay = Roact.PureComponent:extend("BriefcaseDisplay")

function BriefcaseDisplay.init(self)
    self.maid = Maid.new()
    self:setState({
        probs = {}
    })
end

function BriefcaseDisplay.render(self)
    local probs = self.props.probs or self.state.probs
    local children = {}
    local count = #RewardSpinnerConsts.RARITIES

    for i = 1, count do
        local v1 = RewardSpinnerConsts.RARITIES[i]
        local xScale = (probs[v1.id] or 0) / 100

        children[i] = createElement("Frame", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 1 / count, 0),
            Position = UDim2.new(0, 0, (i - 1) / count, 0)
        }, {
            Progress = createElement("Frame", {
                BorderSizePixel = 0,
                BackgroundColor3 = v1.color,
                Size = UDim2.new(xScale, 0, 1, 0)
            }),
            Title = createElement("Frame", {
                BackgroundTransparency = 1,
                BackgroundColor3 = Color3.new(1, 0, 0),
                Size = UDim2.new(1, 0, 1, 0),
                Position = UDim2.new(0, 0, 0, 0)
            }, {
                Text = createElement("TextLabel", {
                    BackgroundTransparency = 1,
                    LineHeight = 1,
                    TextScaled = true,
                    Size = UDim2.new(0.9, 0, 1, 0),
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Text = ("%s: %d%%"):format(v1.name, xScale * 100 or 0),
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Font = Enum.Font.Bangers,
                    TextColor3 = ColorUtils.brightenBy(v1.color, -0.9)
                })
            })
        })
    end

    return createElement("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0)
    }, children)
end

function BriefcaseDisplay.didMount(self)
    if self.props.probsFolder then
        local function f()
            local probs = {}

            for i = 1, #RewardSpinnerConsts.RARITIES do
                local child = self.props.probsFolder:FindFirstChild((tostring(i)))

                if child then
                    probs[i] = child.Value
                end
            end

            self:setState({
                probs = probs
            })
        end

        self.maid:GiveTask(RxInstanceUtils.observeChildren(self.props.probsFolder, function(p4, maid)
            f()
            maid:GiveTask(p4.Changed:Connect(f))
        end))
    end
end

function BriefcaseDisplay.willUnmount(self)
    self.maid:DoCleaning()
end

return BriefcaseDisplay
