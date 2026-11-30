--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 极恶俯冲：持有神杖时俯冲到敌人身边，只在决定上去打时用。
____exports.SPECS = {{abilityName = "viper_nose_dive", targetSide = TargetSide.EnemyHero, condition = {self = {unitCondition = {hasScepter = true}, stance = "fight"}}}}
return ____exports
