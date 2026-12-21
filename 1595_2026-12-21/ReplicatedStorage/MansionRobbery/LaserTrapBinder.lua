local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Audio = require(ReplicatedStorage.Std.Audio)
local BaseObject = require(ReplicatedStorage.Std.BaseObject)
local ManifestBinder = require(ReplicatedStorage.ManifestBinder)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local DoorUtils = require(ReplicatedStorage.Door2.DoorUtils)
local CharacterUtils = require(ReplicatedStorage.Std.CharacterUtils)
local LaserTrap = {}

LaserTrap.__index = LaserTrap
setmetatable(LaserTrap, BaseObject)

function LaserTrap.new(instance, p1)
    local self = BaseObject.new(instance)

    setmetatable(self, LaserTrap)
    self._flashing = false
    self.buttonsModel = nil
    self.maid:GiveTask(RxInstanceUtils.observeOneChildNamed(instance, "Buttons", function(buttonsModel, maid)
        self.buttonsModel = buttonsModel
        maid:GiveTask(RxInstanceUtils.observeChildren(buttonsModel, function(p2, maid)
            maid:GivePromise(DoorUtils.promiseInnerModel(p2):andThen(function(p3)
                return RxInstanceUtils.waitForChild(p3, "Touch")
            end):andThen(function(p4)
                local lastTime = os.clock()

                maid:GiveTask(p4.Touched:Connect(function(hit)
                    local ancestorPartHumanoid = CharacterUtils.getAncestorPartHumanoid(hit)

                    if not ancestorPartHumanoid
                        or ancestorPartHumanoid.Parent ~= Players.LocalPlayer.Character
                        or ancestorPartHumanoid:GetLimb(hit) == Enum.Limb.Unknown then
                        return
                    end

                    local now = os.clock()

                    if now - lastTime < 1 then
                        return
                    end

                    if not self._flashing then
                        lastTime = now
                        ancestorPartHumanoid:TakeDamage((assert(
                            instance:GetAttribute("LaserTrapDamage"),
                            "missing LaserTrapDamage"
                        )))
                        p1.replicateRemote:FireServer()
                        self:_flicker()
                    end
                end))
            end))
        end))
    end))
    self.maid:GiveTask(p1.replicateRemote.OnClientEvent:Connect(function()
        self:_flicker()
    end))

    return self
end

function LaserTrap._setPartsVisible(self, p6)
    for _, child in (assert(self.obj:FindFirstChild("Lasers"), "no lasersModel exists"):GetChildren()) do
        if p6 then
            child.CanTouch = true
            child.Transparency = 0.2
        else
            child.CanTouch = false
            child.Transparency = 1
        end
    end
end

function LaserTrap._setTouchPartsTriggered(self)
    local t1 = {}
    local t2 = {}

    for _, child in self.buttonsModel:GetChildren() do
        local Touch = DoorUtils.getInnerModel(child):FindFirstChild("Touch")

        t1[Touch] = Touch.Transparency
        t2[Touch] = Touch.Color
        Touch.Transparency = 0
        Touch.Color = Color3.new(0.9, 0, 0)
    end

    return function()
        for key, transparency in t1 do
            key.Transparency = transparency
        end

        for key, color in t2 do
            key.Color = color
        end
    end
end

function LaserTrap._flicker(self)
    if self._flashing then
        return
    end

    self._flashing = true
    Audio.ObjectLocal(self.obj:FindFirstChild("SoundPart"), 11793588989, {
        Volume = 1
    })

    local v1 = self:_setTouchPartsTriggered()

    for i = 0, 6 do
        local v2 = i % 2 == 0

        self:_setPartsVisible(v2)

        local startTime = os.clock()
        local v3 = 0.7777777777777778 ^ (6 - i) * 0.06666666666666667

        repeat
            RunService.Heartbeat:Wait()
        until v3 <= os.clock() - startTime
    end

    self:_setPartsVisible(true)
    task.wait(2)
    self:_setPartsVisible(false)
    v1()
    self._flashing = false
end

return ManifestBinder.new("LaserTrap", {
    replicateRemote = "ReplicateRemote"
}, LaserTrap)
