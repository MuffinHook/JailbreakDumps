local t1 = {}

t1.Trailblazer = true
t1.R8 = true
t1.MoltenM12 = true
t1.Ray9 = true
t1.BeamHybrid = true
t1.Concept = true
t1.Celsior = true
t1.JackRabbit = true
t1.Sentinel = true
t1.BananaCar = true
t1.EscapeBot = true
t1.Shogun = true
t1.Poseidon = true
t1.Stunt = true
t1.Dirtbike = true
t1.Sloop = true
t1.Cruiser = true
t1.Wedge = true
t1.Blackbeard = true
t1.OrionM42 = true
t1.Polaire = true
t1.Renesis = true
t1.Reaper = true
t1.Stardust = true

return function(vehicle)
    if t1[vehicle.Make] then
        return false
    end

    local Model = vehicle.Model

    if not Model then
        return
    end

    return Model:FindFirstChild("SecondBody", true)
end
