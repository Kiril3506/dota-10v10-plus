local ____lualib = require("lualib_bundle")
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local ____exports = {}
--- 只留仍在窗口内的样本
function ____exports.filterRecentDamage(self, samples, currentTime, windowSeconds)
    local earliestTime = currentTime - windowSeconds
    return __TS__ArrayFilter(
        samples,
        function(____, sample) return sample.time >= earliestTime end
    )
end
function ____exports.sumRecentDamage(self, samples, currentTime, windowSeconds)
    local total = 0
    for ____, sample in ipairs(____exports.filterRecentDamage(nil, samples, currentTime, windowSeconds)) do
        total = total + sample.damage
    end
    return total
end
function ____exports.calculateNormalDoubleEdgeDamage(self, baseDamage, strength, strengthDamagePct)
    return baseDamage + strength * strengthDamagePct / 100
end
--- 反击之力：窗口内承伤按比例转化，不超过普通双刃剑伤害的上限百分比
function ____exports.calculateStoredDamage(self, recentDamage, conversionPct, normalDamage, capPct)
    return math.min(recentDamage * conversionPct / 100, normalDamage * capPct / 100)
end
function ____exports.calculateShieldAmount(self, consumedDamage, shieldPct)
    return consumedDamage * shieldPct / 100
end
--- 再次获得护盾时取较大值，不叠加
function ____exports.mergeShieldAmount(self, remainingShield, newShield)
    return math.max(remainingShield, newShield)
end
return ____exports
