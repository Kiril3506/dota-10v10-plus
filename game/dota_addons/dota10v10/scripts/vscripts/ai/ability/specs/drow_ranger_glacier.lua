--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 冰川：敌人进入攻击与技能可衔接的范围时施放。
____exports.SPECS = {{abilityName = "drow_ranger_glacier", targetSide = TargetSide.EnemyHero, condition = {target = {rangeFromAttackRange = true}}}}
return ____exports
