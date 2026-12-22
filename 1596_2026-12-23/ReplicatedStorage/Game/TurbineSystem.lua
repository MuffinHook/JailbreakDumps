local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Binder = require(ReplicatedStorage.Std.Binder)
local Maid = require(ReplicatedStorage.Std.Maid)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local TurbineSystem = {}

function TurbineSystem.init()
    local cframe = CFrame.new(0.292251587, -68.3681335, 4.94998169, 1, 0, 0, 0, 1, 0, 0, 0, 1)

    Binder.new("Turbine", function(p1)
        local maid = Maid.new()

        maid:GiveTask(RxInstanceUtils.observeProperty(p1, "PrimaryPart", function(p2, maid)
            if p2 then
                maid:GiveTask(RxInstanceUtils.observeOneChildNamed(p2, "Blade->Base", function(joint, maid)
                    local v1 = math.random() * 3.141592653589793 * 2
                    local startTime = os.clock()

                    maid:GiveTask(RunService.Heartbeat:Connect(function()
                        local elapsed = os.clock() - startTime

                        joint.C1 = cframe:Inverse() * CFrame.Angles(0, 0, -0.3 * elapsed + v1) * cframe
                    end))
                end))
            end
        end))

        return maid
    end):Start()
end

return TurbineSystem
