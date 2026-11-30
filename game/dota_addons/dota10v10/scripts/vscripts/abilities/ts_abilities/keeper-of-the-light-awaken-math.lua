local ____lualib = require("lualib_bundle")
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local ____exports = {}
____exports.MAX_FOCUS_STACKS = 5
local ILLUMINATE_ABILITY = "keeper_of_the_light_illuminate"
local SUPPORTED_ILLUMINATE_SPECIALS = {"total_damage", "max_channel_time", "range", "radius"}
function ____exports.clampFocusStacks(self, stacks)
    return math.min(
        ____exports.MAX_FOCUS_STACKS,
        math.max(
            0,
            math.floor(stacks)
        )
    )
end
function ____exports.calculateFocusDamagePctPerStack(self, baseDamagePctPerStack, spellAmplification, spellAmpScalingPerStack, spellAmpScalingCap)
    local cappedSpellAmpPct = math.min(
        math.max(0, spellAmplification * 100),
        math.max(0, spellAmpScalingCap)
    )
    return baseDamagePctPerStack + cappedSpellAmpPct * spellAmpScalingPerStack / 100
end
function ____exports.calculateFocusTotalDamagePct(self, stacks, baseDamagePctPerStack, spellAmplification, spellAmpScalingPerStack, spellAmpScalingCap)
    return ____exports.clampFocusStacks(nil, stacks) * ____exports.calculateFocusDamagePctPerStack(
        nil,
        baseDamagePctPerStack,
        spellAmplification,
        spellAmpScalingPerStack,
        spellAmpScalingCap
    )
end
function ____exports.calculateAwakenedIlluminateDamage(self, baseDamage, stacks, baseDamageBonus, baseDamagePctPerStack, spellAmplification, spellAmpScalingPerStack, spellAmpScalingCap)
    local totalDamagePct = ____exports.calculateFocusTotalDamagePct(
        nil,
        stacks,
        baseDamagePctPerStack,
        spellAmplification,
        spellAmpScalingPerStack,
        spellAmpScalingCap
    )
    return (baseDamage + baseDamageBonus) * (1 + totalDamagePct / 100)
end
function ____exports.calculateIlluminateMaxChannelTime(self, baseChannelTime, stacks, channelReductionPerStack)
    return math.max(
        0,
        baseChannelTime - ____exports.clampFocusStacks(nil, stacks) * channelReductionPerStack
    )
end
function ____exports.calculateIlluminateRange(self, baseRange, stacks, rangePerStack)
    return baseRange + ____exports.clampFocusStacks(nil, stacks) * rangePerStack
end
function ____exports.calculateIlluminateRadius(self, baseRadius, stacks, radiusPerStack)
    return baseRadius + ____exports.clampFocusStacks(nil, stacks) * radiusPerStack
end
function ____exports.resolveSpellAmplificationForOverride(self, state)
    local ____state_isServer_0
    if state.isServer then
        ____state_isServer_0 = state.serverSpellAmplification
    else
        ____state_isServer_0 = state.replicatedSpellAmplification
    end
    local value = ____state_isServer_0
    if value == nil or value ~= value then
        return 0
    end
    return math.max(0, value)
end
function ____exports.resolveFocusStacksForOverride(self, state)
    if state.isServer and state.snapshotActive then
        return ____exports.clampFocusStacks(nil, state.snapshotStacks)
    end
    return ____exports.clampFocusStacks(nil, state.replicatedStacks)
end
function ____exports.getFocusDuration(self, spiritFormLevel, durations)
    if spiritFormLevel <= 0 or #durations == 0 then
        return 0
    end
    local index = math.min(
        math.floor(spiritFormLevel),
        #durations
    ) - 1
    return durations[index + 1] or 0
end
function ____exports.isEligibleFocusHit(self, candidate)
    return candidate.isEnemy and candidate.isRealHero and not candidate.isIllusion and not candidate.isClone and not candidate.alreadyHit
end
function ____exports.isKeeperIlluminateSpecial(self, abilityName, specialName)
    if abilityName ~= ILLUMINATE_ABILITY then
        return false
    end
    return __TS__ArrayIncludes(SUPPORTED_ILLUMINATE_SPECIALS, specialName)
end
function ____exports.shouldCastIlluminateEnd(self, hasEndAbility, isActivated)
    return hasEndAbility and isActivated
end
return ____exports
