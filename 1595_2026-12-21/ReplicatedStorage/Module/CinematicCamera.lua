local CurrentCamera = workspace.CurrentCamera
local new = CFrame.new
new()
local vector = Vector3.new()

return {
    MakeCinematicCamera = function()
        return {
            StartPosition = nil,
            TargetPosition = nil,
            TargetFocus = nil,
            Position = vector,
            LookVector = vector
        }
    end,
    StepCinematicCamera = function(p1, cframe, p2, p3)
        if cframe.TargetPosition then
            if cframe.StartPosition then
                cframe.Position = cframe.StartPosition * (1 - p3) + cframe.TargetPosition * p3
            else
                cframe.Position = cframe.Position + (cframe.TargetPosition - cframe.Position) * p1 * p3
            end
        end

        if cframe.TargetFocus then
            local direction = (cframe.TargetFocus - cframe.Position).unit

            cframe.LookVector = cframe.LookVector + (direction - cframe.LookVector) * p1 * p2
        end

        CurrentCamera.CoordinateFrame = new(vector, cframe.LookVector) + cframe.Position
    end
}
