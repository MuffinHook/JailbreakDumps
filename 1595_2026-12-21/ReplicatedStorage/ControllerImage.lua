local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Dictionary = require(ReplicatedStorage.EzUi.Dictionary)
local Roact = require(script.Parent.Roact)
local ControllerImage = {}
local t1 = {}

t1.ButtonA = "rbxassetid://129272408813511"
t1.ButtonCross = "rbxassetid://123705746509283"
t1.ButtonB = "rbxassetid://127556782775053"
t1.ButtonCircle = "rbxassetid://122583701211819"
t1.ButtonX = "rbxassetid://73813905214844"
t1.ButtonSquare = "rbxassetid://92569297299158"
t1.ButtonY = "rbxassetid://117062443938201"
t1.ButtonTriangle = "rbxassetid://74071396596863"
t1.ButtonLB = "rbxassetid://91284550808190"
t1.ButtonL1 = "rbxassetid://97504033400172"
t1.ButtonLT = "rbxassetid://118517862748644"
t1.ButtonL2 = "rbxassetid://95956779925483"
t1.ButtonLS = "rbxassetid://106207846576627"
t1.ButtonL3 = "rbxassetid://127657906460383"
t1.ButtonRB = "rbxassetid://97852467329974"
t1.ButtonR1 = "rbxassetid://110544527420590"
t1.ButtonRT = "rbxassetid://76350478214517"
t1.ButtonR2 = "rbxassetid://86541840511550"
t1.ButtonRS = "rbxassetid://102865066343569"
t1.ButtonR3 = "rbxassetid://113691405405299"
t1.ButtonStart = "rbxassetid://136165536854877"
t1.ButtonOptions = "rbxassetid://79615379745180"
t1.ButtonSelect = "rbxassetid://112050690423009"
t1.ButtonShare = "rbxassetid://115824374337656"
t1.ButtonTouchpad = "rbxassetid://72958698211418"
t1.DPad = "rbxassetid://106521345981437"
t1.DPadUp = "rbxassetid://126615478248067"
t1.DPadDown = "rbxassetid://123889254459819"
t1.DPadRight = "rbxassetid://84358945169077"
t1.DPadLeft = "rbxassetid://71226209530396"
t1.PSDPad = "rbxassetid://137647630498871"
t1.PSDPadUp = "rbxassetid://110490172682233"
t1.PSDPadDown = "rbxassetid://122086043275068"
t1.PSDPadRight = "rbxassetid://125339474802706"
t1.PSDPadLeft = "rbxassetid://116409886750178"

local function getImageIdForKeyCode(keyCode)
    local isButtonCross = UserInputService:GetStringForKeyCode(Enum.KeyCode.ButtonA) == "ButtonCross"
    local String = UserInputService:GetStringForKeyCode(keyCode)

    if isButtonCross and String:find("DPad") then
        String = "PS" .. String
    end

    return t1[String] or UserInputService:GetImageForKeyCode(keyCode)
end

local function getImageInstance(p1, p2, _)
    local imageInstance = Instance.new(p1)

    imageInstance.BackgroundTransparency = 1
    imageInstance.BorderSizePixel = 1
    imageInstance.Image = UserInputService:GetImageForKeyCode(p2)
    imageInstance.Size = UDim2.fromScale(1, 1)

    return imageInstance
end

function ControllerImage.GetImageLabel(_, p5, _)
    local ImageLabel = Instance.new("ImageLabel")

    ImageLabel.BackgroundTransparency = 1
    ImageLabel.BorderSizePixel = 1
    ImageLabel.Image = UserInputService:GetImageForKeyCode(p5)
    ImageLabel.Size = UDim2.fromScale(1, 1)

    return ImageLabel
end

function ControllerImage.GetImageButton(_, p8, _)
    local ImageButton = Instance.new("ImageButton")

    ImageButton.BackgroundTransparency = 1
    ImageButton.BorderSizePixel = 1
    ImageButton.Image = UserInputService:GetImageForKeyCode(p8)
    ImageButton.Size = UDim2.fromScale(1, 1)

    return ImageButton
end

local function getRoactImageInstance(p10, keyCode, _, p12, children)
    local t2 = {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Image = getImageIdForKeyCode(keyCode),
        Size = UDim2.new(1, 0, 1, 0)
    }

    if not children then
        children = {}
    end

    if not children.AspectRatio then
        children.AspectRatio = Roact.createElement("UIAspectRatioConstraint", {
            AspectRatio = 1
        })
    end

    return Roact.createElement(p10, Dictionary.merge(t2, p12), children)
end

function ControllerImage.GetRoactImageLabel(_, keyCode, p14, p15, children)
    return getRoactImageInstance("ImageLabel", keyCode, p14, p15, children)
end

function ControllerImage.GetRoactImageButton(_, keyCode, p17, p18, children)
    return getRoactImageInstance("ImageButton", keyCode, p17, p18, children)
end

ControllerImage.getImageIdForKeyCode = getImageIdForKeyCode

return ControllerImage
