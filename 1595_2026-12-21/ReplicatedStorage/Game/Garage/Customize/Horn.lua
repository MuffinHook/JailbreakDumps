return function(sound, p1)
    local Model = p1.Model

    if sound then
        local SoundId = sound.SoundId
        local Loopable = sound.Loopable

        Model:SetAttribute("VehicleHornId", SoundId)
        Model:SetAttribute("VehicleHornLoopable", Loopable)
    end
end
