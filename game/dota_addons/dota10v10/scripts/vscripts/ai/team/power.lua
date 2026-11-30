--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local MAX_EVASION, SPELL_DPS_PER_LEVEL, SPELL_READY_FLOOR
--- 按护甲、魔抗、闪避、魔免折算后，打死这个单位要打掉的血量。
function ____exports.effectiveHealth(self, stats)
    if stats.health <= 0 then
        return 0
    end
    local armorFactor = 0.06 * stats.armor / (1 + 0.06 * math.abs(stats.armor))
    local physicalTaken = (1 - armorFactor) * (1 - math.min(
        math.max(stats.evasion, 0),
        MAX_EVASION
    ))
    local magicTaken = stats.magicImmune and 0 or 1 - stats.magicResist
    local taken = (0.5 * physicalTaken + 0.5 * magicTaken) * (stats.damageTaken or 1)
    return stats.health / math.max(0.05, taken)
end
--- 普攻加按等级估的技能输出，技能物品在冷却时打折。
function ____exports.damagePerSecond(self, stats)
    if stats.health <= 0 then
        return 0
    end
    local dps = stats.attackDamage * stats.attacksPerSecond + stats.level * SPELL_DPS_PER_LEVEL * (1 + stats.spellAmp) * (SPELL_READY_FLOOR + (1 - SPELL_READY_FLOOR) * stats.spellReady)
    return math.max(dps, 0)
end
--- 没打起来时，敌方战力超过我方这么多倍就不主动上：团队派人与英雄进场都按它，派来的人差不多到齐才一起上。
-- 跳进敌人身边的先手技能与跳刀切入也按它判断：会主动上去打的局面才允许先手。
-- 大于 1 是有意的：玩家要有挑战的战斗，勉强打不过也要打，调这一个数就能整体调交战倾向。
____exports.AVOID_POWER_RATIO = 1.5
--- 已经交战时，敌方战力超过我方这么多倍就趁早撤，不硬打。比进场门槛略松：技能已经交了、人已经贴上，
-- 这时掉头损失更大；两个数反过来会出现冲上去一挨打又掉头跑。
____exports.KEEP_FIGHTING_RATIO = 3
--- 推进路过时顺手清野需要的自身战力，太弱的英雄停下来打野会耽误推进。
____exports.QUICK_CLEAR_POWER = 1500
--- 打远古野需要的自身战力，不读野怪战力，调这一个数即可。
____exports.ANCIENT_FARM_POWER = 3000
MAX_EVASION = 0.75
SPELL_DPS_PER_LEVEL = 12
SPELL_READY_FLOOR = 0.3
--- 一个单位的战力：有效血量与输出乘积的平方根，残血自然打折。
function ____exports.combatPower(self, stats)
    return math.sqrt(____exports.effectiveHealth(nil, stats) * ____exports.damagePerSecond(nil, stats))
end
local THREAT_HALF_LIFE = 120
local THREAT_PER_EQUAL_KILL = 0.1
local MAX_THREAT_MULTIPLIER = 1.5
local THREAT_KEEP_ON_DEATH = 0.5
function ____exports.decayThreat(self, score, elapsed)
    return score * 0.5 ^ (elapsed / THREAT_HALF_LIFE)
end
function ____exports.threatAfterKill(self, score, victimPower, killerPower)
    local ratio = killerPower > 0 and victimPower / killerPower or 1
    return score + THREAT_PER_EQUAL_KILL * ratio
end
function ____exports.threatAfterDeath(self, score)
    return score * THREAT_KEEP_ON_DEATH
end
--- 最近击杀过对面英雄的，实际威胁比属性体现的略大。
function ____exports.threatMultiplier(self, score)
    return math.min(MAX_THREAT_MULTIPLIER, 1 + score)
end
return ____exports
