local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local CollectionService = game:GetService("CollectionService")
local BountyConsts = require(ReplicatedStorage.Bounty.BountyConsts)
local Signal = require(ReplicatedStorage.Std.Signal)
local BountyBoardService = {}

BountyBoardService.Bounties = {}
BountyBoardService.onBountiesUpdated = Signal.new()

local BountyData = ReplicatedStorage:FindFirstChild("BountyData")

function BountyBoardService.init()
    BountyBoardService.updateBounties()
    BountyData:GetPropertyChangedSignal("Value"):Connect(BountyBoardService.updateBounties)
end

local function thumbnailBust(p1)
    return ("rbxthumb://type=AvatarHeadShot&id=%d&w=420&h=420"):format(p1)
end

local function comma(p2)
    local v1, v2, v3 = string.match(p2, "^([^%d]*%d)(%d*)(.-)$")

    return v1 .. v2:reverse():gsub("(%d%d%d)", "%1,"):reverse() .. v3
end

local function clearFrame(parent)
    for _, child in parent:GetChildren() do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end
end

function BountyBoardService.updateGui(parent, topBounties: table)
    local v4 = parent:IsDescendantOf(Players)
    local count = if v4 then 6 else 4

    clearFrame(parent)

    for i = 1, count do
        local clone = ReplicatedStorage.Bounty.Res.PlayerFrame:Clone()

        clone.Visible = true
        clone.LayoutOrder = i

        if v4 then
            clone.Size = UDim2.new(0.28, 0, 0.5, 0)
            clone.BountyText.TextScaled = true
        end

        local topBounty = topBounties[i]

        if topBounty then
            local Player = Players:GetPlayerByUserId(topBounty.UserId)

            clone.NameText.Text = Player.DisplayName

            local BountyText = clone.BountyText
            local Bounty = topBounty.Bounty
            local v5, v6, v7 = string.match(Bounty, "^([^%d]*%d)(%d*)(.-)$")

            BountyText.Text = "$" .. v5 .. v6:reverse():gsub("(%d%d%d)", "%1,"):reverse() .. v7

            local ImageLabel = clone.ImageLabel
            local UserId = topBounty.UserId

            ImageLabel.Image = ("rbxthumb://type=AvatarHeadShot&id=%d&w=420&h=420"):format(UserId)
        else
            clone:ClearAllChildren()
            clone.BackgroundTransparency = 1
        end

        clone.Parent = parent
    end
end

function BountyBoardService.getTopBounties(p3)
    local topBounties = {}

    for _, bounty in BountyBoardService.Bounties do
        if p3 <= #topBounties then
            break
        end

        table.insert(topBounties, bounty)
    end

    return topBounties
end

function BountyBoardService.updateBounties()
    local Bounties = BountyBoardService.Bounties

    table.clear(Bounties)
    BountyBoardService.Bounties = HttpService:JSONDecode(BountyData.Value)
    BountyBoardService.onBountiesUpdated:Fire(BountyBoardService.Bounties)

    for _, parent in CollectionService:GetTagged(BountyConsts.BOARD_LIST_TAG_NAME) do
        local topBounties = BountyBoardService.getTopBounties(4)

        BountyBoardService.updateGui(parent, topBounties)
    end
end

return BountyBoardService
