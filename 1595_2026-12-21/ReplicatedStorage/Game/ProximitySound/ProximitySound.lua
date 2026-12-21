local LocalPlayer = game:GetService("Players").LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local Audio = require(ReplicatedStorage.Std.Audio)
local PlayerUtils = require(ReplicatedStorage.Game.PlayerUtils)
local Interval = require(ReplicatedStorage.Std.Interval)
local ProximitySoundConsts = require(script.Parent.ProximitySoundConsts)
local ProximitySound = {}

ProximitySound.__index = ProximitySound

function ProximitySound.new(instance)
    local self = {}

    setmetatable(self, ProximitySound)
    self._maid = Maid.new()

    if not instance:GetAttribute(ProximitySoundConsts.ENABLED_ATTR_NAME) then
        instance:SetAttribute(ProximitySoundConsts.ENABLED_ATTR_NAME, false)
    end

    if not instance:GetAttribute(ProximitySoundConsts.RADIUS_ATTR_NAME) then
        instance:SetAttribute(ProximitySoundConsts.RADIUS_ATTR_NAME, 32)
    end

    if not instance:GetAttribute(ProximitySoundConsts.MAX_VOLUME_ATTR_NAME) then
        instance:SetAttribute(ProximitySoundConsts.MAX_VOLUME_ATTR_NAME, 1)
    end

    self._target = 0
    self._current = 0

    local function updateEnabled()
        if instance:GetAttribute(ProximitySoundConsts.ENABLED_ATTR_NAME) then
            self:Listen(instance)
        else
            self._maid._stop = nil
        end
    end

    self._maid:GiveTask(instance:GetAttributeChangedSignal(ProximitySoundConsts.ENABLED_ATTR_NAME):Connect(updateEnabled))

    if instance:GetAttribute(ProximitySoundConsts.ENABLED_ATTR_NAME) then
        self:Listen(instance)
    else
        self._maid._stop = nil
    end

    return self
end

function ProximitySound.Listen(self, instance)
    local sound
    local v1 = false
    local v2
    local _maid = self._maid

    _maid._listenLoop = Interval.every(0.5):Connect(function()
        local rootPart = PlayerUtils.getRootPart(LocalPlayer)

        if not rootPart or not rootPart:IsDescendantOf(workspace) then
            return
        end

        local distance = (rootPart.Position - instance.Position).Magnitude
        local radius = instance:GetAttribute(ProximitySoundConsts.RADIUS_ATTR_NAME)

        if distance / radius <= 1 then
            if not v1 then
                if v2 then
                    v2:cancel()
                    v2 = nil
                end

                if not sound then
                    sound = Audio.ObjectLocal(instance, instance:GetAttribute(ProximitySoundConsts.ID_ATTR_NAME), {
                        Looped = true,
                        Volume = 0,
                        RollOffMaxDistance = radius + 64,
                        RollOffMinDistance = radius * 0.1
                    })
                end

                v1 = true
                v2 = Audio.promiseFadeTo(sound, 1, 1):andThen(function()
                    v2 = nil
                end)
            end
        elseif v1 then
            if v2 then
                v2:cancel()
                v2 = nil
            end

            v1 = false
            v2 = Audio.promiseFadeTo(sound, 0, 1):andThen(function()
                sound:Destroy()
                sound = nil
            end):andThen(function()
                v2 = nil
            end)
        end
    end)

    function _maid._stop()
        _maid._listenLoop = nil

        if v2 then
            v2:cancel()
            v2 = nil
        end

        if sound then
            Audio.promiseFadeTo(sound, 0, 1):andThen(function()
                sound:Destroy()
                sound = nil
            end)
        end
    end
end

function ProximitySound.Destroy(self)
    local _maid = self._maid

    self._maid = nil
    _maid:Destroy()
end

return ProximitySound
