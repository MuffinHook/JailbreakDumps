local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local LocalPlayer = Players.LocalPlayer
local t1 = { "BasePart", "Decal", "Beam", "ParticleEmitter", "Trail", "Fire", "Smoke", "Sparkles", "Explosion" }

local function getHiddenProperty(instance)
    for _, className in t1 do
        if instance:IsA(className) then
            return "LocalTransparencyModifier", 1
        end
    end

    if instance:IsA("SurfaceGui") or instance:IsA("BillboardGui") then
        return "Enabled", false
    end

    if instance:IsA("Humanoid") then
        return "DisplayDistanceType", Enum.HumanoidDisplayDistanceType.None
    end

    return nil, nil
end

local DealershipCutsceneHider = {}

DealershipCutsceneHider.__index = DealershipCutsceneHider

function DealershipCutsceneHider.new(shouldSkip: ((...any) -> ...any)?)
    local self = setmetatable({}, DealershipCutsceneHider)

    self._maid = Maid.new()
    self._shouldSkip = shouldSkip
    self._hidden = {}
    self._watchedRoots = {}
    self._adornedGuis = {}

    local PlayerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")

    if PlayerGui then
        self._playerGui = PlayerGui
        self._maid:GiveTask(PlayerGui.DescendantAdded:Connect(function(descendant)
            self:_watchAdornedGui(descendant)
        end))
    end

    self._maid:GiveTask(function()
        for _, value in self._adornedGuis do
            value:Disconnect()
        end

        local _adornedGuis = self._adornedGuis

        table.clear(_adornedGuis)
    end)

    return self
end

function DealershipCutsceneHider:hide(descendant)
    if self._hidden[descendant] or self._shouldSkip and self._shouldSkip(descendant) then
        return
    end

    local property, v1 = getHiddenProperty(descendant)

    if not property then
        return
    end

    local t2 = {
        connection = nil,
        property = property,
        original = descendant[property]
    }

    self._hidden[descendant] = t2
    descendant[property] = v1

    if property ~= "LocalTransparencyModifier" then
        t2.connection = descendant:GetPropertyChangedSignal(property):Connect(function()
            local original = descendant[property]

            if original ~= v1 then
                t2.original = original
                descendant[property] = v1
            end
        end)
    end
end

function DealershipCutsceneHider:show(p3)
    local v2 = self._hidden[p3]

    if not v2 then
        return
    end

    self._hidden[p3] = nil

    if v2.connection then
        v2.connection:Disconnect()
    end

    p3[v2.property] = v2.original
end

function DealershipCutsceneHider:hideTree(character, p5: boolean?)
    self:hide(character)

    for _, descendant in character:GetDescendants() do
        self:hide(descendant)
    end

    if p5 and not self._watchedRoots[character] then
        self._watchedRoots[character] = true
        self._maid[character] = character.DescendantAdded:Connect(function(descendant)
            self:hide(descendant)
        end)
    end

    self:_updateAdornedGuis()
end

function DealershipCutsceneHider:showTree(character)
    if self._watchedRoots[character] then
        self._watchedRoots[character] = nil
        self._maid[character] = nil
    end

    self:show(character)

    for _, descendant in character:GetDescendants() do
        self:show(descendant)
    end

    self:_updateAdornedGuis()
end

function DealershipCutsceneHider:hideOtherPlayers()
    local function watchPlayer(player)
        if player == LocalPlayer then
            return
        end

        if player.Character then
            self:hideTree(player.Character, true)
        end

        self._maid:GiveTask(player.CharacterAdded:Connect(function(character)
            self:hideTree(character, true)
        end))
    end

    for _, player in Players:GetPlayers() do
        watchPlayer(player)
    end

    self._maid:GiveTask(Players.PlayerAdded:Connect(watchPlayer))
end

function DealershipCutsceneHider:_isInHiddenTree(adornee)
    if not adornee or self._shouldSkip and self._shouldSkip(adornee) then
        return false
    end

    if self._hidden[adornee] then
        return true
    end

    for ancestor in self._watchedRoots do
        if adornee:IsDescendantOf(ancestor) then
            return true
        end
    end

    return false
end

function DealershipCutsceneHider:_updateAdornedGui(descendant)
    local Adornee = descendant.Adornee

    if self:_isInHiddenTree(Adornee) then
        self:hide(descendant)
    else
        self:show(descendant)
    end
end

function DealershipCutsceneHider:_watchAdornedGui(descendant)
    if self._adornedGuis[descendant] or not descendant:IsA("BillboardGui") and not descendant:IsA("SurfaceGui") then
        return
    end

    self._adornedGuis[descendant] = descendant:GetPropertyChangedSignal("Adornee"):Connect(function()
        self:_updateAdornedGui(descendant)
    end)
    self:_updateAdornedGui(descendant)
end

function DealershipCutsceneHider:_updateAdornedGuis()
    local _playerGui = self._playerGui

    if _playerGui then
        for _, descendant in _playerGui:GetDescendants() do
            if self._adornedGuis[descendant] then
                self:_updateAdornedGui(descendant)
            else
                self:_watchAdornedGui(descendant)
            end
        end
    end
end

function DealershipCutsceneHider:Destroy()
    self._maid:DoCleaning()

    local _watchedRoots = self._watchedRoots

    table.clear(_watchedRoots)

    for key in self._hidden do
        self:show(key)
    end
end

return DealershipCutsceneHider
