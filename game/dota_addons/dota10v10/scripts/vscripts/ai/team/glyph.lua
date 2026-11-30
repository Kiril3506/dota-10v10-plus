local ____lualib = require("lualib_bundle")
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local ____exports = {}
--- 开塔防：按掉血速度估算塔还能撑几秒，快倒了才开，推得越快开得越早；越重要的建筑留的时间越多。
-- 二塔与兵营开了只是多拖几秒，要有回防的人能在塔防结束前赶到才值得占用冷却。
____exports.GLYPH_DURATION = 5
local GLYPH_LAST_HP = 0.1
local FALL_SECONDS_BY_TIER = {
    0,
    6,
    6,
    8,
    8,
    8,
    10
}
local NEEDS_DEFENDERS_TIERS = {2, 4}
--- 正在被敌方英雄攻击的建筑此刻是否该开塔防。
function ____exports.shouldUseGlyph(self, input)
    if input.hpRatio < GLYPH_LAST_HP then
        return true
    end
    if input.fallSeconds > FALL_SECONDS_BY_TIER[math.min(input.tier, 6) + 1] then
        return false
    end
    if __TS__ArrayIncludes(NEEDS_DEFENDERS_TIERS, input.tier) then
        return input.defenderEta <= input.fallSeconds + ____exports.GLYPH_DURATION
    end
    return true
end
return ____exports
