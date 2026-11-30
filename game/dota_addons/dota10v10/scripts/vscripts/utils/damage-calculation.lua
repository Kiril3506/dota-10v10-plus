--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
--- 通用战斗数值计算：护甲减伤、命中期望伤害、期望普攻 DPS、状态抗性折算的负面状态时长。
function ____exports.calculateActualDamage(self, damage, target)
    local armor = target:GetPhysicalArmorValue(false)
    return damage * (1 - armor * 0.06 / (1 + math.abs(armor) * 0.06))
end
function ____exports.calculateExpectedHitDamage(self, damage, target)
    return ____exports.calculateActualDamage(nil, damage, target) * (1 - target:GetEvasion())
end
function ____exports.calculateAttackDPS(self, attacker, target)
    local rawDamage = attacker:GetAverageTrueAttackDamage(target)
    return ____exports.calculateExpectedHitDamage(nil, rawDamage, target) * attacker:GetAttacksPerSecond(false)
end
function ____exports.calculateStatusResistedDuration(self, duration, target)
    return math.max(
        0,
        duration * (1 - target:GetStatusResistance())
    )
end
return ____exports
