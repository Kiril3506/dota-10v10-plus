--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 石化凝视：有效范围内至少有两名敌方英雄时施放。
____exports.SPECS = {{abilityName = "medusa_stone_gaze", targetSide = TargetSide.EnemyHero, condition = {target = {count = {gte = 2}, rangeFromAbilityValue = "AbilityCastRange"}}}}
return ____exports
