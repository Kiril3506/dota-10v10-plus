--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
function ____exports.calculateLichAwakenDamage(self, intelligence, multiplier)
    return math.max(intelligence, 0) * math.max(multiplier, 0)
end
function ____exports.calculateLichAwakenDetonationDamage(self, intelligence, multiplier, consumedStacks)
    return ____exports.calculateLichAwakenDamage(nil, intelligence, multiplier) * math.max(consumedStacks, 0)
end
function ____exports.isRoshanUnitName(self, unitName)
    return unitName == "npc_dota_roshan"
end
function ____exports.isLichAwakenMarkTarget(self, isRoshan, isRealHero, isIllusion)
    return isRoshan or isRealHero and not isIllusion
end
return ____exports
