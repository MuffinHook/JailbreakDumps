local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ManifestBinder = require(ReplicatedStorage.ManifestBinder)
local Maid = require(ReplicatedStorage.Std.Maid)
local Interval = require(ReplicatedStorage.Std.Interval)
local Roact = require(ReplicatedStorage.Roact)
local BaseObject = require(ReplicatedStorage.Std.BaseObject)
local createElement = Roact.createElement

local function wipeTags(p1)
    local Tags = CollectionService:GetTags(p1)

    for _, tag in ipairs(Tags) do
        CollectionService:RemoveTag(p1, tag)
    end
end

local function wipeTagsRecursively(instance)
    wipeTags(instance)

    for _, descendant in ipairs(instance:GetDescendants()) do
        wipeTags(descendant)
    end
end

local t1 = {}

t1.__index = t1

function t1.new(character)
    local self = {}

    setmetatable(self, t1)
    self.character = character
    self._maid = Maid.new()
    self.onScreen = false
    self.lastOnScreenChanged = 0

    local Model = Instance.new("Model")
    local cloneRef = {}

    local function shouldCopy(child)
        if child:IsA("BasePart")
            or child:IsA("Shirt")
            or child:IsA("Pants")
            or child:IsA("CharacterMesh")
            or child:IsA("WrapTarget")
            or child:IsA("Decal")
            or child:IsA("Accessory")
            or child:IsA("Humanoid") then
            return true
        end

        return false
    end

    local function copy(p2, parent)
        local clone = p2:Clone()

        if not clone then
            return
        end

        if p2:IsA("CharacterAppearance") then
            local child = parent:FindFirstChild(clone.Name)

            if child then
                cloneRef[child] = nil
                child:Destroy()
            end
        end

        clone:ClearAllChildren()
        clone.Parent = parent
        wipeTags(clone)

        if clone:IsA("BasePart") then
            clone.Anchored = true
            cloneRef[clone] = p2
        elseif clone:IsA("Humanoid") then
            clone.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
        end

        for _, child in ipairs(p2:GetChildren()) do
            copy(child, clone)
        end

        return clone
    end

    local function handleObj(child)
        if shouldCopy(child) then
            copy(child, Model)
        end
    end

    for _, child in ipairs(character:GetChildren()) do
        if shouldCopy(child) then
            copy(child, Model)
        end
    end

    self._maid:GiveTask(character.ChildAdded:Connect(handleObj))
    self.characterClone = Model
    self.cloneRef = cloneRef
    self._maid:GiveTask(Model)

    return self
end

function t1.Update(self)
    for key, value in pairs(self.cloneRef) do
        key.CFrame = value.CFrame
    end
end

function t1.Destroy(self)
    self._maid:Destroy()
    setmetatable(self, nil)
end

local CCTV = Roact.PureComponent:extend("CCTV")

CCTV.defaultProps = {
    active = true
}

function CCTV.init(self)
    self.cameraRef = Roact.createRef()
    self.viewportRef = Roact.createRef()
    self.fuzzRef = Roact.createRef()
    self._maid = Maid.new()
end

function CCTV.render(self)
    return createElement("Frame", {
        BorderSizePixel = 0,
        ClipsDescendants = true,
        BackgroundTransparency = if not self.props.disabled then 1 else 0,
        BackgroundColor3 = Color3.new(0.4, 0, 0),
        Size = self.props.size,
        Position = self.props.position,
        LayoutOrder = self.props.layoutOrder,
        AnchorPoint = Vector2.new(0.5, 0.5)
    }, {
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0.015625, 0)
        }),
        UIStroke = createElement("UIStroke", {
            Thickness = 2,
            Color = Color3.new(1, 0, 0),
            Enabled = self.props.active
        }),
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = self.props.aspectRatio
        }),
        ViewportFrame = createElement("ViewportFrame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            CurrentCamera = self.cameraRef,
            ZIndex = 1,
            Visible = not self.props.disabled,
            [Roact.Ref] = self.viewportRef
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(0.015625, 0)
            }),
            Camera = createElement("Camera", {
                FieldOfView = self.props.fieldOfView,
                CFrame = self.props.cameraCFrame,
                [Roact.Ref] = self.cameraRef
            })
        }),
        Fuzz = createElement("ImageLabel", {
            BackgroundTransparency = 1,
            Image = "rbxassetid://8260530429",
            ImageTransparency = 0.5,
            Size = UDim2.new(1.1, 0, 1.1, 0),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            AnchorPoint = Vector2.new(0.5, 0.5),
            ZIndex = 10,
            [Roact.Ref] = self.fuzzRef
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(0.015625, 0)
            })
        }),
        Flash = createElement("Frame", {
            ZIndex = 20,
            BackgroundTransparency = self.props.flash,
            BackgroundColor3 = Color3.new(1, 1, 1),
            Size = UDim2.new(1, 1, 1),
            Visible = self.props.flash ~= nil
        })
    })
end

function CCTV._clear(self)
    local value = self.viewportRef:getValue()

    for _, child in ipairs(value:GetChildren()) do
        if not child:IsA("UICorner") and not child:IsA("Camera") then
            child:Destroy()
        end
    end
end

function CCTV._redraw(self)
    self:_clear()

    local maid = Maid.new()

    self._maid.canvasMaid = maid

    local value = self.viewportRef:getValue()
    local distance = self.props.distance
    local cameraCFrame = self.props.cameraCFrame
    local y = 2 * distance * math.tan((math.rad(self.props.fieldOfView / 2)))
    local x = y * self.props.aspectRatio
    local vector = Vector3.new(x, y, distance)
    local filterDescendantsInstances = { workspace:FindFirstChild("Items") }

    for _, player in ipairs(Players:GetPlayers()) do
        if player.Character then
            table.insert(filterDescendantsInstances, player.Character)
        end
    end

    local overlapParams = OverlapParams.new()

    overlapParams.FilterType = Enum.RaycastFilterType.Blacklist
    overlapParams.FilterDescendantsInstances = filterDescendantsInstances

    local parts = workspace:GetPartBoundsInBox(cameraCFrame * CFrame.new(0, 0, -vector.z * 0.5), vector, overlapParams)

    for _, part in ipairs(parts) do
        local clone = part:Clone()

        if clone then
            wipeTags(clone)

            for _, descendant in ipairs(clone:GetDescendants()) do
                wipeTags(descendant)
            end

            clone.Parent = value
        end
    end

    local Character = ManifestBinder.new("Character", {
        HumanoidRootPart = "HumanoidRootPart"
    }, function(p9)
        return BaseObject.new(p9)
    end)

    Character:Start()

    local t2 = {}

    local function onCharacterAdded(character)
        local v2 = t1.new(character)

        t2[character] = v2
        v2.characterClone.Parent = value
    end

    local function onCharacterRemoving(p10)
        local v3 = t2[p10]

        if v3 then
            v3:Destroy()
        end

        t2[p10] = nil
    end

    for _, v4 in Character:GetAll() do
        local obj = v4.obj
        local v5 = t1.new(obj)

        t2[obj] = v5
        v5.characterClone.Parent = value
    end

    Character:GetClassAddedSignal():Connect(function(character)
        local obj = character.obj
        local v6 = t1.new(obj)

        t2[obj] = v6
        v6.characterClone.Parent = value
    end)
    Character:GetClassRemovingSignal():Connect(function(character)
        local obj = character.obj
        local v7 = t2[obj]

        if v7 then
            v7:Destroy()
        end

        t2[obj] = nil
    end)
    maid:GiveTask(function()
        for _, value in t2 do
            value:Destroy()
        end

        table.clear(t2)
    end)
    maid:GiveTask(Interval.every(0.1):Connect(function()
        local now = os.clock()

        for _, value in t2 do
            local PrimaryPart = value.character.PrimaryPart

            if PrimaryPart then
                local v8 = PrimaryPart.Position - cameraCFrame.p
                local dot = v8.Unit:Dot(cameraCFrame.LookVector)
                local onScreen = v8.Magnitude < self.props.distance
                    and math.cos((math.rad(self.props.aspectRatio * self.props.fieldOfView / 2))) < dot

                if onScreen ~= value.onScreen then
                    value.onScreen = onScreen
                    value.lastOnScreenChanged = now

                    if onScreen and self.props.onCharacterEnter then
                        self.props.onCharacterEnter(value.character)
                    end
                end
            end

            if value.onScreen or now - value.lastOnScreenChanged < 1 then
                value:Update()
            end
        end
    end))

    local value2 = self.fuzzRef:getValue()
    local v1 = math.random() * 512

    maid:GiveTask(RunService.Heartbeat:Connect(function()
        local v9 = math.cos(os.clock() * 512 + v1)

        value2.Position = UDim2.new(0.5, 0, v9 * 0.05 + 0.5, 0)
    end))
end

function CCTV.didUpdate(self, prevProps)
    if (self.props.cameraCFrame.p - prevProps.cameraCFrame.p).Magnitude > 0.1 then
        self:_redraw()
    end
end

function CCTV.didMount(self)
    self:_redraw()
end

function CCTV.willUnmount(self)
    self._maid:DoCleaning()
end

return CCTV
