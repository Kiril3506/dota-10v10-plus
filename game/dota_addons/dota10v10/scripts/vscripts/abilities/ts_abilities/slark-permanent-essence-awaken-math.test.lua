--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____slark_2Dpermanent_2Dessence_2Dawaken_2Dmath = require("abilities.ts_abilities.slark-permanent-essence-awaken-math")
local calculateSlarkPermanentAttributeLoss = ____slark_2Dpermanent_2Dessence_2Dawaken_2Dmath.calculateSlarkPermanentAttributeLoss
local PERMANENT_ATTRIBUTE_LOSS_SCALE = ____slark_2Dpermanent_2Dessence_2Dawaken_2Dmath.PERMANENT_ATTRIBUTE_LOSS_SCALE
describe(
    nil,
    "calculateSlarkPermanentAttributeLoss",
    function()
        it(
            nil,
            "converts 50 stolen attributes into 7.5 permanent loss at level 50",
            function()
                local loss = calculateSlarkPermanentAttributeLoss(nil, 50, 10, 5)
                expect(nil, loss / PERMANENT_ATTRIBUTE_LOSS_SCALE):toBe(7.5)
            end
        )
        it(
            nil,
            "adds the hero-level-scaled extra loss ratio to the base ratio",
            function()
                local levelOneLoss = calculateSlarkPermanentAttributeLoss(nil, 20, 10, 0.1)
                local levelHundredLoss = calculateSlarkPermanentAttributeLoss(nil, 20, 10, 10)
                expect(nil, levelOneLoss / PERMANENT_ATTRIBUTE_LOSS_SCALE):toBe(2.02)
                expect(nil, levelHundredLoss / PERMANENT_ATTRIBUTE_LOSS_SCALE):toBe(4)
            end
        )
        it(
            nil,
            "keeps fractional losses without accumulating floating-point drift",
            function()
                expect(
                    nil,
                    calculateSlarkPermanentAttributeLoss(nil, 1, 10, 0.1)
                ):toBe(101)
            end
        )
        it(
            nil,
            "never returns a negative permanent loss",
            function()
                expect(
                    nil,
                    calculateSlarkPermanentAttributeLoss(nil, -50, 10, 5)
                ):toBe(0)
                expect(
                    nil,
                    calculateSlarkPermanentAttributeLoss(nil, 50, -20, 0)
                ):toBe(0)
            end
        )
    end
)
return ____exports
