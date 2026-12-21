local ReplicatedStorage = game:GetService("ReplicatedStorage")

return function()
    local SafesConsts = require(script.Parent.SafesConsts)
    local getItemPropsFromRewardData = require(ReplicatedStorage.RewardSpinner.getItemPropsFromRewardData)

    describe("safe items", function()
        it("all exist", function()
            local n1 = 0

            for _, value in SafesConsts.SAFE_DATA do
                for _, v1 in value.RewardData do
                    local ok, result = pcall(function()
                        getItemPropsFromRewardData(v1)
                    end)

                    if not ok then
                        warn(result)
                        n1 += 1
                    end
                end
            end

            expect(n1).to.equal(0)
        end)
    end)
end
