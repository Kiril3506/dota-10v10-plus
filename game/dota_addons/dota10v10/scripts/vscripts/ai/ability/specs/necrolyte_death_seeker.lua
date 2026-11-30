--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 死亡搜寻：自身状态健康时对敌方英雄施放。
____exports.SPECS = {{abilityName = "necrolyte_death_seeker", targetSide = TargetSide.EnemyHero, condition = {self = {unitCondition = {healthPercent = {gte = 50}}}}}}
return ____exports
