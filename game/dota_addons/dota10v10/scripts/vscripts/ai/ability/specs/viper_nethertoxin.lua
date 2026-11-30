--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 幽冥剧毒：优先覆盖未受毒池影响的英雄，安全时也可清线。
____exports.SPECS = {{abilityName = "viper_nethertoxin", targetSide = TargetSide.EnemyHero, condition = {target = {unitCondition = {noModifier = {"modifier_viper_nethertoxin"}}}}}, {abilityName = "viper_nethertoxin", targetSide = TargetSide.EnemyCreep, condition = {target = {unitCondition = {noModifier = {"modifier_viper_nethertoxin"}}}}}}
return ____exports
