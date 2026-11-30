--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____hero_2Dkill_2Dreward = require("modules.reward.hero-kill-reward")
local assistXpReward = ____hero_2Dkill_2Dreward.assistXpReward
local refundKillXpInput = ____hero_2Dkill_2Dreward.refundKillXpInput
local shouldRefundCut = ____hero_2Dkill_2Dreward.shouldRefundCut
describe(
    nil,
    "HeroKillReward",
    function()
        describe(
            nil,
            "assistXpReward",
            function()
                it(
                    nil,
                    "should give 30% of the death xp to each assister",
                    function()
                        expect(
                            nil,
                            assistXpReward(nil, 1000)
                        ):toBe(300)
                        expect(
                            nil,
                            assistXpReward(nil, 0)
                        ):toBe(0)
                        expect(
                            nil,
                            assistXpReward(nil, 333)
                        ):toBe(99)
                    end
                )
            end
        )
        describe(
            nil,
            "refundKillXpInput",
            function()
                it(
                    nil,
                    "should divide the cut by the filter multiplier",
                    function()
                        expect(
                            nil,
                            refundKillXpInput(nil, 100, 1)
                        ):toBe(100)
                        expect(
                            nil,
                            refundKillXpInput(nil, 100, 2)
                        ):toBe(50)
                        expect(
                            nil,
                            refundKillXpInput(nil, 49, 1.5)
                        ):toBe(33)
                        expect(
                            nil,
                            refundKillXpInput(nil, 100, 0)
                        ):toBe(100)
                    end
                )
            end
        )
        describe(
            nil,
            "shouldRefundCut",
            function()
                it(
                    nil,
                    "should refund every cut when the reward is restored",
                    function()
                        expect(
                            nil,
                            shouldRefundCut(nil, true, 3, 3)
                        ):toBe(true)
                        expect(
                            nil,
                            shouldRefundCut(nil, true, 4, 3)
                        ):toBe(true)
                    end
                )
                it(
                    nil,
                    "should keep only the killer cut when the reward is halved",
                    function()
                        expect(
                            nil,
                            shouldRefundCut(nil, false, 3, 3)
                        ):toBe(false)
                        expect(
                            nil,
                            shouldRefundCut(nil, false, 4, 3)
                        ):toBe(true)
                        expect(
                            nil,
                            shouldRefundCut(nil, false, 4, nil)
                        ):toBe(true)
                    end
                )
            end
        )
    end
)
return ____exports
