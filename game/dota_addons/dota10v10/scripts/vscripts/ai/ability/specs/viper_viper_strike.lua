--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 蝮蛇突袭：目标未受同名效果影响时施放。
____exports.SPECS = {{abilityName = "viper_viper_strike", targetSide = TargetSide.EnemyHero, condition = {target = {unitCondition = {noModifier = {"modifier_viper_viper_strike"}}}}}}
return ____exports
