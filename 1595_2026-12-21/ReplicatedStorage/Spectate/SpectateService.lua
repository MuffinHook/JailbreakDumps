local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local SpectateSelector = require(ReplicatedStorage.Spectate.UI.SpectateSelector)
local SpectateConsts = require(script.Parent.SpectateConsts)
local Maid = require(ReplicatedStorage.Std.Maid)
local Interval = require(ReplicatedStorage.Std.Interval)
local Signal = require(ReplicatedStorage.Std.Signal)
local CurrentCamera = workspace.CurrentCamera
local createElement = Roact.createElement
local spectateOtherRemote = ReplicatedStorage:WaitForChild(SpectateConsts.SPECTATE_OTHER_REMOTE_NAME)
local SpectateService = {}

SpectateService._tree = nil
SpectateService.guiMaid = Maid.new()
SpectateService.active = false
SpectateService.spectateMaid = nil
SpectateService.onCharacterSpectated = Signal.new()

function SpectateService.trackCharacter(character)
    if character then
        CurrentCamera.CameraSubject = character:FindFirstChild("Humanoid")
    else
        CurrentCamera.CameraSubject = nil
    end

    SpectateService.onCharacterSpectated:Fire(character)
    spectateOtherRemote:FireServer(Players:GetPlayerFromCharacter(character))
end

local function getAllCharacters()
    local allCharacters = {}

    for _, character in CollectionService:GetTagged(SpectateConsts.SPECTATE_TAG_NAME) do
        table.insert(allCharacters, character)
    end

    local Character = Players.LocalPlayer.Character

    if table.find(allCharacters, Character) == nil then
        table.insert(allCharacters, Character)
    end

    table.sort(allCharacters, function(a, b)
        return a.Name < b.Name
    end)

    return allCharacters
end

function SpectateService.findNewTarget()
    local allCharacters = getAllCharacters()

    assert(#allCharacters > 0, "No characters to spectate")

    local character = allCharacters[math.random(1, #allCharacters)]

    SpectateService.trackCharacter(character)
end

function SpectateService.spectate(character)
    SpectateService.active = true

    local spectateMaid = SpectateService.spectateMaid

    if spectateMaid then
        spectateMaid:DoCleaning()
    else
        spectateMaid = Maid.new()
        SpectateService.spectateMaid = spectateMaid
    end

    if character then
        SpectateService.trackCharacter(character)
    else
        SpectateService.findNewTarget()
    end

    local function checkIfNeedNewTarget()
        if not (CurrentCamera.CameraSubject and CurrentCamera.CameraSubject:IsDescendantOf(workspace)) then
            SpectateService.findNewTarget()
        end
    end

    local function handleHumanoid()
        local CameraSubject = CurrentCamera.CameraSubject

        if CameraSubject ~= nil and CameraSubject:IsA("Humanoid") then
            spectateMaid.humanoidDied = CameraSubject.Died:Connect(function()
                SpectateService.findNewTarget()
            end)
        end
    end

    local CameraSubject = CurrentCamera.CameraSubject

    if CameraSubject ~= nil and CameraSubject:IsA("Humanoid") then
        spectateMaid.humanoidDied = CameraSubject.Died:Connect(function()
            SpectateService.findNewTarget()
        end)
    end

    spectateMaid:GiveTask(CurrentCamera:GetAttributeChangedSignal("CameraSubject"):Connect(handleHumanoid))
    spectateMaid:GiveTask(Interval.every(1):Connect(checkIfNeedNewTarget))
    spectateMaid:GiveTask(function()
        SpectateService.active = false
    end)
end

function SpectateService.unspectate()
    if SpectateService.spectateMaid then
        SpectateService.spectateMaid:DoCleaning()
    end

    local Character = Players.LocalPlayer.Character

    if not Character then
        return
    end

    local Humanoid = Character:FindFirstChild("Humanoid")

    if not Humanoid then
        return
    end

    CurrentCamera.CameraSubject = Humanoid
    spectateOtherRemote:FireServer()
end

local function getComponent(spectateSelectorProps)
    return createElement("ScreenGui", {
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    }, {
        SpectateSelector = createElement(SpectateSelector, spectateSelectorProps)
    })
end

function SpectateService.showGui()
    SpectateService.guiMaid:DoCleaning()

    local function getNextCharacter(p1: number)
        local allCharacters = getAllCharacters()

        return allCharacters[(table.find(allCharacters, CurrentCamera.CameraSubject.Parent) + p1 - 1) % #allCharacters + 1]
    end

    local spectateSelectorProps = {
        title = "N/A",
        size = UDim2.fromScale(1, 0.075),
        position = UDim2.fromScale(0.5, 0.75),
        onClickNext = function()
            local spectate = SpectateService.spectate
            local allCharacters = getAllCharacters()

            spectate(allCharacters[(table.find(allCharacters, CurrentCamera.CameraSubject.Parent) + 1 - 1) % #allCharacters + 1])
        end,
        onClickPrev = function()
            local spectate = SpectateService.spectate
            local allCharacters = getAllCharacters()

            spectate(allCharacters[(table.find(allCharacters, CurrentCamera.CameraSubject.Parent) + -1 - 1) % #allCharacters + 1])
        end
    }
    local Spectate = Roact.mount(
        getComponent(spectateSelectorProps),
        Players.LocalPlayer:FindFirstChild("PlayerGui"),
        "Spectate"
    )

    SpectateService.guiMaid:GiveTask(function()
        Roact.unmount(Spectate)
    end)

    local function updateCameraSubject()
        local CameraSubject = CurrentCamera.CameraSubject

        if CameraSubject ~= nil and CameraSubject:IsA("Humanoid") then
            local Player = Players:GetPlayerFromCharacter(CameraSubject.Parent)

            if Player then
                spectateSelectorProps.title = Player.DisplayName
            else
                spectateSelectorProps.title = CameraSubject.Parent.Name
            end

            Roact.update(Spectate, getComponent(spectateSelectorProps))
        end
    end

    SpectateService.guiMaid:GiveTask(CurrentCamera:GetPropertyChangedSignal("CameraSubject"):Connect(updateCameraSubject))
    updateCameraSubject()
    SpectateService.guiMaid:GiveTask(SpectateService.unspectate)

    return SpectateService.hideGui
end

function SpectateService.hideGui()
    SpectateService.guiMaid:DoCleaning()
end

return SpectateService
