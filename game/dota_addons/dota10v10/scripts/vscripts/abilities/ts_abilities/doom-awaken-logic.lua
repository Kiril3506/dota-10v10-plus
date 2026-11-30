--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
function ____exports.isDoomAwakenedFriendlyTarget(self, ____bindingPattern0)
    local isRealHero
    local sameTeam
    local hasScepter
    hasScepter = ____bindingPattern0.hasScepter
    sameTeam = ____bindingPattern0.sameTeam
    isRealHero = ____bindingPattern0.isRealHero
    return hasScepter and sameTeam and isRealHero
end
function ____exports.getDoomAwakenedStates(self, ____bindingPattern0)
    local doesBreak
    local hasMuteTalent
    hasMuteTalent = ____bindingPattern0.hasMuteTalent
    doesBreak = ____bindingPattern0.doesBreak
    return {muted = hasMuteTalent, passivesDisabled = doesBreak}
end
return ____exports
