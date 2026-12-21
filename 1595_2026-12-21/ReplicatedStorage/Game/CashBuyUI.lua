local CollectionService = game:GetService("CollectionService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SubscriptionConsts = require(ReplicatedStorage.Gamepass.SubscriptionConsts)
local Format = require(ReplicatedStorage.Module.Format)
local Maid = require(ReplicatedStorage.Std.Maid)
local UI = require(ReplicatedStorage.Module.UI)
local Settings = require(ReplicatedStorage.Resource.Settings)
local Localization = require(ReplicatedStorage.Module.Localization)
local GamepassUtils = require(ReplicatedStorage.Gamepass.GamepassUtils)
local GamepassData = require(ReplicatedStorage.Gamepass.GamepassData)
local GamepassSystem = require(ReplicatedStorage.Gamepass.GamepassSystem)
local PolicyService = require(ReplicatedStorage.Policy.PolicyService)
local Audio = require(ReplicatedStorage.Std.Audio)
local Signal = require(ReplicatedStorage.Std.Signal)
local Event, em
local color = Color3.fromRGB(87, 87, 87)
local color2 = Color3.fromRGB(138, 138, 138)

local function PlayButtonClick()
    task.spawn(Audio.ObjectLocal, LocalPlayer.PlayerGui, 6105461542, {
        Volume = 0.15
    })
end

local CashBuyUI = {}

CashBuyUI.IsOpen = nil
CashBuyUI.Loaded = false
CashBuyUI.OnLoaded = Signal.new()
CashBuyUI.OnOpenStateChanged = Signal.new()

local v1

function CashBuyUI.Init(p1)
    local Event2 = p1.Event
    local em2 = p1.em

    Event = Event2
    em = em2

    local CashGui = ReplicatedStorage.StarterGui:FindFirstChild("CashGui")

    CashGui.Parent = LocalPlayer.PlayerGui
    CashBuyUI.Gui = CashGui
    CashBuyUI.IsOpen = CashGui.Enabled
    CashGui.Container.Content.ContainerCash.ContainerDonate.Drop.TextLabel.Text = Localization:FormatByKey("Cash.DropCash")
    CashBuyUI.Maid = Maid.new()
    Settings.OnProductsFetched:Connect(function()
        CashBuyUI.UpdatePrices()
        CashBuyUI.Loaded = true
        CashBuyUI.OnLoaded:Fire()
    end)
    CashGui.Container.Close.MouseButton1Down:Connect(CashBuyUI.Close)
    CashGui.Container.Content.ContainerTop.ContainerLeft.Cash.MouseButton1Down:Connect(CashBuyUI.OpenTabCash)
    CashGui.Container.Content.ContainerTop.ContainerLeft.Passes.MouseButton1Down:Connect(CashBuyUI.OpenTabPasses)
    CashGui.Container.Content.ContainerTop.ContainerLeft.GiftPasses.MouseButton1Down:Connect(function()
        if Settings.FetchedMarketplace and not CashGui.Container.Content.ContainerGiftPasses.Visible then
            CashBuyUI.OpenTabGiftPasses()
        end
    end)
    CashBuyUI.SetupCashDrop()
    task.spawn(function()
        local ok, result = pcall(function()
            return MarketplaceService:GetSubscriptionProductInfoAsync(SubscriptionConsts.VIP.SUBSCRIPTION_ID)
        end)

        if ok and result then
            v1 = result.PriceInRobux or 100
        end
    end)
    PolicyService.promiseCachedPlayerPolicyInfo(LocalPlayer):andThen(function(p2)
        if p2.ArePaidRandomItemsRestricted == true then
            CashGui.Container.Content.ContainerCash.EarnedCashText.Visible = true
        end
    end)
end

function CashBuyUI.OpenTabCash()
    local Gui = CashBuyUI.Gui

    Gui.Container.Content.ContainerCash.Visible = true
    Gui.Container.Content.ContainerPasses.Visible = false
    Gui.Container.Content.ContainerTop.ContainerRight.ContainerCash.Visible = true
    Gui.Container.Content.ContainerTop.ContainerLeft.Cash.BackgroundColor3 = color2
    Gui.Container.Content.ContainerTop.ContainerLeft.Passes.BackgroundColor3 = color
    CashBuyUI.Maid.Gifting = nil
    task.spawn(Audio.ObjectLocal, LocalPlayer.PlayerGui, 6105461542, {
        Volume = 0.15
    })
end

function CashBuyUI.OpenTabPasses()
    local Gui = CashBuyUI.Gui

    Gui.Container.Content.ContainerCash.Visible = false
    Gui.Container.Content.ContainerPasses.Visible = true
    Gui.Container.Content.ContainerTop.ContainerRight.ContainerCash.Visible = false
    Gui.Container.Content.ContainerTop.ContainerLeft.Cash.BackgroundColor3 = color
    Gui.Container.Content.ContainerTop.ContainerLeft.Passes.BackgroundColor3 = color2
    CashBuyUI.Maid.Gifting = nil
    task.spawn(Audio.ObjectLocal, LocalPlayer.PlayerGui, 6105461542, {
        Volume = 0.15
    })
end

function CashBuyUI.OpenTabGiftPasses()
    local Gui = CashBuyUI.Gui

    Gui.Container.Content.ContainerCash.Visible = false
    Gui.Container.Content.ContainerPasses.Visible = false
    Gui.Container.Content.ContainerTop.ContainerLeft.Cash.BackgroundColor3 = color
    Gui.Container.Content.ContainerTop.ContainerLeft.Passes.BackgroundColor3 = color
    task.spawn(Audio.ObjectLocal, LocalPlayer.PlayerGui, 6105461542, {
        Volume = 0.15
    })
    CashBuyUI.SetupGiftingUI()
end

function CashBuyUI.SetCash(cash)
    CashBuyUI.Gui.Container.Content.ContainerTop.ContainerRight.ContainerCash.TextLabel.Text = Format.Currency(cash)
end

function CashBuyUI.SetupCashDrop()
    local Gui = CashBuyUI.Gui

    function em.spybkkdm(p3)
        local text = if p3.NotEnoughMoney then "You don't have that much money."
            elseif p3.InvalidWorld then "Cannot drop cash in current world."
            elseif p3.TooLittleQuantity then ("Drop more than %s."):format(Format.Currency(p3.TooLittleQuantity))
            elseif p3.TooMuchQuantity then ("Drop less than %s."):format(Format.Currency(p3.TooMuchQuantity))
            elseif p3.Debounce then ("Wait %d seconds."):format(p3.Debounce)
            elseif p3.Daily then ("Can only donate %s per day."):format(Format.Currency(p3.Quantity))
            elseif p3.SmallVIP then "Donations disabled in small private servers."
            else nil

        if text then
            em.jfndopff({
                Title = "Donation",
                Text = text
            })
        end
    end

    local ContainerDonate = Gui.Container.Content.ContainerCash.ContainerDonate
    local Amount = ContainerDonate.ContainerAmount.Amount

    Amount:GetPropertyChangedSignal("Text"):Connect(function()
        Amount.Text = Amount.Text:gsub("[^%d]+", "")
    end)
    ContainerDonate.Drop.MouseButton1Down:connect(function()
        task.spawn(Audio.ObjectLocal, LocalPlayer.PlayerGui, 6105461542, {
            Volume = 0.15
        })

        local Text = Amount.Text
        local num = tonumber(Text)

        if not num then
            return
        end

        -- decoded: "j9pt26dm"
        Event:FireServer(
            "j" .. ("yp9rp"):sub(2, 3):reverse() .. "" .. "" .. ("ct5td62ts1"):sub(5, 8):reverse():reverse():reverse() .. "" .. "m",
            num
        )
    end)

    local CircleAction = UI.CircleAction

    local function Action(p4, p5)
        local PartParent = p4.Part.Parent

        if p5 then
            -- decoded: "j5g8jsmd"
            Event:FireServer(
                "j" .. ("ft0s5v1"):sub(5, 5):reverse() .. "" .. "" .. ("glgs"):sub(3, 3):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("ioj8oi"):sub(3, 4):reverse() .. "" .. "smd",
                PartParent
            )

            return true
        end
    end

    local function AddedFun(validRoot)
        local Amount = validRoot:WaitForChild("Amount", 2)
        local PlayerName = validRoot:WaitForChild("PlayerName", 2)
        local t1 = {
            Timed = true,
            Duration = 1,
            Dist = 10,
            Part = validRoot.PrimaryPart,
            ValidRoot = validRoot,
            Name = ("Collect %s from %s"):format(Format.Currency(Amount.Value), PlayerName.Value),
            Callback = Action
        }

        CircleAction.Add(t1, validRoot)
    end

    local function RemovedFun(cashDrop)
        CircleAction.Remove(cashDrop)
    end

    for _, cashDrop in ipairs(CollectionService:GetTagged("CashDrop")) do
        AddedFun(cashDrop)
    end

    CollectionService:GetInstanceAddedSignal("CashDrop"):Connect(AddedFun)
    CollectionService:GetInstanceRemovedSignal("CashDrop"):Connect(RemovedFun)
end

local function TransformPassIntoOwned(p6)
    p6.Product.ContainerCost.Amount.Text = "OWNED"
    p6.Product.ContainerImage.Thumbnail.ImageTransparency = 0.75
end

local function ClickVIPSubscription()
    CashBuyUI.Maid.Subscription = nil

    local maid = Maid.new()

    CashBuyUI.Maid.Subscription = maid

    local Gui = CashBuyUI.Gui
    local VIPSubscription = Gui.VIPSubscription
    local Container = Gui.Container

    Container.Visible = false
    VIPSubscription.Visible = true
    maid:GiveTask(function()
        VIPSubscription.Visible = false
        Container.Visible = true
    end)

    local VIP = GamepassUtils.EnumGamepass.VIP
    local Gamepass = GamepassUtils.GetGamepassFromEnum(VIP)
    local lifetime = false
    local subscription = false

    maid:GiveTask(VIPSubscription.Close.MouseButton1Down:Connect(function()
        task.spawn(Audio.ObjectLocal, LocalPlayer.PlayerGui, 6105461542, {
            Volume = 0.15
        })
        maid:DoCleaning()
    end))
    maid:GiveTask(VIPSubscription.Container.Gamepass.MouseButton1Down:Connect(function()
        if lifetime then
            return
        end

        task.spawn(Audio.ObjectLocal, LocalPlayer.PlayerGui, 6105461542, {
            Volume = 0.15
        })
        GamepassUtils.PromptGamepass(VIP)
    end))
    maid:GiveTask(VIPSubscription.Container.Subscription.MouseButton1Down:Connect(function()
        if lifetime or subscription then
            return
        end

        task.spawn(Audio.ObjectLocal, LocalPlayer.PlayerGui, 6105461542, {
            Volume = 0.15
        })
        MarketplaceService:PromptSubscriptionPurchase(LocalPlayer, SubscriptionConsts.VIP.SUBSCRIPTION_ID)
    end))

    local function updateOwned()
        lifetime = LocalPlayer:GetAttribute(SubscriptionConsts.VIP.LIFETIME_ATTR_NAME)
        subscription = LocalPlayer:GetAttribute(SubscriptionConsts.VIP.SUBSCRIPTION_ATTR_NAME)

        local v2 = utf8.char(57346) .. (if v1 then Format.Comma(v1) else "N/A")
        local text = utf8.char(57346) .. Format.Comma(Gamepass.PriceInRobux)

        if lifetime then
            VIPSubscription.Container.Gamepass.Text = "OWNED"
            VIPSubscription.Container.Gamepass.AutoButtonColor = false
            VIPSubscription.Container.Subscription.Text = "N/A"
            VIPSubscription.Container.Subscription.AutoButtonColor = false
        elseif subscription then
            VIPSubscription.Container.Gamepass.Text = text
            VIPSubscription.Container.Gamepass.AutoButtonColor = true
            VIPSubscription.Container.Subscription.Text = "ACTIVE"
            VIPSubscription.Container.Subscription.AutoButtonColor = false
        else
            VIPSubscription.Container.Gamepass.Text = text
            VIPSubscription.Container.Gamepass.AutoButtonColor = true
            VIPSubscription.Container.Subscription.Text = v2
            VIPSubscription.Container.Subscription.AutoButtonColor = true
        end
    end

    updateOwned()
    maid:GiveTask(LocalPlayer:GetAttributeChangedSignal(SubscriptionConsts.VIP.SUBSCRIPTION_ATTR_NAME):Connect(updateOwned))
    maid:GiveTask(LocalPlayer:GetAttributeChangedSignal(SubscriptionConsts.VIP.LIFETIME_ATTR_NAME):Connect(updateOwned))
end

function CashBuyUI.UpdatePrices()
    local Gui = CashBuyUI.Gui
    local t2 = {}

    for _, value in ipairs(Settings.DevProduct) do
        if value.Type == "Cash" then
            t2[value.Index] = value
        end
    end

    for i = 1, 5 do
        if t2[i] == nil then
            error(("Missing product frame: %d"):format(i))
        end
    end

    local ContainerProducts = Gui.Container.Content.ContainerCash.ContainerProducts

    for i = 1, 5 do
        local name = ("ContainerProduct%d"):format(i)
        local child = ContainerProducts:FindFirstChild(name)
        local v3 = t2[i]

        child.Product.ContainerAmount.Amount.Text = Format.Currency(v3.Cash)
        child.Product.ContainerCost.Amount.Text = utf8.char(57346) .. Format.Comma(v3.Robux)

        if v3.ImageId then
            child.Product.ContainerCash.Cash.Image = ("rbxassetid://%d"):format(v3.ImageId)
        end

        CashBuyUI.Maid[name] = child.Product.MouseButton1Down:Connect(function()
            task.spawn(Audio.ObjectLocal, LocalPlayer.PlayerGui, 6105461542, {
                Volume = 0.15
            })
            MarketplaceService:PromptProductPurchase(LocalPlayer, v3.Id)
        end)
    end

    local ContainerProducts2 = Gui.Container.Content.ContainerPasses.ContainerProducts

    for _, child in ipairs(ContainerProducts2:GetChildren()) do
        if child:IsA("Frame") and child.Name ~= "ContainerPreset" then
            child:Destroy()
        end
    end

    local ContainerPreset = ContainerProducts2.ContainerPreset
    local n1 = 0

    for i, value in ipairs(GamepassData) do
        if value.PriceInRobux and not value.HideFromUI then
            local isVIP = value.Title == "VIP"
            local name = ("ContainerProduct%d_%s"):format(i, value.Title)
            local clone = ContainerPreset:Clone()

            clone.LayoutOrder = if isVIP then -1 else i
            clone.Name = name
            clone.Product.ContainerTitle.Title.Text = value.DisplayName or value.Title
            GamepassSystem.promiseImageId(value.PassId):andThen(function(assetId)
                clone.Product.ContainerImage.Thumbnail.Image = ("rbxassetid://%d"):format(assetId)
            end)
            clone.Product.ContainerCost.Amount.Text = if isVIP then "VIEW" else utf8.char(57346) .. Format.Comma(value.PriceInRobux)

            if isVIP then
                local UIScale = Instance.new("UIScale")

                UIScale.Scale = 1.1
                UIScale.Parent = clone
                clone.Product.ContainerImage.ImageTransparency = 1
                clone.Product.ContainerCost.ImageColor3 = Color3.fromRGB(255, 255, 255)

                local ImageLabel = Instance.new("ImageLabel")

                ImageLabel.BackgroundTransparency = 1
                ImageLabel.Image = "rbxassetid://10046133665"
                ImageLabel.ImageColor3 = Color3.fromRGB(255, 206, 29)
                ImageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
                ImageLabel.Size = UDim2.fromScale(1.3, 1.3)
                ImageLabel.Position = UDim2.fromScale(0.5, 0.5)
                ImageLabel.ZIndex = 0
                Instance.new("UIAspectRatioConstraint").Parent = ImageLabel
                ImageLabel.Parent = clone
            end

            clone.Visible = true
            clone.Parent = ContainerPreset.Parent
            n1 += 1

            local v4 = GamepassUtils.EnumGamepass[value.Title]

            CashBuyUI.Maid[name] = clone.Product.MouseButton1Down:Connect(function()
                if clone.Product.ContainerCost.Amount.Text == "OWNED" then
                    return
                end

                task.spawn(Audio.ObjectLocal, LocalPlayer.PlayerGui, 6105461542, {
                    Volume = 0.15
                })

                if isVIP then
                    ClickVIPSubscription()
                else
                    GamepassUtils.PromptPurchase(value)
                end
            end)

            if not isVIP and GamepassSystem.DoesPlayerOwn(v4) then
                clone.Product.ContainerCost.Amount.Text = "OWNED"
                clone.Product.ContainerImage.Thumbnail.ImageTransparency = 0.75
            end

            if not isVIP then
                CashBuyUI.Maid[name .. "Owned"] = GamepassSystem.GetGamepassOwnedSignal(v4):Connect(function()
                    clone.Product.ContainerCost.Amount.Text = "OWNED"
                    clone.Product.ContainerImage.Thumbnail.ImageTransparency = 0.75
                end)
            end

            if value.Title == "DuffelBag" then
                if LocalPlayer:GetAttribute("EffectivelyDuffelBag") then
                    clone.Product.ContainerCost.Amount.Text = "OWNED"
                    clone.Product.ContainerImage.Thumbnail.ImageTransparency = 0.75
                else
                    LocalPlayer:GetAttributeChangedSignal("EffectivelyDuffelBag"):Connect(function(...)
                        if LocalPlayer:GetAttribute("EffectivelyDuffelBag") then
                            clone.Product.ContainerCost.Amount.Text = "OWNED"
                            clone.Product.ContainerImage.Thumbnail.ImageTransparency = 0.75
                        end
                    end)
                end
            end
        end
    end

    ContainerProducts2.UIGridLayout.CellSize = UDim2.new(1 / n1 - 0.0001, 0, 1, 0)
end

local GetGiftProductInfoFromGamepass = GamepassUtils.GetGiftProductInfoFromGamepass

function CashBuyUI.SetupGiftingUI()
    CashBuyUI.Maid.Gifting = nil
    CashBuyUI.Maid.Gifting = Maid.new()

    local Gui = CashBuyUI.Gui
    local ContainerGiftPasses = Gui.Container.Content.ContainerGiftPasses
    local ContainerProducts = ContainerGiftPasses.ContainerProducts
    local GiftContainer = ContainerGiftPasses.GiftContainer

    ContainerGiftPasses.Visible = true

    local function clearInputs()
        GiftContainer.ContainerIcon.Icon.Image = ""
        GiftContainer.ContainerPlayerName.Text = ""
    end

    Gui.Container.Content.ContainerTop.ContainerLeft.GiftPasses.BackgroundColor3 = Color3.fromRGB(242, 187, 56)
    CashBuyUI.Maid.Gifting:GiveTask(function()
        ContainerGiftPasses.Visible = false
        GiftContainer.Visible = false
        Gui.Container.Content.ContainerTop.ContainerLeft.GiftPasses.BackgroundColor3 = Color3.fromRGB(179, 138, 41)
        GiftContainer.ContainerIcon.Icon.Image = ""
        GiftContainer.ContainerPlayerName.Text = ""
    end)

    local Title
    local ContainerPreset = ContainerProducts.ContainerPreset
    local n2 = 0

    for layoutOrder, value in ipairs(GamepassData) do
        local GiftProductInfo = GetGiftProductInfoFromGamepass(value.Title)

        if value.PriceInRobux and not value.HideFromUI and GiftProductInfo and GiftProductInfo.Robux then
            local name = ("ContainerProduct%d_%s"):format(layoutOrder, value.Title)
            local clone = ContainerPreset:Clone()

            clone.LayoutOrder = layoutOrder
            clone.Name = name
            clone.Product.ContainerTitle.Title.Text = value.DisplayName or value.Title
            clone.Product.ContainerImage.Thumbnail.Image = ("rbxassetid://%d"):format(GiftProductInfo.ImageId or 0)
            clone.Product.ContainerCost.Amount.Text = utf8.char(57346) .. Format.Comma(GiftProductInfo.Robux)
            clone.Visible = true
            clone.Parent = ContainerPreset.Parent
            n2 += 1
            CashBuyUI.Maid.Gifting[name] = clone
            CashBuyUI.Maid.Gifting[name .. "Button"] = clone.Product.MouseButton1Down:Connect(function()
                local playerAllowedToAttemptGamePassGift = LocalPlayer:GetAttribute(GamepassUtils.PLAYER_ALLOWED_TO_ATTEMPT_GAME_PASS_GIFT_ATTR_NAME)

                task.spawn(Audio.ObjectLocal, LocalPlayer.PlayerGui, 6105461542, {
                    Volume = 0.15
                })
                CashBuyUI.Maid.Gifting.Unselect = nil

                if Title == value.Title then
                    Title = nil
                    GiftContainer.Visible = false

                    return
                end

                Title = value.Title
                clone.Product.ContainerImage.SelectedFrame.Visible = true
                CashBuyUI.Maid.Gifting.Unselect = function()
                    if clone.Parent then
                        clone.Product.ContainerImage.SelectedFrame.Visible = false
                    end
                end
                GiftContainer.ContainerIcon.Icon.Image = ""
                GiftContainer.ContainerPlayerName.Text = ""
                GiftContainer.Visible = playerAllowedToAttemptGamePassGift
            end)
        end
    end

    GiftContainer.ContainerIcon.Icon.Image = ""
    GiftContainer.ContainerPlayerName.Text = ""
    CashBuyUI.Maid.Gifting:GiveTask(LocalPlayer:GetAttributeChangedSignal(GamepassUtils.PLAYER_ALLOWED_TO_ATTEMPT_GAME_PASS_GIFT_ATTR_NAME):Connect(function()
        GiftContainer.Visible = LocalPlayer:GetAttribute(GamepassUtils.PLAYER_ALLOWED_TO_ATTEMPT_GAME_PASS_GIFT_ATTR_NAME)
            and Title ~= nil

        return true
    end))
    CashBuyUI.Maid.Gifting:GiveTask(GiftContainer.PurchaseButton.MouseButton1Down:Connect(function()
        task.spawn(Audio.ObjectLocal, LocalPlayer.PlayerGui, 6105461542, {
            Volume = 0.15
        })
        assert(Title ~= nil)
        assert(GetGiftProductInfoFromGamepass(Title) ~= nil)

        local giftRemote = ReplicatedStorage:FindFirstChild(GamepassUtils.GIFT_REMOTE_NAME)
        local Text = GiftContainer.ContainerPlayerName.Text

        if #Text == 0 then
            return
        end

        giftRemote:FireServer(Players:GetUserIdFromNameAsync(Text), GamepassUtils.EnumGamepass[Title])
        GiftContainer.ContainerIcon.Icon.Image = ""
        GiftContainer.ContainerPlayerName.Text = ""
    end))

    local n3 = 0

    CashBuyUI.Maid.Gifting:GiveTask(GiftContainer.ContainerPlayerName:GetPropertyChangedSignal("Text"):Connect(function()
        n3 += 1

        local v5 = n3
        local Text = GiftContainer.ContainerPlayerName.Text
        local v6
        local success = pcall(function()
            v6 = Players:GetUserIdFromNameAsync(Text)
        end)
        local UserThumbnail

        if success then
            UserThumbnail, success = Players:GetUserThumbnailAsync(
                v6,
                Enum.ThumbnailType.AvatarBust,
                Enum.ThumbnailSize.Size180x180
            )
        end

        if v5 ~= n3 then
            return false
        end

        GiftContainer.ContainerIcon.Icon.Image = success and UserThumbnail or ""
    end))
end

function CashBuyUI.Open()
    assert(CashBuyUI.IsOpen == false)
    CashBuyUI.Gui.Enabled = true
    CashBuyUI.IsOpen = true
    CashBuyUI.OnOpenStateChanged:Fire(true)
    CashBuyUI.OpenTabCash()
end

function CashBuyUI.Close()
    assert(CashBuyUI.IsOpen == true)
    CashBuyUI.Gui.Enabled = false
    CashBuyUI.IsOpen = false
    CashBuyUI.OnOpenStateChanged:Fire(false)
    CashBuyUI.Maid.Gifting = nil
    CashBuyUI.Maid.Subscription = nil
    task.spawn(Audio.ObjectLocal, LocalPlayer.PlayerGui, 6105461542, {
        Volume = 0.15
    })
end

return CashBuyUI
