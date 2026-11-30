local ____lualib = require("lualib_bundle")
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign
local ____exports = {}
local DOWN_SHARE = 0.5
local MIN_RESPAWN = 15
local MIN_SECONDS = 40
local MAX_SECONDS = 90
local COOLDOWN_SECONDS = 180
local FALLBACK_SECONDS = 300
local HIGH_GROUND_COOLDOWN_SECONDS = 120
local HIGH_GROUND_FALLBACK_SECONDS = 180
local FIRST_COOLDOWN_SECONDS = 60
function ____exports.startGroupPush(self, now)
    return {cooldownUntil = now + FIRST_COOLDOWN_SECONDS, fallbackAt = now + FALLBACK_SECONDS}
end
function ____exports.updateGroupPush(self, state, input)
    local opening = input.enemyDownShare >= DOWN_SHARE and input.longestRespawn >= MIN_RESPAWN
    if state.activeSince ~= nil then
        local elapsed = input.now - state.activeSince
        local enemyDown = input.enemyDownShare >= DOWN_SHARE
        if elapsed < MAX_SECONDS and (enemyDown or elapsed < MIN_SECONDS) then
            return state
        end
        return {cooldownUntil = input.now + (input.enemyOuterTowersDown and HIGH_GROUND_COOLDOWN_SECONDS or COOLDOWN_SECONDS), fallbackAt = input.now + (input.enemyOuterTowersDown and HIGH_GROUND_FALLBACK_SECONDS or FALLBACK_SECONDS)}
    end
    if input.now >= state.cooldownUntil and (opening or input.now >= state.fallbackAt) then
        return __TS__ObjectAssign({}, state, {activeSince = input.now})
    end
    return state
end
return ____exports
