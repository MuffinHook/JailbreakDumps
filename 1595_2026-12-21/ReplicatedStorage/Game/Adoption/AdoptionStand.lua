local LocalPlayer = game:GetService("Players").LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local Interval = require(ReplicatedStorage.Std.Interval)
local PlayerUtils = require(ReplicatedStorage.Game.PlayerUtils)
local DogConsts = require(ReplicatedStorage.Game.Dog.DogConsts)
local CircleAction = require(ReplicatedStorage.Module.UI).CircleAction
local AdoptionStandUI = require(script.Parent.AdoptionStandUI)
local AdoptionSystem = require(script.Parent.AdoptionSystem)
local AdoptionStandConsts = require(script.Parent.AdoptionStandConsts)
local AdoptionStand = {}

AdoptionStand.__index = AdoptionStand
AdoptionStand.__ClassName = "AdoptionStand"

function AdoptionStand.new(part)
    local self = {}

    setmetatable(self, AdoptionStand)
    self._maid = Maid.new()
    self._breedIdValue = part:WaitForChild(AdoptionStandConsts.BREED_ID_VALUE_NAME)
    self._adoptRemote = part:WaitForChild(AdoptionStandConsts.ADOPT_REMOTE_NAME)

    local t1 = {
        Timed = false,
        Dist = 8,
        PreUpdatePeriod = 0.5,
        Part = part,
        Callback = function(_, p2)
            if p2 then
                local BreedId = self:GetBreedId()

                self._maid.walkAwayLoop = Interval.every(1):Connect(function()
                    local rootPart = PlayerUtils.getRootPart(LocalPlayer)

                    if rootPart and (rootPart.Position - part.Position).Magnitude > 16 and AdoptionStandUI.isOpen() then
                        AdoptionStandUI.close()
                    end
                end)
                self._maid.onClickAdopt = AdoptionStandUI.getOnClickAdoptSignal():Connect(function()
                    local name = AdoptionStandUI.getName()

                    self._adoptRemote:FireServer(name)
                    AdoptionStandUI.close()
                end)
                self._maid.onClosed = AdoptionStandUI.getOnClosedSignal():Connect(function()
                    self._maid.walkAwayLoop = nil
                    self._maid.onClosed = nil
                    self._maid.onClickAdopt = nil
                end)

                local doesOwn = AdoptionSystem.doesOwn(BreedId)
                local v1 = if not doesOwn then DogConsts.PRICE[BreedId] else nil

                AdoptionStandUI.setName(AdoptionSystem.getDogName(BreedId) or "")
                AdoptionStandUI.setTitle(DogConsts.TITLE[BreedId]:upper())
                AdoptionStandUI.setImageId(DogConsts.IMAGE_ID[BreedId])
                AdoptionStandUI.setDescriptionTeam(DogConsts.OPT_TEAM[BreedId])
                AdoptionStandUI.setPrice(v1)
                AdoptionStandUI.setFirstAdopt(not doesOwn)
                AdoptionStandUI.open()

                return true
            end
        end,
        PreUpdateFun = function(p3)
            p3.Enabled = not AdoptionStandUI.isOpen()
        end
    }

    CircleAction.Add(t1, part)
    self._maid:GiveTask(function()
        CircleAction.Remove(part)
    end)

    local function updateSpec()
        local BreedId = self:GetBreedId()

        t1.Name = ("Adopt %s"):format(DogConsts.TITLE[BreedId])
    end

    self._maid:GiveTask(self._breedIdValue.Changed:Connect(updateSpec))

    local BreedId = self:GetBreedId()

    t1.Name = ("Adopt %s"):format(DogConsts.TITLE[BreedId])

    return self
end

function AdoptionStand.GetBreedId(self)
    return self._breedIdValue.Value
end

function AdoptionStand.Destroy(self)
    local _maid = self._maid

    assert(_maid ~= nil)
    self._maid = nil
    _maid:Destroy()
end

return AdoptionStand
