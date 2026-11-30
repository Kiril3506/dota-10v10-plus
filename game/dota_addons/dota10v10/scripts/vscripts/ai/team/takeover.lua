--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local EARLIEST_TAKEOVER = 4 * 60
local FALLBACK_BASE_MINUTES = 12
local FALLBACK_MIN_MINUTES = 8
local FALLBACK_MAX_MINUTES = 15
local FALLBACK_MINUTES_PER_DOUBLE = 2
function ____exports.takeoverFallbackSeconds(self, direMultiplier)
    local minutes = FALLBACK_BASE_MINUTES - FALLBACK_MINUTES_PER_DOUBLE * math.log(math.max(direMultiplier, 1)) / math.log(2)
    return math.max(
        FALLBACK_MIN_MINUTES,
        math.min(FALLBACK_MAX_MINUTES, minutes)
    ) * 60
end
--- 塔越强，bot 平均等级要越高才接管。中路模式只有一路，更早接管。
function ____exports.pushLevelFor(self, towerPower, midOnly)
    local level = 15
    if towerPower <= 200 then
        level = 12
    elseif towerPower <= 300 then
        level = 13
    elseif towerPower <= 400 then
        level = 14
    end
    return midOnly and math.floor(level / 3) or level
end
function ____exports.shouldTakeOver(self, input)
    if input.gameTime < EARLIEST_TAKEOVER then
        return false
    end
    if input.towersLost >= (input.midOnly and 1 or 2) then
        return true
    end
    if input.averageBotLevel >= input.pushLevel then
        return true
    end
    return input.gameTime >= ____exports.takeoverFallbackSeconds(nil, input.direMultiplier)
end
return ____exports
