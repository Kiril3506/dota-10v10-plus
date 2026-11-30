--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local WAVE_AT_TARGET_DISTANCE = 900
local WAIT_OUTSIDE_TOWER = 1100
local STAGING_AHEAD = 800
____exports.FRONT_MARGIN = 400
local TIER4_CHASE_GAP = 300
function ____exports.resolvePushStaging(self, front, targetForward, backdoorProtected)
    local waveAtTarget = not backdoorProtected and front >= targetForward - WAVE_AT_TARGET_DISTANCE
    return {
        waveAtTarget = waveAtTarget,
        stagingForward = waveAtTarget and targetForward or math.min(front + STAGING_AHEAD, targetForward - WAIT_OUTSIDE_TOWER)
    }
end
--- 追击档位与抱团频率共用外塔状态，避免两处各算一遍口径不一致。
function ____exports.resolveOuterTowerState(self, enemyOuterTowerCount)
    local left = enemyOuterTowerCount > 0
    return {outerTowersLeft = left, enemyOuterTowersDown = not left}
end
--- 外塔推完后追到哪：三塔都在时到靠外那座四塔附近，任一三塔倒后到基地附近，都不越到基地之后。
-- 外塔还在时就是推进目标本身，不越过没推掉的塔。
function ____exports.resolveChaseFront(self, input)
    if input.outerTowersLeft then
        return input.targetForward
    end
    if input.tower3Pushed and input.baseForward ~= nil then
        return math.max(input.targetForward, input.baseForward - ____exports.FRONT_MARGIN)
    end
    if not input.tower3Pushed and #input.tier4Forwards > 0 then
        return math.max(
            input.targetForward,
            math.min(unpack(input.tier4Forwards)) - TIER4_CHASE_GAP - ____exports.FRONT_MARGIN
        )
    end
    return input.targetForward
end
return ____exports
