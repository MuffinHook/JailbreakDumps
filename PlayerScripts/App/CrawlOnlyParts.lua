local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CharacterUtil = require(ReplicatedStorage.Game.CharacterUtil)

local function Added(crawlPassOnly)
    if crawlPassOnly:IsA("BasePart") then
        crawlPassOnly.CanCollide = not CharacterUtil.IsCrawling
    end
end

CollectionService:GetInstanceAddedSignal("CrawlPassOnly"):Connect(Added)

for _, crawlPassOnly in CollectionService:GetTagged("CrawlPassOnly") do
    if crawlPassOnly:IsA("BasePart") then
        crawlPassOnly.CanCollide = not CharacterUtil.IsCrawling
    end
end

CharacterUtil.IsCrawlingChanged:Connect(function()
    for _, crawlPassOnly in CollectionService:GetTagged("CrawlPassOnly") do
        if crawlPassOnly:IsA("BasePart") then
            crawlPassOnly.CanCollide = not CharacterUtil.IsCrawling
        end
    end
end)
