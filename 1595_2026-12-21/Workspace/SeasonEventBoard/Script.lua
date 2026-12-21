local Players = game:GetService("Players")
local SocialService = game:GetService("SocialService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local color = Color3.fromRGB(159, 161, 172)
local start = Color3.fromRGB(38, 39, 44)
local Parent = script.Parent
local LocalPlayer = Players.LocalPlayer
local Button = Parent:FindFirstChild("Button", true)

if Button and Button:IsA("BasePart") then
    local descendants = {}

    for _, descendant in ipairs(Parent:GetDescendants()) do
        if descendant:IsA("BasePart") and descendant.Name == "Neon" then
            table.insert(descendants, descendant)
        end
    end

    local v1 = Button:FindFirstChildWhichIsA("BillboardGui", true)
    local v2 = v1 and v1:FindFirstChildWhichIsA("TextLabel", true)
    local Sound = Instance.new("Sound")

    Sound.SoundId = "rbxassetid://83915832014337"
    Sound.Parent = Button

    local function showLit()
        for _, descendant in ipairs(descendants) do
            descendant.Material = Enum.Material.Neon
            descendant.Color = color
        end

        if v2 then
            v2.Text = "Success! Tell a friend!"
        end
    end

    local function runSuccess()
        Sound:Play()

        if v2 then
            v2.Text = "Success! Tell a friend!"
        end

        for _, descendant in ipairs(descendants) do
            descendant.Material = Enum.Material.Neon
            descendant.Color = start
        end

        local t1 = {
            { 0, 0.25 },
            { 0.55, 0.05 },
            { 0.05, 0.2 },
            { 0.7, 0.06 },
            { 0.1, 0.28 },
            { 0.5, 0.05 },
            { 0.2, 0.15 },
            { 0.85, 0.08 },
            { 0.25, 0.12 },
            { 0.9, 0.1 },
            { 0.4, 0.1 }
        }

        for _, value in ipairs(t1) do
            local color2 = start:Lerp(color, value[1])

            for _, value in ipairs(descendants) do
                value.Color = color2
            end

            task.wait(value[2])
        end

        local tweenInfo = TweenInfo.new(2.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

        for _, value in ipairs(descendants) do
            TweenService:Create(value, tweenInfo, {
                Color = color
            }):Play()
        end
    end

    local function alreadyGoing()
        if RunService:IsStudio() then
            return true
        end

        local ok, result = pcall(function()
            return SocialService:GetEventRsvpStatusAsync("3531800201534767727")
        end)

        return ok and result == Enum.RsvpStatus.Going
    end

    local function signUp()
        if RunService:IsStudio() then
            return true
        end

        local v7 = RunService:IsStudio()
        local v8

        if v7 then
            v8 = true
        else
            local ok, result = pcall(function()
                return SocialService:GetEventRsvpStatusAsync("3531800201534767727")
            end)

            v8 = ok and result == Enum.RsvpStatus.Going
        end

        if v8 then
            return true
        end

        local ok, result = pcall(function()
            return SocialService:PromptRsvpToEventAsync("3531800201534767727")
        end)

        return ok and result == Enum.RsvpStatus.Going
    end

    local v3 = false
    local v4 = false
    local n1 = 0

    Button.Touched:Connect(function(hit)
        if v4 or v3 then
            return
        end

        local Character = LocalPlayer.Character

        if not Character or not hit:IsDescendantOf(Character) then
            return
        end

        local now = os.clock()

        if now < n1 then
            n1 = now + 3
        else
            v3 = true

            if signUp() then
                v4 = true
                runSuccess()
            else
                n1 = os.clock() + 3
            end

            v3 = false
        end
    end)

    local v5 = RunService:IsStudio()
    local v6

    if v5 then
        v6 = true
    else
        local ok, result = pcall(function()
            return SocialService:GetEventRsvpStatusAsync("3531800201534767727")
        end)

        v6 = ok and result == Enum.RsvpStatus.Going
    end

    if v6 then
        v4 = true

        for _, descendant2 in ipairs(descendants) do
            descendant2.Material = Enum.Material.Neon
            descendant2.Color = color
        end

        if v2 then
            v2.Text = "Success! Tell a friend!"
        end
    end
else
    warn("[EventSignup] No part named 'Button' found in", Parent:GetFullName())
end
