--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 数箭齐发：攻击范围内有英雄时施放，只有小兵时留给兵群。
____exports.SPECS = {{abilityName = "drow_ranger_multishot", targetSide = TargetSide.EnemyHero, condition = {target = {rangeFromAttackRange = true, attackRangeOffset = 400, outOfAttackRange = true}}}, {abilityName = "drow_ranger_multishot", targetSide = TargetSide.EnemyCreep, condition = {target = {count = {gte = 3}, rangeFromAttackRange = true, attackRangeOffset = 400}, ability = {level = {gte = 1}}}}}
return ____exports
