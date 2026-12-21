local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Binder = require(ReplicatedStorage.Std.Binder)
local BaseObject = require(ReplicatedStorage.Std.BaseObject)
require(ReplicatedStorage.Std.TableUtils)
local BountyConsts = require(ReplicatedStorage.Bounty.BountyConsts)
local BountyBoardService = require(ReplicatedStorage.Bounty.BountyBoardService)
local BountyBoardBinder = {}

BountyBoardBinder.__index = BountyBoardBinder
setmetatable(BountyBoardBinder, BaseObject)

function BountyBoardBinder.new(instance)
    local self = BaseObject.new(instance)

    setmetatable(self, BountyBoardBinder)

    local Board = instance:WaitForChild("Board")
    local clone = ReplicatedStorage.Bounty.Res.MostWanted:Clone()

    self.maid:GiveTask(clone)
    clone.Parent = Board
    clone.Board:AddTag(BountyConsts.BOARD_LIST_TAG_NAME)

    local topBounties = BountyBoardService.getTopBounties(4)

    BountyBoardService.updateGui(clone.Board, topBounties)

    return self
end

return Binder.new(BountyConsts.BOARD_TAG_NAME, BountyBoardBinder)
