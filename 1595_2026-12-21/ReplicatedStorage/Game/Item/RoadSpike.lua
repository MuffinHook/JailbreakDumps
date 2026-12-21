local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ActionButtonService = require(ReplicatedStorage.ActionButton.ActionButtonService)
local RayCast = require(ReplicatedStorage.Module.RayCast)
local Basic = require(script.Parent.Basic)
local t1 = {}

t1.Motion = {
    Hip = {
        Springs = {
            ItemOffset = Vector3.new(0, 0.5, -1),
            ItemRotation = Vector3.new(),
            NeckRotation = Vector3.new(),
            WaistRotation = Vector3.new()
        }
    },
    Place = {
        Springs = {
            ItemOffset = Vector3.new(0, 2.4, -1.7),
            NeckRotation = Vector3.new(0.7853982, 0, 0),
            WaistRotation = Vector3.new(-1.8849556, 0, 0),
            ItemRotation = Vector3.new()
        }
    },
    RightWristRotation = CFrame.new(),
    LeftWristRotation = CFrame.new()
}
t1.MaxLength = 48

local Event
local RoadSpike = {}

RoadSpike.__ClassName = "RoadSpike"
RoadSpike.__index = RoadSpike
setmetatable(RoadSpike, Basic)

function RoadSpike.Init(self)
    Event = self.Event
end

function RoadSpike.new(p2, p3, p4)
    local self = Basic.new(p2, p3, t1, p4)

    setmetatable(self, RoadSpike)
    self.IgnoreList = { self.Character, workspace.Items }
    self:SetupBeam()
    self:SetupGui()
    self:DefaultDisableCamLock()

    return self
end

function RoadSpike.SetupGui(self)
    if self.Local then
        self.Maid:GiveTask(ActionButtonService.add({
            name = "reload",
            priority = 750,
            image = "rbxassetid://4939737424",
            keyCodes = { Enum.KeyCode.R, Enum.KeyCode.ButtonX },
            onPressed = function()
                -- decoded: "jqnfzac2"
                Event:FireServer("j" .. ("qqc6y"):sub(2, 2):reverse():reverse():reverse() .. "" .. "" .. ("lyzfnxxk"):sub(3, 5):reverse() .. "" .. "" .. ("xtad"):sub(3, 3):reverse() .. "" .. "c2")
            end
        }))
    end
end

function RoadSpike.SetupBeam(self)
    local Attachment = Instance.new("Attachment")

    Attachment.Orientation = Vector3.new(90, 0, 0)
    Attachment.Position = Vector3.new(0, 0, 0)
    Attachment.Parent = self.Center

    local Beam = Instance.new("Beam")

    Beam.Transparency = NumberSequence.new(0)
    Beam.TextureMode = Enum.TextureMode.Static
    Beam.Texture = ("rbxassetid://%d"):format(4556309780)
    Beam.TextureLength = 6
    Beam.Width0 = 6
    Beam.Width1 = 6
    Beam.Attachment1 = Attachment
    Beam.Segments = 1
    Beam.FaceCamera = true
    Beam.Enabled = false
    Beam.Parent = self.Center
    self.Beam = Beam
    self.StartPosition = nil
    self.EndPosition = nil
    self.TempPart = nil
end

function RoadSpike.PlaceBeam(self, position)
    if self.StartPosition == nil then
        if self.TempPart ~= nil then
            self.TempPart:Destroy()
            self.TempPart = nil
        end

        local Part = Instance.new("Part")

        Part.Anchored = true
        Part.Transparency = 1
        Part.CanCollide = false
        Part.CFrame = CFrame.new(position)
        Part.Parent = workspace
        self.TempPart = Part

        local Attachment = Instance.new("Attachment")

        Attachment.Orientation = Vector3.new(90, 0, 0)
        Attachment.Position = Vector3.new(0, 0, 0)
        Attachment.Parent = Part
        self.Beam.Attachment0 = Attachment
        self.Beam.Enabled = true
    elseif self.EndPosition == nil then
        self.TempPart:Destroy()
        self.TempPart = nil
        self.Beam.Enabled = false
    end

    if self.StartPosition == nil then
        self.StartPosition = position
    elseif self.EndPosition == nil then
        self.EndPosition = position

        if self.Local then
            -- decoded: "uhqxm2hx"
            Event:FireServer(
                "u" .. ("zaxvhyug8"):sub(5, 5):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("bgmxqi5wg"):sub(3, 5):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("uh2r"):sub(2, 3):reverse():reverse():reverse():reverse():reverse() .. "" .. "x",
                self.StartPosition,
                self.EndPosition
            )
        end
    end

    if self.StartPosition ~= nil and self.EndPosition ~= nil then
        self.StartPosition = nil
        self.EndPosition = nil
    end
end

function RoadSpike.GetRightArmPosition(self)
    return self.Center.CFrame * Vector3.new(0.4, 0, 0)
end

function RoadSpike.GetLeftArmPosition(self)
    return self.Center.CFrame * Vector3.new(-0.4, 0, 0)
end

function RoadSpike.Click(self)
    local hit, position = RayCast.RayIgnoreNonCollideWithIgnoreList(
        self.Center.Position,
        Vector3.new(0, -1, 0),
        10,
        self.IgnoreList
    )

    if self.Local and hit == nil then
        return false
    end

    self.SpringItemOffset:SetTarget(self.Config.Motion.Place.Springs.ItemOffset)
    self.SpringNeckRotation:SetTarget(self.Config.Motion.Place.Springs.NeckRotation)
    self.SpringWaistRotation:SetTarget(self.Config.Motion.Place.Springs.WaistRotation)
    task.delay(0.3, function()
        if self.Destroyed then
            return
        end

        self.SpringItemOffset:SetTarget(self.Config.Motion.Hip.Springs.ItemOffset)
        self.SpringNeckRotation:SetTarget(self.Config.Motion.Hip.Springs.NeckRotation)
        self.SpringWaistRotation:SetTarget(self.Config.Motion.Hip.Springs.WaistRotation)
        self:PlaceBeam(position)
    end)
end

function RoadSpike.ShootBegin(self, input)
    self:Click()

    if self.Local then
        self:BroadcastInputBegan(input)
    end
end

function RoadSpike.InputBegan(self, input, p13)
    if p13 then
        return false
    end

    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.ButtonR2 then
        self:ShootBegin(input)
    end

    Basic.InputBegan(self, input, p13)
end

function RoadSpike.InputEnded(_)
end

local sequence = ColorSequence.new(Color3.new(1, 0, 0))
local sequence2 = ColorSequence.new(Color3.new(1, 1, 1))

function RoadSpike.Stepped(self)
    Basic.Stepped(self)

    if self.StartPosition ~= nil then
        local _, position = RayCast.RayIgnoreNonCollideWithIgnoreList(
            self.Center.Position,
            Vector3.new(0, -1, 0),
            10,
            self.IgnoreList
        )

        if (self.StartPosition - position).Magnitude > self.Config.MaxLength then
            if self.Local then
                self.Beam.Color = sequence
            else
                self.Beam.Enabled = false
            end
        elseif self.Local then
            self.Beam.Color = sequence2
        else
            self.Beam.Enabled = true
        end
    end
end

function RoadSpike.Unequip(self)
    if self.TempPart then
        self.TempPart:Destroy()
        self.TempPart = nil
    end

    self.Beam:Destroy()
    self.Beam = nil
    self.StartPosition = nil
    self.EndPosition = nil
end

function RoadSpike.Destroy(self)
    self:Unequip()
    Basic.Destroy(self)
end

return RoadSpike
