local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local HyperChromeUtils = require(ReplicatedStorage.HyperChrome.HyperChromeUtils)
local HyperChromeConsts = require(ReplicatedStorage.HyperChrome.HyperChromeConsts)
local t1 = {}

t1.Chrome = {
    Reflectance = 1,
    Color = Color3.fromRGB(248, 248, 248),
    Material = Enum.Material.SmoothPlastic
}
t1.FallChrome = {
    Reflectance = 0.4,
    Color = Color3.fromRGB(207, 96, 36),
    Material = Enum.Material.SmoothPlastic
}
t1.Gold = {
    Reflectance = 0.3,
    Color = Color3.fromRGB(188, 155, 93)
}
t1.RadiantYellow = {
    Color = Color3.fromRGB(112, 168, 38),
    Material = Enum.Material.Neon
}
t1.RadiantOrange = {
    Color = Color3.fromRGB(174, 108, 34),
    Material = Enum.Material.Neon
}
t1.RadiantIce = {
    Color = Color3.fromRGB(20, 104, 175),
    Material = Enum.Material.Neon
}
t1.Vantablack = {
    Color = Color3.fromRGB(0, 0, 0),
    Material = Enum.Material.Neon
}
t1.RadiantGreen = {
    Color = Color3.fromRGB(51, 171, 78),
    Material = Enum.Material.Neon
}
t1.MilitaryGreen = {
    Color = Color3.fromRGB(74, 83, 60)
}
t1.Black = {
    Reflectance = 0.02,
    Color = Color3.fromRGB(0, 0, 0)
}
t1.NavyBlue = {
    Color = Color3.fromRGB(0, 42, 75)
}
t1.HottestPink = {
    Color = Color3.fromRGB(255, 91, 236)
}
t1.Maroon = {
    Color = Color3.fromRGB(92, 0, 23)
}
t1.RealGreen = {
    Color = Color3.fromRGB(26, 124, 0)
}
t1.DarkestPurple = {
    Reflectance = 0.02,
    Color = Color3.fromRGB(30, 4, 41)
}
t1.DarkestBlue = {
    Reflectance = 0.02,
    Color = Color3.fromRGB(1, 12, 46)
}
t1.DarkestGreen = {
    Reflectance = 0.02,
    Color = Color3.fromRGB(0, 40, 14)
}
t1.DarkestMarine = {
    Reflectance = 0.02,
    Color = Color3.fromRGB(0, 45, 44)
}
t1.DarkestRed = {
    Reflectance = 0.02,
    Color = Color3.fromRGB(41, 0, 2)
}
t1.DarkestBrown = {
    Reflectance = 0.02,
    Color = Color3.fromRGB(46, 22, 0)
}
t1.RadiantPurple = {
    Color = Color3.fromRGB(74, 58, 171),
    Material = Enum.Material.Neon
}
t1.SakuraPink = {
    Color = Color3.fromRGB(255, 118, 125)
}
t1.RadiantRed = {
    Color = Color3.fromRGB(163, 23, 2),
    Material = Enum.Material.Neon
}
t1.RadiantPink = {
    Color = Color3.fromRGB(181, 86, 158),
    Material = Enum.Material.Neon
}
t1.RadiantSun = {
    Color = Color3.fromRGB(182, 129, 99),
    Material = Enum.Material.Neon
}
t1.RadiantPolarBlue = {
    Color = Color3.fromRGB(0, 0, 165),
    Material = Enum.Material.Neon
}
t1.Mud = {
    Color = Color3.fromRGB(102, 86, 68)
}
t1.NewMoney = {
    Color = Color3.fromRGB(112, 123, 109)
}
t1.Pinstripe = {
    Color = Color3.fromRGB(141, 118, 107)
}
t1.Lux = {
    Color = Color3.fromRGB(131, 131, 159)
}
t1.RadiantWhite = {
    Color = Color3.fromRGB(160, 160, 165),
    Material = Enum.Material.Neon
}
t1.SnowWhite = {
    Color = Color3.fromRGB(255, 255, 255)
}

for _, hyperChromeName in (HyperChromeUtils.getListOfHyperChromeNames()) do
    local color = HyperChromeUtils.getColorFromName(hyperChromeName)
    local color2 = HyperChromeConsts.COLOR_TO_INFO_MAP[color].LevelToColor[HyperChromeUtils.getLevelFromName(hyperChromeName)]
    local h, s, v = Color3.new(math.clamp(color2.r, 0, 1), math.clamp(color2.g, 0, 1), (math.clamp(color2.b, 0, 1))):ToHSV()

    t1[hyperChromeName] = {
        Reflectance = 0.1,
        Color = Color3.fromHSV(h, s, (math.clamp(v * 2 / 3, 0, 1)))
    }
end

t1[HyperChromeConsts.COLOR_SHIFT_NAME] = {
    Reflectance = 0.1,
    Color = Color3.fromRGB(1, 1, 1)
}

local Paint = {}

function Paint.GetColor(p1)
    if t1[p1] then
        return t1[p1].Color
    end

    if Settings.Colors[p1] then
        return Settings.Colors[p1]
    end

    return nil
end

function Paint.Part(part, p2, p3)
    assert(part ~= nil)
    assert(p2 ~= nil)
    assert(p3 ~= nil)
    assert(p3.DefaultReflectance ~= nil)
    assert(p3.DefaultMaterial ~= nil or p3.DisableMaterial == true)

    if t1[p2] then
        local v1 = t1[p2]

        part.Color = v1.Color

        if not p3.DisableReflectance then
            if v1.Reflectance ~= nil then
                part.Reflectance = p3.OverrideReflectance or v1.Reflectance
            else
                part.Reflectance = p3.DefaultReflectance
            end
        end

        if not p3.DisableMaterial then
            if v1.Material ~= nil then
                part.Material = p3.OverrideMaterial or v1.Material
            else
                part.Material = p3.DefaultMaterial
            end
        end
    elseif Settings.Colors[p2] then
        part.Color = Settings.Colors[p2]
        part.Reflectance = p3.DefaultReflectance

        if not p3.DisableMaterial then
            part.Material = p3.DefaultMaterial
        end
    else
        error(("No color exists named: %s"):format(p2))
    end
end

return Paint
