--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
____exports.PERMANENT_ATTRIBUTE_LOSS_SCALE = 1000
--- Converts the victim's temporary Essence Shift stat loss into a fixed-point
-- permanent loss. One returned unit is 0.001 attribute points.
function ____exports.calculateSlarkPermanentAttributeLoss(self, stolenAttributes, baseLossAttributePct, extraLossAttributePct)
    local stolen = math.max(stolenAttributes, 0)
    local lossAttributePct = math.max(baseLossAttributePct + extraLossAttributePct, 0)
    return math.max(
        0,
        math.floor(stolen * lossAttributePct * 10 + 0.5)
    )
end
return ____exports
